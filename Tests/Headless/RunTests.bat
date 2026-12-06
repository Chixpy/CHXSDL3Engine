@ECHO OFF
REM Headless test runner for CHXSDL3Engine.
REM CHXTests exit codes: 0 ok, 1 assertion failed, 2 error, 3 skipped.
REM SDL_VIDEODRIVER may be set by the caller; it defaults to dummy.

SETLOCAL

PUSHD %~dp0

IF NOT DEFINED SDL_VIDEODRIVER SET "SDL_VIDEODRIVER=dummy"

CALL :RunStep "build TestConfig" CALL build.bat TestConfig.pas
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "build SmokePrimitives" CALL build.bat SmokePrimitives.pas
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "build TestComponentsSetup" CALL build.bat TestComponentsSetup.pas
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "build TestScreenshot" CALL build.bat TestScreenshot.pas
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "build TestFontBitmap" CALL build.bat TestFontBitmap.pas
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "build TestPrimitivesPixels" CALL build.bat TestPrimitivesPixels.pas
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "TestConfig" ..\bin\TestConfig.exe
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "SmokePrimitives" ..\bin\SmokePrimitives.exe
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "TestComponentsSetup" ..\bin\TestComponentsSetup.exe
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "TestScreenshot" ..\bin\TestScreenshot.exe
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "TestFontBitmap" ..\bin\TestFontBitmap.exe
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "TestPrimitivesPixels" ..\bin\TestPrimitivesPixels.exe
IF ERRORLEVEL 1 GOTO :Fail

ECHO.
ECHO All headless suites passed.
POPD
ENDLOCAL
EXIT /B 0

:RunStep
ECHO.
ECHO == %~1 ==
SHIFT
%1 %2 %3 %4 %5 %6 %7 %8 %9
EXIT /B %ERRORLEVEL%

:Fail
SET "ERR=%ERRORLEVEL%"
ECHO FAIL: exit %ERR%
POPD
ENDLOCAL
EXIT /B %ERR%
