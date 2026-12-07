unit uPrimPixelEllipse;
{< cPrimPixelEllipseTests family tests for CHXSDL3 renderer primitives. }
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

interface

uses
  SysUtils, Classes, CTypes, Math, SDL3,
  uCHXSDL3TypeHelpers,
  ucCHXSDL3Renderer,
  ucCHXTestGroup, uPrimPixelBase;

type

  { cPrimPixelEllipseTests }

  cPrimPixelEllipseTests = class(cPrimPixelTestBase)
  private
    procedure CheckSPFP(const X, Y, RX, RY: CFloat;
      const Msg: String);
    procedure CheckFPRounding(const X, Y, RX, RY: CFloat;
      const Msg: String);
    procedure CheckSPFPInRect(const X, Y, W, H: CFloat;
      const Msg: String);
    procedure CheckFPRoundingInRect(
      const X, Y, W, H: CFloat; const Msg: String);
  published
    procedure TestEllipseBorder;
    procedure TestEllipseFilled;
    procedure TestEllipseFillOnly;
    procedure TestEllipseSymmetry;
    procedure TestEllipseExtremeRatios;
    procedure TestEllipseDegenerate;
    procedure TestEllipseNegativeRadii;
    procedure TestEllipseInRect;
    procedure TestEllipseAlpha;
    procedure TestEllipseClipping;
    procedure TestEllipseColors;
    procedure TestFPvsSP;
    procedure TestDefaultEllipse;
  end;

implementation

procedure cPrimPixelEllipseTests.CheckSPFP(const X, Y, RX, RY: CFloat;
  const Msg: String);
var
  A, B: TFrame;
begin
  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseBorder(X, Y, RX, RY), Msg + ': SP border');
  MustTrue(Capture(A), Msg + ': capture SP border');
  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseBorder(X, Y, RX, RY), Msg + ': FP border');
  MustTrue(Capture(B), Msg + ': capture FP border');
  CheckFrameEqual(A, B, Msg + ': border');

  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseFilled(X, Y, RX, RY), Msg + ': SP filled');
  MustTrue(Capture(A), Msg + ': capture SP filled');
  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseFilled(X, Y, RX, RY), Msg + ': FP filled');
  MustTrue(Capture(B), Msg + ': capture FP filled');
  CheckFrameEqual(A, B, Msg + ': filled');

  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseFillOnly(X, Y, RX, RY),
    Msg + ': SP fill-only');
  MustTrue(Capture(A), Msg + ': capture SP fill-only');
  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseFillOnly(X, Y, RX, RY),
    Msg + ': FP fill-only');
  MustTrue(Capture(B), Msg + ': capture FP fill-only');
  CheckFrameEqual(A, B, Msg + ': fill-only');
end;

procedure cPrimPixelEllipseTests.CheckFPRounding(const X, Y, RX, RY: CFloat;
  const Msg: String);
var
  A, B: TFrame;
  Xr, Yr, RXr, RYr: CFloat;
begin
  Xr := Round(X); Yr := Round(Y);
  RXr := Round(RX); RYr := Round(RY);

  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseBorder(X, Y, RX, RY), Msg + ': FP border');
  MustTrue(Capture(A), Msg + ': capture FP border');
  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseBorder(Xr, Yr, RXr, RYr),
    Msg + ': SP border rounded');
  MustTrue(Capture(B), Msg + ': capture SP border rounded');
  CheckFrameEqual(A, B, Msg + ': border rounding');

  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseFilled(X, Y, RX, RY), Msg + ': FP filled');
  MustTrue(Capture(A), Msg + ': capture FP filled');
  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseFilled(Xr, Yr, RXr, RYr),
    Msg + ': SP filled rounded');
  MustTrue(Capture(B), Msg + ': capture SP filled rounded');
  CheckFrameEqual(A, B, Msg + ': filled rounding');

  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseFillOnly(X, Y, RX, RY),
    Msg + ': FP fill-only');
  MustTrue(Capture(A), Msg + ': capture FP fill-only');
  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseFillOnly(Xr, Yr, RXr, RYr),
    Msg + ': SP fill-only rounded');
  MustTrue(Capture(B), Msg + ': capture SP fill-only rounded');
  CheckFrameEqual(A, B, Msg + ': fill-only rounding');
end;

procedure cPrimPixelEllipseTests.CheckSPFPInRect(const X, Y, W, H: CFloat;
  const Msg: String);
