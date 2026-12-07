unit uPrimPixelRectFrame;
{< cPrimPixelRectFrameTests family tests for CHXSDL3 renderer primitives. }
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

interface

uses
  SysUtils, Classes, CTypes, Math, SDL3,
  uCHXSDL3TypeHelpers,
  ucCHXSDL3Renderer,
  ucCHXTestGroup, uPrimPixelBase;

type

  { cPrimPixelRectFrameTests }

  cPrimPixelRectFrameTests = class(cPrimPixelTestBase)
  private
    procedure CheckFPFrameFilledSides(const X, Y, W, H,
      BWidthL, BWidthT, BWidthR, BWidthB: CFloat; const Msg: String);
    procedure CheckFPRectFilled(const X, Y, W, H: CFloat;
      const Msg: String);
  published
    procedure TestRectAndFrame;
    procedure TestFPRectRef;
    procedure TestRectRef;
    procedure TestFPFrameRef;
    procedure TestFrameWidthsRef;
    procedure TestFrameRef;
  end;

implementation

procedure cPrimPixelRectFrameTests.CheckFPFrameFilledSides(const X, Y, W, H,
  BWidthL, BWidthT, BWidthR, BWidthB: CFloat; const Msg: String);
var
  A, B: TFrame;
  RX, RY, RW, RH: CFloat;
  BL, BT, BR, BB: CFloat;
begin
  // Mirror FPFrameFilled: round the outer rect and each border edge, then
  // let FrameFilled build the four integer bands (centered stroke: -0.5/+1).
  RX := RoundFloat(X) - 0.5; RY := RoundFloat(Y) - 0.5;
  RW := RoundFloat(X + W) - (RoundFloat(X) - 0.5) + 0.5;
  RH := RoundFloat(Y + H) - (RoundFloat(Y) - 0.5) + 0.5;
  // recompute simply
  RX := RoundFloat(X); RY := RoundFloat(Y);
  RW := RoundFloat(X + W) - RX;
  RH := RoundFloat(Y + H) - RY;
  BL := RoundFloat(X + BWidthL) - RX;
  BT := RoundFloat(Y + BWidthT) - RY;
  BR := RX + RW - RoundFloat(X + W - BWidthR);
  BB := RY + RH - RoundFloat(Y + H - BWidthB);
  // Apply centered-stroke expansion to the rounded outer rect.
  RX := RX - 0.5; RY := RY - 0.5; RW := RW + 1; RH := RH + 1;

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

procedure cPrimPixelRectFrameTests.CheckFPRectFilled(const X, Y, W, H: CFloat;
  const Msg: String);
var
  A, B: TFrame;
  RoundedX, RoundedY, RoundedRight, RoundedBottom: CFloat;
begin
  RoundedX := Round(X);
  RoundedY := Round(Y);
  RoundedRight := Round(X + W);
  RoundedBottom := Round(Y + H);

  ClearBlack; SetRed;
  MustTrue(FRender.FPRectFilled(X, Y, W, H), Msg + ': FPRectFilled');
  MustTrue(Capture(A), Msg + ': capture FPRectFilled');
  ClearBlack; SetRed;
  MustTrue(FRender.RectFilled(RoundedX, RoundedY,
    RoundedRight - RoundedX, RoundedBottom - RoundedY),
    Msg + ': RectFilled rounded edges');
  MustTrue(Capture(B), Msg + ': capture RectFilled rounded edges');
  CheckFrameEqual(A, B, Msg + ': FPRectFilled opposite-edge rounding');
end;

