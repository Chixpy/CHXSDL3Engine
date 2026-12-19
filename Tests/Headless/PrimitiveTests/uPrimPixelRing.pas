unit uPrimPixelRing;
{< cPrimPixelRingTests family tests for CHXSDL3 renderer primitives. }
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

interface

uses
  SysUtils, Classes, CTypes, Math, SDL3,
  uCHXSDL3TypeHelpers,
  ucCHXSDL3Renderer,
  ucCHXTestGroup, uPrimPixelBase;

type

  { cPrimPixelRingTests }

  cPrimPixelRingTests = class(cPrimPixelTestBase)
  published
    procedure TestRingC;
    procedure TestRingE;
    procedure TestRingColors;
    procedure TestSharedVertices;
  end;

implementation

procedure cPrimPixelRingTests.TestRingC;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  // Band between R=30 and R=20.
  ClearBlack; SetRed;
  MustTrue(FRender.RingCFilled(160, 120, 30, 10), 'RingCFilled');
  MustTrue(Capture(F), 'capture ring filled');
  CheckPixel(F, 160, 120, 0, 0, 0, kTol, 'ring hole center');
  CheckPixel(F, 160, 105, 0, 0, 0, kTol, 'ring hole top');
  CheckPixel(F, 160, 95, kRedR, kRedG, kRedB, kTol, 'ring band top');
  CheckPixel(F, 185, 120, kRedR, kRedG, kRedB, kTol, 'ring band right');
  CheckPixel(F, 135, 120, kRedR, kRedG, kRedB, kTol, 'ring band left');
  CheckPixel(F, 160, 145, kRedR, kRedG, kRedB, kTol, 'ring band bottom');
  CheckPixel(F, 160, 88, 0, 0, 0, kTol, 'ring outside top');
  CheckPixel(F, 192, 120, 0, 0, 0, kTol, 'ring outside right');

  // Border: both circumferences. The centered stroke is a polygon
  // approximation, so look around each cardinal point.
  ClearBlack; SetRed;
  MustTrue(FRender.RingCBorder(160, 120, 30, 10), 'RingCBorder');
  MustTrue(Capture(F), 'capture ring border');
  CheckAnyPixel(F, 128, 118, 132, 122, kRedR, kRedG, kRedB, kTol,
    'ring border outer left');
  CheckAnyPixel(F, 188, 118, 192, 122, kRedR, kRedG, kRedB, kTol,
    'ring border outer right');
  CheckAnyPixel(F, 158, 88, 162, 92, kRedR, kRedG, kRedB, kTol,
    'ring border outer top');
  CheckAnyPixel(F, 158, 148, 162, 152, kRedR, kRedG, kRedB, kTol,
    'ring border outer bottom');
  CheckAnyPixel(F, 138, 118, 142, 122, kRedR, kRedG, kRedB, kTol,
    'ring border inner left');
  CheckAnyPixel(F, 178, 118, 182, 122, kRedR, kRedG, kRedB, kTol,
    'ring border inner right');
  CheckAnyPixel(F, 158, 98, 162, 102, kRedR, kRedG, kRedB, kTol,
    'ring border inner top');
  CheckAnyPixel(F, 158, 138, 162, 142, kRedR, kRedG, kRedB, kTol,
    'ring border inner bottom');
  CheckPixel(F, 185, 120, 0, 0, 0, kTol, 'ring border middle empty');
  CheckPixel(F, 160, 120, 0, 0, 0, kTol, 'ring border center empty');

  // Fill-only.
  ClearBlack; SetRed;
  MustTrue(FRender.RingCBorder(160, 120, 30, 10), 'ring fill-only border');
  SetBlue;
  MustTrue(FRender.RingCFillOnly(160, 120, 30, 10), 'RingCFillOnly');
  MustTrue(Capture(F), 'capture ring fill-only');
  CheckPixel(F, 185, 120, kBlueR, kBlueG, kBlueB, kTol, 'ring fill-only band');
  CheckPixel(F, 160, 95, kBlueR, kBlueG, kBlueB, kTol, 'ring fill-only top');
  CheckPixel(F, 160, 120, 0, 0, 0, kTol, 'ring fill-only center');

  // Thickness >= radius fills the whole circle.
  ClearBlack; SetRed;
  MustTrue(FRender.RingCFilled(160, 120, 30, 40), 'RingCFilled full');
  MustTrue(Capture(F), 'capture ring full');
  CheckPixel(F, 160, 120, kRedR, kRedG, kRedB, kTol, 'ring full center');
  CheckPixel(F, 160, 105, kRedR, kRedG, kRedB, kTol, 'ring full inside');

  // Degenerate bands draw nothing.
  ClearBlack; SetBlue;
  MustTrue(FRender.RingCFilled(160, 120, 0, 10), 'RingCFilled R0');
  MustTrue(FRender.RingCFilled(160, 120, 30, 0), 'RingCFilled T0');
  MustTrue(Capture(F), 'capture ring degenerate');
  CheckFrameEmpty(F, 'ring degenerate');

  // A band of 1 px or less has no fill after reserving the borders.
  ClearBlack; SetBlue;
  MustTrue(FRender.RingCFillOnly(160, 120, 30, 0.5), 'RingCFillOnly thin');
  MustTrue(FRender.RingEFillOnly(160, 120, 40, 25, 0.5, 10),
    'RingEFillOnly thin');
  MustTrue(Capture(F), 'capture ring fill-only thin');
  CheckFrameEmpty(F, 'ring fill-only thin');

  // Translucent band: every pixel is covered once.
  ClearBlack;
  MustTrue(FRender.SetDrawColor(1, 0, 0, 0.5), 'ring alpha color');
  MustTrue(FRender.RingCFilled(160, 120, 30, 10), 'RingCFilled alpha');
  MustTrue(Capture(F), 'capture ring alpha');
  CheckPixel(F, 185, 120, 128, 0, 0, kAlphaTol, 'ring alpha right');
  CheckPixel(F, 160, 95, 128, 0, 0, kAlphaTol, 'ring alpha top');
  CheckPixel(F, 160, 120, 0, 0, 0, kTol, 'ring alpha hole');
