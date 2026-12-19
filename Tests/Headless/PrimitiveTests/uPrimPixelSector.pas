unit uPrimPixelSector;
{< cPrimPixelSectorTests family tests for CHXSDL3 renderer primitives. }
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

interface

uses
  SysUtils, Classes, CTypes, Math, SDL3,
  uCHXSDL3TypeHelpers,
  ucCHXSDL3Renderer,
  ucCHXTestGroup, uPrimPixelBase;

type

  { cPrimPixelSectorTests }

  cPrimPixelSectorTests = class(cPrimPixelTestBase)
  published
    procedure TestSectorBorder;
    procedure TestSectorFilled;
    procedure TestSectorFillOnly;
    procedure TestSectorDirection;
    procedure TestSectorEllipse;
    procedure TestSectorFullTurn;
    procedure TestSectorVertices;
    procedure TestSectorDegenerate;
  end;

implementation

procedure cPrimPixelSectorTests.TestSectorBorder;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');
  ClearBlack; SetRed;
  MustTrue(FRender.SectorCBorder(160, 120, 40, 0, Pi / 2, True, 2),
    'SectorCBorder quarter');
  MustTrue(Capture(F), 'capture SectorCBorder quarter');

  CheckAnyPixel(F, 198, 118, 202, 122, kRedR, kRedG, kRedB, kTol,
    'sector arc right');
  CheckAnyPixel(F, 158, 78, 162, 82, kRedR, kRedG, kRedB, kTol,
    'sector arc top');
  CheckAnyPixel(F, 185, 89, 191, 96, kRedR, kRedG, kRedB, kTol,
    'sector arc diagonal');
  CheckAnyPixel(F, 178, 117, 183, 123, kRedR, kRedG, kRedB, kTol,
    'sector radius right');
  CheckAnyPixel(F, 157, 98, 163, 103, kRedR, kRedG, kRedB, kTol,
    'sector radius top');
  CheckPixel(F, 175, 105, 0, 0, 0, kTol, 'sector border interior empty');
  CheckPixel(F, 140, 120, 0, 0, 0, kTol, 'sector left empty');
  CheckPixel(F, 160, 160, 0, 0, 0, kTol, 'sector bottom empty');
  CheckBoundsTol(F, 160, 80, 200, 120, 1, 'sector border bbox');

  // Negative radius is normalized to its absolute value.
  ClearBlack; SetRed;
  MustTrue(FRender.SectorCBorder(160, 120, -40, 0, Pi / 2, True, 2),
    'SectorCBorder negative radius');
  MustTrue(Capture(F), 'capture negative radius');
  CheckBoundsTol(F, 160, 80, 200, 120, 1, 'sector negative radius bbox');
end;

procedure cPrimPixelSectorTests.TestSectorFilled;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');
  ClearBlack; SetRed;
  MustTrue(FRender.SectorCFilled(160, 120, 40, 0, Pi / 2, True, 2),
    'SectorCFilled quarter');
  MustTrue(Capture(F), 'capture SectorCFilled quarter');

  CheckPixel(F, 185, 105, kRedR, kRedG, kRedB, kTol, 'sector fill inside');
  CheckPixel(F, 193, 118, kRedR, kRedG, kRedB, kTol,
    'sector fill near arc');
  CheckPixel(F, 140, 120, 0, 0, 0, kTol, 'sector fill left empty');
  CheckPixel(F, 160, 160, 0, 0, 0, kTol, 'sector fill bottom empty');
  CheckPixel(F, 140, 100, 0, 0, 0, kTol, 'sector fill second quadrant empty');
  CheckBoundsTol(F, 160, 80, 200, 120, 1, 'sector filled bbox');

  // Base overload draws fill first and border afterwards.
  ClearBlack;
  MustTrue(FRender.SectorC(160, 120, 40, 0, Pi / 2,
    SDLFColor(1, 0, 0, 1), SDLFColor(0, 0, 1, 1), True, 2),
    'SectorC colors');
  MustTrue(Capture(F), 'capture SectorC colors');
  CheckPixel(F, 185, 105, kBlueR, kBlueG, kBlueB, kTol,
    'sector colors fill');
  CheckAnyPixel(F, 158, 78, 162, 82, kRedR, kRedG, kRedB, kTol,
    'sector colors arc border');
  CheckAnyPixel(F, 178, 117, 183, 123, kRedR, kRedG, kRedB, kTol,
    'sector colors radius border');

  // FillOnly draws the interior without the border.
  ClearBlack; SetBlue;
  MustTrue(FRender.SectorCFillOnly(160, 120, 40, 0, Pi / 2, True, 2),
    'SectorCFillOnly quarter');
  MustTrue(Capture(F), 'capture SectorCFillOnly quarter');
  CheckPixel(F, 185, 105, kBlueR, kBlueG, kBlueB, kTol,
    'sector fill-only inside');
  CheckPixel(F, 140, 120, 0, 0, 0, kTol, 'sector fill-only left empty');
  CheckPixel(F, 160, 160, 0, 0, 0, kTol, 'sector fill-only bottom empty');
