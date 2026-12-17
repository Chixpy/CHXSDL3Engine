program TestFontTTF;
{<
  Non-interactive pixel tests for cCHXSDL3FontTTF, using CHXTests.

  The test font is DejaVuSansCondensed.ttf from BinData/Fonts (copied to
  bin/Fonts by the build script), resolved relative to the executable path.

  (C) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}

uses
  SysUtils, Classes, CTypes, SDL3, SDL3_ttf,
  uCHXSDL3TypeHelpers,
  ucaCHXSDL3Font,
  ucCHXSDL3Renderer, ucCHXSDL3FontTTF,
  ucCHXTestGroup, ucCHXTWConsole, ucCHXTWJSON, uCHXTestJSON;

const
  kWinW = 256;
  kWinH = 96;
  kInkTol = 6;

type
  TPixel = record
    R, G, B, A: Byte;
  end;
  TPixelArray = array of TPixel;

  { cFontTTFTests }

  cFontTTFTests = class(cCHXTestGroup)
  private
    FWindow: PSDL_Window;
    FRender: cCHXSDL3Renderer;
    FFontFile: String;
    procedure ClearTarget(const R, G, B: Byte);
    function NewFont(const APointSize: CFloat;
      const R: CFloat = 1; const G: CFloat = 1; const B: CFloat = 1;
      const A: CFloat = 1): cCHXSDL3FontTTF;
    function Capture(out AW, AH: Integer): TPixelArray;
    function InkBounds(const AFrame: TPixelArray; AW, AH: Integer;
      const BgR, BgG, BgB: Byte;
      out MinX, MinY, MaxX, MaxY: Integer): Boolean;
    procedure ChannelMax(const AFrame: TPixelArray; AW, AH: Integer;
      const X0, Y0, X1, Y1: Integer;
      out MaxR, MaxG, MaxB: Byte);
    function FramesDiffer(const A, B: TPixelArray): Boolean;
  protected
    procedure DoBeforeStart; override;
    procedure DoAfterEnd; override;
  published
    procedure TestLoadAndScaling;
    procedure TestLifecycle;
    procedure TestMeasureText;
    procedure TestRenderColorAndAlpha;
    procedure TestAlignment;
    procedure TestClipping;
    procedure TestClipRestoresPrevious;
    procedure TestInvalidInputs;
  end;

{ cFontTTFTests }

procedure cFontTTFTests.DoBeforeStart;
var
  Raw: PSDL_Renderer;
begin
  inherited DoBeforeStart;

  FFontFile := ExpandFileName(
    ExtractFilePath(ParamStr(0)) + 'Fonts' + PathDelim +
    'DejaVuSansCondensed.ttf');

  SDL_Init(SDL_INIT_VIDEO);
  FWindow := SDL_CreateWindow('TestFontTTF', kWinW, kWinH, 0);
  if FWindow = nil then
  begin
    SDL_LogError(SDL_LOG_CATEGORY_APPLICATION,
      'TestFontTTF: cannot create window: %s', [SDL_GetError]);
    Exit;
  end;
  Raw := SDL_CreateRenderer(FWindow, PAnsiChar('software'));
  if Raw = nil then
  begin
    SDL_LogError(SDL_LOG_CATEGORY_APPLICATION,
      'TestFontTTF: cannot create renderer: %s', [SDL_GetError]);
    Exit;
  end;
  FRender := cCHXSDL3Renderer.Create(Raw, True);
end;

procedure cFontTTFTests.DoAfterEnd;
begin
  if FRender <> nil then
    SDL_SetRenderClipRect(FRender.SDLRenderer, nil);
  FreeAndNil(FRender);
  if FWindow <> nil then
  begin
    SDL_DestroyWindow(FWindow);
    FWindow := nil;
  end;
  SDL_Quit;
  inherited DoAfterEnd;
end;

procedure cFontTTFTests.ClearTarget(const R, G, B: Byte);
begin
  FRender.Clear(R / 255, G / 255, B / 255, 1);
end;

function cFontTTFTests.NewFont(const APointSize: CFloat;
  const R: CFloat = 1; const G: CFloat = 1; const B: CFloat = 1;
  const A: CFloat = 1): cCHXSDL3FontTTF;
begin
  Result := cCHXSDL3FontTTF.Create(FRender, SDLFColor(R, G, B, A),
    FFontFile, APointSize);