var
  A, B: TFrame;
begin
  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseInRectBorder(X, Y, W, H),
    Msg + ': SP border');
  MustTrue(Capture(A), Msg + ': capture SP border');
  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseInRectBorder(X, Y, W, H),
    Msg + ': FP border');
  MustTrue(Capture(B), Msg + ': capture FP border');
  CheckFrameEqual(A, B, Msg + ': border');

  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseInRectFilled(X, Y, W, H),
    Msg + ': SP filled');
  MustTrue(Capture(A), Msg + ': capture SP filled');
  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseInRectFilled(X, Y, W, H),
    Msg + ': FP filled');
  MustTrue(Capture(B), Msg + ': capture FP filled');
  CheckFrameEqual(A, B, Msg + ': filled');

  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseInRectFillOnly(X, Y, W, H),
    Msg + ': SP fill-only');
  MustTrue(Capture(A), Msg + ': capture SP fill-only');
  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseInRectFillOnly(X, Y, W, H),
    Msg + ': FP fill-only');
  MustTrue(Capture(B), Msg + ': capture FP fill-only');
  CheckFrameEqual(A, B, Msg + ': fill-only');
end;

procedure cPrimPixelEllipseTests.CheckFPRoundingInRect(
  const X, Y, W, H: CFloat; const Msg: String);
var
  A, B: TFrame;
  Xr, Yr, Wr, Hr: CFloat;
begin
  Xr := Round(X); Yr := Round(Y);
  Wr := Round(W); Hr := Round(H);

  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseInRectBorder(X, Y, W, H),
    Msg + ': FP border');
  MustTrue(Capture(A), Msg + ': capture FP border');
  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseInRectBorder(Xr, Yr, Wr, Hr),
    Msg + ': SP border rounded');
  MustTrue(Capture(B), Msg + ': capture SP border rounded');
  CheckFrameEqual(A, B, Msg + ': border rounding');

  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseInRectFilled(X, Y, W, H),
    Msg + ': FP filled');
  MustTrue(Capture(A), Msg + ': capture FP filled');
  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseInRectFilled(Xr, Yr, Wr, Hr),
    Msg + ': SP filled rounded');
  MustTrue(Capture(B), Msg + ': capture SP filled rounded');
  CheckFrameEqual(A, B, Msg + ': filled rounding');

  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseInRectFillOnly(X, Y, W, H),
    Msg + ': FP fill-only');
  MustTrue(Capture(A), Msg + ': capture FP fill-only');
  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseInRectFillOnly(Xr, Yr, Wr, Hr),
    Msg + ': SP fill-only rounded');
  MustTrue(Capture(B), Msg + ': capture SP fill-only rounded');
  CheckFrameEqual(A, B, Msg + ': fill-only rounding');
end;

{
  Ellipse pixel tests.
}

procedure cPrimPixelEllipseTests.TestEllipseBorder;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');
  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseBorder(160, 120, 40, 20),
    'FPEllipseBorder');
  MustTrue(Capture(F), 'capture border');

  CheckPixel(F, 120, 120, kRedR, kRedG, kRedB, kTol, 'left cardinal');
  CheckPixel(F, 200, 120, kRedR, kRedG, kRedB, kTol, 'right cardinal');
  CheckPixel(F, 160, 100, kRedR, kRedG, kRedB, kTol, 'top cardinal');
  CheckPixel(F, 160, 140, kRedR, kRedG, kRedB, kTol, 'bottom cardinal');
  CheckPixel(F, 160, 120, 0, 0, 0, kTol, 'center is empty');
  CheckBounds(F, 120, 100, 200, 140, 'border bbox');
end;

