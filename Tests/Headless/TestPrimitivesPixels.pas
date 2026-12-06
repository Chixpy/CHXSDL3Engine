program TestPrimitivesPixels;
{<
  Non-interactive pixel tests for cCHXSDL3Renderer primitives, using CHXTests.

  A 320x240 software renderer with logical presentation disabled is used, so
  the expected pixels are deterministic.

  Run with:

    SDL_VIDEODRIVER=dummy ./bin/TestPrimitivesPixels

  (C) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

uses
  SysUtils, SDL3,
  ucCHXTestGroup, ucCHXTWConsole, ucCHXTWJSON, uCHXTestJSON,
  uPrimPixelBase, uPrimPixelEllipse, uPrimPixelLine, uPrimPixelRectFrame,
  uPrimPixelCircle, uPrimPixelPoly;

{
  Main program
}

var
  Root: cCHXTestGroup;
  LineTests: cCHXTestGroup;
  RectFrameTests: cCHXTestGroup;
  JSONWriter: cCHXTWJSON;

begin
  SDL_SetAppMetadata('TestPrimitivesPixels', '1.0',
    'com.chixpy.TestPrimitivesPixels');
  SDL_Init(SDL_INIT_VIDEO);
  Root := cCHXTestGroup.Create('CHXSDL3 primitive pixel tests');
  try
    Root.AddWriter(cCHXTWConsole);
    AddJSONWriter(Root, 'TestPrimitivesPixels', JSONWriter);

    if GetEnvironmentVariable('CHX_RUN_SPREF') <> '' then
    begin
      // Phase 0 reference tests: run only SP ref cases.
      LineTests := Root.AddChildTest(cPrimPixelLineTests, 'Line primitives');
      RectFrameTests := Root.AddChildTest(cPrimPixelRectFrameTests,
        'Rect/frame primitives');

      LineTests.SetCaseEnabled('TestPointAndLine', False);
      LineTests.SetCaseEnabled('TestFPMirrorRef', False);
      LineTests.SetCaseEnabled('TestFPLineRef', False);
      LineTests.SetCaseEnabled('TestSPLineRef', True);
      LineTests.SetCaseEnabled('TestSPLinesRef', True);

      RectFrameTests.SetCaseEnabled('TestRectAndFrame', False);
      RectFrameTests.SetCaseEnabled('TestFPRectRef', False);
      RectFrameTests.SetCaseEnabled('TestFPFrameRef', False);
      RectFrameTests.SetCaseEnabled('TestFrameWidthsRef', False);
      RectFrameTests.SetCaseEnabled('TestSPRectRef', True);
      RectFrameTests.SetCaseEnabled('TestSPFrameRef', True);
    end
    else
    begin
      Root.AddChildTest(cPrimPixelEllipseTests, 'Ellipse primitives');
      Root.AddChildTest(cPrimPixelCircleTests, 'Circle primitives');
      Root.AddChildTest(cPrimPixelPolyTests, 'Triangle/quad/polygon primitives');
      LineTests := Root.AddChildTest(cPrimPixelLineTests, 'Line primitives');
      RectFrameTests := Root.AddChildTest(cPrimPixelRectFrameTests,
        'Rect/frame primitives');
    end;

    ExitCode := Root.RunAllCases;
    CheckJSONSaveError(JSONWriter, ExitCode);
  finally
    Root.Free;
  end;
  SDL_Quit;
end.
