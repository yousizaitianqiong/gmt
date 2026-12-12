#!/usr/bin/env bash
# On rectangular -JE maps, check the ocean and the land near the antipode (#9106).
R=-R6.97229795181/-37.0769712136/278.20744191/7.44518494882+r
# Sample one unpainted and one painted pixel, measured from the lower left at 144 dpi.
check_fill () {
	local map=$1
	shift
	gmt pscoast "$@" -Dl -P -X0 -Y0 --PS_MEDIA=A2 > "$map.ps"
	gmt psconvert "$map.ps" -Tg+m -E144 -Qg1
	gmt grdtrack -G"$map.png"=gd -nn -o2 > "$map.txt"
	printf '255\n0\n' | diff - "$map.txt" >> fail || echo "$map" >> fail
}

for horizon in 179.9 180; do
	# North Pacific and northeast China.
	printf '812.5 674.5\n540.5 639.5\n' | check_fill pacific-$horizon $R -JE103.989333/1.359211/$horizon/17.7c -Gblack
	# Dropping the antipodal bin would leave the upper left corner in Ecuador white.
	printf '812.5 674.5\n4.5 1750.5\n' | check_fill ecuador-$horizon $R -JE101/1.5/$horizon/17.7c -Gblack
done
# A bin crossing the dateline must not cover the land with ocean.
printf '110.5 10.5\n380.5 10.5\n' | check_fill dateline -JE90/-5/380p -R-7.27/-2.31/184.98/0.436+r --MAP_LINE_STEP=2p -A10000 -Sblack
# The frame is entirely inside a Saharan bin. Check outside and inside the frame.
printf '150.5 447.5\n72.5 447.5\n' | check_fill sahara -JE-165/-25/1i -R13/24.98/14/25.02+r -A0/0/1 -Gblack
# The geographic search covers both poles, but the plot is still rectangular.
# Check the South Pacific and central South America.
printf '302.5 447.5\n736.5 447.5\n' | check_fill poles -JE-100/-40/17.7c -R135.4614758615/-15.8182412564/71.9012590095/48.9340317246+r -Gblack