procedure cPrimPixelEllipseTests.TestEllipseFilled;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');
  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseFilled(160, 120, 40, 20),
    'FPEllipseFilled');
  MustTrue(Capture(F), 'capture filled');

  CheckPixel(F, 160, 120, kRedR, kRedG, kRedB, kTol, 'center filled');
  CheckPixel(F, 120, 120, kRedR, kRedG, kRedB, kTol, 'left cardinal');
  CheckPixel(F, 200, 120, kRedR, kRedG, kRedB, kTol, 'right cardinal');
  CheckPixel(F, 160, 100, kRedR, kRedG, kRedB, kTol, 'top cardinal');
  CheckPixel(F, 160, 140, kRedR, kRedG, kRedB, kTol, 'bottom cardinal');
  CheckPixel(F, 160, 110, kRedR, kRedG, kRedB, kTol, 'inside vertical');
  CheckPixel(F, 140, 120, kRedR, kRedG, kRedB, kTol, 'inside horizontal');

  CheckPixel(F, 160, 99, 0, 0, 0, kTol, 'outside top');
  CheckPixel(F, 160, 141, 0, 0, 0, kTol, 'outside bottom');
  CheckPixel(F, 119, 120, 0, 0, 0, kTol, 'outside left');
  CheckPixel(F, 201, 120, 0, 0, 0, kTol, 'outside right');

  CheckBounds(F, 120, 100, 200, 140, 'filled bbox');
  MustTrue(CountNonBg(F) > 2000,
    Format('filled area too small: %d', [CountNonBg(F)]));

  // RX = RY: a circular ellipse.
  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseFilled(160, 120, 30, 30),
    'FPEllipseFilled RX = RY');
  MustTrue(Capture(F), 'capture circular ellipse');
  CheckPixel(F, 160, 120, kRedR, kRedG, kRedB, kTol, 'circular center');
  CheckPixel(F, 130, 120, kRedR, kRedG, kRedB, kTol, 'circular left');
  CheckPixel(F, 190, 120, kRedR, kRedG, kRedB, kTol, 'circular right');
  CheckPixel(F, 160, 90, kRedR, kRedG, kRedB, kTol, 'circular top');
  CheckPixel(F, 160, 150, kRedR, kRedG, kRedB, kTol, 'circular bottom');
  CheckPixel(F, 129, 120, 0, 0, 0, kTol, 'circular outside left');
  CheckPixel(F, 160, 89, 0, 0, 0, kTol, 'circular outside top');
  CheckBounds(F, 130, 90, 190, 150, 'circular ellipse bbox');
end;

procedure cPrimPixelEllipseTests.TestEllipseFillOnly;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');
  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseBorder(160, 120, 40, 20), 'border');
  SetBlue;
  MustTrue(FRender.FPEllipseFillOnly(160, 120, 40, 20), 'fill-only');
  MustTrue(Capture(F), 'capture fill-only');

  CheckPixel(F, 160, 120, kBlueR, kBlueG, kBlueB, kTol, 'center filled');
  CheckPixel(F, 120, 120, kRedR, kRedG, kRedB, kTol, 'left border');
  CheckPixel(F, 200, 120, kRedR, kRedG, kRedB, kTol, 'right border');
  CheckPixel(F, 160, 100, kRedR, kRedG, kRedB, kTol, 'top border');
  CheckPixel(F, 160, 140, kRedR, kRedG, kRedB, kTol, 'bottom border');
  CheckPixel(F, 121, 120, kBlueR, kBlueG, kBlueB, kTol, 'inside left');
  CheckPixel(F, 199, 120, kBlueR, kBlueG, kBlueB, kTol, 'inside right');
  CheckPixel(F, 160, 101, kBlueR, kBlueG, kBlueB, kTol, 'inside top');
  CheckPixel(F, 160, 139, kBlueR, kBlueG, kBlueB, kTol, 'inside bottom');

  CheckPixel(F, 160, 99, 0, 0, 0, kTol, 'outside top');
  CheckPixel(F, 119, 120, 0, 0, 0, kTol, 'outside left');
  CheckBounds(F, 120, 100, 200, 140, 'fill-only bbox');
end;

procedure cPrimPixelEllipseTests.TestEllipseSymmetry;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseFilled(160, 120, 40, 20), 'filled');
  MustTrue(Capture(F), 'capture filled');
  CheckFrameEqual(F, MirrorFrameH(F, 160), 'filled horizontal symmetry');
  CheckFrameEqual(F, MirrorFrameV(F, 120), 'filled vertical symmetry');

  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseBorder(160, 120, 40, 20), 'border');
  MustTrue(Capture(F), 'capture border');
  CheckFrameEqual(F, MirrorFrameH(F, 160), 'border horizontal symmetry');
  CheckFrameEqual(F, MirrorFrameV(F, 120), 'border vertical symmetry');
end;

