unit uSmokeCircle;
{< cSmokeCircleTests family smoke tests for CHXSDL3 renderer primitives. }
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

interface

uses
  SysUtils, CTypes, Math, SDL3,
  uCHXSDL3TypeHelpers,
  ucCHXSDL3Renderer,
  ucCHXTestGroup, uSmokeBase;

type

  { cSmokeCircleTests }

  cSmokeCircleTests = class(cSmokeTestBase)
  published
    procedure TestCircles;
    procedure TestHugeRadiiCircle;
    procedure TestOffscreenCircle;
  end;

implementation

procedure cSmokeCircleTests.TestCircles;
begin
  // Valid shapes: exercise the rasterization loops and index arrays.
  MustTrue(R.CircleBorder(40, 40, 12), 'CircleBorder');
  MustTrue(R.CircleFilled(40, 40, 12), 'CircleFilled');
  MustTrue(R.CircleFillOnly(40, 40, 12), 'CircleFillOnly');
  MustTrue(R.FPCircleBorder(80, 40, 12), 'FPCircleBorder');
  MustTrue(R.FPCircleFilled(80, 40, 12), 'FPCircleFilled');
  MustTrue(R.FPCircleFillOnly(80, 40, 12), 'FPCircleFillOnly');
end;

procedure cSmokeCircleTests.TestHugeRadiiCircle;
begin
  // Huge radii must be rejected by the rasterization limits.
  MustFalse(R.FPCircleBorder(10, 10, 1e30), 'FPCircleBorder(1e30)');
  MustFalse(R.FPCircleFilled(10, 10, 1e30), 'FPCircleFilled(1e30)');
end;

procedure cSmokeCircleTests.TestOffscreenCircle;
begin
  // Completely off-screen primitives are a successful no-op.
  MustTrue(R.FPCircleBorder(1e30, 1e30, 1),
    'FPCircleBorder(off-screen)');
end;

end.
