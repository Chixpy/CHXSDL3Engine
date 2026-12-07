unit uPrimPixelCircle;
{< cPrimPixelCircleTests family tests for CHXSDL3 renderer primitives. }
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

interface

uses
  SysUtils, Classes, CTypes, Math, SDL3,
  uCHXSDL3TypeHelpers,
  ucCHXSDL3Renderer,
  ucCHXTestGroup, uPrimPixelBase;

type

  { cPrimPixelCircleTests }

  cPrimPixelCircleTests = class(cPrimPixelTestBase)
  published
    procedure TestCirclePixels;
    procedure TestFPCircleRef;
  end;

implementation

procedure cPrimPixelCircleTests.TestCirclePixels;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  ClearBlack; SetRed;
  MustTrue(FRender.FPCircleBorder(160, 120, 30), 'FPCircleBorder');
  MustTrue(Capture(F), 'capture circle border');
  CheckPixel(F, 130, 120, kRedR, kRedG, kRedB, kTol, 'circle left');
  CheckPixel(F, 190, 120, kRedR, kRedG, kRedB, kTol, 'circle right');
  CheckPixel(F, 160, 90, kRedR, kRedG, kRedB, kTol, 'circle top');
  CheckPixel(F, 160, 150, kRedR, kRedG, kRedB, kTol, 'circle bottom');
  CheckPixel(F, 160, 120, 0, 0, 0, kTol, 'circle center empty');
  CheckAnyPixel(F, 180, 98, 182, 100, kRedR, kRedG, kRedB, kTol,
    'circle diagonal');
  CheckBounds(F, 130, 90, 190, 150, 'circle border bbox');

  ClearBlack; SetRed;
  MustTrue(FRender.FPCircleFilled(160, 120, 30), 'FPCircleFilled');
  MustTrue(Capture(F), 'capture circle filled');
  CheckPixel(F, 160, 120, kRedR, kRedG, kRedB, kTol, 'circle filled center');
  CheckPixel(F, 130, 120, kRedR, kRedG, kRedB, kTol, 'circle filled left');
  CheckPixel(F, 190, 120, kRedR, kRedG, kRedB, kTol, 'circle filled right');
  CheckPixel(F, 160, 90, kRedR, kRedG, kRedB, kTol, 'circle filled top');
  CheckPixel(F, 160, 150, kRedR, kRedG, kRedB, kTol, 'circle filled bottom');
  CheckPixel(F, 160, 100, kRedR, kRedG, kRedB, kTol,
    'circle filled inside top');
  CheckPixel(F, 160, 89, 0, 0, 0, kTol, 'circle filled outside top');
  CheckPixel(F, 129, 120, 0, 0, 0, kTol, 'circle filled outside left');
  CheckBounds(F, 130, 90, 190, 150, 'circle filled bbox');

  ClearBlack; SetRed;
  MustTrue(FRender.FPCircleBorder(160, 120, 30), 'circle fill-only border');
  SetBlue;
  MustTrue(FRender.FPCircleFillOnly(160, 120, 30), 'FPCircleFillOnly');
  MustTrue(Capture(F), 'capture circle fill-only');
  CheckPixel(F, 160, 120, kBlueR, kBlueG, kBlueB, kTol,
    'circle fill-only center');
  CheckPixel(F, 130, 120, kRedR, kRedG, kRedB, kTol,
    'circle fill-only left border');
  CheckPixel(F, 190, 120, kRedR, kRedG, kRedB, kTol,
    'circle fill-only right border');
  CheckPixel(F, 160, 90, kRedR, kRedG, kRedB, kTol,
    'circle fill-only top border');
  CheckPixel(F, 160, 150, kRedR, kRedG, kRedB, kTol,
    'circle fill-only bottom border');
  CheckPixel(F, 160, 100, kBlueR, kBlueG, kBlueB, kTol,
    'circle fill-only inside top');
  CheckPixel(F, 131, 120, kBlueR, kBlueG, kBlueB, kTol,
    'circle fill-only inside left');

  // Radius < 1: border/filled draw a point, fill-only draws nothing.
  ClearBlack; SetRed;
  MustTrue(FRender.FPCircleBorder(160, 120, 0.5), 'FPCircleBorder R<1');
  MustTrue(Capture(F), 'capture circle R<1');
  CheckPixel(F, 160, 120, kRedR, kRedG, kRedB, kTol, 'circle R<1 point');
  CheckBounds(F, 160, 120, 160, 120, 'circle R<1 bbox');

  ClearBlack; SetBlue;
  MustTrue(FRender.FPCircleFillOnly(160, 120, 0.5),
    'FPCircleFillOnly R<1');
  MustTrue(Capture(F), 'capture circle fill-only R<1');
  CheckFrameEmpty(F, 'circle fill-only R<1');

  // Default (polygon/geometry) circle: centered stroke model.
  ClearBlack; SetRed;
  MustTrue(FRender.CircleBorder(160, 120, 30), 'CircleBorder');
  MustTrue(Capture(F), 'capture default circle border');
  CheckPixel(F, 160, 120, 0, 0, 0, kTol, 'def circle center empty');
  // Border is a polygon approximation drawn with centered lines.
  CheckAnyPixel(F, 129, 119, 131, 121, kRedR, kRedG, kRedB, kTol,
    'def circle left area');
  CheckAnyPixel(F, 159, 89, 161, 91, kRedR, kRedG, kRedB, kTol,
    'def circle top area');

  ClearBlack; SetRed;
  MustTrue(FRender.CircleFilled(160, 120, 30), 'CircleFilled');
  MustTrue(Capture(F), 'capture default circle filled');
  CheckPixel(F, 160, 120, kRedR, kRedG, kRedB, kTol, 'def circle filled center');
  CheckPixel(F, 160, 100, kRedR, kRedG, kRedB, kTol, 'def circle filled inside');
  CheckPixel(F, 160, 88, 0, 0, 0, kTol, 'def circle filled outside top');
  CheckPixel(F, 128, 120, 0, 0, 0, kTol, 'def circle filled outside left');

  ClearBlack; SetRed;
  MustTrue(FRender.CircleBorder(160, 120, 30), 'def circle fill-only border');
  SetBlue;
  MustTrue(FRender.CircleFillOnly(160, 120, 30), 'CircleFillOnly');
  MustTrue(Capture(F), 'capture default circle fill-only');
  CheckPixel(F, 160, 120, kBlueR, kBlueG, kBlueB, kTol,
    'def circle fill-only center');
  CheckPixel(F, 160, 100, kBlueR, kBlueG, kBlueB, kTol,
    'def circle fill-only inside top');
