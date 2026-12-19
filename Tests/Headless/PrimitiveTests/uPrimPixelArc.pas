unit uPrimPixelArc;
{< cPrimPixelArcTests family tests for CHXSDL3 renderer primitives. }
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

interface

uses
  SysUtils, Classes, CTypes, Math, SDL3,
  uCHXSDL3TypeHelpers,
  ucCHXSDL3Renderer,
  ucCHXTestGroup, uPrimPixelBase;

type

  { cPrimPixelArcTests }

  cPrimPixelArcTests = class(cPrimPixelTestBase)
  private
    procedure CheckArcMask(const Arc, Border: TFrame;
      const CX, CY: CFloat; const StartAngle, Sweep, Tol: CFloat;
      const Msg: String);
    {< Check that `Arc` is a subset of `Border` and covers every border
      pixel well inside the sweep. Pixels within `Tol` radians of the sweep
      boundaries are not required nor forbidden. }
  published
    procedure TestCircleArc;
    procedure TestArcDirection;
    procedure TestArcThickness;
    procedure TestEllipseArc;
    procedure TestArcFullTurn;
    procedure TestArcVertices;
    procedure TestArcDegenerate;
    procedure TestFPArcCircle;
    procedure TestFPArcEllipse;
    procedure TestFPArcDegenerate;
  end;

implementation

procedure cPrimPixelArcTests.CheckArcMask(const Arc, Border: TFrame;
  const CX, CY: CFloat; const StartAngle, Sweep, Tol: CFloat;
  const Msg: String);
var
  x, y, Missing, Extra, NotOnBorder: Integer;
  PAngle, Offset: CFloat;
  ArcSet, BorderSet: Boolean;

  procedure CalcOffset(const PX, PY: CFloat);
  begin
    PAngle := ArcTan2(CY - PY, PX - CX);
    if Sweep >= 0 then
      Offset := PAngle - StartAngle
    else
      Offset := StartAngle - PAngle;
    Offset := Offset - Floor(Offset / (2 * Pi)) * (2 * Pi);
  end;

begin
  Missing := 0; Extra := 0; NotOnBorder := 0;
  for y := 0 to kHeight - 1 do
    for x := 0 to kWidth - 1 do
    begin
      ArcSet := Arc[y * kWidth + x].R > kTol;
      BorderSet := Border[y * kWidth + x].R > kTol;

      if ArcSet and not BorderSet then
        Inc(NotOnBorder)
      else if ArcSet then
      begin
        CalcOffset(x, y);
        if (Offset >= Abs(Sweep) + Tol) and (Offset <= 2 * Pi - Tol) then
          Inc(Extra);
      end
      else if BorderSet then
      begin
        CalcOffset(x, y);
        if Offset <= Abs(Sweep) - Tol then
          Inc(Missing);
      end;
    end;

  MayTrue(Missing = 0, Format('%s: %d border pixels missing',
    [Msg, Missing]));
  MayTrue(Extra = 0, Format('%s: %d pixels outside the sweep',
    [Msg, Extra]));
  MayTrue(NotOnBorder = 0, Format('%s: %d pixels not in the border',
    [Msg, NotOnBorder]));
end;