procedure cPrimPixelEllipseTests.TestEllipseExtremeRatios;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  // Tall ellipse: RY >> RX.
  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseFilled(160, 120, 5, 80), 'tall filled');
  MustTrue(Capture(F), 'capture tall filled');
  CheckPixel(F, 160, 120, kRedR, kRedG, kRedB, kTol, 'tall center');
  CheckPixel(F, 160, 40, kRedR, kRedG, kRedB, kTol, 'tall top');
  CheckPixel(F, 160, 200, kRedR, kRedG, kRedB, kTol, 'tall bottom');
  CheckPixel(F, 155, 120, kRedR, kRedG, kRedB, kTol, 'tall left');
  CheckPixel(F, 165, 120, kRedR, kRedG, kRedB, kTol, 'tall right');
  CheckPixel(F, 160, 50, kRedR, kRedG, kRedB, kTol, 'tall near top');
  CheckBounds(F, 155, 40, 165, 200, 'tall filled bbox');

  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseBorder(160, 120, 5, 80), 'tall border');
  MustTrue(Capture(F), 'capture tall border');
  CheckPixel(F, 160, 40, kRedR, kRedG, kRedB, kTol, 'tall border top');
  CheckPixel(F, 160, 200, kRedR, kRedG, kRedB, kTol, 'tall border bottom');
  CheckPixel(F, 155, 120, kRedR, kRedG, kRedB, kTol, 'tall border left');
  CheckPixel(F, 165, 120, kRedR, kRedG, kRedB, kTol, 'tall border right');
  CheckPixel(F, 160, 50, 0, 0, 0, kTol, 'tall border interior');
  CheckBounds(F, 155, 40, 165, 200, 'tall border bbox');

  // Flat ellipse: RX >> RY.
  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseFilled(160, 120, 80, 5), 'flat filled');
  MustTrue(Capture(F), 'capture flat filled');
  CheckPixel(F, 160, 120, kRedR, kRedG, kRedB, kTol, 'flat center');
  CheckPixel(F, 80, 120, kRedR, kRedG, kRedB, kTol, 'flat left');
  CheckPixel(F, 240, 120, kRedR, kRedG, kRedB, kTol, 'flat right');
  CheckPixel(F, 160, 115, kRedR, kRedG, kRedB, kTol, 'flat top');
  CheckPixel(F, 160, 125, kRedR, kRedG, kRedB, kTol, 'flat bottom');
  CheckPixel(F, 90, 120, kRedR, kRedG, kRedB, kTol, 'flat near left');
  CheckBounds(F, 80, 115, 240, 125, 'flat filled bbox');

  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseBorder(160, 120, 80, 5), 'flat border');
  MustTrue(Capture(F), 'capture flat border');
  CheckPixel(F, 80, 120, kRedR, kRedG, kRedB, kTol, 'flat border left');
  CheckPixel(F, 240, 120, kRedR, kRedG, kRedB, kTol, 'flat border right');
  CheckPixel(F, 160, 115, kRedR, kRedG, kRedB, kTol, 'flat border top');
  CheckPixel(F, 160, 125, kRedR, kRedG, kRedB, kTol, 'flat border bottom');
  CheckPixel(F, 90, 120, 0, 0, 0, kTol, 'flat border interior');
  CheckBounds(F, 80, 115, 240, 125, 'flat border bbox');
end;

