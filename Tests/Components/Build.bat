@ECHO OFF
PUSHD %~dp0

IF NOT EXIST ..\bin MKDIR ..\bin
IF NOT EXIST ..\lib MKDIR ..\lib

fpc @fpcfg.cfg %*

POPD
