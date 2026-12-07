unit uPrimPixelLine;
{< cPrimPixelLineTests family tests for CHXSDL3 renderer primitives. }
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

interface

uses
  SysUtils, Classes, CTypes, Math, SDL3,
  uCHXSDL3TypeHelpers,
  ucCHXSDL3Renderer,
  ucCHXTestGroup, uPrimPixelBase;

type

  { cPrimPixelLineTests }

  cPrimPixelLineTests = class(cPrimPixelTestBase)
  private
    procedure CheckFPLineSP(const X1, Y1, X2, Y2: CFloat;
      const Msg: String);
  published
    procedure TestPointAndLine;
    procedure TestFPMirrorRef;
    procedure TestFPLineRef;
    procedure TestFPLineDDARef;
    procedure TestFPLinesRef;
  end;

implementation

procedure cPrimPixelLineTests.CheckFPLineSP(const X1, Y1, X2, Y2: CFloat;
  const Msg: String);
var
  A, B: TFrame;
begin
  ClearBlack; SetRed;
  MustTrue(FRender.FPLine(X1, Y1, X2, Y2), Msg + ': FPLine');
  MustTrue(Capture(A), Msg + ': capture FPLine');
  ClearBlack; SetRed;
  MustTrue(FRender.FPLine(X1, Y1, X2, Y2), Msg + ': FPLine');
  MustTrue(Capture(B), Msg + ': capture FPLine');
  CheckFrameEqual(A, B, Msg + ': FPLine vs FPLine');
end;

procedure cPrimPixelLineTests.TestPointAndLine;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  ClearBlack; SetRed;
  MustTrue(FRender.Point(10, 10), 'Point');
  MustTrue(Capture(F), 'capture point');
  // Centered-stroke: Point(10,10) -> raw (9.5,9.5), renders at pixel (9,9).
  CheckPixel(F, 9, 9, kRedR, kRedG, kRedB, kTol, 'point');
  CheckPixel(F, 8, 9, 0, 0, 0, kTol, 'point left empty');
  CheckPixel(F, 10, 9, 0, 0, 0, kTol, 'point right empty');
  CheckBounds(F, 9, 9, 9, 9, 'point bbox');

  ClearBlack; SetRed;
  MustTrue(FRender.FPPoint(20, 20), 'FPPoint');
  MustTrue(Capture(F), 'capture FP point');
  CheckPixel(F, 20, 20, kRedR, kRedG, kRedB, kTol, 'FP point');

  ClearBlack; SetRed;
  MustTrue(FRender.FPLine(20, 40, 60, 40), 'FPLine horizontal');
  MustTrue(Capture(F), 'capture horizontal line');
  CheckPixel(F, 20, 40, kRedR, kRedG, kRedB, kTol, 'horizontal start');
  CheckPixel(F, 40, 40, kRedR, kRedG, kRedB, kTol, 'horizontal middle');
  CheckPixel(F, 60, 40, kRedR, kRedG, kRedB, kTol, 'horizontal end');
  CheckPixel(F, 20, 39, 0, 0, 0, kTol, 'horizontal above empty');
  CheckPixel(F, 20, 41, 0, 0, 0, kTol, 'horizontal below empty');
  CheckBounds(F, 20, 40, 60, 40, 'horizontal line bbox');

  ClearBlack; SetRed;
  MustTrue(FRender.FPLine(80, 20, 80, 60), 'FPLine vertical');
  MustTrue(Capture(F), 'capture vertical line');
  CheckPixel(F, 80, 20, kRedR, kRedG, kRedB, kTol, 'vertical start');
  CheckPixel(F, 80, 40, kRedR, kRedG, kRedB, kTol, 'vertical middle');
  CheckPixel(F, 80, 60, kRedR, kRedG, kRedB, kTol, 'vertical end');
  CheckPixel(F, 79, 40, 0, 0, 0, kTol, 'vertical left empty');
  CheckPixel(F, 81, 40, 0, 0, 0, kTol, 'vertical right empty');
  CheckBounds(F, 80, 20, 80, 60, 'vertical line bbox');

  ClearBlack; SetRed;
  MustTrue(FRender.FPLine(10, 80, 50, 120), 'FPLine diagonal');
  MustTrue(Capture(F), 'capture diagonal line');
  CheckPixel(F, 10, 80, kRedR, kRedG, kRedB, kTol, 'diagonal start');
  CheckPixel(F, 50, 120, kRedR, kRedG, kRedB, kTol, 'diagonal end');
  CheckPixel(F, 9, 80, 0, 0, 0, kTol, 'diagonal start left empty');
  CheckPixel(F, 51, 120, 0, 0, 0, kTol, 'diagonal end right empty');
