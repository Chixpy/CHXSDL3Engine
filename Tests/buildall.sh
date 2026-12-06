#!/bin/bash
set -u

pushd "$(dirname "$0")" > /dev/null || exit

FAILED=0
for d in Basic Components Primitives Headless; do
  if [ -x "$d/buildall.sh" ]; then
    echo "==== $d ===="
    "$d/buildall.sh" || FAILED=1
  fi
done

popd > /dev/null || exit
exit $FAILED