end;

procedure cPrimPixelSectorTests.TestSectorFillOnly;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  // Partial sweeps use a non-overlapping triangle fan from the center, so
  // translucent fill keeps a uniform alpha across the whole sector.
  ClearBlack;
  MustTrue(FRender.SetDrawColor(1, 0, 0, 0.5), 'sector fill-only alpha color');
  MustTrue(FRender.SectorCFillOnly(160, 120, 40, 0, Pi / 2, True, 2),
    'SectorCFillOnly alpha quarter');
  MustTrue(Capture(F), 'capture SectorCFillOnly alpha quarter');
  CheckPixel(F, 170, 110, 128, 0, 0, kAlphaTol,
    'sector fill-only alpha near center');
  CheckPixel(F, 185, 105, 128, 0, 0, kAlphaTol,
    'sector fill-only alpha inside');
  CheckPixel(F, 140, 120, 0, 0, 0, kTol,
    'sector fill-only alpha left empty');

  // Major sweep (270 degrees): fills the reflex region and leaves the
  // excluded quadrant empty.
  ClearBlack; SetBlue;
  MustTrue(FRender.SectorCFillOnly(160, 120, 40, 0, -Pi / 2, True, 2),
    'SectorCFillOnly major');
  MustTrue(Capture(F), 'capture SectorCFillOnly major');
  CheckPixel(F, 165, 115, kBlueR, kBlueG, kBlueB, kTol,
    'sector fill-only major near center');
  CheckPixel(F, 185, 105, kBlueR, kBlueG, kBlueB, kTol,
    'sector fill-only major inside');
  CheckPixel(F, 180, 140, 0, 0, 0, kTol,
    'sector fill-only major excluded quadrant empty');

  // Elliptical major sweep.
  ClearBlack; SetBlue;
  MustTrue(FRender.SectorEFillOnly(160, 120, 50, 25, 0, -Pi / 2, True, 4),
    'SectorEFillOnly major');
  MustTrue(Capture(F), 'capture SectorEFillOnly major');
  CheckPixel(F, 165, 115, kBlueR, kBlueG, kBlueB, kTol,
    'ellipse sector fill-only major near center');
  CheckPixel(F, 150, 110, kBlueR, kBlueG, kBlueB, kTol,
    'ellipse sector fill-only major inside');
  CheckPixel(F, 190, 130, 0, 0, 0, kTol,
    'ellipse sector fill-only major excluded quadrant empty');
end;

