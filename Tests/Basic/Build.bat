@ECHO OFF
PUSHD %~dp0

IF NOT EXIST ..\bin MKDIR ..\bin
IF NOT EXIST ..\lib MKDIR ..\lib

CALL ..\copydata.bat
IF ERRORLEVEL 1 EXIT /B 1

fpc @fpcfg.cfg %*

POPD
