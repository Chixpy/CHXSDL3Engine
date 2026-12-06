#!/bin/bash
set -u

pushd "$(dirname "$0")" > /dev/null || exit

FAILED=0
for f in *.pas; do
  [ -f "$f" ] || continue
  if grep -qiE '^[[:space:]]*unit[[:space:]]' "$f"; then
    echo "== skip unit $f =="
    continue
  fi
  echo "== build $f =="
  ./build.sh "$f" || FAILED=1
done

popd > /dev/null || exit
exit $FAILED