end;

procedure cPrimPixelLineTests.TestFPMirrorRef;
var
  A, B: TFrame;
  Xr, Yr, X1r, Y1r, X2r, Y2r, OXr, OYr: CFloat;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  // Integer inputs: FP mirrors match their SP counterparts.
  ClearBlack; SetRed;
  MustTrue(FRender.FPPointMirrorH(10, 20, 100), 'FPPointMirrorH int');
  MustTrue(Capture(A), 'capture FPPointMirrorH int');
  ClearBlack; SetRed;
  MustTrue(FRender.PointMirrorH(10, 20, 100), 'PointMirrorH int');
  MustTrue(Capture(B), 'capture PointMirrorH int');
  CheckFrameEqual(A, B, 'FPPointMirrorH int == SP');

  ClearBlack; SetRed;
  MustTrue(FRender.FPPointMirrorV(10, 20, 100), 'FPPointMirrorV int');
  MustTrue(Capture(A), 'capture FPPointMirrorV int');
  ClearBlack; SetRed;
  MustTrue(FRender.PointMirrorV(10, 20, 100), 'PointMirrorV int');
  MustTrue(Capture(B), 'capture PointMirrorV int');
  CheckFrameEqual(A, B, 'FPPointMirrorV int == SP');

  ClearBlack; SetRed;
  MustTrue(FRender.FPPointMirrorHFilled(10, 20, 100),
    'FPPointMirrorHFilled int');
  MustTrue(Capture(A), 'capture FPPointMirrorHFilled int');
  ClearBlack; SetRed;
  MustTrue(FRender.PointMirrorHFilled(10, 20, 100),
    'PointMirrorHFilled int');
  MustTrue(Capture(B), 'capture PointMirrorHFilled int');
  CheckFrameEqual(A, B, 'FPPointMirrorHFilled int == SP');

  ClearBlack; SetRed;
  MustTrue(FRender.FPPointMirrorVFilled(10, 20, 100),
    'FPPointMirrorVFilled int');
  MustTrue(Capture(A), 'capture FPPointMirrorVFilled int');
  ClearBlack; SetRed;
  MustTrue(FRender.PointMirrorVFilled(10, 20, 100),
    'PointMirrorVFilled int');
  MustTrue(Capture(B), 'capture PointMirrorVFilled int');
  CheckFrameEqual(A, B, 'FPPointMirrorVFilled int == SP');

  ClearBlack; SetRed;
  MustTrue(FRender.FPPointMirrorHV(10, 20, 100, 80), 'FPPointMirrorHV int');
  MustTrue(Capture(A), 'capture FPPointMirrorHV int');
  ClearBlack; SetRed;
  MustTrue(FRender.PointMirrorHV(10, 20, 100, 80), 'PointMirrorHV int');
  MustTrue(Capture(B), 'capture PointMirrorHV int');
  CheckFrameEqual(A, B, 'FPPointMirrorHV int == SP');

  ClearBlack; SetRed;
  MustTrue(FRender.FPPointMirrorHVFilled(10, 20, True, True, 100, 80),
    'FPPointMirrorHVFilled int');
  MustTrue(Capture(A), 'capture FPPointMirrorHVFilled int');
  ClearBlack; SetRed;
  MustTrue(FRender.PointMirrorHVFilled(10, 20, True, True, 100, 80),
    'PointMirrorHVFilled int');
  MustTrue(Capture(B), 'capture PointMirrorHVFilled int');
  CheckFrameEqual(A, B, 'FPPointMirrorHVFilled int == SP');

  // Fractional inputs are rounded before delegating to SP.
  Xr := RoundFloat(10.4); Yr := RoundFloat(20.6);
  OXr := RoundFloat(100.4); OYr := RoundFloat(80.6);

  ClearBlack; SetRed;
  MustTrue(FRender.FPPointMirrorH(10.4, 20.6, 100.4),
    'FPPointMirrorH fractional');
  MustTrue(Capture(A), 'capture FPPointMirrorH fractional');
  ClearBlack; SetRed;
  MustTrue(FRender.PointMirrorH(Xr, Yr, OXr),
    'PointMirrorH rounded');
  MustTrue(Capture(B), 'capture PointMirrorH rounded');
  CheckFrameEqual(A, B, 'FPPointMirrorH fractional rounding');

  ClearBlack; SetRed;
  MustTrue(FRender.FPPointMirrorV(10.4, 20.6, 100.4),
    'FPPointMirrorV fractional');
  MustTrue(Capture(A), 'capture FPPointMirrorV fractional');
  ClearBlack; SetRed;
  MustTrue(FRender.PointMirrorV(Xr, Yr, OXr),
    'PointMirrorV rounded');
  MustTrue(Capture(B), 'capture PointMirrorV rounded');
  CheckFrameEqual(A, B, 'FPPointMirrorV fractional rounding');

  ClearBlack; SetRed;
  MustTrue(FRender.FPPointMirrorHV(10.4, 20.6, 100.4, 80.6),
    'FPPointMirrorHV fractional');
  MustTrue(Capture(A), 'capture FPPointMirrorHV fractional');
  ClearBlack; SetRed;
  MustTrue(FRender.PointMirrorHV(Xr, Yr, OXr, OYr),
    'PointMirrorHV rounded');
  MustTrue(Capture(B), 'capture PointMirrorHV rounded');
  CheckFrameEqual(A, B, 'FPPointMirrorHV fractional rounding');

  ClearBlack; SetRed;
  MustTrue(FRender.FPPointMirrorHVFilled(10.4, 20.6, True, True, 100.4, 80.6),
    'FPPointMirrorHVFilled fractional');
  MustTrue(Capture(A), 'capture FPPointMirrorHVFilled fractional');
  ClearBlack; SetRed;
  MustTrue(FRender.PointMirrorHVFilled(Xr, Yr, True, True, OXr, OYr),
    'PointMirrorHVFilled rounded');
  MustTrue(Capture(B), 'capture PointMirrorHVFilled rounded');
  CheckFrameEqual(A, B, 'FPPointMirrorHVFilled fractional rounding');

  // Line mirrors: integer and fractional FP/SP equivalence.
  ClearBlack; SetRed;
  MustTrue(FRender.FPLineMirrorH(5, 5, 10, 10, 100), 'FPLineMirrorH int');
  MustTrue(Capture(A), 'capture FPLineMirrorH int');
  ClearBlack; SetRed;
  MustTrue(FRender.FPLineMirrorH(5, 5, 10, 10, 100), 'FPLineMirrorH int');
  MustTrue(Capture(B), 'capture FPLineMirrorH int');
  CheckFrameEqual(A, B, 'FPLineMirrorH int == SP');

  ClearBlack; SetRed;
  MustTrue(FRender.FPLineMirrorV(5, 5, 10, 10, 100), 'FPLineMirrorV int');
  MustTrue(Capture(A), 'capture FPLineMirrorV int');
  ClearBlack; SetRed;
  MustTrue(FRender.FPLineMirrorV(5, 5, 10, 10, 100), 'FPLineMirrorV int');
  MustTrue(Capture(B), 'capture FPLineMirrorV int');
  CheckFrameEqual(A, B, 'FPLineMirrorV int == SP');

  ClearBlack; SetRed;
  MustTrue(FRender.FPLineMirrorHV(5, 5, 10, 10, 100, 100),
    'FPLineMirrorHV int');
  MustTrue(Capture(A), 'capture FPLineMirrorHV int');
  ClearBlack; SetRed;
  MustTrue(FRender.FPLineMirrorHV(5, 5, 10, 10, 100, 100),
    'FPLineMirrorHV int');
  MustTrue(Capture(B), 'capture FPLineMirrorHV int');
  CheckFrameEqual(A, B, 'FPLineMirrorHV int == SP');

  X1r := RoundFloat(5.4); Y1r := RoundFloat(5.6);
  X2r := RoundFloat(10.4); Y2r := RoundFloat(10.6);
  OYr := RoundFloat(100.6);

  ClearBlack; SetRed;
  MustTrue(FRender.FPLineMirrorH(5.4, 5.6, 10.4, 10.6, 100.4),
    'FPLineMirrorH fractional');
  MustTrue(Capture(A), 'capture FPLineMirrorH fractional');
  ClearBlack; SetRed;
  MustTrue(FRender.FPLineMirrorH(X1r, Y1r, X2r, Y2r, OXr),
    'FPLineMirrorH rounded');
  MustTrue(Capture(B), 'capture FPLineMirrorH rounded');
  CheckFrameEqual(A, B, 'FPLineMirrorH fractional rounding');

  ClearBlack; SetRed;
  MustTrue(FRender.FPLineMirrorV(5.4, 5.6, 10.4, 10.6, 100.4),
    'FPLineMirrorV fractional');
  MustTrue(Capture(A), 'capture FPLineMirrorV fractional');
  ClearBlack; SetRed;
  MustTrue(FRender.FPLineMirrorV(X1r, Y1r, X2r, Y2r, OXr),
    'FPLineMirrorV rounded');
  MustTrue(Capture(B), 'capture FPLineMirrorV rounded');
  CheckFrameEqual(A, B, 'FPLineMirrorV fractional rounding');

  ClearBlack; SetRed;
  MustTrue(FRender.FPLineMirrorHV(5.4, 5.6, 10.4, 10.6, 100.4, 100.6),
    'FPLineMirrorHV fractional');
  MustTrue(Capture(A), 'capture FPLineMirrorHV fractional');
  ClearBlack; SetRed;
  MustTrue(FRender.FPLineMirrorHV(X1r, Y1r, X2r, Y2r, OXr, OYr),
    'FPLineMirrorHV rounded');
  MustTrue(Capture(B), 'capture FPLineMirrorHV rounded');
  CheckFrameEqual(A, B, 'FPLineMirrorHV fractional rounding');

  // Known pixels for the new point/line mirror variants.
  ClearBlack; SetRed;
  MustTrue(FRender.FPPointMirrorV(10, 5, 100), 'FPPointMirrorV pixels');
  MustTrue(Capture(A), 'capture FPPointMirrorV pixels');
  CheckPixel(A, 10, 95, kRedR, kRedG, kRedB, kTol, 'FPPointMirrorV top');
  CheckPixel(A, 10, 105, kRedR, kRedG, kRedB, kTol, 'FPPointMirrorV bottom');
  CheckPixel(A, 5, 95, 0, 0, 0, kTol, 'FPPointMirrorV wrong X empty');

  ClearBlack; SetRed;
  MustTrue(FRender.FPPointMirrorHV(5, 7, 100, 100),
    'FPPointMirrorHV pixels');
  MustTrue(Capture(A), 'capture FPPointMirrorHV pixels');
  CheckPixel(A, 95, 93, kRedR, kRedG, kRedB, kTol, 'FPPointMirrorHV tl');
  CheckPixel(A, 105, 93, kRedR, kRedG, kRedB, kTol, 'FPPointMirrorHV tr');
  CheckPixel(A, 95, 107, kRedR, kRedG, kRedB, kTol, 'FPPointMirrorHV bl');
  CheckPixel(A, 105, 107, kRedR, kRedG, kRedB, kTol, 'FPPointMirrorHV br');

  ClearBlack; SetRed;
  MustTrue(FRender.FPLineMirrorHV(5, 5, 10, 10, 100, 100),
    'FPLineMirrorHV pixels');
  MustTrue(Capture(A), 'capture FPLineMirrorHV pixels');
  CheckPixel(A, 95, 95, kRedR, kRedG, kRedB, kTol, 'FPLineMirrorHV tl');
  CheckPixel(A, 105, 95, kRedR, kRedG, kRedB, kTol, 'FPLineMirrorHV tr');
  CheckPixel(A, 95, 105, kRedR, kRedG, kRedB, kTol, 'FPLineMirrorHV bl');
  CheckPixel(A, 105, 105, kRedR, kRedG, kRedB, kTol, 'FPLineMirrorHV br');
