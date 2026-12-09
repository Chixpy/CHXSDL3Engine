unit uPrimPixelRndRect;
{< cPrimPixelRndRectTests family tests for CHXSDL3 renderer primitives. }
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

interface

uses
  SysUtils, Classes, CTypes, Math, SDL3,
  uCHXSDL3TypeHelpers,
  ucCHXSDL3Renderer,
  ucCHXTestGroup, uPrimPixelBase;

type

  { cPrimPixelRndRectTests }

  cPrimPixelRndRectTests = class(cPrimPixelTestBase)
  published
    procedure TestRndRectCFilled;
    procedure TestRndRectEFilled;
    procedure TestRndRectCBorder;
    procedure TestRndRectEBorder;
    procedure TestRndRectCFillOnly;
    procedure TestRndRectEFillOnly;
    procedure TestRndRectCCombined;
    procedure TestRndRectECombined;
    procedure TestFPRndRectCFilled;
    procedure TestFPRndRectEBorder;
  end;

implementation

procedure cPrimPixelRndRectTests.TestRndRectCFilled;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  ClearBlack; SetRed;
  MustTrue(FRender.RndRectCFilled(60, 60, 100, 80, 20), 'RndRectCFilled');
  MustTrue(Capture(F), 'capture C filled');

  CheckPixel(F, 110, 100, kRedR, kRedG, kRedB, kTol, 'C center');
  CheckPixel(F, 61, 100, kRedR, kRedG, kRedB, kTol, 'C left inside');
  CheckPixel(F, 158, 100, kRedR, kRedG, kRedB, kTol, 'C right inside');
  CheckPixel(F, 110, 61, kRedR, kRedG, kRedB, kTol, 'C top inside');
  CheckPixel(F, 110, 138, kRedR, kRedG, kRedB, kTol, 'C bottom inside');
  CheckPixel(F, 60, 60, 0, 0, 0, kTol, 'C corner outside');
  CheckPixel(F, 59, 100, 0, 0, 0, kTol, 'C outside left');
  CheckPixel(F, 160, 100, 0, 0, 0, kTol, 'C outside right');
  CheckBoundsTol(F, 60, 60, 159, 139, 1, 'C filled bbox');
end;

procedure cPrimPixelRndRectTests.TestRndRectEFilled;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  ClearBlack; SetRed;
  MustTrue(FRender.RndRectEFilled(60, 60, 100, 80, 30, 20), 'RndRectEFilled');
  MustTrue(Capture(F), 'capture E filled');

  CheckPixel(F, 110, 100, kRedR, kRedG, kRedB, kTol, 'E center');
  CheckPixel(F, 61, 100, kRedR, kRedG, kRedB, kTol, 'E left inside');
  CheckPixel(F, 158, 100, kRedR, kRedG, kRedB, kTol, 'E right inside');
  CheckPixel(F, 110, 61, kRedR, kRedG, kRedB, kTol, 'E top inside');
  CheckPixel(F, 110, 138, kRedR, kRedG, kRedB, kTol, 'E bottom inside');
  CheckPixel(F, 60, 60, 0, 0, 0, kTol, 'E corner outside');
  CheckPixel(F, 59, 100, 0, 0, 0, kTol, 'E outside left');
  CheckPixel(F, 160, 100, 0, 0, 0, kTol, 'E outside right');
  CheckBoundsTol(F, 60, 60, 159, 139, 1, 'E filled bbox');
end;

