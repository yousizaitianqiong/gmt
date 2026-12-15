#!/usr/bin/env bash
# Check that psscale sees explicit -B intervals when handling -Q and -L.

printf '1 blue 10 blue\n10 red 100 red\n' > scale.cpt
pos=-Dx2c/3c+w10c/0.5c+h

# A logarithmic scale should annotate the three powers of ten.
gmt psscale -Cscale.cpt "$pos" -Q -Bxa1 -P > log.ps
awk '/^\(.*\) bc Z/ {print $1}' log.ps > result.txt
printf '(1)\n(10)\n(100)\n' > answer.txt

# Equal-sized rectangles are valid alone but conflict with a fixed interval.
gmt psscale -Cscale.cpt "$pos" -L -P > /dev/null
if gmt psscale -Cscale.cpt "$pos" -L -Bxa10 -P > /dev/null 2> err.txt; then
	echo 'Expected -L with -Bxa10 to fail' >> result.txt
elif ! grep -Fq 'Option -L: Cannot be used if -B option sets increments' err.txt; then
	echo 'Missing -L and -B conflict diagnostic' >> result.txt
fi
diff --strip-trailing-cr answer.txt result.txt > fail
