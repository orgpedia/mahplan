# conf/: a person's edits to this task's output

One file per GR, `<name>.pdf.edits.yml`, written by the reviewer (`make studio`; orgpedia/doc specs/studio.md) and
committed. docflow replays them on every run, so a fix made once stays made.

Edits only: what a person corrected, accepted or rejected in one GR. Nothing here changes how the flow works. Settings
are department-wide and live in `department.yml` (the department's own values) or the template's `src/flow.yml` (the
same in every department); a difficult GR goes in `flow.yml`'s `exclude`, with a reason.

Beside them, `values.yml`: the department's own values the flow puts in (`flow.yml`'s `values:`), written from
`department.yml` by `mahdept values` before every docflow command. It is committed, so the values a run used are
kept with the task; it is never edited here: a change goes in `department.yml`.

`withheld.tsv`: the GRs a person has decided to keep off the web pages and search (orgpedia/doc mahgrs.md §W22.4): a
named victim of a sexual offence, a named child in care, or a GR the code missed. One line each: `gr` (its name, as
`20240307183929030.pdf`), `level` (1), `why` (a few words, never the detail itself). The personal step's
`core:personal_review` issues are the GRs to decide on. The flow still reads the GR; only the pages and search leave it out.
