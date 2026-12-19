unit uSmokeArc;
{< cSmokeArcTests family smoke tests for CHXSDL3 renderer primitives. }
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

interface

uses
  SysUtils, CTypes, Math, SDL3,
  uCHXSDL3TypeHelpers,
  ucCHXSDL3Renderer,
  ucCHXTestGroup, uSmokeBase;

type

  { cSmokeArcTests }

  cSmokeArcTests = class(cSmokeTestBase)
  published
    procedure TestArcs;
    procedure TestArcLimits;
    procedure TestHugeRadiiArc;
    procedure TestOffscreenArc;
  end;

implementation

procedure cSmokeArcTests.TestArcs;
begin
  // Valid shapes: exercise both directions, wraps, thickness and ellipses.
  MustTrue(R.ArcC(40, 40, 20, 0, Pi / 2), 'ArcC quarter');
  MustTrue(R.ArcC(40, 40, 20, 0, Pi / 2, False, 3), 'ArcC clockwise');
  MustTrue(R.ArcC(40, 40, 20, 3 * Pi / 2, 2 * Pi, True, 5, 3),
    'ArcC wrap');
  MustTrue(R.ArcC(40, 40, 20, 0, 2 * Pi, True, 2), 'ArcC full');
  MustTrue(R.ArcE(120, 40, 30, 15, 0, Pi / 2), 'ArcE quarter');
  MustTrue(R.ArcE(120, 40, 30, 15, 0, 2 * Pi, False, 2, 8),
    'ArcE full clockwise');
  MustTrue(R.ArcE(200, 40, 30, 15, Pi, 0, True, 4, 0),
    'ArcE explicit zero extra points');

  // Full pixel arcs.
  MustTrue(R.FPArcC(40, 40, 20, 0, Pi / 2), 'FPArcC quarter');
  MustTrue(R.FPArcC(40, 40, 20, 0, Pi / 2, False), 'FPArcC clockwise');
  MustTrue(R.FPArcC(40, 40, 20, 0, 2 * Pi), 'FPArcC full');
  MustTrue(R.FPArcE(120, 40, 30, 15, 0, Pi / 2), 'FPArcE quarter');
  MustTrue(R.FPArcE(120, 40, 30, 15, 0, 2 * Pi, False), 'FPArcE full cw');
end;

procedure cSmokeArcTests.TestArcLimits;
begin
  // Degenerate values are successful no-ops.
  MustTrue(R.ArcC(40, 40, 20, Pi / 4, Pi / 4), 'ArcC equal angles');
  MustTrue(R.ArcC(40, 40, 0, 0, Pi / 2), 'ArcC zero radius');
  MustTrue(R.ArcC(40, 40, 20, 0, Pi / 2, True, 0), 'ArcC zero thickness');
  MustTrue(R.ArcE(40, 40, 0, 10, 0, Pi / 2), 'ArcE zero RX');
  MustTrue(R.ArcE(40, 40, 10, 0, 0, Pi / 2), 'ArcE zero RY');
  MustTrue(R.ArcE(40, 40, 10, 10, 0, Pi / 2, True, -1),
    'ArcE negative thickness');
  MustTrue(R.FPArcC(40, 40, 0.5, 0, Pi / 2), 'FPArcC R<1');
  MustTrue(R.FPArcE(40, 40, 20, 0.5, 0, Pi / 2), 'FPArcE RY<1');
  MustTrue(R.FPArcC(40, 40, 20, Pi / 4, Pi / 4), 'FPArcC equal angles');

  // Negative radii and large point counts are accepted.
  MustTrue(R.ArcC(40, 40, -20, 0, Pi / 2, True, 2, 100),
    'ArcC negative radius and clamped points');
  MustTrue(R.ArcE(80, 40, -30, -15, 0, 2 * Pi, True, 1, 100),
    'ArcE negative radii and clamped points');
end;

procedure cSmokeArcTests.TestHugeRadiiArc;
begin
  MustFalse(R.ArcC(10, 10, 1e30, 0, Pi / 2), 'ArcC huge radius');
  MustFalse(R.ArcE(10, 10, 1e30, 10, 0, Pi / 2), 'ArcE huge RX');
  MustFalse(R.ArcE(10, 10, 10, 1e30, 0, Pi / 2), 'ArcE huge RY');
  MustFalse(R.FPArcC(10, 10, 1e30, 0, Pi / 2), 'FPArcC huge radius');
  MustFalse(R.FPArcE(10, 10, 1e30, 10, 0, Pi / 2), 'FPArcE huge RX');
end;

procedure cSmokeArcTests.TestOffscreenArc;
begin
  MustTrue(R.ArcC(1e30, 1e30, 1, 0, Pi / 2),
    'ArcC off-screen');
  MustTrue(R.ArcE(1e30, 1e30, 10, 5, 0, Pi / 2),
    'ArcE off-screen');
  MustTrue(R.FPArcC(1e30, 1e30, 1, 0, Pi / 2), 'FPArcC off-screen');
  MustTrue(R.FPArcE(1e30, 1e30, 10, 5, 0, Pi / 2), 'FPArcE off-screen');
end;

end.
