program SmokePrimitives;
{<
  Non-interactive smoke test for cCHXSDL3Renderer error handling, using
  CHXTests.

  It needs an SDL video driver. On headless environments it can be run with:

    SDL_VIDEODRIVER=dummy ./bin/SmokePrimitives

  The program exits with the CHXTests result code.

  (C) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}
uses
  SysUtils, CTypes, Math, SDL3,
  ucCHXSDL3Window, ucCHXSDL3Renderer, uCHXSDL3TypeHelpers,
  ucCHXTestGroup, ucCHXTWConsole, ucCHXTWJSON, uCHXTestJSON;

type

  { cCHXSDL3RendererSmokeTests }

  cCHXSDL3RendererSmokeTests = class(cCHXTestGroup)
  private
    Win: cCHXSDL3Window;
    R: cCHXSDL3Renderer;
  protected
    procedure DoBeforeStart; override;
    procedure DoAfterEnd; override;
  published
    procedure TestBasicPrimitives;
    procedure TestCircles;
    procedure TestEllipses;
    procedure TestEllipseLimits;
    procedure TestEllipseInRect;
    procedure TestRoundedRects;
    procedure TestRegularPolygons;
    procedure TestQuad;
    procedure TestTriangle;
    procedure TestFrame;
    procedure TestPolygon;
    procedure TestHugeRadii;
    procedure TestOffscreen;
    procedure TestPolygonRanges;
    procedure TestRegularPolygonLimits;
    procedure TestSegments;
    procedure TestColorStack;
    procedure TestLogicalPresentation;
  end;

{
  cCHXSDL3RendererSmokeTests
}

procedure cCHXSDL3RendererSmokeTests.DoBeforeStart;
begin
  Win := cCHXSDL3Window.Create('SmokePrimitives', 320, 240, 1, False,
    'software');
  R := Win.Renderer;
end;

procedure cCHXSDL3RendererSmokeTests.DoAfterEnd;
begin
  Win.Free;
  Win := nil;
  R := nil;
  SDL_Quit;
end;

procedure cCHXSDL3RendererSmokeTests.TestBasicPrimitives;
begin
  MustTrue(R.Point(10, 10), 'Point');
  MustTrue(R.Line(0, 0, 20, 20), 'Line');
  MustTrue(R.RectBorder(0, 0, 20, 20), 'RectBorder');
  MustTrue(R.RectFilled(0, 0, 20, 20), 'RectFilled');
end;

procedure cCHXSDL3RendererSmokeTests.TestCircles;
begin
  // Valid shapes: exercise the rasterization loops and index arrays.
  MustTrue(R.CircleBorder(40, 40, 12), 'CircleBorder');
  MustTrue(R.CircleFilled(40, 40, 12), 'CircleFilled');
  MustTrue(R.CircleFillOnly(40, 40, 12), 'CircleFillOnly');
  MustTrue(R.FPCircleBorder(80, 40, 12), 'FPCircleBorder');
  MustTrue(R.FPCircleFilled(80, 40, 12), 'FPCircleFilled');
  MustTrue(R.FPCircleFillOnly(80, 40, 12), 'FPCircleFillOnly');
end;

procedure cCHXSDL3RendererSmokeTests.TestEllipses;
begin
  MustTrue(R.EllipseBorder(40, 100, 20, 10), 'EllipseBorder');
  MustTrue(R.EllipseFilled(40, 100, 20, 10), 'EllipseFilled');
  MustTrue(R.EllipseFillOnly(40, 100, 20, 10), 'EllipseFillOnly');
  MustTrue(R.FPEllipseBorder(100, 100, 20, 10), 'FPEllipseBorder');
  MustTrue(R.FPEllipseFilled(100, 100, 20, 10), 'FPEllipseFilled');
  MustTrue(R.FPEllipseFillOnly(100, 100, 20, 10), 'FPEllipseFillOnly');
  MustTrue(R.FPEllipseBorder(100, 100, 20, 10), 'FPEllipseBorder');
  MustTrue(R.FPEllipseFilled(100, 100, 20, 10), 'FPEllipseFilled');
  MustTrue(R.FPEllipseFillOnly(100, 100, 20, 10), 'FPEllipseFillOnly');
  MustTrue(R.FPEllipse(100, 100, 20, 10, SDLFColor(1, 0, 0, 1),
    SDLFColor(0, 0, 1, 1)), 'FPEllipse');
