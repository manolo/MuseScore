#!/usr/bin/env bash
#
# Adapt the Encore importer (#34129) to ImplodeExplode::implode taking a
# Transaction on main.
#
# The pull request predates the change and calls implode(score). The call
# right above it already passes the score's current or dummy transaction to
# changeSelectedElementsVoice, so implode gets the same one.
#
# Becomes a no-op once #34129 is rebased onto a main with the new signature.
#
# Idempotent: silent once applied or when the old call is gone, loud if the
# importer is missing.

set -o errexit
set -o nounset

ENCORE="src/importexport/encore"

[ -d "$ENCORE" ] || { echo "   $0: $ENCORE is gone; the fixup is stale" >&2; exit 1; }

if ! grep -q 'implode(Transaction& tx' src/engraving/editing/implodeexplode.h; then
    echo "   main's implode takes no transaction yet, nothing to do"
    exit 0
fi

files=$(grep -rl 'ImplodeExplode::implode(score)' "$ENCORE" || true)
if [ -z "$files" ]; then
    echo "   nothing to do, the importer already passes a transaction"
    exit 0
fi

for f in $files; do
    sed -i '' 's/ImplodeExplode::implode(score)/ImplodeExplode::implode(score->transactionManager()->currentOrDummyTransaction(), score)/g' "$f"
    echo "   $f: implode gets the current transaction"
done
