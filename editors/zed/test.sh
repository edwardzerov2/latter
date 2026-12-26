#!/bin/sh
# Run with Tree-sitter CLI 0.25.10 (ABI 14 grammar).
set -eu
here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
root=$(CDPATH= cd -- "$here/../.." && pwd)
ts=${TREE_SITTER:-tree-sitter}
cd "$here/tree-sitter-letter"
"$ts" test
"$ts" parse -q --stat "$root/compiler/mailman.ltr" "$root"/examples/*.ltr test/valid/*.ltr
for f in test/invalid/*.ltr; do
    if "$ts" parse -q "$f"; then
        printf 'Unexpected success: %s\n' "$f" >&2
        exit 1
    fi
done
for query in "$here"/languages/letter/*.scm; do
    "$ts" query -q "$query" test/valid/*.ltr "$root/compiler/mailman.ltr"
done
cd "$root"
make stage1
for f in "$here"/tree-sitter-letter/test/valid/*.ltr; do
    LATTER_STAGE=1 ./mailman check "$f"
done
for f in "$here"/tree-sitter-letter/test/invalid/*.ltr; do
    if LATTER_STAGE=1 ./mailman check "$f" >/dev/null 2>&1; then
        printf 'Unexpected compiler success: %s\n' "$f" >&2
        exit 1
    fi
done
printf 'Letter editor syntax, queries and Mailman checks passed.\n'
