#!/usr/bin/env bash
#
# Merges a PR once the review gate holds, then brings the local clone back to
# an up-to-date main. It acts on the repo this script is in, whatever the
# current directory is.
#
# The same file is used in several repos. The master copy is in the author's
# (private) home-repo: change it there first, then copy it unchanged.
#
# Refuses to merge unless:
#   - the PR is open;
#   - a local branch of the PR, if there is one, has no commits the PR lacks
#     (merging deletes that branch);
#   - its description or a comment has a `Reviewed: <full SHA>` line, and the
#     newest one (the description first, then the comments in order) names a
#     real commit that is the PR's head. Only lines written by an account with
#     write access to this repo count;
#   - for a Dependabot PR (author `app/dependabot`, or `dependabot[bot]` as other
#     tools spell it) that line is `Verified: <full SHA>` instead, under the
#     same rule. Each marker counts only for its own kind of author;
#   - its CI checks have all passed; it waits for checks that are still running.
#     A PR without any check passes only when neither main nor the PR's head has
#     a GitHub Actions workflow.
# Then merges with a merge commit, deletes the branch on GitHub and locally,
# switches to main, prunes remote-tracking refs and pulls. A PR from a fork is
# merged too; its branches are left alone.
#
# Agents merge only through this script: the author's ~/.claude/settings.json
# denies them a direct `gh pr merge`.
#
# Usage: bin/merge-pr.sh <PR number>

set -euo pipefail

# Where `gh` is shadowed (e.g. by gitsome) or ~/.local/bin is not on PATH.
gh=gh
[[ -x "$HOME/.local/bin/gh" ]] && gh="$HOME/.local/bin/gh"

# Nothing in the environment may point cd or gh at another repo.
unset CDPATH GH_REPO GIT_DIR GIT_WORK_TREE
cd "$(dirname "${BASH_SOURCE[0]}")/.."

pr=${1:?Usage: bin/merge-pr.sh <PR number>}

refuse() {
	echo "Not merged: $*" >&2
	exit 1
}

# A URL could name a PR in another repo.
[[ "$pr" =~ ^[0-9]+$ ]] || refuse "give the PR's number, not \`$pr\`."

pr_info=$("$gh" pr view "$pr" --json state,headRefOid,headRefName,author,isCrossRepository --jq '[.state, .headRefOid, .headRefName, .author.login, .isCrossRepository] | @tsv') ||
	refuse "could not read PR #$pr (\`gh pr view $pr\`)."
IFS=$'\t' read -r state head branch author fork <<<"$pr_info"
[[ "$state" == OPEN ]] || refuse "PR #$pr is $state, not OPEN; there is nothing to merge."
# The gate's marker depends on who wrote the PR.
if [[ "$author" == "app/dependabot" || "$author" == "dependabot[bot]" ]]; then
	marker=Verified
	how="Verify its head ($head), with the dependabot-pr skill where the repo has it, and post its report as a PR comment."
else
	marker=Reviewed
	how="Run /mattpocock-skills:code-review on its head ($head) and add its findings to the PR."
fi
# One line per marker line: who wrote it and the SHA, oldest first.
lines=$("$gh" pr view "$pr" --json author,body,comments --jq '([{login: .author.login, body}] + [.comments[] | {login: .author.login, body}])[] | .login as $login | select($login > "") | .body | split("\n")[] | capture("^'"$marker"': (?<sha>[0-9a-f]{40})\\b") | [$login, .sha] | @tsv') ||
	refuse "could not read the description and comments of PR #$pr."
# The newest line by someone with write access decides.
marked=
while IFS=$'\t' read -r login sha; do
	[[ -n "$login" ]] || continue
	permission=$("$gh" api "repos/{owner}/{repo}/collaborators/$login/permission" --jq .permission </dev/null) ||
		refuse "could not check whether $login has write access."
	if [[ "$permission" == admin || "$permission" == write ]]; then
		marked=$sha
		break
	fi
	echo "Ignoring the $marker: line of $login, who has no write access." >&2
done < <(tac <<<"$lines")

[[ -n "$marked" ]] || refuse "PR #$pr has no \`$marker: <full SHA>\` line from someone with write access. $how"
git fetch -q origin || refuse "could not fetch from origin."
# The head of a PR from a fork is on no branch of origin.
git fetch -q origin "refs/pull/$pr/head" || refuse "could not fetch the head of PR #$pr."
git cat-file -e "$marked^{commit}" 2>/dev/null || refuse "the newest $marker: SHA $marked is not a commit in this repo."
[[ "$marked" == "$head" ]] || refuse "the newest $marker: line names $marked, but the PR's head is $head, so that $marker: line is stale. $how"

workflow_files=
for ref in origin/main "$head"; do
	files=$(git ls-tree --name-only "$ref" .github/workflows/) || refuse "could not look for CI workflows in $ref."
	workflow_files+=$(grep -E '\.ya?ml$' <<<"$files" || true)
done
# Asked even without workflows: other services can report checks too.
checks=$("$gh" pr checks "$pr" 2>&1) || true
if [[ -z "$workflow_files" && "$checks" == *"no checks reported"* ]]; then
	echo "No checks reported, and no CI workflows on main or the PR's head."
else
	"$gh" pr checks "$pr" --watch --fail-fast ||
		refuse "PR #$pr's CI checks failed, could not be read or none were reported. If the PR was just opened, wait a few seconds for the workflow to start and run this again."
	# gh exits 0 for a cancelled check, so look at each one.
	buckets=$("$gh" pr checks "$pr" --json bucket --jq '.[].bucket') && [[ -n "$buckets" ]] ||
		refuse "could not read the results of PR #$pr's checks."
	! grep -qvxE 'pass|skipping' <<<"$buckets" ||
		refuse "not every check of PR #$pr passed (\`gh pr checks $pr\`). Run a cancelled one again."
fi

# Deleting the branch would lose local commits that are not in the PR.
if [[ "$fork" != true ]] && git show-ref --verify --quiet "refs/heads/$branch"; then
	git merge-base --is-ancestor "refs/heads/$branch" "$head" ||
		refuse "the local branch $branch has commits that PR #$pr lacks. Push them and review again, or move them elsewhere."
fi

# --match-head-commit: a push after the checks above makes GitHub refuse the
# merge, so a commit no review saw can't slip in.
# A fork's branch is not ours to delete, and its name may match a local branch.
delete=(--delete-branch)
[[ "$fork" != true ]] || delete=()
"$gh" pr merge "$pr" --merge "${delete[@]}" --match-head-commit "$head" || {
	echo "\`gh pr merge\` failed. Check on GitHub whether PR #$pr was merged before running this again." >&2
	exit 1
}
git switch -q main
git fetch -q --prune origin
git pull -q --ff-only
[[ "$fork" == true ]] || git branch -d "$branch" 2>/dev/null || true
echo "Merged PR #$pr; on main at $(git log --oneline -1)."