procedure cPrimPixelEllipseTests.TestEllipseDegenerate;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  // RX = 0: vertical line.
  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseBorder(160, 120, 0, 10), 'vertical border');
  MustTrue(Capture(F), 'capture vertical border');
  CheckPixel(F, 160, 110, kRedR, kRedG, kRedB, kTol, 'vertical top');
  CheckPixel(F, 160, 120, kRedR, kRedG, kRedB, kTol, 'vertical center');
  CheckPixel(F, 160, 130, kRedR, kRedG, kRedB, kTol, 'vertical bottom');
  CheckPixel(F, 159, 120, 0, 0, 0, kTol, 'vertical left empty');
  CheckPixel(F, 161, 120, 0, 0, 0, kTol, 'vertical right empty');
  CheckBounds(F, 160, 110, 160, 130, 'vertical bbox');

  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseFilled(160, 120, 0, 10), 'vertical filled');
  MustTrue(Capture(F), 'capture vertical filled');
  CheckPixel(F, 160, 110, kRedR, kRedG, kRedB, kTol, 'vertical filled top');
  CheckPixel(F, 160, 130, kRedR, kRedG, kRedB, kTol, 'vertical filled bottom');
  CheckBounds(F, 160, 110, 160, 130, 'vertical filled bbox');

  ClearBlack; SetBlue;
  MustTrue(FRender.FPEllipseFillOnly(160, 120, 0, 10),
    'vertical fill-only');
  MustTrue(Capture(F), 'capture vertical fill-only');
  CheckFrameEmpty(F, 'vertical fill-only');

  // RY = 0: horizontal line.
  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseBorder(160, 120, 10, 0), 'horizontal border');
  MustTrue(Capture(F), 'capture horizontal border');
  CheckPixel(F, 150, 120, kRedR, kRedG, kRedB, kTol, 'horizontal left');
  CheckPixel(F, 160, 120, kRedR, kRedG, kRedB, kTol, 'horizontal center');
  CheckPixel(F, 170, 120, kRedR, kRedG, kRedB, kTol, 'horizontal right');
  CheckPixel(F, 160, 119, 0, 0, 0, kTol, 'horizontal top empty');
  CheckPixel(F, 160, 121, 0, 0, 0, kTol, 'horizontal bottom empty');
  CheckBounds(F, 150, 120, 170, 120, 'horizontal bbox');

  // RX = RY = 0: one pixel.
  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseBorder(160, 120, 0, 0), 'point border');
  MustTrue(Capture(F), 'capture point border');
  CheckPixel(F, 160, 120, kRedR, kRedG, kRedB, kTol, 'point');
  CheckBounds(F, 160, 120, 160, 120, 'point bbox');

  // Subpixel degenerate: a small rectangle around the center.
  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseBorder(160, 120, 0.5, 10.5),
    'subpixel degenerate border');
  MustTrue(Capture(F), 'capture subpixel degenerate border');
  CheckPixel(F, 160, 120, kRedR, kRedG, kRedB, kTol,
    'subpixel degenerate center');
  CheckBoundsTol(F, 159, 109, 161, 131, 1,
    'subpixel degenerate bbox');

  ClearBlack; SetBlue;
  MustTrue(FRender.FPEllipseFillOnly(160, 120, 0.5, 10.5),
    'subpixel degenerate fill-only');
  MustTrue(Capture(F), 'capture subpixel degenerate fill-only');
  CheckFrameEmpty(F, 'subpixel degenerate fill-only');
end;

procedure cPrimPixelEllipseTests.TestEllipseNegativeRadii;
var
  A, B: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseBorder(160, 120, -40, -20),
    'negative border');
  MustTrue(Capture(A), 'capture negative border');
  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseBorder(160, 120, 40, 20),
    'positive border');
  MustTrue(Capture(B), 'capture positive border');
  CheckFrameEqual(A, B, 'negative border equals positive');

  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseFilled(160, 120, -40, -20),
    'negative filled');
  MustTrue(Capture(A), 'capture negative filled');
  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseFilled(160, 120, 40, 20),
    'positive filled');
  MustTrue(Capture(B), 'capture positive filled');
  CheckFrameEqual(A, B, 'negative filled equals positive');

  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseFillOnly(160, 120, -40, -20),
    'negative fill-only');
  MustTrue(Capture(A), 'capture negative fill-only');
  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseFillOnly(160, 120, 40, 20),
    'positive fill-only');
  MustTrue(Capture(B), 'capture positive fill-only');
  CheckFrameEqual(A, B, 'negative fill-only equals positive');
end;

