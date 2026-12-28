.DEFAULT_GOAL := help

# Planning Department (mahplan), a department made from orgpedia/template.mahdept (its spec.md §G4).
# Everything works from import/pdfs.txt: the list targets write it (or a person does, in a trial), the rest read it.
#   nightly:  make install, make import, make daily (or make weekly), make push_hf; git is the workflow's or a person's
#   full:     make import ALL=1, make flow export push_hf, then git add, git commit
#   trial:    make import flow export                    (import/pdfs.txt written by hand)
# The targets say briefly what they did (make flow: how far it is and about how long is left, when run in a terminal);
# QUIET=1 silences that, leaving the errors.

dept := mahplan
kind := department
# a department of June 24, 2026: the code it was made out of (department.yml's parent; orgpedia/doc mahgrs.md §W19):
# make import ALL=1 takes its lists and its paid answers (read only)
parent := $(shell sed -n 's/^parent: *//p' department.yml)

# credentials and settings (GOOGLE_CLOUD_PROJECT, DOCFLOW_BATCH_BUCKET, HF_TOKEN…), never committed; see env.example
ifneq (,$(wildcard .env))
include .env
export
endif

# --no-sync: keep the environment created by `make install`
run := uv run --no-sync

# The HuggingFace dataset the records and the PDFs come from, and the results go to, at the same paths as LFS/mahGRs/
# (orgpedia/doc specs/mahgrs.md §W6). hf is huggingface_hub's command; HF_TOKEN (.env) is read by it.
HF_DATASET ?= Orgpedia/mahGRs
# hf's own adverts for its tools, and its line a file: left out
export HF_HUB_DISABLE_UPDATE_CHECK := 1
export HF_HUB_DISABLE_PROGRESS_BARS := 1
# DATASET_FROM=<folder>: a copy of the dataset on this disk, read in place of HuggingFace's (the PDFs it lacks are fetched)
from := $(if $(DATASET_FROM),--dataset "$(DATASET_FROM)")
# a status line, in a recipe's shell: echo, or nothing with QUIET=1
QUIET ?=
export QUIET
say := $(if $(QUIET),:,echo)

# in the order they run (the template's decision 40: named for what they do): build_glossary_ and translate_ read
# build_doc_'s output (their input/govdoc/), translate_ the lists build_glossary_ makes (input/data/, the pinned
# versions). make flow runs each task's default target, which makes everything the tasks after it read
tasks := build_doc_ build_glossary_ translate_
# make review TASK=<task>: which task's review make review opens
TASK ?= build_doc_

.PHONY: help import_new import_all arrange daily weekly read titles report install upgrade dev size update_from_copier restamp list_recent list_all list_text_all pull_common pull_hf import input flow accept estimates warmup_studio thumbnails pages review scorecard export output prune push_hf clean_images clean_pdfs check studio

