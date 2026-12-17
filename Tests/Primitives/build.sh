#!/bin/bash

pushd "$(dirname "$0")" > /dev/null || exit

mkdir -p ../bin
mkdir -p ../lib

../copydata.sh || exit 1

fpc @fpcfg.cfg "$@"
ERRCOMP=$?

popd > /dev/null || exit

exit $ERRCOMP