procedure cPrimPixelSectorTests.TestSectorDirection;
var
  A, B: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  // Clockwise quarter from right to bottom.
  ClearBlack; SetRed;
  MustTrue(FRender.SectorCFilled(160, 120, 40, 0, -Pi / 2, False, 2),
    'SectorCFilled clockwise');
  MustTrue(Capture(A), 'capture SectorCFilled clockwise');
  CheckPixel(A, 185, 135, kRedR, kRedG, kRedB, kTol,
    'sector cw fill inside');
  CheckPixel(A, 185, 105, 0, 0, 0, kTol, 'sector cw top empty');
  CheckPixel(A, 140, 120, 0, 0, 0, kTol, 'sector cw left empty');
  CheckBoundsTol(A, 160, 120, 200, 160, 1, 'sector cw bbox');

  // CCW wrap from bottom (270 deg) to right (360 deg) is the same region.
  // Different vertex order may change edge rasterization, so compare pixels.
  ClearBlack; SetRed;
  MustTrue(FRender.SectorCFilled(160, 120, 40, 3 * Pi / 2, 2 * Pi,
    True, 2), 'SectorCFilled wrap');
  MustTrue(Capture(B), 'capture SectorCFilled wrap');
  CheckPixel(B, 185, 135, kRedR, kRedG, kRedB, kTol,
    'sector wrap fill inside');
  CheckPixel(B, 185, 105, 0, 0, 0, kTol, 'sector wrap top empty');
  CheckPixel(B, 140, 120, 0, 0, 0, kTol, 'sector wrap left empty');
  CheckBoundsTol(B, 160, 120, 200, 160, 1, 'sector wrap bbox');

  // CCW from 0 to -Pi/2 sweeps 270 degrees through the major arc.
  ClearBlack; SetRed;
  MustTrue(FRender.SectorCBorder(160, 120, 40, 0, -Pi / 2, True, 2),
    'SectorCBorder major sweep');
  MustTrue(Capture(B), 'capture SectorCBorder major sweep');
  CheckAnyPixel(B, 158, 78, 162, 82, kRedR, kRedG, kRedB, kTol,
    'sector major top');
  CheckAnyPixel(B, 115, 117, 122, 122, kRedR, kRedG, kRedB, kTol,
    'sector major left');
  CheckAnyPixel(B, 158, 158, 162, 164, kRedR, kRedG, kRedB, kTol,
    'sector major bottom');
  CheckPixel(B, 195, 145, 0, 0, 0, kTol, 'sector major bottom-right empty');
end;

procedure cPrimPixelSectorTests.TestSectorEllipse;
var
  A, B: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  ClearBlack; SetRed;
  MustTrue(FRender.SectorEFilled(160, 120, 50, 25, 0, Pi / 2, True, 4),
    'SectorEFilled quarter');
  MustTrue(Capture(A), 'capture SectorEFilled quarter');
  CheckPixel(A, 190, 110, kRedR, kRedG, kRedB, kTol,
    'ellipse sector fill inside');
  CheckPixel(A, 199, 118, kRedR, kRedG, kRedB, kTol,
    'ellipse sector fill near arc');
  CheckPixel(A, 120, 120, 0, 0, 0, kTol, 'ellipse sector left empty');
  CheckPixel(A, 160, 160, 0, 0, 0, kTol, 'ellipse sector bottom empty');
  CheckBoundsTol(A, 160, 95, 210, 120, 1, 'ellipse sector filled bbox');

  ClearBlack; SetRed;
  MustTrue(FRender.SectorEBorder(160, 120, 50, 25, 0, Pi / 2, True, 4),
    'SectorEBorder quarter');
  MustTrue(Capture(B), 'capture SectorEBorder quarter');
  CheckAnyPixel(B, 208, 118, 212, 122, kRedR, kRedG, kRedB, kTol,
    'ellipse sector arc right');
  CheckAnyPixel(B, 158, 93, 162, 97, kRedR, kRedG, kRedB, kTol,
    'ellipse sector arc top');
  CheckAnyPixel(B, 192, 100, 198, 105, kRedR, kRedG, kRedB, kTol,
    'ellipse sector arc diagonal');
  CheckAnyPixel(B, 178, 117, 183, 123, kRedR, kRedG, kRedB, kTol,
    'ellipse sector radius right');
  CheckAnyPixel(B, 157, 104, 163, 109, kRedR, kRedG, kRedB, kTol,
    'ellipse sector radius top');
  CheckPixel(B, 185, 108, 0, 0, 0, kTol, 'ellipse sector border interior');
  CheckBoundsTol(B, 160, 95, 210, 120, 1, 'ellipse sector border bbox');

  // Clockwise quarter from right to bottom.
  ClearBlack; SetRed;
  MustTrue(FRender.SectorEFilled(160, 120, 50, 25, 0, -Pi / 2, False, 4),
    'SectorEFilled clockwise');
  MustTrue(Capture(A), 'capture SectorEFilled clockwise');
  CheckPixel(A, 190, 130, kRedR, kRedG, kRedB, kTol,
    'ellipse sector cw fill inside');
  CheckPixel(A, 190, 110, 0, 0, 0, kTol, 'ellipse sector cw top empty');
  CheckBoundsTol(A, 160, 120, 210, 145, 1, 'ellipse sector cw bbox');

  // Ellipse colored overload: fill first, border afterwards.
  ClearBlack;
  MustTrue(FRender.SectorE(160, 120, 50, 25, 0, Pi / 2,
    SDLFColor(1, 0, 0, 1), SDLFColor(0, 0, 1, 1), True, 4),
    'SectorE colors quarter');
  MustTrue(Capture(B), 'capture SectorE colors');
  CheckPixel(B, 190, 110, kBlueR, kBlueG, kBlueB, kTol,
    'ellipse sector colors fill');
  CheckAnyPixel(B, 208, 118, 212, 122, kRedR, kRedG, kRedB, kTol,
    'ellipse sector colors arc');