procedure cPrimPixelRndRectTests.TestRndRectCBorder;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  ClearBlack; SetRed;
  MustTrue(FRender.RndRectCBorder(60, 60, 100, 80, 20), 'RndRectCBorder');
  MustTrue(Capture(F), 'capture C border');

  CheckPixel(F, 110, 100, 0, 0, 0, kTol, 'C border center empty');
  CheckAnyPixel(F, 58, 100, 61, 100, kRedR, kRedG, kRedB, kTol,
    'C border left');
  CheckAnyPixel(F, 157, 100, 160, 100, kRedR, kRedG, kRedB, kTol,
    'C border right');
  CheckAnyPixel(F, 110, 58, 110, 61, kRedR, kRedG, kRedB, kTol,
    'C border top');
  CheckAnyPixel(F, 110, 137, 110, 140, kRedR, kRedG, kRedB, kTol,
    'C border bottom');
  CheckAnyPixel(F, 64, 64, 68, 68, kRedR, kRedG, kRedB, kTol,
    'C border corner');
  CheckBoundsTol(F, 59, 59, 158, 138, 2, 'C border bbox');
end;

procedure cPrimPixelRndRectTests.TestRndRectEBorder;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  ClearBlack; SetRed;
  MustTrue(FRender.RndRectEBorder(60, 60, 100, 80, 30, 20), 'RndRectEBorder');
  MustTrue(Capture(F), 'capture E border');

  CheckPixel(F, 110, 100, 0, 0, 0, kTol, 'E border center empty');
  CheckAnyPixel(F, 58, 100, 61, 100, kRedR, kRedG, kRedB, kTol,
    'E border left');
  CheckAnyPixel(F, 157, 100, 160, 100, kRedR, kRedG, kRedB, kTol,
    'E border right');
  CheckAnyPixel(F, 110, 58, 110, 61, kRedR, kRedG, kRedB, kTol,
    'E border top');
  CheckAnyPixel(F, 110, 137, 110, 140, kRedR, kRedG, kRedB, kTol,
    'E border bottom');
  CheckAnyPixel(F, 63, 63, 67, 67, kRedR, kRedG, kRedB, kTol,
    'E border corner');
  CheckBoundsTol(F, 59, 59, 158, 138, 2, 'E border bbox');
end;

procedure cPrimPixelRndRectTests.TestRndRectCFillOnly;
var
  A, B: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  ClearBlack; SetRed;
  MustTrue(FRender.RndRectCFillOnly(60, 60, 100, 80, 20), 'RndRectCFillOnly');
  MustTrue(Capture(A), 'capture C fill only');

  CheckPixel(A, 110, 100, kRedR, kRedG, kRedB, kTol, 'C fill only center');
  CheckPixel(A, 59, 100, 0, 0, 0, kTol, 'C fill only outside left');
  CheckPixel(A, 160, 100, 0, 0, 0, kTol, 'C fill only outside right');
  CheckPixel(A, 62, 62, 0, 0, 0, kTol, 'C fill only corner outside');

  // Same as filling the 0.5 inset rounded rect.
  ClearBlack;
  MustTrue(FRender.RndRectCFilled(60.5, 60.5, 99, 79, 19.5),
    'inset C filled reference');
  MustTrue(Capture(B), 'capture inset C reference');
  CheckFrameEqual(A, B, 'C fill only == inset filled');
end;

procedure cPrimPixelRndRectTests.TestRndRectEFillOnly;
var
  A, B: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  ClearBlack; SetRed;
  MustTrue(FRender.RndRectEFillOnly(60, 60, 100, 80, 30, 20),
    'RndRectEFillOnly');
  MustTrue(Capture(A), 'capture E fill only');

  CheckPixel(A, 110, 100, kRedR, kRedG, kRedB, kTol, 'E fill only center');
  CheckPixel(A, 59, 100, 0, 0, 0, kTol, 'E fill only outside left');
  CheckPixel(A, 160, 100, 0, 0, 0, kTol, 'E fill only outside right');
  CheckPixel(A, 65, 65, 0, 0, 0, kTol, 'E fill only corner outside');

  // Same as filling the 0.5 inset rounded rect.
  ClearBlack;
  MustTrue(FRender.RndRectEFilled(60.5, 60.5, 99, 79, 29.5, 19.5),
    'inset E filled reference');
  MustTrue(Capture(B), 'capture inset E reference');
  CheckFrameEqual(A, B, 'E fill only == inset filled');
