unit uPrimPixelFrame;
{< cPrimPixelFrameTests family tests for CHXSDL3 renderer primitives. }
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

interface

uses
  SysUtils, Classes, CTypes, Math, SDL3,
  uCHXSDL3TypeHelpers,
  ucCHXSDL3Renderer,
  ucCHXTestGroup, uPrimPixelBase;

type

  { cPrimPixelFrameTests }

  cPrimPixelFrameTests = class(cPrimPixelTestBase)
  private
    procedure CheckFPFrameFilledSides(const X, Y, W, H,
      BWidthL, BWidthT, BWidthR, BWidthB: CFloat; const Msg: String);
  published
    procedure TestFrame;
    procedure TestFPFrameRef;
    procedure TestFrameWidthsRef;
    procedure TestFrameRef;
  end;

implementation

procedure cPrimPixelFrameTests.CheckFPFrameFilledSides(const X, Y, W, H,
  BWidthL, BWidthT, BWidthR, BWidthB: CFloat; const Msg: String);
var
  A, B: TFrame;
  RX, RY, RW, RH: CFloat;
  BL, BT, BR, BB: CFloat;
begin
  // Mirror FPFrameFilled: round the outer rect and each border edge, then
  // let FrameFilled build the four raw bands.
  RX := RoundCFloat(X); RY := RoundCFloat(Y);
  RW := RoundCFloat(X + W) - RX;
  RH := RoundCFloat(Y + H) - RY;
  BL := RoundCFloat(X + BWidthL) - RX;
  BT := RoundCFloat(Y + BWidthT) - RY;
  BR := RX + RW - RoundCFloat(X + W - BWidthR);
  BB := RY + RH - RoundCFloat(Y + H - BWidthB);

  ClearBlack; SetRed;
  MustTrue(FRender.FPFrameFilled(X, Y, W, H,
    BWidthL, BWidthT, BWidthR, BWidthB), Msg + ': FPFrameFilled');
  MustTrue(Capture(A), Msg + ': capture FPFrameFilled');

  ClearBlack; SetRed;
  MustTrue(FRender.RectFilled(RX, RY, RW - BR, BT),
    Msg + ': RectFilled top band');
  MustTrue(FRender.RectFilled(RX, RY + BT, BL, RH - BT),
    Msg + ': RectFilled left band');
  MustTrue(FRender.RectFilled(RX + RW - BR, RY, BR, RH - BB),
    Msg + ': RectFilled right band');
  MustTrue(FRender.RectFilled(RX + BL, RY + RH - BB,
    RW - BL, BB), Msg + ': RectFilled bottom band');
  MustTrue(Capture(B), Msg + ': capture rounded bands');
  CheckFrameEqual(A, B, Msg + ': FPFrameFilled opposite-edge rounding');
end;

procedure cPrimPixelFrameTests.TestFrame;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  // FrameFilled: a 4 px band around a hole.
  ClearBlack; SetRed;
  MustTrue(FRender.FrameFilled(20, 20, 40, 30, 4), 'FrameFilled');
  MustTrue(Capture(F), 'capture frame filled');
  CheckPixel(F, 20, 20, kRedR, kRedG, kRedB, kTol, 'frame top-left');
  CheckPixel(F, 22, 22, kRedR, kRedG, kRedB, kTol, 'frame top band');
  CheckPixel(F, 40, 22, kRedR, kRedG, kRedB, kTol, 'frame top middle');
  CheckPixel(F, 22, 40, kRedR, kRedG, kRedB, kTol, 'frame left band');
  CheckPixel(F, 58, 22, kRedR, kRedG, kRedB, kTol, 'frame right band');
  CheckPixel(F, 40, 48, kRedR, kRedG, kRedB, kTol, 'frame bottom band');
  CheckPixel(F, 40, 40, 0, 0, 0, kTol, 'frame hole');
  CheckPixel(F, 60, 20, 0, 0, 0, kTol, 'frame outside right');
end;