end;

function cFontTTFTests.Capture(out AW, AH: Integer): TPixelArray;
var
  Surf, Conv: PSDL_Surface;
  X, Y: Integer;
  Row: PByte;
  P: TPixel;
begin
  Result := nil;
  AW := 0;
  AH := 0;
  if FRender = nil then Exit;

  Surf := SDL_RenderReadPixels(FRender.SDLRenderer, nil);
  if Surf = nil then Exit;
  try
    Conv := SDL_ConvertSurface(Surf, SDL_PIXELFORMAT_RGBA32);
    if (Conv = nil) or (Conv^.pixels = nil) then Exit;
    try
      AW := Conv^.w;
      AH := Conv^.h;
      SetLength(Result, AW * AH);
      for Y := 0 to AH - 1 do
      begin
        Row := PByte(Conv^.pixels) + PtrInt(Y) * Conv^.pitch;
        for X := 0 to AW - 1 do
        begin
          P.R := Row[0];
          P.G := Row[1];
          P.B := Row[2];
          P.A := Row[3];
          Result[Y * AW + X] := P;
          Inc(Row, 4);
        end;
      end;
    finally
      SDL_DestroySurface(Conv);
    end;
  finally
    SDL_DestroySurface(Surf);
  end;
end;

function cFontTTFTests.InkBounds(const AFrame: TPixelArray; AW, AH: Integer;
  const BgR, BgG, BgB: Byte;
  out MinX, MinY, MaxX, MaxY: Integer): Boolean;
var
  X, Y: Integer;
  P: TPixel;
begin
  MinX := 0;
  MinY := 0;
  MaxX := -1;
  MaxY := -1;
  Result := False;
  if (AW <= 0) or (AH <= 0) or (Length(AFrame) <> AW * AH) then Exit;

  for Y := 0 to AH - 1 do
    for X := 0 to AW - 1 do
    begin
      P := AFrame[Y * AW + X];
      if (Abs(Integer(P.R) - Integer(BgR)) > kInkTol)
        or (Abs(Integer(P.G) - Integer(BgG)) > kInkTol)
        or (Abs(Integer(P.B) - Integer(BgB)) > kInkTol) then
      begin
        if not Result then
        begin
          MinX := X;
          MinY := Y;
          MaxX := X;
          MaxY := Y;
          Result := True;
        end
        else
        begin
          if X < MinX then MinX := X;
          if X > MaxX then MaxX := X;
          if Y < MinY then MinY := Y;
          if Y > MaxY then MaxY := Y;
        end;
      end;
    end;
end;

procedure cFontTTFTests.ChannelMax(const AFrame: TPixelArray; AW, AH: Integer;
  const X0, Y0, X1, Y1: Integer;
  out MaxR, MaxG, MaxB: Byte);
var
  X, Y, CX0, CY0, CX1, CY1: Integer;
  P: TPixel;
begin
  MaxR := 0;
  MaxG := 0;
  MaxB := 0;
  if (AW <= 0) or (AH <= 0) or (Length(AFrame) <> AW * AH) then Exit;

  CX0 := X0;
  CY0 := Y0;
  CX1 := X1;
  CY1 := Y1;
  if CX0 < 0 then CX0 := 0;
  if CY0 < 0 then CY0 := 0;
  if CX1 >= AW then CX1 := AW - 1;
  if CY1 >= AH then CY1 := AH - 1;
  if (CX0 > CX1) or (CY0 > CY1) then Exit;

  for Y := CY0 to CY1 do
    for X := CX0 to CX1 do
    begin
      P := AFrame[Y * AW + X];
      if P.R > MaxR then MaxR := P.R;
      if P.G > MaxG then MaxG := P.G;
      if P.B > MaxB then MaxB := P.B;
    end;
end;

function cFontTTFTests.FramesDiffer(const A, B: TPixelArray): Boolean;
var
  i: Integer;
begin
  Result := False;
  if Length(A) <> Length(B) then Exit(True);
  for i := 0 to High(A) do
    if (Abs(Integer(A[i].R) - Integer(B[i].R)) > 4)
      or (Abs(Integer(A[i].G) - Integer(B[i].G)) > 4)
      or (Abs(Integer(A[i].B) - Integer(B[i].B)) > 4) then
      Exit(True);
