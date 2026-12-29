# build_glossary_: the Department's Glossary and Translation Memory

(Named `lists_` until November 19: the template's decision 40. The folder is renamed with the release.)

**Version:** 0.6 (December 4: the names of schemes, projects and bodies from each GR's title and subject, orgpedia/doc `mahgrs.md` §L15, §W15e; the template's decision 54; not built). 0.5 (December 1, the template's decisions 52, released in v0.6.15: a flow of its own, `src/flow.yml`, its candidates and the glossary's and memory's sheets as report steps over build_doc_'s GovDoc files, each read once, when it changed; no status record a GR; `make flow`, `memory short` only when the memory's candidates changed). 0.4 (November 26: `make review` opens the machine's one Studio, `studio open`, orgpedia/doc `studio.md` §S8; the template's decision 45). 0.3 (November 21: no PDFs in `input/`, since the task does not process them; `make review` passes `PDFS_DIR` to Studio, `docflow.md` §N27 rule 10). 0.2 (November 19, built the same day: renamed build_glossary_; it makes its own candidates (the officers, the table cells, the copy lists) from build_doc_'s GovDoc files; its default target runs everything up to the batch and, once the answers are in, writes a new version; `make review` opens Studio at a page of the candidate names; §L1–§L4; decided, not built). 0.1 (November 19, 2026: the glossary and memory builders as a task of their own, orgpedia/doc `docflow.md` §N19 item 5; the template's decision 39) · @Mukund

**Builds on:** orgpedia/doc `specs/mahgrs.md` §W15 (the lists: sheets, versions, corrections, other departments' translations), `docflow.md` §N9 (a task reads only its own folder), §N19 and §N20 (a task's name and its two targets); the template's spec §G4a. The commands: `mahdept glossary …`, `mahdept memory …` (this repo's `packages/mahdept`), run in this folder.

## L1. What it does

It makes the department's glossary and translation memory from the GRs build_doc_ read:

1. **The candidates,** from build_doc_'s GovDoc files in its `input/`: the officers who sign and the posts they sign as (from the signature blocks), the table cells that recur, the names in the copy lists, and the sentences found in 10 GRs or more; the GRs set aside (build_doc_'s `output/set_aside.txt`) left out. Until November 19 the first three were made by build_doc_'s `mahdept report repeats` and `report tables` in its `review/`, and read from there.
2. **The reuse:** a name or sentence another department has translated is taken from its sheet, not asked again.
3. **The English of the rest,** by Gemini, by batch only, once its cost is agreed.
4. **The names** (not built; §L5): the schemes, projects, acts, organisations, committees and places in each GR's English title and Marathi subject, by Gemini, by batch only; joined into the department's names and abbreviations, accepted by rules or left for a person, and each GR's name ids for search.
5. **The versions:** the glossary of names (offices, posts, departments, places) compiled into the registry the flows pin (`registry/<version>.json`), and the memory (`memory/mr_en.tsv`, `memory/mr_en/<version>.json`).

## L2. The folder

