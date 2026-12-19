unit uPrimPixelSegment;
{< cPrimPixelSegmentTests family tests for CHXSDL3 renderer primitives. }
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

interface

uses
  SysUtils, Classes, CTypes, Math, SDL3,
  uCHXSDL3TypeHelpers,
  ucCHXSDL3Renderer,
  ucCHXTestGroup, uPrimPixelBase;

type

  { cPrimPixelSegmentTests }

  cPrimPixelSegmentTests = class(cPrimPixelTestBase)
  published
    procedure TestSegmentBorder;
    procedure TestSegmentFilled;
    procedure TestSegmentFillOnly;
    procedure TestSegmentDirection;
    procedure TestSegmentEllipse;
    procedure TestSegmentFullTurn;
    procedure TestSegmentVertices;
    procedure TestSegmentDegenerate;
  end;

implementation

procedure cPrimPixelSegmentTests.TestSegmentBorder;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');
  ClearBlack; SetRed;
  MustTrue(FRender.SegmentCBorder(160, 120, 40, 0, Pi / 2, True, 2),
    'SegmentCBorder quarter');
  MustTrue(Capture(F), 'capture SegmentCBorder quarter');

  CheckAnyPixel(F, 198, 118, 202, 122, kRedR, kRedG, kRedB, kTol,
    'segment arc right');
  CheckAnyPixel(F, 158, 78, 162, 82, kRedR, kRedG, kRedB, kTol,
    'segment arc top');
  CheckAnyPixel(F, 185, 89, 191, 96, kRedR, kRedG, kRedB, kTol,
    'segment arc diagonal');
  CheckAnyPixel(F, 177, 97, 183, 103, kRedR, kRedG, kRedB, kTol,
    'segment chord');
  CheckPixel(F, 160, 120, 0, 0, 0, kTol, 'segment center empty');
  CheckPixel(F, 160, 100, 0, 0, 0, kTol, 'segment concave side empty');
  CheckPixel(F, 120, 120, 0, 0, 0, kTol, 'segment left empty');
  CheckPixel(F, 160, 160, 0, 0, 0, kTol, 'segment bottom empty');
  CheckBoundsTol(F, 160, 80, 200, 120, 1, 'segment border bbox');

  // Default automatic density matches the explicit value for R = 40.
  ClearBlack; SetRed;
  MustTrue(FRender.SegmentCBorder(160, 120, 40, 0, Pi / 2, True, 2),
    'SegmentCBorder explicit');
  MustTrue(Capture(F), 'capture explicit');
  ClearBlack; SetRed;
  MustTrue(FRender.SegmentCBorder(160, 120, 40, 0, Pi / 2, True),
    'SegmentCBorder auto');
  MustTrue(Capture(F), 'capture auto');
  CheckBoundsTol(F, 160, 80, 200, 120, 1, 'segment auto bbox');

  // Negative radius is normalized to its absolute value.
  ClearBlack; SetRed;
  MustTrue(FRender.SegmentCBorder(160, 120, -40, 0, Pi / 2, True, 2),
    'SegmentCBorder negative radius');
  MustTrue(Capture(F), 'capture negative radius');
  CheckBoundsTol(F, 160, 80, 200, 120, 1, 'segment negative radius bbox');
end;