end;

procedure cCHXSDL3RendererSmokeTests.TestEllipseLimits;
begin
  // Degenerate ellipses: Floor(RX) < 1 or Floor(RY) < 1.
  MustTrue(R.FPEllipseBorder(100, 100, 0, 10), 'FPEllipseBorder(RX=0)');
  MustTrue(R.FPEllipseFilled(100, 100, 0, 10), 'FPEllipseFilled(RX=0)');
  MustTrue(R.FPEllipseFillOnly(100, 100, 0, 10),
    'FPEllipseFillOnly(RX=0)');
  MustTrue(R.FPEllipseBorder(100, 100, 10, 0), 'FPEllipseBorder(RY=0)');
  MustTrue(R.FPEllipseFilled(100, 100, 10, 0), 'FPEllipseFilled(RY=0)');
  MustTrue(R.FPEllipseFillOnly(100, 100, 10, 0),
    'FPEllipseFillOnly(RY=0)');
  MustTrue(R.FPEllipseBorder(100, 100, 0.5, 10.5),
    'FPEllipseBorder(subpixel degenerate)');
  MustTrue(R.FPEllipseFilled(100, 100, 0.5, 10.5),
    'FPEllipseFilled(subpixel degenerate)');
  MustTrue(R.FPEllipseFillOnly(100, 100, 0.5, 10.5),
    'FPEllipseFillOnly(subpixel degenerate)');

  // Negative radii are mirrored to positive ones.
  MustTrue(R.FPEllipseBorder(100, 100, -20, -10),
    'FPEllipseBorder(negative radii)');
  MustTrue(R.FPEllipseFilled(100, 100, -20, -10),
    'FPEllipseFilled(negative radii)');
  MustTrue(R.FPEllipseFillOnly(100, 100, -20, -10),
    'FPEllipseFillOnly(negative radii)');

  // Radius 1 exercises the smallest non-degenerate path.
  MustTrue(R.FPEllipseBorder(100, 100, 1, 1), 'FPEllipseBorder(R=1)');
  MustTrue(R.FPEllipseFilled(100, 100, 1, 1), 'FPEllipseFilled(R=1)');
  MustTrue(R.FPEllipseFillOnly(100, 100, 1, 1), 'FPEllipseFillOnly(R=1)');

  // Large radii used to overflow the 32-bit Bresenham error terms.
  MustTrue(R.FPEllipseBorder(100, 100, 2000, 2000),
    'FPEllipseBorder(large radii)');
  MustTrue(R.FPEllipseFilled(100, 100, 2000, 2000),
    'FPEllipseFilled(large radii)');
  MustTrue(R.FPEllipseFillOnly(100, 100, 2000, 2000),
    'FPEllipseFillOnly(large radii)');

  // FP rounds and delegates to SP.
  MustTrue(R.FPEllipseBorder(100.4, 100.6, 20.4, 10.6),
    'FPEllipseBorder(rounding)');
  MustTrue(R.FPEllipseFilled(100.4, 100.6, 20.4, 10.6),
    'FPEllipseFilled(rounding)');
  MustTrue(R.FPEllipseFillOnly(100.4, 100.6, 20.4, 10.6),
    'FPEllipseFillOnly(rounding)');
  MustTrue(R.FPEllipseBorder(100, 100, -20.4, -10.6),
    'FPEllipseBorder(negative)');
  MustTrue(R.FPEllipseFilled(100, 100, -20.4, -10.6),
    'FPEllipseFilled(negative)');
  MustTrue(R.FPEllipseFillOnly(100, 100, -20.4, -10.6),
    'FPEllipseFillOnly(negative)');
end;

