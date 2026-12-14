# If the data directory was missing, e.g. because a distribution ships it
# separately and did not install it, PerfGrpLoad ran into Read(fail)
#@local saved, entry
#@if not PERFGRP_PROVIDED_BY_GAP
gap> START_TEST("missingdata.tst");

# point the package at a directory without data, as in a fresh session
gap> saved:= [ GAPInfo.PackagesLoaded.perfgrp, PERFRec ];;
gap> entry:= ShallowCopy(saved[1]);;
gap> entry[1]:= "/nonexistent/perfgrp/";;
gap> GAPInfo.PackagesLoaded.perfgrp:= entry;;
gap> PERFRec:= fail;;
gap> PerfectGroup(60, 1);
Error, the installation of the PerfGrp package is incomplete: its data file
perf0.grp is missing from the directory
  /nonexistent/perfgrp/data
gap> NrPerfectGroups(60);
Error, the installation of the PerfGrp package is incomplete: its data file
perf0.grp is missing from the directory
  /nonexistent/perfgrp/data

# subgroup lattices of nonsolvable groups use the library too
gap> RepresentativesPerfectSubgroups(PSL(2, 8));
Error, the installation of the PerfGrp package is incomplete: its data file
perf0.grp is missing from the directory
  /nonexistent/perfgrp/data

#
gap> GAPInfo.PackagesLoaded.perfgrp:= saved[1];;
gap> PERFRec:= saved[2];;
gap> STOP_TEST("missingdata.tst");
#@fi
