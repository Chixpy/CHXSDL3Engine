program TestPrimitivesPixels;
{<
  Non-interactive pixel tests for cCHXSDL3Renderer primitives, using CHXTests.

  A 320x240 software renderer with logical presentation disabled is used, so
  the expected pixels are deterministic. The suite focuses on the SP/FP
  ellipse families and checks minimal known pixels for the other primitives.

  Run with:

    SDL_VIDEODRIVER=dummy ./bin/TestPrimitivesPixels

  (C) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

uses
  SysUtils, Classes, CTypes, Math, SDL3,
  uCHXSDL3TypeHelpers,
  ucCHXSDL3Renderer,
  ucCHXTestGroup, ucCHXTWConsole, ucCHXTWJSON, uCHXTestJSON;

const
  kWidth = 320;
  kHeight = 240;
  kTol = 2; // Color tolerance for opaque drawing.
  kAlphaTol = 12; // Color tolerance for alpha blending.

  kRedR = 255;
  kRedG = 0;
  kRedB = 0;
  kGreenR = 0;
  kGreenG = 255;
  kGreenB = 0;
  kBlueR = 0;
  kBlueG = 0;
  kBlueB = 255;

type
  TPixel = record
    R, G, B, A: Byte;
  end;

  TFrame = array of TPixel;

  { cPrimitivesPixelsTests }

  cPrimitivesPixelsTests = class(cCHXTestGroup)
  private
    FWindow: PSDL_Window;
    FRender: cCHXSDL3Renderer;

    procedure ClearBlack;
    procedure SetRed;
    procedure SetGreen;
    procedure SetBlue;

    function Capture(out Frame: TFrame): Boolean;
    function ReadPixel(const Frame: TFrame; const X, Y: Integer;
      out R, G, B, A: Byte): Boolean;
    procedure CheckPixel(const Frame: TFrame; const X, Y: Integer;
      const ExpR, ExpG, ExpB, Tol: Integer; const Msg: String);
    procedure CheckAnyPixel(const Frame: TFrame;
      const X0, Y0, X1, Y1: Integer;
      const ExpR, ExpG, ExpB, Tol: Integer; const Msg: String);
    function CountNonBg(const Frame: TFrame): Integer;
    function BoundingBox(const Frame: TFrame;
      out MinX, MinY, MaxX, MaxY: Integer): Boolean;
    procedure CheckBounds(const Frame: TFrame;
      const MinX, MinY, MaxX, MaxY: Integer; const Msg: String);
    procedure CheckBoundsTol(const Frame: TFrame;
      const MinX, MinY, MaxX, MaxY, Tol: Integer; const Msg: String);
    function CompareFrames(const A, B: TFrame; out Diff: Integer): Boolean;
    procedure CheckFrameEqual(const A, B: TFrame; const Msg: String);
    procedure CheckFrameEmpty(const Frame: TFrame; const Msg: String);
    function MirrorFrameH(const Src: TFrame; const Cx: Integer): TFrame;
    function MirrorFrameV(const Src: TFrame; const Cy: Integer): TFrame;

    procedure CheckFPLineSP(const X1, Y1, X2, Y2: CFloat;
      const Msg: String);
    procedure CheckSPFP(const X, Y, RX, RY: CFloat; const Msg: String);
    procedure CheckFPRounding(const X, Y, RX, RY: CFloat; const Msg: String);
    procedure CheckFPFrameFilledSides(const X, Y, W, H, BWidthL, BWidthT,
      BWidthR, BWidthB: CFloat; const Msg: String);
    procedure CheckFPRectFilled(const X, Y, W, H: CFloat;
      const Msg: String);
    procedure CheckSPFPInRect(const X, Y, W, H: CFloat; const Msg: String);
    procedure CheckFPRoundingInRect(const X, Y, W, H: CFloat;
      const Msg: String);
  protected
    procedure DoBeforeStart; override;
    procedure DoAfterEnd; override;
  published
    procedure TestEllipseBorder;
    procedure TestEllipseFilled;
    procedure TestEllipseFillOnly;
    procedure TestEllipseSymmetry;
    procedure TestEllipseExtremeRatios;
    procedure TestEllipseDegenerate;
    procedure TestEllipseNegativeRadii;
    procedure TestEllipseInRect;
    procedure TestEllipseAlpha;
    procedure TestEllipseClipping;
    procedure TestEllipseColors;
    procedure TestFPvsSP;
    procedure TestPointAndLine;
    procedure TestFPMirrorRef;
    procedure TestRectAndFrame;
    procedure TestCirclePixels;
    procedure TestFPCircleRef;
    procedure TestTriangleQuadPolygon;
    procedure TestFPLineRef;
    procedure TestFPRectRef;
    procedure TestFPFrameRef;
    procedure TestFrameWidthsRef;
    procedure TestSPLineRef;
    procedure TestSPLinesRef;
    procedure TestSPRectRef;
    procedure TestSPFrameRef;
  end;

{ cPrimitivesPixelsTests }

procedure cPrimitivesPixelsTests.DoBeforeStart;
var
  Raw: PSDL_Renderer;
begin
  inherited DoBeforeStart;

  SDL_Init(SDL_INIT_VIDEO);
  FWindow := SDL_CreateWindow('TestPrimitivesPixels', kWidth, kHeight, 0);
  if FWindow = nil then
  begin
    SDL_LogError(SDL_LOG_CATEGORY_APPLICATION,
      'TestPrimitivesPixels: cannot create window: %s', [SDL_GetError]);
    Exit;
  end;

  Raw := SDL_CreateRenderer(FWindow, PAnsiChar('software'));
  if Raw = nil then
  begin
    SDL_LogError(SDL_LOG_CATEGORY_APPLICATION,
      'TestPrimitivesPixels: cannot create renderer: %s', [SDL_GetError]);
    Exit;
  end;

  if not SDL_SetRenderLogicalPresentation(Raw, kWidth, kHeight,
    SDL_LOGICAL_PRESENTATION_DISABLED) then
  begin
    SDL_LogError(SDL_LOG_CATEGORY_APPLICATION,
      'TestPrimitivesPixels: cannot disable logical presentation: %s',
      [SDL_GetError]);
    Exit;
  end;

  FRender := cCHXSDL3Renderer.Create(Raw, True);
end;

procedure cPrimitivesPixelsTests.DoAfterEnd;
begin
  FreeAndNil(FRender);
  if FWindow <> nil then
  begin
    SDL_DestroyWindow(FWindow);
    FWindow := nil;
  end;
  SDL_Quit;
  inherited DoAfterEnd;
end;

procedure cPrimitivesPixelsTests.ClearBlack;
begin
  FRender.Clear(0, 0, 0, 1);
end;

procedure cPrimitivesPixelsTests.SetRed;
begin
  MustTrue(FRender.SetDrawColor(1, 0, 0, 1), 'set red');
end;

procedure cPrimitivesPixelsTests.SetGreen;
begin
  MustTrue(FRender.SetDrawColor(0, 1, 0, 1), 'set green');
end;

procedure cPrimitivesPixelsTests.SetBlue;
begin
  MustTrue(FRender.SetDrawColor(0, 0, 1, 1), 'set blue');
end;

function cPrimitivesPixelsTests.Capture(out Frame: TFrame): Boolean;
var
  Surf: PSDL_Surface;
  P: TPixel;
  x, y: Integer;
begin
  Frame := nil;
  Result := False;
  if FRender = nil then Exit;

  Surf := SDL_RenderReadPixels(FRender.SDLRenderer, nil);
  if Surf = nil then Exit;
  try
    SetLength(Frame, kWidth * kHeight);
    for y := 0 to kHeight - 1 do
      for x := 0 to kWidth - 1 do
      begin
        P.R := 0; P.G := 0; P.B := 0; P.A := 0;
        SDL_ReadSurfacePixel(Surf, x, y, @P.R, @P.G, @P.B, @P.A);
        Frame[y * kWidth + x] := P;
      end;
    Result := True;
  finally
    SDL_DestroySurface(Surf);
  end;
end;

function cPrimitivesPixelsTests.ReadPixel(const Frame: TFrame;
  const X, Y: Integer; out R, G, B, A: Byte): Boolean;
var
  P: TPixel;
begin
  R := 0; G := 0; B := 0; A := 0;
  Result := False;
  if (X < 0) or (X >= kWidth) or (Y < 0) or (Y >= kHeight) then Exit;
  if Length(Frame) <> kWidth * kHeight then Exit;

  P := Frame[Y * kWidth + X];
  R := P.R; G := P.G; B := P.B; A := P.A;
  Result := True;
end;

procedure cPrimitivesPixelsTests.CheckPixel(const Frame: TFrame;
  const X, Y: Integer; const ExpR, ExpG, ExpB, Tol: Integer;
  const Msg: String);
var
  R, G, B, A: Byte;
begin
  MustTrue(ReadPixel(Frame, X, Y, R, G, B, A), Msg + ': read pixel');
  MustTrue((Abs(R - ExpR) <= Tol) and (Abs(G - ExpG) <= Tol)
    and (Abs(B - ExpB) <= Tol),
    Format('%s: got (%d,%d,%d), expected (%d,%d,%d) +-%d',
    [Msg, R, G, B, ExpR, ExpG, ExpB, Tol]));
end;

procedure cPrimitivesPixelsTests.CheckAnyPixel(const Frame: TFrame;
  const X0, Y0, X1, Y1: Integer;
  const ExpR, ExpG, ExpB, Tol: Integer; const Msg: String);
var
  x, y: Integer;
  P: TPixel;
  Found: Boolean;
begin
  Found := False;
  for y := Y0 to Y1 do
    for x := X0 to X1 do
      if (x >= 0) and (x < kWidth) and (y >= 0) and (y < kHeight) then
      begin
        P := Frame[y * kWidth + x];
        if (Abs(P.R - ExpR) <= Tol) and (Abs(P.G - ExpG) <= Tol)
          and (Abs(P.B - ExpB) <= Tol) then
          Found := True;
      end;
  MustTrue(Found,
    Format('%s: no (%d,%d,%d) pixel in (%d,%d)-(%d,%d)',
    [Msg, ExpR, ExpG, ExpB, X0, Y0, X1, Y1]));
end;

function cPrimitivesPixelsTests.CountNonBg(const Frame: TFrame): Integer;
var
  i: Integer;
  P: TPixel;
begin
  Result := 0;
  for i := 0 to Length(Frame) - 1 do
  begin
    P := Frame[i];
    if (P.R > kTol) or (P.G > kTol) or (P.B > kTol) then
      Inc(Result);
  end;
end;

function cPrimitivesPixelsTests.BoundingBox(const Frame: TFrame;
  out MinX, MinY, MaxX, MaxY: Integer): Boolean;
var
  x, y: Integer;
  P: TPixel;
begin
  MinX := kWidth;
  MinY := kHeight;
  MaxX := -1;
  MaxY := -1;
  for y := 0 to kHeight - 1 do
    for x := 0 to kWidth - 1 do
    begin
      P := Frame[y * kWidth + x];
      if (P.R > kTol) or (P.G > kTol) or (P.B > kTol) then
      begin
        if x < MinX then MinX := x;
        if y < MinY then MinY := y;
        if x > MaxX then MaxX := x;
        if y > MaxY then MaxY := y;
      end;
    end;
  Result := MaxX >= MinX;
  if not Result then
  begin
    MinX := 0; MinY := 0; MaxX := -1; MaxY := -1;
  end;
end;

procedure cPrimitivesPixelsTests.CheckBounds(const Frame: TFrame;
  const MinX, MinY, MaxX, MaxY: Integer; const Msg: String);
var
  a, b, c, d: Integer;
begin
  MustTrue(BoundingBox(Frame, a, b, c, d), Msg + ': frame is empty');
  MustTrue((a = MinX) and (b = MinY) and (c = MaxX) and (d = MaxY),
    Format('%s: bbox (%d,%d)-(%d,%d), expected (%d,%d)-(%d,%d)',
    [Msg, a, b, c, d, MinX, MinY, MaxX, MaxY]));
end;

procedure cPrimitivesPixelsTests.CheckBoundsTol(const Frame: TFrame;
  const MinX, MinY, MaxX, MaxY, Tol: Integer; const Msg: String);
var
  a, b, c, d: Integer;
begin
  MustTrue(BoundingBox(Frame, a, b, c, d), Msg + ': frame is empty');
  MustTrue((Abs(a - MinX) <= Tol) and (Abs(b - MinY) <= Tol)
    and (Abs(c - MaxX) <= Tol) and (Abs(d - MaxY) <= Tol),
    Format('%s: bbox (%d,%d)-(%d,%d), expected (%d,%d)-(%d,%d) +-%d',
    [Msg, a, b, c, d, MinX, MinY, MaxX, MaxY, Tol]));
end;

function cPrimitivesPixelsTests.CompareFrames(const A, B: TFrame;
  out Diff: Integer): Boolean;
var
  i: Integer;
begin
  Diff := 0;
  Result := Length(A) = Length(B);
  if not Result then
  begin
    Diff := Abs(Length(A) - Length(B));
    Exit;
  end;

  for i := 0 to Length(A) - 1 do
    if (A[i].R <> B[i].R) or (A[i].G <> B[i].G)
      or (A[i].B <> B[i].B) then
      Inc(Diff);
  Result := Diff = 0;
end;

procedure cPrimitivesPixelsTests.CheckFrameEqual(const A, B: TFrame;
  const Msg: String);
var
  Diff: Integer;
  Equal: Boolean;
begin
  Diff := 0;
  Equal := CompareFrames(A, B, Diff);
  MustTrue(Equal, Format('%s: %d pixels differ', [Msg, Diff]));
end;

procedure cPrimitivesPixelsTests.CheckFrameEmpty(const Frame: TFrame;
  const Msg: String);
begin
  MustTrue(CountNonBg(Frame) = 0, Msg + ': frame must be empty');
end;

function cPrimitivesPixelsTests.MirrorFrameH(const Src: TFrame;
  const Cx: Integer): TFrame;
var
  x, y, mx: Integer;
  P: TPixel;
begin
  Result := nil;
  SetLength(Result, Length(Src));
  P.R := 0; P.G := 0; P.B := 0; P.A := 255;
  for y := 0 to kHeight - 1 do
    for x := 0 to kWidth - 1 do
    begin
      mx := 2 * Cx - x;
      if (mx >= 0) and (mx < kWidth) then
        Result[y * kWidth + x] := Src[y * kWidth + mx]
      else
        Result[y * kWidth + x] := P;
    end;
end;

function cPrimitivesPixelsTests.MirrorFrameV(const Src: TFrame;
  const Cy: Integer): TFrame;
var
  x, y, my: Integer;
  P: TPixel;
begin
  Result := nil;
  SetLength(Result, Length(Src));
  P.R := 0; P.G := 0; P.B := 0; P.A := 255;
  for y := 0 to kHeight - 1 do
    for x := 0 to kWidth - 1 do
    begin
      my := 2 * Cy - y;
      if (my >= 0) and (my < kHeight) then
        Result[y * kWidth + x] := Src[my * kWidth + x]
      else
        Result[y * kWidth + x] := P;
    end;
end;

procedure cPrimitivesPixelsTests.CheckSPFP(const X, Y, RX, RY: CFloat;
  const Msg: String);
var
  A, B: TFrame;
begin
  ClearBlack; SetRed;
  MustTrue(FRender.SPEllipseBorder(X, Y, RX, RY), Msg + ': SP border');
  MustTrue(Capture(A), Msg + ': capture SP border');
  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseBorder(X, Y, RX, RY), Msg + ': FP border');
  MustTrue(Capture(B), Msg + ': capture FP border');
  CheckFrameEqual(A, B, Msg + ': border');

  ClearBlack; SetRed;
  MustTrue(FRender.SPEllipseFilled(X, Y, RX, RY), Msg + ': SP filled');
  MustTrue(Capture(A), Msg + ': capture SP filled');
  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseFilled(X, Y, RX, RY), Msg + ': FP filled');
  MustTrue(Capture(B), Msg + ': capture FP filled');
  CheckFrameEqual(A, B, Msg + ': filled');

  ClearBlack; SetRed;
  MustTrue(FRender.SPEllipseFillOnly(X, Y, RX, RY),
    Msg + ': SP fill-only');
  MustTrue(Capture(A), Msg + ': capture SP fill-only');
  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseFillOnly(X, Y, RX, RY),
    Msg + ': FP fill-only');
  MustTrue(Capture(B), Msg + ': capture FP fill-only');
  CheckFrameEqual(A, B, Msg + ': fill-only');