procedure cPrimPixelArcTests.TestCircleArc;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');
  ClearBlack; SetRed;
  MustTrue(FRender.ArcC(160, 120, 40, 0, Pi / 2, True, 4, 2),
    'ArcC quarter');
  MustTrue(Capture(F), 'capture ArcC quarter');

  CheckAnyPixel(F, 198, 117, 202, 122, kRedR, kRedG, kRedB, kTol,
    'quarter right endpoint');
  CheckAnyPixel(F, 158, 78, 162, 82, kRedR, kRedG, kRedB, kTol,
    'quarter top endpoint');
  CheckAnyPixel(F, 185, 89, 191, 95, kRedR, kRedG, kRedB, kTol,
    'quarter diagonal');
  CheckPixel(F, 160, 120, 0, 0, 0, kTol, 'quarter center empty');
  CheckPixel(F, 120, 120, 0, 0, 0, kTol, 'quarter left empty');
  CheckPixel(F, 160, 160, 0, 0, 0, kTol, 'quarter bottom empty');
  CheckBoundsTol(F, 160, 78, 201, 119, 1, 'quarter bbox');

  // Default automatic density matches the explicit value for R = 40.
  ClearBlack; SetRed;
  MustTrue(FRender.ArcC(160, 120, 40, 0, Pi / 2, True, 4),
    'ArcC quarter auto');
  MustTrue(Capture(F), 'capture ArcC quarter auto');
  CheckBoundsTol(F, 160, 78, 201, 119, 1, 'quarter auto bbox');

  // Negative radius is normalized to its absolute value.
  ClearBlack; SetRed;
  MustTrue(FRender.ArcC(160, 120, -40, 0, Pi / 2, True, 4, 2),
    'ArcC negative radius');
  MustTrue(Capture(F), 'capture ArcC negative radius');
  CheckBoundsTol(F, 160, 78, 201, 119, 1, 'quarter negative radius bbox');
end;

procedure cPrimPixelArcTests.TestArcDirection;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  // Clockwise from right to top goes through the bottom-left side.
  ClearBlack; SetRed;
  MustTrue(FRender.ArcC(160, 120, 40, 0, Pi / 2, False, 4, 2),
    'ArcC clockwise');
  MustTrue(Capture(F), 'capture ArcC clockwise');
  CheckAnyPixel(F, 198, 117, 202, 122, kRedR, kRedG, kRedB, kTol,
    'clockwise right');
  CheckAnyPixel(F, 158, 155, 162, 164, kRedR, kRedG, kRedB, kTol,
    'clockwise bottom');
  CheckAnyPixel(F, 115, 117, 122, 122, kRedR, kRedG, kRedB, kTol,
    'clockwise left');
  CheckAnyPixel(F, 158, 78, 162, 82, kRedR, kRedG, kRedB, kTol,
    'clockwise top');
  CheckPixel(F, 160, 120, 0, 0, 0, kTol, 'clockwise center empty');
  CheckBoundsTol(F, 118, 78, 201, 161, 1, 'clockwise bbox');

  // Clockwise quarter from right to bottom.
  ClearBlack; SetRed;
  MustTrue(FRender.ArcC(160, 120, 40, 0, -Pi / 2, False, 4, 2),
    'ArcC clockwise quarter');
  MustTrue(Capture(F), 'capture ArcC clockwise quarter');
  CheckAnyPixel(F, 198, 117, 202, 122, kRedR, kRedG, kRedB, kTol,
    'cw quarter right');
  CheckAnyPixel(F, 158, 158, 162, 164, kRedR, kRedG, kRedB, kTol,
    'cw quarter bottom');
  CheckPixel(F, 120, 120, 0, 0, 0, kTol, 'cw quarter left empty');
  CheckBoundsTol(F, 160, 120, 201, 161, 1, 'cw quarter bbox');

  // Counter-clockwise wrap from bottom (270°) to right (360°).
  ClearBlack; SetRed;
  MustTrue(FRender.ArcC(160, 120, 40, 3 * Pi / 2, 2 * Pi, True, 4, 2),
    'ArcC wrap quarter');
  MustTrue(Capture(F), 'capture ArcC wrap quarter');
  CheckAnyPixel(F, 158, 158, 162, 164, kRedR, kRedG, kRedB, kTol,
    'wrap quarter bottom');
  CheckAnyPixel(F, 198, 117, 202, 122, kRedR, kRedG, kRedB, kTol,
    'wrap quarter right');
  CheckPixel(F, 160, 80, 0, 0, 0, kTol, 'wrap quarter top empty');
  CheckBoundsTol(F, 160, 119, 201, 161, 1, 'wrap quarter bbox');

  // CCW from 0 to -Pi/2 sweeps 270° through top-left-bottom.
  ClearBlack; SetRed;
  MustTrue(FRender.ArcC(160, 120, 40, 0, -Pi / 2, True, 4, 2),
    'ArcC ccw wrap long');
  MustTrue(Capture(F), 'capture ArcC ccw wrap long');
  CheckAnyPixel(F, 158, 78, 162, 82, kRedR, kRedG, kRedB, kTol,
    'ccw wrap long top');
  CheckAnyPixel(F, 115, 117, 122, 122, kRedR, kRedG, kRedB, kTol,
    'ccw wrap long left');
  CheckAnyPixel(F, 158, 158, 162, 164, kRedR, kRedG, kRedB, kTol,
    'ccw wrap long bottom');
  CheckPixel(F, 200, 140, 0, 0, 0, kTol, 'ccw wrap long bottom-right empty');
