unit uPrimPixelRegPoly;
{< cPrimPixelRegPolyTests family tests for CHXSDL3 renderer primitives. }
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

interface

uses
  SysUtils, Classes, CTypes, Math, SDL3,
  uCHXSDL3TypeHelpers,
  ucCHXSDL3Renderer,
  ucCHXTestGroup, uPrimPixelBase;

type

  { cPrimPixelRegPolyTests }

  cPrimPixelRegPolyTests = class(cPrimPixelTestBase)
  published
    procedure TestRegPoly;
  end;

implementation

procedure cPrimPixelRegPolyTests.TestRegPoly;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  // Regular polygon (CC) border: diamond, integer vertices.
  // n=4, R=10, center (40,40), angle 0 => (40,30),(50,40),(40,50),(30,40)
  ClearBlack; SetRed;
  MustTrue(FRender.RegPolyCCBorder(40, 40, 10, 4, 0), 'RegPolyCCBorder');
  MustTrue(Capture(F), 'capture regpoly border');
  CheckPixel(F, 40, 30, kRedR, kRedG, kRedB, kTol, 'regpoly top vertex');
  CheckPixel(F, 45, 35, kRedR, kRedG, kRedB, kTol, 'regpoly top-right edge');
  CheckPixel(F, 40, 40, 0, 0, 0, kTol, 'regpoly center empty');

  // Filled should cover the raw geometry area.
  ClearBlack; SetRed;
  MustTrue(FRender.RegPolyCCFilled(40, 40, 10, 4, 0), 'RegPolyCCFilled');
  MustTrue(Capture(F), 'capture regpoly filled');
  CheckPixel(F, 43, 37, kRedR, kRedG, kRedB, kTol, 'regpoly filled inside');
  CheckPixel(F, 40, 18, 0, 0, 0, kTol, 'regpoly filled outside top');

  // Fill-only over border: inside filled, border edge keeps border.
  ClearBlack; SetRed;
  MustTrue(FRender.RegPolyCCBorder(40, 40, 10, 4, 0), 'regpoly fill-only border');
  SetBlue;
  MustTrue(FRender.RegPolyCCFillOnly(40, 40, 10, 4, 0), 'RegPolyCCFillOnly');
  MustTrue(Capture(F), 'capture regpoly fill-only');
  CheckPixel(F, 43, 37, kBlueR, kBlueG, kBlueB, kTol,
    'regpoly fill-only inside');
  CheckPixel(F, 40, 30, kRedR, kRedG, kRedB, kTol,
    'regpoly fill-only top vertex keeps border');
  CheckPixel(F, 45, 35, kRedR, kRedG, kRedB, kTol,
    'regpoly fill-only edge keeps border');

  // Edge-inset regression (n=3): circumradius inset must be 0.5/cos(pi/n),
  // not 0.5. For R=20, n=3, angle 0, center (100,120):
  // border top vertex = (100,100); correct fill-only top = (100,101).
  ClearBlack; SetRed;
  MustTrue(FRender.RegPolyCCBorder(100, 120, 20, 3, 0), 'regpoly tri border');
  SetBlue;
  MustTrue(FRender.RegPolyCCFillOnly(100, 120, 20, 3, 0), 'regpoly tri fill-only');
  MustTrue(Capture(F), 'capture regpoly tri fill-only');
  CheckPixel(F, 100, 120, kBlueR, kBlueG, kBlueB, kTol,
    'regpoly tri fill-only center');
  CheckPixel(F, 100, 100, kRedR, kRedG, kRedB, kTol,
    'regpoly tri top vertex keeps border');
  CheckPixel(F, 100, 105, kBlueR, kBlueG, kBlueB, kTol,
    'regpoly tri inside below top');

  // SS variant delegates to CC.
  ClearBlack; SetRed;
  MustTrue(FRender.RegPolySSBorder(40, 40, 20 * sin(Pi / 4), 4, 0),
    'RegPolySSBorder');
  MustTrue(Capture(F), 'capture regpoly ss border');
  CheckPixel(F, 40, 30, kRedR, kRedG, kRedB, kTol, 'regpoly ss top vertex');
  CheckPixel(F, 45, 35, kRedR, kRedG, kRedB, kTol, 'regpoly ss edge');
  CheckPixel(F, 40, 40, 0, 0, 0, kTol, 'regpoly ss center empty');
end;

end.