end;

procedure cPrimitivesPixelsTests.CheckFPLineSP(const X1, Y1, X2, Y2: CFloat;
  const Msg: String);
var
  A, B: TFrame;
begin
  ClearBlack; SetRed;
  MustTrue(FRender.FPLine(X1, Y1, X2, Y2), Msg + ': FPLine');
  MustTrue(Capture(A), Msg + ': capture FPLine');
  ClearBlack; SetRed;
  MustTrue(FRender.SPLine(X1, Y1, X2, Y2), Msg + ': SPLine');
  MustTrue(Capture(B), Msg + ': capture SPLine');
  CheckFrameEqual(A, B, Msg + ': FPLine vs SPLine');
end;

procedure cPrimitivesPixelsTests.CheckFPRounding(const X, Y, RX, RY: CFloat;
  const Msg: String);
var
  A, B: TFrame;
  Xr, Yr, RXr, RYr: CFloat;
begin
  Xr := Round(X); Yr := Round(Y);
  RXr := Round(RX); RYr := Round(RY);

  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseBorder(X, Y, RX, RY), Msg + ': FP border');
  MustTrue(Capture(A), Msg + ': capture FP border');
  ClearBlack; SetRed;
  MustTrue(FRender.SPEllipseBorder(Xr, Yr, RXr, RYr),
    Msg + ': SP border rounded');
  MustTrue(Capture(B), Msg + ': capture SP border rounded');
  CheckFrameEqual(A, B, Msg + ': border rounding');

  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseFilled(X, Y, RX, RY), Msg + ': FP filled');
  MustTrue(Capture(A), Msg + ': capture FP filled');
  ClearBlack; SetRed;
  MustTrue(FRender.SPEllipseFilled(Xr, Yr, RXr, RYr),
    Msg + ': SP filled rounded');
  MustTrue(Capture(B), Msg + ': capture SP filled rounded');
  CheckFrameEqual(A, B, Msg + ': filled rounding');

  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseFillOnly(X, Y, RX, RY),
    Msg + ': FP fill-only');
  MustTrue(Capture(A), Msg + ': capture FP fill-only');
  ClearBlack; SetRed;
  MustTrue(FRender.SPEllipseFillOnly(Xr, Yr, RXr, RYr),
    Msg + ': SP fill-only rounded');
  MustTrue(Capture(B), Msg + ': capture SP fill-only rounded');
  CheckFrameEqual(A, B, Msg + ': fill-only rounding');
end;

procedure cPrimitivesPixelsTests.CheckFPFrameFilledSides(const X, Y, W, H,
  BWidthL, BWidthT, BWidthR, BWidthB: CFloat; const Msg: String);
var
  A, B: TFrame;
  RX, RY, RW, RH: CFloat;
  BL, BT, BR, BB: CFloat;
begin
  // Mirror FPFrameFilled: round the outer rect and each border edge, then
  // let FrameFilled build the four integer bands.
  RX := RoundFloat(X); RY := RoundFloat(Y);
  RW := RoundFloat(X + W) - RX;
  RH := RoundFloat(Y + H) - RY;
  BL := RoundFloat(X + BWidthL) - RX;
  BT := RoundFloat(Y + BWidthT) - RY;
  BR := RX + RW - RoundFloat(X + W - BWidthR);
  BB := RY + RH - RoundFloat(Y + H - BWidthB);

  ClearBlack; SetRed;
  MustTrue(FRender.FPFrameFilled(X, Y, W, H,
    BWidthL, BWidthT, BWidthR, BWidthB), Msg + ': FPFrameFilled');
  MustTrue(Capture(A), Msg + ': capture FPFrameFilled');

  ClearBlack; SetRed;
  MustTrue(FRender.SPRectFilled(RX, RY, RW - BR, BT),
    Msg + ': SPRectFilled top band');
  MustTrue(FRender.SPRectFilled(RX, RY + BT, BL, RH - BT),
    Msg + ': SPRectFilled left band');
  MustTrue(FRender.SPRectFilled(RX + RW - BR, RY, BR, RH - BB),
    Msg + ': SPRectFilled right band');
  MustTrue(FRender.SPRectFilled(RX + BL, RY + RH - BB,
    RW - BL, BB), Msg + ': SPRectFilled bottom band');
  MustTrue(Capture(B), Msg + ': capture rounded bands');
  CheckFrameEqual(A, B, Msg + ': FPFrameFilled opposite-edge rounding');
end;

procedure cPrimitivesPixelsTests.CheckFPRectFilled(const X, Y, W, H: CFloat;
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
  MustTrue(FRender.SPRectFilled(RoundedX, RoundedY,
    RoundedRight - RoundedX, RoundedBottom - RoundedY),
    Msg + ': SPRectFilled rounded edges');
  MustTrue(Capture(B), Msg + ': capture SPRectFilled rounded edges');
  CheckFrameEqual(A, B, Msg + ': FPRectFilled opposite-edge rounding');
end;

procedure cPrimitivesPixelsTests.CheckSPFPInRect(const X, Y, W, H: CFloat;
  const Msg: String);
var
  A, B: TFrame;
begin
  ClearBlack; SetRed;
  MustTrue(FRender.SPEllipseInRectBorder(X, Y, W, H),
    Msg + ': SP border');
  MustTrue(Capture(A), Msg + ': capture SP border');
  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseInRectBorder(X, Y, W, H),
    Msg + ': FP border');
  MustTrue(Capture(B), Msg + ': capture FP border');
  CheckFrameEqual(A, B, Msg + ': border');

  ClearBlack; SetRed;
  MustTrue(FRender.SPEllipseInRectFilled(X, Y, W, H),
    Msg + ': SP filled');
  MustTrue(Capture(A), Msg + ': capture SP filled');
  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseInRectFilled(X, Y, W, H),
    Msg + ': FP filled');
  MustTrue(Capture(B), Msg + ': capture FP filled');
  CheckFrameEqual(A, B, Msg + ': filled');

  ClearBlack; SetRed;
  MustTrue(FRender.SPEllipseInRectFillOnly(X, Y, W, H),
    Msg + ': SP fill-only');
  MustTrue(Capture(A), Msg + ': capture SP fill-only');
  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseInRectFillOnly(X, Y, W, H),
    Msg + ': FP fill-only');
  MustTrue(Capture(B), Msg + ': capture FP fill-only');
  CheckFrameEqual(A, B, Msg + ': fill-only');
end;

procedure cPrimitivesPixelsTests.CheckFPRoundingInRect(
  const X, Y, W, H: CFloat; const Msg: String);
var
  A, B: TFrame;
  Xr, Yr, Wr, Hr: CFloat;
begin
  Xr := Round(X); Yr := Round(Y);
  Wr := Round(W); Hr := Round(H);

  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseInRectBorder(X, Y, W, H),
    Msg + ': FP border');
  MustTrue(Capture(A), Msg + ': capture FP border');
  ClearBlack; SetRed;
  MustTrue(FRender.SPEllipseInRectBorder(Xr, Yr, Wr, Hr),
    Msg + ': SP border rounded');
  MustTrue(Capture(B), Msg + ': capture SP border rounded');
  CheckFrameEqual(A, B, Msg + ': border rounding');

  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseInRectFilled(X, Y, W, H),
    Msg + ': FP filled');
  MustTrue(Capture(A), Msg + ': capture FP filled');
  ClearBlack; SetRed;
  MustTrue(FRender.SPEllipseInRectFilled(Xr, Yr, Wr, Hr),
    Msg + ': SP filled rounded');
  MustTrue(Capture(B), Msg + ': capture SP filled rounded');
  CheckFrameEqual(A, B, Msg + ': filled rounding');

  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseInRectFillOnly(X, Y, W, H),
    Msg + ': FP fill-only');
  MustTrue(Capture(A), Msg + ': capture FP fill-only');
  ClearBlack; SetRed;
  MustTrue(FRender.SPEllipseInRectFillOnly(Xr, Yr, Wr, Hr),
    Msg + ': SP fill-only rounded');
  MustTrue(Capture(B), Msg + ': capture SP fill-only rounded');
  CheckFrameEqual(A, B, Msg + ': fill-only rounding');
end;

{
  Ellipse pixel tests.
}

procedure cPrimitivesPixelsTests.TestEllipseBorder;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');
  ClearBlack; SetRed;
  MustTrue(FRender.SPEllipseBorder(160, 120, 40, 20),
    'SPEllipseBorder');
  MustTrue(Capture(F), 'capture border');

  CheckPixel(F, 120, 120, kRedR, kRedG, kRedB, kTol, 'left cardinal');
  CheckPixel(F, 200, 120, kRedR, kRedG, kRedB, kTol, 'right cardinal');
  CheckPixel(F, 160, 100, kRedR, kRedG, kRedB, kTol, 'top cardinal');
  CheckPixel(F, 160, 140, kRedR, kRedG, kRedB, kTol, 'bottom cardinal');
  CheckPixel(F, 160, 120, 0, 0, 0, kTol, 'center is empty');
  CheckBounds(F, 120, 100, 200, 140, 'border bbox');
end;

procedure cPrimitivesPixelsTests.TestEllipseFilled;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');
  ClearBlack; SetRed;
  MustTrue(FRender.SPEllipseFilled(160, 120, 40, 20),
    'SPEllipseFilled');
  MustTrue(Capture(F), 'capture filled');

  CheckPixel(F, 160, 120, kRedR, kRedG, kRedB, kTol, 'center filled');
  CheckPixel(F, 120, 120, kRedR, kRedG, kRedB, kTol, 'left cardinal');
  CheckPixel(F, 200, 120, kRedR, kRedG, kRedB, kTol, 'right cardinal');
  CheckPixel(F, 160, 100, kRedR, kRedG, kRedB, kTol, 'top cardinal');
  CheckPixel(F, 160, 140, kRedR, kRedG, kRedB, kTol, 'bottom cardinal');
  CheckPixel(F, 160, 110, kRedR, kRedG, kRedB, kTol, 'inside vertical');
  CheckPixel(F, 140, 120, kRedR, kRedG, kRedB, kTol, 'inside horizontal');

  CheckPixel(F, 160, 99, 0, 0, 0, kTol, 'outside top');
  CheckPixel(F, 160, 141, 0, 0, 0, kTol, 'outside bottom');
  CheckPixel(F, 119, 120, 0, 0, 0, kTol, 'outside left');
  CheckPixel(F, 201, 120, 0, 0, 0, kTol, 'outside right');

  CheckBounds(F, 120, 100, 200, 140, 'filled bbox');
  MustTrue(CountNonBg(F) > 2000,
    Format('filled area too small: %d', [CountNonBg(F)]));

  // RX = RY: a circular ellipse.
  ClearBlack; SetRed;
  MustTrue(FRender.SPEllipseFilled(160, 120, 30, 30),
    'SPEllipseFilled RX = RY');
  MustTrue(Capture(F), 'capture circular ellipse');
  CheckPixel(F, 160, 120, kRedR, kRedG, kRedB, kTol, 'circular center');
  CheckPixel(F, 130, 120, kRedR, kRedG, kRedB, kTol, 'circular left');
  CheckPixel(F, 190, 120, kRedR, kRedG, kRedB, kTol, 'circular right');
  CheckPixel(F, 160, 90, kRedR, kRedG, kRedB, kTol, 'circular top');
  CheckPixel(F, 160, 150, kRedR, kRedG, kRedB, kTol, 'circular bottom');
  CheckPixel(F, 129, 120, 0, 0, 0, kTol, 'circular outside left');
  CheckPixel(F, 160, 89, 0, 0, 0, kTol, 'circular outside top');
  CheckBounds(F, 130, 90, 190, 150, 'circular ellipse bbox');
end;

procedure cPrimitivesPixelsTests.TestEllipseFillOnly;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');
  ClearBlack; SetRed;
  MustTrue(FRender.SPEllipseBorder(160, 120, 40, 20), 'border');
  SetBlue;
  MustTrue(FRender.SPEllipseFillOnly(160, 120, 40, 20), 'fill-only');
  MustTrue(Capture(F), 'capture fill-only');

  CheckPixel(F, 160, 120, kBlueR, kBlueG, kBlueB, kTol, 'center filled');
  CheckPixel(F, 120, 120, kRedR, kRedG, kRedB, kTol, 'left border');
  CheckPixel(F, 200, 120, kRedR, kRedG, kRedB, kTol, 'right border');
  CheckPixel(F, 160, 100, kRedR, kRedG, kRedB, kTol, 'top border');
  CheckPixel(F, 160, 140, kRedR, kRedG, kRedB, kTol, 'bottom border');
  CheckPixel(F, 121, 120, kBlueR, kBlueG, kBlueB, kTol, 'inside left');
  CheckPixel(F, 199, 120, kBlueR, kBlueG, kBlueB, kTol, 'inside right');
  CheckPixel(F, 160, 101, kBlueR, kBlueG, kBlueB, kTol, 'inside top');
  CheckPixel(F, 160, 139, kBlueR, kBlueG, kBlueB, kTol, 'inside bottom');

  CheckPixel(F, 160, 99, 0, 0, 0, kTol, 'outside top');
  CheckPixel(F, 119, 120, 0, 0, 0, kTol, 'outside left');
  CheckBounds(F, 120, 100, 200, 140, 'fill-only bbox');
end;

procedure cPrimitivesPixelsTests.TestEllipseSymmetry;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  ClearBlack; SetRed;
  MustTrue(FRender.SPEllipseFilled(160, 120, 40, 20), 'filled');
  MustTrue(Capture(F), 'capture filled');
  CheckFrameEqual(F, MirrorFrameH(F, 160), 'filled horizontal symmetry');
  CheckFrameEqual(F, MirrorFrameV(F, 120), 'filled vertical symmetry');

  ClearBlack; SetRed;
  MustTrue(FRender.SPEllipseBorder(160, 120, 40, 20), 'border');
  MustTrue(Capture(F), 'capture border');
  CheckFrameEqual(F, MirrorFrameH(F, 160), 'border horizontal symmetry');
  CheckFrameEqual(F, MirrorFrameV(F, 120), 'border vertical symmetry');
