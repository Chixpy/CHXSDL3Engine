unit uSmokeEllipse;
{< cSmokeEllipseTests family smoke tests for CHXSDL3 renderer primitives. }
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

interface

uses
  SysUtils, CTypes, Math, SDL3,
  uCHXSDL3TypeHelpers,
  ucCHXSDL3Renderer,
  ucCHXTestGroup, uSmokeBase;

type

  { cSmokeEllipseTests }

  cSmokeEllipseTests = class(cSmokeTestBase)
  published
    procedure TestEllipses;
    procedure TestEllipseLimits;
    procedure TestEllipseInRect;
    procedure TestHugeRadiiEllipse;
    procedure TestOffscreenEllipse;
  end;

implementation

procedure cSmokeEllipseTests.TestEllipses;
begin
  MustTrue(R.EllipseBorder(40, 100, 20, 10), 'EllipseBorder');
  MustTrue(R.EllipseFilled(40, 100, 20, 10), 'EllipseFilled');
  MustTrue(R.EllipseFillOnly(40, 100, 20, 10), 'EllipseFillOnly');
  MustTrue(R.FPEllipseBorder(100, 100, 20, 10), 'FPEllipseBorder');
  MustTrue(R.FPEllipseFilled(100, 100, 20, 10), 'FPEllipseFilled');
  MustTrue(R.FPEllipseFillOnly(100, 100, 20, 10), 'FPEllipseFillOnly');
  MustTrue(R.FPEllipseBorder(100, 100, 20, 10), 'FPEllipseBorder');
  MustTrue(R.FPEllipseFilled(100, 100, 20, 10), 'FPEllipseFilled');
  MustTrue(R.FPEllipseFillOnly(100, 100, 20, 10), 'FPEllipseFillOnly');
  MustTrue(R.FPEllipse(100, 100, 20, 10, SDLFColor(1, 0, 0, 1),
    SDLFColor(0, 0, 1, 1)), 'FPEllipse');
end;

procedure cSmokeEllipseTests.TestEllipseLimits;
begin
  // Degenerate ellipses: Floor(RX) < 1 or Floor(RY) < 1.
  MustTrue(R.FPEllipseBorder(100, 100, 0, 10), 'FPEllipseBorder(RX=0)');
  MustTrue(R.FPEllipseFilled(100, 100, 0, 10), 'FPEllipseFilled(RX=0)');
  MustTrue(R.FPEllipseFillOnly(100, 100, 0, 10),
    'FPEllipseFillOnly(RX=0)');
  MustTrue(R.FPEllipseBorder(100, 100, 10, 0), 'FPEllipseBorder(RY=0)');
  MustTrue(R.FPEllipseFilled(100, 100, 10, 0), 'FPEllipseFilled(RY=0)');
  MustTrue(R.FPEllipseFillOnly(100, 100, 10, 0),
    'FPEllipseFillOnly(RY=0)');
  MustTrue(R.FPEllipseBorder(100, 100, 0.5, 10.5),
    'FPEllipseBorder(subpixel degenerate)');
  MustTrue(R.FPEllipseFilled(100, 100, 0.5, 10.5),
    'FPEllipseFilled(subpixel degenerate)');
  MustTrue(R.FPEllipseFillOnly(100, 100, 0.5, 10.5),
    'FPEllipseFillOnly(subpixel degenerate)');

  // Negative radii are mirrored to positive ones.
  MustTrue(R.FPEllipseBorder(100, 100, -20, -10),
    'FPEllipseBorder(negative radii)');
  MustTrue(R.FPEllipseFilled(100, 100, -20, -10),
    'FPEllipseFilled(negative radii)');
  MustTrue(R.FPEllipseFillOnly(100, 100, -20, -10),
    'FPEllipseFillOnly(negative radii)');

  // Radius 1 exercises the smallest non-degenerate path.
  MustTrue(R.FPEllipseBorder(100, 100, 1, 1), 'FPEllipseBorder(R=1)');
  MustTrue(R.FPEllipseFilled(100, 100, 1, 1), 'FPEllipseFilled(R=1)');
  MustTrue(R.FPEllipseFillOnly(100, 100, 1, 1), 'FPEllipseFillOnly(R=1)');

  // Large radii used to overflow the 32-bit Bresenham error terms.
  MustTrue(R.FPEllipseBorder(100, 100, 2000, 2000),
    'FPEllipseBorder(large radii)');
  MustTrue(R.FPEllipseFilled(100, 100, 2000, 2000),
    'FPEllipseFilled(large radii)');
  MustTrue(R.FPEllipseFillOnly(100, 100, 2000, 2000),
    'FPEllipseFillOnly(large radii)');

  // FP rounds its inputs before drawing.
  MustTrue(R.FPEllipseBorder(100.4, 100.6, 20.4, 10.6),
    'FPEllipseBorder(rounding)');
  MustTrue(R.FPEllipseFilled(100.4, 100.6, 20.4, 10.6),
    'FPEllipseFilled(rounding)');
  MustTrue(R.FPEllipseFillOnly(100.4, 100.6, 20.4, 10.6),
    'FPEllipseFillOnly(rounding)');
  MustTrue(R.FPEllipseBorder(100, 100, -20.4, -10.6),
    'FPEllipseBorder(negative)');
  MustTrue(R.FPEllipseFilled(100, 100, -20.4, -10.6),
    'FPEllipseFilled(negative)');
  MustTrue(R.FPEllipseFillOnly(100, 100, -20.4, -10.6),
    'FPEllipseFillOnly(negative)');