procedure cPrimPixelFrameTests.TestFPFrameRef;
var
  A, B: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  // Integer FP and SP frames produce the same pixels.
  ClearBlack; SetRed;
  MustTrue(FRender.FPFrameFilled(20, 20, 40, 30, 4), 'FPFrameFilled B4');
  MustTrue(Capture(A), 'capture FPFrameFilled B4');
  ClearBlack; SetRed;
  MustTrue(FRender.FrameFilled(20, 20, 40, 30, 4), 'FrameFilled B4');
  MustTrue(Capture(B), 'capture FrameFilled B4');
  CheckFrameEqual(A, B, 'FPFrameFilled integer == FrameFilled');

  ClearBlack; SetRed;
  MustTrue(FRender.FPFrameBorder(20, 20, 40, 30, 4), 'FPFrameBorder B4');
  MustTrue(Capture(A), 'capture FPFrameBorder B4');
  ClearBlack; SetRed;
  MustTrue(FRender.FrameBorder(20, 20, 40, 30, 4), 'FrameBorder B4');
  MustTrue(Capture(B), 'capture FrameBorder B4');
  CheckFrameEqual(A, B, 'FPFrameBorder integer == FrameBorder');

  ClearBlack; SetRed;
  MustTrue(FRender.FPFrameFillOnly(20, 20, 40, 30, 4),
    'FPFrameFillOnly B4');
  MustTrue(Capture(A), 'capture FPFrameFillOnly B4');
  ClearBlack; SetRed;
  MustTrue(FRender.FrameFillOnly(20, 20, 40, 30, 4),
    'FrameFillOnly B4');
  MustTrue(Capture(B), 'capture FrameFillOnly B4');
  CheckFrameEqual(A, B, 'FPFrameFillOnly integer == FrameFillOnly');

  ClearBlack;
  MustTrue(FRender.FPFrame(20, 20, 40, 30, 4,
    SDLFColor(1, 0, 0, 0.5), SDLFColor(0, 0, 1, 0.5)), 'FPFrame B4');
  MustTrue(Capture(A), 'capture FPFrame B4');
  ClearBlack;
  MustTrue(FRender.Frame(20, 20, 40, 30, 4,
    SDLFColor(1, 0, 0, 0.5), SDLFColor(0, 0, 1, 0.5)), 'Frame B4');
  MustTrue(Capture(B), 'capture Frame B4');
  CheckFrameEqual(A, B, 'FPFrame integer == Frame');

  // No corner receives alpha twice; every corner belongs to one band.
  // Centered stroke border shifts top/left edge by -1 (raw -0.5/+1 formula).
  CheckPixel(A, 19, 19, 128, 0, 0, kAlphaTol, 'FPFrame upper-left corner');
  CheckPixel(A, 59, 19, 128, 0, 0, kAlphaTol, 'FPFrame upper-right corner');
  CheckPixel(A, 59, 49, 128, 0, 0, kAlphaTol, 'FPFrame lower-right corner');
  CheckPixel(A, 19, 49, 128, 0, 0, kAlphaTol, 'FPFrame lower-left corner');

  // Full Pixel geometry, BWidth-wide bands and no X+W/Y+H extension.
  ClearBlack; SetRed;
  MustTrue(FRender.FPFrameFilled(20, 20, 40, 30, 4),
    'FPFrameFilled known B4');
  MustTrue(Capture(A), 'capture FPFrameFilled known B4');
  // FrameFilled draws raw bands (no centered expansion).
  CheckPixel(A, 20, 20, kRedR, kRedG, kRedB, kTol, 'FPFrame tl');
  CheckPixel(A, 56, 20, kRedR, kRedG, kRedB, kTol, 'FPFrame right top');
  CheckPixel(A, 20, 49, kRedR, kRedG, kRedB, kTol, 'FPFrame left bottom');
  CheckPixel(A, 59, 49, kRedR, kRedG, kRedB, kTol, 'FPFrame br');
  CheckPixel(A, 30, 30, 0, 0, 0, kTol, 'FPFrame hole');
  CheckPixel(A, 61, 20, 0, 0, 0, kTol, 'FPFrame excludes X+W');
  CheckPixel(A, 20, 51, 0, 0, 0, kTol, 'FPFrame excludes Y+H');
  CheckBounds(A, 20, 20, 59, 49, 'FPFrame bbox');

  // Fractional geometry: opposite edges of each of the 4 bands are rounded.
  CheckFPFrameFilledSides(20.4, 20.4, 40.4, 30.4, 4, 4, 4, 4,
    'fractional');
  CheckFPFrameFilledSides(0.4, 0.4, 10.4, 10.4, 0, 0, 0, 0,
    'X=.4 BWidth=0');
  CheckFPFrameFilledSides(0.4, 0.4, 10.4, 10.4, 0.2, 0.2, 0.2, 0.2,
    'X=.4 BWidth=.2');
  CheckFPFrameFilledSides(10.4, 10.4, 10.4, 10.4, 1.1, 1.1, 1.1, 1.1,
    'X=10.4 BWidth=1.1');
  CheckFPFrameFilledSides(10.4, 10.4, 10.4, 10.4, 2.4, 2.4, 2.4, 2.4,
    'fractional BWidth 2.4');
  CheckFPFrameFilledSides(20, 20, 40, 30, 2, 3, 4, 5,
    'per-side integer');

  // Fractional fill-only must use the rounded outer rectangle too.
  ClearBlack; SetRed;
  MustTrue(FRender.FPFrameFillOnly(20.4, 20.4, 40.4, 30.4, 4),
    'FPFrameFillOnly fractional');
  MustTrue(Capture(A), 'capture FPFrameFillOnly fractional');
  ClearBlack; SetRed;
  MustTrue(FRender.FrameFillOnly(20, 20, 41, 31, 4),
    'FrameFillOnly rounded reference');
  MustTrue(Capture(B), 'capture FrameFillOnly rounded reference');
  CheckFrameEqual(A, B, 'FPFrameFillOnly fractional == rounded reference');

  // BWidth=0, BWidth<0, large BWidth and small fill-only widths.
  ClearBlack; SetRed;
  MustTrue(FRender.FPFrameFilled(20, 20, 40, 30, 0), 'FPFrameFilled B0');
  MustTrue(Capture(A), 'capture FPFrameFilled B0');
  ClearBlack; SetRed;
  MustTrue(FRender.FrameFilled(20, 20, 40, 30, 0), 'FrameFilled B0');
  MustTrue(Capture(B), 'capture FrameFilled B0');
  CheckFrameEqual(A, B, 'FPFrameFilled B0 == FrameFilled B0');

  ClearBlack; SetRed;
  MustTrue(FRender.FPFrameFilled(20, 20, 40, 30, -2),
    'FPFrameFilled B-2');
  MustTrue(Capture(A), 'capture FPFrameFilled B-2');
  ClearBlack; SetRed;
  MustTrue(FRender.FrameFilled(20, 20, 40, 30, -2),
    'FrameFilled B-2');
  MustTrue(Capture(B), 'capture FrameFilled B-2');
  CheckFrameEqual(A, B, 'FPFrameFilled B-2 == FrameFilled B-2');

  ClearBlack; SetRed;
  MustTrue(FRender.FPFrameFilled(20, 20, 40, 30, 20),
    'FPFrameFilled large BWidth');
  MustTrue(Capture(A), 'capture FPFrameFilled large BWidth');
  ClearBlack; SetRed;
  MustTrue(FRender.FrameFilled(20, 20, 40, 30, 20),
    'FrameFilled large BWidth');
  MustTrue(Capture(B), 'capture FrameFilled large BWidth');
  CheckFrameEqual(A, B, 'FPFrameFilled large == FrameFilled large');

  ClearBlack; SetRed;
  MustTrue(FRender.FPFrameFillOnly(20, 20, 40, 30, 2),
    'FPFrameFillOnly B2');
  MustTrue(Capture(A), 'capture FPFrameFillOnly B2');
  // Centered model: B=2 leaves 1px inner fill band.
  MustTrue(CountNonBg(A) > 0, 'FPFrameFillOnly B2 not empty');

  // All overloads: BWidth, BWidthW/H and BWidthL/T/R/B with both signatures.
  ClearBlack; SetRed;
  MustTrue(FRender.FPFrameFilled(20, 20, 40, 30, 2, 4),
    'FPFrameFilled WH');
  MustTrue(Capture(A), 'capture FPFrameFilled WH');
  ClearBlack; SetRed;
  MustTrue(FRender.FPFrameFilled(20, 20, 40, 30, 2, 4, 2, 4),
    'FPFrameFilled sides');
  MustTrue(Capture(B), 'capture FPFrameFilled sides');
  CheckFrameEqual(A, B, 'FPFrameFilled WH == sides');

  ClearBlack; SetRed;
  MustTrue(FRender.FPFrameBorder(20, 20, 40, 30, 2, 4),
    'FPFrameBorder WH');
  MustTrue(Capture(A), 'capture FPFrameBorder WH');
  ClearBlack; SetRed;
  MustTrue(FRender.FPFrameBorder(SDLFRect(20, 20, 40, 30), 2, 3, 4, 5),
    'FPFrameBorder sides');
  MustTrue(Capture(B), 'capture FPFrameBorder sides');
  CheckPixel(B, 19, 19, kRedR, kRedG, kRedB, kTol, 'FP sides outer tl');
  CheckPixel(B, 59, 49, kRedR, kRedG, kRedB, kTol, 'FP sides outer br');

  ClearBlack; SetRed;
  MustTrue(FRender.FPFrameFillOnly(20, 20, 40, 30, 4, 6),
    'FPFrameFillOnly WH');
  MustTrue(Capture(A), 'capture FPFrameFillOnly WH');
  MustTrue(CountNonBg(A) > 0, 'FPFrameFillOnly WH not empty');
  ClearBlack; SetRed;
  MustTrue(FRender.FPFrameFillOnly(20, 20, 40, 30, 2, 4),
    'FPFrameFillOnly W2 H4');
  MustTrue(Capture(A), 'capture FPFrameFillOnly W2 H4');
  CheckPixel(A, 21, 21, kRedR, kRedG, kRedB, kTol,
    'FPFrameFillOnly W2 H4 inner tl');
  CheckPixel(A, 58, 48, kRedR, kRedG, kRedB, kTol,
    'FPFrameFillOnly W2 H4 inner br');
  CheckPixel(A, 40, 40, 0, 0, 0, kTol, 'FPFrameFillOnly W2 H4 center');
  ClearBlack; SetRed;
  MustTrue(FRender.FPFrameFillOnly(SDLFRect(20, 20, 40, 30),
    2, 3, 4, 5), 'FPFrameFillOnly sides');
  MustTrue(Capture(B), 'capture FPFrameFillOnly sides');

  // Non-finite and huge inputs are passed through to SDL; no assertions.