end;

procedure cPrimitivesPixelsTests.TestEllipseExtremeRatios;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  // Tall ellipse: RY >> RX.
  ClearBlack; SetRed;
  MustTrue(FRender.SPEllipseFilled(160, 120, 5, 80), 'tall filled');
  MustTrue(Capture(F), 'capture tall filled');
  CheckPixel(F, 160, 120, kRedR, kRedG, kRedB, kTol, 'tall center');
  CheckPixel(F, 160, 40, kRedR, kRedG, kRedB, kTol, 'tall top');
  CheckPixel(F, 160, 200, kRedR, kRedG, kRedB, kTol, 'tall bottom');
  CheckPixel(F, 155, 120, kRedR, kRedG, kRedB, kTol, 'tall left');
  CheckPixel(F, 165, 120, kRedR, kRedG, kRedB, kTol, 'tall right');
  CheckPixel(F, 160, 50, kRedR, kRedG, kRedB, kTol, 'tall near top');
  CheckBounds(F, 155, 40, 165, 200, 'tall filled bbox');

  ClearBlack; SetRed;
  MustTrue(FRender.SPEllipseBorder(160, 120, 5, 80), 'tall border');
  MustTrue(Capture(F), 'capture tall border');
  CheckPixel(F, 160, 40, kRedR, kRedG, kRedB, kTol, 'tall border top');
  CheckPixel(F, 160, 200, kRedR, kRedG, kRedB, kTol, 'tall border bottom');
  CheckPixel(F, 155, 120, kRedR, kRedG, kRedB, kTol, 'tall border left');
  CheckPixel(F, 165, 120, kRedR, kRedG, kRedB, kTol, 'tall border right');
  CheckPixel(F, 160, 50, 0, 0, 0, kTol, 'tall border interior');
  CheckBounds(F, 155, 40, 165, 200, 'tall border bbox');

  // Flat ellipse: RX >> RY.
  ClearBlack; SetRed;
  MustTrue(FRender.SPEllipseFilled(160, 120, 80, 5), 'flat filled');
  MustTrue(Capture(F), 'capture flat filled');
  CheckPixel(F, 160, 120, kRedR, kRedG, kRedB, kTol, 'flat center');
  CheckPixel(F, 80, 120, kRedR, kRedG, kRedB, kTol, 'flat left');
  CheckPixel(F, 240, 120, kRedR, kRedG, kRedB, kTol, 'flat right');
  CheckPixel(F, 160, 115, kRedR, kRedG, kRedB, kTol, 'flat top');
  CheckPixel(F, 160, 125, kRedR, kRedG, kRedB, kTol, 'flat bottom');
  CheckPixel(F, 90, 120, kRedR, kRedG, kRedB, kTol, 'flat near left');
  CheckBounds(F, 80, 115, 240, 125, 'flat filled bbox');

  ClearBlack; SetRed;
  MustTrue(FRender.SPEllipseBorder(160, 120, 80, 5), 'flat border');
  MustTrue(Capture(F), 'capture flat border');
  CheckPixel(F, 80, 120, kRedR, kRedG, kRedB, kTol, 'flat border left');
  CheckPixel(F, 240, 120, kRedR, kRedG, kRedB, kTol, 'flat border right');
  CheckPixel(F, 160, 115, kRedR, kRedG, kRedB, kTol, 'flat border top');
  CheckPixel(F, 160, 125, kRedR, kRedG, kRedB, kTol, 'flat border bottom');
  CheckPixel(F, 90, 120, 0, 0, 0, kTol, 'flat border interior');
  CheckBounds(F, 80, 115, 240, 125, 'flat border bbox');
end;

procedure cPrimitivesPixelsTests.TestEllipseDegenerate;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  // RX = 0: vertical line.
  ClearBlack; SetRed;
  MustTrue(FRender.SPEllipseBorder(160, 120, 0, 10), 'vertical border');
  MustTrue(Capture(F), 'capture vertical border');
  CheckPixel(F, 160, 110, kRedR, kRedG, kRedB, kTol, 'vertical top');
  CheckPixel(F, 160, 120, kRedR, kRedG, kRedB, kTol, 'vertical center');
  CheckPixel(F, 160, 130, kRedR, kRedG, kRedB, kTol, 'vertical bottom');
  CheckPixel(F, 159, 120, 0, 0, 0, kTol, 'vertical left empty');
  CheckPixel(F, 161, 120, 0, 0, 0, kTol, 'vertical right empty');
  CheckBounds(F, 160, 110, 160, 130, 'vertical bbox');

  ClearBlack; SetRed;
  MustTrue(FRender.SPEllipseFilled(160, 120, 0, 10), 'vertical filled');
  MustTrue(Capture(F), 'capture vertical filled');
  CheckPixel(F, 160, 110, kRedR, kRedG, kRedB, kTol, 'vertical filled top');
  CheckPixel(F, 160, 130, kRedR, kRedG, kRedB, kTol, 'vertical filled bottom');
  CheckBounds(F, 160, 110, 160, 130, 'vertical filled bbox');

  ClearBlack; SetBlue;
  MustTrue(FRender.SPEllipseFillOnly(160, 120, 0, 10),
    'vertical fill-only');
  MustTrue(Capture(F), 'capture vertical fill-only');
  CheckFrameEmpty(F, 'vertical fill-only');

  // RY = 0: horizontal line.
  ClearBlack; SetRed;
  MustTrue(FRender.SPEllipseBorder(160, 120, 10, 0), 'horizontal border');
  MustTrue(Capture(F), 'capture horizontal border');
  CheckPixel(F, 150, 120, kRedR, kRedG, kRedB, kTol, 'horizontal left');
  CheckPixel(F, 160, 120, kRedR, kRedG, kRedB, kTol, 'horizontal center');
  CheckPixel(F, 170, 120, kRedR, kRedG, kRedB, kTol, 'horizontal right');
  CheckPixel(F, 160, 119, 0, 0, 0, kTol, 'horizontal top empty');
  CheckPixel(F, 160, 121, 0, 0, 0, kTol, 'horizontal bottom empty');
  CheckBounds(F, 150, 120, 170, 120, 'horizontal bbox');

  // RX = RY = 0: one pixel.
  ClearBlack; SetRed;
  MustTrue(FRender.SPEllipseBorder(160, 120, 0, 0), 'point border');
  MustTrue(Capture(F), 'capture point border');
  CheckPixel(F, 160, 120, kRedR, kRedG, kRedB, kTol, 'point');
  CheckBounds(F, 160, 120, 160, 120, 'point bbox');

  // Subpixel degenerate: a small rectangle around the center.
  ClearBlack; SetRed;
  MustTrue(FRender.SPEllipseBorder(160, 120, 0.5, 10.5),
    'subpixel degenerate border');
  MustTrue(Capture(F), 'capture subpixel degenerate border');
  CheckPixel(F, 160, 120, kRedR, kRedG, kRedB, kTol,
    'subpixel degenerate center');
  CheckBoundsTol(F, 159, 109, 161, 131, 1,
    'subpixel degenerate bbox');

  ClearBlack; SetBlue;
  MustTrue(FRender.SPEllipseFillOnly(160, 120, 0.5, 10.5),
    'subpixel degenerate fill-only');
  MustTrue(Capture(F), 'capture subpixel degenerate fill-only');
  CheckFrameEmpty(F, 'subpixel degenerate fill-only');
end;

procedure cPrimitivesPixelsTests.TestEllipseNegativeRadii;
var
  A, B: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  ClearBlack; SetRed;
  MustTrue(FRender.SPEllipseBorder(160, 120, -40, -20),
    'negative border');
  MustTrue(Capture(A), 'capture negative border');
  ClearBlack; SetRed;
  MustTrue(FRender.SPEllipseBorder(160, 120, 40, 20),
    'positive border');
  MustTrue(Capture(B), 'capture positive border');
  CheckFrameEqual(A, B, 'negative border equals positive');

  ClearBlack; SetRed;
  MustTrue(FRender.SPEllipseFilled(160, 120, -40, -20),
    'negative filled');
  MustTrue(Capture(A), 'capture negative filled');
  ClearBlack; SetRed;
  MustTrue(FRender.SPEllipseFilled(160, 120, 40, 20),
    'positive filled');
  MustTrue(Capture(B), 'capture positive filled');
  CheckFrameEqual(A, B, 'negative filled equals positive');

  ClearBlack; SetRed;
  MustTrue(FRender.SPEllipseFillOnly(160, 120, -40, -20),
    'negative fill-only');
  MustTrue(Capture(A), 'capture negative fill-only');
  ClearBlack; SetRed;
  MustTrue(FRender.SPEllipseFillOnly(160, 120, 40, 20),
    'positive fill-only');
  MustTrue(Capture(B), 'capture positive fill-only');
  CheckFrameEqual(A, B, 'negative fill-only equals positive');
end;

procedure cPrimitivesPixelsTests.TestEllipseInRect;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  // Odd diameter: the ellipse touches both rect edges.
  ClearBlack; SetRed;
  MustTrue(FRender.SPEllipseInRectBorder(100, 50, 61, 41),
    'in-rect border');
  MustTrue(Capture(F), 'capture in-rect border');
  CheckPixel(F, 130, 70, 0, 0, 0, kTol, 'in-rect center empty');
  CheckPixel(F, 100, 70, kRedR, kRedG, kRedB, kTol, 'in-rect left');
  CheckPixel(F, 160, 70, kRedR, kRedG, kRedB, kTol, 'in-rect right');
  CheckPixel(F, 130, 50, kRedR, kRedG, kRedB, kTol, 'in-rect top');
  CheckPixel(F, 130, 90, kRedR, kRedG, kRedB, kTol, 'in-rect bottom');
  CheckBounds(F, 100, 50, 160, 90, 'in-rect border bbox');

  ClearBlack; SetRed;
  MustTrue(FRender.SPEllipseInRectFilled(100, 50, 61, 41),
    'in-rect filled');
  MustTrue(Capture(F), 'capture in-rect filled');
  CheckPixel(F, 130, 70, kRedR, kRedG, kRedB, kTol, 'in-rect center filled');
  CheckPixel(F, 100, 70, kRedR, kRedG, kRedB, kTol, 'in-rect filled left');
  CheckPixel(F, 160, 70, kRedR, kRedG, kRedB, kTol, 'in-rect filled right');
  CheckPixel(F, 130, 50, kRedR, kRedG, kRedB, kTol, 'in-rect filled top');
  CheckPixel(F, 130, 90, kRedR, kRedG, kRedB, kTol, 'in-rect filled bottom');
  CheckPixel(F, 99, 70, 0, 0, 0, kTol, 'in-rect outside left');
  CheckPixel(F, 161, 70, 0, 0, 0, kTol, 'in-rect outside right');
  CheckPixel(F, 130, 49, 0, 0, 0, kTol, 'in-rect outside top');
  CheckPixel(F, 130, 91, 0, 0, 0, kTol, 'in-rect outside bottom');
  CheckBounds(F, 100, 50, 160, 90, 'in-rect filled bbox');

  ClearBlack; SetRed;
  MustTrue(FRender.SPEllipseInRectBorder(100, 50, 61, 41),
    'in-rect fill-only border');
  SetBlue;
  MustTrue(FRender.SPEllipseInRectFillOnly(100, 50, 61, 41),
    'in-rect fill-only');
  MustTrue(Capture(F), 'capture in-rect fill-only');
  CheckPixel(F, 130, 70, kBlueR, kBlueG, kBlueB, kTol,
    'in-rect fill-only center');
  CheckPixel(F, 100, 70, kRedR, kRedG, kRedB, kTol,
    'in-rect fill-only left border');
  CheckPixel(F, 160, 70, kRedR, kRedG, kRedB, kTol,
    'in-rect fill-only right border');
  CheckPixel(F, 130, 50, kRedR, kRedG, kRedB, kTol,
    'in-rect fill-only top border');
  CheckPixel(F, 130, 90, kRedR, kRedG, kRedB, kTol,
    'in-rect fill-only bottom border');
  CheckPixel(F, 130, 51, kBlueR, kBlueG, kBlueB, kTol,
    'in-rect fill-only inside top');
  CheckPixel(F, 130, 89, kBlueR, kBlueG, kBlueB, kTol,
    'in-rect fill-only inside bottom');

  // Even diameter: subpixel center and radii.
  ClearBlack; SetRed;
  MustTrue(FRender.SPEllipseInRectBorder(100, 50, 60, 40),
    'even in-rect border');
  MustTrue(Capture(F), 'capture even in-rect border');
  CheckPixel(F, 129, 69, 0, 0, 0, kTol, 'even in-rect center empty');
  CheckAnyPixel(F, 100, 68, 100, 70, kRedR, kRedG, kRedB, kTol,
    'even in-rect left');
  CheckAnyPixel(F, 159, 68, 159, 70, kRedR, kRedG, kRedB, kTol,
    'even in-rect right');
  CheckAnyPixel(F, 128, 50, 130, 50, kRedR, kRedG, kRedB, kTol,
    'even in-rect top');
  CheckAnyPixel(F, 128, 89, 130, 89, kRedR, kRedG, kRedB, kTol,
    'even in-rect bottom');
  CheckBounds(F, 100, 50, 159, 89, 'even in-rect border bbox');

  // Negative W/H: FP normalizes through SP.
  ClearBlack; SetRed;
  MustTrue(FRender.FPEllipseInRectBorder(160, 90, -60, -40),
    'negative in-rect border');
  MustTrue(Capture(F), 'capture negative in-rect border');
  CheckAnyPixel(F, 99, 69, 99, 70, kRedR, kRedG, kRedB, kTol,
    'negative in-rect left');
  CheckAnyPixel(F, 160, 69, 160, 70, kRedR, kRedG, kRedB, kTol,
    'negative in-rect right');
  CheckAnyPixel(F, 129, 49, 130, 49, kRedR, kRedG, kRedB, kTol,
    'negative in-rect top');
  CheckAnyPixel(F, 129, 90, 130, 90, kRedR, kRedG, kRedB, kTol,
    'negative in-rect bottom');
  CheckBoundsTol(F, 99, 49, 160, 90, 1,
    'negative in-rect border bbox');
end;

procedure cPrimitivesPixelsTests.TestEllipseAlpha;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  ClearBlack;
  MustTrue(FRender.SetDrawColor(1, 0, 0, 0.5), 'set alpha red');
  MustTrue(FRender.SPEllipseFilled(160, 120, 20, 10), 'alpha filled');
  MustTrue(Capture(F), 'capture alpha filled');
  CheckPixel(F, 160, 120, 128, 0, 0, kAlphaTol, 'alpha center');
  CheckPixel(F, 160, 89, 0, 0, 0, kTol, 'alpha outside top');

  ClearBlack;
  MustTrue(FRender.SetDrawColor(1, 0, 0, 0.5), 'set FP alpha red');
  MustTrue(FRender.FPEllipseFilled(160, 120, 20, 10), 'FP alpha filled');
  MustTrue(Capture(F), 'capture FP alpha filled');
  CheckPixel(F, 160, 120, 128, 0, 0, kAlphaTol, 'FP alpha center');