procedure cPrimPixelSegmentTests.TestSegmentFilled;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');
  ClearBlack; SetRed;
  MustTrue(FRender.SegmentCFilled(160, 120, 40, 0, Pi / 2, True, 2),
    'SegmentCFilled quarter');
  MustTrue(Capture(F), 'capture SegmentCFilled quarter');

  CheckPixel(F, 184, 98, kRedR, kRedG, kRedB, kTol, 'segment fill inside');
  CheckPixel(F, 160, 120, 0, 0, 0, kTol, 'segment fill center empty');
  CheckPixel(F, 160, 100, 0, 0, 0, kTol, 'segment fill concave side empty');
  CheckPixel(F, 120, 120, 0, 0, 0, kTol, 'segment fill left empty');
  CheckPixel(F, 160, 160, 0, 0, 0, kTol, 'segment fill bottom empty');
  CheckBoundsTol(F, 160, 80, 200, 120, 1, 'segment filled bbox');

  // Base overload draws fill first and border afterwards.
  ClearBlack;
  MustTrue(FRender.SegmentC(160, 120, 40, 0, Pi / 2,
    SDLFColor(1, 0, 0, 1), SDLFColor(0, 0, 1, 1), True, 2),
    'SegmentC colors');
  MustTrue(Capture(F), 'capture SegmentC colors');
  CheckPixel(F, 184, 98, kBlueR, kBlueG, kBlueB, kTol,
    'segment colors fill');
  CheckAnyPixel(F, 158, 78, 162, 82, kRedR, kRedG, kRedB, kTol,
    'segment colors arc border');
  CheckAnyPixel(F, 177, 97, 183, 103, kRedR, kRedG, kRedB, kTol,
    'segment colors chord border');
  CheckPixel(F, 160, 120, 0, 0, 0, kTol, 'segment colors center empty');

  // FillOnly draws the interior without the border.
  ClearBlack; SetBlue;
  MustTrue(FRender.SegmentCFillOnly(160, 120, 40, 0, Pi / 2, True, 2),
    'SegmentCFillOnly quarter');
  MustTrue(Capture(F), 'capture SegmentCFillOnly quarter');
  CheckPixel(F, 184, 98, kBlueR, kBlueG, kBlueB, kTol,
    'segment fill-only inside');
  CheckPixel(F, 160, 120, 0, 0, 0, kTol, 'segment fill-only center empty');
  CheckPixel(F, 120, 120, 0, 0, 0, kTol, 'segment fill-only left empty');
end;

procedure cPrimPixelSegmentTests.TestSegmentFillOnly;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  // Partial sweeps use a non-overlapping triangle fan, so translucent fill
  // keeps a uniform alpha across the whole segment.
  ClearBlack;
  MustTrue(FRender.SetDrawColor(1, 0, 0, 0.5), 'segment fill-only alpha color');
  MustTrue(FRender.SegmentCFillOnly(160, 120, 40, 0, Pi / 2, True, 2),
    'SegmentCFillOnly alpha quarter');
  MustTrue(Capture(F), 'capture SegmentCFillOnly alpha quarter');
  CheckPixel(F, 184, 98, 128, 0, 0, kAlphaTol,
    'segment fill-only alpha inside 1');
  CheckPixel(F, 180, 95, 128, 0, 0, kAlphaTol,
    'segment fill-only alpha inside 2');
  CheckPixel(F, 160, 120, 0, 0, 0, kTol,
    'segment fill-only alpha center empty');

  // Major sweep (270 degrees): the fan from the chord midpoint covers the
  // region around the center and excludes the small cap beyond the chord.
  ClearBlack; SetBlue;
  MustTrue(FRender.SegmentCFillOnly(160, 120, 40, 0, -Pi / 2, True, 2),
    'SegmentCFillOnly major');
  MustTrue(Capture(F), 'capture SegmentCFillOnly major');
  CheckPixel(F, 160, 120, kBlueR, kBlueG, kBlueB, kTol,
    'segment fill-only major center');
  CheckPixel(F, 160, 100, kBlueR, kBlueG, kBlueB, kTol,
    'segment fill-only major top');
  CheckPixel(F, 190, 145, 0, 0, 0, kTol,
    'segment fill-only major chord cap empty');

  // Elliptical major sweep.
  ClearBlack; SetBlue;
  MustTrue(FRender.SegmentEFillOnly(160, 120, 50, 25, 0, -Pi / 2, True, 4),
    'SegmentEFillOnly major');
  MustTrue(Capture(F), 'capture SegmentEFillOnly major');
  CheckPixel(F, 160, 120, kBlueR, kBlueG, kBlueB, kTol,
    'ellipse segment fill-only major center');
  CheckPixel(F, 135, 120, kBlueR, kBlueG, kBlueB, kTol,
    'ellipse segment fill-only major left');
  CheckPixel(F, 195, 130, 0, 0, 0, kTol,
    'ellipse segment fill-only major chord cap empty');
end;