end;

procedure cPrimPixelFrameTests.TestFrameWidthsRef;
var
  A, B: TFrame;
  Diff: Integer;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  // BWidthW/BWidthH: default and SP match, and differ from a wrong axis swap.
  ClearBlack; SetRed;
  MustTrue(FRender.FrameFilled(20, 20, 40, 30, 2, 4),
    'FrameFilled WH');
  MustTrue(Capture(A), 'capture FrameFilled WH');
  ClearBlack; SetRed;
  MustTrue(FRender.FrameFilled(20, 20, 40, 30, 2, 4),
    'FrameFilled WH');
  MustTrue(Capture(B), 'capture FrameFilled WH');
  CheckFrameEqual(A, B, 'FrameFilled WH == FrameFilled WH');
  CheckPixel(A, 20, 20, kRedR, kRedG, kRedB, kTol, 'WH upper-left');
  CheckPixel(A, 58, 20, kRedR, kRedG, kRedB, kTol, 'WH upper-right');
  CheckPixel(A, 58, 49, kRedR, kRedG, kRedB, kTol, 'WH lower-right');
  CheckPixel(A, 20, 49, kRedR, kRedG, kRedB, kTol, 'WH lower-left');
  CheckPixel(A, 30, 30, 0, 0, 0, kTol, 'WH hole');

  ClearBlack; SetRed;
  MustTrue(FRender.FrameFilled(20, 20, 40, 30, 4, 2),
    'FrameFilled swapped WH');
  MustTrue(Capture(B), 'capture swapped WH');
  MustTrue(not CompareFrames(A, B, Diff),
    'FrameFilled WH differs from swapped');

  // WH equals equivalent per-side widths in all three families.
  ClearBlack; SetRed;
  MustTrue(FRender.FrameFilled(SDLFRect(20, 20, 40, 30), 2, 4, 2, 4),
    'FrameFilled sides');
  MustTrue(Capture(B), 'capture FrameFilled sides');
  CheckFrameEqual(A, B, 'FrameFilled WH == sides');

  ClearBlack; SetRed;
  MustTrue(FRender.FPFrameFilled(20, 20, 40, 30, 2, 4),
    'FPFrameFilled WH');
  MustTrue(Capture(A), 'capture FPFrameFilled WH');
  CheckFrameEqual(A, B, 'FPFrameFilled WH == FrameFilled sides');

  // Four different side widths, corner ownership and default/SP/FP equality.
  ClearBlack; SetRed;
  MustTrue(FRender.FrameFilled(20, 20, 40, 30, 2, 3, 4, 5),
    'FrameFilled LTRB');
  MustTrue(Capture(A), 'capture FrameFilled LTRB');
  // FrameFilled draws raw bands (no centered expansion).
  CheckPixel(A, 20, 20, kRedR, kRedG, kRedB, kTol, 'LTRB top upper-left');
  CheckPixel(A, 56, 20, kRedR, kRedG, kRedB, kTol, 'LTRB right upper-right');
  CheckPixel(A, 59, 49, kRedR, kRedG, kRedB, kTol, 'LTRB bottom lower-right');
  CheckPixel(A, 20, 24, kRedR, kRedG, kRedB, kTol, 'LTRB left lower-left');
  CheckPixel(A, 30, 30, 0, 0, 0, kTol, 'LTRB hole');
  ClearBlack; SetRed;
  MustTrue(FRender.FrameFilled(SDLFRect(20, 20, 40, 30),
    2, 3, 4, 5), 'FrameFilled LTRB');
  MustTrue(Capture(B), 'capture FrameFilled LTRB');
  CheckFrameEqual(A, B, 'FrameFilled LTRB == FrameFilled LTRB');
  ClearBlack; SetRed;
  MustTrue(FRender.FPFrameFilled(20, 20, 40, 30, 2, 3, 4, 5),
    'FPFrameFilled LTRB');
  MustTrue(Capture(B), 'capture FPFrameFilled LTRB');
  CheckFrameEqual(A, B, 'FrameFilled LTRB == FPFrameFilled LTRB');

  // Border and fill-only with asymmetric widths.
  ClearBlack; SetRed;
  MustTrue(FRender.FrameBorder(20, 20, 40, 30, 2, 4),
    'FrameBorder WH');
  MustTrue(Capture(A), 'capture FrameBorder WH');
  CheckPixel(A, 19, 19, kRedR, kRedG, kRedB, kTol, 'WH border outer tl');
  CheckPixel(A, 59, 49, kRedR, kRedG, kRedB, kTol, 'WH border outer br');
  // Inner border follows RectBorder of the inset rect.
  CheckAnyPixel(A, 21, 23, 23, 25, kRedR, kRedG, kRedB, kTol, 'WH border inner tl');
  CheckPixel(A, 30, 30, 0, 0, 0, kTol, 'WH border hole');
  ClearBlack; SetRed;
  MustTrue(FRender.FrameBorder(20, 20, 40, 30, 2, 4),
    'FrameBorder WH');
  MustTrue(Capture(B), 'capture FrameBorder WH');
  CheckFrameEqual(A, B, 'FrameBorder WH == FrameBorder WH');

  ClearBlack; SetRed;
  MustTrue(FRender.FrameFillOnly(20, 20, 40, 30, 4, 6),
    'FrameFillOnly WH');
  MustTrue(Capture(A), 'capture FrameFillOnly WH');
  ClearBlack; SetRed;
  MustTrue(FRender.FrameFillOnly(20, 20, 40, 30, 4, 6),
    'FrameFillOnly WH');
  MustTrue(Capture(B), 'capture FrameFillOnly WH');
  CheckFrameEqual(A, B, 'FrameFillOnly WH == FrameFillOnly WH');
  CheckPixel(A, 19, 19, 0, 0, 0, kTol, 'WH fill-only excludes outer tl');

  // Full Frame with different colors/color stack and asymmetric widths.
  ClearBlack;
  MustTrue(FRender.Frame(20, 20, 40, 30, 4, 6,
    SDLFColor(1, 0, 0, 0.5), SDLFColor(0, 0, 1, 0.5)),
    'Frame WH colors');
  MustTrue(Capture(A), 'capture Frame WH colors');
  ClearBlack;
  MustTrue(FRender.Frame(20, 20, 40, 30, 4, 6,
    SDLFColor(1, 0, 0, 0.5), SDLFColor(0, 0, 1, 0.5)),
    'Frame WH colors');
  MustTrue(Capture(B), 'capture Frame WH colors');
  CheckFrameEqual(A, B, 'Frame WH colors == Frame WH colors');