end;

procedure cPrimitivesPixelsTests.TestEllipseClipping;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  // Partially off-screen on the left.
  ClearBlack; SetRed;
  MustTrue(FRender.SPEllipseFilled(0, 120, 40, 20),
    'clipped filled');
  MustTrue(Capture(F), 'capture clipped filled');
  CheckPixel(F, 0, 120, kRedR, kRedG, kRedB, kTol, 'clipped at x=0');
  CheckPixel(F, 1, 120, kRedR, kRedG, kRedB, kTol, 'clipped at x=1');
  CheckPixel(F, 39, 120, kRedR, kRedG, kRedB, kTol, 'clipped at x=39');
  CheckPixel(F, 40, 120, kRedR, kRedG, kRedB, kTol, 'clipped right cardinal');
  CheckPixel(F, 41, 120, 0, 0, 0, kTol, 'clipped outside right');
  CheckBounds(F, 0, 100, 40, 140, 'clipped bbox');

  // Completely off-screen.
  ClearBlack; SetRed;
  MustTrue(FRender.SPEllipseFilled(1000, 1000, 10, 10),
    'off-screen bottom-right');
  MustTrue(Capture(F), 'capture off-screen bottom-right');
  CheckFrameEmpty(F, 'off-screen bottom-right');

  MustTrue(FRender.SPEllipseFilled(-1000, 120, 10, 10),
    'off-screen left');
  MustTrue(Capture(F), 'capture off-screen left');
  CheckFrameEmpty(F, 'off-screen left');

  // Huge ellipse covering the whole window.
  ClearBlack; SetRed;
  MustTrue(FRender.SPEllipseFilled(160, 120, 1000, 1000),
    'huge filled');
  MustTrue(Capture(F), 'capture huge filled');
  CheckPixel(F, 0, 0, kRedR, kRedG, kRedB, kTol, 'huge top-left');
  CheckPixel(F, kWidth - 1, 0, kRedR, kRedG, kRedB, kTol, 'huge top-right');
  CheckPixel(F, 0, kHeight - 1, kRedR, kRedG, kRedB, kTol, 'huge bottom-left');
  CheckPixel(F, kWidth - 1, kHeight - 1, kRedR, kRedG, kRedB, kTol,
    'huge bottom-right');
end;

procedure cPrimitivesPixelsTests.TestEllipseColors;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  ClearBlack;
  MustTrue(FRender.FPEllipse(160, 120, 40, 20,
    SDLFColor(1, 0, 0, 1), SDLFColor(0, 0, 1, 1)), 'FPEllipse colors');
  MustTrue(Capture(F), 'capture FPEllipse colors');
  CheckPixel(F, 160, 120, kBlueR, kBlueG, kBlueB, kTol, 'FP center fill');
  CheckPixel(F, 120, 120, kRedR, kRedG, kRedB, kTol, 'FP left border');
  CheckPixel(F, 160, 100, kRedR, kRedG, kRedB, kTol, 'FP top border');
  CheckPixel(F, 160, 99, 0, 0, 0, kTol, 'FP outside');

  ClearBlack;
  MustTrue(FRender.FPEllipse(160, 120, 40, 20,
    SDLFColor(0, 1, 0, 1), SDLFColor(0, 1, 0, 1)), 'FPEllipse same color');
  MustTrue(Capture(F), 'capture FPEllipse same color');
  CheckPixel(F, 160, 120, kGreenR, kGreenG, kGreenB, kTol,
    'FP same color center');
  CheckPixel(F, 120, 120, kGreenR, kGreenG, kGreenB, kTol,
    'FP same color left');

  ClearBlack;
  MustTrue(FRender.FPEllipse(160, 120, 40, 20,
    SDLFColor(1, 0, 0, 1), SDLFColor(0, 0, 1, 0)),
    'FPEllipse no fill');
  MustTrue(Capture(F), 'capture FPEllipse no fill');
  CheckPixel(F, 160, 120, 0, 0, 0, kTol, 'FP no fill center');
  CheckPixel(F, 120, 120, kRedR, kRedG, kRedB, kTol, 'FP no fill border');

  ClearBlack;
  MustTrue(FRender.FPEllipse(160, 120, 40, 20,
    SDLFColor(1, 0, 0, 0), SDLFColor(0, 0, 1, 1)),
    'FPEllipse no border');
  MustTrue(Capture(F), 'capture FPEllipse no border');
  CheckPixel(F, 160, 120, kBlueR, kBlueG, kBlueB, kTol,
    'FP no border center');
  CheckPixel(F, 120, 120, 0, 0, 0, kTol, 'FP no border left');
end;

procedure cPrimitivesPixelsTests.TestFPvsSP;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  CheckSPFP(160, 120, 40, 20, 'int 40x20');
  CheckSPFP(160, 120, 1, 1, 'int 1x1');
  CheckSPFP(160, 120, 0, 10, 'int 0x10');
  CheckSPFP(160, 120, 10, 0, 'int 10x0');
  CheckSPFP(160, 120, -20, -10, 'int negative');

  CheckFPRounding(160.4, 120.6, 40.4, 20.6, 'fractional .4/.6');
  CheckFPRounding(160.5, 120.5, 40.5, 20.5, 'fractional .5');

  CheckSPFPInRect(100, 50, 61, 41, 'in-rect odd');
  CheckSPFPInRect(100, 50, 60, 40, 'in-rect even');
  CheckSPFPInRect(160, 90, -60, -40, 'in-rect negative');
  CheckFPRoundingInRect(100.4, 50.6, 60.6, 40.4, 'in-rect fractional');
end;

{
  Minimal pixel tests for the other primitives.
}

procedure cPrimitivesPixelsTests.TestPointAndLine;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  ClearBlack; SetRed;
  MustTrue(FRender.SPPoint(10, 10), 'SPPoint');
  MustTrue(Capture(F), 'capture point');
  CheckPixel(F, 10, 10, kRedR, kRedG, kRedB, kTol, 'point');
  CheckPixel(F, 9, 10, 0, 0, 0, kTol, 'point left empty');
  CheckPixel(F, 11, 10, 0, 0, 0, kTol, 'point right empty');
  CheckBounds(F, 10, 10, 10, 10, 'point bbox');

  ClearBlack; SetRed;
  MustTrue(FRender.FPPoint(20, 20), 'FPPoint');
  MustTrue(Capture(F), 'capture FP point');
  CheckPixel(F, 20, 20, kRedR, kRedG, kRedB, kTol, 'FP point');

  ClearBlack; SetRed;
  MustTrue(FRender.SPLine(20, 40, 60, 40), 'SPLine horizontal');
  MustTrue(Capture(F), 'capture horizontal line');
  CheckPixel(F, 20, 40, kRedR, kRedG, kRedB, kTol, 'horizontal start');
  CheckPixel(F, 40, 40, kRedR, kRedG, kRedB, kTol, 'horizontal middle');
  CheckPixel(F, 60, 40, kRedR, kRedG, kRedB, kTol, 'horizontal end');
  CheckPixel(F, 20, 39, 0, 0, 0, kTol, 'horizontal above empty');
  CheckPixel(F, 20, 41, 0, 0, 0, kTol, 'horizontal below empty');
  CheckBounds(F, 20, 40, 60, 40, 'horizontal line bbox');

  ClearBlack; SetRed;
  MustTrue(FRender.SPLine(80, 20, 80, 60), 'SPLine vertical');
  MustTrue(Capture(F), 'capture vertical line');
  CheckPixel(F, 80, 20, kRedR, kRedG, kRedB, kTol, 'vertical start');
  CheckPixel(F, 80, 40, kRedR, kRedG, kRedB, kTol, 'vertical middle');
  CheckPixel(F, 80, 60, kRedR, kRedG, kRedB, kTol, 'vertical end');
  CheckPixel(F, 79, 40, 0, 0, 0, kTol, 'vertical left empty');
  CheckPixel(F, 81, 40, 0, 0, 0, kTol, 'vertical right empty');
  CheckBounds(F, 80, 20, 80, 60, 'vertical line bbox');

  ClearBlack; SetRed;
  MustTrue(FRender.SPLine(10, 80, 50, 120), 'SPLine diagonal');
  MustTrue(Capture(F), 'capture diagonal line');
  CheckPixel(F, 10, 80, kRedR, kRedG, kRedB, kTol, 'diagonal start');
  CheckPixel(F, 50, 120, kRedR, kRedG, kRedB, kTol, 'diagonal end');
  CheckPixel(F, 9, 80, 0, 0, 0, kTol, 'diagonal start left empty');
  CheckPixel(F, 51, 120, 0, 0, 0, kTol, 'diagonal end right empty');
end;

procedure cPrimitivesPixelsTests.TestFPMirrorRef;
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
  MustTrue(FRender.SPPointMirrorH(10, 20, 100), 'SPPointMirrorH int');
  MustTrue(Capture(B), 'capture SPPointMirrorH int');
  CheckFrameEqual(A, B, 'FPPointMirrorH int == SP');

  ClearBlack; SetRed;
  MustTrue(FRender.FPPointMirrorV(10, 20, 100), 'FPPointMirrorV int');
  MustTrue(Capture(A), 'capture FPPointMirrorV int');
  ClearBlack; SetRed;
  MustTrue(FRender.SPPointMirrorV(10, 20, 100), 'SPPointMirrorV int');
  MustTrue(Capture(B), 'capture SPPointMirrorV int');
  CheckFrameEqual(A, B, 'FPPointMirrorV int == SP');

  ClearBlack; SetRed;
  MustTrue(FRender.FPPointMirrorHFilled(10, 20, 100),
    'FPPointMirrorHFilled int');
  MustTrue(Capture(A), 'capture FPPointMirrorHFilled int');
  ClearBlack; SetRed;
  MustTrue(FRender.SPPointMirrorHFilled(10, 20, 100),
    'SPPointMirrorHFilled int');
  MustTrue(Capture(B), 'capture SPPointMirrorHFilled int');
  CheckFrameEqual(A, B, 'FPPointMirrorHFilled int == SP');

  ClearBlack; SetRed;
  MustTrue(FRender.FPPointMirrorVFilled(10, 20, 100),
    'FPPointMirrorVFilled int');
  MustTrue(Capture(A), 'capture FPPointMirrorVFilled int');
  ClearBlack; SetRed;
  MustTrue(FRender.SPPointMirrorVFilled(10, 20, 100),
    'SPPointMirrorVFilled int');
  MustTrue(Capture(B), 'capture SPPointMirrorVFilled int');
  CheckFrameEqual(A, B, 'FPPointMirrorVFilled int == SP');

  ClearBlack; SetRed;
  MustTrue(FRender.FPPointMirrorHV(10, 20, 100, 80), 'FPPointMirrorHV int');
  MustTrue(Capture(A), 'capture FPPointMirrorHV int');
  ClearBlack; SetRed;
  MustTrue(FRender.SPPointMirrorHV(10, 20, 100, 80), 'SPPointMirrorHV int');
  MustTrue(Capture(B), 'capture SPPointMirrorHV int');
  CheckFrameEqual(A, B, 'FPPointMirrorHV int == SP');

  ClearBlack; SetRed;
  MustTrue(FRender.FPPointMirrorHVFilled(10, 20, True, True, 100, 80),
    'FPPointMirrorHVFilled int');
  MustTrue(Capture(A), 'capture FPPointMirrorHVFilled int');
  ClearBlack; SetRed;
  MustTrue(FRender.SPPointMirrorHVFilled(10, 20, True, True, 100, 80),
    'SPPointMirrorHVFilled int');
  MustTrue(Capture(B), 'capture SPPointMirrorHVFilled int');
  CheckFrameEqual(A, B, 'FPPointMirrorHVFilled int == SP');

  // Fractional inputs are rounded before delegating to SP.
  Xr := RoundFloat(10.4); Yr := RoundFloat(20.6);
  OXr := RoundFloat(100.4); OYr := RoundFloat(80.6);

  ClearBlack; SetRed;
  MustTrue(FRender.FPPointMirrorH(10.4, 20.6, 100.4),
    'FPPointMirrorH fractional');
  MustTrue(Capture(A), 'capture FPPointMirrorH fractional');
  ClearBlack; SetRed;
  MustTrue(FRender.SPPointMirrorH(Xr, Yr, OXr),
    'SPPointMirrorH rounded');
  MustTrue(Capture(B), 'capture SPPointMirrorH rounded');
  CheckFrameEqual(A, B, 'FPPointMirrorH fractional rounding');

  ClearBlack; SetRed;
  MustTrue(FRender.FPPointMirrorV(10.4, 20.6, 100.4),
    'FPPointMirrorV fractional');
  MustTrue(Capture(A), 'capture FPPointMirrorV fractional');
  ClearBlack; SetRed;
  MustTrue(FRender.SPPointMirrorV(Xr, Yr, OXr),
    'SPPointMirrorV rounded');
  MustTrue(Capture(B), 'capture SPPointMirrorV rounded');
  CheckFrameEqual(A, B, 'FPPointMirrorV fractional rounding');

  ClearBlack; SetRed;
  MustTrue(FRender.FPPointMirrorHV(10.4, 20.6, 100.4, 80.6),
    'FPPointMirrorHV fractional');
  MustTrue(Capture(A), 'capture FPPointMirrorHV fractional');
  ClearBlack; SetRed;
  MustTrue(FRender.SPPointMirrorHV(Xr, Yr, OXr, OYr),
    'SPPointMirrorHV rounded');
  MustTrue(Capture(B), 'capture SPPointMirrorHV rounded');
  CheckFrameEqual(A, B, 'FPPointMirrorHV fractional rounding');

  ClearBlack; SetRed;
  MustTrue(FRender.FPPointMirrorHVFilled(10.4, 20.6, True, True, 100.4, 80.6),
    'FPPointMirrorHVFilled fractional');
  MustTrue(Capture(A), 'capture FPPointMirrorHVFilled fractional');
  ClearBlack; SetRed;
  MustTrue(FRender.SPPointMirrorHVFilled(Xr, Yr, True, True, OXr, OYr),
    'SPPointMirrorHVFilled rounded');
  MustTrue(Capture(B), 'capture SPPointMirrorHVFilled rounded');
  CheckFrameEqual(A, B, 'FPPointMirrorHVFilled fractional rounding');

  // Line mirrors: integer and fractional FP/SP equivalence.
  ClearBlack; SetRed;
  MustTrue(FRender.FPLineMirrorH(5, 5, 10, 10, 100), 'FPLineMirrorH int');
  MustTrue(Capture(A), 'capture FPLineMirrorH int');
  ClearBlack; SetRed;
  MustTrue(FRender.SPLineMirrorH(5, 5, 10, 10, 100), 'SPLineMirrorH int');
  MustTrue(Capture(B), 'capture SPLineMirrorH int');
  CheckFrameEqual(A, B, 'FPLineMirrorH int == SP');

  ClearBlack; SetRed;
  MustTrue(FRender.FPLineMirrorV(5, 5, 10, 10, 100), 'FPLineMirrorV int');
  MustTrue(Capture(A), 'capture FPLineMirrorV int');
  ClearBlack; SetRed;
  MustTrue(FRender.SPLineMirrorV(5, 5, 10, 10, 100), 'SPLineMirrorV int');
  MustTrue(Capture(B), 'capture SPLineMirrorV int');
  CheckFrameEqual(A, B, 'FPLineMirrorV int == SP');

  ClearBlack; SetRed;
  MustTrue(FRender.FPLineMirrorHV(5, 5, 10, 10, 100, 100),
    'FPLineMirrorHV int');
  MustTrue(Capture(A), 'capture FPLineMirrorHV int');
  ClearBlack; SetRed;
  MustTrue(FRender.SPLineMirrorHV(5, 5, 10, 10, 100, 100),
    'SPLineMirrorHV int');
  MustTrue(Capture(B), 'capture SPLineMirrorHV int');
  CheckFrameEqual(A, B, 'FPLineMirrorHV int == SP');

  X1r := RoundFloat(5.4); Y1r := RoundFloat(5.6);
  X2r := RoundFloat(10.4); Y2r := RoundFloat(10.6);
  OYr := RoundFloat(100.6);

  ClearBlack; SetRed;
  MustTrue(FRender.FPLineMirrorH(5.4, 5.6, 10.4, 10.6, 100.4),
    'FPLineMirrorH fractional');
  MustTrue(Capture(A), 'capture FPLineMirrorH fractional');
  ClearBlack; SetRed;
  MustTrue(FRender.SPLineMirrorH(X1r, Y1r, X2r, Y2r, OXr),
    'SPLineMirrorH rounded');
  MustTrue(Capture(B), 'capture SPLineMirrorH rounded');
  CheckFrameEqual(A, B, 'FPLineMirrorH fractional rounding');

  ClearBlack; SetRed;
  MustTrue(FRender.FPLineMirrorV(5.4, 5.6, 10.4, 10.6, 100.4),
    'FPLineMirrorV fractional');
  MustTrue(Capture(A), 'capture FPLineMirrorV fractional');
  ClearBlack; SetRed;
  MustTrue(FRender.SPLineMirrorV(X1r, Y1r, X2r, Y2r, OXr),
    'SPLineMirrorV rounded');
  MustTrue(Capture(B), 'capture SPLineMirrorV rounded');
  CheckFrameEqual(A, B, 'FPLineMirrorV fractional rounding');

  ClearBlack; SetRed;
  MustTrue(FRender.FPLineMirrorHV(5.4, 5.6, 10.4, 10.6, 100.4, 100.6),
    'FPLineMirrorHV fractional');
  MustTrue(Capture(A), 'capture FPLineMirrorHV fractional');
  ClearBlack; SetRed;
  MustTrue(FRender.SPLineMirrorHV(X1r, Y1r, X2r, Y2r, OXr, OYr),
    'SPLineMirrorHV rounded');
  MustTrue(Capture(B), 'capture SPLineMirrorHV rounded');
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