end;

procedure cFontTTFTests.TestLoadAndScaling;
var
  F16, F32: cCHXSDL3FontTTF;
  W16, W32: Integer;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');
  F16 := NewFont(16);
  try
    MustTrue(F16.IsLoaded, 'load: 16pt font loaded');
    MustTrue(F16.Font <> nil, 'load: font handle available');
    MustTrue(F16.FontFile = FFontFile, 'load: path stored');
    MustTrue(Abs(F16.PointSize - 16) < 0.001, 'load: point size stored');
    MustTrue(F16.LineHeight > 0, 'load: positive line height');

    F32 := NewFont(32);
    try
      MustTrue(F32.IsLoaded, 'load: 32pt font loaded');
      MustTrue(F32.LineHeight > F16.LineHeight,
        'load: line height scales with point size');
      W16 := F16.MeasureText('A');
      W32 := F32.MeasureText('A');
      MustTrue(W16 > 0, 'load: 16pt width positive');
      MustTrue(W32 > W16, 'load: glyph width scales with point size');
    finally
      F32.Free;
    end;
  finally
    F16.Free;
  end;
end;

procedure cFontTTFTests.TestLifecycle;
var
  BaseInit: Integer;
  F1, F2: cCHXSDL3FontTTF;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');
  BaseInit := TTF_WasInit;
  F1 := nil;
  F2 := nil;
  try
    F1 := NewFont(16);
    MustTrue(F1.IsLoaded, 'lifecycle: first font loaded');
    MustTrue(TTF_WasInit = BaseInit + 1,
      'lifecycle: first font increments TTF_Init count');

    F2 := NewFont(32);
    MustTrue(F2.IsLoaded, 'lifecycle: second font loaded');
    MustTrue(TTF_WasInit = BaseInit + 2,
      'lifecycle: second font increments TTF_Init count');

    FreeAndNil(F2);
    MustTrue(TTF_WasInit = BaseInit + 1,
      'lifecycle: freeing second font balances TTF_Quit');

    FreeAndNil(F1);
    MustTrue(TTF_WasInit = BaseInit,
      'lifecycle: freeing first font balances TTF_Quit');
  finally
    FreeAndNil(F2);
    FreeAndNil(F1);
  end;

  // An external SDL_ttf initialization must remain balanced.
  MustTrue(TTF_Init, 'lifecycle: external TTF_Init succeeds');
  try
    MustTrue(TTF_WasInit = BaseInit + 1,
      'lifecycle: external TTF_Init increments count');
    F1 := NewFont(16);
    try
      MustTrue(TTF_WasInit = BaseInit + 2,
        'lifecycle: font adds reference above external init');
    finally
      F1.Free;
    end;
    MustTrue(TTF_WasInit = BaseInit + 1,
      'lifecycle: font free preserves external TTF_Init');
  finally
    TTF_Quit;
  end;
  MustTrue(TTF_WasInit = BaseInit,
    'lifecycle: external TTF_Quit restores base count');
end;

