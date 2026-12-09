unit uPrimPixelQuad;
{< cPrimPixelQuadTests family tests for CHXSDL3 renderer primitives. }
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

interface

uses
  SysUtils, Classes, CTypes, Math, SDL3,
  uCHXSDL3TypeHelpers,
  ucCHXSDL3Renderer,
  ucCHXTestGroup, uPrimPixelBase;

type

  { cPrimPixelQuadTests }

  cPrimPixelQuadTests = class(cPrimPixelTestBase)
  published
    procedure TestQuad;
    procedure TestQuadFilledConvex;
    procedure TestQuadFilledConcave;
    procedure TestQuadFilledCrossed;
    procedure TestQuadFilledDegenerate;
    procedure TestQuadFilledClipped;
    procedure TestQuadFillOnlyConvex;
    procedure TestQuadFillOnlyConcave;
    procedure TestQuadFillOnlyCrossed;
    procedure TestQuadFillOnlyThin;
  end;

implementation

procedure cPrimPixelQuadTests.TestQuad;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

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
end;

procedure cPrimPixelQuadTests.TestQuadFilledConvex;
var
  A, B: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  ClearBlack; SetRed;
  MustTrue(FRender.QuadFilled(100, 60, 160, 80, 150, 140, 90, 120),
    'QuadFilled convex');
  MustTrue(Capture(A), 'capture convex');

  CheckPixel(A, 125, 100, kRedR, kRedG, kRedB, kTol, 'convex center');
  CheckPixel(A, 170, 100, 0, 0, 0, kTol, 'convex outside right');
  CheckPixel(A, 110, 50, 0, 0, 0, kTol, 'convex outside top');
  CheckBoundsTol(A, 90, 60, 160, 140, 1, 'convex bbox');

  // Same area as a fan from the first vertex.
  ClearBlack;
  MustTrue(FRender.TriangleFilledRaw(100, 60, 160, 80, 150, 140),
    'convex triangle 1');
  MustTrue(FRender.TriangleFilledRaw(100, 60, 150, 140, 90, 120),
    'convex triangle 2');
  MustTrue(Capture(B), 'capture expected convex');
  CheckFrameEqual(A, B, 'convex == triangle fan');
end;

procedure cPrimPixelQuadTests.TestQuadFilledConcave;
var
  A, B: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  ClearBlack; SetRed;
  MustTrue(FRender.QuadFilled(100, 70, 180, 70, 120, 110, 100, 170),
    'QuadFilled concave');
  MustTrue(Capture(A), 'capture concave');

  CheckPixel(A, 140, 80, kRedR, kRedG, kRedB, kTol, 'concave upper lobe');
  CheckPixel(A, 105, 140, kRedR, kRedG, kRedB, kTol, 'concave lower lobe');
  CheckPixel(A, 150, 130, 0, 0, 0, kTol, 'concave notch empty');
  // Sharp tips are not rasterized down to the last pixel.
  CheckBoundsTol(A, 100, 70, 180, 170, 3, 'concave bbox');

  // Reflex vertex diagonal.
  ClearBlack;
  MustTrue(FRender.TriangleFilledRaw(120, 110, 100, 170, 100, 70),
    'reflex triangle 1');
  MustTrue(FRender.TriangleFilledRaw(120, 110, 100, 70, 180, 70),
    'reflex triangle 2');
  MustTrue(Capture(B), 'capture expected concave');
  CheckFrameEqual(A, B, 'concave == reflex diagonal');
end;

procedure cPrimPixelQuadTests.TestQuadFilledCrossed;
var
  A, B: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  ClearBlack; SetRed;
  MustTrue(FRender.QuadFilled(100, 70, 180, 170, 100, 170, 180, 70),
    'QuadFilled crossed');
  MustTrue(Capture(A), 'capture crossed');

  CheckPixel(A, 140, 90, kRedR, kRedG, kRedB, kTol, 'crossed top lobe');
  CheckPixel(A, 140, 150, kRedR, kRedG, kRedB, kTol, 'crossed bottom lobe');
  CheckPixel(A, 110, 120, 0, 0, 0, kTol, 'crossed left wedge');
  CheckPixel(A, 170, 120, 0, 0, 0, kTol, 'crossed right wedge');
  CheckBoundsTol(A, 100, 70, 180, 170, 1, 'crossed bbox');

  // Even-odd is the two lobes around the crossing point.
  ClearBlack;
  MustTrue(FRender.TriangleFilledRaw(140, 120, 180, 170, 100, 170),
    'bowtie lobe 1');
  MustTrue(FRender.TriangleFilledRaw(140, 120, 180, 70, 100, 70),
    'bowtie lobe 2');
  MustTrue(Capture(B), 'capture expected crossed');
  CheckFrameEqual(A, B, 'crossed == two lobes');
end;