end;

procedure cPrimPixelArcTests.TestArcThickness;
var
  Thin, Thick: TFrame;
  ThinCount, ThickCount: Integer;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  ClearBlack; SetRed;
  MustTrue(FRender.ArcC(160, 120, 40, 0, Pi / 2, True, 1, 2),
    'ArcC thin');
  MustTrue(Capture(Thin), 'capture ArcC thin');
  ThinCount := CountNonBg(Thin);

  ClearBlack; SetRed;
  MustTrue(FRender.ArcC(160, 120, 40, 0, Pi / 2, True, 8, 2),
    'ArcC thick');
  MustTrue(Capture(Thick), 'capture ArcC thick');
  ThickCount := CountNonBg(Thick);

  MayTrue(ThinCount > 0, Format('thin arc empty: %d', [ThinCount]));
  MayTrue(ThickCount > ThinCount * 4,
    Format('thick arc not wider: thin=%d thick=%d', [ThinCount, ThickCount]));

  // Thickness is centered: at the top of the arc the 8px band spans 76..84.
  CheckAnyPixel(Thick, 158, 75, 162, 79, kRedR, kRedG, kRedB, kTol,
    'thick outer top');
  CheckAnyPixel(Thick, 158, 81, 162, 85, kRedR, kRedG, kRedB, kTol,
    'thick inner top');
  CheckPixel(Thick, 160, 120, 0, 0, 0, kTol, 'thick center empty');

  // Non-positive thickness draws nothing.
  ClearBlack; SetRed;
  MustTrue(FRender.ArcC(160, 120, 40, 0, Pi / 2, True, 0, 2),
    'ArcC zero thickness');
  MustTrue(Capture(Thick), 'capture ArcC zero thickness');
  CheckFrameEmpty(Thick, 'zero thickness empty');

  ClearBlack; SetRed;
  MustTrue(FRender.ArcC(160, 120, 40, 0, Pi / 2, True, -2, 2),
    'ArcC negative thickness');
  MustTrue(Capture(Thick), 'capture ArcC negative thickness');
  CheckFrameEmpty(Thick, 'negative thickness empty');
end;