end;

procedure cPrimPixelRingTests.TestRingE;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  // Outer (40,25), inner (30,15).
  ClearBlack; SetRed;
  MustTrue(FRender.RingEFilled(160, 120, 40, 25, 10, 10), 'RingEFilled');
  MustTrue(Capture(F), 'capture ellipse ring filled');
  CheckPixel(F, 160, 120, 0, 0, 0, kTol, 'ering hole center');
  CheckPixel(F, 180, 120, 0, 0, 0, kTol, 'ering hole right');
  CheckPixel(F, 160, 110, 0, 0, 0, kTol, 'ering hole top');
  CheckPixel(F, 195, 120, kRedR, kRedG, kRedB, kTol, 'ering band right');
  CheckPixel(F, 160, 100, kRedR, kRedG, kRedB, kTol, 'ering band top');
  CheckPixel(F, 202, 120, 0, 0, 0, kTol, 'ering outside right');
  CheckPixel(F, 160, 93, 0, 0, 0, kTol, 'ering outside top');

  // Different thickness per axis: inner (30,20).
  ClearBlack; SetRed;
  MustTrue(FRender.RingEFilled(160, 120, 40, 25, 10, 5), 'RingEFilled TXY');
  MustTrue(Capture(F), 'capture ellipse ring thick XY');
  CheckPixel(F, 160, 105, 0, 0, 0, kTol, 'ering XY hole top');
  CheckPixel(F, 160, 97, kRedR, kRedG, kRedB, kTol, 'ering XY band top');
  CheckPixel(F, 180, 120, 0, 0, 0, kTol, 'ering XY hole right');

  // Border.
  ClearBlack; SetRed;
  MustTrue(FRender.RingEBorder(160, 120, 40, 25, 10, 10), 'RingEBorder');
  MustTrue(Capture(F), 'capture ellipse ring border');
  CheckAnyPixel(F, 198, 118, 202, 122, kRedR, kRedG, kRedB, kTol,
    'ering border outer right');
  CheckAnyPixel(F, 158, 93, 162, 97, kRedR, kRedG, kRedB, kTol,
    'ering border outer top');
  CheckAnyPixel(F, 188, 118, 192, 122, kRedR, kRedG, kRedB, kTol,
    'ering border inner right');
  CheckAnyPixel(F, 158, 103, 162, 107, kRedR, kRedG, kRedB, kTol,
    'ering border inner top');
  CheckPixel(F, 195, 120, 0, 0, 0, kTol, 'ering border middle empty');

  // Fill-only.
  ClearBlack; SetRed;
  MustTrue(FRender.RingEBorder(160, 120, 40, 25, 10, 10),
    'ering fill-only border');
  SetBlue;
  MustTrue(FRender.RingEFillOnly(160, 120, 40, 25, 10, 10), 'RingEFillOnly');
  MustTrue(Capture(F), 'capture ellipse ring fill-only');
  CheckPixel(F, 195, 120, kBlueR, kBlueG, kBlueB, kTol, 'ering fill-only band');

  // Thickness >= radii fills the whole ellipse.
  ClearBlack; SetRed;
  MustTrue(FRender.RingEFilled(160, 120, 40, 25, 50, 50), 'RingEFilled full');
  MustTrue(Capture(F), 'capture ellipse ring full');
  CheckPixel(F, 160, 120, kRedR, kRedG, kRedB, kTol, 'ering full center');