procedure cPrimPixelQuadTests.TestQuadFilledDegenerate;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  ClearBlack; SetRed;
  MustTrue(FRender.QuadFilled(50, 50, 100, 100, 150, 150, 200, 200),
    'QuadFilled collinear');
  MustTrue(Capture(F), 'capture collinear');
  CheckFrameEmpty(F, 'collinear draws nothing');

  ClearBlack; SetRed;
  MustTrue(FRender.QuadFilled(100, 100, 160, 100, 100, 100, 100, 160),
    'QuadFilled repeated opposite vertex');
  MustTrue(Capture(F), 'capture repeated vertex');
  CheckFrameEmpty(F, 'zero area draws nothing');
end;

procedure cPrimPixelQuadTests.TestQuadFilledClipped;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  ClearBlack; SetRed;
  MustTrue(FRender.QuadFilled(-60, 60, 60, -60, 180, 60, 60, 180),
    'QuadFilled clipped');
  MustTrue(Capture(F), 'capture clipped');
  CheckPixel(F, 60, 60, kRedR, kRedG, kRedB, kTol, 'clipped center');
  CheckBoundsTol(F, 0, 0, 180, 180, 2, 'clipped bbox');

  ClearBlack; SetRed;
  MustTrue(FRender.QuadFilled(-200, -200, -100, -200, -100, -100,
    -200, -100), 'QuadFilled fully outside');
  MustTrue(Capture(F), 'capture fully outside');
  CheckFrameEmpty(F, 'fully outside draws nothing');
end;

procedure cPrimPixelQuadTests.TestQuadFillOnlyConvex;
var
  A, B: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  ClearBlack; SetRed;
  MustTrue(FRender.QuadFillOnly(60, 60, 100, 60, 100, 100, 60, 100),
    'QuadFillOnly convex');
  MustTrue(Capture(A), 'capture fill only convex');

  CheckPixel(A, 80, 80, kRedR, kRedG, kRedB, kTol, 'fill only center');
  CheckPixel(A, 59, 80, 0, 0, 0, kTol, 'fill only outside left');
  CheckPixel(A, 100, 80, 0, 0, 0, kTol, 'fill only outside right');
  CheckPixel(A, 80, 59, 0, 0, 0, kTol, 'fill only outside top');
  CheckPixel(A, 80, 100, 0, 0, 0, kTol, 'fill only outside bottom');

  // Same as the 0.5 inset square, boundary pixels included.
  ClearBlack;
  MustTrue(FRender.TriangleFilledRaw(60.5, 60.5, 99.5, 60.5, 99.5, 99.5),
    'inset square triangle 1');
  MustTrue(FRender.TriangleFilledRaw(60.5, 60.5, 99.5, 99.5, 60.5, 99.5),
    'inset square triangle 2');
  MustTrue(Capture(B), 'capture inset square');
  CheckFrameEqual(A, B, 'fill only == inset square');
end;

procedure cPrimPixelQuadTests.TestQuadFillOnlyConcave;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  ClearBlack; SetRed;
  MustTrue(FRender.QuadFillOnly(100, 70, 180, 70, 120, 110, 100, 170),
    'QuadFillOnly concave');
  MustTrue(Capture(F), 'capture fill only concave');

  CheckPixel(F, 140, 85, kRedR, kRedG, kRedB, kTol, 'fill only upper lobe');
  CheckPixel(F, 105, 140, kRedR, kRedG, kRedB, kTol, 'fill only lower lobe');
  CheckPixel(F, 150, 130, 0, 0, 0, kTol, 'fill only notch empty');
  CheckPixel(F, 99, 100, 0, 0, 0, kTol, 'fill only outside left');
  CheckPixel(F, 102, 100, kRedR, kRedG, kRedB, kTol, 'fill only left inside');
end;

procedure cPrimPixelQuadTests.TestQuadFillOnlyCrossed;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  ClearBlack; SetRed;
  MustTrue(FRender.QuadFillOnly(100, 70, 180, 170, 100, 170, 180, 70),
    'QuadFillOnly crossed');
  MustTrue(Capture(F), 'capture fill only crossed');

  CheckPixel(F, 140, 90, kRedR, kRedG, kRedB, kTol, 'fill only crossed top');
  CheckPixel(F, 140, 150, kRedR, kRedG, kRedB, kTol,
    'fill only crossed bottom');
  CheckPixel(F, 110, 120, 0, 0, 0, kTol, 'fill only crossed left wedge');
  CheckPixel(F, 170, 120, 0, 0, 0, kTol, 'fill only crossed right wedge');
end;

procedure cPrimPixelQuadTests.TestQuadFillOnlyThin;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  // The 0.5 inset collapses: nothing can be filled.
  ClearBlack; SetRed;
  MustTrue(FRender.QuadFillOnly(100, 100, 200, 100, 200, 100.2, 100, 100.2),
    'QuadFillOnly thin');
  MustTrue(Capture(F), 'capture fill only thin');
  CheckFrameEmpty(F, 'thin quad draws nothing');
end;

end.
