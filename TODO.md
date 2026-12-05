# TODO

## Refactoring fileName and path
- There are some cases with path.resolve(filename).normalize()
  Why is this normalize() not called after every resolve(...)?
- why 2 variable wssession_id in the form of index.html?
- what is /testresultsdetails in the controller?
- look into https://www.julien-dubois.com/boot-ui/
- look at Endive? https://bytecodealliance.org/articles/endive-and-the-next-chapter-of-webassembly-on-the-jvm
  Github: https://github.com/bytecodealliance/endive
- should input file be deleted if there is a timeoutexception?
- fragments.html: why are there 3 arguments for navbar(firstLinkText, firstLinkHref, restartHref)?
- is the message for too long running dedups clear?
- Look into https://www.agentsview.io/
- ./spotbugs-security-exclude.xml
  - look at the current content
- DedupEndNoteController::runDedup has a "future.cancel(true)"
  Is this the way to allow the user to cancel a deduplication?
- should there be external files for some of the new tests in BibliographicItemReaderTests?
- better tests in DefaultTitleComparisonServiceTest?
- should we test Mendeley? see C:\Users\geert\dedupendnote_input_files\validation\other
- In BibliographicItemReader (around l. 297 LB field) there is a try catch with an InvalidRisFileException:
  do we really want an exception, or should the program silently (?) skip this field?
- run a small 2 files compare with REMOVE: there is such a test?
- Should the user documentation and the web form use the DeduplicationMode names REMOVE and MARK?
- Publication: https://www.cambridge.org/core/journals/research-synthesis-methods/article/evaluating-the-accuracy-and-speed-of-eight-deduplication-tools-a-comparative-study/AA8C27FEAA84A2165B1B76DD09D13582

## OWASP

### Configure Claude's /security-review skill?
- How can we get DoS risks reported in
- which other risks are not reported

### /security-review skill remembers last run in session?
Do you have to clear the context to have Claude to a full analysis? It looks as if Claude on a second run of the skill within the same sessions, only looks at /reports on the changes?

### Is it possibl to ask Cluade not to use it's builtin skill?

### User input
- users can overwrite each other files if the use the same filename. should the file of each user be put in a subfolder based on the UUID of
  the websocket session?
- Flooding of the server: each file can be 150MB
- ...



## Performance
- if both are isSeveralPages = false, then use a higher threshold for authors and/or title?
- FP in BIG_SET for 8111 - 36423: 1. SP same, 2 Same because one AU is empty, NO 3 (TI comparison) because reply, 4 same Journal. One of PY = 0
+ TI normalization: 
  - TI  - .+ et al: Does it make sense to split the title into 3 parts, and to remove the second part
    - part 1
    - part 2: " et al" with all text to the previous divider (start|.|:|...) an to the next divider (end||,|...)
    - part 3 
    Or maybe split all titles with " et al" by dividers, remove the parts with " et al", and join the rest with ": "
  - TI  - Images in ...\. (hepatology|clinical medicine|...)| Image of interest|Image of the month
  - TI from Psychological Abstracts / PsycINFO(?) uses "-" for compounds AND between main title and subtitle (several examples in McKeown test file)
    Psilocybin-assisted psychotherapy for dying cancer patients-Aiding the final trip
