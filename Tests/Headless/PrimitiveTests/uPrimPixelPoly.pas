unit uPrimPixelPoly;
{< cPrimPixelPolyTests family tests for CHXSDL3 renderer primitives. }
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

interface

uses
  SysUtils, Classes, CTypes, Math, SDL3,
  uCHXSDL3TypeHelpers,
  ucCHXSDL3Renderer,
  ucCHXTestGroup, uPrimPixelBase;

type

  { cPrimPixelPolyTests }

  cPrimPixelPolyTests = class(cPrimPixelTestBase)
  published
    procedure TestTriangleQuadPolygon;
    procedure TestRegPoly;
  end;

implementation

procedure cPrimPixelPolyTests.TestTriangleQuadPolygon;
var
  F: TFrame;
  PArr: TSDLFPointDynArray;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  // Triangle border.
  ClearBlack; SetRed;
  MustTrue(FRender.FPTriangleBorder(60, 20, 100, 20, 80, 60),
    'FPTriangleBorder');
  MustTrue(Capture(F), 'capture triangle border');
  CheckPixel(F, 60, 20, kRedR, kRedG, kRedB, kTol, 'triangle v1');
  CheckPixel(F, 100, 20, kRedR, kRedG, kRedB, kTol, 'triangle v2');
  CheckPixel(F, 80, 60, kRedR, kRedG, kRedB, kTol, 'triangle v3');
  CheckPixel(F, 80, 20, kRedR, kRedG, kRedB, kTol, 'triangle top middle');
  CheckPixel(F, 70, 40, kRedR, kRedG, kRedB, kTol, 'triangle left middle');
  CheckPixel(F, 90, 40, kRedR, kRedG, kRedB, kTol, 'triangle right middle');
  CheckPixel(F, 80, 33, 0, 0, 0, kTol, 'triangle center empty');
  CheckBounds(F, 59, 19, 100, 59, 'triangle border bbox');

  // Triangle filled.
  ClearBlack; SetRed;
  MustTrue(FRender.FPTriangleFilled(60, 20, 100, 20, 80, 60),
    'FPTriangleFilled');
  MustTrue(Capture(F), 'capture triangle filled');
  CheckPixel(F, 80, 33, kRedR, kRedG, kRedB, kTol, 'triangle center');
  CheckPixel(F, 80, 25, kRedR, kRedG, kRedB, kTol, 'triangle inside top');
  CheckPixel(F, 80, 50, kRedR, kRedG, kRedB, kTol, 'triangle inside bottom');
  CheckPixel(F, 59, 20, 0, 0, 0, kTol, 'triangle outside left');
  CheckPixel(F, 101, 20, 0, 0, 0, kTol, 'triangle outside right');
  CheckPixel(F, 80, 61, 0, 0, 0, kTol, 'triangle outside bottom');
  CheckBoundsTol(F, 59, 19, 99, 59, 1, 'triangle filled bbox');

  // Quad border.
  ClearBlack; SetRed;
  MustTrue(FRender.FPQuadBorder(60, 60, 100, 60, 100, 100, 60, 100),
    'FPQuadBorder');
  MustTrue(Capture(F), 'capture quad border');
  CheckPixel(F, 60, 60, kRedR, kRedG, kRedB, kTol, 'quad corner 1');
  CheckPixel(F, 100, 60, kRedR, kRedG, kRedB, kTol, 'quad corner 2');
  CheckPixel(F, 100, 100, kRedR, kRedG, kRedB, kTol, 'quad corner 3');
  CheckPixel(F, 60, 100, kRedR, kRedG, kRedB, kTol, 'quad corner 4');
  CheckPixel(F, 80, 60, kRedR, kRedG, kRedB, kTol, 'quad top middle');
  CheckPixel(F, 80, 100, kRedR, kRedG, kRedB, kTol, 'quad bottom middle');
  CheckPixel(F, 60, 80, kRedR, kRedG, kRedB, kTol, 'quad left middle');
  CheckPixel(F, 100, 80, kRedR, kRedG, kRedB, kTol, 'quad right middle');
  CheckPixel(F, 80, 80, 0, 0, 0, kTol, 'quad center empty');
  CheckBounds(F, 60, 60, 100, 100, 'quad border bbox');

  // Quad filled.
  ClearBlack; SetRed;
  MustTrue(FRender.FPQuadFilled(60, 60, 100, 60, 100, 100, 60, 100),
    'FPQuadFilled');
  MustTrue(Capture(F), 'capture quad filled');
  CheckPixel(F, 80, 80, kRedR, kRedG, kRedB, kTol, 'quad center');
  CheckPixel(F, 70, 70, kRedR, kRedG, kRedB, kTol, 'quad inside');
  CheckPixel(F, 58, 60, 0, 0, 0, kTol, 'quad outside left');
  CheckPixel(F, 101, 60, 0, 0, 0, kTol, 'quad outside right');
  CheckPixel(F, 80, 58, 0, 0, 0, kTol, 'quad outside top');
  CheckPixel(F, 80, 101, 0, 0, 0, kTol, 'quad outside bottom');
  CheckBoundsTol(F, 59, 59, 100, 99, 1, 'quad filled bbox');

  // Polygon border/filled/fill-only.
  SetLength(PArr, 4);
  PArr[0].Init(10, 10);
  PArr[1].Init(50, 10);
  PArr[2].Init(50, 50);
  PArr[3].Init(10, 50);

  ClearBlack; SetRed;
  MustTrue(FRender.FPPolygonBorder(PArr), 'FPPolygonBorder');
  MustTrue(Capture(F), 'capture polygon border');
  CheckPixel(F, 10, 10, kRedR, kRedG, kRedB, kTol, 'polygon corner 1');
  CheckPixel(F, 50, 10, kRedR, kRedG, kRedB, kTol, 'polygon corner 2');
  CheckPixel(F, 50, 50, kRedR, kRedG, kRedB, kTol, 'polygon corner 3');
  CheckPixel(F, 10, 50, kRedR, kRedG, kRedB, kTol, 'polygon corner 4');
  CheckPixel(F, 30, 10, kRedR, kRedG, kRedB, kTol, 'polygon top middle');
  CheckPixel(F, 30, 50, kRedR, kRedG, kRedB, kTol, 'polygon bottom middle');
  CheckPixel(F, 30, 30, 0, 0, 0, kTol, 'polygon center empty');
  CheckBounds(F, 10, 10, 50, 50, 'polygon border bbox');

  ClearBlack; SetRed;
  MustTrue(FRender.FPPolygonFilled(PArr), 'FPPolygonFilled');
  MustTrue(Capture(F), 'capture polygon filled');
  CheckPixel(F, 30, 30, kRedR, kRedG, kRedB, kTol, 'polygon center');
  CheckPixel(F, 20, 20, kRedR, kRedG, kRedB, kTol, 'polygon inside');
  CheckPixel(F, 8, 10, 0, 0, 0, kTol, 'polygon outside left');
  CheckPixel(F, 51, 10, 0, 0, 0, kTol, 'polygon outside right');
  CheckPixel(F, 30, 8, 0, 0, 0, kTol, 'polygon outside top');
  CheckPixel(F, 30, 51, 0, 0, 0, kTol, 'polygon outside bottom');
  CheckBoundsTol(F, 9, 9, 50, 49, 1, 'polygon filled bbox');

  ClearBlack; SetRed;
  MustTrue(FRender.FPPolygonBorder(PArr), 'polygon fill-only border');
  SetBlue;
  MustTrue(FRender.FPPolygonFillOnly(PArr), 'FPPolygonFillOnly');
  MustTrue(Capture(F), 'capture polygon fill-only');
  CheckPixel(F, 30, 30, kBlueR, kBlueG, kBlueB, kTol,
    'polygon fill-only center');
  CheckPixel(F, 10, 10, kRedR, kRedG, kRedB, kTol,
    'polygon fill-only corner border');
  CheckPixel(F, 30, 10, kRedR, kRedG, kRedB, kTol,
    'polygon fill-only top border');
  CheckPixel(F, 20, 20, kBlueR, kBlueG, kBlueB, kTol,
    'polygon fill-only inside');
