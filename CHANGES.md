This file describes changes in the GAP package PerfGrp.

## 1.1.0 (2026-12-19)

- Give a clear error if the data files are missing, e.g. because a
  distribution ships them separately and did not install them, instead of
  failing in `Read`.
- Store the relators and subgroup generators in the data files `perf13.grp`
  to `perf34.grp` as strings rather than GAP code, which makes the compressed
  data about a quarter smaller and much faster to read.
- Include the data for the orders 1376256 and 1966080, which had to be
  fetched separately from extraperfect. This more than doubles the size of
  the package archive, to about 14 MB.

## 1.0.0 (2026-08-11)

- Initial release. The code and data in this package were previously part of
  the GAP core system, in the files `grp/perf*` and in `lib/grplatt.gi`.