help:
	$(info Please use 'make <target>', where <target> is one of)
	$(info )
	$(info   install       the environment (uv sync): the code at the commits uv.lock records; the keys checked (from .env or the)
	$(info                 environment: GitHub's secrets), and Tesseract)
	$(info   import        what is new: the crawler's records, the GRs not done yet (at most DAILY_OCR_PAGES=500 pages by OCR),)
	$(info                 their PDFs, and what the runs before made that is not here; ALL=1: every GR and every result)
	$(info                 stops when anything cannot be fetched)
	$(info   daily         after import: the new GRs read, titled, put in their collections, their pictures and the)
	$(info                 department's pages made; says what is not finished. Nothing from or to the dataset, no git)
	$(info   weekly        instead of daily, once a week: the same, and every page again, for the other departments' new GRs)
	$(info   push_hf       the results to the dataset, in one commit, never replacing a file there by less; DRY=1: only said)
	$(info   upgrade       the code uv.lock pins (by tag: docflow, mahdept), then what it would run again and the samples)
	$(info   dev           the local checkouts of the code over the pinned one, for building it (make install undoes it))
	$(info   update_from_copier  the template's files, depts.yml's settings, the code's release (copier update), then the values)
	$(info                 (commit first: copier needs a clean repo; one target with upgrade once both settle))
	$(info )
	$(info The steps of these, and the rest:)
	$(info   read, titles, pictures, pages, report    make daily's, in order)
	$(info   list_recent   import/pdfs.txt: the department's GRs on HF of the current and the last month (its index))
	$(info   list_all      import/pdfs.txt: every GR of the department on HF (its index, pdfs/$(dept)/$(dept)_index.tsv))
	$(info   list_text_all import/pdfs.txt: only the GRs whose PDF is all text, by the crawler's pdfinfo: no scans, no image)
	$(info                 pages, no old fonts; for a run with no OCR; set ocr: none in department.yml for it)
	$(info   pull_common   the other departments' sheets and scorecards (from HF))
	$(info   pull_hf       what import/pdfs.txt lists, from the HF dataset Orgpedia/mahGRs into LFS/mahGRs/: the PDFs')
	$(info                 months; and the department's results not here: the GovDoc files of those months, its paid)
	$(info                 answers, lists and reports' rows)
	$(info                 by the index: a month's few GRs by range requests, else its zip; each checked by its SHA-1)
	$(info                 (PDFS_FROM=<folder>: the PDFs that folder has, linked when their SHA-1 agrees, copied with PDFS_COPY=1;)
	$(info                 the rest listed and not fetched, unless PDFS_FETCH=1; DATASET_FROM=<folder>: everything but)
	$(info                 the PDFs from a copy of the dataset on this disk)
	$(info   arrange       LFS/ into import/ (the listed PDFs checked by SHA-1, unique by content; the infos; the data) and export/)
	$(info                 (the tasks' earlier GovDoc files and paid answers); each task links its own input/ in make flow)
	$(info   restamp       the GovDoc files moved to chains on the output, no step run (before flow, after an update))
	$(info   flow          run every task, each making all the next one reads: $(tasks))
	$(info                 (not while department.yml has a setting not decided: null); Gemini is never called: a task)
	$(info                 says what waits and its cost, and make -C flow/<task> batch sends it (paid))
	$(info                 (it says first how long it will take, and asks over ASK_OVER=30m; SKIP=<task> leaves one out))
	$(info   accept        TASK=<task> STEPS=a..b: a change known not to reach those steps recorded as met, nothing run)
	$(info   estimates     each task's rates for make flow's estimate refitted from its run logs)
	$(info   review        open what to review in the browser: build_doc_'s scorecard in Studio; TASK=build_glossary_:)
	$(info                 the candidate names; TASK=translate_: the pilot's page; runs nothing)
	$(info   warmup_studio build_doc_'s page images rendered for Studio in advance, the GRs from FROM=2020 on)
	$(info   thumbnails    page 1 of each GR's PDF as a small picture, docs/t/; PDFS_FROM=<folder>: the PDFs not here)
	$(info   pages         the GRs' web pages in docs/, linked to the other departments' GRs by their published facts)
	$(info   scorecard     build_doc_'s scorecard again (make flow makes it): flow/build_doc_/review/setup/scorecard.html)
	$(info   export        each task's new GovDoc files moved to export/<task>/ and linked; status records and issues)
	$(info   prune         the GRs taken off the dataset (by its index): what each task made of them, listed; APPLY=1 removes)
	$(info                 them for good (status records, GovDoc files, edits); push_hf then drops them from the zips)
	$(info   clean_images  the page images sent to IndicOCR (flow/build_doc_/logs/, and its workspace), after push_hf and git commit)
	$(info   clean_pdfs    the PDFs and import/pdfs.txt (not while build_doc_ has failed GRs); build_doc_ then waits)
	$(info                 for make import ALL=1; translate_ runs without them: make -C flow/translate_)
	$(info   check         the samples against what is expected of them; every department.yml setting decided)
	$(info   studio        Studio on build_doc_'s files, at its documents; edits go to flow/build_doc_/conf/)
	$(info )
	$(info Check the makefile to know exactly what each target is doing.)
	@echo # dummy command

# The keys the runs need, from .env (every target after this reads it) or from the environment (GitHub's secrets): the
# dataset's, IndicOCR's and, for its images, Modal's. Without Google's credentials only the titles are not asked
keys := HF_TOKEN OCR_API_KEY MODAL_TOKEN_ID MODAL_TOKEN_SECRET
google := $(or $(GOOGLE_APPLICATION_CREDENTIALS),$(HOME)/.config/gcloud/application_default_credentials.json)
install: pyproject.toml
	@missing="$(strip $(foreach k,$(keys),$(if $($(k)),,$(k))))"; test -z "$$missing" || \
	  { echo "install: not set: $$missing (in .env, made from env.example, or in the environment)"; exit 1; }
	@command -v tesseract > /dev/null || { echo "install: no tesseract (brew install tesseract tesseract-lang; apt install tesseract-ocr tesseract-ocr-mar)"; exit 1; }
	@tesseract --list-langs | grep -qx mar || { echo "install: tesseract has no Marathi (brew install tesseract-lang; apt install tesseract-ocr-mar)"; exit 1; }
	uv sync
	@test -f "$(google)" || echo "install: no Google credentials here ($(google)): the new GRs' titles will not be asked"

# The code is imported (template spec §G1a): docflow and GovDoc from orgpedia/doc, mahdept from template.mahdept,
# pinned by tag in pyproject.toml (from copier.yml) and by commit in uv.lock (committed). A new release reaches the repo
# by update_from_copier; upgrade then takes the code the lock pins, shows what would run again, checks the samples.
upgrade:
	uv sync
	$(run) make -C flow/build_doc_ explain
	$(MAKE) check

# For building the code: the local checkouts (../../doc, ../template.mahdept) installed over the pinned code, so a change
# there is live at once. Nothing is committed by it; make install puts the pinned code back. A run made this way is
# not repeatable from the lock: release (tag) the code before the run whose results are kept.
dev:
	uv pip install --no-deps -e ../../doc/packages/govdoc -e ../../doc/packages/docflow -e ../../doc/packages/studio \
	  -e ../template.mahdept/packages/mahdept

# The template's copied files and this department's settings (department.yml, from the template's depts.yml, its
# spec decision 36): copier's three-way merge keeps what is the repo's own and marks a conflict in the file. Then each
# task's conf/values.yml from department.yml. Kept apart from upgrade (the code) until the two settle into one target.
update_from_copier:
	@test -z "$$(git status --porcelain)" || { echo "$@: commit or stash first (copier update needs a clean repo)"; exit 1; }
	copier update --trust --defaults
	uv sync
	$(run) mahdept values

# The records and the PDFs always come from the dataset, into LFS/mahGRs/ at its own paths (the template's decision
# 55, orgpedia/doc import.md 1.1): infos/<dept>/<kind>/<YYYY>.jsonl, six kinds; the PDFs packed a month to a zip,
# pdfs/<dept>/<YYYY-MM>.zip (<name>.pdf inside, stored), with pdfs/<dept>/<dept>_index.tsv giving each PDF's zip, first
# and last byte, size and SHA-1. A list target fetches the department's index and lists the GRs its zips hold (the
# index says what the dataset has, even where a copy of the hfinfos is behind): getting the PDFs is the crawler's job,
# not this repo's (a trial's list is written by hand). pull_hf fetches the infos of every department the list names,
# then mahdept pull reads each one's index at the dataset's commit of the moment and brings every listed PDF not here:
# a month's few by range requests on its zip, else the whole zip, each checked against its SHA-1, and the tasks'
# GovDoc files of only the months export/ lacks one of. A GR the index does not name is not on the dataset:
# make import lists it in import/src/missing.txt. make import puts each PDF in import/pdfs/<dept>/<YYYY-MM>/ (checked
# again) and copies the infos into import/infos/<dept>/, a file each (import/ holds files, never a link to a folder:
# docflow.md §N25). make pull_hf PDFS_FROM=<folder>: the listed PDFs that folder already has (at the dataset's paths,
# without the department, or by name) are linked into LFS/mahGRs/pdfs/<dept>/<YYYY-MM>/ when their SHA-1 is the
# index's; with PDFS_FROM nothing is fetched (a PDF not there fails the pull) unless PDFS_FETCH=1; PDFS_COPY=1 copies
# instead of linking (else the folder must stay). DATASET_FROM=<folder>: a copy of the dataset on this disk, or of a part
# of it (pdfs/<dept>/<dept>_index.tsv, revision.txt, infos/<dept>/<kind>/, and what else it has at the dataset's paths),
# read in place of HuggingFace's.
list_recent list_all:
	@test "$(kind)" != trial || { echo "$@: a trial's import/pdfs.txt is written by hand"; exit 1; }
	@$(say) "$@: the department's index (pdfs/$(dept)/$(dept)_index.tsv) from $(or $(DATASET_FROM),$(HF_DATASET))"
	@$(run) mahdept pull --index-only $(from) $(if $(QUIET),> /dev/null)
	@$(run) mahdept list --$(subst list_,,$@) $(if $(QUIET),> /dev/null)

# only the GRs whose PDF is all text, by the crawler's pdfinfo (mahgrs.md §W17): the scans, the PDFs with image pages or
# old fonts and those with no pdfinfo wait for a later run. The hfinfos and the pdfinfos fetched from the dataset
list_text_all:
	@test "$(kind)" != trial || { echo "$@: a trial's import/pdfs.txt is written by hand"; exit 1; }
	@$(say) "$@: the department's index and pdfinfos from $(or $(DATASET_FROM),$(HF_DATASET))"
	@$(run) mahdept pull --index-only $(from) $(if $(QUIET),> /dev/null)
	@$(run) mahdept fetch infos $(from) $(if $(QUIET),> /dev/null)
	@$(run) mahdept list --text-all $(if $(QUIET),> /dev/null)

pull_hf:
	@test -f import/pdfs.txt || { echo "pull_hf: no import/pdfs.txt (make list_all or list_recent; a trial's by hand)"; exit 1; }
	@$(run) mahdept fetch infos results --all $(from)
	@$(run) mahdept pull $(from) $(if $(PDFS_FROM),--from "$(PDFS_FROM)") $(if $(PDFS_COPY),--copy) $(if $(PDFS_FETCH),--fetch)

# Every other department's sheets (with their corrections) and scorecard, so a name or sentence another department has
# translated is taken, not paid for again (orgpedia/doc mahgrs.md §W15), and the scorecard compares (docflow.md §N19);
# and their GRs' facts, for the pages. make arrange links them into import/
pull_common:
	@$(run) mahdept fetch others --all $(from)

# Everything a run needs, from the dataset, the first thing of a night (the person, December 28; mahgrs.md §W23): make
# daily and make weekly then fetch nothing. What is new is worked out here: the department's index and the crawler's
# records; the GRs not done yet (no status record, or not done or skipped), newest first, whole GRs while the new ones'
# pages by OCR (the pdfinfo's estimate) fit in DAILY_OCR_PAGES. Then their PDFs alone (range requests), and what the
# earlier runs made that is not on this machine (mahdept fetch results: all of it on one that starts empty, nothing on
# the one of the last run). The night's GRs are left in import/src/daily.pdfs.txt, for make daily, with those of a daily
# that stopped before its end; import/pdfs.txt is again the whole list. ALL=1, or a trial: everything import/pdfs.txt
# lists (every GR of the department; a trial's by hand), to run all of it again (make flow). Any failure stops it.
DAILY_OCR_PAGES ?= 500
import: $(if $(filter trial,$(kind)),import_all,$(if $(ALL),list_all import_all,import_new))
import_all:
	@$(MAKE) --no-print-directory pull_hf
	@$(MAKE) --no-print-directory pull_common
	@$(MAKE) --no-print-directory arrange

night := import/src/daily.pdfs.txt
import_new:
	@test ! -f import/src/pdfs.all.txt || mv import/src/pdfs.all.txt import/pdfs.txt  # an import stopped half way
	@mkdir -p import/src; test ! -f $(night) || mv $(night) import/src/daily.left.txt  # no list for make daily until this ends
	@$(run) mahdept pull --index-only $(from) > /dev/null
	@$(run) mahdept fetch infos others $(from)
	@$(run) mahdept list --todo --max-ocr-pages $(DAILY_OCR_PAGES) > import/src/daily.list.txt; rc=$$?; cat import/src/daily.list.txt; exit $$rc
	@trap 'mv import/src/pdfs.all.txt import/pdfs.txt' EXIT; \
	if test -s import/pdfs.txt; then \
	  $(run) mahdept fetch results $(from) && $(run) mahdept pull $(from) && \
	  $(MAKE) --no-print-directory arrange > import/src/daily.import.log || exit 1; \
	fi; \
	touch import/src/daily.left.txt; sort -u import/pdfs.txt import/src/daily.left.txt > $(night) && rm import/src/daily.left.txt

# LFS/ into import/ (the listed PDFs, checked against the index's SHA-1 and unique by content; the infos) and into
# export/ (the tasks' earlier GovDoc files and paid answers, out of their zips); the flow's data. The tasks link their
# own input/. A dataset in the old layout (no index) is refused, with what to pull.
arrange:
	$(run) mahdept import
	$(run) mahdept data
input: arrange  # the old name (a repo made before November 18)

.PHONY: $(addprefix flow/,$(tasks))
# the GovDoc files of build_doc_ and translate_ moved to chains on the output (orgpedia/doc docflow.md §P7): no step
# run, nothing paid; a step that runs again and makes the same output then re-runs nothing after it. Before make flow,
# after update_from_copier; run again it changes nothing
restamp:
	$(run) make -C flow/build_doc_ restamp
	$(run) make -C flow/translate_ restamp

flow: $(addprefix flow/,$(tasks))
# SKIP=<task> (or several, spaced): left out of this run, nothing recorded; the next run asks again (decision 52)
$(addprefix flow/,$(tasks)):
	@if echo " $(SKIP) " | grep -q " $(notdir $@) "; then echo "$@: skipped (SKIP)"; else $(run) make -C $@; fi

# make accept TASK=<task> STEPS=a..b: a change known not to reach those steps' output recorded as met, nothing run
# (orgpedia/doc docflow.md §P26d); make estimates: each task's rates refitted from its run logs (§P26e)
accept:
	@test -n "$(TASK)" || { echo "make accept TASK=build_doc_|translate_ STEPS=a..b"; exit 2; }
	$(run) make -C flow/$(TASK) accept STEPS=$(STEPS)

estimates:
	$(run) make -C flow/build_doc_ estimates
	$(run) make -C flow/translate_ estimates
flow/build_glossary_: flow/build_doc_
flow/translate_: flow/build_glossary_

# The night's run, after make import (orgpedia/doc mahgrs.md §W23): its steps are targets of their own, called in order.
# Nothing is fetched from the dataset nor sent to it, and no git (the person's rules, December 23 and 28); OCR and the
# titles go to their services, paid. A GR whose OCR or title is not back does not hold up the others: it is said at the
# end (report) and taken up by the next night's import.
#   read      build_doc_ on the night's GRs: no OCR batch costing more than DAILY_OCR_PAGES pages would (a guard against a
#             mistake), DAILY_WAIT at most for the batches; then build_glossary_: its lists, each new GR's collections
#             (the schemes and institutions its title or subject names); the text grades (import/src/daily.grades.tsv: the
#             amber and red GRs, for review)
#   titles    a title for the new GRs whose portal title is no use (by batch, about $$0.0002 a GR; refused over
#             DAILY_TITLES_DOLLARS), put in the lists
#   pictures  page 1 of each new GR
#   pages     the department's pages, linked to the other departments' GRs by the facts make import fetched
#   report    one line, "daily: ...", and what is not finished
# weekly: instead of daily, once a week: the pages made again even when the department has no new GR, since another
# department's new GR may cite one of its own
DAILY_WAIT ?= 30m
DAILY_TITLES_DOLLARS ?= 0.25
daily:
	@test -f $(night) || { echo "daily: make import first (it works out what is new)"; exit 1; }
	@rm -f import/src/unfinished.txt
	@if test -s $(night); then $(MAKE) --no-print-directory read titles pictures pages report; else echo "daily: nothing to read"; fi

weekly:
	@test -f $(night) || { echo "weekly: make import first (it works out what is new)"; exit 1; }
	@rm -f import/src/unfinished.txt
	@if test -s $(night); then $(MAKE) --no-print-directory read titles pictures; fi
	@$(MAKE) --no-print-directory pages report

read:
	@$(run) make -C flow/build_doc_ BATCH_WAIT=$(DAILY_WAIT) QUIET=1 \
	  MAX_COST=$$(awk 'BEGIN {printf "%.2f", $(DAILY_OCR_PAGES) * 0.0004 + 0.05}')
	@$(run) make -C flow/build_doc_ export QUIET=1 > /dev/null
	@$(run) make -C flow/build_glossary_ flow QUIET=1
	@$(run) make -C flow/build_glossary_ export QUIET=1 > /dev/null
	@$(run) mahdept grades > import/src/daily.grades.txt

titles:
	@$(run) make -C flow/build_glossary_ batch_titles MAX_DOLLARS=$(DAILY_TITLES_DOLLARS) QUIET=1 || \
	  echo "the titles not asked" >> import/src/unfinished.txt
	@$(run) make -C flow/build_glossary_ export QUIET=1 > /dev/null

pictures:
	@$(run) mahdept thumbnails || echo "a picture not drawn" >> import/src/unfinished.txt

report:
	@n=$$(grep -c . $(night)); \
	for f in failed waiting; do test ! -s flow/build_doc_/$$f.txt || \
	  echo "$$f: $$(sed 's/\.pdf.*//' flow/build_doc_/$$f.txt | head -20 | tr '\n' ' ')" >> import/src/unfinished.txt; done; \
	grep -o 'over the limit alone: .*' import/src/daily.list.txt >> import/src/unfinished.txt; \
	test ! -s import/src/unfinished.txt || { echo "not finished:"; sed 's/^/  /' import/src/unfinished.txt; }; \
	echo "daily: $$n GRs$$(test $$n -eq 0 || echo "; $$(cat import/src/daily.grades.txt)"); failed $$(cat flow/build_doc_/failed.txt 2>/dev/null | grep -c .), waiting for OCR $$(cat flow/build_doc_/waiting.txt 2>/dev/null | grep -c .)$$(test ! -s import/src/unfinished.txt || echo '; not all finished (above)')"
	@mv $(night) import/src/daily.done.txt; rm -f import/src/unfinished.txt

# build_doc_'s page images rendered in advance for Studio, the GRs from FROM on (default 2020): make warmup_studio FROM=2010
warmup_studio:
	$(run) make -C flow/build_doc_ warmup_studio $(if $(FROM),FROM=$(FROM))

# page 1 of each GR's PDF as a 200 px picture in docs/t/, a folder of its own (mahdept thumbnails --how-to-remove:
# out of the repo and its history); one already made is passed over. PDFS_FROM=<folder>: the PDFs not in the repo, read there
thumbnails:
	@$(run) mahdept thumbnails $(if $(PDFS_FROM),--pdfs "$(PDFS_FROM)")

# the GRs' web pages in docs/ (orgpedia/doc mahgrs.md §W20; mahdept.pages), linked to the other departments' GRs by what
# each published of them (its folder beside this one, else LFS/mahGRs/rows/<dept>/pages/, which make import fetches, with
# the crawler's archive.org records). Its own GRs' facts written to LFS/mahGRs/rows/$(dept)/pages/, for them and the
# dataset (make push_hf). Nothing paid, fetched, committed or pushed
pages:
	@$(run) mahdept pages || echo "pages: not all made" >> import/src/unfinished.txt

# what a person reviews, in the browser (the task's make review; nothing is run): build_doc_'s scorecard in Studio,
# or TASK=build_glossary_ (the candidate names), TASK=translate_ (the pilot's page)
review:
	$(run) make -C flow/$(TASK) review

# build_doc_'s scorecard again (make flow makes it, as the end of build_doc_'s make), beside every other department's
scorecard:
	$(run) make -C flow/build_doc_ scorecard

export:
	$(foreach t,$(tasks),$(run) make -C flow/$t export;)
output: export  # the old name

# export/ into LFS/ (mahdept push: each task's GovDoc files a zip a month of the GR's date, govdocs/<dept>/<task>/, and
# its paid answers a zip a month they were paid for, responses/<dept>/<task>/; stored, names sorted, times fixed, so an
# unchanged month is not uploaded again), then up, with the department's lists, in one commit (mahdept upload: the
# dataset has the old set or the new one, never a mix), and never a file there replaced by less: a machine that started
# empty has only some months, and adds to the dataset's own lists (mahdept.upload says what it compares). DRY=1: what it
# would upload, and the checks. It refuses while a task's output/
# holds a large file of its own (make export first). It must succeed before git commit (orgpedia/doc docflow.md
# §N12). Needs HF_TOKEN with write access.
# The GRs the crawler took off the dataset (an empty or corrupt PDF: no hfinfo success, or to_remove; orgpedia/doc
# docflow.md §N34 item 14): what build_doc_ and translate_ made of each, listed (a person's edits named apart); APPLY=1
# removes them for good, once a person has read the list. make push_hf then drops them from the zips and the indexes.
# Paid answers stay. Reads the department's index as make list_all or pull_hf fetched it (what the zips hold).
prune:
	@test -s LFS/mahGRs/pdfs/$(dept)/$(dept)_index.tsv || { echo "prune: no index in LFS/mahGRs/pdfs/$(dept)/ (make list_all first)"; exit 1; }
	@for t in build_doc_ translate_; do test ! -f flow/$$t/src/flow.yml || \
	  (cd flow/$$t && $(run) docflow prune src/flow.yml --infos "../../LFS/mahGRs/pdfs/$(dept)/$(dept)_index.tsv" $(if $(APPLY),--apply)) || exit $$?; done

# the repo's size guard (mahdept size): a staged file over 10 MB refused; a commit adding over 50 MB, a history over
# 700 MB said (orgpedia/doc mahgrs.md §W20)
size:
	@$(run) mahdept size

# output/collections/ (build_glossary_'s, mahgrs.md §L15.7) stays in git as plain files: both checks pass over it, as
# push_hf_all.py does (PENDING C6)
push_hf: size
	@test "$(kind)" != trial || { echo "push_hf: a trial never pushes"; exit 1; }
	@test -n "$(HF_TOKEN)$(DRY)" || { echo "push_hf: HF_TOKEN is not set (.env)"; exit 1; }
	@test -z "$$(find flow/*/output -path 'flow/*/output/collections' -prune -o -type f ! -name '*.status.json' ! -name set_aside.txt ! -name .DS_Store -print 2>/dev/null | head -1)" || \
	  { echo "push_hf: a task's output/ still holds files of its own (GovDoc files, lists): make export first"; exit 1; }
	$(run) mahdept push
	$(run) mahdept upload $(if $(DRY),--dry-run) $(HF_DATASET)

# Space, for running the departments one after another (after push_hf and git commit). clean_images: the page images
# sent to IndicOCR (flow/build_doc_/logs/deferred.jsonl.files/, about 0.6 MB a page) and build_doc_'s workspace on the
# OCR workspace API (<dept>-build_doc_, its images and batches; orgpedia/doc docflow.md §P11b), kept until the run is
# done; its answers are in responses/, and make flow renders a page's image again whenever it needs one. A workspace
# not deleted (a batch still running) is said, not a failure: the API deletes it after 7 days without activity. clean_pdfs: the PDFs (import/pdfs/, import/pdfs.txt,
# LFS/mahGRs/pdfs/<dept>/: links when pull_hf had PDFS_FROM, else the archives fetched and the PDFs taken out of them),
# not while build_doc_ has GRs failed or waiting for IndicOCR (flow/build_doc_/failed.txt: they need their PDFs). With
# import/pdfs.txt gone build_doc_ does not run (make import ALL=1 first): translate_ still runs in its own
# folder (make -C flow/translate_), reading build_doc_'s GovDoc files in export/, never the PDFs.
clean_images:
	cd flow/build_doc_ && uv run --no-sync docflow batch src/flow.yml --delete \
	  || echo "clean_images: build_doc_'s workspace not deleted (docflow batch src/flow.yml --delete, in flow/build_doc_)"
	rm -rf flow/build_doc_/logs/deferred.jsonl flow/build_doc_/logs/deferred.jsonl.files
	@$(say) "clean_images: the page images sent to IndicOCR removed"

clean_pdfs:
	@test ! -s flow/build_doc_/failed.txt || { echo "clean_pdfs: build_doc_ has GRs failed or waiting for IndicOCR" \
	  "(flow/build_doc_/failed.txt): make flow until none is left; they are read from their PDFs"; exit 1; }
	@for p in LFS LFS/mahGRs LFS/mahGRs/pdfs LFS/mahGRs/pdfs/$(dept) import import/pdfs; do test ! -L $$p || \
	  { echo "clean_pdfs: $$p is a link (it may lead to PDFs kept elsewhere): remove what it holds by hand"; exit 1; }; done
	rm -rf import/pdfs import/pdfs.txt LFS/mahGRs/pdfs/$(dept)
	@$(say) "clean_pdfs: the PDFs and import/pdfs.txt removed; before build_doc_ runs again: make import ALL=1"

check:
	$(foreach t,$(tasks),$(run) make -C flow/$t check;)
	@test -z "$$(find flow/*/output -path 'flow/*/output/collections' -prune -o -type f ! -name '*.status.json' ! -name set_aside.txt ! -name .DS_Store -print 2>/dev/null | head -1)" || \
	  { echo "check: a task's output/ holds files of its own, not to be committed: make export, then push_hf"; exit 1; }

studio:
	$(run) make -C flow/build_doc_ studio