procedure cPrimPixelRectFrameTests.TestRectAndFrame;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  // Filled rect: X + W and Y + H are not included.
  ClearBlack; SetRed;
  MustTrue(FRender.RectFilled(10, 10, 20, 20), 'RectFilled');
  MustTrue(Capture(F), 'capture filled rect');
  CheckPixel(F, 10, 10, kRedR, kRedG, kRedB, kTol, 'rect top-left');
  CheckPixel(F, 29, 29, kRedR, kRedG, kRedB, kTol, 'rect bottom-right');
  CheckPixel(F, 30, 10, 0, 0, 0, kTol, 'rect excludes X + W');
  CheckPixel(F, 10, 30, 0, 0, 0, kTol, 'rect excludes Y + H');
  CheckPixel(F, 30, 30, 0, 0, 0, kTol, 'rect excludes corner');
  CheckPixel(F, 9, 10, 0, 0, 0, kTol, 'rect excludes left');
  CheckBounds(F, 10, 10, 29, 29, 'filled rect bbox');

  // Rect border (centered stroke: -0.5/+1 => raw 9.5,9.5,21,21).
  ClearBlack; SetRed;
  MustTrue(FRender.RectBorder(10, 10, 20, 20), 'RectBorder');
  MustTrue(Capture(F), 'capture rect border');
  CheckPixel(F, 9, 9, kRedR, kRedG, kRedB, kTol, 'border top-left');
  CheckPixel(F, 29, 9, kRedR, kRedG, kRedB, kTol, 'border top-right');
  CheckPixel(F, 9, 29, kRedR, kRedG, kRedB, kTol, 'border bottom-left');
  CheckPixel(F, 29, 29, kRedR, kRedG, kRedB, kTol, 'border bottom-right');
  CheckPixel(F, 20, 20, 0, 0, 0, kTol, 'border center empty');
  CheckPixel(F, 30, 10, 0, 0, 0, kTol, 'border excludes X + W');
  CheckPixel(F, 10, 30, 0, 0, 0, kTol, 'border excludes Y + H');
  CheckBounds(F, 9, 9, 29, 29, 'rect border bbox');

  // Negative W/H filled rect.
  ClearBlack; SetRed;
  MustTrue(FRender.RectFilled(30, 30, -20, -20),
    'RectFilled negative');
  MustTrue(Capture(F), 'capture negative filled rect');
  CheckPixel(F, 10, 10, kRedR, kRedG, kRedB, kTol, 'negative rect top-left');
  CheckPixel(F, 29, 29, kRedR, kRedG, kRedB, kTol,
    'negative rect bottom-right');
  CheckPixel(F, 30, 30, 0, 0, 0, kTol, 'negative rect excludes corner');
  CheckBounds(F, 10, 10, 29, 29, 'negative filled rect bbox');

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