end;

procedure cPrimPixelRingTests.TestRingColors;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  // Same border and fill color: only the filled path is used.
  ClearBlack;
  MustTrue(FRender.RingC(160, 120, 30, 10,
    SDLFColor(0, 1, 0, 1), SDLFColor(0, 1, 0, 1)), 'RingC same color');
  MustTrue(Capture(F), 'capture ring same color');
  CheckPixel(F, 185, 120, kGreenR, kGreenG, kGreenB, kTol,
    'ring same color band');
  CheckPixel(F, 160, 120, 0, 0, 0, kTol, 'ring same color hole');

  // Transparent fill: only the border.
  ClearBlack;
  MustTrue(FRender.RingC(160, 120, 30, 10,
    SDLFColor(1, 0, 0, 1), SDLFColor(0, 0, 1, 0)), 'RingC no fill');
  MustTrue(Capture(F), 'capture ring no fill');
  CheckAnyPixel(F, 128, 118, 132, 122, kRedR, kRedG, kRedB, kTol,
    'ring no fill outer');
  CheckAnyPixel(F, 138, 118, 142, 122, kRedR, kRedG, kRedB, kTol,
    'ring no fill inner');
  CheckPixel(F, 185, 120, 0, 0, 0, kTol, 'ring no fill band empty');

  // Transparent border: only the fill.
  ClearBlack;
  MustTrue(FRender.RingC(160, 120, 30, 10,
    SDLFColor(1, 0, 0, 0), SDLFColor(0, 0, 1, 1)), 'RingC no border');
  MustTrue(Capture(F), 'capture ring no border');
  CheckPixel(F, 185, 120, kBlueR, kBlueG, kBlueB, kTol, 'ring no border band');
  CheckPixel(F, 160, 120, 0, 0, 0, kTol, 'ring no border hole');

  // RingE dispatches colors the same way.
  ClearBlack;
  MustTrue(FRender.RingE(160, 120, 40, 25, 10, 10,
    SDLFColor(1, 0, 0, 1), SDLFColor(0, 0, 1, 1)), 'RingE colors');
  MustTrue(Capture(F), 'capture ellipse ring colors');
  CheckPixel(F, 195, 120, kBlueR, kBlueG, kBlueB, kTol, 'ering colors band');
  CheckAnyPixel(F, 198, 118, 202, 122, kRedR, kRedG, kRedB, kTol,
    'ering colors border');
end;

procedure cPrimPixelRingTests.TestSharedVertices;
var
  A, B: TFrame;
  P: TSDLFPointDynArray;
  Oct, Quad: CInt;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  // CircleVertices reports the octant density actually used.
  Oct := -1;
  FRender.CircleVertices(P, 160, 120, 30, Oct);
  MustTrue(Oct >= 0, 'circle vertices resolves octants');
  MustEqual(Int64(Length(P)), Int64((Oct + 1) * 8),
    'circle vertices length matches resolved octants');

  Oct := 3;
  FRender.CircleVertices(P, 160, 120, 30, Oct);
  MustEqual(Int64(Oct), 3, 'circle vertices keeps explicit octants');
  MustEqual(Int64(Length(P)), 32, 'circle vertices explicit length');

  // EllipseVertices reports the quadrant density actually used.
  Quad := -1;
  FRender.EllipseVertices(P, 160, 120, 40, 25, Quad);
  MustTrue(Quad >= 0, 'ellipse vertices resolves quadrants');
  MustEqual(Int64(Length(P)), Int64((Quad + 1) * 4),
    'ellipse vertices length matches resolved quadrants');

  Quad := 2;
  FRender.EllipseVertices(P, 160, 120, 40, 25, Quad);
  MustEqual(Int64(Quad), 2, 'ellipse vertices keeps explicit quadrants');
  MustEqual(Int64(Length(P)), 12, 'ellipse vertices explicit length');

  // Ring borders share the outer density with the inner outline.
  ClearBlack; SetRed;
  MustTrue(FRender.RingCBorder(160, 120, 30, 10), 'ring border shared');
  MustTrue(Capture(A), 'capture ring border shared');

  Oct := -1;
  FRender.CircleVertices(P, 160, 120, 30, Oct);
  ClearBlack; SetRed;
  MustTrue(FRender.CircleBorder(160, 120, 30, Oct), 'circle border outer');
  MustTrue(FRender.CircleBorder(160, 120, 20, Oct), 'circle border inner');
  MustTrue(Capture(B), 'capture circle borders shared');
  CheckFrameEqual(A, B, 'ring border shares outer density');
end;

end.
