unit uPrimPixelTriangle;
{< cPrimPixelTriangleTests family tests for CHXSDL3 renderer primitives. }
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

interface

uses
  SysUtils, Classes, CTypes, Math, SDL3,
  uCHXSDL3TypeHelpers,
  ucCHXSDL3Renderer,
  ucCHXTestGroup, uPrimPixelBase;

type

  { cPrimPixelTriangleTests }

  cPrimPixelTriangleTests = class(cPrimPixelTestBase)
  published
    procedure TestTriangle;
  end;

implementation

procedure cPrimPixelTriangleTests.TestTriangle;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  // Triangle border.
  ClearBlack; SetRed;
  MustTrue(FRender.FPTriangleBorder(60, 20, 100, 20, 80, 60),
    'FPTriangleBorder');
  MustTrue(Capture(F), 'capture triangle border');
  CheckPixel(F, 60, 20, kRedR, kRedG, kRedB, kTol, 'triangle v1');
  CheckPixel(F, 100, 20, kRedR, kRedG, kRedB, kTol, 'triangle v2');
  CheckPixel(F, 80, 60, kRedR, kRedG, kRedB, kTol, 'triangle v3');
  CheckPixel(F, 80, 20, kRedR, kRedG, kRedB, kTol, 'triangle top middle');
  CheckPixel(F, 70, 40, kRedR, kRedG, kRedB, kTol, 'triangle left middle');
  CheckPixel(F, 90, 40, kRedR, kRedG, kRedB, kTol, 'triangle right middle');
  CheckPixel(F, 80, 33, 0, 0, 0, kTol, 'triangle center empty');
  // FP border is drawn inside, on the pixel grid.
  CheckBounds(F, 60, 20, 100, 60, 'triangle border bbox');

  // Triangle filled.
  ClearBlack; SetRed;
  MustTrue(FRender.FPTriangleFilled(60, 20, 100, 20, 80, 60),
    'FPTriangleFilled');
  MustTrue(Capture(F), 'capture triangle filled');
  CheckPixel(F, 80, 33, kRedR, kRedG, kRedB, kTol, 'triangle center');
  CheckPixel(F, 80, 25, kRedR, kRedG, kRedB, kTol, 'triangle inside top');
  CheckPixel(F, 80, 50, kRedR, kRedG, kRedB, kTol, 'triangle inside bottom');
  CheckPixel(F, 59, 20, 0, 0, 0, kTol, 'triangle outside left');
  CheckPixel(F, 101, 20, 0, 0, 0, kTol, 'triangle outside right');
  CheckPixel(F, 80, 61, 0, 0, 0, kTol, 'triangle outside bottom');
  CheckBoundsTol(F, 59, 19, 99, 59, 1, 'triangle filled bbox');
end;

end.
