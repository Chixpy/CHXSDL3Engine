unit uSmokeSector;
{< cSmokeSectorTests family smoke tests for CHXSDL3 renderer primitives. }
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

interface

uses
  SysUtils, CTypes, Math, SDL3,
  uCHXSDL3TypeHelpers,
  ucCHXSDL3Renderer,
  ucCHXTestGroup, uSmokeBase;

type

  { cSmokeSectorTests }

  cSmokeSectorTests = class(cSmokeTestBase)
  published
    procedure TestSectors;
    procedure TestSectorLimits;
    procedure TestHugeRadiiSector;
    procedure TestOffscreenSector;
  end;

implementation

procedure cSmokeSectorTests.TestSectors;
begin
  // Valid shapes: both directions, wraps, ellipses and colored overloads.
  MustTrue(R.SectorCBorder(40, 40, 20, 0, Pi / 2), 'SectorCBorder quarter');
  MustTrue(R.SectorCFilled(40, 40, 20, 0, Pi / 2, False, 3),
    'SectorCFilled clockwise');
  MustTrue(R.SectorCFillOnly(40, 40, 20, 3 * Pi / 2, 2 * Pi, True, 3),
    'SectorCFillOnly wrap');
  MustTrue(R.SectorCBorder(40, 40, 20, 0, 2 * Pi, True, 2),
    'SectorCBorder full');
  MustTrue(R.SectorE(120, 40, 30, 15, 0, Pi / 2,
    SDLFColor(1, 0, 0, 1), SDLFColor(0, 0, 1, 1)),
    'SectorE colors quarter');
  MustTrue(R.SectorE(120, 40, 30, 15, 0, 2 * Pi,
    SDLFColor(0, 0, 0, 1), SDLFColor(0, 0, 0, 1), False, 8),
    'SectorE full clockwise equal colors');
  MustTrue(R.SectorEBorder(200, 40, 30, 15, Pi, 0, True, 0),
    'SectorEBorder explicit zero extra points');
end;

procedure cSmokeSectorTests.TestSectorLimits;
begin
  // Degenerate values are successful no-ops.
  MustTrue(R.SectorCBorder(40, 40, 20, Pi / 4, Pi / 4),
    'SectorCBorder equal angles');
  MustTrue(R.SectorCFilled(40, 40, 0, 0, Pi / 2),
    'SectorCFilled zero radius');
  MustTrue(R.SectorCFillOnly(40, 40, -20, 0, Pi / 2),
    'SectorCFillOnly negative radius');
  MustTrue(R.SectorEBorder(40, 40, 0, 10, 0, Pi / 2),
    'SectorEBorder zero RX');
  MustTrue(R.SectorEFilled(40, 40, 10, 0, 0, Pi / 2),
    'SectorEFilled zero RY');
  MustTrue(R.SectorEFillOnly(40, 40, 10, 10, 0, Pi / 2, True, -1),
    'SectorEFillOnly negative quad points');

  // Large point counts are clamped.
  MustTrue(R.SectorCBorder(40, 40, 20, 0, Pi / 2, True, 100),
    'SectorCBorder clamped points');
  MustTrue(R.SectorEFilled(80, 40, -30, -15, 0, 2 * Pi, True, 100),
    'SectorEFilled negative radii and clamped points');
end;

procedure cSmokeSectorTests.TestHugeRadiiSector;
begin
  MustFalse(R.SectorCBorder(10, 10, 1e30, 0, Pi / 2),
    'SectorCBorder huge radius');
  MustFalse(R.SectorCFilled(10, 10, 1e30, 0, Pi / 2),
    'SectorCFilled huge radius');
  MustFalse(R.SectorEBorder(10, 10, 1e30, 10, 0, Pi / 2),
    'SectorEBorder huge RX');
  MustFalse(R.SectorEFillOnly(10, 10, 10, 1e30, 0, Pi / 2),
    'SectorEFillOnly huge RY');
end;

procedure cSmokeSectorTests.TestOffscreenSector;
begin
  MustTrue(R.SectorCBorder(1e30, 1e30, 1, 0, Pi / 2),
    'SectorCBorder off-screen');
  MustTrue(R.SectorEFilled(1e30, 1e30, 10, 5, 0, Pi / 2),
    'SectorEFilled off-screen');
end;

end.
