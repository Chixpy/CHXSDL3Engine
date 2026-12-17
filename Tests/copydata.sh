#!/bin/sh
# Copy tracked runtime data from Tests/BinData to generated Tests/bin,
# preserving its directory structure. Safe to run repeatedly.
set -u

cd "$(dirname "$0")" || exit 1

[ -d BinData ] || exit 0

mkdir -p bin || exit 1
cp -a BinData/. bin/