procedure cPrimPixelSegmentTests.TestSegmentDirection;
var
  A, B: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  // Clockwise quarter from right to bottom.
  ClearBlack; SetRed;
  MustTrue(FRender.SegmentCFilled(160, 120, 40, 0, -Pi / 2, False, 2),
    'SegmentCFilled clockwise');
  MustTrue(Capture(A), 'capture SegmentCFilled clockwise');
  CheckPixel(A, 184, 146, kRedR, kRedG, kRedB, kTol,
    'segment cw fill inside');
  CheckPixel(A, 160, 120, 0, 0, 0, kTol, 'segment cw center empty');
  CheckPixel(A, 180, 100, 0, 0, 0, kTol, 'segment cw top empty');
  CheckBoundsTol(A, 160, 120, 200, 160, 1, 'segment cw bbox');

  // CCW wrap from bottom (270 deg) to right (360 deg) is the same region.
  // Different vertex order may change edge rasterization, so compare pixels.
  ClearBlack; SetRed;
  MustTrue(FRender.SegmentCFilled(160, 120, 40, 3 * Pi / 2, 2 * Pi,
    True, 2), 'SegmentCFilled wrap');
  MustTrue(Capture(B), 'capture SegmentCFilled wrap');
  CheckPixel(B, 184, 146, kRedR, kRedG, kRedB, kTol, 'segment wrap fill inside');
  CheckPixel(B, 160, 120, 0, 0, 0, kTol, 'segment wrap center empty');
  CheckPixel(B, 180, 100, 0, 0, 0, kTol, 'segment wrap top empty');
  CheckBoundsTol(B, 160, 120, 200, 160, 1, 'segment wrap bbox');

  // CCW from 0 to -Pi/2 sweeps 270 degrees through the major arc.
  ClearBlack; SetRed;
  MustTrue(FRender.SegmentCBorder(160, 120, 40, 0, -Pi / 2, True, 2),
    'SegmentCBorder major sweep');
  MustTrue(Capture(B), 'capture SegmentCBorder major sweep');
  CheckAnyPixel(B, 158, 78, 162, 82, kRedR, kRedG, kRedB, kTol,
    'segment major top');
  CheckAnyPixel(B, 115, 117, 122, 122, kRedR, kRedG, kRedB, kTol,
    'segment major left');
  CheckAnyPixel(B, 158, 158, 162, 164, kRedR, kRedG, kRedB, kTol,
    'segment major bottom');
  CheckPixel(B, 200, 140, 0, 0, 0, kTol, 'segment major bottom-right empty');
end;

procedure cPrimPixelSegmentTests.TestSegmentEllipse;
var
  A, B: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  ClearBlack; SetRed;
  MustTrue(FRender.SegmentEFilled(160, 120, 50, 25, 0, Pi / 2, True, 4),
    'SegmentEFilled quarter');
  MustTrue(Capture(A), 'capture SegmentEFilled quarter');
  CheckPixel(A, 193, 106, kRedR, kRedG, kRedB, kTol,
    'ellipse segment fill inside');
  CheckPixel(A, 160, 120, 0, 0, 0, kTol, 'ellipse segment center empty');
  CheckPixel(A, 120, 120, 0, 0, 0, kTol, 'ellipse segment left empty');
  CheckPixel(A, 160, 160, 0, 0, 0, kTol, 'ellipse segment bottom empty');
  CheckBoundsTol(A, 160, 95, 210, 120, 1, 'ellipse segment filled bbox');

  ClearBlack; SetRed;
  MustTrue(FRender.SegmentEBorder(160, 120, 50, 25, 0, Pi / 2, True, 4),
    'SegmentEBorder quarter');
  MustTrue(Capture(B), 'capture SegmentEBorder quarter');
  CheckAnyPixel(B, 208, 118, 212, 122, kRedR, kRedG, kRedB, kTol,
    'ellipse segment arc right');
  CheckAnyPixel(B, 158, 93, 162, 97, kRedR, kRedG, kRedB, kTol,
    'ellipse segment arc top');
  CheckAnyPixel(B, 192, 100, 198, 105, kRedR, kRedG, kRedB, kTol,
    'ellipse segment arc diagonal');
  CheckAnyPixel(B, 182, 104, 188, 111, kRedR, kRedG, kRedB, kTol,
    'ellipse segment chord');
  CheckPixel(B, 160, 120, 0, 0, 0, kTol, 'ellipse segment border center empty');
  CheckBoundsTol(B, 160, 95, 210, 120, 1, 'ellipse segment border bbox');

  // Clockwise quarter from right to bottom.
  ClearBlack; SetRed;
  MustTrue(FRender.SegmentEFilled(160, 120, 50, 25, 0, -Pi / 2, False, 4),
    'SegmentEFilled clockwise');
  MustTrue(Capture(A), 'capture SegmentEFilled clockwise');
  CheckPixel(A, 193, 134, kRedR, kRedG, kRedB, kTol,
    'ellipse segment cw fill inside');
  CheckPixel(A, 160, 120, 0, 0, 0, kTol, 'ellipse segment cw center empty');
  CheckPixel(A, 193, 106, 0, 0, 0, kTol, 'ellipse segment cw top empty');
  CheckBoundsTol(A, 160, 120, 210, 145, 1, 'ellipse segment cw bbox');

  // Ellipse colored overload: fill first, border afterwards.
  ClearBlack;
  MustTrue(FRender.SegmentE(160, 120, 50, 25, 0, Pi / 2,
    SDLFColor(1, 0, 0, 1), SDLFColor(0, 0, 1, 1), True, 4),
    'SegmentE colors quarter');
  MustTrue(Capture(A), 'capture SegmentE colors');
  CheckPixel(A, 193, 106, kBlueR, kBlueG, kBlueB, kTol,
    'ellipse segment colors fill');
  CheckAnyPixel(A, 208, 118, 212, 122, kRedR, kRedG, kRedB, kTol,
    'ellipse segment colors arc');