procedure cPrimPixelArcTests.TestEllipseArc;
var
  A, B: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');
  ClearBlack; SetRed;
  MustTrue(FRender.ArcE(160, 120, 50, 25, 0, Pi / 2, True, 4, 4),
    'ArcE quarter');
  MustTrue(Capture(A), 'capture ArcE quarter');

  CheckAnyPixel(A, 208, 117, 212, 122, kRedR, kRedG, kRedB, kTol,
    'ellipse arc right');
  CheckAnyPixel(A, 158, 93, 162, 97, kRedR, kRedG, kRedB, kTol,
    'ellipse arc top');
  CheckAnyPixel(A, 193, 100, 198, 105, kRedR, kRedG, kRedB, kTol,
    'ellipse arc diagonal');
  CheckPixel(A, 160, 120, 0, 0, 0, kTol, 'ellipse arc center empty');
  CheckPixel(A, 120, 120, 0, 0, 0, kTol, 'ellipse arc left empty');
  CheckPixel(A, 160, 160, 0, 0, 0, kTol, 'ellipse arc bottom empty');
  CheckBoundsTol(A, 160, 93, 211, 119, 1, 'ellipse arc bbox');

  // Clockwise quarter from right to bottom.
  ClearBlack; SetRed;
  MustTrue(FRender.ArcE(160, 120, 50, 25, 0, -Pi / 2, False, 4, 4),
    'ArcE clockwise');
  MustTrue(Capture(B), 'capture ArcE clockwise');
  CheckAnyPixel(B, 208, 117, 212, 122, kRedR, kRedG, kRedB, kTol,
    'ellipse cw right');
  CheckAnyPixel(B, 158, 143, 162, 147, kRedR, kRedG, kRedB, kTol,
    'ellipse cw bottom');
  CheckPixel(B, 160, 100, 0, 0, 0, kTol, 'ellipse cw top empty');
  CheckBoundsTol(B, 160, 120, 211, 147, 1, 'ellipse cw bbox');

  // Negative radii are normalized.
  ClearBlack; SetRed;
  MustTrue(FRender.ArcE(160, 120, -50, -25, 0, Pi / 2, True, 4, 4),
    'ArcE negative radii');
  MustTrue(Capture(B), 'capture ArcE negative radii');
  CheckFrameEqual(A, B, 'ellipse negative radii match');
end;

procedure cPrimPixelArcTests.TestArcFullTurn;
var
  F: TFrame;
  C: Integer;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  ClearBlack; SetRed;
  MustTrue(FRender.ArcC(160, 120, 40, 0, 2 * Pi, True, 4, 2),
    'ArcC full turn');
  MustTrue(Capture(F), 'capture ArcC full turn');
  CheckAnyPixel(F, 198, 117, 202, 122, kRedR, kRedG, kRedB, kTol,
    'full right');
  CheckAnyPixel(F, 115, 117, 122, 122, kRedR, kRedG, kRedB, kTol,
    'full left');
  CheckAnyPixel(F, 158, 78, 162, 82, kRedR, kRedG, kRedB, kTol,
    'full top');
  CheckAnyPixel(F, 158, 158, 162, 164, kRedR, kRedG, kRedB, kTol,
    'full bottom');
  CheckPixel(F, 160, 120, 0, 0, 0, kTol, 'full center empty');
  CheckBoundsTol(F, 118, 78, 201, 161, 1, 'full circle bbox');
  C := CountNonBg(F);
  MayTrue(C > 800, Format('full circle too small: %d', [C]));

  // Any non-zero multiple of 2*Pi is a full turn.
  ClearBlack; SetRed;
  MustTrue(FRender.ArcC(160, 120, 40, 1, 1 - 2 * Pi, False, 4, 2),
    'ArcC full negative turn');
  MustTrue(Capture(F), 'capture ArcC full negative turn');
  CheckBoundsTol(F, 118, 78, 201, 161, 1, 'full negative circle bbox');

  // Full ellipse.
  ClearBlack; SetRed;
  MustTrue(FRender.ArcE(160, 120, 50, 25, 0, 2 * Pi, True, 4, 4),
    'ArcE full turn');
  MustTrue(Capture(F), 'capture ArcE full turn');
  CheckAnyPixel(F, 208, 117, 212, 122, kRedR, kRedG, kRedB, kTol,
    'full ellipse right');
  CheckAnyPixel(F, 108, 117, 112, 122, kRedR, kRedG, kRedB, kTol,
    'full ellipse left');
  CheckAnyPixel(F, 158, 93, 162, 97, kRedR, kRedG, kRedB, kTol,
    'full ellipse top');
  CheckAnyPixel(F, 158, 143, 162, 147, kRedR, kRedG, kRedB, kTol,
    'full ellipse bottom');
  CheckPixel(F, 160, 120, 0, 0, 0, kTol, 'full ellipse center empty');
  CheckBoundsTol(F, 108, 93, 211, 147, 1, 'full ellipse bbox');
end;