end;

procedure cPrimPixelLineTests.TestFPLineRef;
var
  A, B: TFrame;
  P1, P2: TSDL_FPoint;
  Seg: TCHXSDLFSegment;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  // FPLine with integer coordinates matches FPLine pixel for pixel.
  CheckFPLineSP(20, 40, 60, 40, 'horizontal');
  CheckFPLineSP(80, 20, 80, 60, 'vertical');
  CheckFPLineSP(10, 10, 20, 20, 'diag45');
  CheckFPLineSP(10, 30, 30, 35, 'shallow');
  CheckFPLineSP(40, 10, 45, 30, 'steep');
  CheckFPLineSP(20, 20, 10, 10, 'reverse');
  CheckFPLineSP(50, 50, 50, 50, 'point');
  CheckFPLineSP(-10, -10, 10, 10, 'negative coords');
  CheckFPLineSP(-5, 50, 5, 50, 'clipping');

  // Full Pixel means finite coordinates are rounded before FPLine.
  ClearBlack; SetRed;
  MustTrue(FRender.FPLine(10.4, 70.4, 20.4, 70.4),
    'FPLine fractional');
  MustTrue(Capture(A), 'capture FPLine fractional');
  ClearBlack; SetRed;
  MustTrue(FRender.FPLine(10, 70, 20, 70), 'FPLine rounded reference');
  MustTrue(Capture(B), 'capture rounded reference');
  CheckFrameEqual(A, B, 'FPLine fractional rounding');

  ClearBlack; SetRed;
  MustTrue(FRender.FPLine(50, 50, 50.49, 50.49), 'FPLine len<1');
  MustTrue(Capture(A), 'capture FPLine len<1');
  CheckPixel(A, 50, 50, kRedR, kRedG, kRedB, kTol, 'FPLine len<1 point');
  MustTrue(CountNonBg(A) = 1, 'FPLine len<1 count');

  // Subpixel offsets are rounded, not preserved as FPLine would.
  ClearBlack; SetRed;
  MustTrue(FRender.FPLine(10.5, 70.5, 20.5, 70.5), 'FPLine subpixel');
  MustTrue(Capture(A), 'capture FPLine subpixel');
  ClearBlack; SetRed;
  MustTrue(FRender.FPLine(10, 70, 20, 70), 'FPLine integer reference');
  MustTrue(Capture(B), 'capture integer reference');
  CheckFrameEqual(A, B, 'FPLine subpixel rounding');

  // All three public overloads draw the same Full Pixel line.
  ClearBlack; SetRed;
  MustTrue(FRender.FPLine(20.4, 40.4, 60.4, 40.4), 'FPLine coordinates');
  MustTrue(Capture(A), 'capture FPLine coordinates');
  P1.X := 20; P1.Y := 40;
  P2.X := 60; P2.Y := 40;
  ClearBlack; SetRed;
  MustTrue(FRender.FPLine(P1, P2), 'FPLine points');
  MustTrue(Capture(B), 'capture FPLine points');
  CheckFrameEqual(A, B, 'FPLine point overload');
  Seg := SDLFSegment(20, 40, 60, 40);
  ClearBlack; SetRed;
  MustTrue(FRender.FPLine(Seg), 'FPLine segment');
  MustTrue(Capture(B), 'capture FPLine segment');
  CheckFrameEqual(A, B, 'FPLine segment overload');

  // No pixel receives alpha twice on a line.
  ClearBlack;
  MustTrue(FRender.SetDrawColor(1, 0, 0, 0.5), 'set FPLine alpha');
  MustTrue(FRender.FPLine(10, 10, 20, 20), 'FPLine alpha');
  MustTrue(Capture(A), 'capture FPLine alpha');
  CheckPixel(A, 15, 15, 128, 0, 0, kAlphaTol, 'FPLine no double alpha');

  MustFalse(FRender.FPLine(0, 0, MaxRasterIterations + 1, 0),
    'FPLine length > MaxRasterIterations');
  MustTrue(FRender.FPLine(MaxSingle, MaxSingle, MaxSingle, MaxSingle),
    'FPLine huge invisible point');
  MustFalse(FRender.FPLine(MaxSingle, MaxSingle, -MaxSingle, -MaxSingle),
    'FPLine huge line length');
