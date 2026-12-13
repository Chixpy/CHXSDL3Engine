unit uPrimPixelBase;
{< Common base for CHXSDL3 renderer primitive pixel tests. }
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

interface

uses
  SysUtils, Classes, CTypes, Math, SDL3,
  uCHXSDL3TypeHelpers,
  ucCHXSDL3Renderer,
  ucCHXTestGroup;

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

  { cPrimPixelTestBase }

  cPrimPixelTestBase = class(cCHXTestGroup)
  protected
    FWindow: PSDL_Window;
    FRender: cCHXSDL3Renderer;

    procedure DoGroupStart; override;
    procedure DoGroupEnd; override;
    procedure ClearBlack;
    procedure SetRed;
    procedure SetGreen;
    procedure SetBlue;
    function Capture(out Frame: TFrame): Boolean;
    function ReadPixel(const Frame: TFrame;
      const X, Y: Integer; out R, G, B, A: Byte): Boolean;
    procedure CheckPixel(const Frame: TFrame;
      const X, Y: Integer; const ExpR, ExpG, ExpB, Tol: Integer;
      const Msg: String);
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
    function CompareFrames(const A, B: TFrame;
      out Diff: Integer): Boolean;
    procedure CheckFrameEqual(const A, B: TFrame;
      const Msg: String);
    procedure CheckFrameNotEqual(const A, B: TFrame;
      const Msg: String);
    procedure CheckFrameEmpty(const Frame: TFrame;
      const Msg: String);
    function MirrorFrameH(const Src: TFrame;
      const Cx: Integer): TFrame;
    function MirrorFrameV(const Src: TFrame;
      const Cy: Integer): TFrame;
  end;

implementation

procedure cPrimPixelTestBase.DoGroupStart;
var
  Raw: PSDL_Renderer;
begin
  inherited DoGroupStart;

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

procedure cPrimPixelTestBase.DoGroupEnd;
begin
  FreeAndNil(FRender);
  if FWindow <> nil then
  begin
    SDL_DestroyWindow(FWindow);
    FWindow := nil;
  end;
  inherited DoGroupEnd;
end;

procedure cPrimPixelTestBase.ClearBlack;
begin
  FRender.Clear(0, 0, 0, 1);
end;

procedure cPrimPixelTestBase.SetRed;
begin
  MustTrue(FRender.SetDrawColor(1, 0, 0, 1), 'set red');
end;

procedure cPrimPixelTestBase.SetGreen;
begin
  MustTrue(FRender.SetDrawColor(0, 1, 0, 1), 'set green');
end;

procedure cPrimPixelTestBase.SetBlue;
begin
  MustTrue(FRender.SetDrawColor(0, 0, 1, 1), 'set blue');
end;

function cPrimPixelTestBase.Capture(out Frame: TFrame): Boolean;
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

function cPrimPixelTestBase.ReadPixel(const Frame: TFrame;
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

procedure cPrimPixelTestBase.CheckPixel(const Frame: TFrame;
  const X, Y: Integer; const ExpR, ExpG, ExpB, Tol: Integer;
  const Msg: String);
var
  R, G, B, A: Byte;
begin
  MustTrue(ReadPixel(Frame, X, Y, R, G, B, A), Msg + ': read pixel');
  MayTrue((Abs(R - ExpR) <= Tol) and (Abs(G - ExpG) <= Tol)
    and (Abs(B - ExpB) <= Tol),
    Format('%s: got (%d,%d,%d), expected (%d,%d,%d) +-%d',
    [Msg, R, G, B, ExpR, ExpG, ExpB, Tol]));
end;

procedure cPrimPixelTestBase.CheckAnyPixel(const Frame: TFrame;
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
  MayTrue(Found,
    Format('%s: no (%d,%d,%d) pixel in (%d,%d)-(%d,%d)',
    [Msg, ExpR, ExpG, ExpB, X0, Y0, X1, Y1]));
end;

function cPrimPixelTestBase.CountNonBg(const Frame: TFrame): Integer;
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

function cPrimPixelTestBase.BoundingBox(const Frame: TFrame;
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

procedure cPrimPixelTestBase.CheckBounds(const Frame: TFrame;
  const MinX, MinY, MaxX, MaxY: Integer; const Msg: String);
var
  a, b, c, d: Integer;
begin
  MustTrue(BoundingBox(Frame, a, b, c, d), Msg + ': frame is empty');
  MayTrue((a = MinX) and (b = MinY) and (c = MaxX) and (d = MaxY),
    Format('%s: bbox (%d,%d)-(%d,%d), expected (%d,%d)-(%d,%d)',
    [Msg, a, b, c, d, MinX, MinY, MaxX, MaxY]));
end;

procedure cPrimPixelTestBase.CheckBoundsTol(const Frame: TFrame;
  const MinX, MinY, MaxX, MaxY, Tol: Integer; const Msg: String);
var
  a, b, c, d: Integer;
begin
  MustTrue(BoundingBox(Frame, a, b, c, d), Msg + ': frame is empty');
  MayTrue((Abs(a - MinX) <= Tol) and (Abs(b - MinY) <= Tol)
    and (Abs(c - MaxX) <= Tol) and (Abs(d - MaxY) <= Tol),
    Format('%s: bbox (%d,%d)-(%d,%d), expected (%d,%d)-(%d,%d) +-%d',
    [Msg, a, b, c, d, MinX, MinY, MaxX, MaxY, Tol]));
end;

function cPrimPixelTestBase.CompareFrames(const A, B: TFrame;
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

procedure cPrimPixelTestBase.CheckFrameEqual(const A, B: TFrame;
  const Msg: String);
var
  Diff: Integer;
  Equal: Boolean;
begin
  Diff := 0;
  Equal := CompareFrames(A, B, Diff);
  MayTrue(Equal, Format('%s: %d pixels differ', [Msg, Diff]));
end;

procedure cPrimPixelTestBase.CheckFrameNotEqual(const A, B: TFrame;
  const Msg: String);
var
  Diff: Integer;
begin
  Diff := 0;
  MayTrue(not CompareFrames(A, B, Diff), Msg + ': frames should differ');
end;

procedure cPrimPixelTestBase.CheckFrameEmpty(const Frame: TFrame;
  const Msg: String);
begin
  MayTrue(CountNonBg(Frame) = 0, Msg + ': frame must be empty');
end;

function cPrimPixelTestBase.MirrorFrameH(const Src: TFrame;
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

function cPrimPixelTestBase.MirrorFrameV(const Src: TFrame;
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

end.