end;

procedure cPrimPixelRndRectTests.TestRndRectCCombined;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  // Border and fill with different colors.
  ClearBlack;
  MustTrue(FRender.RndRectC(60, 60, 100, 80, 20,
    SDLFColor(1, 0, 0, 1), SDLFColor(0, 0, 1, 1)), 'RndRectC colors');
  MustTrue(Capture(F), 'capture C colors');
  CheckPixel(F, 110, 100, kBlueR, kBlueG, kBlueB, kTol, 'C combined center');
  CheckAnyPixel(F, 58, 100, 61, 100, kRedR, kRedG, kRedB, kTol,
    'C combined border');

  // Same color fills everything.
  ClearBlack;
  MustTrue(FRender.RndRectC(60, 60, 100, 80, 20,
    SDLFColor(0, 1, 0, 1), SDLFColor(0, 1, 0, 1)), 'RndRectC same color');
  MustTrue(Capture(F), 'capture C same color');
  CheckPixel(F, 110, 100, kGreenR, kGreenG, kGreenB, kTol,
    'C same color center');

  // No fill.
  ClearBlack;
  MustTrue(FRender.RndRectC(60, 60, 100, 80, 20,
    SDLFColor(1, 0, 0, 1), SDLFColor(0, 0, 1, 0)), 'RndRectC no fill');
  MustTrue(Capture(F), 'capture C no fill');
  CheckPixel(F, 110, 100, 0, 0, 0, kTol, 'C no fill center');
  CheckAnyPixel(F, 58, 100, 61, 100, kRedR, kRedG, kRedB, kTol,
    'C no fill border');

  // No border.
  ClearBlack;
  MustTrue(FRender.RndRectC(60, 60, 100, 80, 20,
    SDLFColor(1, 0, 0, 0), SDLFColor(0, 0, 1, 1)), 'RndRectC no border');
  MustTrue(Capture(F), 'capture C no border');
  CheckPixel(F, 110, 100, kBlueR, kBlueG, kBlueB, kTol,
    'C no border center');
  CheckPixel(F, 59, 100, 0, 0, 0, kTol, 'C no border left');
end;

procedure cPrimPixelRndRectTests.TestRndRectECombined;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  ClearBlack;
  MustTrue(FRender.RndRectE(60, 60, 100, 80, 30, 20,
    SDLFColor(1, 0, 0, 1), SDLFColor(0, 0, 1, 1)), 'RndRectE colors');
  MustTrue(Capture(F), 'capture E colors');
  CheckPixel(F, 110, 100, kBlueR, kBlueG, kBlueB, kTol, 'E combined center');
  CheckAnyPixel(F, 58, 100, 61, 100, kRedR, kRedG, kRedB, kTol,
    'E combined border');
end;

procedure cPrimPixelRndRectTests.TestFPRndRectCFilled;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  ClearBlack; SetRed;
  MustTrue(FRender.FPRndRectCFilled(60, 60, 100, 80, 20),
    'FPRndRectCFilled');
  MustTrue(Capture(F), 'capture FP C filled');

  CheckPixel(F, 110, 100, kRedR, kRedG, kRedB, kTol, 'FP C center');
  CheckBoundsTol(F, 60, 60, 159, 139, 1, 'FP C filled bbox');
end;

procedure cPrimPixelRndRectTests.TestFPRndRectEBorder;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  ClearBlack; SetRed;
  MustTrue(FRender.FPRndRectEBorder(60, 60, 100, 80, 30, 20),
    'FPRndRectEBorder');
  MustTrue(Capture(F), 'capture FP E border');

  CheckPixel(F, 110, 100, 0, 0, 0, kTol, 'FP E border center empty');
  CheckAnyPixel(F, 59, 100, 60, 100, kRedR, kRedG, kRedB, kTol,
    'FP E border left');
  CheckBoundsTol(F, 60, 60, 159, 139, 2, 'FP E border bbox');
end;

end.