procedure cPrimPixelEllipseTests.TestEllipseInRect;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  // Odd diameter: the ellipse touches both rect edges.
  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseInRectBorder(100, 50, 61, 41),
    'in-rect border');
  MustTrue(Capture(F), 'capture in-rect border');
  CheckPixel(F, 130, 70, 0, 0, 0, kTol, 'in-rect center empty');
  CheckPixel(F, 100, 70, kRedR, kRedG, kRedB, kTol, 'in-rect left');
  CheckPixel(F, 160, 70, kRedR, kRedG, kRedB, kTol, 'in-rect right');
  CheckPixel(F, 130, 50, kRedR, kRedG, kRedB, kTol, 'in-rect top');
  CheckPixel(F, 130, 90, kRedR, kRedG, kRedB, kTol, 'in-rect bottom');
  CheckBounds(F, 100, 50, 160, 90, 'in-rect border bbox');

  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseInRectFilled(100, 50, 61, 41),
    'in-rect filled');
  MustTrue(Capture(F), 'capture in-rect filled');
  CheckPixel(F, 130, 70, kRedR, kRedG, kRedB, kTol, 'in-rect center filled');
  CheckPixel(F, 100, 70, kRedR, kRedG, kRedB, kTol, 'in-rect filled left');
  CheckPixel(F, 160, 70, kRedR, kRedG, kRedB, kTol, 'in-rect filled right');
  CheckPixel(F, 130, 50, kRedR, kRedG, kRedB, kTol, 'in-rect filled top');
  CheckPixel(F, 130, 90, kRedR, kRedG, kRedB, kTol, 'in-rect filled bottom');
  CheckPixel(F, 99, 70, 0, 0, 0, kTol, 'in-rect outside left');
  CheckPixel(F, 161, 70, 0, 0, 0, kTol, 'in-rect outside right');
  CheckPixel(F, 130, 49, 0, 0, 0, kTol, 'in-rect outside top');
  CheckPixel(F, 130, 91, 0, 0, 0, kTol, 'in-rect outside bottom');
  CheckBounds(F, 100, 50, 160, 90, 'in-rect filled bbox');

  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseInRectBorder(100, 50, 61, 41),
    'in-rect fill-only border');
  SetBlue;
  MustTrue(FRender.FPEllipseInRectFillOnly(100, 50, 61, 41),
    'in-rect fill-only');
  MustTrue(Capture(F), 'capture in-rect fill-only');
  CheckPixel(F, 130, 70, kBlueR, kBlueG, kBlueB, kTol,
    'in-rect fill-only center');
  CheckPixel(F, 100, 70, kRedR, kRedG, kRedB, kTol,
    'in-rect fill-only left border');
  CheckPixel(F, 160, 70, kRedR, kRedG, kRedB, kTol,
    'in-rect fill-only right border');
  CheckPixel(F, 130, 50, kRedR, kRedG, kRedB, kTol,
    'in-rect fill-only top border');
  CheckPixel(F, 130, 90, kRedR, kRedG, kRedB, kTol,
    'in-rect fill-only bottom border');
  CheckPixel(F, 130, 51, kBlueR, kBlueG, kBlueB, kTol,
    'in-rect fill-only inside top');
  CheckPixel(F, 130, 89, kBlueR, kBlueG, kBlueB, kTol,
    'in-rect fill-only inside bottom');

  // Even diameter: subpixel center and radii.
  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseInRectBorder(100, 50, 60, 40),
    'even in-rect border');
  MustTrue(Capture(F), 'capture even in-rect border');
  CheckPixel(F, 129, 69, 0, 0, 0, kTol, 'even in-rect center empty');
  CheckAnyPixel(F, 100, 68, 100, 70, kRedR, kRedG, kRedB, kTol,
    'even in-rect left');
  CheckAnyPixel(F, 159, 68, 159, 70, kRedR, kRedG, kRedB, kTol,
    'even in-rect right');
  CheckAnyPixel(F, 128, 50, 130, 50, kRedR, kRedG, kRedB, kTol,
    'even in-rect top');
  CheckAnyPixel(F, 128, 89, 130, 89, kRedR, kRedG, kRedB, kTol,
    'even in-rect bottom');
  CheckBounds(F, 100, 50, 159, 89, 'even in-rect border bbox');

  // Negative W/H: FP normalizes through SP.
  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseInRectBorder(160, 90, -60, -40),
    'negative in-rect border');
  MustTrue(Capture(F), 'capture negative in-rect border');
  CheckAnyPixel(F, 99, 69, 99, 70, kRedR, kRedG, kRedB, kTol,
    'negative in-rect left');
  CheckAnyPixel(F, 160, 69, 160, 70, kRedR, kRedG, kRedB, kTol,
    'negative in-rect right');
  CheckAnyPixel(F, 129, 49, 130, 49, kRedR, kRedG, kRedB, kTol,
    'negative in-rect top');
  CheckAnyPixel(F, 129, 90, 130, 90, kRedR, kRedG, kRedB, kTol,
    'negative in-rect bottom');
  CheckBoundsTol(F, 99, 49, 160, 90, 1,
    'negative in-rect border bbox');
end;