end;

procedure cPrimPixelSegmentTests.TestSegmentFullTurn;
var
  A, B: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  ClearBlack; SetRed;
  MustTrue(FRender.SegmentCBorder(160, 120, 40, 0, 2 * Pi, True, 2),
    'SegmentCBorder full');
  MustTrue(Capture(A), 'capture SegmentCBorder full');
  ClearBlack; SetRed;
  MustTrue(FRender.CircleBorder(160, 120, 40, 2), 'CircleBorder full');
  MustTrue(Capture(B), 'capture CircleBorder full');
  CheckFrameEqual(A, B, 'segment full border equals circle border');

  ClearBlack; SetRed;
  MustTrue(FRender.SegmentCFilled(160, 120, 40, 0, 2 * Pi, True, 2),
    'SegmentCFilled full');
  MustTrue(Capture(A), 'capture SegmentCFilled full');
  ClearBlack; SetRed;
  MustTrue(FRender.CircleFilled(160, 120, 40, 2), 'CircleFilled full');
  MustTrue(Capture(B), 'capture CircleFilled full');
  CheckFrameEqual(A, B, 'segment full filled equals circle filled');

  ClearBlack; SetRed;
  MustTrue(FRender.SegmentCFillOnly(160, 120, 40, 0, 2 * Pi, True, 2),
    'SegmentCFillOnly full');
  MustTrue(Capture(A), 'capture SegmentCFillOnly full');
  ClearBlack; SetRed;
  MustTrue(FRender.CircleFillOnly(160, 120, 40, 2),
    'CircleFillOnly full');
  MustTrue(Capture(B), 'capture CircleFillOnly full');
  CheckFrameEqual(A, B, 'segment full fill-only equals circle fill-only');

  // Full ellipse through SegmentE.
  ClearBlack; SetRed;
  MustTrue(FRender.SegmentEFilled(160, 120, 50, 25, 0, 2 * Pi, True, 4),
    'SegmentEFilled full');
  MustTrue(Capture(A), 'capture SegmentEFilled full');
  ClearBlack; SetRed;
  MustTrue(FRender.EllipseFilled(160, 120, 50, 25, 4),
    'EllipseFilled full');
  MustTrue(Capture(B), 'capture EllipseFilled full');
  CheckFrameEqual(A, B, 'ellipse segment full filled equals ellipse filled');
end;

