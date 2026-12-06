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
  MustTrue(FRender.SPTriangleBorder(60, 20, 100, 20, 80, 60),
    'SPTriangleBorder');
  MustTrue(Capture(F), 'capture triangle border');
  CheckPixel(F, 60, 20, kRedR, kRedG, kRedB, kTol, 'triangle v1');
  CheckPixel(F, 100, 20, kRedR, kRedG, kRedB, kTol, 'triangle v2');
  CheckPixel(F, 80, 60, kRedR, kRedG, kRedB, kTol, 'triangle v3');
  CheckPixel(F, 80, 20, kRedR, kRedG, kRedB, kTol, 'triangle top middle');
  CheckPixel(F, 70, 40, kRedR, kRedG, kRedB, kTol, 'triangle left middle');
  CheckPixel(F, 90, 40, kRedR, kRedG, kRedB, kTol, 'triangle right middle');
  CheckPixel(F, 80, 33, 0, 0, 0, kTol, 'triangle center empty');
  CheckBounds(F, 60, 20, 100, 60, 'triangle border bbox');

  // Triangle filled.
  ClearBlack; SetRed;
  MustTrue(FRender.SPTriangleFilled(60, 20, 100, 20, 80, 60),
    'SPTriangleFilled');
  MustTrue(Capture(F), 'capture triangle filled');
  CheckPixel(F, 80, 33, kRedR, kRedG, kRedB, kTol, 'triangle center');
  CheckPixel(F, 80, 25, kRedR, kRedG, kRedB, kTol, 'triangle inside top');
  CheckPixel(F, 80, 50, kRedR, kRedG, kRedB, kTol, 'triangle inside bottom');
  CheckPixel(F, 59, 20, 0, 0, 0, kTol, 'triangle outside left');
  CheckPixel(F, 101, 20, 0, 0, 0, kTol, 'triangle outside right');
  CheckPixel(F, 80, 61, 0, 0, 0, kTol, 'triangle outside bottom');
  CheckBoundsTol(F, 60, 20, 100, 60, 1, 'triangle filled bbox');

  // Quad border.
  ClearBlack; SetRed;
  MustTrue(FRender.SPQuadBorder(60, 60, 100, 60, 100, 100, 60, 100),
    'SPQuadBorder');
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
  MustTrue(FRender.SPQuadFilled(60, 60, 100, 60, 100, 100, 60, 100),
    'SPQuadFilled');
  MustTrue(Capture(F), 'capture quad filled');
  CheckPixel(F, 80, 80, kRedR, kRedG, kRedB, kTol, 'quad center');
  CheckPixel(F, 70, 70, kRedR, kRedG, kRedB, kTol, 'quad inside');
  CheckPixel(F, 59, 60, 0, 0, 0, kTol, 'quad outside left');
  CheckPixel(F, 101, 60, 0, 0, 0, kTol, 'quad outside right');
  CheckPixel(F, 80, 59, 0, 0, 0, kTol, 'quad outside top');
  CheckPixel(F, 80, 101, 0, 0, 0, kTol, 'quad outside bottom');
  CheckBoundsTol(F, 60, 60, 100, 100, 1, 'quad filled bbox');

  // Polygon border/filled/fill-only.
  SetLength(PArr, 4);
  PArr[0].Init(10, 10);
  PArr[1].Init(50, 10);
  PArr[2].Init(50, 50);
  PArr[3].Init(10, 50);

  ClearBlack; SetRed;
  MustTrue(FRender.SPPolygonBorder(PArr), 'SPPolygonBorder');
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
  MustTrue(FRender.SPPolygonFilled(PArr), 'SPPolygonFilled');
  MustTrue(Capture(F), 'capture polygon filled');
  CheckPixel(F, 30, 30, kRedR, kRedG, kRedB, kTol, 'polygon center');
  CheckPixel(F, 20, 20, kRedR, kRedG, kRedB, kTol, 'polygon inside');
  CheckPixel(F, 9, 10, 0, 0, 0, kTol, 'polygon outside left');
  CheckPixel(F, 51, 10, 0, 0, 0, kTol, 'polygon outside right');
  CheckPixel(F, 30, 9, 0, 0, 0, kTol, 'polygon outside top');
  CheckPixel(F, 30, 51, 0, 0, 0, kTol, 'polygon outside bottom');
  CheckBoundsTol(F, 10, 10, 50, 50, 1, 'polygon filled bbox');

  ClearBlack; SetRed;
  MustTrue(FRender.SPPolygonBorder(PArr), 'polygon fill-only border');
  SetBlue;
  MustTrue(FRender.SPPolygonFillOnly(PArr), 'SPPolygonFillOnly');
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

end.