end;

procedure cPrimPixelPolyTests.TestRegPoly;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  // Regular polygon (CC) border: diamond, integer vertices.
  // n=4, R=10, center (40,40), angle 0 => (40,30),(50,40),(40,50),(30,40)
  ClearBlack; SetRed;
  MustTrue(FRender.RegPolyCCBorder(40, 40, 10, 4, 0), 'RegPolyCCBorder');
  MustTrue(Capture(F), 'capture regpoly border');
  CheckPixel(F, 40, 30, kRedR, kRedG, kRedB, kTol, 'regpoly top vertex');
  CheckPixel(F, 45, 35, kRedR, kRedG, kRedB, kTol, 'regpoly top-right edge');
  CheckPixel(F, 40, 40, 0, 0, 0, kTol, 'regpoly center empty');

  // Filled should cover the raw geometry area.
  ClearBlack; SetRed;
  MustTrue(FRender.RegPolyCCFilled(40, 40, 10, 4, 0), 'RegPolyCCFilled');
  MustTrue(Capture(F), 'capture regpoly filled');
  CheckPixel(F, 43, 37, kRedR, kRedG, kRedB, kTol, 'regpoly filled inside');
  CheckPixel(F, 40, 18, 0, 0, 0, kTol, 'regpoly filled outside top');

  // Fill-only over border: inside filled, border edge keeps border.
  ClearBlack; SetRed;
  MustTrue(FRender.RegPolyCCBorder(40, 40, 10, 4, 0), 'regpoly fill-only border');
  SetBlue;
  MustTrue(FRender.RegPolyCCFillOnly(40, 40, 10, 4, 0), 'RegPolyCCFillOnly');
  MustTrue(Capture(F), 'capture regpoly fill-only');
  CheckPixel(F, 43, 37, kBlueR, kBlueG, kBlueB, kTol,
    'regpoly fill-only inside');
  CheckPixel(F, 40, 30, kRedR, kRedG, kRedB, kTol,
    'regpoly fill-only top vertex keeps border');
  CheckPixel(F, 45, 35, kRedR, kRedG, kRedB, kTol,
    'regpoly fill-only edge keeps border');

  // Edge-inset regression (n=3): circumradius inset must be 0.5/cos(pi/n),
  // not 0.5. For R=20, n=3, angle 0, center (100,120):
  // border top vertex = (100,100); correct fill-only top = (100,101).
  ClearBlack; SetRed;
  MustTrue(FRender.RegPolyCCBorder(100, 120, 20, 3, 0), 'regpoly tri border');
  SetBlue;
  MustTrue(FRender.RegPolyCCFillOnly(100, 120, 20, 3, 0), 'regpoly tri fill-only');
  MustTrue(Capture(F), 'capture regpoly tri fill-only');
  CheckPixel(F, 100, 120, kBlueR, kBlueG, kBlueB, kTol,
    'regpoly tri fill-only center');
  CheckPixel(F, 100, 100, kRedR, kRedG, kRedB, kTol,
    'regpoly tri top vertex keeps border');
  CheckPixel(F, 100, 105, kBlueR, kBlueG, kBlueB, kTol,
    'regpoly tri inside below top');

  // SS variant delegates to CC.
  ClearBlack; SetRed;
  MustTrue(FRender.RegPolySSBorder(40, 40, 20 * sin(Pi / 4), 4, 0),
    'RegPolySSBorder');
  MustTrue(Capture(F), 'capture regpoly ss border');
  CheckPixel(F, 40, 30, kRedR, kRedG, kRedB, kTol, 'regpoly ss top vertex');
  CheckPixel(F, 45, 35, kRedR, kRedG, kRedB, kTol, 'regpoly ss edge');
  CheckPixel(F, 40, 40, 0, 0, 0, kTol, 'regpoly ss center empty');
end;

end.