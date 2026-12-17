@ECHO OFF
REM Copy tracked runtime data from Tests\BinData to generated Tests\bin,
REM preserving its directory structure. Safe to run repeatedly.
SETLOCAL
PUSHD "%~dp0"

SET "ERR=0"
IF EXIST "BinData" (
  IF NOT EXIST "bin" MKDIR "bin"
  XCOPY /E /I /Y "BinData\*" "bin\" >NUL
  IF ERRORLEVEL 1 SET "ERR=1"
)

POPD
ENDLOCAL & EXIT /B %ERR%