procedure cPrimitivesPixelsTests.TestRectAndFrame;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  // Filled rect: X + W and Y + H are not included.
  ClearBlack; SetRed;
  MustTrue(FRender.SPRectFilled(10, 10, 20, 20), 'SPRectFilled');
  MustTrue(Capture(F), 'capture filled rect');
  CheckPixel(F, 10, 10, kRedR, kRedG, kRedB, kTol, 'rect top-left');
  CheckPixel(F, 29, 29, kRedR, kRedG, kRedB, kTol, 'rect bottom-right');
  CheckPixel(F, 30, 10, 0, 0, 0, kTol, 'rect excludes X + W');
  CheckPixel(F, 10, 30, 0, 0, 0, kTol, 'rect excludes Y + H');
  CheckPixel(F, 30, 30, 0, 0, 0, kTol, 'rect excludes corner');
  CheckPixel(F, 9, 10, 0, 0, 0, kTol, 'rect excludes left');
  CheckBounds(F, 10, 10, 29, 29, 'filled rect bbox');

  // Rect border.
  ClearBlack; SetRed;
  MustTrue(FRender.SPRectBorder(10, 10, 20, 20), 'SPRectBorder');
  MustTrue(Capture(F), 'capture rect border');
  CheckPixel(F, 10, 10, kRedR, kRedG, kRedB, kTol, 'border top-left');
  CheckPixel(F, 29, 10, kRedR, kRedG, kRedB, kTol, 'border top-right');
  CheckPixel(F, 10, 29, kRedR, kRedG, kRedB, kTol, 'border bottom-left');
  CheckPixel(F, 29, 29, kRedR, kRedG, kRedB, kTol, 'border bottom-right');
  CheckPixel(F, 20, 20, 0, 0, 0, kTol, 'border center empty');
  CheckPixel(F, 30, 10, 0, 0, 0, kTol, 'border excludes X + W');
  CheckPixel(F, 10, 30, 0, 0, 0, kTol, 'border excludes Y + H');
  CheckBounds(F, 10, 10, 29, 29, 'rect border bbox');

  // Negative W/H filled rect.
  ClearBlack; SetRed;
  MustTrue(FRender.SPRectFilled(30, 30, -20, -20),
    'SPRectFilled negative');
  MustTrue(Capture(F), 'capture negative filled rect');
  CheckPixel(F, 10, 10, kRedR, kRedG, kRedB, kTol, 'negative rect top-left');
  CheckPixel(F, 29, 29, kRedR, kRedG, kRedB, kTol,
    'negative rect bottom-right');
  CheckPixel(F, 30, 30, 0, 0, 0, kTol, 'negative rect excludes corner');
  CheckBounds(F, 10, 10, 29, 29, 'negative filled rect bbox');

  // FrameFilled: a 4 px band around a hole.
  ClearBlack; SetRed;
  MustTrue(FRender.SPFrameFilled(20, 20, 40, 30, 4), 'SPFrameFilled');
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

procedure cPrimitivesPixelsTests.TestCirclePixels;
var
  F: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  ClearBlack; SetRed;
  MustTrue(FRender.SPCircleBorder(160, 120, 30), 'SPCircleBorder');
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
  MustTrue(FRender.SPCircleFilled(160, 120, 30), 'SPCircleFilled');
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
  MustTrue(FRender.SPCircleBorder(160, 120, 30), 'circle fill-only border');
  SetBlue;
  MustTrue(FRender.SPCircleFillOnly(160, 120, 30), 'SPCircleFillOnly');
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
  MustTrue(FRender.SPCircleBorder(160, 120, 0.5), 'SPCircleBorder R<1');
  MustTrue(Capture(F), 'capture circle R<1');
  CheckPixel(F, 160, 120, kRedR, kRedG, kRedB, kTol, 'circle R<1 point');
  CheckBounds(F, 160, 120, 160, 120, 'circle R<1 bbox');

  ClearBlack; SetBlue;
  MustTrue(FRender.SPCircleFillOnly(160, 120, 0.5),
    'SPCircleFillOnly R<1');
  MustTrue(Capture(F), 'capture circle fill-only R<1');
  CheckFrameEmpty(F, 'circle fill-only R<1');
end;

procedure cPrimitivesPixelsTests.TestFPCircleRef;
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
  MustTrue(FRender.SPCircleBorder(160, 120, 30), 'SPCircleBorder int');
  MustTrue(Capture(B), 'capture SPCircleBorder int');
  CheckFrameEqual(A, B, 'FPCircleBorder int == SP');

  ClearBlack; SetRed;
  MustTrue(FRender.FPCircleFilled(160, 120, 30), 'FPCircleFilled int');
  MustTrue(Capture(A), 'capture FPCircleFilled int');
  ClearBlack; SetRed;
  MustTrue(FRender.SPCircleFilled(160, 120, 30), 'SPCircleFilled int');
  MustTrue(Capture(B), 'capture SPCircleFilled int');
  CheckFrameEqual(A, B, 'FPCircleFilled int == SP');

  ClearBlack; SetRed;
  MustTrue(FRender.FPCircleFillOnly(160, 120, 30), 'FPCircleFillOnly int');
  MustTrue(Capture(A), 'capture FPCircleFillOnly int');
  ClearBlack; SetRed;
  MustTrue(FRender.SPCircleFillOnly(160, 120, 30), 'SPCircleFillOnly int');
  MustTrue(Capture(B), 'capture SPCircleFillOnly int');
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
  MustTrue(FRender.SPCircleBorder(Xr, Yr, Rr),
    'SPCircleBorder rounded');
  MustTrue(Capture(B), 'capture SPCircleBorder rounded');
  CheckFrameEqual(A, B, 'FPCircleBorder fractional rounding');

  ClearBlack; SetRed;
  MustTrue(FRender.FPCircleFilled(160.4, 120.6, 30.6),
    'FPCircleFilled fractional');
  MustTrue(Capture(A), 'capture FPCircleFilled fractional');
  ClearBlack; SetRed;
  MustTrue(FRender.SPCircleFilled(Xr, Yr, Rr),
    'SPCircleFilled rounded');
  MustTrue(Capture(B), 'capture SPCircleFilled rounded');
  CheckFrameEqual(A, B, 'FPCircleFilled fractional rounding');

  ClearBlack; SetRed;
  MustTrue(FRender.FPCircleFillOnly(160.4, 120.6, 30.6),
    'FPCircleFillOnly fractional');
  MustTrue(Capture(A), 'capture FPCircleFillOnly fractional');
  ClearBlack; SetRed;
  MustTrue(FRender.SPCircleFillOnly(Xr, Yr, Rr),
    'SPCircleFillOnly rounded');
  MustTrue(Capture(B), 'capture SPCircleFillOnly rounded');
  CheckFrameEqual(A, B, 'FPCircleFillOnly fractional rounding');

  // Negative radius and R < 1 follow SPCircle semantics after rounding.
  ClearBlack; SetRed;
  MustTrue(FRender.FPCircleBorder(160, 120, -30), 'FPCircleBorder negative');
  MustTrue(Capture(A), 'capture FPCircleBorder negative');
  ClearBlack; SetRed;
  MustTrue(FRender.SPCircleBorder(160, 120, 30),
    'SPCircleBorder positive');
  MustTrue(Capture(B), 'capture SPCircleBorder positive');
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

procedure cPrimitivesPixelsTests.TestTriangleQuadPolygon;
var
  F: TFrame;
  PArr: TSDLFPointDynArray;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  // Triangle border.
  ClearBlack; SetRed;
  MustTrue(FRender.SPTriangleBorder(60, 20, 100, 20, 80, 60),
    'SPTriangleBorder');
  MustTrue(Capture(F), 'capture triangle border');
  CheckPixel(F, 60, 20, kRedR, kRedG, kRedB, kTol, 'triangle v1');
  CheckPixel(F, 100, 20, kRedR, kRedG, kRedB, kTol, 'triangle v2');
  CheckPixel(F, 80, 60, kRedR, kRedG, kRedB, kTol, 'triangle v3');
  CheckPixel(F, 80, 20, kRedR, kRedG, kRedB, kTol, 'triangle top middle');
  CheckPixel(F, 70, 40, kRedR, kRedG, kRedB, kTol, 'triangle left middle');
  CheckPixel(F, 90, 40, kRedR, kRedG, kRedB, kTol, 'triangle right middle');
  CheckPixel(F, 80, 33, 0, 0, 0, kTol, 'triangle center empty');
  CheckBounds(F, 60, 20, 100, 60, 'triangle border bbox');

  // Triangle filled.
  ClearBlack; SetRed;
  MustTrue(FRender.SPTriangleFilled(60, 20, 100, 20, 80, 60),
    'SPTriangleFilled');
  MustTrue(Capture(F), 'capture triangle filled');
  CheckPixel(F, 80, 33, kRedR, kRedG, kRedB, kTol, 'triangle center');
  CheckPixel(F, 80, 25, kRedR, kRedG, kRedB, kTol, 'triangle inside top');
  CheckPixel(F, 80, 50, kRedR, kRedG, kRedB, kTol, 'triangle inside bottom');
  CheckPixel(F, 59, 20, 0, 0, 0, kTol, 'triangle outside left');
  CheckPixel(F, 101, 20, 0, 0, 0, kTol, 'triangle outside right');
  CheckPixel(F, 80, 61, 0, 0, 0, kTol, 'triangle outside bottom');
  CheckBoundsTol(F, 60, 20, 100, 60, 1, 'triangle filled bbox');

  // Quad border.
  ClearBlack; SetRed;
  MustTrue(FRender.SPQuadBorder(60, 60, 100, 60, 100, 100, 60, 100),
    'SPQuadBorder');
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
  MustTrue(FRender.SPQuadFilled(60, 60, 100, 60, 100, 100, 60, 100),
    'SPQuadFilled');
  MustTrue(Capture(F), 'capture quad filled');
  CheckPixel(F, 80, 80, kRedR, kRedG, kRedB, kTol, 'quad center');
  CheckPixel(F, 70, 70, kRedR, kRedG, kRedB, kTol, 'quad inside');
  CheckPixel(F, 59, 60, 0, 0, 0, kTol, 'quad outside left');
  CheckPixel(F, 101, 60, 0, 0, 0, kTol, 'quad outside right');
  CheckPixel(F, 80, 59, 0, 0, 0, kTol, 'quad outside top');
  CheckPixel(F, 80, 101, 0, 0, 0, kTol, 'quad outside bottom');
  CheckBoundsTol(F, 60, 60, 100, 100, 1, 'quad filled bbox');

  // Polygon border/filled/fill-only.
  SetLength(PArr, 4);
  PArr[0].Init(10, 10);
  PArr[1].Init(50, 10);
  PArr[2].Init(50, 50);
  PArr[3].Init(10, 50);

  ClearBlack; SetRed;
  MustTrue(FRender.SPPolygonBorder(PArr), 'SPPolygonBorder');
  MustTrue(Capture(F), 'capture polygon border');
  CheckPixel(F, 10, 10, kRedR, kRedG, kRedB, kTol, 'polygon corner 1');
  CheckPixel(F, 50, 10, kRedR, kRedG, kRedB, kTol, 'polygon corner 2');
  CheckPixel(F, 50, 50, kRedR, kRedG, kRedB, kTol, 'polygon corner 3');
  CheckPixel(F, 10, 50, kRedR, kRedG, kRedB, kTol, 'polygon corner 4');
  CheckPixel(F, 30, 10, kRedR, kRedG, kRedB, kTol, 'polygon top middle');
  CheckPixel(F, 30, 50, kRedR, kRedG, kRedB, kTol, 'polygon bottom middle');
  CheckPixel(F, 30, 30, 0, 0, 0, kTol, 'polygon center empty');
  CheckBounds(F, 10, 10, 50, 50, 'polygon border bbox');

  ClearBlack; SetRed;
  MustTrue(FRender.SPPolygonFilled(PArr), 'SPPolygonFilled');
  MustTrue(Capture(F), 'capture polygon filled');
  CheckPixel(F, 30, 30, kRedR, kRedG, kRedB, kTol, 'polygon center');
  CheckPixel(F, 20, 20, kRedR, kRedG, kRedB, kTol, 'polygon inside');
  CheckPixel(F, 9, 10, 0, 0, 0, kTol, 'polygon outside left');
  CheckPixel(F, 51, 10, 0, 0, 0, kTol, 'polygon outside right');
  CheckPixel(F, 30, 9, 0, 0, 0, kTol, 'polygon outside top');
  CheckPixel(F, 30, 51, 0, 0, 0, kTol, 'polygon outside bottom');
  CheckBoundsTol(F, 10, 10, 50, 50, 1, 'polygon filled bbox');

  ClearBlack; SetRed;
  MustTrue(FRender.SPPolygonBorder(PArr), 'polygon fill-only border');
  SetBlue;
  MustTrue(FRender.SPPolygonFillOnly(PArr), 'SPPolygonFillOnly');
  MustTrue(Capture(F), 'capture polygon fill-only');
  CheckPixel(F, 30, 30, kBlueR, kBlueG, kBlueB, kTol,
    'polygon fill-only center');
  CheckPixel(F, 10, 10, kRedR, kRedG, kRedB, kTol,
    'polygon fill-only corner border');
  CheckPixel(F, 30, 10, kRedR, kRedG, kRedB, kTol,
    'polygon fill-only top border');
  CheckPixel(F, 20, 20, kBlueR, kBlueG, kBlueB, kTol,
    'polygon fill-only inside');