end;

procedure cPrimPixelLineTests.TestFPLineDDARef;
var
  F: TFrame;
  N: Integer;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  ClearBlack; SetRed;
  MustTrue(FRender.FPLine(20, 40, 60, 40), 'FPLine horizontal');
  MustTrue(Capture(F), 'capture horizontal');
  CheckPixel(F, 20, 40, kRedR, kRedG, kRedB, kTol, 'h start');
  CheckPixel(F, 40, 40, kRedR, kRedG, kRedB, kTol, 'h middle');
  CheckPixel(F, 60, 40, kRedR, kRedG, kRedB, kTol, 'h end');
  CheckPixel(F, 19, 40, 0, 0, 0, kTol, 'h before');
  CheckPixel(F, 61, 40, 0, 0, 0, kTol, 'h after');
  CheckPixel(F, 40, 39, 0, 0, 0, kTol, 'h above');
  CheckPixel(F, 40, 41, 0, 0, 0, kTol, 'h below');

  ClearBlack; SetRed;
  MustTrue(FRender.FPLine(80, 20, 80, 60), 'FPLine vertical');
  MustTrue(Capture(F), 'capture vertical');
  CheckPixel(F, 80, 20, kRedR, kRedG, kRedB, kTol, 'v start');
  CheckPixel(F, 80, 40, kRedR, kRedG, kRedB, kTol, 'v middle');
  CheckPixel(F, 80, 60, kRedR, kRedG, kRedB, kTol, 'v end');
  CheckPixel(F, 80, 19, 0, 0, 0, kTol, 'v before');
  CheckPixel(F, 80, 61, 0, 0, 0, kTol, 'v after');
  CheckPixel(F, 79, 40, 0, 0, 0, kTol, 'v left');
  CheckPixel(F, 81, 40, 0, 0, 0, kTol, 'v right');

  ClearBlack; SetRed;
  MustTrue(FRender.FPLine(10, 10, 20, 20), 'FPLine diag45');
  MustTrue(Capture(F), 'capture diag45');
  CheckPixel(F, 10, 10, kRedR, kRedG, kRedB, kTol, 'd45 start');
  CheckPixel(F, 15, 15, kRedR, kRedG, kRedB, kTol, 'd45 middle');
  CheckPixel(F, 20, 20, kRedR, kRedG, kRedB, kTol, 'd45 end');
  N := CountNonBg(F);
  MustTrue(N = 11, Format('d45: expected 11 pixels, got %d', [N]));
  CheckBounds(F, 10, 10, 20, 20, 'd45 bbox');

  ClearBlack; SetRed;
  MustTrue(FRender.FPLine(10, 30, 30, 35), 'FPLine shallow');
  MustTrue(Capture(F), 'capture shallow');
  CheckPixel(F, 10, 30, kRedR, kRedG, kRedB, kTol, 'shallow start');
  CheckPixel(F, 30, 35, kRedR, kRedG, kRedB, kTol, 'shallow end');
  N := CountNonBg(F);
  MustTrue(N = 21, Format('shallow: expected 21 pixels, got %d', [N]));
  CheckBounds(F, 10, 30, 30, 35, 'shallow bbox');

  ClearBlack; SetRed;
  MustTrue(FRender.FPLine(40, 10, 45, 30), 'FPLine steep');
  MustTrue(Capture(F), 'capture steep');
  CheckPixel(F, 40, 10, kRedR, kRedG, kRedB, kTol, 'steep start');
  CheckPixel(F, 45, 30, kRedR, kRedG, kRedB, kTol, 'steep end');
  N := CountNonBg(F);
  MustTrue(N = 21, Format('steep: expected 21 pixels, got %d', [N]));
  CheckBounds(F, 40, 10, 45, 30, 'steep bbox');

  ClearBlack; SetRed;
  MustTrue(FRender.FPLine(20, 20, 10, 10), 'FPLine negative');
  MustTrue(Capture(F), 'capture negative');
  CheckPixel(F, 20, 20, kRedR, kRedG, kRedB, kTol, 'neg start');
  CheckPixel(F, 10, 10, kRedR, kRedG, kRedB, kTol, 'neg end');
  N := CountNonBg(F);
  MustTrue(N = 11, Format('neg: expected 11 pixels, got %d', [N]));

  ClearBlack; SetRed;
  MustTrue(FRender.FPLine(50, 50, 50.5, 50.5), 'FPLine len<1');
  MustTrue(Capture(F), 'capture len<1');
  CheckPixel(F, 50, 50, kRedR, kRedG, kRedB, kTol, 'len<1 point');
  N := CountNonBg(F);
  MustTrue(N = 1, Format('len<1: expected 1 pixel, got %d', [N]));

  ClearBlack; SetRed;
  MustTrue(FRender.FPLine(10.5, 70.5, 20.5, 70.5), 'FPLine frac horiz');
  MustTrue(Capture(F), 'capture frac horiz');
  CheckPixel(F, 10, 70, kRedR, kRedG, kRedB, kTol, 'frac h start');
  CheckPixel(F, 20, 70, kRedR, kRedG, kRedB, kTol, 'frac h end');
  CheckBoundsTol(F, 10, 70, 21, 70, 1, 'frac h bbox');

  // Length 1: two pixels.
  ClearBlack; SetRed;
  MustTrue(FRender.FPLine(100, 100, 101, 100), 'FPLine len1');
  MustTrue(Capture(F), 'capture len1');
  CheckPixel(F, 100, 100, kRedR, kRedG, kRedB, kTol, 'len1 start');
  CheckPixel(F, 101, 100, kRedR, kRedG, kRedB, kTol, 'len1 end');
  MustTrue(CountNonBg(F) = 2, 'len1 count');

  // Negative coordinates.
  ClearBlack; SetRed;
  MustTrue(FRender.FPLine(-10, -10, 10, 10), 'FPLine neg coords');
  MustTrue(Capture(F), 'capture neg coords');
  CheckPixel(F, 0, 0, kRedR, kRedG, kRedB, kTol, 'neg coords origin');
  CheckPixel(F, 10, 10, kRedR, kRedG, kRedB, kTol, 'neg coords end');

  // Clipping: partially offscreen.
  ClearBlack; SetRed;
  MustTrue(FRender.FPLine(-5, 50, 5, 50), 'FPLine clip');
  MustTrue(Capture(F), 'capture clip');
  CheckPixel(F, 0, 50, kRedR, kRedG, kRedB, kTol, 'clip left edge');
  CheckPixel(F, 5, 50, kRedR, kRedG, kRedB, kTol, 'clip end');
  CheckPixel(F, 6, 50, 0, 0, 0, kTol, 'clip after end');