procedure cPrimPixelEllipseTests.TestEllipseAlpha;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  ClearBlack;
  MustTrue(FRender.SetDrawColor(1, 0, 0, 0.5), 'set alpha red');
  MustTrue(FRender.FPEllipseFilled(160, 120, 20, 10), 'alpha filled');
  MustTrue(Capture(F), 'capture alpha filled');
  CheckPixel(F, 160, 120, 128, 0, 0, kAlphaTol, 'alpha center');
  CheckPixel(F, 160, 89, 0, 0, 0, kTol, 'alpha outside top');

  ClearBlack;
  MustTrue(FRender.SetDrawColor(1, 0, 0, 0.5), 'set FP alpha red');
  MustTrue(FRender.FPEllipseFilled(160, 120, 20, 10), 'FP alpha filled');
  MustTrue(Capture(F), 'capture FP alpha filled');
  CheckPixel(F, 160, 120, 128, 0, 0, kAlphaTol, 'FP alpha center');
end;

procedure cPrimPixelEllipseTests.TestEllipseClipping;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  // Partially off-screen on the left.
  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseFilled(0, 120, 40, 20),
    'clipped filled');
  MustTrue(Capture(F), 'capture clipped filled');
  CheckPixel(F, 0, 120, kRedR, kRedG, kRedB, kTol, 'clipped at x=0');
  CheckPixel(F, 1, 120, kRedR, kRedG, kRedB, kTol, 'clipped at x=1');
  CheckPixel(F, 39, 120, kRedR, kRedG, kRedB, kTol, 'clipped at x=39');
  CheckPixel(F, 40, 120, kRedR, kRedG, kRedB, kTol, 'clipped right cardinal');
  CheckPixel(F, 41, 120, 0, 0, 0, kTol, 'clipped outside right');
  CheckBounds(F, 0, 100, 40, 140, 'clipped bbox');

  // Completely off-screen.
  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseFilled(1000, 1000, 10, 10),
    'off-screen bottom-right');
  MustTrue(Capture(F), 'capture off-screen bottom-right');
  CheckFrameEmpty(F, 'off-screen bottom-right');

  MustTrue(FRender.FPEllipseFilled(-1000, 120, 10, 10),
    'off-screen left');
  MustTrue(Capture(F), 'capture off-screen left');
  CheckFrameEmpty(F, 'off-screen left');

  // Huge ellipse covering the whole window.
  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseFilled(160, 120, 1000, 1000),
    'huge filled');
  MustTrue(Capture(F), 'capture huge filled');
  CheckPixel(F, 0, 0, kRedR, kRedG, kRedB, kTol, 'huge top-left');
  CheckPixel(F, kWidth - 1, 0, kRedR, kRedG, kRedB, kTol, 'huge top-right');
  CheckPixel(F, 0, kHeight - 1, kRedR, kRedG, kRedB, kTol, 'huge bottom-left');
  CheckPixel(F, kWidth - 1, kHeight - 1, kRedR, kRedG, kRedB, kTol,
    'huge bottom-right');
end;

procedure cPrimPixelEllipseTests.TestEllipseColors;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  ClearBlack;
  MustTrue(FRender.FPEllipse(160, 120, 40, 20,
    SDLFColor(1, 0, 0, 1), SDLFColor(0, 0, 1, 1)), 'FPEllipse colors');
  MustTrue(Capture(F), 'capture FPEllipse colors');
  CheckPixel(F, 160, 120, kBlueR, kBlueG, kBlueB, kTol, 'FP center fill');
  CheckPixel(F, 120, 120, kRedR, kRedG, kRedB, kTol, 'FP left border');
  CheckPixel(F, 160, 100, kRedR, kRedG, kRedB, kTol, 'FP top border');
  CheckPixel(F, 160, 99, 0, 0, 0, kTol, 'FP outside');

  ClearBlack;
  MustTrue(FRender.FPEllipse(160, 120, 40, 20,
    SDLFColor(0, 1, 0, 1), SDLFColor(0, 1, 0, 1)), 'FPEllipse same color');
  MustTrue(Capture(F), 'capture FPEllipse same color');
  CheckPixel(F, 160, 120, kGreenR, kGreenG, kGreenB, kTol,
    'FP same color center');
  CheckPixel(F, 120, 120, kGreenR, kGreenG, kGreenB, kTol,
    'FP same color left');

  ClearBlack;
  MustTrue(FRender.FPEllipse(160, 120, 40, 20,
    SDLFColor(1, 0, 0, 1), SDLFColor(0, 0, 1, 0)),
    'FPEllipse no fill');
  MustTrue(Capture(F), 'capture FPEllipse no fill');
  CheckPixel(F, 160, 120, 0, 0, 0, kTol, 'FP no fill center');
  CheckPixel(F, 120, 120, kRedR, kRedG, kRedB, kTol, 'FP no fill border');

  ClearBlack;
  MustTrue(FRender.FPEllipse(160, 120, 40, 20,
    SDLFColor(1, 0, 0, 0), SDLFColor(0, 0, 1, 1)),
    'FPEllipse no border');
  MustTrue(Capture(F), 'capture FPEllipse no border');
  CheckPixel(F, 160, 120, kBlueR, kBlueG, kBlueB, kTol,
    'FP no border center');
  CheckPixel(F, 120, 120, 0, 0, 0, kTol, 'FP no border left');