procedure cPrimPixelSegmentTests.TestSegmentVertices;
var
  P: TSDLFPointDynArray;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  // Circle quarter with OctPoints = 2: (2 + 1) * 8 * 0.25 = 6 segments.
  FRender.SegmentCVertices(P, 100, 100, 20, 0, Pi / 2, True, 2);
  MustEqual(Length(P), 7, 'SegmentCVertices quarter count');
  MustTrue((Abs(P[0].X - 120) < 1e-3) and (Abs(P[0].Y - 100) < 1e-3),
    'SegmentCVertices start');
  MustTrue((Abs(P[High(P)].X - 100) < 1e-3)
    and (Abs(P[High(P)].Y - 80) < 1e-3), 'SegmentCVertices end');

  // Full turn omits the duplicated endpoint.
  FRender.SegmentCVertices(P, 100, 100, 20, 0, 2 * Pi, True, 2);
  MustEqual(Length(P), 24, 'SegmentCVertices full count');
  MustTrue((Abs(P[0].X - 120) < 1e-3) and (Abs(P[0].Y - 100) < 1e-3),
    'SegmentCVertices full start');
  MustTrue((Abs(P[High(P)].X - 120) > 0.1)
    or (Abs(P[High(P)].Y - 100) > 0.1),
    'SegmentCVertices full omits duplicate');

  // Ellipse quarter with QuadPoints = 4: (4 + 1) * 4 * 0.25 = 5 segments.
  FRender.SegmentEVertices(P, 100, 100, 30, 10, 0, Pi / 2, True, 4);
  MustEqual(Length(P), 6, 'SegmentEVertices quarter count');
  MustTrue((Abs(P[0].X - 130) < 1e-3) and (Abs(P[0].Y - 100) < 1e-3),
    'SegmentEVertices start');
  MustTrue((Abs(P[High(P)].X - 100) < 1e-3)
    and (Abs(P[High(P)].Y - 90) < 1e-3), 'SegmentEVertices end');

  // Degenerate inputs return an empty array.
  FRender.SegmentCVertices(P, 100, 100, 20, 1, 1);
  MustEqual(Length(P), 0, 'SegmentCVertices equal angles empty');
  FRender.SegmentCVertices(P, 100, 100, 0, 0, Pi / 2);
  MustEqual(Length(P), 0, 'SegmentCVertices zero radius empty');
  FRender.SegmentEVertices(P, 100, 100, 20, 0, 0, Pi / 2);
  MustEqual(Length(P), 0, 'SegmentEVertices zero RY empty');
end;

procedure cPrimPixelSegmentTests.TestSegmentDegenerate;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  ClearBlack; SetRed;
  MustTrue(FRender.SegmentCBorder(160, 120, 40, Pi / 3, Pi / 3, True, 2),
    'SegmentCBorder equal angles');
  MustTrue(FRender.SegmentCFilled(160, 120, 0, 0, Pi / 2, True, 2),
    'SegmentCFilled zero radius');
  MustTrue(FRender.SegmentEFilled(160, 120, 50, 0, 0, Pi / 2, True, 4),
    'SegmentEFilled zero RY');
  MustTrue(FRender.SegmentEBorder(160, 120, 0, 25, 0, Pi / 2, True, 4),
    'SegmentEBorder zero RX');
  MustTrue(Capture(F), 'capture degenerate segments');
  CheckFrameEmpty(F, 'degenerate segments empty');

  // Completely off-screen shapes are successful no-ops.
  ClearBlack; SetRed;
  MustTrue(FRender.SegmentCBorder(1000, 1000, 20, 0, Pi / 2),
    'SegmentCBorder off-screen');
  MustTrue(FRender.SegmentEFilled(1000, 1000, 30, 10, 0, Pi / 2),
    'SegmentEFilled off-screen');
  MustTrue(Capture(F), 'capture off-screen segments');
  CheckFrameEmpty(F, 'off-screen segments empty');

  // Radii above MaxRasterIterations are rejected.
  MustFalse(FRender.SegmentCBorder(160, 120, 1e30, 0, Pi / 2),
    'SegmentCBorder huge radius');
  MustFalse(FRender.SegmentCFilled(160, 120, 1e30, 0, Pi / 2),
    'SegmentCFilled huge radius');
  MustFalse(FRender.SegmentEFillOnly(160, 120, 1e30, 20, 0, Pi / 2),
    'SegmentEFillOnly huge RX');
end;

end.