end;

procedure cPrimitivesPixelsTests.TestFPLineRef;
var
  A, B: TFrame;
  P1, P2: TSDL_FPoint;
  Seg: TCHXSDLFSegment;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  // FPLine with integer coordinates matches SPLine pixel for pixel.
  CheckFPLineSP(20, 40, 60, 40, 'horizontal');
  CheckFPLineSP(80, 20, 80, 60, 'vertical');
  CheckFPLineSP(10, 10, 20, 20, 'diag45');
  CheckFPLineSP(10, 30, 30, 35, 'shallow');
  CheckFPLineSP(40, 10, 45, 30, 'steep');
  CheckFPLineSP(20, 20, 10, 10, 'reverse');
  CheckFPLineSP(50, 50, 50, 50, 'point');
  CheckFPLineSP(-10, -10, 10, 10, 'negative coords');
  CheckFPLineSP(-5, 50, 5, 50, 'clipping');

  // Full Pixel means finite coordinates are rounded before SPLine.
  ClearBlack; SetRed;
  MustTrue(FRender.FPLine(10.4, 70.4, 20.4, 70.4),
    'FPLine fractional');
  MustTrue(Capture(A), 'capture FPLine fractional');
  ClearBlack; SetRed;
  MustTrue(FRender.SPLine(10, 70, 20, 70), 'SPLine rounded reference');
  MustTrue(Capture(B), 'capture rounded reference');
  CheckFrameEqual(A, B, 'FPLine fractional rounding');

  ClearBlack; SetRed;
  MustTrue(FRender.FPLine(50, 50, 50.49, 50.49), 'FPLine len<1');
  MustTrue(Capture(A), 'capture FPLine len<1');
  CheckPixel(A, 50, 50, kRedR, kRedG, kRedB, kTol, 'FPLine len<1 point');
  MustTrue(CountNonBg(A) = 1, 'FPLine len<1 count');

  // Subpixel offsets are rounded, not preserved as SPLine would.
  ClearBlack; SetRed;
  MustTrue(FRender.FPLine(10.5, 70.5, 20.5, 70.5), 'FPLine subpixel');
  MustTrue(Capture(A), 'capture FPLine subpixel');
  ClearBlack; SetRed;
  MustTrue(FRender.SPLine(10, 70, 20, 70), 'SPLine integer reference');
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

procedure cPrimitivesPixelsTests.TestSPLineRef;
var
  F: TFrame;
  N: Integer;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  ClearBlack; SetRed;
  MustTrue(FRender.SPLine(20, 40, 60, 40), 'SPLine horizontal');
  MustTrue(Capture(F), 'capture horizontal');
  CheckPixel(F, 20, 40, kRedR, kRedG, kRedB, kTol, 'h start');
  CheckPixel(F, 40, 40, kRedR, kRedG, kRedB, kTol, 'h middle');
  CheckPixel(F, 60, 40, kRedR, kRedG, kRedB, kTol, 'h end');
  CheckPixel(F, 19, 40, 0, 0, 0, kTol, 'h before');
  CheckPixel(F, 61, 40, 0, 0, 0, kTol, 'h after');
  CheckPixel(F, 40, 39, 0, 0, 0, kTol, 'h above');
  CheckPixel(F, 40, 41, 0, 0, 0, kTol, 'h below');

  ClearBlack; SetRed;
  MustTrue(FRender.SPLine(80, 20, 80, 60), 'SPLine vertical');
  MustTrue(Capture(F), 'capture vertical');
  CheckPixel(F, 80, 20, kRedR, kRedG, kRedB, kTol, 'v start');
  CheckPixel(F, 80, 40, kRedR, kRedG, kRedB, kTol, 'v middle');
  CheckPixel(F, 80, 60, kRedR, kRedG, kRedB, kTol, 'v end');
  CheckPixel(F, 80, 19, 0, 0, 0, kTol, 'v before');
  CheckPixel(F, 80, 61, 0, 0, 0, kTol, 'v after');
  CheckPixel(F, 79, 40, 0, 0, 0, kTol, 'v left');
  CheckPixel(F, 81, 40, 0, 0, 0, kTol, 'v right');

  ClearBlack; SetRed;
  MustTrue(FRender.SPLine(10, 10, 20, 20), 'SPLine diag45');
  MustTrue(Capture(F), 'capture diag45');
  CheckPixel(F, 10, 10, kRedR, kRedG, kRedB, kTol, 'd45 start');
  CheckPixel(F, 15, 15, kRedR, kRedG, kRedB, kTol, 'd45 middle');
  CheckPixel(F, 20, 20, kRedR, kRedG, kRedB, kTol, 'd45 end');
  N := CountNonBg(F);
  MustTrue(N = 11, Format('d45: expected 11 pixels, got %d', [N]));
  CheckBounds(F, 10, 10, 20, 20, 'd45 bbox');

  ClearBlack; SetRed;
  MustTrue(FRender.SPLine(10, 30, 30, 35), 'SPLine shallow');
  MustTrue(Capture(F), 'capture shallow');
  CheckPixel(F, 10, 30, kRedR, kRedG, kRedB, kTol, 'shallow start');
  CheckPixel(F, 30, 35, kRedR, kRedG, kRedB, kTol, 'shallow end');
  N := CountNonBg(F);
  MustTrue(N = 21, Format('shallow: expected 21 pixels, got %d', [N]));
  CheckBounds(F, 10, 30, 30, 35, 'shallow bbox');

  ClearBlack; SetRed;
  MustTrue(FRender.SPLine(40, 10, 45, 30), 'SPLine steep');
  MustTrue(Capture(F), 'capture steep');
  CheckPixel(F, 40, 10, kRedR, kRedG, kRedB, kTol, 'steep start');
  CheckPixel(F, 45, 30, kRedR, kRedG, kRedB, kTol, 'steep end');
  N := CountNonBg(F);
  MustTrue(N = 21, Format('steep: expected 21 pixels, got %d', [N]));
  CheckBounds(F, 40, 10, 45, 30, 'steep bbox');

  ClearBlack; SetRed;
  MustTrue(FRender.SPLine(20, 20, 10, 10), 'SPLine negative');
  MustTrue(Capture(F), 'capture negative');
  CheckPixel(F, 20, 20, kRedR, kRedG, kRedB, kTol, 'neg start');
  CheckPixel(F, 10, 10, kRedR, kRedG, kRedB, kTol, 'neg end');
  N := CountNonBg(F);
  MustTrue(N = 11, Format('neg: expected 11 pixels, got %d', [N]));

  ClearBlack; SetRed;
  MustTrue(FRender.SPLine(50, 50, 50.5, 50.5), 'SPLine len<1');
  MustTrue(Capture(F), 'capture len<1');
  CheckPixel(F, 50, 50, kRedR, kRedG, kRedB, kTol, 'len<1 point');
  N := CountNonBg(F);
  MustTrue(N = 1, Format('len<1: expected 1 pixel, got %d', [N]));

  ClearBlack; SetRed;
  MustTrue(FRender.SPLine(10.5, 70.5, 20.5, 70.5), 'SPLine frac horiz');
  MustTrue(Capture(F), 'capture frac horiz');
  CheckPixel(F, 10, 70, kRedR, kRedG, kRedB, kTol, 'frac h start');
  CheckPixel(F, 20, 70, kRedR, kRedG, kRedB, kTol, 'frac h end');
  CheckBoundsTol(F, 10, 70, 21, 70, 1, 'frac h bbox');

  // Length 1: two pixels.
  ClearBlack; SetRed;
  MustTrue(FRender.SPLine(100, 100, 101, 100), 'SPLine len1');
  MustTrue(Capture(F), 'capture len1');
  CheckPixel(F, 100, 100, kRedR, kRedG, kRedB, kTol, 'len1 start');
  CheckPixel(F, 101, 100, kRedR, kRedG, kRedB, kTol, 'len1 end');
  MustTrue(CountNonBg(F) = 2, 'len1 count');

  // Negative coordinates.
  ClearBlack; SetRed;
  MustTrue(FRender.SPLine(-10, -10, 10, 10), 'SPLine neg coords');
  MustTrue(Capture(F), 'capture neg coords');
  CheckPixel(F, 0, 0, kRedR, kRedG, kRedB, kTol, 'neg coords origin');
  CheckPixel(F, 10, 10, kRedR, kRedG, kRedB, kTol, 'neg coords end');

  // Clipping: partially offscreen.
  ClearBlack; SetRed;
  MustTrue(FRender.SPLine(-5, 50, 5, 50), 'SPLine clip');
  MustTrue(Capture(F), 'capture clip');
  CheckPixel(F, 0, 50, kRedR, kRedG, kRedB, kTol, 'clip left edge');
  CheckPixel(F, 5, 50, kRedR, kRedG, kRedB, kTol, 'clip end');
  CheckPixel(F, 6, 50, 0, 0, 0, kTol, 'clip after end');
end;

procedure cPrimitivesPixelsTests.TestSPLinesRef;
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
  MustTrue(FRender.SPLines(PArr), 'SPLines alpha');
  MustTrue(Capture(F), 'capture splines alpha');
  CheckPixel(F, 20, 10, 128, 0, 0, kAlphaTol, 'shared vertex once');

  SetLength(PArr, 2);
  PArr[0].Init(30, 30);
  PArr[1].Init(40, 40);
  ClearBlack; SetRed;
  MustTrue(FRender.SPLines(PArr), 'SPLines diag');
  MustTrue(Capture(F), 'capture splines diag');
  CheckPixel(F, 30, 30, kRedR, kRedG, kRedB, kTol, 'splines diag start');
  CheckPixel(F, 35, 35, kRedR, kRedG, kRedB, kTol, 'splines diag mid');
  CheckPixel(F, 40, 40, kRedR, kRedG, kRedB, kTol, 'splines diag end');
  MustTrue(CountNonBg(F) = 11, 'splines diag count');

  ClearBlack; SetRed;
  MustTrue(FRender.SPLineMirrorH(5, 0, 10, 5, 100), 'SPLineMirrorH');
  MustTrue(Capture(F), 'capture mirrorH');
  CheckPixel(F, 95, 0, kRedR, kRedG, kRedB, kTol, 'mirrorH left start');
  CheckPixel(F, 105, 0, kRedR, kRedG, kRedB, kTol, 'mirrorH right start');

  ClearBlack; SetRed;
  MustTrue(FRender.SPLineMirrorV(0, 5, 5, 10, 100), 'SPLineMirrorV');
  MustTrue(Capture(F), 'capture mirrorV');
  CheckPixel(F, 0, 95, kRedR, kRedG, kRedB, kTol, 'mirrorV top start');
  CheckPixel(F, 0, 105, kRedR, kRedG, kRedB, kTol, 'mirrorV bottom start');

  ClearBlack; SetRed;
  MustTrue(FRender.SPLineMirrorHV(5, 5, 10, 10, 100, 100), 'SPLineMirrorHV');
  MustTrue(Capture(F), 'capture mirrorHV');
  CheckPixel(F, 95, 95, kRedR, kRedG, kRedB, kTol, 'mirrorHV tl start');
  CheckPixel(F, 105, 95, kRedR, kRedG, kRedB, kTol, 'mirrorHV tr start');
  CheckPixel(F, 95, 105, kRedR, kRedG, kRedB, kTol, 'mirrorHV bl start');
  CheckPixel(F, 105, 105, kRedR, kRedG, kRedB, kTol, 'mirrorHV br start');
end;