end;

procedure cPrimPixelEllipseTests.TestFPvsSP;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  CheckSPFP(160, 120, 40, 20, 'int 40x20');
  CheckSPFP(160, 120, 1, 1, 'int 1x1');
  CheckSPFP(160, 120, 0, 10, 'int 0x10');
  CheckSPFP(160, 120, 10, 0, 'int 10x0');
  CheckSPFP(160, 120, -20, -10, 'int negative');

  CheckFPRounding(160.4, 120.6, 40.4, 20.6, 'fractional .4/.6');
  CheckFPRounding(160.5, 120.5, 40.5, 20.5, 'fractional .5');

  CheckSPFPInRect(100, 50, 61, 41, 'in-rect odd');
  CheckSPFPInRect(100, 50, 60, 40, 'in-rect even');
  CheckSPFPInRect(160, 90, -60, -40, 'in-rect negative');
  CheckFPRoundingInRect(100.4, 50.6, 60.6, 40.4, 'in-rect fractional');
end;

procedure cPrimPixelEllipseTests.TestDefaultEllipse;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  // Default ellipse border (polygon/lines path, centered stroke).
  ClearBlack; SetRed;
  MustTrue(FRender.EllipseBorder(160, 120, 30, 20), 'EllipseBorder');
  MustTrue(Capture(F), 'capture ellipse border');
  CheckPixel(F, 160, 120, 0, 0, 0, kTol, 'ellipse center empty');
  CheckAnyPixel(F, 129, 119, 131, 121, kRedR, kRedG, kRedB, kTol,
    'ellipse left area');
  CheckAnyPixel(F, 189, 119, 191, 121, kRedR, kRedG, kRedB, kTol,
    'ellipse right area');
  CheckAnyPixel(F, 159, 99, 161, 101, kRedR, kRedG, kRedB, kTol,
    'ellipse top area');
  CheckAnyPixel(F, 159, 139, 161, 141, kRedR, kRedG, kRedB, kTol,
    'ellipse bottom area');

  // Filled raw geometry.
  ClearBlack; SetRed;
  MustTrue(FRender.EllipseFilled(160, 120, 30, 20), 'EllipseFilled');
  MustTrue(Capture(F), 'capture ellipse filled');
  CheckPixel(F, 160, 120, kRedR, kRedG, kRedB, kTol, 'ellipse filled center');
  CheckPixel(F, 160, 110, kRedR, kRedG, kRedB, kTol, 'ellipse filled inside');
  CheckPixel(F, 160, 98, 0, 0, 0, kTol, 'ellipse filled outside top');
  CheckPixel(F, 128, 120, 0, 0, 0, kTol, 'ellipse filled outside left');

  // Fill-only inset by 0.5 px per radius.
  ClearBlack; SetRed;
  MustTrue(FRender.EllipseBorder(160, 120, 30, 20), 'ellipse fill-only border');
  SetBlue;
  MustTrue(FRender.EllipseFillOnly(160, 120, 30, 20), 'EllipseFillOnly');
  MustTrue(Capture(F), 'capture ellipse fill-only');
  CheckPixel(F, 160, 120, kBlueR, kBlueG, kBlueB, kTol,
    'ellipse fill-only center');
  CheckPixel(F, 160, 110, kBlueR, kBlueG, kBlueB, kTol,
    'ellipse fill-only inside');

  // EllipseInRect delegates to Ellipse*.
  ClearBlack; SetRed;
  MustTrue(FRender.EllipseInRectBorder(130, 100, 61, 41),
    'EllipseInRectBorder');
  MustTrue(Capture(F), 'capture ellipseinrect border');
  CheckPixel(F, 160, 120, 0, 0, 0, kTol, 'ellipseinrect center empty');
  CheckAnyPixel(F, 129, 119, 131, 121, kRedR, kRedG, kRedB, kTol,
    'ellipseinrect left area');
end;

end.