end;

procedure cPrimPixelSectorTests.TestSectorFullTurn;
var
  A, B: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  ClearBlack; SetRed;
  MustTrue(FRender.SectorCBorder(160, 120, 40, 0, 2 * Pi, True, 2),
    'SectorCBorder full');
  MustTrue(Capture(A), 'capture SectorCBorder full');
  ClearBlack; SetRed;
  MustTrue(FRender.CircleBorder(160, 120, 40, 2), 'CircleBorder full');
  MustTrue(Capture(B), 'capture CircleBorder full');
  CheckFrameEqual(A, B, 'sector full border equals circle border');

  ClearBlack; SetRed;
  MustTrue(FRender.SectorCFilled(160, 120, 40, 0, 2 * Pi, True, 2),
    'SectorCFilled full');
  MustTrue(Capture(A), 'capture SectorCFilled full');
  ClearBlack; SetRed;
  MustTrue(FRender.CircleFilled(160, 120, 40, 2), 'CircleFilled full');
  MustTrue(Capture(B), 'capture CircleFilled full');
  CheckFrameEqual(A, B, 'sector full filled equals circle filled');

  ClearBlack; SetRed;
  MustTrue(FRender.SectorCFillOnly(160, 120, 40, 0, 2 * Pi, True, 2),
    'SectorCFillOnly full');
  MustTrue(Capture(A), 'capture SectorCFillOnly full');
  ClearBlack; SetRed;
  MustTrue(FRender.CircleFillOnly(160, 120, 40, 2),
    'CircleFillOnly full');
  MustTrue(Capture(B), 'capture CircleFillOnly full');
  CheckFrameEqual(A, B, 'sector full fill-only equals circle fill-only');

  // Full ellipse through SectorE.
  ClearBlack; SetRed;
  MustTrue(FRender.SectorEFilled(160, 120, 50, 25, 0, 2 * Pi, True, 4),
    'SectorEFilled full');
  MustTrue(Capture(A), 'capture SectorEFilled full');
  ClearBlack; SetRed;
  MustTrue(FRender.EllipseFilled(160, 120, 50, 25, 4),
    'EllipseFilled full');
  MustTrue(Capture(B), 'capture EllipseFilled full');
  CheckFrameEqual(A, B, 'ellipse sector full filled equals ellipse filled');
end;