| | |
|---|---|
| `input/` | links, a file each, made by `make input`: `govdoc/<name>.govdoc.json.zst` (each of build_doc_'s GovDoc files), `set_aside.txt` (build_doc_'s `output/set_aside.txt`), `sheets/<dept>/<list>/mr_en.tsv` and its corrections (each other department's, from the repo's `import/sheets/`; `names` and `abbreviations` among the lists), `infos/<month>.jsonl` (the portal's records, for the English titles; not built) |
| `src/flow.yml` | its flow (since v0.6.15, decision 52): `import_govdoc` over `input/govdoc/`, then the report steps `candidates` (`glossary_candidates_report`), `glossary` (`glossary_build_report`), `memory` (`memory_build_report`); a task of reports only: no layer written, no status record a GR, its rows (in `cache/`) holding each GR's build_doc_ hash, so an unchanged GR is passed over unread (orgpedia/doc `docflow.md` §P26f) |
| `conf/values.yml`, `conf/estimates.yml` | the department's settings, written from `department.yml` (`mahdept values`); the steps' rates for `make flow`'s estimate |
| `output/` | the lists: `glossary/`, `registry/`, `memory/`, `names/`, `abbreviations/` (the last two not built); a new file is a file of its own until `make export` moves it to `../../export/build_glossary_/` and leaves a link; `make import` takes them out of the dataset into `export/build_glossary_/` and links any missing here |
| `responses` | a link to `../../export/build_glossary_/responses/`: Gemini's answers for the names (`glossary_english/`), the sentences (`memory_english/`) and the titles and subjects (`names/`, not built), packed by month and pushed by `make push_hf` |
| `review/` | what a person reads: `glossary/officers.tsv`, `cells.tsv`, the copy lists (the candidates, rebuilt by every `make`), `glossary/top.tsv` (the most used names, to mark), the conflicts, `studio.yml` (Studio on the GovDoc files in `input/`), the names page `make review` opens; `review/tmp/` (the batch's waiting requests) not committed |

build_doc_ and translate_ link the versions they pin, a file each, from this task's `output/` (`input/data/registry/<version>.json`, `input/data/memory/<version>.json`).

## L3. Its targets (November 19, template decision 40; decided, not built)

* **`make`** (the default, and what the top `make flow` runs after build_doc_): `make input`; `make flow` (since v0.6.15): the candidates and the names page (§L1 step 1) and the glossary and memory sheets brought up to date, other departments' translations taken, as the report steps of `src/flow.yml`, then `memory short` when the memory's candidates changed (the commands `mahdept glossary candidates`, `glossary build`, `memory build` still make each by hand, reading every GR); the marks of `review/glossary/top.tsv` taken in and the sheet written again (`glossary review --take`, then `glossary review`: the names not yet translated first, then the most used); then the count of the names and sentences left to translate and their cost (`--count`, free). It never calls Gemini.
* **`make batch`** (paid): the names and the sentences left, one Vertex AI batch each (`--batch`), then the new version, named by the day (`glossary compile --version <today>`, `memory english --batch --version <today>`).
* **Pinning** is the person's: the flows read the version the department's entry in the template's `depts.yml` pins (`data:`); a new version changes nothing until it is pinned (`mahgrs.md` §W3 item 7).
* **`make review`:** the machine's one Studio (`studio open`, `studio.md` §S8) on the GovDoc files in `input/` (read only: `fixes: []`; the page images from the PDFs in `PDFS_DIR`, the repo's `import/pdfs/` unless given, `studio open --pdfs`: not linked into `input/`, since this task does not process them, `docflow.md` §N27 rule 10), opened in the browser at the names page: each candidate name (officers, posts, cells, copy-list names) with its GR count, other spellings and posts, and a link to its GRs in Studio. A name that is not a name, or whose English is wrong, is marked in `review/glossary/top.tsv` (`x` to leave it out, or the right English), never in the candidates' sheets, which every `make` rebuilds. Nothing is run.

## L5. Names (December 4; not built)

What and why: orgpedia/doc `mahgrs.md` §L15; where kept and the review across departments: §W15a, §W15e.

* **Steps** in `src/flow.yml`, reports like the others: `names_candidates` (each GR's title and subject, those not yet answered counted for `make flow`'s estimate), and `names` (the answers joined into `output/names/mr_en.tsv`, `abbreviations/mr_en.tsv` and `names/grs.tsv`, other departments' names taken first, the corrections read on top, the `auto` rules applied). Nothing paid in `make`.
* **`make batch`** also sends the titles and subjects not yet answered (10 GRs a request, Gemini 3.8 Flash, `responses/names/`), and writes the lists again when the answers are in.
* **`make review`** opens the names page at its two queues (is it a name; its English) and the spot check; a mark is a row in `names/mr_en.corrections.tsv`. The review across departments is a script in `scripts/`, writing the same rows into each department.
* **The trial's code** (`~/orgpedia/mahnew/prose_names_trial/`: `full.py`, `merge.py`, `finalize.py`) moves into `packages/mahdept` (`mahdept names …`); its reviewed lists for Finance and Agriculture become those departments' first `names/` and their corrections, nothing asked again.

## L4. Open

* `mahdept glossary names --add` (run in translate_) adds draft rows to this task's glossary sheet: to move here.
* Marking a name in Studio itself, not in `top.tsv`: later.