end;

procedure cPrimPixelLineTests.TestFPLinesRef;
var
  F: TFrame;
  PArr: array of TSDL_FPoint;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  SetLength(PArr, 3);
  PArr[0].Init(10, 10);
  PArr[1].Init(20, 10);
  PArr[2].Init(20, 20);

  ClearBlack;
  MustTrue(FRender.SetDrawColor(1, 0, 0, 0.5), 'set alpha');
  MustTrue(FRender.FPLines(PArr), 'FPLines alpha');
  MustTrue(Capture(F), 'capture splines alpha');
  CheckPixel(F, 20, 10, 128, 0, 0, kAlphaTol, 'shared vertex once');

  SetLength(PArr, 2);
  PArr[0].Init(30, 30);
  PArr[1].Init(40, 40);
  ClearBlack; SetRed;
  MustTrue(FRender.FPLines(PArr), 'FPLines diag');
  MustTrue(Capture(F), 'capture splines diag');
  CheckPixel(F, 30, 30, kRedR, kRedG, kRedB, kTol, 'splines diag start');
  CheckPixel(F, 35, 35, kRedR, kRedG, kRedB, kTol, 'splines diag mid');
  CheckPixel(F, 40, 40, kRedR, kRedG, kRedB, kTol, 'splines diag end');
  MustTrue(CountNonBg(F) = 11, 'splines diag count');

  ClearBlack; SetRed;
  MustTrue(FRender.FPLineMirrorH(5, 0, 10, 5, 100), 'FPLineMirrorH');
  MustTrue(Capture(F), 'capture mirrorH');
  CheckPixel(F, 95, 0, kRedR, kRedG, kRedB, kTol, 'mirrorH left start');
  CheckPixel(F, 105, 0, kRedR, kRedG, kRedB, kTol, 'mirrorH right start');

  ClearBlack; SetRed;
  MustTrue(FRender.FPLineMirrorV(0, 5, 5, 10, 100), 'FPLineMirrorV');
  MustTrue(Capture(F), 'capture mirrorV');
  CheckPixel(F, 0, 95, kRedR, kRedG, kRedB, kTol, 'mirrorV top start');
  CheckPixel(F, 0, 105, kRedR, kRedG, kRedB, kTol, 'mirrorV bottom start');

  ClearBlack; SetRed;
  MustTrue(FRender.FPLineMirrorHV(5, 5, 10, 10, 100, 100), 'FPLineMirrorHV');
  MustTrue(Capture(F), 'capture mirrorHV');
  CheckPixel(F, 95, 95, kRedR, kRedG, kRedB, kTol, 'mirrorHV tl start');
  CheckPixel(F, 105, 95, kRedR, kRedG, kRedB, kTol, 'mirrorHV tr start');
  CheckPixel(F, 95, 105, kRedR, kRedG, kRedB, kTol, 'mirrorHV bl start');
  CheckPixel(F, 105, 105, kRedR, kRedG, kRedB, kTol, 'mirrorHV br start');
end;

end.