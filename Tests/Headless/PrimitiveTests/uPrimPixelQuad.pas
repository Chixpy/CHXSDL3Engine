unit uPrimPixelQuad;
{< cPrimPixelQuadTests family tests for CHXSDL3 renderer primitives. }
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

interface

uses
  SysUtils, Classes, CTypes, Math, SDL3,
  uCHXSDL3TypeHelpers,
  ucCHXSDL3Renderer,
  ucCHXTestGroup, uPrimPixelBase;

type

  { cPrimPixelQuadTests }

  cPrimPixelQuadTests = class(cPrimPixelTestBase)
  published
    procedure TestQuad;
  end;

implementation

procedure cPrimPixelQuadTests.TestQuad;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  // Quad border.
  ClearBlack; SetRed;
  MustTrue(FRender.FPQuadBorder(60, 60, 100, 60, 100, 100, 60, 100),
    'FPQuadBorder');
  MustTrue(Capture(F), 'capture quad border');
  CheckPixel(F, 60, 60, kRedR, kRedG, kRedB, kTol, 'quad corner 1');
  CheckPixel(F, 100, 60, kRedR, kRedG, kRedB, kTol, 'quad corner 2');
  CheckPixel(F, 100, 100, kRedR, kRedG, kRedB, kTol, 'quad corner 3');
  CheckPixel(F, 60, 100, kRedR, kRedG, kRedB, kTol, 'quad corner 4');
  CheckPixel(F, 80, 60, kRedR, kRedG, kRedB, kTol, 'quad top middle');
  CheckPixel(F, 80, 100, kRedR, kRedG, kRedB, kTol, 'quad bottom middle');
  CheckPixel(F, 60, 80, kRedR, kRedG, kRedB, kTol, 'quad left middle');
  CheckPixel(F, 100, 80, kRedR, kRedG, kRedB, kTol, 'quad right middle');
  CheckPixel(F, 80, 80, 0, 0, 0, kTol, 'quad center empty');
  CheckBounds(F, 60, 60, 100, 100, 'quad border bbox');

  // Quad filled.
  ClearBlack; SetRed;
  MustTrue(FRender.FPQuadFilled(60, 60, 100, 60, 100, 100, 60, 100),
    'FPQuadFilled');
  MustTrue(Capture(F), 'capture quad filled');
  CheckPixel(F, 80, 80, kRedR, kRedG, kRedB, kTol, 'quad center');
  CheckPixel(F, 70, 70, kRedR, kRedG, kRedB, kTol, 'quad inside');
  CheckPixel(F, 58, 60, 0, 0, 0, kTol, 'quad outside left');
  CheckPixel(F, 101, 60, 0, 0, 0, kTol, 'quad outside right');
  CheckPixel(F, 80, 58, 0, 0, 0, kTol, 'quad outside top');
  CheckPixel(F, 80, 101, 0, 0, 0, kTol, 'quad outside bottom');
  CheckBoundsTol(F, 59, 59, 100, 99, 1, 'quad filled bbox');
end;

end.
