#!/usr/bin/env bash
# An explicit URL must not replace the cached base URL of the previous host.
export no_proxy=127.0.0.1 NO_PROXY=127.0.0.1
host=127.0.0.1:1
url=http://$host/other
printf '%s\n' "http://$host" "$url" "http://$host" > expected.txt
testapi_dataserver "$host" "$url" "$host" > actual.txt
diff -u --strip-trailing-cr expected.txt actual.txt > fail
