@ECHO OFF
SETLOCAL
PUSHD %~dp0

SET FAILED=0
FOR %%D IN (Basic Components Primitives Headless) DO (
  IF EXIST "%%D\BuildAll.bat" (
    ECHO ==== %%D ====
    CALL "%%D\BuildAll.bat"
    IF ERRORLEVEL 1 SET FAILED=1
  )
)

POPD
IF NOT "%FAILED%"=="0" EXIT /B 1
EXIT /B 0