procedure cCHXSDL3RendererSmokeTests.TestEllipseInRect;
begin
  MustTrue(R.EllipseInRectBorder(150, 20, 40, 20),
    'EllipseInRectBorder');
  MustTrue(R.EllipseInRectFilled(150, 20, 40, 20),
    'EllipseInRectFilled');
  MustTrue(R.EllipseInRectFillOnly(150, 20, 40, 20),
    'EllipseInRectFillOnly');
  MustTrue(R.FPEllipseInRectBorder(150, 20, 40, 20),
    'FPEllipseInRectBorder');
  MustTrue(R.FPEllipseInRectFilled(150, 20, 40, 20),
    'FPEllipseInRectFilled');
  MustTrue(R.FPEllipseInRectFillOnly(150, 20, 40, 20),
    'FPEllipseInRectFillOnly');
  MustTrue(R.FPEllipseInRectBorder(150, 20, 40, 20),
    'FPEllipseInRectBorder');
  MustTrue(R.FPEllipseInRectFilled(150, 20, 40, 20),
    'FPEllipseInRectFilled');
  MustTrue(R.FPEllipseInRectFillOnly(150, 20, 40, 20),
    'FPEllipseInRectFillOnly');
  MustTrue(R.FPEllipseInRect(150.4, 20.6, 40.4, 20.6,
    SDLFColor(1, 0, 0, 1), SDLFColor(0, 0, 1, 1)),
    'FPEllipseInRect');
  MustTrue(R.FPEllipseInRectBorder(150, 20, -40, -20),
    'FPEllipseInRectBorder(negative W/H)');
  MustTrue(R.FPEllipseInRectFilled(150, 20, -40, -20),
    'FPEllipseInRectFilled(negative W/H)');
  MustTrue(R.FPEllipseInRectFillOnly(150, 20, -40, -20),
    'FPEllipseInRectFillOnly(negative W/H)');
end;

procedure cCHXSDL3RendererSmokeTests.TestRoundedRects;
begin
  MustTrue(R.FPRndRectCBorder(20, 160, 40, 30, 8), 'RndRectCBorder');
  MustTrue(R.FPRndRectCFilled(20, 160, 40, 30, 8), 'RndRectCFilled');
  MustTrue(R.FPRndRectCFillOnly(20, 160, 40, 30, 8),
    'RndRectCFillOnly');
  MustTrue(R.FPRndRectEBorder(80, 160, 40, 30, 12, 8),
    'RndRectEBorder');
  MustTrue(R.FPRndRectEFilled(80, 160, 40, 30, 12, 8),
    'RndRectEFilled');
  MustTrue(R.FPRndRectEFillOnly(80, 160, 40, 30, 12, 8),
    'RndRectEFillOnly');
end;

procedure cCHXSDL3RendererSmokeTests.TestRegularPolygons;
begin
  MustTrue(R.RegPolyCCBorder(200, 60, 20, 5), 'RegPolyCCBorder');
  MustTrue(R.RegPolyCCFilled(200, 60, 20, 5), 'RegPolyCCFilled');
  MustTrue(R.RegPolyCCFillOnly(200, 60, 20, 5), 'RegPolyCCFillOnly');
  MustTrue(R.RegPolySSBorder(250, 60, 20, 6), 'RegPolySSBorder');
  MustTrue(R.RegPolySSFilled(250, 60, 20, 6), 'RegPolySSFilled');
  MustTrue(R.RegPolySSFillOnly(250, 60, 20, 6), 'RegPolySSFillOnly');
end;

procedure cCHXSDL3RendererSmokeTests.TestQuad;
begin
  MustTrue(R.QuadBorder(180, 100, 220, 100, 220, 140,
    180, 140), 'QuadBorder');
  MustTrue(R.QuadFilled(180, 100, 220, 100, 220, 140,
    180, 140), 'QuadFilled');
  MustTrue(R.QuadFillOnly(180, 100, 220, 100, 220, 140,
    180, 140), 'QuadFillOnly');
  MustTrue(R.FPQuadBorder(180, 100, 220, 100, 220, 140,
    180, 140), 'FPQuadBorder');
  MustTrue(R.FPQuadFilled(180, 100, 220, 100, 220, 140,
    180, 140), 'FPQuadFilled');
  MustTrue(R.FPQuadFillOnly(180, 100, 220, 100, 220, 140,
    180, 140), 'FPQuadFillOnly');
