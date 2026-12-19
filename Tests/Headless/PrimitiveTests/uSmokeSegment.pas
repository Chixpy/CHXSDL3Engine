unit uSmokeSegment;
{< cSmokeSegmentTests family smoke tests for CHXSDL3 renderer primitives. }
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

interface

uses
  SysUtils, CTypes, Math, SDL3,
  uCHXSDL3TypeHelpers,
  ucCHXSDL3Renderer,
  ucCHXTestGroup, uSmokeBase;

type

  { cSmokeSegmentTests }

  cSmokeSegmentTests = class(cSmokeTestBase)
  published
    procedure TestSegments;
    procedure TestSegmentLimits;
    procedure TestHugeRadiiSegment;
    procedure TestOffscreenSegment;
  end;

implementation

procedure cSmokeSegmentTests.TestSegments;
begin
  // Valid shapes: both directions, wraps, ellipses and colored overloads.
  MustTrue(R.SegmentCBorder(40, 40, 20, 0, Pi / 2), 'SegmentCBorder quarter');
  MustTrue(R.SegmentCFilled(40, 40, 20, 0, Pi / 2, False, 3),
    'SegmentCFilled clockwise');
  MustTrue(R.SegmentCFillOnly(40, 40, 20, 3 * Pi / 2, 2 * Pi, True, 3),
    'SegmentCFillOnly wrap');
  MustTrue(R.SegmentCBorder(40, 40, 20, 0, 2 * Pi, True, 2),
    'SegmentCBorder full');
  MustTrue(R.SegmentE(120, 40, 30, 15, 0, Pi / 2,
    SDLFColor(1, 0, 0, 1), SDLFColor(0, 0, 1, 1)),
    'SegmentE colors quarter');
  MustTrue(R.SegmentE(120, 40, 30, 15, 0, 2 * Pi,
    SDLFColor(0, 0, 0, 1), SDLFColor(0, 0, 0, 1), False, 8),
    'SegmentE full clockwise equal colors');
  MustTrue(R.SegmentEBorder(200, 40, 30, 15, Pi, 0, True, 0),
    'SegmentEBorder explicit zero extra points');
end;

procedure cSmokeSegmentTests.TestSegmentLimits;
begin
  // Degenerate values are successful no-ops.
  MustTrue(R.SegmentCBorder(40, 40, 20, Pi / 4, Pi / 4),
    'SegmentCBorder equal angles');
  MustTrue(R.SegmentCFilled(40, 40, 0, 0, Pi / 2),
    'SegmentCFilled zero radius');
  MustTrue(R.SegmentCFillOnly(40, 40, -20, 0, Pi / 2),
    'SegmentCFillOnly negative radius');
  MustTrue(R.SegmentEBorder(40, 40, 0, 10, 0, Pi / 2),
    'SegmentEBorder zero RX');
  MustTrue(R.SegmentEFilled(40, 40, 10, 0, 0, Pi / 2),
    'SegmentEFilled zero RY');
  MustTrue(R.SegmentEFillOnly(40, 40, 10, 10, 0, Pi / 2, True, -1),
    'SegmentEFillOnly negative quad points');

  // Large point counts are clamped.
  MustTrue(R.SegmentCBorder(40, 40, 20, 0, Pi / 2, True, 100),
    'SegmentCBorder clamped points');
  MustTrue(R.SegmentEFilled(80, 40, -30, -15, 0, 2 * Pi, True, 100),
    'SegmentEFilled negative radii and clamped points');
end;

procedure cSmokeSegmentTests.TestHugeRadiiSegment;
begin
  MustFalse(R.SegmentCBorder(10, 10, 1e30, 0, Pi / 2),
    'SegmentCBorder huge radius');
  MustFalse(R.SegmentCFilled(10, 10, 1e30, 0, Pi / 2),
    'SegmentCFilled huge radius');
  MustFalse(R.SegmentEBorder(10, 10, 1e30, 10, 0, Pi / 2),
    'SegmentEBorder huge RX');
  MustFalse(R.SegmentEFillOnly(10, 10, 10, 1e30, 0, Pi / 2),
    'SegmentEFillOnly huge RY');
end;

procedure cSmokeSegmentTests.TestOffscreenSegment;
begin
  MustTrue(R.SegmentCBorder(1e30, 1e30, 1, 0, Pi / 2),
    'SegmentCBorder off-screen');
  MustTrue(R.SegmentEFilled(1e30, 1e30, 10, 5, 0, Pi / 2),
    'SegmentEFilled off-screen');
end;

end.
