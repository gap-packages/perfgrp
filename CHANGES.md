This file describes changes in the GAP package PerfGrp.

## Unreleased

- Store the relators and subgroup generators in the data files `perf13.grp`
  to `perf34.grp` as strings rather than GAP code, which makes the compressed
  data about a quarter smaller. Data files in the old format, such as
  `perf27.grp` and `perf33.grp` from extraperfect, still work.

## 1.0.0 (2026-08-11)

- Initial release. The code and data in this package were previously part of
  the GAP core system, in the files `grp/perf*` and in `lib/grplatt.gi`.
