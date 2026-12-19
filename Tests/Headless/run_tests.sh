#!/bin/sh
# Headless test runner for CHXSDL3Engine.
# CHXTests exit codes: 0 ok, 1 assertion failed, 2 error, 3 skipped.
# SDL_VIDEODRIVER may be set by the caller; it defaults to dummy.
#
# Usage: ./run_tests.sh [--no-fail-fast]
#   --no-fail-fast  Run every step and report all failures at the end.
#                   By default the runner stops at the first failure.

set -u

cd "$(dirname "$0")" || exit 2

export SDL_VIDEODRIVER="${SDL_VIDEODRIVER-dummy}"

FAIL_FAST=1
case "${1-}" in
  '') ;;
  --no-fail-fast) FAIL_FAST=0 ;;
  -h|--help)
    printf 'Usage: %s [--no-fail-fast]\n' "$0"
    exit 0
    ;;
  *)
    printf 'Unknown argument: %s\n' "$1" >&2
    exit 2
    ;;
esac

FAILED_STEPS=""
FAILED_STATUS=0

# Primitive suites are split by family. The aggregate programs
# (SmokePrimitives, TestPrimitivesPixels) are for manual full runs only.
PRIMITIVE_SUITES="TestHeadlessLine TestHeadlessRect TestHeadlessFrame \
TestHeadlessCircle TestHeadlessEllipse TestHeadlessRing \
TestHeadlessArc TestHeadlessSegment TestHeadlessSector \
TestHeadlessTriangle \
TestHeadlessQuad \
TestHeadlessPolygon TestHeadlessRegPoly TestHeadlessRndRect TestHeadlessMisc"

RunStep()
{
  Label="$1"
  shift
  printf '\n== %s ==\n' "$Label"
  "$@"
  Status=$?
  if [ "$Status" -ne 0 ]; then
    printf 'FAIL: %s (exit %s)\n' "$Label" "$Status" >&2
    if [ "$FAIL_FAST" -ne 0 ]; then
      exit "$Status"
    fi
    FAILED_STEPS="$FAILED_STEPS
  $Label (exit $Status)"
    if [ "$FAILED_STATUS" -eq 0 ]; then
      FAILED_STATUS="$Status"
    fi
  fi
}

RunStep 'build TestConfig' ./build.sh TestConfig.pas
RunStep 'build TestComponentsSetup' ./build.sh TestComponentsSetup.pas
RunStep 'build TestScreenshot' ./build.sh TestScreenshot.pas
RunStep 'build TestFontBitmap' ./build.sh TestFontBitmap.pas
RunStep 'build TestFontDebug' ./build.sh TestFontDebug.pas
RunStep 'build TestFontTTF' ./build.sh TestFontTTF.pas
RunStep 'build TestTypeHelpers' ./build.sh TestTypeHelpers.pas
RunStep 'build TestSurface' ./build.sh TestSurface.pas
RunStep 'build TestButton' ./build.sh TestButton.pas
RunStep 'build TestTextEdit' ./build.sh TestTextEdit.pas
RunStep 'build TestTexture' ./build.sh TestTexture.pas

for Suite in $PRIMITIVE_SUITES; do
  RunStep "build $Suite" ./build.sh "$Suite.pas"
done

RunStep 'TestConfig' ../bin/TestConfig
RunStep 'TestComponentsSetup' ../bin/TestComponentsSetup
RunStep 'TestScreenshot' ../bin/TestScreenshot
RunStep 'TestFontBitmap' ../bin/TestFontBitmap
RunStep 'TestFontDebug' ../bin/TestFontDebug
RunStep 'TestFontTTF' ../bin/TestFontTTF
RunStep 'TestTypeHelpers' ../bin/TestTypeHelpers
RunStep 'TestSurface' ../bin/TestSurface
RunStep 'TestButton' ../bin/TestButton
RunStep 'TestTextEdit' ../bin/TestTextEdit
RunStep 'TestTexture' ../bin/TestTexture

for Suite in $PRIMITIVE_SUITES; do
  RunStep "$Suite" "../bin/$Suite"
done

if [ "$FAILED_STATUS" -ne 0 ]; then
  printf '\nFailed steps:%s\n' "$FAILED_STEPS" >&2
  exit "$FAILED_STATUS"
fi

printf '\nAll headless suites passed.\n'
