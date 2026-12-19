unit uSmokeRing;
{< cSmokeRingTests family smoke tests for CHXSDL3 renderer primitives. }
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

interface

uses
  SysUtils, CTypes, Math, SDL3,
  uCHXSDL3TypeHelpers,
  ucCHXSDL3Renderer,
  ucCHXTestGroup, uSmokeBase;

type

  { cSmokeRingTests }

  cSmokeRingTests = class(cSmokeTestBase)
  published
    procedure TestRings;
    procedure TestDegenerateRings;
  end;

implementation

procedure cSmokeRingTests.TestRings;
begin
  MustTrue(R.RingC(40, 40, 12, 4,
    SDLFColor(1, 0, 0, 1), SDLFColor(0, 0, 1, 1)), 'RingC');
  MustTrue(R.RingCBorder(80, 40, 12, 4), 'RingCBorder');
  MustTrue(R.RingCFilled(120, 40, 12, 4), 'RingCFilled');
  MustTrue(R.RingCFillOnly(160, 40, 12, 4), 'RingCFillOnly');
  MustTrue(R.RingE(40, 100, 16, 10, 4, 3,
    SDLFColor(1, 0, 0, 1), SDLFColor(0, 0, 1, 1)), 'RingE');
  MustTrue(R.RingEBorder(100, 100, 16, 10, 4, 3), 'RingEBorder');
  MustTrue(R.RingEFilled(160, 100, 16, 10, 4, 3), 'RingEFilled');
  MustTrue(R.RingEFillOnly(220, 100, 16, 10, 4, 3), 'RingEFillOnly');
end;

procedure cSmokeRingTests.TestDegenerateRings;
begin
  // Full disc when the thickness covers the radius.
  MustTrue(R.RingCFilled(40, 180, 12, 12), 'RingCFilled T=R');
  MustTrue(R.RingCFilled(80, 180, 12, 30), 'RingCFilled T>R');
  MustTrue(R.RingEFilled(140, 180, 16, 10, 30, 30), 'RingEFilled T>R');
  // Zero radii/thickness are successful no-ops.
  MustTrue(R.RingCFilled(200, 180, 0, 4), 'RingCFilled R=0');
  MustTrue(R.RingCFilled(200, 180, 12, 0), 'RingCFilled T=0');
  MustTrue(R.RingEFilled(240, 180, 0, 10, 4, 4), 'RingEFilled RX=0');
  // Negative values use their magnitude.
  MustTrue(R.RingCFilled(280, 180, -12, -4), 'RingCFilled negative');
end;

end.
