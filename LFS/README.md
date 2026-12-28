# The large files

Kept out of git. `LFS/mahGRs/` holds what was pulled from the HuggingFace dataset `Orgpedia/mahGRs`
(orgpedia/doc `specs/mahgrs.md` §W6; the crawler's layout, `import.md` 1.1, the template's decision 55), at the
dataset's own paths:

* `infos/<dept>/<kind>/<YYYY>.jsonl`: the crawler's records, six kinds (urlinfos, downloadinfos, pdfinfos, hfinfos,
  waybackinfos, archiveinfos), fetched by `make import`; `make list_all` / `list_recent` list the GRs whose PDF the hfinfos say is on the dataset
* `pdfs/<dept>/<YYYY-MM>.zip`: a month's PDFs (`<name>.pdf` inside, stored); `pdfs/<dept>/<dept>_index.tsv`, each
  PDF's zip, first and last byte, size and SHA-1, read at the commit in `pdfs/<dept>/revision.txt`; `make import`
  (`mahdept pull`) brings each listed PDF: a month's few by range requests, loose (`pdfs/<dept>/<YYYY-MM>/<name>.pdf`),
  else the month's zip; a loose PDF may be a link `PDFS_FROM=<folder>` made (only when its SHA-1 agreed). `make import`
  puts them in `../import/pdfs/<dept>/`, checked again
* `govdocs/<dept>/<task>/<YYYY-MM>.zip`, `<dept>_<task>_files.txt` and `<dept>_<task>_index.tsv`: each task's GovDoc
  files or layers, a zip a month of the GR's date, packed by `make push_hf` from `export/<task>/` with their index, and
  uploaded from here; a machine may have only some of the months (`make import` fetches those of the GRs it is to read)
* `responses/<dept>/<task>/<YYYY-MM>.zip`: each task's paid answers, a zip a month they were paid for
* `flow/<dept>/common/`: the department's lists (and the other departments', fetched by `make import ALL=1`)
* `rows/<dept>/<task>/<step>/<YYYY>.jsonl.zst`: what each report read of each GR; `rows/<dept>/pages/facts.jsonl.zst`:
  what the other departments' pages link its GRs by (every department's, fetched by `make import`)

Everything here can be deleted and fetched again (after `make push_hf`). `make import` makes what `import/pdfs.txt` lists ready for the
flow.