procedure cPrimPixelArcTests.TestArcVertices;
var
  P: TSDLFPointDynArray;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  // Circle quarter with OctPoints = 2: (2 + 1) * 8 * 0.25 = 6 segments.
  FRender.ArcCVertices(P, 100, 100, 20, 0, Pi / 2, True, 2);
  MustEqual(Length(P), 7, 'ArcCVertices quarter count');
  MustTrue(Abs(P[0].X - 120) < 1e-3, 'ArcCVertices start X');
  MustTrue(Abs(P[0].Y - 100) < 1e-3, 'ArcCVertices start Y');
  MustTrue((Abs(P[High(P)].X - 100) < 1e-3)
    and (Abs(P[High(P)].Y - 80) < 1e-3), 'ArcCVertices quarter end');

  // Clockwise quarter ends at the bottom instead of the top.
  FRender.ArcCVertices(P, 100, 100, 20, 0, -Pi / 2, False, 2);
  MustEqual(Length(P), 7, 'ArcCVertices cw quarter count');
  MustTrue(Abs(P[High(P)].X - 100) < 1e-3, 'ArcCVertices cw end X');
  MustTrue(Abs(P[High(P)].Y - 120) < 1e-3, 'ArcCVertices cw end Y');

  // Full circle includes both the start and the closing point.
  FRender.ArcCVertices(P, 100, 100, 20, 0, 2 * Pi, True, 2);
  MustEqual(Length(P), 25, 'ArcCVertices full count');
  MustTrue(Abs(P[High(P)].X - 120) < 1e-3, 'ArcCVertices full end X');
  MustTrue(Abs(P[High(P)].Y - 100) < 1e-3, 'ArcCVertices full end Y');

  // Ellipse quarter with QuadPoints = 4: (4 + 1) * 4 * 0.25 = 5 segments.
  FRender.ArcEVertices(P, 100, 100, 30, 10, 0, Pi / 2, True, 4);
  MustEqual(Length(P), 6, 'ArcEVertices quarter count');
  MustTrue(Abs(P[0].X - 130) < 1e-3, 'ArcEVertices start X');
  MustTrue(Abs(P[High(P)].X - 100) < 1e-3, 'ArcEVertices end X');
  MustTrue(Abs(P[High(P)].Y - 90) < 1e-3, 'ArcEVertices end Y');
end;

procedure cPrimPixelArcTests.TestArcDegenerate;
var
  F: TFrame;
  P: TSDLFPointDynArray;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  // Equal angles, zero radii and degenerate ellipses draw nothing.
  ClearBlack; SetRed;
  MustTrue(FRender.ArcC(160, 120, 40, Pi / 3, Pi / 3, True, 4, 2),
    'ArcC equal angles');
  MustTrue(FRender.ArcC(160, 120, 0, 0, Pi / 2, True, 4, 2),
    'ArcC zero radius');
  MustTrue(FRender.ArcE(160, 120, 40, 0, 0, Pi / 2, True, 4, 4),
    'ArcE zero RY');
  MustTrue(FRender.ArcE(160, 120, 0, 20, 0, Pi / 2, True, 4, 4),
    'ArcE zero RX');
  MustTrue(Capture(F), 'capture degenerate arcs');
  CheckFrameEmpty(F, 'degenerate arcs empty');

  // Empty vertex arrays on zero sweep or zero radii.
  FRender.ArcCVertices(P, 100, 100, 20, 1, 1);
  MustEqual(Length(P), 0, 'ArcCVertices equal angles empty');
  FRender.ArcEVertices(P, 100, 100, 30, 10, 0, Pi / 2, True, 4);
  MustEqual(Length(P), 6, 'ArcEVertices valid');

  // Completely off-screen arcs are successful no-ops.
  ClearBlack; SetRed;
  MustTrue(FRender.ArcC(1000, 1000, 20, 0, Pi / 2),
    'ArcC off-screen');
  MustTrue(FRender.ArcE(1000, 1000, 30, 10, 0, Pi / 2),
    'ArcE off-screen');
  MustTrue(Capture(F), 'capture off-screen arcs');
  CheckFrameEmpty(F, 'off-screen arcs empty');

  // Radii above MaxRasterIterations are rejected.
  MustFalse(FRender.ArcC(160, 120, 1e30, 0, Pi / 2),
    'ArcC huge radius');
  MustFalse(FRender.ArcE(160, 120, 1e30, 20, 0, Pi / 2),
    'ArcE huge RX');
  MustFalse(FRender.ArcE(160, 120, 20, 1e30, 0, Pi / 2),
    'ArcE huge RY');