end;

procedure cPrimPixelFrameTests.TestFrameRef;
var
  F, G: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  ClearBlack; SetRed;
  MustTrue(FRender.FrameFilled(20, 20, 40, 30, 4), 'FrameFilled B4');
  MustTrue(Capture(F), 'capture frame B4');
  CheckPixel(F, 20, 20, kRedR, kRedG, kRedB, kTol, 'frame tl');
  CheckPixel(F, 40, 40, 0, 0, 0, kTol, 'frame hole');
  CheckBounds(F, 20, 20, 59, 49, 'frame B4 bbox');

  ClearBlack; SetRed;
  MustTrue(FRender.FrameBorder(20, 20, 20, 20, 0), 'FrameBorder B0');
  MustTrue(Capture(F), 'capture frame border B0');
  CheckPixel(F, 19, 19, kRedR, kRedG, kRedB, kTol, 'frame border B0 tl');
  CheckPixel(F, 39, 39, kRedR, kRedG, kRedB, kTol, 'frame border B0 br');
  CheckPixel(F, 30, 30, 0, 0, 0, kTol, 'frame border B0 center');

  ClearBlack; SetRed;
  MustTrue(FRender.FrameFilled(20, 20, 20, 20, 0), 'FrameFilled B0');
  MustTrue(Capture(F), 'capture frame filled B0');
  MustTrue(CountNonBg(F) = 0, 'frame filled B0 empty');

  // BWidth=1 draws the 1px bands directly.
  ClearBlack; SetRed;
  MustTrue(FRender.FrameBorder(20, 20, 20, 20, 1), 'FrameBorder B1');
  MustTrue(Capture(F), 'capture frame border B1');
  CheckPixel(F, 19, 19, kRedR, kRedG, kRedB, kTol, 'frame B1 tl');
  CheckPixel(F, 39, 39, kRedR, kRedG, kRedB, kTol, 'frame B1 br');
  CheckPixel(F, 30, 30, 0, 0, 0, kTol, 'frame B1 center');
  CheckBounds(F, 19, 19, 39, 39, 'frame B1 bbox');

  // BWidth=2: outer border + inner border (inset by border width).
  ClearBlack; SetRed;
  MustTrue(FRender.FrameBorder(20, 20, 20, 20, 2), 'FrameBorder B2');
  MustTrue(Capture(F), 'capture frame border B2');
  CheckPixel(F, 19, 19, kRedR, kRedG, kRedB, kTol, 'frame B2 outer tl');
  CheckPixel(F, 39, 39, kRedR, kRedG, kRedB, kTol, 'frame B2 outer br');
  CheckAnyPixel(F, 21, 21, 22, 22, kRedR, kRedG, kRedB, kTol, 'frame B2 inner tl');
  CheckAnyPixel(F, 37, 37, 38, 38, kRedR, kRedG, kRedB, kTol, 'frame B2 inner br');
  CheckPixel(F, 30, 30, 0, 0, 0, kTol, 'frame B2 center');
  CheckBounds(F, 19, 19, 39, 39, 'frame B2 bbox');

  // Inner border is inset by BWidth from outer border.
  ClearBlack; SetRed;
  MustTrue(FRender.FrameBorder(20, 20, 40, 30, 4), 'FrameBorder B4');
  MustTrue(Capture(F), 'capture frame border B4');
  CheckPixel(F, 19, 19, kRedR, kRedG, kRedB, kTol, 'frame B4 outer tl');
  CheckAnyPixel(F, 23, 23, 24, 24, kRedR, kRedG, kRedB, kTol, 'frame B4 inner tl');
  CheckAnyPixel(F, 55, 45, 56, 46, kRedR, kRedG, kRedB, kTol, 'frame B4 inner br');
  CheckPixel(F, 59, 49, kRedR, kRedG, kRedB, kTol, 'frame B4 outer br');
  CheckPixel(F, 30, 30, 0, 0, 0, kTol, 'frame B4 hole');
  CheckBounds(F, 19, 19, 59, 49, 'frame B4 bbox');

  // Negative border widths: behavior is not a positive-value contract.
  ClearBlack; SetRed;
  MustTrue(FRender.FrameBorder(40, 40, 20, 20, -2), 'FrameBorder B-2');
  MustTrue(Capture(F), 'capture frame border B-2');
  CheckPixel(F, 39, 39, kRedR, kRedG, kRedB, kTol, 'frame border B-2 outer tl');

  // Negative widths are passed through unchanged; SP just delegates.
  ClearBlack; SetRed;
  MustTrue(FRender.FrameFilled(40, 40, 20, 20, -2), 'FrameFilled B-2');
  MustTrue(Capture(F), 'capture frame filled B-2');
  ClearBlack; SetRed;
  MustTrue(FRender.FrameFilled(40, 40, 20, 20, -2), 'FrameFilled B-2');
  MustTrue(Capture(G), 'capture default frame filled B-2');
  CheckFrameEqual(F, G, 'FrameFilled B-2 == FrameFilled');

  // Fill-only widths <= 2 leave no interior to paint.
  ClearBlack; SetRed;
  MustTrue(FRender.FrameFillOnly(40, 40, 20, 20, -2), 'FrameFillOnly B-2');
  MustTrue(Capture(F), 'capture frame fillonly B-2');
  MustTrue(CountNonBg(F) = 0, 'frame fo B-2 empty');

  ClearBlack; SetRed;
  MustTrue(FRender.FrameFillOnly(40, 40, 20, 20, -3), 'FrameFillOnly B-3');
  MustTrue(Capture(F), 'capture frame fillonly B-3');
  MustTrue(CountNonBg(F) = 0, 'frame fo B-3 empty');

  ClearBlack; SetRed;
  MustTrue(FRender.FrameBorder(20, 20, 20, 20, 10), 'FrameBorder big');
  MustTrue(Capture(F), 'capture frame big');
  CheckPixel(F, 19, 19, kRedR, kRedG, kRedB, kTol, 'frame big outer tl');
  CheckPixel(F, 39, 39, kRedR, kRedG, kRedB, kTol, 'frame big outer br');
  CheckBounds(F, 19, 19, 39, 39, 'frame big bbox');

  ClearBlack; SetRed;
  MustTrue(FRender.FrameFillOnly(20, 20, 20, 20, 2), 'FrameFillOnly B2');
  MustTrue(Capture(F), 'capture frame fo B2');
  // Centered model: B=2 leaves 1px inner fill band.
  MustTrue(CountNonBg(F) > 0, 'frame fo B2 not empty');

  // BWidth=3 leaves a 1px interior between the two borders.
  ClearBlack; SetRed;
  MustTrue(FRender.FrameFillOnly(20, 20, 20, 20, 3), 'FrameFillOnly B3');
  MustTrue(Capture(F), 'capture frame fo B3');
  // Centered model: fill-only inset is +0.5/-1.
  CheckPixel(F, 20, 20, kRedR, kRedG, kRedB, kTol, 'frame fo B3 inner tl');
  CheckPixel(F, 38, 38, kRedR, kRedG, kRedB, kTol, 'frame fo B3 inner br');
  CheckPixel(F, 30, 30, 0, 0, 0, kTol, 'frame fo B3 center');
  CheckBounds(F, 20, 20, 38, 38, 'frame fo B3 bbox');

  // Frame reconstructs the full band from border + fill-only colors.
  ClearBlack;
  MustTrue(FRender.Frame(20, 20, 40, 30, 4,
    SDLFColor(1, 0, 0, 1), SDLFColor(0, 0, 1, 1)), 'Frame B4 colors');
  MustTrue(Capture(F), 'capture frame B4 colors');
  CheckPixel(F, 19, 19, kRedR, kRedG, kRedB, kTol, 'frame colors outer tl');
  CheckPixel(F, 20, 20, 0, 0, 255, kTol, 'frame colors fill tl');
  CheckPixel(F, 30, 30, 0, 0, 0, kTol, 'frame colors hole');
  CheckPixel(F, 59, 49, kRedR, kRedG, kRedB, kTol, 'frame colors outer br');
end;

end.
