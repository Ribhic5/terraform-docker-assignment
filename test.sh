#!/bin/sh
# Verify the HTTP response from inside the Alpine container.
url=${1:-http://web}
expected='IaC validation: OK'

if ! response=$(docker exec test-client wget -T 10 -qO- "$url"); then
    printf '%s\n' "FAIL: HTTP request to $url failed." >&2
    exit 1
fi

case "$response" in
    *"$expected"*)
        printf '%s\n' "PASS: $url returned the expected page." "$expected"
        exit 0
        ;;
    *)
        printf '%s\n' 'FAIL: HTTP response did not contain the expected content.' >&2
        exit 1
        ;;
esac
