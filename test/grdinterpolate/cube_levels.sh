#!/usr/bin/env bash
# Without -T, preserve the levels 1, 2, 3, 5 and their values (issue #8353).

cube="${src:-.}/cube.nc"
gmt grdinterpolate "$cube" -Gcopy.nc
gmt grdinterpolate "$cube" -S5/5 > expected.txt
gmt grdinterpolate copy.nc -S5/5 > actual.txt
diff --strip-trailing-cr expected.txt actual.txt > fail

# The same check applies to distances along a profile.
printf '0 5\n1 5\n2 5\n4 5\n' > track.txt
if gmt grdinterpolate "$cube" -Etrack.txt -T1/5/1 -Gslice.nc 2> err.txt; then
	echo "Expected an error for uneven profile distances" >> fail
fi
grep -q "does not contain equidistant coordinates" err.txt || echo "Missing distance diagnostic" >> fail
test ! -f slice.nc || echo "Unexpected slice" >> fail
test ! -s fail
