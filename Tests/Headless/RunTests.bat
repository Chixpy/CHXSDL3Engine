@ECHO OFF
REM Headless test runner for CHXSDL3Engine.
REM CHXTests exit codes: 0 ok, 1 assertion failed, 2 error, 3 skipped.
REM SDL_VIDEODRIVER may be set by the caller; it defaults to dummy.

SETLOCAL

PUSHD %~dp0

IF NOT DEFINED SDL_VIDEODRIVER SET "SDL_VIDEODRIVER=dummy"

CALL :RunStep "build TestConfig" CALL build.bat TestConfig.pas
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "build TestComponentsSetup" CALL build.bat TestComponentsSetup.pas
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "build TestScreenshot" CALL build.bat TestScreenshot.pas
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "build TestFontBitmap" CALL build.bat TestFontBitmap.pas
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "build TestFontDebug" CALL build.bat TestFontDebug.pas
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "build TestFontTTF" CALL build.bat TestFontTTF.pas
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "build TestTypeHelpers" CALL build.bat TestTypeHelpers.pas
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "build TestSurface" CALL build.bat TestSurface.pas
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "build TestButton" CALL build.bat TestButton.pas
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "build TestTextEdit" CALL build.bat TestTextEdit.pas
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "build TestTexture" CALL build.bat TestTexture.pas
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "build TestHeadlessLine" CALL build.bat TestHeadlessLine.pas
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "build TestHeadlessRect" CALL build.bat TestHeadlessRect.pas
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "build TestHeadlessFrame" CALL build.bat TestHeadlessFrame.pas
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "build TestHeadlessCircle" CALL build.bat TestHeadlessCircle.pas
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "build TestHeadlessEllipse" CALL build.bat TestHeadlessEllipse.pas
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "build TestHeadlessRing" CALL build.bat TestHeadlessRing.pas
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "build TestHeadlessArc" CALL build.bat TestHeadlessArc.pas
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "build TestHeadlessSegment" CALL build.bat TestHeadlessSegment.pas
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "build TestHeadlessSector" CALL build.bat TestHeadlessSector.pas
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "build TestHeadlessTriangle" CALL build.bat TestHeadlessTriangle.pas
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "build TestHeadlessQuad" CALL build.bat TestHeadlessQuad.pas
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "build TestHeadlessPolygon" CALL build.bat TestHeadlessPolygon.pas
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "build TestHeadlessRegPoly" CALL build.bat TestHeadlessRegPoly.pas
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "build TestHeadlessRndRect" CALL build.bat TestHeadlessRndRect.pas
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "build TestHeadlessMisc" CALL build.bat TestHeadlessMisc.pas
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "TestConfig" ..\bin\TestConfig.exe
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "TestComponentsSetup" ..\bin\TestComponentsSetup.exe
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "TestScreenshot" ..\bin\TestScreenshot.exe
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "TestFontBitmap" ..\bin\TestFontBitmap.exe
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "TestFontDebug" ..\bin\TestFontDebug.exe
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "TestFontTTF" ..\bin\TestFontTTF.exe
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "TestTypeHelpers" ..\bin\TestTypeHelpers.exe
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "TestSurface" ..\bin\TestSurface.exe
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "TestButton" ..\bin\TestButton.exe
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "TestTextEdit" ..\bin\TestTextEdit.exe
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "TestTexture" ..\bin\TestTexture.exe
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "TestHeadlessLine" ..\bin\TestHeadlessLine.exe
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "TestHeadlessRect" ..\bin\TestHeadlessRect.exe
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "TestHeadlessFrame" ..\bin\TestHeadlessFrame.exe
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "TestHeadlessCircle" ..\bin\TestHeadlessCircle.exe
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "TestHeadlessEllipse" ..\bin\TestHeadlessEllipse.exe
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "TestHeadlessRing" ..\bin\TestHeadlessRing.exe
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "TestHeadlessArc" ..\bin\TestHeadlessArc.exe
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "TestHeadlessSegment" ..\bin\TestHeadlessSegment.exe
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "TestHeadlessSector" ..\bin\TestHeadlessSector.exe
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "TestHeadlessTriangle" ..\bin\TestHeadlessTriangle.exe
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "TestHeadlessQuad" ..\bin\TestHeadlessQuad.exe
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "TestHeadlessPolygon" ..\bin\TestHeadlessPolygon.exe
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "TestHeadlessRegPoly" ..\bin\TestHeadlessRegPoly.exe
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "TestHeadlessRndRect" ..\bin\TestHeadlessRndRect.exe
IF ERRORLEVEL 1 GOTO :Fail
CALL :RunStep "TestHeadlessMisc" ..\bin\TestHeadlessMisc.exe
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
