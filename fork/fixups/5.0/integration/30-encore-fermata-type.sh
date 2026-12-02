#!/usr/bin/env bash
#
# Adapt the Encore importer (#34129) to the fermata type refactor on main.
#
# a99e7fc0ce replaced Fermata::symId()/setSymId() with a FermataType plus the
# static symIdForFermataType/fermataTypeFromSymId. The pull request predates it
# and calls the old pair in the importer and its tests. The old setter stored
# the symbol only, so setFermataType is the faithful replacement; the dedup
# compares the symbol the fermata draws with, which keeps the above/below
# distinction it had before.
#
# Becomes a no-op once #34129 is rebased onto a main with the refactor.
#
# Idempotent: silent once applied or when the old calls are gone, loud if the
# files are missing.

set -o errexit
set -o nounset

ENCORE="src/importexport/encore"

[ -d "$ENCORE" ] || { echo "   $0: $ENCORE is gone; the fixup is stale" >&2; exit 1; }

if ! grep -q 'setFermataType' src/engraving/dom/fermata.h; then
    echo "   main has no Fermata::setFermataType yet, nothing to do"
    exit 0
fi

python3 - $(grep -rlE '\b(ferm|fermata)->setSymId\(|toFermata\(\w+\)->symId\(\)' "$ENCORE" || true) <<'PY'
import re, sys
changed = 0
for path in sys.argv[1:]:
    s = open(path).read()
    # Only the two fermata variables: the same files set symbols on ornaments,
    # articulations and breaths, which keep their setSymId
    s2, n1 = re.subn(r'\b(ferm|fermata)->setSymId\(([^()]*)\);',
                     r'\1->setFermataType(Fermata::fermataTypeFromSymId(\2));', s)
    s2, n2 = re.subn(r'toFermata\((\w+)\)->symId\(\)',
                     r'Fermata::symIdForFermataType(toFermata(\1)->fermataType(), toFermata(\1)->placeAbove())', s2)
    if n1 or n2:
        open(path, 'w').write(s2)
        print("   %s: %d setter(s), %d getter(s)" % (path.rsplit('/', 1)[1], n1, n2))
        changed += 1
if not changed:
    print("   nothing to do, the importer already uses the fermata type")
PY