end;

procedure cPrimPixelArcTests.TestFPArcCircle;
var
  A, B: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  // Full turn delegates to the FP circle border.
  ClearBlack; SetRed;
  MustTrue(FRender.FPArcC(160, 120, 30, 0, 2 * Pi), 'FPArcC full');
  MustTrue(Capture(A), 'capture FPArcC full');
  ClearBlack; SetRed;
  MustTrue(FRender.FPCircleBorder(160, 120, 30), 'FPCircleBorder full');
  MustTrue(Capture(B), 'capture FPCircleBorder full');
  CheckFrameEqual(A, B, 'FPArcC full == FPCircleBorder');

  // Quarter arc: subset of the border covering the whole sweep.
  ClearBlack; SetRed;
  MustTrue(FRender.FPArcC(160, 120, 30, 0, Pi / 2), 'FPArcC quarter');
  MustTrue(Capture(A), 'capture FPArcC quarter');
  ClearBlack; SetRed;
  MustTrue(FRender.FPCircleBorder(160, 120, 30), 'FPCircleBorder quarter');
  MustTrue(Capture(B), 'capture FPCircleBorder quarter');
  CheckArcMask(A, B, 160, 120, 0, Pi / 2, 0.03, 'FPArcC quarter');

  // Fractional radius and non-aligned sweep.
  ClearBlack; SetRed;
  MustTrue(FRender.FPArcC(160.5, 120.5, 30.5, 0.6, 2.7),
    'FPArcC fractional');
  MustTrue(Capture(A), 'capture FPArcC fractional');
  ClearBlack; SetRed;
  MustTrue(FRender.FPCircleBorder(160.5, 120.5, 30.5),
    'FPCircleBorder fractional');
  MustTrue(Capture(B), 'capture FPCircleBorder fractional');
  CheckArcMask(A, B, 160.5, 120.5, 0.6, 2.1, 0.03, 'FPArcC fractional');

  // Clockwise quarter.
  ClearBlack; SetRed;
  MustTrue(FRender.FPArcC(160, 120, 30, 0, -Pi / 2, False), 'FPArcC cw');
  MustTrue(Capture(A), 'capture FPArcC cw');
  ClearBlack; SetRed;
  MustTrue(FRender.FPCircleBorder(160, 120, 30), 'FPCircleBorder cw');
  MustTrue(Capture(B), 'capture FPCircleBorder cw');
  CheckArcMask(A, B, 160, 120, 0, -Pi / 2, 0.03, 'FPArcC cw');
end;

