unit uPrimPixelPolygon;
{< cPrimPixelPolygonTests family tests for CHXSDL3 renderer primitives. }
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

interface

uses
  SysUtils, Classes, CTypes, Math, SDL3,
  uCHXSDL3TypeHelpers,
  ucCHXSDL3Renderer,
  ucCHXTestGroup, uPrimPixelBase;

type

  { cPrimPixelPolygonTests }

  cPrimPixelPolygonTests = class(cPrimPixelTestBase)
  published
    procedure TestPolygon;
    procedure TestPolygonFilledDefault;
    procedure TestPolygonFillOnlyDefault;
    procedure TestPolygonAlphaDefault;
    procedure TestFPPolygonAlignment;
  end;

implementation

procedure cPrimPixelPolygonTests.TestPolygon;
var
  F: TFrame;
  PArr: TSDLFPointDynArray;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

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

procedure cPrimPixelPolygonTests.TestPolygonFilledDefault;
var
  F, G: TFrame;
  PArr: TSDLFPointDynArray;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  // Convex pentagon.
  SetLength(PArr, 5);
  PArr[0].Init(100, 50);
  PArr[1].Init(150, 80);
  PArr[2].Init(130, 140);
  PArr[3].Init(70, 140);
  PArr[4].Init(50, 80);

  ClearBlack; SetRed;
  MustTrue(FRender.PolygonFilled(PArr), 'PolygonFilled convex');
  MustTrue(Capture(F), 'capture convex filled');

  CheckPixel(F, 100, 100, kRedR, kRedG, kRedB, kTol, 'convex center');
  CheckPixel(F, 30, 100, 0, 0, 0, kTol, 'convex outside left');
  CheckBoundsTol(F, 50, 50, 150, 140, 2, 'convex filled bbox');

  // Concave L-shape.
  SetLength(PArr, 6);
  PArr[0].Init(60, 40);
  PArr[1].Init(140, 40);
  PArr[2].Init(140, 80);
  PArr[3].Init(100, 80);
  PArr[4].Init(100, 140);
  PArr[5].Init(60, 140);

  ClearBlack; SetRed;
  MustTrue(FRender.PolygonFilled(PArr), 'PolygonFilled concave');
  MustTrue(Capture(F), 'capture concave filled');

  CheckPixel(F, 80, 60, kRedR, kRedG, kRedB, kTol, 'concave top left');
  CheckPixel(F, 120, 60, kRedR, kRedG, kRedB, kTol, 'concave top right');
  CheckPixel(F, 80, 120, kRedR, kRedG, kRedB, kTol, 'concave bottom left');
  CheckPixel(F, 120, 120, 0, 0, 0, kTol, 'concave notch empty');
  CheckBoundsTol(F, 60, 40, 140, 140, 1, 'concave filled bbox');

  // Self-intersecting pentagram: must use the scanline fallback.
  SetLength(PArr, 5);
  PArr[0].Init(100, 40);
  PArr[1].Init(130, 140);
  PArr[2].Init(50, 90);
  PArr[3].Init(150, 90);
  PArr[4].Init(70, 140);

  ClearBlack; SetRed;
  MustTrue(FRender.PolygonFilled(PArr), 'PolygonFilled crossed');
  MustTrue(Capture(F), 'capture crossed filled');

  MustTrue(CountNonBg(F) > 0, 'crossed filled is not empty');

  ClearBlack; SetRed;
  MustTrue(FRender.PolygonFilledScanlines(PArr, 0, Length(PArr), 1),
    'PolygonFilledScanlines crossed');
  MustTrue(Capture(G), 'capture crossed scanline reference');
  CheckFrameEqual(F, G, 'crossed uses scanline fallback');
end;

procedure cPrimPixelPolygonTests.TestPolygonFillOnlyDefault;
var
  F: TFrame;
  PArr: TSDLFPointDynArray;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  SetLength(PArr, 6);
  PArr[0].Init(60, 40);
  PArr[1].Init(140, 40);
  PArr[2].Init(140, 80);
  PArr[3].Init(100, 80);
  PArr[4].Init(100, 140);
  PArr[5].Init(60, 140);

  ClearBlack; SetRed;
  MustTrue(FRender.PolygonBorder(PArr), 'polygon fill-only border');
  SetBlue;
  MustTrue(FRender.PolygonFillOnly(PArr), 'PolygonFillOnly');
  MustTrue(Capture(F), 'capture polygon fill-only');

  CheckPixel(F, 80, 60, kBlueR, kBlueG, kBlueB, kTol,
    'fill-only inside');
  CheckPixel(F, 120, 120, 0, 0, 0, kTol, 'fill-only notch empty');
  CheckAnyPixel(F, 58, 60, 61, 60, kRedR, kRedG, kRedB, kTol,
    'fill-only border left');
end;

procedure cPrimPixelPolygonTests.TestPolygonAlphaDefault;
var
  F: TFrame;
  PArr: TSDLFPointDynArray;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  SetLength(PArr, 5);
  PArr[0].Init(100, 50);
  PArr[1].Init(150, 80);
  PArr[2].Init(130, 140);
  PArr[3].Init(70, 140);
  PArr[4].Init(50, 80);

  ClearBlack;
  MustTrue(FRender.SetDrawColor(1, 0, 0, 0.5), 'set polygon alpha');
  MustTrue(FRender.PolygonFilled(PArr), 'PolygonFilled alpha');
  MustTrue(Capture(F), 'capture polygon alpha');
  CheckPixel(F, 100, 100, 128, 0, 0, kAlphaTol, 'polygon alpha center');
end;

procedure cPrimPixelPolygonTests.TestFPPolygonAlignment;
var
  PArr: TSDLFPointDynArray;
  A, B: TFrame;
  aMinX, aMinY, aMaxX, aMaxY: Integer;
  bMinX, bMinY, bMaxX, bMaxY: Integer;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  // Fractional vertices: border rounds them, so the fill must start on the
  // same rows instead of truncating the fractional scanline.
  SetLength(PArr, 4);
  PArr[0].Init(50.4, 40.6);
  PArr[1].Init(120.7, 45.3);
  PArr[2].Init(110.2, 100.8);
  PArr[3].Init(60.5, 95.4);

  ClearBlack; SetRed;
  MustTrue(FRender.FPPolygonBorder(PArr), 'FP border alignment');
  MustTrue(Capture(A), 'capture FP border alignment');
  MustTrue(BoundingBox(A, aMinX, aMinY, aMaxX, aMaxY), 'border bbox');

  ClearBlack; SetRed;
  MustTrue(FRender.FPPolygonFilled(PArr), 'FP filled alignment');
  MustTrue(Capture(B), 'capture FP filled alignment');
  MustTrue(BoundingBox(B, bMinX, bMinY, bMaxX, bMaxY), 'filled bbox');

  MustTrue(bMinY = aMinY,
    Format('filled top %d == border top %d', [bMinY, aMinY]));
  MustTrue(bMinX >= aMinX, 'filled left inside border');
  MustTrue(bMaxX <= aMaxX, 'filled right inside border');
  MustTrue(bMaxY <= aMaxY, 'filled bottom inside border');
end;

end.