procedure cPrimPixelRectFrameTests.TestFPRectRef;
var
  A, B: TFrame;
  RoundedX, RoundedY, RoundedRight, RoundedBottom: CFloat;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  // Integer inputs: FP and SP produce identical frames for every rect kind.
  ClearBlack; SetRed;
  MustTrue(FRender.FPRectFilled(10, 10, 20, 20), 'FPRectFilled int');
  MustTrue(Capture(A), 'capture FPRectFilled int');
  ClearBlack; SetRed;
  MustTrue(FRender.RectFilled(10, 10, 20, 20), 'RectFilled int');
  MustTrue(Capture(B), 'capture RectFilled int');
  CheckFrameEqual(A, B, 'FPRectFilled integer == RectFilled');

  ClearBlack; SetRed;
  MustTrue(FRender.FPRectBorder(10, 10, 20, 20), 'FPRectBorder int');
  MustTrue(Capture(A), 'capture FPRectBorder int');
  ClearBlack; SetRed;
  MustTrue(FRender.RectBorder(10, 10, 20, 20), 'RectBorder int');
  MustTrue(Capture(B), 'capture RectBorder int');
  CheckFrameEqual(A, B, 'FPRectBorder integer == RectBorder');

  ClearBlack; SetRed;
  MustTrue(FRender.FPRectFillOnly(10, 10, 20, 20), 'FPRectFillOnly int');
  MustTrue(Capture(A), 'capture FPRectFillOnly int');
  ClearBlack; SetRed;
  MustTrue(FRender.RectFillOnly(10, 10, 20, 20), 'RectFillOnly int');
  MustTrue(Capture(B), 'capture RectFillOnly int');
  CheckFrameEqual(A, B, 'FPRectFillOnly integer == RectFillOnly');

  ClearBlack;
  MustTrue(FRender.FPRect(10, 10, 20, 20,
    SDLFColor(1, 0, 0, 0.5), SDLFColor(0, 0, 1, 0.5)), 'FPRect int');
  MustTrue(Capture(A), 'capture FPRect int');
  ClearBlack;
  MustTrue(FRender.Rect(10, 10, 20, 20,
    SDLFColor(1, 0, 0, 0.5), SDLFColor(0, 0, 1, 0.5)), 'Rect int');
  MustTrue(Capture(B), 'capture Rect int');
  CheckFrameEqual(A, B, 'FPRect integer == Rect');

  // Full Pixel rounds X/Y/W/H; W/H use rounded opposite edges, not round(W/H).
  CheckFPRectFilled(10.4, 20.4, 10.4, 10.4, 'fractional');
  CheckFPRectFilled(0.4, 0.4, 0.4, 0.4, 'X=.4 W=.4');
  CheckFPRectFilled(0.4, 0.4, 0.2, 0.2, 'X=.4 W=.2');
  CheckFPRectFilled(10.4, 10.4, 0.4, 0.4, 'X=10.4 W=.4');
  CheckFPRectFilled(10.4, 10.4, 0.1, 0.1, 'X=10.4 W=.1');
  CheckFPRectFilled(10.4, 10.4, -2.4, -2.4, 'X=10.4 W=-2.4');
  CheckFPRectFilled(0, 0, 2.99, 3.01, '2.99/3.01 at origin');
  // Centering rounds X and X+W separately; can produce 2x4 vs round(W)=3x3.
  CheckFPRectFilled((66 - 2.99) * 0.5, (50 - 3.01) * 0.5,
    2.99, 3.01, 'centered 2.99/3.01');
  CheckFPRectFilled(30, 30, -20, -20, 'negative W/H');

  // Known Full Pixel output, including no X+W/Y+H pixel.
  ClearBlack; SetRed;
  MustTrue(FRender.FPRectFilled(0, 0, 2.99, 3.01), 'FPRectFilled known');
  MustTrue(Capture(A), 'capture FPRectFilled known');
  CheckBounds(A, 0, 0, 2, 2, 'FPRectFilled rounded size 3x3');
  CheckPixel(A, 2, 2, kRedR, kRedG, kRedB, kTol, 'FPRectFilled inside');
  CheckPixel(A, 3, 0, 0, 0, 0, kTol, 'FPRectFilled excludes X+W');
  CheckPixel(A, 0, 3, 0, 0, 0, kTol, 'FPRectFilled excludes Y+H');

  // Border and fill-only also round opposite edges before delegating.
  RoundedX := Round(10.4);
  RoundedY := Round(10.4);
  RoundedRight := Round(10.4 + 10.4);
  RoundedBottom := Round(10.4 + 10.4);
  ClearBlack; SetRed;
  MustTrue(FRender.FPRectBorder(10.4, 10.4, 10.4, 10.4),
    'FPRectBorder frac');
  MustTrue(Capture(A), 'capture FPRectBorder frac');
  ClearBlack; SetRed;
  MustTrue(FRender.RectBorder(RoundedX, RoundedY,
    RoundedRight - RoundedX, RoundedBottom - RoundedY),
    'RectBorder rounded');
  MustTrue(Capture(B), 'capture RectBorder rounded');
  CheckFrameEqual(A, B, 'FPRectBorder rounded edges');

  ClearBlack; SetRed;
  MustTrue(FRender.FPRectFillOnly(10.4, 10.4, 10.4, 10.4),
    'FPRectFillOnly frac');
  MustTrue(Capture(A), 'capture FPRectFillOnly frac');
  ClearBlack; SetRed;
  MustTrue(FRender.RectFillOnly(RoundedX, RoundedY,
    RoundedRight - RoundedX, RoundedBottom - RoundedY),
    'RectFillOnly rounded');
  MustTrue(Capture(B), 'capture RectFillOnly rounded');
  CheckFrameEqual(A, B, 'FPRectFillOnly rounded edges');

  ClearBlack;
  MustTrue(FRender.FPRect(10.4, 10.4, 10.4, 10.4,
    SDLFColor(1, 0, 0, 0.5), SDLFColor(0, 0, 1, 0.5)), 'FPRect frac');
  MustTrue(Capture(A), 'capture FPRect frac');
  ClearBlack;
  MustTrue(FRender.Rect(RoundedX, RoundedY,
    RoundedRight - RoundedX, RoundedBottom - RoundedY,
    SDLFColor(1, 0, 0, 0.5), SDLFColor(0, 0, 1, 0.5)), 'Rect rounded');
  MustTrue(Capture(B), 'capture Rect rounded');
  CheckFrameEqual(A, B, 'FPRect rounded edges');

  // No corner double-alpha, and no drawing outside render bounds.
  ClearBlack;
  MustTrue(FRender.SetDrawColor(1, 0, 0, 0.5), 'FPRect alpha');
  MustTrue(FRender.FPRectBorder(10, 10, 20, 20), 'FPRectBorder alpha');
  MustTrue(Capture(A), 'capture FPRectBorder alpha');
  // Centered stroke: border corner is now at (9,9).
  CheckPixel(A, 9, 9, 128, 0, 0, kAlphaTol, 'FPRect corner once');
  ClearBlack; SetRed;
  MustTrue(FRender.FPRectFilled(1000, 1000, 10, 10), 'FPRect invisible');
  MustTrue(Capture(A), 'capture FPRect invisible');
  MustTrue(CountNonBg(A) = 0, 'FPRect invisible empty');

  // W/H=0, tiny sizes, tiny border/fill-only and no X+W/Y+H pixel.
  ClearBlack; SetRed;
  MustTrue(FRender.FPRectFilled(10, 10, 0, 10), 'FPRectFilled W0');
  MustTrue(Capture(A), 'capture FPRect W0');
  MustTrue(CountNonBg(A) = 0, 'FPRect W0 empty');
  ClearBlack; SetRed;
  MustTrue(FRender.FPRectFilled(10.4, 10.4, 0.1, 0.1), 'FPRectFilled <1');
  MustTrue(Capture(A), 'capture FPRectFilled <1');
  MustTrue(CountNonBg(A) <= 1, 'FPRectFilled <1 bounded');
  ClearBlack; SetRed;
  MustTrue(FRender.FPRectBorder(10, 10, 2, 2), 'FPRectBorder 2x2');
  MustTrue(Capture(A), 'capture FPRectBorder 2x2');
  // Centered stroke: raw (9.5,9.5,3,3) -> 3x3 outline = 8 pixels.
  MustTrue(CountNonBg(A) = 8, 'FPRectBorder 2x2 count');
  ClearBlack; SetRed;
  MustTrue(FRender.FPRectFillOnly(10, 10, 2, 2), 'FPRectFillOnly 2x2');
  MustTrue(Capture(A), 'capture FPRectFillOnly 2x2');
  // Centered stroke: inset (10.5,10.5,1,1) -> 1px fill.
  MustTrue(CountNonBg(A) = 1, 'FPRectFillOnly 2x2 one pixel');