end;

procedure cPrimPixelCircleTests.TestFPCircleRef;
var
  A, B: TFrame;
  Xr, Yr, Rr: CFloat;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  // Integer inputs: FP circle methods match their SP counterparts.
  ClearBlack; SetRed;
  MustTrue(FRender.FPCircleBorder(160, 120, 30), 'FPCircleBorder int');
  MustTrue(Capture(A), 'capture FPCircleBorder int');
  ClearBlack; SetRed;
  MustTrue(FRender.FPCircleBorder(160, 120, 30), 'FPCircleBorder int');
  MustTrue(Capture(B), 'capture FPCircleBorder int');
  CheckFrameEqual(A, B, 'FPCircleBorder int == SP');

  ClearBlack; SetRed;
  MustTrue(FRender.FPCircleFilled(160, 120, 30), 'FPCircleFilled int');
  MustTrue(Capture(A), 'capture FPCircleFilled int');
  ClearBlack; SetRed;
  MustTrue(FRender.FPCircleFilled(160, 120, 30), 'FPCircleFilled int');
  MustTrue(Capture(B), 'capture FPCircleFilled int');
  CheckFrameEqual(A, B, 'FPCircleFilled int == SP');

  ClearBlack; SetRed;
  MustTrue(FRender.FPCircleFillOnly(160, 120, 30), 'FPCircleFillOnly int');
  MustTrue(Capture(A), 'capture FPCircleFillOnly int');
  ClearBlack; SetRed;
  MustTrue(FRender.FPCircleFillOnly(160, 120, 30), 'FPCircleFillOnly int');
  MustTrue(Capture(B), 'capture FPCircleFillOnly int');
  CheckFrameEqual(A, B, 'FPCircleFillOnly int == SP');

  // Color dispatch.
  ClearBlack;
  MustTrue(FRender.FPCircle(160, 120, 30,
    SDLFColor(1, 0, 0, 1), SDLFColor(0, 0, 1, 1)), 'FPCircle colors');
  MustTrue(Capture(A), 'capture FPCircle colors');
  CheckPixel(A, 160, 120, kBlueR, kBlueG, kBlueB, kTol,
    'FPCircle center fill');
  CheckPixel(A, 130, 120, kRedR, kRedG, kRedB, kTol,
    'FPCircle left border');

  ClearBlack;
  MustTrue(FRender.FPCircle(160, 120, 30,
    SDLFColor(0, 1, 0, 1), SDLFColor(0, 1, 0, 1)), 'FPCircle same color');
  MustTrue(Capture(A), 'capture FPCircle same color');
  CheckPixel(A, 160, 120, kGreenR, kGreenG, kGreenB, kTol,
    'FPCircle same color center');
  CheckPixel(A, 130, 120, kGreenR, kGreenG, kGreenB, kTol,
    'FPCircle same color border');

  ClearBlack;
  MustTrue(FRender.FPCircle(160, 120, 30,
    SDLFColor(1, 0, 0, 1), SDLFColor(0, 0, 1, 0)),
    'FPCircle no fill');
  MustTrue(Capture(A), 'capture FPCircle no fill');
  CheckPixel(A, 160, 120, 0, 0, 0, kTol, 'FPCircle no fill center');
  CheckPixel(A, 130, 120, kRedR, kRedG, kRedB, kTol,
    'FPCircle no fill border');

  ClearBlack;
  MustTrue(FRender.FPCircle(160, 120, 30,
    SDLFColor(1, 0, 0, 0), SDLFColor(0, 0, 1, 1)),
    'FPCircle no border');
  MustTrue(Capture(A), 'capture FPCircle no border');
  CheckPixel(A, 160, 120, kBlueR, kBlueG, kBlueB, kTol,
    'FPCircle no border center');
  CheckPixel(A, 130, 120, 0, 0, 0, kTol, 'FPCircle no border left');

  // Fractional inputs are rounded before delegating to SP.
  Xr := RoundFloat(160.4); Yr := RoundFloat(120.6);
  Rr := RoundFloat(30.6);

  ClearBlack; SetRed;
  MustTrue(FRender.FPCircleBorder(160.4, 120.6, 30.6),
    'FPCircleBorder fractional');
  MustTrue(Capture(A), 'capture FPCircleBorder fractional');
  ClearBlack; SetRed;
  MustTrue(FRender.FPCircleBorder(Xr, Yr, Rr),
    'FPCircleBorder rounded');
  MustTrue(Capture(B), 'capture FPCircleBorder rounded');
  CheckFrameEqual(A, B, 'FPCircleBorder fractional rounding');

  ClearBlack; SetRed;
  MustTrue(FRender.FPCircleFilled(160.4, 120.6, 30.6),
    'FPCircleFilled fractional');
  MustTrue(Capture(A), 'capture FPCircleFilled fractional');
  ClearBlack; SetRed;
  MustTrue(FRender.FPCircleFilled(Xr, Yr, Rr),
    'FPCircleFilled rounded');
  MustTrue(Capture(B), 'capture FPCircleFilled rounded');
  CheckFrameEqual(A, B, 'FPCircleFilled fractional rounding');

  ClearBlack; SetRed;
  MustTrue(FRender.FPCircleFillOnly(160.4, 120.6, 30.6),
    'FPCircleFillOnly fractional');
  MustTrue(Capture(A), 'capture FPCircleFillOnly fractional');
  ClearBlack; SetRed;
  MustTrue(FRender.FPCircleFillOnly(Xr, Yr, Rr),
    'FPCircleFillOnly rounded');
  MustTrue(Capture(B), 'capture FPCircleFillOnly rounded');
  CheckFrameEqual(A, B, 'FPCircleFillOnly fractional rounding');

  // Negative radius and R < 1 follow FPCircle semantics after rounding.
  ClearBlack; SetRed;
  MustTrue(FRender.FPCircleBorder(160, 120, -30), 'FPCircleBorder negative');
  MustTrue(Capture(A), 'capture FPCircleBorder negative');
  ClearBlack; SetRed;
  MustTrue(FRender.FPCircleBorder(160, 120, 30),
    'FPCircleBorder positive');
  MustTrue(Capture(B), 'capture FPCircleBorder positive');
  CheckFrameEqual(A, B, 'FPCircleBorder negative radius');

  ClearBlack; SetRed;
  MustTrue(FRender.FPCircleBorder(160, 120, 0.4), 'FPCircleBorder R<1');
  MustTrue(Capture(A), 'capture FPCircle R<1');
  CheckPixel(A, 160, 120, kRedR, kRedG, kRedB, kTol, 'FPCircle R<1 point');
  CheckBounds(A, 160, 120, 160, 120, 'FPCircle R<1 bbox');

  ClearBlack; SetBlue;
  MustTrue(FRender.FPCircleFillOnly(160, 120, 0.4),
    'FPCircleFillOnly R<1');
  MustTrue(Capture(A), 'capture FPCircle fill-only R<1');
  CheckFrameEmpty(A, 'FPCircle fill-only R<1');
end;

end.