end;

procedure cCHXSDL3RendererSmokeTests.TestTriangle;
begin
  MustTrue(R.TriangleBorder(240, 160, 280, 160, 260, 200),
    'TriangleBorder');
  MustTrue(R.TriangleFilled(240, 160, 280, 160, 260, 200),
    'TriangleFilled');
  MustTrue(R.TriangleFillOnly(240, 160, 280, 160, 260,
    200), 'TriangleFillOnly');
  MustTrue(R.FPTriangleBorder(240, 160, 280, 160, 260,
    200), 'FPTriangleBorder');
  MustTrue(R.FPTriangleFilled(240, 160, 280, 160, 260,
    200), 'FPTriangleFilled');
  MustTrue(R.FPTriangleFillOnly(240, 160, 280, 160, 260,
    200), 'FPTriangleFillOnly');
end;

procedure cCHXSDL3RendererSmokeTests.TestFrame;
begin
  MustTrue(R.FrameBorder(20, 210, 40, 20, 2), 'FrameBorder');
  MustTrue(R.FrameFilled(20, 210, 40, 20, 2), 'FrameFilled');
  MustTrue(R.FrameFillOnly(20, 210, 40, 20, 2), 'FrameFillOnly');
end;

procedure cCHXSDL3RendererSmokeTests.TestPolygon;
var
  PArr: TSDLFPointDynArray;
begin
  SetLength(PArr, 4);
  PArr[0].Init(10, 10);
  PArr[1].Init(50, 10);
  PArr[2].Init(50, 50);
  PArr[3].Init(10, 50);
  MustTrue(R.PolygonBorder(PArr), 'PolygonBorder');
  MustTrue(R.PolygonFilled(PArr), 'PolygonFilled');
  MustTrue(R.PolygonFillOnly(PArr), 'PolygonFillOnly');
  MustTrue(R.FPPolygonBorder(PArr), 'FPPolygonBorder');
  MustTrue(R.FPPolygonFilled(PArr), 'FPPolygonFilled');
  MustTrue(R.FPPolygonFillOnly(PArr), 'FPPolygonFillOnly');
end;

procedure cCHXSDL3RendererSmokeTests.TestHugeRadii;
begin
  // Huge radii must be rejected by the rasterization limits.
  MustFalse(R.FPCircleBorder(10, 10, 1e30), 'FPCircleBorder(1e30)');
  MustFalse(R.FPCircleFilled(10, 10, 1e30), 'FPCircleFilled(1e30)');
  MustFalse(R.FPEllipseBorder(10, 10, 1e30, 10),
    'FPEllipseBorder(1e30)');
  MustFalse(R.FPEllipseFilled(10, 10, 1e30, 10),
    'FPEllipseFilled(1e30)');
  MustFalse(R.FPEllipseFillOnly(10, 10, 1e30, 10),
    'FPEllipseFillOnly(1e30)');
  MustFalse(R.FPEllipseBorder(10, 10, MaxRasterIterations + 1, 10),
    'FPEllipseBorder(MaxRasterIterations + 1)');
  MustFalse(R.FPEllipseBorder(10, 10, 1e30, 10), 'FPEllipseBorder(1e30)');
  MustFalse(R.FPEllipseFilled(10, 10, 1e30, 10), 'FPEllipseFilled(1e30)');
  MustFalse(R.FPEllipseFillOnly(10, 10, 1e30, 10),
    'FPEllipseFillOnly(1e30)');
end;

procedure cCHXSDL3RendererSmokeTests.TestOffscreen;
begin
  // Completely off-screen primitives are a successful no-op.
  MustTrue(R.FPCircleBorder(1e30, 1e30, 1),
    'FPCircleBorder(off-screen)');
  MustTrue(R.FPEllipseBorder(1e30, 1e30, 10, 10),
    'FPEllipseBorder(off-screen)');
  MustTrue(R.FPEllipseBorder(1e30, 1e30, 10, 10),
    'FPEllipseBorder(off-screen)');
  MustTrue(R.FPEllipseInRectBorder(1e30, 1e30, 10, 10),
    'FPEllipseInRectBorder(off-screen)');