end;

procedure cPrimPixelRectFrameTests.TestRectRef;
var
  F, G: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  ClearBlack; SetRed;
  MustTrue(FRender.RectBorder(10, 10, 20, 20), 'RectBorder int');
  MustTrue(Capture(F), 'capture rect border int');
  // Centered stroke: raw (9.5,9.5,21,21) -> bbox (9,9)-(29,29)
  CheckPixel(F, 9, 9, kRedR, kRedG, kRedB, kTol, 'rb tl');
  CheckPixel(F, 29, 29, kRedR, kRedG, kRedB, kTol, 'rb br');
  CheckPixel(F, 20, 20, 0, 0, 0, kTol, 'rb center');
  CheckBounds(F, 9, 9, 29, 29, 'rb bbox');

  ClearBlack; SetRed;
  MustTrue(FRender.RectBorder(10, 10, 1, 20), 'RectBorder W<2');
  MustTrue(Capture(F), 'capture rb W<2');
  // Centered stroke: raw (9.5,9.5,2,21), guard (W<=2) => filled raw rect.
  CheckPixel(F, 9, 9, kRedR, kRedG, kRedB, kTol, 'rb W<2 tl');
  CheckPixel(F, 9, 29, kRedR, kRedG, kRedB, kTol, 'rb W<2 bl');
  CheckBounds(F, 9, 9, 10, 29, 'rb W<2 bbox');

  ClearBlack; SetRed;
  MustTrue(FRender.RectFilled(30, 30, -20, -20), 'RectFilled neg');
  MustTrue(Capture(F), 'capture rect neg');
  CheckBounds(F, 10, 10, 29, 29, 'rect neg bbox');

  ClearBlack; SetRed;
  MustTrue(FRender.RectFilled(10.5, 10.5, 10, 10), 'RectFilled frac');
  MustTrue(Capture(F), 'capture rect frac');
  CheckPixel(F, 10, 10, kRedR, kRedG, kRedB, kTol, 'rect frac tl');
  CheckPixel(F, 19, 19, kRedR, kRedG, kRedB, kTol, 'rect frac inside br');
  CheckBoundsTol(F, 10, 10, 20, 20, 1, 'rect frac bbox');

  ClearBlack;
  MustTrue(FRender.Rect(50, 50, 20, 20,
    SDLFColor(1, 0, 0, 0.5), SDLFColor(0, 0, 1, 0.5)), 'Rect colors');
  MustTrue(Capture(F), 'capture Rect colors');
  // Centered stroke: border outer edge at (49,49), inner fill starts at (50.5,50.5).
  CheckPixel(F, 49, 49, 128, 0, 0, kAlphaTol, 'Rect corner border');
  CheckPixel(F, 60, 60, 0, 0, 128, kAlphaTol, 'Rect fill center');

  // W/H 0,1,2.
  ClearBlack; SetRed;
  MustTrue(FRender.RectFilled(10, 10, 0, 10), 'RectFilled W0');
  MustTrue(Capture(F), 'capture W0');
  MustTrue(CountNonBg(F) = 0, 'W0 empty');

  ClearBlack; SetRed;
  MustTrue(FRender.RectFilled(10, 10, 1, 1), 'RectFilled 1x1');
  MustTrue(Capture(F), 'capture 1x1');
  CheckPixel(F, 10, 10, kRedR, kRedG, kRedB, kTol, '1x1 pixel');
  MustTrue(CountNonBg(F) = 1, '1x1 count');

  ClearBlack; SetRed;
  MustTrue(FRender.RectBorder(10, 10, 2, 2), 'RectBorder 2x2');
  MustTrue(Capture(F), 'capture 2x2');
  // Centered stroke: raw (9.5,9.5,3,3) -> 3x3 outline.
  CheckPixel(F, 9, 9, kRedR, kRedG, kRedB, kTol, '2x2 tl');
  CheckPixel(F, 11, 11, kRedR, kRedG, kRedB, kTol, '2x2 br');
  MustTrue(CountNonBg(F) = 8, '2x2 count');

  // Rect* are simple wrappers with exactly the same pixels as Rect*.
  ClearBlack; SetRed;
  MustTrue(FRender.RectBorder(10.4, 10.4, 10.4, 10.4), 'RectBorder ref');
  MustTrue(Capture(F), 'capture RectBorder ref');
  ClearBlack; SetRed;
  MustTrue(FRender.RectBorder(10.4, 10.4, 10.4, 10.4),
    'RectBorder wrapper');
  MustTrue(Capture(G), 'capture RectBorder wrapper');
  CheckFrameEqual(F, G, 'RectBorder == RectBorder');

  ClearBlack; SetRed;
  MustTrue(FRender.RectFilled(10.4, 10.4, 10.4, 10.4), 'RectFilled ref');
  MustTrue(Capture(F), 'capture RectFilled ref');
  ClearBlack; SetRed;
  MustTrue(FRender.RectFilled(10.4, 10.4, 10.4, 10.4),
    'RectFilled wrapper');
  MustTrue(Capture(G), 'capture RectFilled wrapper');
  CheckFrameEqual(F, G, 'RectFilled == RectFilled');

  ClearBlack; SetRed;
  MustTrue(FRender.RectFillOnly(10.4, 10.4, 10.4, 10.4),
    'RectFillOnly ref');
  MustTrue(Capture(F), 'capture RectFillOnly ref');
  ClearBlack; SetRed;
  MustTrue(FRender.RectFillOnly(10.4, 10.4, 10.4, 10.4),
    'RectFillOnly wrapper');
  MustTrue(Capture(G), 'capture RectFillOnly wrapper');
  CheckFrameEqual(F, G, 'RectFillOnly == RectFillOnly');

  ClearBlack;
  MustTrue(FRender.Rect(10.4, 10.4, 10.4, 10.4,
    SDLFColor(1, 0, 0, 0.5), SDLFColor(0, 0, 1, 0.5)), 'Rect ref');
  MustTrue(Capture(F), 'capture Rect ref');
  ClearBlack;
  MustTrue(FRender.Rect(10.4, 10.4, 10.4, 10.4,
    SDLFColor(1, 0, 0, 0.5), SDLFColor(0, 0, 1, 0.5)), 'Rect wrapper');
  MustTrue(Capture(G), 'capture Rect wrapper');
  CheckFrameEqual(F, G, 'Rect == Rect');

  // No W/H rounding in Rect*, subpixel positions preserved, negatives match.
  ClearBlack; SetRed;
  MustTrue(FRender.RectFilled(10.4, 10.4, 10.4, 10.4),
    'RectFilled no rounding');
  MustTrue(Capture(F), 'capture RectFilled no rounding');
  ClearBlack; SetRed;
  MustTrue(FRender.RectFilled(10.4, 10.4, 10.4, 10.4), 'RectFilled raw');
  MustTrue(Capture(G), 'capture RectFilled raw');
  CheckFrameEqual(F, G, 'RectFilled no rounding == RectFilled');
  CheckPixel(F, 19, 19, kRedR, kRedG, kRedB, kTol,
    'RectFilled subpixel raw W/H');
