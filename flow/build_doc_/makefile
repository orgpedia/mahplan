# build_doc_ (was text_; the template's decision 40): a GR's PDF to its GovDoc file. `make` runs everything the tasks
# after it read (the flow, the GRs set aside, the tables' columns, the issues, the scorecard); `make review` opens
# Studio at the scorecard. The flow (src/flow.yml): input/pdfs/<YYYY-MM>/*.pdf -> output/*.pdf.govdoc.json.zst (the reports make each GR's
# export from it: mahdept.exports, review/tmp/exports/).
# The task keeps its own files, with no working store (orgpedia/doc docflow.md §N9): it reads only its folder, its
# input/ linked by make input (the PDFs and the portal's records in the repo's import/); a new GovDoc file is a file
# of its own in output/ until make export moves it to ../../export/build_doc_/ and leaves a link, which later runs read and
# write through; each GR's status record, output/<name>.status.json, is in git. Cloud Vision's answers are kept in
# responses/ (a link to ../../export/build_doc_/responses/, pushed to the dataset), unipdf's in cache/ (made again).
# Messages go to logs/info*.log, run logs to logs/run-*.jsonl. Every docflow command first writes conf/values.yml from
# ../../department.yml (mahdept values), and stops, saying what, while the department has a setting not decided (null).

# the repo's .env (credentials and settings), when there is one
ifneq (,$(wildcard ../../.env))
include ../../.env
export
endif

run := uv run --no-sync
$(shell mkdir -p logs)  # git-ignored, so a fresh clone has none; every target that runs docflow writes there
docflow := $(run) docflow
flow := src/flow.yml
# the machine's one Studio (orgpedia/doc studio.md §S8): make review asks it to open this task, starting it if none
# answers, for every department under STUDIO_ROOT (this repository's parent folder); the scorecard's links name it
STUDIO_PORT ?= 8810
export STUDIO_ROOT ?= $(abspath $(CURDIR)/../../..)
# make studio: a Studio of this task alone, which can run the flow again (r); on a port of its own
PORT ?= 8811

.PHONY: all values input listed sources import import_listed flow validate issues scorecard explain restamp accept estimates warmup_studio expect check export output repeats tables studio review

# everything, the files the tasks after it read included (the template's §G4a): the run, then the reports
# the issues, repeats and tables are steps of the flow (decision 52): make flow writes them; docflow validate left the
# run (the runner checks every file it saves): make validate checks files changed by hand
all: import flow scorecard

# the department's values the flow puts in (flow.yml: values), from department.yml
values:
	@$(run) mahdept values

# the task's input/, linked from the repo's import/ (make import fills it): every listed PDF, a link each, never removed
input: listed
	@$(run) mahdept inputs --task build_doc_

# the repo's list of GRs, import/pdfs.txt: gone after make clean_pdfs (the repo's), and then import, which reads the
# PDFs (its input/pdfs/ links lead nowhere), waits for make list_all pull_hf import, in the repo's folder; make flow
# runs without them when no step that will run needs one (sources, below)
listed:
	@test -s ../../import/pdfs.txt || { echo "build_doc_: no import/pdfs.txt (make clean_pdfs took the PDFs away):" \
	  "make list_all pull_hf import first, in the repo's folder; translate_ runs without them (make -C flow/translate_)"; exit 1; }

# make flow without import/pdfs.txt (make clean_pdfs took the PDFs away): it runs when no step that will run opens a
# PDF (docflow explain --needs-source: every page's shapes are in the GovDoc files, docflow.md §D4f), and otherwise
# stops naming the GRs whose PDF it needs (a new GR, a text step that runs again, a word fixed on a scanned page, a GR
# read before the shapes step): make list_all pull_hf import first (mahgrs.md §W18; the template's decision 50)
sources: values logs
	@test -s ../../import/pdfs.txt && exit 0; \
	need=$$($(docflow) explain $(flow) --needs-source 2>/dev/null) || exit $$?; \
	test -z "$$need" && { echo "build_doc_: no PDFs here, and none needed: the steps that will run read the GovDoc files"; exit 0; }; \
	echo "build_doc_: $$(echo "$$need" | wc -l | tr -d ' ') GRs need their PDF for this run (make clean_pdfs took the PDFs away):"; \
	echo "$$need" | head -20 | sed 's/^/  /'; \
	echo "  make list_all pull_hf import first, in the repo's folder; translate_ runs without them (make -C flow/translate_)"; exit 1

# without import/pdfs.txt there is nothing new to import (make, and so make flow at the repo's level, go on to the flow)
import: values logs
	@if test -s ../../import/pdfs.txt; then $(MAKE) --no-print-directory import_listed; \
	else echo "build_doc_: no import/pdfs.txt, nothing new to import"; fi

import_listed: listed values input logs
	$(docflow) import $(flow) > logs/info.import.log

