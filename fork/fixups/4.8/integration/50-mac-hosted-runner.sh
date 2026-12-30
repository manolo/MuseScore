#!/usr/bin/env bash
#
# Build macOS on a standard GitHub hosted runner.
#
# Since 2e25f3ecf4 main builds macOS on the xcode-27 runner image. On this
# fork that label is often never picked up: the job waits fifteen minutes and
# is cancelled with "The job was not acquired by Runner of type hosted", which
# blocks the release. macos-26 is the image the 4.7 line builds on without
# trouble, so the fork uses it with its default Xcode.
#
# Becomes a no-op once main stops asking for xcode-27.
#
# Idempotent: silent once applied, loud if the workflow is missing.

set -o errexit
set -o nounset

WORKFLOW=".github/workflows/build_macos.yml"

[ -f "$WORKFLOW" ] || { echo "   $0: $WORKFLOW is gone; the fixup is stale" >&2; exit 1; }

if ! grep -q 'runs-on: xcode-27' "$WORKFLOW"; then
    echo "   nothing to do, the macOS job does not ask for xcode-27"
    exit 0
fi

sed -i.bak 's/runs-on: xcode-27/runs-on: macos-26/' "$WORKFLOW"
rm -f "$WORKFLOW.bak"
echo "   build_macos.yml: xcode-27 -> macos-26"