procedure cPrimPixelArcTests.TestFPArcEllipse;
var
  A, B: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  // Full turn delegates to the FP ellipse border.
  ClearBlack; SetRed;
  MustTrue(FRender.FPArcE(160, 120, 50, 25, 0, 2 * Pi), 'FPArcE full');
  MustTrue(Capture(A), 'capture FPArcE full');
  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseBorder(160, 120, 50, 25), 'FPEllipseBorder full');
  MustTrue(Capture(B), 'capture FPEllipseBorder full');
  CheckFrameEqual(A, B, 'FPArcE full == FPEllipseBorder');

  // Quarter arc: subset of the border covering the whole sweep.
  ClearBlack; SetRed;
  MustTrue(FRender.FPArcE(160, 120, 50, 25, 0, Pi / 2), 'FPArcE quarter');
  MustTrue(Capture(A), 'capture FPArcE quarter');
  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseBorder(160, 120, 50, 25), 'FPEllipseBorder quarter');
  MustTrue(Capture(B), 'capture FPEllipseBorder quarter');
  CheckArcMask(A, B, 160, 120, 0, Pi / 2, 0.03, 'FPArcE quarter');

  // Fractional radii and non-aligned sweep.
  ClearBlack; SetRed;
  MustTrue(FRender.FPArcE(160.5, 120.5, 50.5, 25.5, 0.6, 2.7),
    'FPArcE fractional');
  MustTrue(Capture(A), 'capture FPArcE fractional');
  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseBorder(160.5, 120.5, 50.5, 25.5),
    'FPEllipseBorder fractional');
  MustTrue(Capture(B), 'capture FPEllipseBorder fractional');
  CheckArcMask(A, B, 160.5, 120.5, 0.6, 2.1, 0.03, 'FPArcE fractional');

  // Clockwise quarter.
  ClearBlack; SetRed;
  MustTrue(FRender.FPArcE(160, 120, 50, 25, 0, -Pi / 2, False), 'FPArcE cw');
  MustTrue(Capture(A), 'capture FPArcE cw');
  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseBorder(160, 120, 50, 25), 'FPEllipseBorder cw');
  MustTrue(Capture(B), 'capture FPEllipseBorder cw');
  CheckArcMask(A, B, 160, 120, 0, -Pi / 2, 0.03, 'FPArcE cw');
end;

procedure cPrimPixelArcTests.TestFPArcDegenerate;
var
  A, B, F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  // Radii below 1, equal angles and zero radii draw nothing.
  ClearBlack; SetRed;
  MustTrue(FRender.FPArcC(160, 120, 0.5, 0, Pi / 2), 'FPArcC R<1');
  MustTrue(FRender.FPArcE(160, 120, 0.5, 20, 0, Pi / 2), 'FPArcE RX<1');
  MustTrue(FRender.FPArcE(160, 120, 20, 0.5, 0, Pi / 2), 'FPArcE RY<1');
  MustTrue(FRender.FPArcC(160, 120, 30, Pi / 3, Pi / 3), 'FPArcC equal angles');
  MustTrue(FRender.FPArcE(160, 120, 30, 15, 0, 0), 'FPArcE equal angles');
  MustTrue(FRender.FPArcC(160, 120, 0, 0, Pi / 2), 'FPArcC zero radius');
  MustTrue(Capture(F), 'capture FP degenerate arcs');
  CheckFrameEmpty(F, 'FP degenerate arcs empty');

  // Negative radii are normalized to their absolute value.
  ClearBlack; SetRed;
  MustTrue(FRender.FPArcC(160, 120, -30, 0, Pi / 2), 'FPArcC negative radius');
  MustTrue(Capture(A), 'capture FPArcC negative radius');
  ClearBlack; SetRed;
  MustTrue(FRender.FPArcC(160, 120, 30, 0, Pi / 2), 'FPArcC positive radius');
  MustTrue(Capture(B), 'capture FPArcC positive radius');
  CheckFrameEqual(A, B, 'FPArcC negative radius');

  // Completely off-screen arcs are successful no-ops.
  ClearBlack; SetRed;
  MustTrue(FRender.FPArcC(1000, 1000, 20, 0, Pi / 2), 'FPArcC off-screen');
  MustTrue(FRender.FPArcE(1000, 1000, 30, 10, 0, Pi / 2),
    'FPArcE off-screen');
  MustTrue(Capture(F), 'capture FP off-screen arcs');
  CheckFrameEmpty(F, 'FP off-screen arcs empty');

  // Radii above MaxRasterIterations are rejected.
  MustFalse(FRender.FPArcC(160, 120, 1e30, 0, Pi / 2), 'FPArcC huge radius');
  MustFalse(FRender.FPArcE(160, 120, 1e30, 20, 0, Pi / 2),
    'FPArcE huge RX');
  MustFalse(FRender.FPArcE(160, 120, 20, 1e30, 0, Pi / 2),
    'FPArcE huge RY');
end;

end.