procedure cFontTTFTests.TestMeasureText;
var
  F: cCHXSDL3FontTTF;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');
  F := NewFont(16);
  try
    MustTrue(F.MeasureText('') = 0, 'measure: empty text is 0');
    MustTrue(F.MeasureText(' ') > 0, 'measure: space has advance');
    MustTrue(F.MeasureText('i') > 0, 'measure: ASCII text has width');
    MustTrue(F.MeasureText('W') > F.MeasureText('i'),
      'measure: variable glyph widths');
    MustTrue(F.MeasureText('AA') > F.MeasureText('A'),
      'measure: longer text is wider');
    MustTrue(F.MeasureText(#$C3#$A9) > 0,
      'measure: UTF-8 multibyte text has width');
    MustTrue(F.MeasureText('A' + #$C3#$A9) > F.MeasureText('A'),
      'measure: UTF-8 text adds width');
    MustTrue(F.MeasureText('A' + #$C3#$B1) > F.MeasureText('A'),
      'measure: UTF-8 tilde-n adds width');
  finally
    F.Free;
  end;
end;

procedure cFontTTFTests.TestRenderColorAndAlpha;
var
  F: cCHXSDL3FontTTF;
  Frame: TPixelArray;
  AW, AH, W, W2, X1, X2, MinX, MinY, MaxX, MaxY: Integer;
  MaxR, MaxG, MaxB: Byte;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');
  F := NewFont(16, 1, 0, 0, 1);
  try
    ClearTarget(0, 0, 0);
    X1 := 8;
    W := F.RenderDynStr(X1, 4, 'A');
    MustTrue(W = F.MeasureText('A'), 'render: returns measured width');
    Frame := Capture(AW, AH);
    MustTrue(Length(Frame) > 0, 'render: capture frame');
    MustTrue(InkBounds(Frame, AW, AH, 0, 0, 0, MinX, MinY, MaxX, MaxY),
      'render: draws text ink');
    MustTrue((MinX >= X1) and (MaxX < X1 + W),
      Format('render: X ink bounds %d..%d outside %d..%d',
      [MinX, MaxX, X1, X1 + W - 1]));
    MustTrue((MinY >= 4) and (MaxY < 4 + F.LineHeight),
      Format('render: Y ink bounds %d..%d outside line box %d..%d',
      [MinY, MaxY, 4, 4 + F.LineHeight - 1]));
    ChannelMax(Frame, AW, AH, 0, 0, AW - 1, AH - 1, MaxR, MaxG, MaxB);
    MustTrue(MaxR > 100, 'color: red text has red channel');
    MustTrue(MaxG <= 4, 'color: red text has no green');
    MustTrue(MaxB <= 4, 'color: red text has no blue');

    // Change color between calls without clearing the previous text.
    X2 := X1 + W + 16;
    F.Color := SDLFColor(0, 1, 0, 1);
    W2 := F.RenderDynStr(X2, 4, 'A');
    MustTrue(W2 = W, 'color: second call returns same width');
    Frame := Capture(AW, AH);
    ChannelMax(Frame, AW, AH, X1, 4, X1 + W - 1, 4 + F.LineHeight - 1,
      MaxR, MaxG, MaxB);
    MustTrue(MaxR > 100, 'color: first call still red');
    MustTrue(MaxG <= 4, 'color: first call has no green');
    MustTrue(MaxB <= 4, 'color: first call has no blue');
    ChannelMax(Frame, AW, AH, X2, 4, X2 + W - 1, 4 + F.LineHeight - 1,
      MaxR, MaxG, MaxB);
    MustTrue(MaxG > 100, 'color: second call uses new green');
    MustTrue(MaxR <= 4, 'color: second call has no red');
    MustTrue(MaxB <= 4, 'color: second call has no blue');

    // Alpha is applied per call.
    F.Color := SDLFColor(1, 1, 1, 0.5);
    ClearTarget(0, 0, 0);
    MustTrue(F.RenderDynStr(X1, 4, 'A') = W, 'alpha: render returns width');
    Frame := Capture(AW, AH);
    ChannelMax(Frame, AW, AH, 0, 0, AW - 1, AH - 1, MaxR, MaxG, MaxB);
    MustTrue((MaxR > 80) and (MaxR < 180),
      Format('alpha: half alpha rendered max channel %d', [MaxR]));

    F.Color := SDLFColor(1, 1, 1, 1);
    ClearTarget(0, 0, 0);
    MustTrue(F.RenderDynStr(X1, 4, 'A') = W, 'alpha: opaque render width');
    Frame := Capture(AW, AH);
    ChannelMax(Frame, AW, AH, 0, 0, AW - 1, AH - 1, MaxR, MaxG, MaxB);
    MustTrue(MaxR > 200, 'alpha: opaque text is fully bright');

    // Color components outside [0, 1] are clamped.
    F.Color := SDLFColor(2, -1, 0, 1);
    ClearTarget(0, 0, 0);
    MustTrue(F.RenderDynStr(X1, 4, 'A') = W, 'clamp: render width');
    Frame := Capture(AW, AH);
    ChannelMax(Frame, AW, AH, 0, 0, AW - 1, AH - 1, MaxR, MaxG, MaxB);
    MustTrue(MaxR > 200, 'clamp: red above 1 is clamped');
    MustTrue(MaxG <= 4, 'clamp: green below 0 is clamped');
    MustTrue(MaxB <= 4, 'clamp: zero blue stays zero');
  finally
    F.Free;
  end;
end;

procedure cFontTTFTests.TestAlignment;
var
  F: cCHXSDL3FontTTF;
  FrameL, FrameC, FrameR: TPixelArray;
  AW, AH, W, C, X, Y: Integer;
  HasL, HasC, HasR: Boolean;
  LMinX, LMinY, LMaxX, LMaxY: Integer;
  CMinX, CMinY, CMaxX, CMaxY: Integer;
  RMinX, RMinY, RMaxX, RMaxY: Integer;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');
  F := NewFont(16);
  try
    W := F.MeasureText('Hello');
    MustTrue(W > 10, 'align: sample text has width');
    C := W + 21;
    X := 4;
    Y := 4;

    ClearTarget(0, 0, 0);
    MustTrue(F.RenderDynStrClipped(X, Y, 'Hello', C, taLeft) = W,
      'align left: returns full width');
    FrameL := Capture(AW, AH);
    HasL := InkBounds(FrameL, AW, AH, 0, 0, 0,
      LMinX, LMinY, LMaxX, LMaxY);

    ClearTarget(0, 0, 0);
    MustTrue(F.RenderDynStrClipped(X, Y, 'Hello', C, taCenter) = W,
      'align center: returns full width');
    FrameC := Capture(AW, AH);
    HasC := InkBounds(FrameC, AW, AH, 0, 0, 0,
      CMinX, CMinY, CMaxX, CMaxY);

    ClearTarget(0, 0, 0);
    MustTrue(F.RenderDynStrClipped(X, Y, 'Hello', C, taRight) = W,
      'align right: returns full width');
    FrameR := Capture(AW, AH);
    HasR := InkBounds(FrameR, AW, AH, 0, 0, 0,
      RMinX, RMinY, RMaxX, RMaxY);

    MustTrue(HasL and HasC and HasR, 'align: all alignments draw ink');
    MustTrue((LMinX >= X) and (LMaxX < X + C), 'align left: ink inside box');
    MustTrue((CMinX >= X) and (CMaxX < X + C),
      'align center: ink inside box');
    MustTrue((RMinX >= X) and (RMaxX < X + C),
      'align right: ink inside box');

    MustTrue(Abs((CMinX - LMinX) - (C - W) / 2.0) <= 1.5,
      Format('align: center shift %d expected %.1f',
      [CMinX - LMinX, (C - W) / 2.0]));
    MustTrue(Abs((RMinX - LMinX) - (C - W)) <= 1.5,
      Format('align: right shift %d expected %d',
      [RMinX - LMinX, C - W]));
    MustTrue(CMinX > LMinX, 'align: center is right of left');
    MustTrue(RMinX > CMinX, 'align: right is right of center');
    MustTrue(not SDL_RenderClipEnabled(FRender.SDLRenderer),
      'align: renderer clip is cleared afterwards');
  finally
    F.Free;
  end;
end;

procedure cFontTTFTests.TestClipping;
var
  F: cCHXSDL3FontTTF;
  Frame, FrameL, FrameC, FrameR: TPixelArray;
  AW, AH, W, C, X, Y: Integer;
  MinX, MinY, MaxX, MaxY: Integer;
  LMinX, LMinY, LMaxX, LMaxY: Integer;
  CMinX, CMinY, CMaxX, CMaxY: Integer;
  RMinX, RMinY, RMaxX, RMaxY: Integer;
  HasL, HasC, HasR: Boolean;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');
  F := NewFont(16);
  try
    W := F.MeasureText('Hello');
    MustTrue(W > 4, 'clip: sample text wide enough');
    C := W div 2;
    X := 16;
    Y := 8;

    ClearTarget(0, 0, 0);
    MustTrue(F.RenderDynStrClipped(X, Y, 'Hello', C, taLeft) = W,
      'clip left: returns full width');
    MustTrue(not SDL_RenderClipEnabled(FRender.SDLRenderer),
      'clip left: restores disabled clip');
    FrameL := Capture(AW, AH);
    HasL := InkBounds(FrameL, AW, AH, 0, 0, 0,
      LMinX, LMinY, LMaxX, LMaxY);

    ClearTarget(0, 0, 0);
    MustTrue(F.RenderDynStrClipped(X, Y, 'Hello', C, taCenter) = W,
      'clip center: returns full width');
    MustTrue(not SDL_RenderClipEnabled(FRender.SDLRenderer),
      'clip center: restores disabled clip');
    FrameC := Capture(AW, AH);
    HasC := InkBounds(FrameC, AW, AH, 0, 0, 0,
      CMinX, CMinY, CMaxX, CMaxY);

    ClearTarget(0, 0, 0);
    MustTrue(F.RenderDynStrClipped(X, Y, 'Hello', C, taRight) = W,
      'clip right: returns full width');
    MustTrue(not SDL_RenderClipEnabled(FRender.SDLRenderer),
      'clip right: restores disabled clip');
    FrameR := Capture(AW, AH);
    HasR := InkBounds(FrameR, AW, AH, 0, 0, 0,
      RMinX, RMinY, RMaxX, RMaxY);

    MustTrue(HasL and HasC and HasR, 'clip: all alignments draw ink');
    MustTrue((LMinX >= X) and (LMaxX < X + C),
      Format('clip left: ink %d..%d outside %d..%d',
      [LMinX, LMaxX, X, X + C - 1]));
    MustTrue((CMinX >= X) and (CMaxX < X + C),
      Format('clip center: ink %d..%d outside %d..%d',
      [CMinX, CMaxX, X, X + C - 1]));
    MustTrue((RMinX >= X) and (RMaxX < X + C),
      Format('clip right: ink %d..%d outside %d..%d',
      [RMinX, RMaxX, X, X + C - 1]));
    MustTrue(FramesDiffer(FrameL, FrameC),
      'clip: center alignment changes visible portion');
    MustTrue(FramesDiffer(FrameC, FrameR),
      'clip: right alignment changes visible portion');
    MustTrue(FramesDiffer(FrameL, FrameR),
      'clip: left and right show different portions');

    // Partial glyph clipping inside a very narrow box.
    ClearTarget(0, 0, 0);
    MustTrue(F.RenderDynStrClipped(X, Y, 'H', 5, taLeft)
      = F.MeasureText('H'), 'clip partial: returns full width');
    Frame := Capture(AW, AH);
    MustTrue(InkBounds(Frame, AW, AH, 0, 0, 0, MinX, MinY, MaxX, MaxY),
      'clip partial: draws visible slice');
    MustTrue((MinX >= X) and (MaxX < X + 5),
      Format('clip partial: ink %d..%d outside %d..%d',
      [MinX, MaxX, X, X + 4]));
  finally
    F.Free;
  end;
end;

procedure cFontTTFTests.TestClipRestoresPrevious;
var
  F: cCHXSDL3FontTTF;
  Frame: TPixelArray;
  AW, AH, W, MinX, MinY, MaxX, MaxY: Integer;
  OldRect, GotRect: TSDL_Rect;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');
  F := NewFont(16);
  OldRect.x := 16;
  OldRect.y := 0;
  OldRect.w := 24;
  OldRect.h := kWinH;
  try
    ClearTarget(0, 0, 0);
    MustTrue(SDL_SetRenderClipRect(FRender.SDLRenderer, @OldRect),
      'clip state: set previous clip');
    try
      W := F.RenderDynStrClipped(0, 4, 'AAAAAAAAAAAA', 200, taLeft);
      MustTrue(W = F.MeasureText('AAAAAAAAAAAA'),
        'clip state: returns full width');
      Frame := Capture(AW, AH);
      MustTrue(InkBounds(Frame, AW, AH, 0, 0, 0, MinX, MinY, MaxX, MaxY),
        'clip state: draws inside intersection');
      MustTrue((MinX >= OldRect.x) and (MaxX < OldRect.x + OldRect.w),
        Format('clip state: ink %d..%d outside %d..%d',
        [MinX, MaxX, OldRect.x, OldRect.x + OldRect.w - 1]));
      MustTrue(SDL_RenderClipEnabled(FRender.SDLRenderer),
        'clip state: previous clip still enabled');
      MustTrue(SDL_GetRenderClipRect(FRender.SDLRenderer, @GotRect),
        'clip state: query restored clip');
      MustTrue((GotRect.x = OldRect.x) and (GotRect.y = OldRect.y)
        and (GotRect.w = OldRect.w) and (GotRect.h = OldRect.h),
        'clip state: previous clip restored exactly');
    finally
      SDL_SetRenderClipRect(FRender.SDLRenderer, nil);
    end;
  finally
    F.Free;
  end;
end;

procedure cFontTTFTests.TestInvalidInputs;
var
  F: cCHXSDL3FontTTF;
  BaseInit, AW, AH, MinX, MinY, MaxX, MaxY: Integer;
  Frame: TPixelArray;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');

  BaseInit := TTF_WasInit;
  F := cCHXSDL3FontTTF.Create(FRender, SDLFColor(1, 1, 1, 1),
    FFontFile + '.missing', 16);
  try
    MustTrue(not F.IsLoaded, 'invalid: missing file not loaded');
    MustTrue(F.Font = nil, 'invalid: missing file handle nil');
    MustTrue(F.LineHeight = 0, 'invalid: missing file line height 0');
    MustTrue(F.MeasureText('A') = 0, 'invalid: missing file measures 0');
    ClearTarget(0, 0, 0);
    MustTrue(F.RenderDynStr(0, 0, 'A') = 0,
      'invalid: missing file draws 0');
    MustTrue(F.RenderDynStrClipped(0, 0, 'A', 50, taLeft) = 0,
      'invalid: missing file clipped draws 0');
    Frame := Capture(AW, AH);
    MustTrue(not InkBounds(Frame, AW, AH, 0, 0, 0, MinX, MinY, MaxX, MaxY),
      'invalid: missing file draws no ink');
  finally
    F.Free;
  end;
  MustTrue(TTF_WasInit = BaseInit,
    'invalid: failed load balances TTF_Init/Quit');

  F := cCHXSDL3FontTTF.Create(FRender, SDLFColor(1, 1, 1, 1), '', 16);
  try
    MustTrue(not F.IsLoaded, 'invalid: empty file path not loaded');
    MustTrue(F.MeasureText('A') = 0, 'invalid: empty path measures 0');
    MustTrue(F.RenderDynStr(0, 0, 'A') = 0,
      'invalid: empty path draws 0');
  finally
    F.Free;
  end;
  MustTrue(TTF_WasInit = BaseInit,
    'invalid: empty path leaves TTF_Init count unchanged');

  F := cCHXSDL3FontTTF.Create(nil, SDLFColor(1, 1, 1, 1), FFontFile, 16);
  try
    MustTrue(not F.IsLoaded, 'invalid: nil renderer not loaded');
    MustTrue(F.MeasureText('A') = 0, 'invalid: nil renderer measures 0');
    MustTrue(F.RenderDynStr(0, 0, 'A') = 0,
      'invalid: nil renderer draws 0');
    MustTrue(F.RenderDynStrClipped(0, 0, 'A', 50, taLeft) = 0,
      'invalid: nil renderer clipped draws 0');
  finally
    F.Free;
  end;
  MustTrue(TTF_WasInit = BaseInit,
    'invalid: nil renderer leaves TTF_Init count unchanged');

  F := NewFont(16);
  try
    ClearTarget(0, 0, 0);
    MustTrue(F.MeasureText('') = 0, 'invalid: empty text measures 0');
    MustTrue(F.RenderDynStr(0, 0, '') = 0,
      'invalid: empty text draws 0');
    MustTrue(F.RenderDynStrClipped(0, 0, '', 100, taLeft) = 0,
      'invalid: empty clipped text draws 0');
    MustTrue(F.RenderDynStrClipped(0, 0, 'A', 0, taLeft) = 0,
      'invalid: zero clip width draws 0');
    MustTrue(F.RenderDynStrClipped(0, 0, 'A', -8, taCenter) = 0,
      'invalid: negative clip width draws 0');
    MustTrue(F.RenderDynStr(0, 0, ' ') = F.MeasureText(' '),
      'valid: space renders its measured width');
    Frame := Capture(AW, AH);
    MustTrue(not InkBounds(Frame, AW, AH, 0, 0, 0, MinX, MinY, MaxX, MaxY),
      'valid/invalid: space and invalid calls draw no ink');
  finally
    F.Free;
  end;
end;

var
  MainTest: cFontTTFTests;
  JSONWriter: cCHXTWJSON;

begin
  MainTest := cFontTTFTests.Create('CHXSDL3 TTF font tests');
  try
    MainTest.AddWriter(cCHXTWConsole);
    AddJSONWriter(MainTest, 'TestFontTTF', JSONWriter);
    ExitCode := MainTest.RunAllCases;
    CheckJSONSaveError(JSONWriter, ExitCode);
  finally
    MainTest.Free;
  end;
end.