end;

procedure cCHXSDL3RendererSmokeTests.TestPolygonRanges;
var
  PArr: TSDLFPointDynArray;
  i: Integer;
begin
  // Invalid polygon ranges.
  SetLength(PArr, 4);
  for i := 0 to High(PArr) do
    PArr[i].Init(10 + i * 10, 10);
  MustFalse(R.PolygonBorder(PArr, 0, 10), 'PolygonBorder(count too big)');
  MustFalse(R.PolygonBorder(PArr, -1, 4), 'PolygonBorder(negative index)');
  MustTrue(R.PolygonBorder(PArr, 0, 0), 'PolygonBorder(empty)');

  // Huge polygon must be clipped to the viewport, not loop forever.
  SetLength(PArr, 4);
  PArr[0].Init(-1e30, -1e30);
  PArr[1].Init(1e30, -1e30);
  PArr[2].Init(1e30, 1e30);
  PArr[3].Init(-1e30, 1e30);
  MustTrue(R.FPPolygonFilled(PArr, 0, 4), 'FPPolygonFilled(huge)');
end;

procedure cCHXSDL3RendererSmokeTests.TestRegularPolygonLimits;
begin
  // Regular polygon safety limits.
  MustFalse(R.RegPolyCCBorder(10, 10, 10, 0), 'RegPolyCCBorder(NSides=0)');
  MustFalse(R.RegPolyCCBorder(10, 10, 10,
    MaxRegPolySides + 1), 'RegPolyCCBorder(NSides too big)');
end;

procedure cCHXSDL3RendererSmokeTests.TestSegments;
var
  PArr: TSDLFPointDynArray;
  SegArr: TSDLFSegmentDynArray;
begin
  // Segment array variant.
  SetLength(SegArr, 2);
  SegArr[0].P1.Init(0, 0); SegArr[0].P2.Init(10, 10);
  SegArr[1].P1.Init(10, 10); SegArr[1].P2.Init(20, 0);
  MustTrue(R.Segments(SegArr, 0, 0), 'Segments(array)');
  MustFalse(R.Segments(SegArr, 0, 5), 'Segments(array, bad count)');
end;

procedure cCHXSDL3RendererSmokeTests.TestColorStack;
begin
  // Color stack must stay balanced.
  MustTrue(R.PushDrawColor(1, 0, 0, 1), 'PushDrawColor');
  MustTrue(R.PushDrawColor(1, 0, 0, 1), 'PushDrawColor(same)');
  MustTrue(R.PopDrawColor, 'PopDrawColor');
  MustTrue(R.PopDrawColor, 'PopDrawColor');
end;

procedure cCHXSDL3RendererSmokeTests.TestLogicalPresentation;
begin
  // Logical presentation stack must survive failed pushes/pops.
  MustTrue(Win.PushRenderSize(160, 120), 'PushRenderSize');
  MustTrue(Win.PopRenderSize, 'PopRenderSize');
  MustTrue(Win.PushRenderSize(0, 0), 'PushRenderSize(0)');
  MustTrue(Win.PopRenderSize, 'PopRenderSize');
end;

{
  Main program
}

var
  MainTest: cCHXSDL3RendererSmokeTests;
  JSONWriter: cCHXTWJSON;

begin
  SDL_SetAppMetadata('SmokePrimitives', '1.0',
    'com.chixpy.SmokePrimitives');
  MainTest := cCHXSDL3RendererSmokeTests.Create;
  try
    MainTest.AddWriter(cCHXTWConsole);
    AddJSONWriter(MainTest, 'SmokePrimitives', JSONWriter);
    ExitCode := MainTest.RunAllCases;
    CheckJSONSaveError(JSONWriter, ExitCode);
  finally
    MainTest.Free;
  end;
end.