- T2 normalization
  - t2  - [^(\r]+\d+$:  '(' for journals with "(Berlin 2002)". 
    ???: Previous regex invalid. Is "(Berlin 2002)" not removed with JOURNAL_ENDING_ROUND_BRACKETS_PATTERN?
    See also: 
    - https://clinicaltrials.gov/show/NCT01326949
    - http://www.who.int/trialsearch/Trial2.aspx?TrialID=JPRN-UMIN000015319
    - Hepatology v70 suppl.1 2019
      Should end be [\d ]+
    - Advances in Internal Medicine, Vol 42
    - PROCEEDINGS OF THE ASME INTERNATIONAL MECHANICAL ENGINEERING CONGRESS AND EXPOSITION, 2013, VOL 15
      Should it be a while loop
    - Non-Viral Vectors for Gene Therapy, Second Edition: Part 2
    - NTP Research Report on Systematic Literature Review on the Effects of Fluoride on Learning and Memory in Animal Studies: Research Report 1
    - The number can be added from the VL field: "T2  - Schizophrenia Bulletin" and "VL  - 45 (Supplement 2)"
  - Health Technology Assessment (Pubmed; "Health Technol Assess"[Journal]) do not accept 1 or Roman numeral as starting page (but take the number of pages, or last page?)
 - T3: 
   - how many cases are there with Alternative journal name as content? There are examples in BIG_SET for PsycINFO_OVID records
     For WoS and PsycINFO chapters in a book within a series, the book title is T2, the book series is T3. Other databases often have only the
     book series as "journal" (T2)
     What is performance if this option is left out?
     Can the presence/absence of an ISSN be used to distinguish original title from journal name? Probably not
     Can the presence/absence of an ISBN be used to distinguish original title from journal name? Probably.
     There is an attempt in IOService::readPublications for the T3 field to solve this, but this doesn't work very well for the McKeown test file.
     However, that McKeown test file has problems (because the original RIS files weren't imported correctly?) See Github issue 53

     The other test files(e.g. BIG_TEST) also have cases with T3. The sheer number of cases with Proceedings titles in T3, makes it difficult
     to see the other cases:
      - It looks as if T3 for original title was an old Medline rule (before the OT field???). Should that have any influence on the choices for DedupEndNote?
      - The series title for book chapters is necessary? Especially for Scopus records?
      - PsycINFO with name of journal predecessors complicates it
- FP: in TIL_Zotero there is a case where both publications have a different DOI and in step 4b the ISSNs are compared, resulting in a FP.
  - strangely enough 1-2 N, 1-3 Y, 1-4 Y, 1-5 Y, then 2-3 N, 2-4 N, both because 1. DOIs and starting pages are NOT the same,
    then 2-5 YES with 1. Starting pages are the same, but for 2 "BSR20211218" and for 5 "BSR20211218C"
  
## Spring Boot 4.0
- see also https://docs.openrewrite.org/recipes/java/spring/boot4
- OpenTelemetry: https://spring.io/blog/2025/11/18/opentelemetry-with-spring-boot
- https://www.youtube.com/watch?v=ENpq2J5yQ8Y


## More and more recent test files?

- Emma Wilson SynGAP: https://github.com/emma-wilson/syngap-sr/tree/main
- bib-dedup: data files: https://github.com/CoLRev-Environment/bib-dedupe/tree/main/data These are files which are also used in our ValidationTest (ASYSD_*, SRA2_*)
- dedupe-sweep: data files: https://github.com/IEBH/dedupe-sweep/tree/master/test
- problems/Conference_papers_skateboarding_20251207.txt: Conference papers from Scopus on skateboarding. 325 records, 2233 duplicates removed/
  How accurate is this given (1) this publication type and (2) most records are from the same database (that many duplicates? that many FP???)
- McKeown_2021: how good is the quality of the data
  - what is the origin of the bibliographic errors: the bibliographic database, EndNote import filter used, ...
- SRA2_Cytology_screening: most of the FNs are caused by bibliographic errors in the pages field. 
  - what is the origin of the bibliographic errors: the bibliographic database, EndNote import filter used, ...
    Can this be tested for the OVID Medline cases?
    File / publications are quite old (2000-2012).



## Performance data
- some (a lot?) of the false positives are also bibliographic errors / are caused by bibliographic errors 
  (e.g. the DOIs are correct but the journal and pages are errors: you can also say that the data of an individual record are in conflict).
  Should all the cases count as FP's / should there be subtypes: FP - real vs FP conflict?

  In the MS Access database it could be useful to have one or more fields for this information (bibliographic_error BOOLEAN, extra_information).
  Adding these fields to every TRUTH table?
  - will be a lot of work
  - most records will have empty fields
  - if old fields are refreshed, the data in these new fields can be lost
  Wouldn't it be better to have a separate table TRUTH_errors with fields:
  - id
  - table_name
  - record_id
  - bibliographic_error BOOLEAN
  - performance_error (FP / FN)?
  - extra information
And the ..._TRUTH tables should have a column with their table_name (second join field).
For services.ValidationTest::checkAllTruthFiles 
- the truth file with the linked new table should be imported
- writeFNandFPresults should also present the information of this new table
- ??? performance table should be able to show this information???

Still there is a serious problem: take the case where 
- DB X has the correct DOI, but the wrong journal, pages, ... AND this record is the first record in the RIS export
- there are several other records with the correct DOI, journal, pages, ...
With the current settings (compare by DOI before pages if severalPages) the deduplicated record will have the good DOI, but the wrong journal, pages, ...
Problems:
- the order of the export determines the performance
  UNLESS: records with bibliographic_error are left out of the performance calculation.
  - Marking the bibliographic_error in FP ("FP: 15 (bibliographic_error: 9)) doesn't solve this problem.
  - in principle each program could have an optimal order which is different from the order of the other programs.
  - published performance data of other programs do not say which order was used?
- does this leaving out of records with bibliographic_error apply to FN as well? and TP and TN?
- what's the difference between wrong data (bibliographic_error) and missing data?
  - extreme case: is a missing DOI for an record from 1960 a bibliographic_error?
- bibliographic_error depends on the algorithm used (this is neutral, not a problem?)
  - how can one compare the performance of different programs? 
    Does this mean that all records with bibliographic_error for ANY of the programs must be left out from the test file for ALL compared programs?
- marking bibliographic_error will probably only be done for the FP and FN of DedupEndNote itself. This is unfair for the other programs.

## Migraine False Positives

- limit EndNote DB own_migarine/Migraine_ALL_Mark to "Name of database = Cochrane" and "Label > 0"
- find duplicates (with only field Label) 
- there are false positives, a.o. Label 6288, 6368, 6460, 6616, 6810, ... Are they all conference proceedings?  

## EndNote 20, EndNote 21 and EndNote 2025

- https://support.alfasoft.com/hc/en-us/articles/360018135798-De-duplication-of-references-in-EndNote (latest change 22-4-2025)
- https://endnote.com/product-details/compare-previous-versions : Deduplication by DOI and/or PMCID

## SRA: Systematic Review Accelerator / TERA /dedupe-sweep
- https://sr-accelerator.com/#/deduplicator
- code: https://github.com/IEBH/dedupe-sweep
- data files: https://github.com/IEBH/dedupe-sweep/tree/master/test
- publication: Forbes, C., Greenwood, H., Carter, M. et al. Automation of duplicate record detection for systematic reviews: Deduplicator. Syst Rev 13, 206 (2024). https://doi.org/10.1186/s13643-024-02619-9 https://systematicreviewsjournal.biomedcentral.com/articles/10.1186/s13643-024-02619-9#availability-of-data-and-materials 
- Upgraded in TERA: https://tera-tools.com/ Has th deupliator been changed in TERA?

## BIG SET

subject (portal vein thrombosis) was chosen after reading https://journals.plos.org/plosone/article?id=10.1371/journal.pone.0071838

## Other deduplication programs

### bib-dedupe

- github: https://github.com/CoLRev-Environment/bib-dedupe
- publication: https://joss.theoj.org/papers/10.21105/joss.06318
- documentation: https://colrev-environment.github.io/bib-dedupe/index.html
- data files: https://github.com/CoLRev-Environment/bib-dedupe/tree/main/data These are files which are also used in our ValidationTest (ASYSD_*, SRA2_*)
- results: https://github.com/CoLRev-Environment/bib-dedupe/blob/main/output/current_results.md
- Authors are compared based on first letters (a.o. Chinese authors) 

### deduplicate.it
Program: https://deduplicate.it/ 
Publication: https://journals.sagepub.com/doi/10.1177/18911803261484937
GitHub: https://github.com/dpurkarthofer/deduplicate.it
Zenodo: https://github.com/dpurkarthofer/deduplicate.it

The algorithm is based on DOI and title and doesn't look that interesting, but:
- several formats of input files
- several formats of output file? See Github README
- can deduplicate more than 2 files? (but alphabetical order, so careful with old + new records)
- reporting which records were merged or not merged (same DOI but different titles)
- PRISMA
- web program (PHP) and Python script: are these independent?



## Make a command line version

## Depression
----------
- IF (but only then) there are other files where the PY has been put into the pages field: replace the pages field with null.
  If this is done, then the truth file should be adapted?
  Check on BIG_SET and subset of other files: no cases found
- "Brain research" with its sections can be solved: regex like "Brain Res.*Brain Res.*"?

## DOIs: abnormal cases

- additions to base DOI
  - eLife has DOI's for different sections: http://dx.doi.org/10.7554/eLife.06487.001 (in SRSR Human)
  - PLoS ONE has DOIs for figures: https://journals.plos.org/plosone/article/figure?id=10.1371/journal.pone.0094853.g001 (in SRSR Human)
- shortDOI: https://shortdoi.org
  - the shortdoi for 10.1016/j.appet.2008.11.008 is https://doi.org/d39x9c
  - the shortDOI Service at https://shortdoi.org only creates (or returns existings) shortDOIs. No option found to return the original DOI.
  - TODO: should DedupEndNote handle shortDOIs? And how?: 
  	- a shortDOI can never be equal to a real DOI. In DeduplicationService::compareStartPageOrDoi sufficientDois should be true only if 
  	  both are not empty AND (both are of the same type (shortDOI|realDOI))

## Logback properties
Logging configuration is spread over
- logback-spring.xml
- application(...).properties
You can use in the logback-spring.xml:
```
  <springProfile name="dev | prd">
    ...
  </springProfile>
```

## Multipart data upload and download
https://www.baeldung.com/spring-streaming-multipart-data

# Version 1.1.8
- doctor
- look into the bin/merge-pr.sh of the soop_web_wp project
  - but first setup matt's code-review?
- mattpocock-skills:improve-codebase-architecture
 
======================
What the repo looks like today
- (Historical, before #84/#85: there was no CI. A workflow in .github/workflows/ now runs verify and the tests.)
- There is no PR template.
- main isn't protected, and "delete branch on merge" is off.
- All three merge types are allowed: merge commit, squash and rebase.

Steps to make PRs the default
1. Write the workflow into CLAUDE.md. A short "Workflow" section would say:
 - one branch per issue, created from main;
 - no direct commits to main;
 - the PR description contains Closes #n;
 - /mattpocock-skills:code-review runs on the PR before it's merged;
 - merging happens on GitHub;
 - I never commit or push unless asked, which your memory already says.
2. Pick a branch name format. Your branches so far are feature names such as design and zotero. I'd suggest <issue-number>-<slug>, for example 81-duplicate-matcher. You'd
 stop using design as a long-lived branch.
3. Pick a merge type. This is the decision with side effects, see below.
4. GitHub settings, which only you can change in the UI:
 - turn on "Automatically delete head branches";
 - optionally turn on branch protection for main that requires a PR. It's off today, so nothing stops a direct push, even by mistake.
 - Without CI there are no required checks to add, so a PR only gives you review and history. A small workflow running ./mvnw test -Punit-tests would make PRs much more
   useful. That is a separate issue.
5. Add .github/pull_request_template.md. It would have Closes #, a verification section and a docs-updated checklist. The mattpocock-skills:pr skill writes PR bodies, and I
 can use it with that template.
6. Optionally add a short docs/agents/ note on PRs. issue-tracker.md has "PRs as a triage surface: no". That is about external PRs becoming feature requests, so I'd leave
 it as no.

Related things to watch
- Plan files: CLAUDE.md names .plans/ files by the commit time of the plan's execution. With squash merges, that time is the merge time and not the original commit time. If
you squash, change the naming rule to the PR merge time. With merge commits, the rule still works.
- CITATION.cff is regenerated on every build. Its date-released changes each day, and it's tracked. It blocked git checkout main earlier today. In a PR workflow that dirty
file lands in every PR. Options are to commit it only at release time, or to stop tracking it. Also, CLAUDE.md says the file is citation.cff in lowercase, but git tracks
CITATION.cff. That case mismatch may bite on Windows.
- .claude/settings.local.json is tracked. It shows as modified in every session. A local settings file normally belongs in .gitignore. Your shared .claude/settings.json is
still untracked.
- Release workflow: CLAUDE.md says to bump pom.xml, build, commit pom.xml and CITATION.cff, then add the changelog.html entry manually. Decide whether the bump happens in a
feature PR or in a separate release PR, and when the changelog.html entry is written. Your memory says the CL.txt changelog draft goes to a GitHub issue and never to
git. That fits a PR flow, and I'd keep it.
- Attribution: PR descriptions would end with the 🤖 Generated with Claude Code line, per the attribution rule in this session.

I'd decide the merge type and branch name format first, since the others follow from them. For a solo repo with a readable history I'd suggest a merge commit (--no-ff),
because it matches your history today and doesn't change the plan-file naming rule. Squash gives a shorter history but loses the per-step commits.

Do you want me to draft the CLAUDE.md Workflow section and the PR template? I'd show them to you before writing, and I wouldn't commit them. And which merge type do you
prefer?
===================
https

Q1: ok
Q2: VPS with root, Ubuntu 22.04.5 LTS
Q3: leave the setup alone
Q4: yes, but I don't know whether we can make a backup
Q5: yes (both)
Q6: yes. Question: will this mean that for the https connection users will NOT have to provide a port number

BTW: There is a daily backup via Plesk at 12.00AM
Q7: There is an A-record. The firewall page of STRATO says that ports 443 and 80 exits. But when i try to reach dedupendnote.nl with these port numbers in a browser, i et the message that they are unreachable.
Q8: ok
Q9: ok
Q10: ok

Before answering q11 and latr questions:
I think i have used previously iptables with the command
sudo iptables -t nat -A PREROUTING -p tcp --dport 80 -j REDIRECT --to-port 9777
but the command: 
 sudo iptables -t nat -L
shows a screen with looks as if it only contains (column) headers, no lines with 9777 a.o.
Will these changes to iptables have to be reverted?

Q11: ok
Q12: (a) no, (b) nothing exists yet, (c) the plesk panel works
Q13: ok

Q14: if you mean by "checking the DNS record" the admin screens of STRATo (not a Plesk panel): there is NO www.dedupendnote.nl. The Plesk panel had no websites or domains. Ok for skip www
Q15: Ok
---------------
Release 1.1.8
- pom.xml: version number
- changelog.html:
  - at 1.1.7: add that this version has not been released at http://dedupendnote.nl:9777
  - 1.1.8:
    - https://dedupendnote.nl at last, the older http://dedupendnote.n;:9777 is still available but will be removed in the near future
	
- details.html
  - section For developers: there are more relevant files
  
==================
## What I learned today: save to this project?
At \\wsl.localhost\Ubuntu\home\geert\git\soop_web_wp\docs there is a What I learned today file which should be part of home project / LLM wiki?

### The Home Repo
See Matt Pocock: https://www.aihero.dev/the-home-repo-pattern

Matt Pocock has written on the Home Repo in https://www.aihero.dev/the-home-repo-pattern (including even a grilling prompt if you want to set up your own Home Repo). This looks very interesting to me, but there is one thing which may be a (personal) problem.
- One project (DedupEndNote) has always been developed on a Windows 11 PC in C:\Users\geert\git\DedupEndNote-1
- A more recent project (soop_web_wp) has been developed under WSL on the same PC: \\wsl.localhost\Ubuntu\home\geert\git\soop_web_wp
I really like the WSL way and I think it offers a number of advantages. For the second project VS Code and Claude Code have been set up satisfactory. The only thing missing up to now is a desktop program voor Github (Github Desktop), but not sure if this should be considered a problem.
I think that it would be best to create all projects (including the new home repo) in the same way.
Can you advise on this?
==================
/wayfinder Working on issue #137 I have written some information under "Preliminary analysis". Some of the things which are apparent:
- we don't have a (easy) way to see what the different parts of our deduplication algorithm contribute to the global result "these 2 bibliographicItems are duplicates" or to the intermediate results "these 2 bibliographicItems which up to step X-1 are duplicates, are also duplicates according to step X". Let's concentrate for now on the different steps within each of the steps. For instance the DefaultJournalComparisonService::compare. There is a comparison by JaroWinkler Similarity, and then with possibly 3 patterns. We do not know how often each of these patterns matches in case of duplicates.
There has been done some preliminary work with the MemoryAppender, TraceLogCapture, and the sprinkled log.traces within the relevant functions.

- we probably don't have a easy way to compare 2 alternatives for a certain step or for a part of a step. As an example of a part of a step: consider another pattern used to compare journals in step 4.

Both cases concern pluggability of some functions, and analysis of results and log files (?)
There is some code to experiment with alternative implementations.
Log files can probably not be used as such: there is a rolling log file, the size of an individual log file is probably to small to capture all input (take e.g. BIG_SET validation file), the choice and names of these log files  probably would have to be determined within the (test/experiment) code, the format of the log files should consider the later analysis.
Analysis of the log files (with the tracing messages) should be possible? External programs may be necessary for the analysis (Exel, relational database, ...)

Complicating factors:
- there are some open issues which partly overlap with the above?
- the latest architecture review at @docs/architecture-review-2026-11-12.html is still open, only candidate 2 has been handled. Some of the other candidates may overlap or interfere with the above.

This is quite a big story, and there are a fair amount of open issues (and some overlap with this story). And we want to make a new release.
Please advise.
------------
The current program in its default form deduplicates the bibliographic items of an input file, with intermediate results as (1) bibliographic item x IS a duplicate of bibliographic item Y or (2) IS NOT a duplicate of any bibliographic item. So it uses a binary decision. One possible alternative would be to add as outcome: (3) bibliographic item X is probably / possibly a diplicate of bibliographic item Z (or even use diferent levels of probability). The user 

Within LLMs decision models like Jev or Laya are a recent addition. The Noul (YesNoQuestion) outcome type is comparable with the outcome of our DuplicateMatcher::areDuplicates method. If we would expand the program so that e.g. the Mark Mode could  also say if 2 bibliographic items are probably duplicates of each other, then this would be comparable to the Score outome type of those decision models.
In this sense these decision models could be an interesting alternative implmentation to examine.
However: the number of pairs of bibliographic items that we will have to offer to the models could be prohibitive (too expensive with Jev, too slow for Laya). But most of the possible pairs within that Cartesian product are a clear waste of effort: a preprocessing comparison could weed them out (e.g. if year of publication is more than 1 year apart).
Do you think we should research these decision model for this project?