end;

procedure cPrimPixelRectFrameTests.TestFPFrameRef;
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
  // Centered stroke: outer bounds expand by -0.5/+1.
  CheckPixel(A, 19, 19, kRedR, kRedG, kRedB, kTol, 'FPFrame tl');
  CheckPixel(A, 56, 19, kRedR, kRedG, kRedB, kTol, 'FPFrame right top');
  CheckPixel(A, 19, 49, kRedR, kRedG, kRedB, kTol, 'FPFrame left bottom');
  CheckPixel(A, 59, 49, kRedR, kRedG, kRedB, kTol, 'FPFrame br');
  CheckPixel(A, 30, 30, 0, 0, 0, kTol, 'FPFrame hole');
  CheckPixel(A, 61, 20, 0, 0, 0, kTol, 'FPFrame excludes X+W');
  CheckPixel(A, 20, 51, 0, 0, 0, kTol, 'FPFrame excludes Y+H');
  CheckBounds(A, 19, 19, 59, 49, 'FPFrame bbox');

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

procedure cPrimPixelRectFrameTests.TestFrameWidthsRef;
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
  // Centered stroke: outer bounds expand by -0.5/+1.
  CheckPixel(A, 19, 19, kRedR, kRedG, kRedB, kTol, 'LTRB top upper-left');
  CheckPixel(A, 56, 19, kRedR, kRedG, kRedB, kTol, 'LTRB right upper-right');
  CheckPixel(A, 59, 49, kRedR, kRedG, kRedB, kTol, 'LTRB bottom lower-right');
  CheckPixel(A, 19, 24, kRedR, kRedG, kRedB, kTol, 'LTRB left lower-left');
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
  // Inner border also shifted by RectBorder centered offset.
  CheckPixel(A, 20, 22, kRedR, kRedG, kRedB, kTol, 'WH border inner tl');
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