procedure cPrimitivesPixelsTests.TestFPRectRef;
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
  MustTrue(FRender.SPRectFilled(10, 10, 20, 20), 'SPRectFilled int');
  MustTrue(Capture(B), 'capture SPRectFilled int');
  CheckFrameEqual(A, B, 'FPRectFilled integer == SPRectFilled');

  ClearBlack; SetRed;
  MustTrue(FRender.FPRectBorder(10, 10, 20, 20), 'FPRectBorder int');
  MustTrue(Capture(A), 'capture FPRectBorder int');
  ClearBlack; SetRed;
  MustTrue(FRender.SPRectBorder(10, 10, 20, 20), 'SPRectBorder int');
  MustTrue(Capture(B), 'capture SPRectBorder int');
  CheckFrameEqual(A, B, 'FPRectBorder integer == SPRectBorder');

  ClearBlack; SetRed;
  MustTrue(FRender.FPRectFillOnly(10, 10, 20, 20), 'FPRectFillOnly int');
  MustTrue(Capture(A), 'capture FPRectFillOnly int');
  ClearBlack; SetRed;
  MustTrue(FRender.SPRectFillOnly(10, 10, 20, 20), 'SPRectFillOnly int');
  MustTrue(Capture(B), 'capture SPRectFillOnly int');
  CheckFrameEqual(A, B, 'FPRectFillOnly integer == SPRectFillOnly');

  ClearBlack;
  MustTrue(FRender.FPRect(10, 10, 20, 20,
    SDLFColor(1, 0, 0, 0.5), SDLFColor(0, 0, 1, 0.5)), 'FPRect int');
  MustTrue(Capture(A), 'capture FPRect int');
  ClearBlack;
  MustTrue(FRender.SPRect(10, 10, 20, 20,
    SDLFColor(1, 0, 0, 0.5), SDLFColor(0, 0, 1, 0.5)), 'SPRect int');
  MustTrue(Capture(B), 'capture SPRect int');
  CheckFrameEqual(A, B, 'FPRect integer == SPRect');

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
  MustTrue(FRender.SPRectBorder(RoundedX, RoundedY,
    RoundedRight - RoundedX, RoundedBottom - RoundedY),
    'SPRectBorder rounded');
  MustTrue(Capture(B), 'capture SPRectBorder rounded');
  CheckFrameEqual(A, B, 'FPRectBorder rounded edges');

  ClearBlack; SetRed;
  MustTrue(FRender.FPRectFillOnly(10.4, 10.4, 10.4, 10.4),
    'FPRectFillOnly frac');
  MustTrue(Capture(A), 'capture FPRectFillOnly frac');
  ClearBlack; SetRed;
  MustTrue(FRender.SPRectFillOnly(RoundedX, RoundedY,
    RoundedRight - RoundedX, RoundedBottom - RoundedY),
    'SPRectFillOnly rounded');
  MustTrue(Capture(B), 'capture SPRectFillOnly rounded');
  CheckFrameEqual(A, B, 'FPRectFillOnly rounded edges');

  ClearBlack;
  MustTrue(FRender.FPRect(10.4, 10.4, 10.4, 10.4,
    SDLFColor(1, 0, 0, 0.5), SDLFColor(0, 0, 1, 0.5)), 'FPRect frac');
  MustTrue(Capture(A), 'capture FPRect frac');
  ClearBlack;
  MustTrue(FRender.SPRect(RoundedX, RoundedY,
    RoundedRight - RoundedX, RoundedBottom - RoundedY,
    SDLFColor(1, 0, 0, 0.5), SDLFColor(0, 0, 1, 0.5)), 'SPRect rounded');
  MustTrue(Capture(B), 'capture SPRect rounded');
  CheckFrameEqual(A, B, 'FPRect rounded edges');

  // No corner double-alpha, and no drawing outside render bounds.
  ClearBlack;
  MustTrue(FRender.SetDrawColor(1, 0, 0, 0.5), 'FPRect alpha');
  MustTrue(FRender.FPRectBorder(10, 10, 20, 20), 'FPRectBorder alpha');
  MustTrue(Capture(A), 'capture FPRectBorder alpha');
  CheckPixel(A, 10, 10, 128, 0, 0, kAlphaTol, 'FPRect corner once');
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
  MustTrue(CountNonBg(A) = 4, 'FPRectBorder 2x2 count');
  ClearBlack; SetRed;
  MustTrue(FRender.FPRectFillOnly(10, 10, 2, 2), 'FPRectFillOnly 2x2');
  MustTrue(Capture(A), 'capture FPRectFillOnly 2x2');
  MustTrue(CountNonBg(A) = 0, 'FPRectFillOnly 2x2 empty');
end;

procedure cPrimitivesPixelsTests.TestSPRectRef;
var
  F, G: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  ClearBlack; SetRed;
  MustTrue(FRender.SPRectBorder(10, 10, 20, 20), 'SPRectBorder int');
  MustTrue(Capture(F), 'capture rect border int');
  CheckPixel(F, 10, 10, kRedR, kRedG, kRedB, kTol, 'rb tl');
  CheckPixel(F, 29, 29, kRedR, kRedG, kRedB, kTol, 'rb br');
  CheckPixel(F, 20, 20, 0, 0, 0, kTol, 'rb center');
  CheckBounds(F, 10, 10, 29, 29, 'rb bbox');

  ClearBlack; SetRed;
  MustTrue(FRender.SPRectBorder(10, 10, 1, 20), 'SPRectBorder W<2');
  MustTrue(Capture(F), 'capture rb W<2');
  CheckPixel(F, 10, 10, kRedR, kRedG, kRedB, kTol, 'rb W<2 tl');
  CheckPixel(F, 10, 29, kRedR, kRedG, kRedB, kTol, 'rb W<2 bl');
  CheckBounds(F, 10, 10, 10, 29, 'rb W<2 bbox');

  ClearBlack; SetRed;
  MustTrue(FRender.SPRectFilled(30, 30, -20, -20), 'SPRectFilled neg');
  MustTrue(Capture(F), 'capture rect neg');
  CheckBounds(F, 10, 10, 29, 29, 'rect neg bbox');

  ClearBlack; SetRed;
  MustTrue(FRender.SPRectFilled(10.5, 10.5, 10, 10), 'SPRectFilled frac');
  MustTrue(Capture(F), 'capture rect frac');
  CheckPixel(F, 10, 10, kRedR, kRedG, kRedB, kTol, 'rect frac tl');
  CheckPixel(F, 19, 19, kRedR, kRedG, kRedB, kTol, 'rect frac inside br');
  CheckBoundsTol(F, 10, 10, 20, 20, 1, 'rect frac bbox');

  ClearBlack;
  MustTrue(FRender.SPRect(50, 50, 20, 20,
    SDLFColor(1, 0, 0, 0.5), SDLFColor(0, 0, 1, 0.5)), 'SPRect colors');
  MustTrue(Capture(F), 'capture SPRect colors');
  CheckPixel(F, 50, 50, 128, 0, 0, kAlphaTol, 'SPRect corner border');
  CheckPixel(F, 60, 60, 0, 0, 128, kAlphaTol, 'SPRect fill center');

  // W/H 0,1,2.
  ClearBlack; SetRed;
  MustTrue(FRender.SPRectFilled(10, 10, 0, 10), 'SPRectFilled W0');
  MustTrue(Capture(F), 'capture W0');
  MustTrue(CountNonBg(F) = 0, 'W0 empty');

  ClearBlack; SetRed;
  MustTrue(FRender.SPRectFilled(10, 10, 1, 1), 'SPRectFilled 1x1');
  MustTrue(Capture(F), 'capture 1x1');
  CheckPixel(F, 10, 10, kRedR, kRedG, kRedB, kTol, '1x1 pixel');
  MustTrue(CountNonBg(F) = 1, '1x1 count');

  ClearBlack; SetRed;
  MustTrue(FRender.SPRectBorder(10, 10, 2, 2), 'SPRectBorder 2x2');
  MustTrue(Capture(F), 'capture 2x2');
  CheckPixel(F, 10, 10, kRedR, kRedG, kRedB, kTol, '2x2 tl');
  CheckPixel(F, 11, 11, kRedR, kRedG, kRedB, kTol, '2x2 br');
  MustTrue(CountNonBg(F) = 4, '2x2 count');

  // SPRect* are simple wrappers with exactly the same pixels as Rect*.
  ClearBlack; SetRed;
  MustTrue(FRender.RectBorder(10.4, 10.4, 10.4, 10.4), 'RectBorder ref');
  MustTrue(Capture(F), 'capture RectBorder ref');
  ClearBlack; SetRed;
  MustTrue(FRender.SPRectBorder(10.4, 10.4, 10.4, 10.4),
    'SPRectBorder wrapper');
  MustTrue(Capture(G), 'capture SPRectBorder wrapper');
  CheckFrameEqual(F, G, 'SPRectBorder == RectBorder');

  ClearBlack; SetRed;
  MustTrue(FRender.RectFilled(10.4, 10.4, 10.4, 10.4), 'RectFilled ref');
  MustTrue(Capture(F), 'capture RectFilled ref');
  ClearBlack; SetRed;
  MustTrue(FRender.SPRectFilled(10.4, 10.4, 10.4, 10.4),
    'SPRectFilled wrapper');
  MustTrue(Capture(G), 'capture SPRectFilled wrapper');
  CheckFrameEqual(F, G, 'SPRectFilled == RectFilled');

  ClearBlack; SetRed;
  MustTrue(FRender.RectFillOnly(10.4, 10.4, 10.4, 10.4),
    'RectFillOnly ref');
  MustTrue(Capture(F), 'capture RectFillOnly ref');
  ClearBlack; SetRed;
  MustTrue(FRender.SPRectFillOnly(10.4, 10.4, 10.4, 10.4),
    'SPRectFillOnly wrapper');
  MustTrue(Capture(G), 'capture SPRectFillOnly wrapper');
  CheckFrameEqual(F, G, 'SPRectFillOnly == RectFillOnly');

  ClearBlack;
  MustTrue(FRender.Rect(10.4, 10.4, 10.4, 10.4,
    SDLFColor(1, 0, 0, 0.5), SDLFColor(0, 0, 1, 0.5)), 'Rect ref');
  MustTrue(Capture(F), 'capture Rect ref');
  ClearBlack;
  MustTrue(FRender.SPRect(10.4, 10.4, 10.4, 10.4,
    SDLFColor(1, 0, 0, 0.5), SDLFColor(0, 0, 1, 0.5)), 'SPRect wrapper');
  MustTrue(Capture(G), 'capture SPRect wrapper');
  CheckFrameEqual(F, G, 'SPRect == Rect');

  // No W/H rounding in SPRect*, subpixel positions preserved, negatives match.
  ClearBlack; SetRed;
  MustTrue(FRender.SPRectFilled(10.4, 10.4, 10.4, 10.4),
    'SPRectFilled no rounding');
  MustTrue(Capture(F), 'capture SPRectFilled no rounding');
  ClearBlack; SetRed;
  MustTrue(FRender.RectFilled(10.4, 10.4, 10.4, 10.4), 'RectFilled raw');
  MustTrue(Capture(G), 'capture RectFilled raw');
  CheckFrameEqual(F, G, 'SPRectFilled no rounding == RectFilled');
  CheckPixel(F, 19, 19, kRedR, kRedG, kRedB, kTol,
    'SPRectFilled subpixel raw W/H');
end;

procedure cPrimitivesPixelsTests.TestFPFrameRef;
var
  A, B: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  // Integer FP and SP frames produce the same pixels.
  ClearBlack; SetRed;
  MustTrue(FRender.FPFrameFilled(20, 20, 40, 30, 4), 'FPFrameFilled B4');
  MustTrue(Capture(A), 'capture FPFrameFilled B4');
  ClearBlack; SetRed;
  MustTrue(FRender.SPFrameFilled(20, 20, 40, 30, 4), 'SPFrameFilled B4');
  MustTrue(Capture(B), 'capture SPFrameFilled B4');
  CheckFrameEqual(A, B, 'FPFrameFilled integer == SPFrameFilled');

  ClearBlack; SetRed;
  MustTrue(FRender.FPFrameBorder(20, 20, 40, 30, 4), 'FPFrameBorder B4');
  MustTrue(Capture(A), 'capture FPFrameBorder B4');
  ClearBlack; SetRed;
  MustTrue(FRender.SPFrameBorder(20, 20, 40, 30, 4), 'SPFrameBorder B4');
  MustTrue(Capture(B), 'capture SPFrameBorder B4');
  CheckFrameEqual(A, B, 'FPFrameBorder integer == SPFrameBorder');

  ClearBlack; SetRed;
  MustTrue(FRender.FPFrameFillOnly(20, 20, 40, 30, 4),
    'FPFrameFillOnly B4');
  MustTrue(Capture(A), 'capture FPFrameFillOnly B4');
  ClearBlack; SetRed;
  MustTrue(FRender.SPFrameFillOnly(20, 20, 40, 30, 4),
    'SPFrameFillOnly B4');
  MustTrue(Capture(B), 'capture SPFrameFillOnly B4');
  CheckFrameEqual(A, B, 'FPFrameFillOnly integer == SPFrameFillOnly');

  ClearBlack;
  MustTrue(FRender.FPFrame(20, 20, 40, 30, 4,
    SDLFColor(1, 0, 0, 0.5), SDLFColor(0, 0, 1, 0.5)), 'FPFrame B4');
  MustTrue(Capture(A), 'capture FPFrame B4');
  ClearBlack;
  MustTrue(FRender.SPFrame(20, 20, 40, 30, 4,
    SDLFColor(1, 0, 0, 0.5), SDLFColor(0, 0, 1, 0.5)), 'SPFrame B4');
  MustTrue(Capture(B), 'capture SPFrame B4');
  CheckFrameEqual(A, B, 'FPFrame integer == SPFrame');

  // No corner receives alpha twice; every corner belongs to one band.
  CheckPixel(A, 20, 20, 128, 0, 0, kAlphaTol, 'FPFrame upper-left corner');
  CheckPixel(A, 59, 20, 128, 0, 0, kAlphaTol, 'FPFrame upper-right corner');
  CheckPixel(A, 59, 49, 128, 0, 0, kAlphaTol, 'FPFrame lower-right corner');
  CheckPixel(A, 20, 49, 128, 0, 0, kAlphaTol, 'FPFrame lower-left corner');

  // Full Pixel geometry, BWidth-wide bands and no X+W/Y+H extension.
  ClearBlack; SetRed;
  MustTrue(FRender.FPFrameFilled(20, 20, 40, 30, 4),
    'FPFrameFilled known B4');
  MustTrue(Capture(A), 'capture FPFrameFilled known B4');
  CheckPixel(A, 20, 20, kRedR, kRedG, kRedB, kTol, 'FPFrame tl');
  CheckPixel(A, 57, 20, kRedR, kRedG, kRedB, kTol, 'FPFrame right top');
  CheckPixel(A, 20, 49, kRedR, kRedG, kRedB, kTol, 'FPFrame left bottom');
  CheckPixel(A, 59, 49, kRedR, kRedG, kRedB, kTol, 'FPFrame br');
  CheckPixel(A, 30, 30, 0, 0, 0, kTol, 'FPFrame hole');
  CheckPixel(A, 60, 20, 0, 0, 0, kTol, 'FPFrame excludes X+W');
  CheckPixel(A, 20, 50, 0, 0, 0, kTol, 'FPFrame excludes Y+H');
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
  MustTrue(FRender.SPFrameFilled(20, 20, 40, 30, 0), 'SPFrameFilled B0');
  MustTrue(Capture(B), 'capture SPFrameFilled B0');
  CheckFrameEqual(A, B, 'FPFrameFilled B0 == SPFrameFilled B0');

  ClearBlack; SetRed;
  MustTrue(FRender.FPFrameFilled(20, 20, 40, 30, -2),
    'FPFrameFilled B-2');
  MustTrue(Capture(A), 'capture FPFrameFilled B-2');
  ClearBlack; SetRed;
  MustTrue(FRender.SPFrameFilled(20, 20, 40, 30, -2),
    'SPFrameFilled B-2');
  MustTrue(Capture(B), 'capture SPFrameFilled B-2');
  CheckFrameEqual(A, B, 'FPFrameFilled B-2 == SPFrameFilled B-2');

  ClearBlack; SetRed;
  MustTrue(FRender.FPFrameFilled(20, 20, 40, 30, 20),
    'FPFrameFilled large BWidth');
  MustTrue(Capture(A), 'capture FPFrameFilled large BWidth');
  ClearBlack; SetRed;
  MustTrue(FRender.SPFrameFilled(20, 20, 40, 30, 20),
    'SPFrameFilled large BWidth');
  MustTrue(Capture(B), 'capture SPFrameFilled large BWidth');
  CheckFrameEqual(A, B, 'FPFrameFilled large == SPFrameFilled large');

  ClearBlack; SetRed;
  MustTrue(FRender.FPFrameFillOnly(20, 20, 40, 30, 2),
    'FPFrameFillOnly B2');
  MustTrue(Capture(A), 'capture FPFrameFillOnly B2');
  MustTrue(CountNonBg(A) = 0, 'FPFrameFillOnly B2 empty');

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
  CheckPixel(B, 20, 20, kRedR, kRedG, kRedB, kTol, 'FP sides outer tl');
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

