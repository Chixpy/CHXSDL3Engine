@ECHO OFF
SETLOCAL EnableDelayedExpansion
PUSHD %~dp0

SET FAILED=0
FOR %%F IN (*.pas) DO (
  ECHO == build %%F ==
  CALL Build.bat "%%F"
  IF ERRORLEVEL 1 SET FAILED=1
)

POPD
IF NOT "%FAILED%"=="0" EXIT /B 1
EXIT /B 0