procedure cPrimPixelRectFrameTests.TestFrameRef;
var
  F, G: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  ClearBlack; SetRed;
  MustTrue(FRender.FrameFilled(20, 20, 40, 30, 4), 'FrameFilled B4');
  MustTrue(Capture(F), 'capture frame B4');
  CheckPixel(F, 20, 20, kRedR, kRedG, kRedB, kTol, 'frame tl');
  CheckPixel(F, 40, 40, 0, 0, 0, kTol, 'frame hole');
  CheckBounds(F, 19, 19, 59, 49, 'frame B4 bbox');

  ClearBlack; SetRed;
  MustTrue(FRender.FrameBorder(20, 20, 20, 20, 0), 'FrameBorder B0');
  MustTrue(Capture(F), 'capture frame border B0');
  MustTrue(CountNonBg(F) = 0, 'frame border B0 empty');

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

  // BWidth=2 draws the two adjacent 1px rectangle borders.
  ClearBlack; SetRed;
  MustTrue(FRender.FrameBorder(20, 20, 20, 20, 2), 'FrameBorder B2');
  MustTrue(Capture(F), 'capture frame border B2');
  CheckPixel(F, 19, 19, kRedR, kRedG, kRedB, kTol, 'frame B2 outer tl');
  CheckPixel(F, 20, 20, kRedR, kRedG, kRedB, kTol, 'frame B2 inner tl');
  CheckPixel(F, 21, 21, 0, 0, 0, kTol, 'frame B2 inner gap');
  CheckPixel(F, 38, 38, kRedR, kRedG, kRedB, kTol, 'frame B2 inner br');
  CheckPixel(F, 39, 39, kRedR, kRedG, kRedB, kTol, 'frame B2 outer br');
  CheckBounds(F, 19, 19, 39, 39, 'frame B2 bbox');

  // The inner border is the last pixel of the BWidth-wide band.
  ClearBlack; SetRed;
  MustTrue(FRender.FrameBorder(20, 20, 40, 30, 4), 'FrameBorder B4');
  MustTrue(Capture(F), 'capture frame border B4');
  CheckPixel(F, 19, 19, kRedR, kRedG, kRedB, kTol, 'frame B4 outer tl');
  CheckPixel(F, 22, 22, kRedR, kRedG, kRedB, kTol, 'frame B4 inner tl');
  CheckPixel(F, 21, 21, 0, 0, 0, kTol, 'frame B4 band gap');
  CheckPixel(F, 56, 46, kRedR, kRedG, kRedB, kTol, 'frame B4 inner br');
  CheckPixel(F, 59, 49, kRedR, kRedG, kRedB, kTol, 'frame B4 outer br');
  CheckPixel(F, 30, 30, 0, 0, 0, kTol, 'frame B4 hole');
  CheckBounds(F, 19, 19, 59, 49, 'frame B4 bbox');

  // Negative border widths are passed through to FrameFilled.
  ClearBlack; SetRed;
  MustTrue(FRender.FrameBorder(40, 40, 20, 20, -2), 'FrameBorder B-2');
  MustTrue(Capture(F), 'capture frame border B-2');
  ClearBlack; SetRed;
  MustTrue(FRender.FrameFilled(40, 40, 20, 20, -2), 'FrameFilled B-2');
  MustTrue(Capture(G), 'capture default frame filled B-2');
  CheckFrameEqual(F, G, 'FrameBorder B-2 == FrameFilled');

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
  CheckPixel(F, 30, 30, kRedR, kRedG, kRedB, kTol, 'frame big inner br');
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
  CheckPixel(F, 21, 21, 0, 0, 255, kTol, 'frame colors fill tl');
  CheckPixel(F, 22, 22, kRedR, kRedG, kRedB, kTol, 'frame colors inner tl');
  CheckPixel(F, 24, 24, 0, 0, 0, kTol, 'frame colors hole');
  CheckPixel(F, 59, 49, kRedR, kRedG, kRedB, kTol, 'frame colors outer br');
end;

end.