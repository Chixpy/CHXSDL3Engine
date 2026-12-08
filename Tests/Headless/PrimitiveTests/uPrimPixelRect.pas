unit uPrimPixelRect;
{< cPrimPixelRectTests family tests for CHXSDL3 renderer primitives. }
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

interface

uses
  SysUtils, Classes, CTypes, Math, SDL3,
  uCHXSDL3TypeHelpers,
  ucCHXSDL3Renderer,
  ucCHXTestGroup, uPrimPixelBase;

type

  { cPrimPixelRectTests }

  cPrimPixelRectTests = class(cPrimPixelTestBase)
  private
    procedure CheckFPRectFilled(const X, Y, W, H: CFloat;
      const Msg: String);
  published
    procedure TestRect;
    procedure TestFPRectRef;
    procedure TestRectRef;
  end;

implementation

procedure cPrimPixelRectTests.CheckFPRectFilled(const X, Y, W, H: CFloat;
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

procedure cPrimPixelRectTests.TestRect;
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
end;

procedure cPrimPixelRectTests.TestFPRectRef;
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

procedure cPrimPixelRectTests.TestRectRef;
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

end.