# In a terminal, docflow run says on the screen how far it is and about how long is left (the summary goes to
# logs/info.log); QUIET=1 silences it. docflow run exits 1 when some files failed (failed.txt): the rest is kept, linked
# and checked, and the next make flow runs only what failed; any other error stops here.
#
# The paid rounds are docflow's (orgpedia/doc docflow.md §P11e): the pages IndicOCR reads go by batch, sent and
# collected by docflow run --batches (its ledger: batches.json, committed), the waiting GRs run again when their
# answers are back; it waits for batches BATCH_WAIT at most (a GR still waiting is in waiting.txt: make flow again
# collects it). Cloud Vision reads the pages the budget chose (budget_ocr, within cloud_vision_budget). Gemini is not
# in this task.
BATCH_WAIT ?= 2h
# before a run estimated longer than this, docflow run asks at a terminal (decision 52; unattended, it only logs it)
ASK_OVER ?= 30m
# MAX_COST=<dollars>: no batch sent that would cost more (its GRs wait); make daily sets it
MAX_COST ?=
flow: sources values logs
	$(docflow) run $(flow) --batches --batch-wait $(BATCH_WAIT) --ask-over $(ASK_OVER) $(if $(MAX_COST),--max-cost $(MAX_COST)) $(if $(QUIET),--progress off) > logs/info.log; \
	rc=$$?; test $$rc -ne 4 || { echo "flow: not started (estimated over ASK_OVER=$(ASK_OVER); the estimate: logs/info.log)"; exit 4; }; \
	test $$rc -le 1 || exit $$rc; \
	test $$rc -eq 0 || echo "flow: $$(wc -l < failed.txt | tr -d ' ') files failed (failed.txt; why: grep ERROR logs/info.log); make flow again runs only them"; \
	test ! -s waiting.txt || echo "flow: $$(wc -l < waiting.txt | tr -d ' ') GRs wait for a batch (waiting.txt): make flow again collects them"; \
	test ! -s failed_before.txt || echo "flow: $$(wc -l < failed_before.txt | tr -d ' ') more GRs failed in an earlier run (failed_before.txt: their status records)"

validate: values
	$(docflow) validate $(flow) > logs/info.validate.log

# every issue, one row each, with its page and details (make flow writes it, as the step issues_report; this, by hand)
issues: values
	$(docflow) issues $(flow) > logs/info.issues.tsv

# how the run went, for a person to read before committing: review/setup/scorecard.html (and .txt, .json), beside
# every other department's scorecard (the repos next to this one) and this one's last
scorecard:
	$(run) mahdept report scorecard --studio http://localhost:$(STUDIO_PORT)/

# the page images Studio shows rendered in advance, the GRs from FROM on (mahdept studio warmup), so a GR opens at once
# in make review; a GR already rendered is passed over without reading it
FROM ?= 2020
warmup_studio: values
	$(run) mahdept studio warmup --from $(FROM)

# the GovDoc files moved to chains on the output (orgpedia/doc docflow.md §P7): no step run, nothing paid, what explain
# says stays as it was; a step that runs again and makes the same output then re-runs nothing after it
# pdf_text's runs taken over by the steps that replace it (docflow adopt, once; nothing read or paid), then the
# files moved to chains on the output (docflow.md §P7, §P21)
# a change the person knows does not reach some steps' output (a step added before them, a setting that changes nothing
# here): their new stamps recorded as met, nothing run (orgpedia/doc docflow.md §P26d; decision 52); make flow then
# passes over them. STEPS=a..b (from a to b in the flow) or a,b. Wrong: docflow run --force <step> runs it again
accept: values
	@test -n "$(STEPS)" || { echo "make accept STEPS=a..b (the steps from a to b in src/flow.yml; or a,b)"; exit 2; }
	$(docflow) accept $(flow) --steps $(STEPS)

# the rates make flow's estimate is made with, fitted from this task's run logs into conf/estimates.yml (docflow.md
# §P26e); brought back into the template when a big run has measured them
estimates: values
	$(docflow) estimates $(flow) --update

restamp: values
	$(docflow) adopt $(flow) > logs/info.adopt.log
	$(docflow) restamp $(flow)

# what a run would do, step by step, counted (logs/info.explain.log has every file's)
explain: values
	$(docflow) explain $(flow) > logs/info.explain.log
	@awk 'NF && !/^f_/ {print $$1, $$2}' logs/info.explain.log | sort | uniq -c | grep -vE ' (skip|n/a)$$' || echo "nothing to run again"

# the GRs set aside, each with its reason (output/set_aside.txt: the rules in ../../department.yml, and the rows a
# person adds in conf/set_aside.txt), and how much of the text repeats (logs/repeats.txt). The glossary's candidates
# are build_glossary_'s (it makes them from this task's GovDoc files)
repeats:
	$(run) mahdept report repeats

# the tables' columns by kind (logs/tables.txt, review/tables/columns.tsv) (after make repeats: it reads output/set_aside.txt)
tables:
	$(run) mahdept report tables

# the samples (src/expected/<name>.yml) against the exports made from their GovDoc files (review/tmp/exports/)
expect: values
	$(run) mahdept expect

# the samples, and department.yml against flow.yml (the template's spec §G6)
check: values expect
	$(docflow) patterns $(flow)
	$(run) mahdept check

# the new GovDoc files moved to ../../export/build_doc_/ and linked; each GR's status record (output/<name>.status.json) and
# the issues (README.md, review/issue_counts.html) written (orgpedia/doc docflow.md §N12, §N14); and the GRs whose PDF
# is not read, ../../export/skipped.GR.txt, where a person writes the reasons (in git; kept when written again)
export: values
	$(docflow) export $(flow)
	$(run) mahdept skipped
output: export  # the old name

logs:
	mkdir -p logs

# The reviewer (orgpedia/doc: specs/studio.md): every file in output/, or fewer with
# DOCS=<file of doc ids, one a line>, DOC=<doc id> or DIR=<folder of GovDoc files>. Edits go to conf/.
studio:
	$(run) studio serve --port $(PORT) $(if $(DOCS),--docs $(DOCS)) $(if $(DOC),--doc $(DOC)) $(if $(DIR),--dir $(DIR))

# what a person reviews, in the browser: the machine's Studio opened at this task's scorecard, whose every cell and
# issue opens its GRs. Nothing is run (make first); the Studio stays for the next task and department (studio stop)
review:
	@test -f review/setup/scorecard.html || { echo "review: no scorecard yet (make, or make scorecard)"; exit 1; }
	STUDIO_PORT=$(STUDIO_PORT) $(run) studio open --page review/setup/scorecard.html