procedure cPrimitivesPixelsTests.TestFrameWidthsRef;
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
  MustTrue(FRender.SPFrameFilled(20, 20, 40, 30, 2, 4),
    'SPFrameFilled WH');
  MustTrue(Capture(B), 'capture SPFrameFilled WH');
  CheckFrameEqual(A, B, 'FrameFilled WH == SPFrameFilled WH');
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
  CheckPixel(A, 20, 20, kRedR, kRedG, kRedB, kTol, 'LTRB top upper-left');
  CheckPixel(A, 56, 20, kRedR, kRedG, kRedB, kTol, 'LTRB right upper-right');
  CheckPixel(A, 58, 49, kRedR, kRedG, kRedB, kTol, 'LTRB bottom lower-right');
  CheckPixel(A, 20, 24, kRedR, kRedG, kRedB, kTol, 'LTRB left lower-left');
  CheckPixel(A, 30, 30, 0, 0, 0, kTol, 'LTRB hole');
  ClearBlack; SetRed;
  MustTrue(FRender.SPFrameFilled(SDLFRect(20, 20, 40, 30),
    2, 3, 4, 5), 'SPFrameFilled LTRB');
  MustTrue(Capture(B), 'capture SPFrameFilled LTRB');
  CheckFrameEqual(A, B, 'FrameFilled LTRB == SPFrameFilled LTRB');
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
  CheckPixel(A, 20, 20, kRedR, kRedG, kRedB, kTol, 'WH border outer tl');
  CheckPixel(A, 59, 49, kRedR, kRedG, kRedB, kTol, 'WH border outer br');
  CheckPixel(A, 21, 23, kRedR, kRedG, kRedB, kTol, 'WH border inner tl');
  CheckPixel(A, 30, 30, 0, 0, 0, kTol, 'WH border hole');
  ClearBlack; SetRed;
  MustTrue(FRender.SPFrameBorder(20, 20, 40, 30, 2, 4),
    'SPFrameBorder WH');
  MustTrue(Capture(B), 'capture SPFrameBorder WH');
  CheckFrameEqual(A, B, 'FrameBorder WH == SPFrameBorder WH');

  ClearBlack; SetRed;
  MustTrue(FRender.FrameFillOnly(20, 20, 40, 30, 4, 6),
    'FrameFillOnly WH');
  MustTrue(Capture(A), 'capture FrameFillOnly WH');
  ClearBlack; SetRed;
  MustTrue(FRender.SPFrameFillOnly(20, 20, 40, 30, 4, 6),
    'SPFrameFillOnly WH');
  MustTrue(Capture(B), 'capture SPFrameFillOnly WH');
  CheckFrameEqual(A, B, 'FrameFillOnly WH == SPFrameFillOnly WH');
  CheckPixel(A, 20, 20, 0, 0, 0, kTol, 'WH fill-only excludes outer tl');

  // Full Frame with different colors/color stack and asymmetric widths.
  ClearBlack;
  MustTrue(FRender.Frame(20, 20, 40, 30, 4, 6,
    SDLFColor(1, 0, 0, 0.5), SDLFColor(0, 0, 1, 0.5)),
    'Frame WH colors');
  MustTrue(Capture(A), 'capture Frame WH colors');
  ClearBlack;
  MustTrue(FRender.SPFrame(20, 20, 40, 30, 4, 6,
    SDLFColor(1, 0, 0, 0.5), SDLFColor(0, 0, 1, 0.5)),
    'SPFrame WH colors');
  MustTrue(Capture(B), 'capture SPFrame WH colors');
  CheckFrameEqual(A, B, 'Frame WH colors == SPFrame WH colors');
end;

procedure cPrimitivesPixelsTests.TestSPFrameRef;
var
  F, G: TFrame;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  ClearBlack; SetRed;
  MustTrue(FRender.SPFrameFilled(20, 20, 40, 30, 4), 'SPFrameFilled B4');
  MustTrue(Capture(F), 'capture frame B4');
  CheckPixel(F, 20, 20, kRedR, kRedG, kRedB, kTol, 'frame tl');
  CheckPixel(F, 40, 40, 0, 0, 0, kTol, 'frame hole');
  CheckBounds(F, 20, 20, 59, 49, 'frame B4 bbox');

  ClearBlack; SetRed;
  MustTrue(FRender.SPFrameBorder(20, 20, 20, 20, 0), 'SPFrameBorder B0');
  MustTrue(Capture(F), 'capture frame border B0');
  MustTrue(CountNonBg(F) = 0, 'frame border B0 empty');

  ClearBlack; SetRed;
  MustTrue(FRender.SPFrameFilled(20, 20, 20, 20, 0), 'SPFrameFilled B0');
  MustTrue(Capture(F), 'capture frame filled B0');
  MustTrue(CountNonBg(F) = 0, 'frame filled B0 empty');

  // BWidth=1 draws the 1px bands directly.
  ClearBlack; SetRed;
  MustTrue(FRender.SPFrameBorder(20, 20, 20, 20, 1), 'SPFrameBorder B1');
  MustTrue(Capture(F), 'capture frame border B1');
  CheckPixel(F, 20, 20, kRedR, kRedG, kRedB, kTol, 'frame B1 tl');
  CheckPixel(F, 39, 39, kRedR, kRedG, kRedB, kTol, 'frame B1 br');
  CheckPixel(F, 30, 30, 0, 0, 0, kTol, 'frame B1 center');
  CheckBounds(F, 20, 20, 39, 39, 'frame B1 bbox');

  // BWidth=2 draws the two adjacent 1px rectangle borders.
  ClearBlack; SetRed;
  MustTrue(FRender.SPFrameBorder(20, 20, 20, 20, 2), 'SPFrameBorder B2');
  MustTrue(Capture(F), 'capture frame border B2');
  CheckPixel(F, 20, 20, kRedR, kRedG, kRedB, kTol, 'frame B2 outer tl');
  CheckPixel(F, 21, 21, kRedR, kRedG, kRedB, kTol, 'frame B2 inner tl');
  CheckPixel(F, 22, 22, 0, 0, 0, kTol, 'frame B2 inner gap');
  CheckPixel(F, 38, 38, kRedR, kRedG, kRedB, kTol, 'frame B2 inner br');
  CheckPixel(F, 39, 39, kRedR, kRedG, kRedB, kTol, 'frame B2 outer br');
  CheckBounds(F, 20, 20, 39, 39, 'frame B2 bbox');

  // The inner border is the last pixel of the BWidth-wide band.
  ClearBlack; SetRed;
  MustTrue(FRender.SPFrameBorder(20, 20, 40, 30, 4), 'SPFrameBorder B4');
  MustTrue(Capture(F), 'capture frame border B4');
  CheckPixel(F, 20, 20, kRedR, kRedG, kRedB, kTol, 'frame B4 outer tl');
  CheckPixel(F, 23, 23, kRedR, kRedG, kRedB, kTol, 'frame B4 inner tl');
  CheckPixel(F, 22, 22, 0, 0, 0, kTol, 'frame B4 band gap');
  CheckPixel(F, 56, 46, kRedR, kRedG, kRedB, kTol, 'frame B4 inner br');
  CheckPixel(F, 59, 49, kRedR, kRedG, kRedB, kTol, 'frame B4 outer br');
  CheckPixel(F, 30, 30, 0, 0, 0, kTol, 'frame B4 hole');
  CheckBounds(F, 20, 20, 59, 49, 'frame B4 bbox');

  // Negative border widths are passed through to FrameFilled.
  ClearBlack; SetRed;
  MustTrue(FRender.SPFrameBorder(40, 40, 20, 20, -2), 'SPFrameBorder B-2');
  MustTrue(Capture(F), 'capture frame border B-2');
  ClearBlack; SetRed;
  MustTrue(FRender.FrameFilled(40, 40, 20, 20, -2), 'FrameFilled B-2');
  MustTrue(Capture(G), 'capture default frame filled B-2');
  CheckFrameEqual(F, G, 'SPFrameBorder B-2 == FrameFilled');

  // Negative widths are passed through unchanged; SP just delegates.
  ClearBlack; SetRed;
  MustTrue(FRender.SPFrameFilled(40, 40, 20, 20, -2), 'SPFrameFilled B-2');
  MustTrue(Capture(F), 'capture frame filled B-2');
  ClearBlack; SetRed;
  MustTrue(FRender.FrameFilled(40, 40, 20, 20, -2), 'FrameFilled B-2');
  MustTrue(Capture(G), 'capture default frame filled B-2');
  CheckFrameEqual(F, G, 'SPFrameFilled B-2 == FrameFilled');

  // Fill-only widths <= 2 leave no interior to paint.
  ClearBlack; SetRed;
  MustTrue(FRender.SPFrameFillOnly(40, 40, 20, 20, -2), 'SPFrameFillOnly B-2');
  MustTrue(Capture(F), 'capture frame fillonly B-2');
  MustTrue(CountNonBg(F) = 0, 'frame fo B-2 empty');

  ClearBlack; SetRed;
  MustTrue(FRender.SPFrameFillOnly(40, 40, 20, 20, -3), 'SPFrameFillOnly B-3');
  MustTrue(Capture(F), 'capture frame fillonly B-3');
  MustTrue(CountNonBg(F) = 0, 'frame fo B-3 empty');

  ClearBlack; SetRed;
  MustTrue(FRender.SPFrameBorder(20, 20, 20, 20, 10), 'SPFrameBorder big');
  MustTrue(Capture(F), 'capture frame big');
  CheckPixel(F, 20, 20, kRedR, kRedG, kRedB, kTol, 'frame big outer tl');
  CheckPixel(F, 39, 39, kRedR, kRedG, kRedB, kTol, 'frame big outer br');
  CheckPixel(F, 30, 30, kRedR, kRedG, kRedB, kTol, 'frame big inner br');
  CheckBounds(F, 20, 20, 39, 39, 'frame big bbox');

  ClearBlack; SetRed;
  MustTrue(FRender.SPFrameFillOnly(20, 20, 20, 20, 2), 'SPFrameFillOnly B2');
  MustTrue(Capture(F), 'capture frame fo B2');
  MustTrue(CountNonBg(F) = 0, 'frame fo B2 empty');

  // BWidth=3 leaves a 1px interior between the two borders.
  ClearBlack; SetRed;
  MustTrue(FRender.SPFrameFillOnly(20, 20, 20, 20, 3), 'SPFrameFillOnly B3');
  MustTrue(Capture(F), 'capture frame fo B3');
  CheckPixel(F, 21, 21, kRedR, kRedG, kRedB, kTol, 'frame fo B3 inner tl');
  CheckPixel(F, 38, 38, kRedR, kRedG, kRedB, kTol, 'frame fo B3 inner br');
  CheckPixel(F, 30, 30, 0, 0, 0, kTol, 'frame fo B3 center');
  CheckBounds(F, 21, 21, 38, 38, 'frame fo B3 bbox');

  // Frame reconstructs the full band from border + fill-only colors.
  ClearBlack;
  MustTrue(FRender.SPFrame(20, 20, 40, 30, 4,
    SDLFColor(1, 0, 0, 1), SDLFColor(0, 0, 1, 1)), 'SPFrame B4 colors');
  MustTrue(Capture(F), 'capture frame B4 colors');
  CheckPixel(F, 20, 20, kRedR, kRedG, kRedB, kTol, 'frame colors outer tl');
  CheckPixel(F, 21, 21, 0, 0, 255, kTol, 'frame colors fill tl');
  CheckPixel(F, 23, 23, kRedR, kRedG, kRedB, kTol, 'frame colors inner tl');
  CheckPixel(F, 24, 24, 0, 0, 0, kTol, 'frame colors hole');
  CheckPixel(F, 59, 49, kRedR, kRedG, kRedB, kTol, 'frame colors outer br');
end;

{
  Main program
}

var
  MainTest: cPrimitivesPixelsTests;
  JSONWriter: cCHXTWJSON;

begin
  SDL_SetAppMetadata('TestPrimitivesPixels', '1.0',
    'com.chixpy.TestPrimitivesPixels');
  MainTest := cPrimitivesPixelsTests.Create('CHXSDL3 primitive pixel tests');
  try
    MainTest.AddWriter(cCHXTWConsole);
    AddJSONWriter(MainTest, 'TestPrimitivesPixels', JSONWriter);

    if GetEnvironmentVariable('CHX_RUN_SPREF') <> '' then
    begin
      // Phase 0 reference tests: run only SP ref cases.
      MainTest.SetCaseEnabled('TestEllipseBorder', False);
      MainTest.SetCaseEnabled('TestEllipseFilled', False);
      MainTest.SetCaseEnabled('TestEllipseFillOnly', False);
      MainTest.SetCaseEnabled('TestEllipseSymmetry', False);
      MainTest.SetCaseEnabled('TestEllipseExtremeRatios', False);
      MainTest.SetCaseEnabled('TestEllipseDegenerate', False);
      MainTest.SetCaseEnabled('TestEllipseNegativeRadii', False);
      MainTest.SetCaseEnabled('TestEllipseInRect', False);
      MainTest.SetCaseEnabled('TestEllipseAlpha', False);
      MainTest.SetCaseEnabled('TestEllipseClipping', False);
      MainTest.SetCaseEnabled('TestEllipseColors', False);
      MainTest.SetCaseEnabled('TestFPvsSP', False);
      MainTest.SetCaseEnabled('TestPointAndLine', False);
      MainTest.SetCaseEnabled('TestFPMirrorRef', False);
      MainTest.SetCaseEnabled('TestRectAndFrame', False);
      MainTest.SetCaseEnabled('TestCirclePixels', False);
      MainTest.SetCaseEnabled('TestFPCircleRef', False);
      MainTest.SetCaseEnabled('TestTriangleQuadPolygon', False);
      MainTest.SetCaseEnabled('TestFPLineRef', False);
      MainTest.SetCaseEnabled('TestFPRectRef', False);
      MainTest.SetCaseEnabled('TestFPFrameRef', False);
      MainTest.SetCaseEnabled('TestFrameWidthsRef', False);
      MainTest.SetCaseEnabled('TestSPLineRef', True);
      MainTest.SetCaseEnabled('TestSPLinesRef', True);
      MainTest.SetCaseEnabled('TestSPRectRef', True);
      MainTest.SetCaseEnabled('TestSPFrameRef', True);
    end
    else
    begin
      // Reference tests are targets for the SP line/rect/frame RoadMap.
      // SP line/rect/frame reference tests now pass and run by default.
      MainTest.SetCaseEnabled('TestFPLineRef', True);
      MainTest.SetCaseEnabled('TestFPRectRef', True);
      MainTest.SetCaseEnabled('TestFPFrameRef', True);
      MainTest.SetCaseEnabled('TestFrameWidthsRef', True);
      MainTest.SetCaseEnabled('TestSPLineRef', True);
      MainTest.SetCaseEnabled('TestSPLinesRef', True);
      MainTest.SetCaseEnabled('TestSPRectRef', True);
      MainTest.SetCaseEnabled('TestSPFrameRef', True);
    end;

    ExitCode := MainTest.RunAllCases;
    CheckJSONSaveError(JSONWriter, ExitCode);
  finally
    MainTest.Free;
  end;
end.
