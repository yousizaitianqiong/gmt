#!/usr/bin/env bash
# The LIST header must reach makecpt for both referenced and copied vectors.
gmt makecpt -Cred,green,blue -T0,1,4,9 > expected.cpt
test -s expected.cpt
testapi_vector_header > ref.cpt
testapi_vector_header -duplicate > dup.cpt
diff --strip-trailing-cr expected.cpt ref.cpt > fail
diff --strip-trailing-cr expected.cpt dup.cpt >> fail

# Import a vector with multiple table headers.
for k in {0..8}; do printf '# header %s\n' "$k"; done > headers.txt
printf '0\n1\n4\n9\n' >> headers.txt
testapi_vector_header -headers
testapi_vector_header -headers -duplicate