procedure cPrimPixelSectorTests.TestSectorVertices;
var
  P: TSDLFPointDynArray;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  // Circle quarter with OctPoints = 2: center + 7 arc points.
  FRender.SectorCVertices(P, 100, 100, 20, 0, Pi / 2, True, 2);
  MustEqual(Length(P), 8, 'SectorCVertices quarter count');
  MustTrue((Abs(P[0].X - 100) < 1e-3) and (Abs(P[0].Y - 100) < 1e-3),
    'SectorCVertices center');
  MustTrue((Abs(P[1].X - 120) < 1e-3) and (Abs(P[1].Y - 100) < 1e-3),
    'SectorCVertices start');
  MustTrue((Abs(P[High(P)].X - 100) < 1e-3)
    and (Abs(P[High(P)].Y - 80) < 1e-3), 'SectorCVertices end');

  // Full turn omits the duplicated endpoint but keeps the center.
  FRender.SectorCVertices(P, 100, 100, 20, 0, 2 * Pi, True, 2);
  MustEqual(Length(P), 25, 'SectorCVertices full count');
  MustTrue((Abs(P[0].X - 100) < 1e-3) and (Abs(P[0].Y - 100) < 1e-3),
    'SectorCVertices full center');
  MustTrue((Abs(P[High(P)].X - 120) > 0.1)
    or (Abs(P[High(P)].Y - 100) > 0.1),
    'SectorCVertices full omits duplicate');

  // Ellipse quarter with QuadPoints = 4: center + 6 arc points.
  FRender.SectorEVertices(P, 100, 100, 30, 10, 0, Pi / 2, True, 4);
  MustEqual(Length(P), 7, 'SectorEVertices quarter count');
  MustTrue((Abs(P[0].X - 100) < 1e-3) and (Abs(P[0].Y - 100) < 1e-3),
    'SectorEVertices center');
  MustTrue((Abs(P[1].X - 130) < 1e-3) and (Abs(P[1].Y - 100) < 1e-3),
    'SectorEVertices start');
  MustTrue((Abs(P[High(P)].X - 100) < 1e-3)
    and (Abs(P[High(P)].Y - 90) < 1e-3), 'SectorEVertices end');

  // Degenerate inputs return an empty array.
  FRender.SectorCVertices(P, 100, 100, 20, 1, 1);
  MustEqual(Length(P), 0, 'SectorCVertices equal angles empty');
  FRender.SectorCVertices(P, 100, 100, 0, 0, Pi / 2);
  MustEqual(Length(P), 0, 'SectorCVertices zero radius empty');
  FRender.SectorEVertices(P, 100, 100, 20, 0, 0, Pi / 2);
  MustEqual(Length(P), 0, 'SectorEVertices zero RY empty');
end;

procedure cPrimPixelSectorTests.TestSectorDegenerate;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  ClearBlack; SetRed;
  MustTrue(FRender.SectorCBorder(160, 120, 40, Pi / 3, Pi / 3, True, 2),
    'SectorCBorder equal angles');
  MustTrue(FRender.SectorCFilled(160, 120, 0, 0, Pi / 2, True, 2),
    'SectorCFilled zero radius');
  MustTrue(FRender.SectorEFilled(160, 120, 50, 0, 0, Pi / 2, True, 4),
    'SectorEFilled zero RY');
  MustTrue(FRender.SectorEBorder(160, 120, 0, 25, 0, Pi / 2, True, 4),
    'SectorEBorder zero RX');
  MustTrue(Capture(F), 'capture degenerate sectors');
  CheckFrameEmpty(F, 'degenerate sectors empty');

  // Completely off-screen shapes are successful no-ops.
  ClearBlack; SetRed;
  MustTrue(FRender.SectorCBorder(1000, 1000, 20, 0, Pi / 2),
    'SectorCBorder off-screen');
  MustTrue(FRender.SectorEFilled(1000, 1000, 30, 10, 0, Pi / 2),
    'SectorEFilled off-screen');
  MustTrue(Capture(F), 'capture off-screen sectors');
  CheckFrameEmpty(F, 'off-screen sectors empty');

  // Radii above MaxRasterIterations are rejected.
  MustFalse(FRender.SectorCBorder(160, 120, 1e30, 0, Pi / 2),
    'SectorCBorder huge radius');
  MustFalse(FRender.SectorCFilled(160, 120, 1e30, 0, Pi / 2),
    'SectorCFilled huge radius');
  MustFalse(FRender.SectorEFillOnly(160, 120, 1e30, 20, 0, Pi / 2),
    'SectorEFillOnly huge RX');
end;

end.