end;

procedure cSmokeEllipseTests.TestEllipseInRect;
begin
  MustTrue(R.EllipseInRectBorder(150, 20, 40, 20),
    'EllipseInRectBorder');
  MustTrue(R.EllipseInRectFilled(150, 20, 40, 20),
    'EllipseInRectFilled');
  MustTrue(R.EllipseInRectFillOnly(150, 20, 40, 20),
    'EllipseInRectFillOnly');
  MustTrue(R.FPEllipseInRectBorder(150, 20, 40, 20),
    'FPEllipseInRectBorder');
  MustTrue(R.FPEllipseInRectFilled(150, 20, 40, 20),
    'FPEllipseInRectFilled');
  MustTrue(R.FPEllipseInRectFillOnly(150, 20, 40, 20),
    'FPEllipseInRectFillOnly');
  MustTrue(R.FPEllipseInRectBorder(150, 20, 40, 20),
    'FPEllipseInRectBorder');
  MustTrue(R.FPEllipseInRectFilled(150, 20, 40, 20),
    'FPEllipseInRectFilled');
  MustTrue(R.FPEllipseInRectFillOnly(150, 20, 40, 20),
    'FPEllipseInRectFillOnly');
  MustTrue(R.FPEllipseInRect(150.4, 20.6, 40.4, 20.6,
    SDLFColor(1, 0, 0, 1), SDLFColor(0, 0, 1, 1)),
    'FPEllipseInRect');
  MustTrue(R.FPEllipseInRectBorder(150, 20, -40, -20),
    'FPEllipseInRectBorder(negative W/H)');
  MustTrue(R.FPEllipseInRectFilled(150, 20, -40, -20),
    'FPEllipseInRectFilled(negative W/H)');
  MustTrue(R.FPEllipseInRectFillOnly(150, 20, -40, -20),
    'FPEllipseInRectFillOnly(negative W/H)');
end;

procedure cSmokeEllipseTests.TestHugeRadiiEllipse;
begin
  // Huge radii must be rejected by the rasterization limits.
  MustFalse(R.FPEllipseBorder(10, 10, 1e30, 10),
    'FPEllipseBorder(1e30)');
  MustFalse(R.FPEllipseFilled(10, 10, 1e30, 10),
    'FPEllipseFilled(1e30)');
  MustFalse(R.FPEllipseFillOnly(10, 10, 1e30, 10),
    'FPEllipseFillOnly(1e30)');
  MustFalse(R.FPEllipseBorder(10, 10, MaxRasterIterations + 1, 10),
    'FPEllipseBorder(MaxRasterIterations + 1)');
  MustFalse(R.FPEllipseBorder(10, 10, 1e30, 10), 'FPEllipseBorder(1e30)');
  MustFalse(R.FPEllipseFilled(10, 10, 1e30, 10), 'FPEllipseFilled(1e30)');
  MustFalse(R.FPEllipseFillOnly(10, 10, 1e30, 10),
    'FPEllipseFillOnly(1e30)');
end;

procedure cSmokeEllipseTests.TestOffscreenEllipse;
begin
  // Completely off-screen primitives are a successful no-op.
  MustTrue(R.FPEllipseBorder(1e30, 1e30, 10, 10),
    'FPEllipseBorder(off-screen)');
  MustTrue(R.FPEllipseBorder(1e30, 1e30, 10, 10),
    'FPEllipseBorder(off-screen)');
  MustTrue(R.FPEllipseInRectBorder(1e30, 1e30, 10, 10),
    'FPEllipseInRectBorder(off-screen)');
end;

end.
