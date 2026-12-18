program TestTexture;
{<
  Non-interactive tests for cCHXSDL3Texture with a software renderer.

  Temporary BMP files are written to `testtexture_tmp` next to the
  executable and removed at the end.

  (C) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}

uses
  SysUtils, Classes, CTypes, Math, SDL3,
  uCHXSDL3TypeHelpers,
  ucCHXSDL3Renderer, ucCHXSDL3Surface, ucCHXSDL3Texture,
  ucCHXTestGroup, ucCHXTWConsole, ucCHXTWJSON, uCHXTestJSON;

const
  kWinW = 160;
  kWinH = 120;

type
  TRendererSnapshot = record
    Target: PSDL_Texture;
    DrawColor: TSDL_FColor;
    DrawBlendMode: TSDL_BlendMode;
    ClipRect: TSDL_Rect;
    ClipEnabled: Boolean;
    ScaleX, ScaleY: CFloat;
    Viewport: TSDL_Rect;
    ViewportSet: Boolean;
    LogicalW, LogicalH: CInt;
    LogicalMode: TSDL_RendererLogicalPresentation;
  end;

  { cTextureTests }

  cTextureTests = class(cCHXTestGroup)
  private
    FWindow: PSDL_Window;
    FRender: cCHXSDL3Renderer;
    FDir: String;
    procedure CheckPixel(const T: cCHXSDL3Texture;
      const X, Y: Integer; const R, G, B, A: Byte; const AMsg: String);
    procedure CheckPixelNear(const T: cCHXSDL3Texture;
      const X, Y: Integer; const R, G, B, A: Byte; const AMsg: String);
    procedure CheckRect(const ARect: TSDL_FRect;
      const X, Y, W, H: CFloat; const AMsg: String);
    function PatternSurface: cCHXSDL3Surface;
    function CreatePattern2x2: cCHXSDL3Texture;
    function CreatePattern4x2: cCHXSDL3Texture;
    function CreateSolidTexture(const W, H: Integer;
      const R, G, B, A: Byte): cCHXSDL3Texture;
    function NewCanvas(const W, H: Integer): cCHXSDL3Texture;
    procedure ResetRendererState;
    procedure CaptureRendererState(out AState: TRendererSnapshot);
    procedure CheckRendererState(const AExpected: TRendererSnapshot;
      const AMsg: String);
    procedure BeginCanvas(const ACanvas: cCHXSDL3Texture; const AMsg: String);
    procedure EndCanvas(const ACanvas: cCHXSDL3Texture; const AMsg: String);
    procedure CheckFlipH(const T: cCHXSDL3Texture; const AMsg: String);
    procedure CheckFlipV(const T: cCHXSDL3Texture; const AMsg: String);
    procedure CheckRotate90(const T: cCHXSDL3Texture; const AMsg: String);
    procedure CheckRotate180(const T: cCHXSDL3Texture; const AMsg: String);
    procedure CheckRotate270(const T: cCHXSDL3Texture; const AMsg: String);
  protected
    procedure DoBeforeStart; override;
    procedure DoAfterEnd; override;
  published
    procedure TestCreate;
    procedure TestInvalidCreate;
    procedure TestFromSDL;
    procedure TestFromSurface;
    procedure TestFromFileAndLoad;
    procedure TestState;
    procedure TestTargetRect;
    procedure TestDraw;
    procedure TestDrawRectAndParts;
    procedure TestDrawEx;
    procedure TestDrawTiled;
    procedure TestPixelsSlow;
    procedure TestFlip;
    procedure TestRotate;
    procedure TestScaleResize;
    procedure TestCutCrop;
    procedure TestRenderTargetState;
    procedure TestUnloaded;
  end;

procedure RemoveDirRecursive(const ADir: String);
var
  SearchRec: TSearchRec;
  Path: String;
begin
  if not DirectoryExists(ADir) then Exit;
  if FindFirst(IncludeTrailingPathDelimiter(ADir) + '*', faAnyFile,
    SearchRec) = 0 then
  begin
    repeat
      if (SearchRec.Name <> '.') and (SearchRec.Name <> '..') then
      begin
        Path := IncludeTrailingPathDelimiter(ADir) + SearchRec.Name;
        if (SearchRec.Attr and faDirectory) <> 0 then
          RemoveDirRecursive(Path)
        else
          DeleteFile(Path);
      end;
    until FindNext(SearchRec) <> 0;
    FindClose(SearchRec);
  end;
  RemoveDir(ADir);
end;

{ cTextureTests }

procedure cTextureTests.DoBeforeStart;
var
  Raw: PSDL_Renderer;
begin
  inherited DoBeforeStart;

  FDir := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0))) +
    'testtexture_tmp';
  FDir := IncludeTrailingPathDelimiter(FDir);
  RemoveDirRecursive(FDir);
  ForceDirectories(FDir);

  SDL_Init(SDL_INIT_VIDEO);
  FWindow := SDL_CreateWindow('TestTexture', kWinW, kWinH, 0);
  if FWindow = nil then
  begin
    SDL_LogError(SDL_LOG_CATEGORY_APPLICATION,
      'TestTexture: cannot create window: %s', [SDL_GetError]);
    Exit;
  end;
  Raw := SDL_CreateRenderer(FWindow, PAnsiChar('software'));
  if Raw = nil then
  begin
    SDL_LogError(SDL_LOG_CATEGORY_APPLICATION,
      'TestTexture: cannot create renderer: %s', [SDL_GetError]);
    Exit;
  end;
  FRender := cCHXSDL3Renderer.Create(Raw, True);
  ResetRendererState;
end;

procedure cTextureTests.DoAfterEnd;
begin
  if FRender <> nil then
    ResetRendererState;
  FreeAndNil(FRender);
  if FWindow <> nil then
  begin
    SDL_DestroyWindow(FWindow);
    FWindow := nil;
  end;
  SDL_Quit;
  RemoveDirRecursive(FDir);
  inherited DoAfterEnd;
end;

procedure cTextureTests.ResetRendererState;
var
  R: PSDL_Renderer;
begin
  if FRender = nil then Exit;
  R := FRender.SDLRenderer;
  SDL_SetRenderTarget(R, nil);
  SDL_SetRenderDrawColorFloat(R, 1, 1, 1, 1);
  SDL_SetRenderDrawBlendMode(R, SDL_BLENDMODE_BLEND);
  SDL_SetRenderScale(R, 1, 1);
  SDL_SetRenderLogicalPresentation(R, 0, 0,
    SDL_LOGICAL_PRESENTATION_DISABLED);
  SDL_SetRenderViewport(R, nil);
  SDL_SetRenderClipRect(R, nil);
end;

procedure cTextureTests.CaptureRendererState(out AState: TRendererSnapshot);
var
  R: PSDL_Renderer;
begin
  R := FRender.SDLRenderer;
  AState.Target := SDL_GetRenderTarget(R);
  SDL_GetRenderDrawColorFloat(R, @AState.DrawColor.r, @AState.DrawColor.g,
    @AState.DrawColor.b, @AState.DrawColor.a);
  SDL_GetRenderDrawBlendMode(R, @AState.DrawBlendMode);
  AState.ClipEnabled := SDL_RenderClipEnabled(R);
  AState.ClipRect.Init(0, 0, 0, 0);
  SDL_GetRenderClipRect(R, @AState.ClipRect);
  SDL_GetRenderScale(R, @AState.ScaleX, @AState.ScaleY);
  AState.ViewportSet := SDL_RenderViewportSet(R);
  AState.Viewport.Init(0, 0, 0, 0);
  SDL_GetRenderViewport(R, @AState.Viewport);
  SDL_GetRenderLogicalPresentation(R, @AState.LogicalW, @AState.LogicalH,
    @AState.LogicalMode);
end;

procedure cTextureTests.CheckRendererState(const AExpected: TRendererSnapshot;
  const AMsg: String);
var
  Cur: TRendererSnapshot;
begin
  CaptureRendererState(Cur);
  MustTrue(Cur.Target = AExpected.Target, AMsg + ' (Target)');
  MustTrue(Abs(Cur.DrawColor.r - AExpected.DrawColor.r) < 0.001,
    AMsg + ' (DrawColor.r)');
  MustTrue(Abs(Cur.DrawColor.g - AExpected.DrawColor.g) < 0.001,
    AMsg + ' (DrawColor.g)');
  MustTrue(Abs(Cur.DrawColor.b - AExpected.DrawColor.b) < 0.001,
    AMsg + ' (DrawColor.b)');
  MustTrue(Abs(Cur.DrawColor.a - AExpected.DrawColor.a) < 0.001,
    AMsg + ' (DrawColor.a)');
  MustEqual(Int64(Cur.DrawBlendMode), Int64(AExpected.DrawBlendMode),
    AMsg + ' (DrawBlendMode)');
  MustTrue(Cur.ClipEnabled = AExpected.ClipEnabled,
    AMsg + ' (ClipEnabled)');
  if AExpected.ClipEnabled then
  begin
    MustEqual(Int64(Cur.ClipRect.x), Int64(AExpected.ClipRect.x),
      AMsg + ' (ClipRect.x)');
    MustEqual(Int64(Cur.ClipRect.y), Int64(AExpected.ClipRect.y),
      AMsg + ' (ClipRect.y)');
    MustEqual(Int64(Cur.ClipRect.w), Int64(AExpected.ClipRect.w),
      AMsg + ' (ClipRect.w)');
    MustEqual(Int64(Cur.ClipRect.h), Int64(AExpected.ClipRect.h),
      AMsg + ' (ClipRect.h)');
  end;
  MustTrue(Abs(Cur.ScaleX - AExpected.ScaleX) < 0.001,
    AMsg + ' (ScaleX)');
  MustTrue(Abs(Cur.ScaleY - AExpected.ScaleY) < 0.001,
    AMsg + ' (ScaleY)');
  MustTrue(Cur.ViewportSet = AExpected.ViewportSet,
    AMsg + ' (ViewportSet)');
  if AExpected.ViewportSet then
  begin
    MustEqual(Int64(Cur.Viewport.x), Int64(AExpected.Viewport.x),
      AMsg + ' (Viewport.x)');
    MustEqual(Int64(Cur.Viewport.y), Int64(AExpected.Viewport.y),
      AMsg + ' (Viewport.y)');
    MustEqual(Int64(Cur.Viewport.w), Int64(AExpected.Viewport.w),
      AMsg + ' (Viewport.w)');
    MustEqual(Int64(Cur.Viewport.h), Int64(AExpected.Viewport.h),
      AMsg + ' (Viewport.h)');
  end;
  MustEqual(Int64(Cur.LogicalW), Int64(AExpected.LogicalW),
    AMsg + ' (LogicalW)');
  MustEqual(Int64(Cur.LogicalH), Int64(AExpected.LogicalH),
    AMsg + ' (LogicalH)');
  MustEqual(Int64(Cur.LogicalMode), Int64(AExpected.LogicalMode),
    AMsg + ' (LogicalMode)');
end;

procedure cTextureTests.CheckPixel(const T: cCHXSDL3Texture;
  const X, Y: Integer; const R, G, B, A: Byte; const AMsg: String);
var
  Surf: cCHXSDL3Surface;
  PR, PG, PB, PA: Byte;
begin
  Surf := T.ReadSurface;
  try
    MustTrue(Surf.IsLoaded, AMsg + ' (ReadSurface)');
    MustTrue(Surf.ReadPixel(X, Y, PR, PG, PB, PA),
      AMsg + ' (ReadPixel)');
    MustEqual(Int64(PR), Int64(R), AMsg + ' (R)');
    MustEqual(Int64(PG), Int64(G), AMsg + ' (G)');
    MustEqual(Int64(PB), Int64(B), AMsg + ' (B)');
    MustEqual(Int64(PA), Int64(A), AMsg + ' (A)');
  finally
    Surf.Free;
  end;
end;

procedure cTextureTests.CheckPixelNear(const T: cCHXSDL3Texture;
  const X, Y: Integer; const R, G, B, A: Byte; const AMsg: String);
var
  Surf: cCHXSDL3Surface;
  PR, PG, PB, PA: Byte;
  Tol: Integer;
begin
  Tol := 2;
  Surf := T.ReadSurface;
  try
    MustTrue(Surf.IsLoaded, AMsg + ' (ReadSurface)');
    MustTrue(Surf.ReadPixel(X, Y, PR, PG, PB, PA),
      AMsg + ' (ReadPixel)');
    MustTrue(Abs(PR - R) <= Tol, AMsg + ' (R)');
    MustTrue(Abs(PG - G) <= Tol, AMsg + ' (G)');
    MustTrue(Abs(PB - B) <= Tol, AMsg + ' (B)');
    MustTrue(Abs(PA - A) <= Tol, AMsg + ' (A)');
  finally
    Surf.Free;
  end;
end;

procedure cTextureTests.CheckRect(const ARect: TSDL_FRect;
  const X, Y, W, H: CFloat; const AMsg: String);
begin
  MustTrue(SameValue(ARect.x, X, 0.001), AMsg + ' (x)');
  MustTrue(SameValue(ARect.y, Y, 0.001), AMsg + ' (y)');
  MustTrue(SameValue(ARect.w, W, 0.001), AMsg + ' (w)');
  MustTrue(SameValue(ARect.h, H, 0.001), AMsg + ' (h)');
end;

function cTextureTests.PatternSurface: cCHXSDL3Surface;
begin
  Result := cCHXSDL3Surface.Create(2, 2);
  Result.WritePixel(0, 0, 255, 0, 0, 255);
  Result.WritePixel(1, 0, 0, 255, 0, 255);
  Result.WritePixel(0, 1, 0, 0, 255, 255);
  Result.WritePixel(1, 1, 255, 255, 0, 255);
end;

function cTextureTests.CreatePattern2x2: cCHXSDL3Texture;
var
  Surf: cCHXSDL3Surface;
begin
  Surf := PatternSurface;
  try
    Result := cCHXSDL3Texture.CreateFromSurface(FRender, Surf);
  finally
    Surf.Free;
  end;
end;

function cTextureTests.CreatePattern4x2: cCHXSDL3Texture;
var
  Surf: cCHXSDL3Surface;
  X, Y: Integer;
begin
  Surf := cCHXSDL3Surface.Create(4, 2);
  try
    for Y := 0 to 1 do
      for X := 0 to 3 do
        Surf.WritePixel(X, Y, X * 40 + 10, Y * 100 + 20, 30, 255);
    Result := cCHXSDL3Texture.CreateFromSurface(FRender, Surf);
  finally
    Surf.Free;
  end;
end;

function cTextureTests.CreateSolidTexture(const W, H: Integer;
  const R, G, B, A: Byte): cCHXSDL3Texture;
var
  Surf: cCHXSDL3Surface;
  X, Y: Integer;
begin
  Surf := cCHXSDL3Surface.Create(W, H);
  try
    for Y := 0 to H - 1 do
      for X := 0 to W - 1 do
        Surf.WritePixel(X, Y, R, G, B, A);
    Result := cCHXSDL3Texture.CreateFromSurface(FRender, Surf);
  finally
    Surf.Free;
  end;
end;

function cTextureTests.NewCanvas(const W, H: Integer): cCHXSDL3Texture;
begin
  Result := cCHXSDL3Texture.Create(FRender, W, H);
  Result.Clear(SDLFColor(0, 0, 0, 1));
end;

procedure cTextureTests.BeginCanvas(const ACanvas: cCHXSDL3Texture;
  const AMsg: String);
var
  R: PSDL_Renderer;
begin
  ResetRendererState;
  MustTrue(ACanvas.SetAsRenderTarget, AMsg + ' (SetAsRenderTarget)');
  R := FRender.SDLRenderer;
  SDL_SetRenderClipRect(R, nil);
  SDL_SetRenderViewport(R, nil);
  SDL_SetRenderScale(R, 1, 1);
  SDL_SetRenderLogicalPresentation(R, 0, 0,
    SDL_LOGICAL_PRESENTATION_DISABLED);
end;

procedure cTextureTests.EndCanvas(const ACanvas: cCHXSDL3Texture;
  const AMsg: String);
begin
  MustTrue(ACanvas.RestoreRenderTarget, AMsg + ' (RestoreRenderTarget)');
  ResetRendererState;
end;

procedure cTextureTests.CheckFlipH(const T: cCHXSDL3Texture;
  const AMsg: String);
begin
  CheckPixel(T, 0, 0, 0, 255, 0, 255, AMsg + ' (0,0)');
  CheckPixel(T, 1, 0, 255, 0, 0, 255, AMsg + ' (1,0)');
  CheckPixel(T, 0, 1, 255, 255, 0, 255, AMsg + ' (0,1)');
  CheckPixel(T, 1, 1, 0, 0, 255, 255, AMsg + ' (1,1)');
end;

procedure cTextureTests.CheckFlipV(const T: cCHXSDL3Texture;
  const AMsg: String);
begin
  CheckPixel(T, 0, 0, 0, 0, 255, 255, AMsg + ' (0,0)');
  CheckPixel(T, 1, 0, 255, 255, 0, 255, AMsg + ' (1,0)');
  CheckPixel(T, 0, 1, 255, 0, 0, 255, AMsg + ' (0,1)');
  CheckPixel(T, 1, 1, 0, 255, 0, 255, AMsg + ' (1,1)');
end;

procedure cTextureTests.CheckRotate90(const T: cCHXSDL3Texture;
  const AMsg: String);
begin
  CheckPixel(T, 0, 0, 0, 0, 255, 255, AMsg + ' (0,0)');
  CheckPixel(T, 1, 0, 255, 0, 0, 255, AMsg + ' (1,0)');
  CheckPixel(T, 0, 1, 255, 255, 0, 255, AMsg + ' (0,1)');
  CheckPixel(T, 1, 1, 0, 255, 0, 255, AMsg + ' (1,1)');
end;

procedure cTextureTests.CheckRotate180(const T: cCHXSDL3Texture;
  const AMsg: String);
begin
  CheckPixel(T, 0, 0, 255, 255, 0, 255, AMsg + ' (0,0)');
  CheckPixel(T, 1, 0, 0, 0, 255, 255, AMsg + ' (1,0)');
  CheckPixel(T, 0, 1, 0, 255, 0, 255, AMsg + ' (0,1)');
  CheckPixel(T, 1, 1, 255, 0, 0, 255, AMsg + ' (1,1)');
end;

procedure cTextureTests.CheckRotate270(const T: cCHXSDL3Texture;
  const AMsg: String);
begin
  CheckPixel(T, 0, 0, 0, 255, 0, 255, AMsg + ' (0,0)');
  CheckPixel(T, 1, 0, 255, 255, 0, 255, AMsg + ' (1,0)');
  CheckPixel(T, 0, 1, 255, 0, 0, 255, AMsg + ' (0,1)');
  CheckPixel(T, 1, 1, 0, 0, 255, 255, AMsg + ' (1,1)');
end;

procedure cTextureTests.TestCreate;
var
  T, T2: cCHXSDL3Texture;
  R: TSDL_FRect;
  P: TSDL_FPoint;
begin
  T := cCHXSDL3Texture.Create(FRender, 4, 3);
  try
    MustTrue(T.IsLoaded, 'create loaded');
    MustTrue(T.Texture <> nil, 'create Texture');
    MustTrue(T.SDLTexture = T.Texture, 'create SDLTexture alias');
    MustTrue(T.Renderer = FRender, 'create Renderer');
    MustTrue(T.SDLRenderer = FRender.SDLRenderer, 'create SDLRenderer');
    MustTrue(T.IsTarget, 'create IsTarget');
    MustEqual(Int64(T.Width), 4, 'create Width');
    MustEqual(Int64(T.Height), 3, 'create Height');
    MustEqual(Int64(T.Format), Int64(SDL_PIXELFORMAT_RGBA32),
      'create Format');
    MustEqual(Int64(T.Access), Int64(SDL_TEXTUREACCESS_TARGET),
      'create Access');
    R := T.TexRect;
    CheckRect(R, 0, 0, 4, 3, 'create TexRect');
    MustTrue(T.HAlign = haLeft, 'create HAlign');
    MustTrue(T.VAlign = vaTop, 'create VAlign');
    P := T.Offset;
    MustTrue(SameValue(P.x, 0, 0.001), 'create Offset.x');
    MustTrue(SameValue(P.y, 0, 0.001), 'create Offset.y');

    MustTrue(T.Clear(SDLFColor(0.2, 0.4, 0.6, 1)), 'create Clear');
    CheckPixel(T, 0, 0, 51, 102, 153, 255, 'create Clear (0,0)');
    CheckPixel(T, 3, 2, 51, 102, 153, 255, 'create Clear (3,2)');

    T.Release;
    MustFalse(T.IsLoaded, 'Release unloaded');
    MustTrue(T.Texture = nil, 'Release Texture');
    MustEqual(Int64(T.Width), 0, 'Release Width');
    MustEqual(Int64(T.Height), 0, 'Release Height');
    MustEqual(Int64(T.Format), Int64(SDL_PIXELFORMAT_UNKNOWN),
      'Release Format');
    MustFalse(T.IsTarget, 'Release IsTarget');
    R := T.TexRect;
    CheckRect(R, 0, 0, 0, 0, 'Release TexRect');
    T.Release;
    MustFalse(T.IsLoaded, 'Release twice');
  finally
    T.Free;
  end;

  T2 := cCHXSDL3Texture.Create(FRender, 2, 1, SDL_PIXELFORMAT_RGBA32,
    haCenter, vaBottom);
  try
    MustTrue(T2.IsLoaded, 'aligned create loaded');
    MustTrue(T2.HAlign = haCenter, 'aligned create HAlign');
    MustTrue(T2.VAlign = vaBottom, 'aligned create VAlign');
    P := T2.Offset;
    MustTrue(SameValue(P.x, 1, 0.001), 'aligned create Offset.x');
    MustTrue(SameValue(P.y, 1, 0.001), 'aligned create Offset.y');
    MustTrue(T2.Clear(SDLFColor(0, 0, 0, 0.5)), 'alpha Clear');
    CheckPixelNear(T2, 0, 0, 0, 0, 0, 128, 'alpha Clear pixel');
  finally
    T2.Free;
  end;
end;

procedure cTextureTests.TestInvalidCreate;
var
  T: cCHXSDL3Texture;
begin
  T := cCHXSDL3Texture.Create(FRender, 0, 4);
  try
    MustFalse(T.IsLoaded, 'create zero width');
    MustEqual(Int64(T.Width), 0, 'zero width Width');
  finally
    T.Free;
  end;

  T := cCHXSDL3Texture.Create(FRender, 4, 0);
  try
    MustFalse(T.IsLoaded, 'create zero height');
  finally
    T.Free;
  end;

  T := cCHXSDL3Texture.Create(FRender, -2, 3);
  try
    MustFalse(T.IsLoaded, 'create negative width');
  finally
    T.Free;
  end;

  T := cCHXSDL3Texture.Create(FRender, 2, 2, SDL_PIXELFORMAT_UNKNOWN);
  try
    MustFalse(T.IsLoaded, 'create unknown format');
  finally
    T.Free;
  end;

  T := cCHXSDL3Texture.Create(nil);
  try
    MustFalse(T.IsLoaded, 'create nil renderer unloaded');
    MustTrue(T.Renderer = nil, 'create nil renderer Renderer');
    MustTrue(T.SDLRenderer = nil, 'create nil renderer SDLRenderer');
    MustTrue(T.Texture = nil, 'create nil renderer Texture');
  finally
    T.Free;
  end;
end;

procedure cTextureTests.TestFromSDL;
var
  Raw: PSDL_Texture;
  T: cCHXSDL3Texture;
  Surf: cCHXSDL3Surface;
  Canvas: cCHXSDL3Texture;
  R8, G8, B8, A8: Byte;
  BM: TSDL_BlendMode;
  SM: TSDL_ScaleMode;
  CW, CH: CFloat;
begin
  Raw := SDL_CreateTexture(FRender.SDLRenderer, SDL_PIXELFORMAT_RGBA32,
    SDL_TEXTUREACCESS_STATIC, 2, 2);
  MustTrue(Raw <> nil, 'raw static texture created');
  Surf := PatternSurface;
  try
    MustTrue(SDL_UpdateTexture(Raw, nil, Surf.Pixels, Surf.Pitch),
      'raw static texture filled');
  finally
    Surf.Free;
  end;
  SDL_SetTextureColorMod(Raw, 200, 100, 50);
  SDL_SetTextureAlphaMod(Raw, 128);
  SDL_SetTextureBlendMode(Raw, SDL_BLENDMODE_ADD);
  SDL_SetTextureScaleMode(Raw, SDL_SCALEMODE_NEAREST);

  // Convert to an internal target without taking ownership.
  T := cCHXSDL3Texture.CreateFromSDL(FRender, Raw, False, True);
  try
    MustTrue(T.IsLoaded, 'convert IsLoaded');
    MustTrue(T.IsTarget, 'convert IsTarget');
    MustTrue(T.Texture <> Raw, 'convert creates new texture');
    MustEqual(Int64(T.Width), 2, 'convert Width');
    MustEqual(Int64(T.Height), 2, 'convert Height');
    MustEqual(Int64(T.Format), Int64(SDL_PIXELFORMAT_RGBA32),
      'convert Format');
    MustEqual(Int64(T.Access), Int64(SDL_TEXTUREACCESS_TARGET),
      'convert Access');
    CheckPixel(T, 0, 0, 255, 0, 0, 255, 'convert pixel (0,0)');
    CheckPixel(T, 1, 1, 255, 255, 0, 255, 'convert pixel (1,1)');

    MustTrue(SDL_GetTextureColorMod(Raw, @R8, @G8, @B8),
      'source color mod readable');
    MustEqual(Int64(R8), 200, 'source color R restored');
    MustEqual(Int64(G8), 100, 'source color G restored');
    MustEqual(Int64(B8), 50, 'source color B restored');
    MustTrue(SDL_GetTextureAlphaMod(Raw, @A8),
      'source alpha mod readable');
    MustEqual(Int64(A8), 128, 'source alpha restored');
    SDL_GetTextureBlendMode(Raw, @BM);
    MustEqual(Int64(BM), Int64(SDL_BLENDMODE_ADD),
      'source blend restored');
    SDL_GetTextureScaleMode(Raw, @SM);
    MustEqual(Int64(SM), Int64(SDL_SCALEMODE_NEAREST),
      'source scale mode restored');

    MustTrue(T.GetColorMod(R8, G8, B8), 'new texture color mod');
    MustEqual(Int64(R8), 255, 'new texture color R');
    MustEqual(Int64(G8), 255, 'new texture color G');
    MustEqual(Int64(B8), 255, 'new texture color B');
    MustTrue(T.GetAlphaMod(A8), 'new texture alpha mod');
    MustEqual(Int64(A8), 255, 'new texture alpha');
  finally
    T.Free;
  end;

  // Wrap without conversion; target-only operations must fail safely.
  SDL_SetTextureColorMod(Raw, 255, 255, 255);
  SDL_SetTextureAlphaMod(Raw, 255);
  SDL_SetTextureBlendMode(Raw, SDL_BLENDMODE_BLEND);
  T := cCHXSDL3Texture.CreateFromSDL(FRender, Raw, False, False);
  try
    MustTrue(T.IsLoaded, 'wrap IsLoaded');
    MustFalse(T.IsTarget, 'wrap IsTarget');
    MustTrue(T.Texture = Raw, 'wrap keeps pointer');
    MustEqual(Int64(T.Access), Int64(SDL_TEXTUREACCESS_STATIC),
      'wrap Access');
    MustEqual(Int64(T.Width), 2, 'wrap Width');
    MustEqual(Int64(T.Height), 2, 'wrap Height');
    MustFalse(T.SetAsRenderTarget, 'wrap SetAsRenderTarget');
    MustFalse(T.Clear(SDLFColor(0, 0, 0, 1)), 'wrap Clear');
    MustFalse(T.FlipH, 'wrap FlipH');
    MustFalse(T.Rotate90, 'wrap Rotate90');
    MustFalse(T.Scale(2), 'wrap Scale');
    MustFalse(T.Resize(2, 2), 'wrap Resize');
    MustFalse(T.Cut(0, 0, 1, 1), 'wrap Cut');
    MustFalse(T.Crop(0), 'wrap Crop');
    Surf := T.ReadSurface;
    try
      MustFalse(Surf.IsLoaded, 'wrap ReadSurface unloaded');
    finally
      Surf.Free;
    end;

    Canvas := NewCanvas(4, 4);
    try
      BeginCanvas(Canvas, 'wrap Draw');
      try
        MustTrue(T.Draw(0, 0), 'wrap Draw returns true');
      finally
        EndCanvas(Canvas, 'wrap Draw');
      end;
      CheckPixel(Canvas, 0, 0, 255, 0, 0, 255, 'wrap Draw (0,0)');
      CheckPixel(Canvas, 1, 1, 255, 255, 0, 255, 'wrap Draw (1,1)');
    finally
      Canvas.Free;
    end;
  finally
    T.Free;
  end;
  // Non-owned raw texture must still be alive after wrapper destruction.
  MustTrue(SDL_GetTextureSize(Raw, @CW, @CH), 'non-owned raw alive');
  MustTrue(SameValue(CW, 2, 0.001), 'non-owned raw width');
  MustTrue(SameValue(CH, 2, 0.001), 'non-owned raw height');
  SDL_DestroyTexture(Raw);

  // Owned conversion destroys the source texture after copying.
  Raw := SDL_CreateTexture(FRender.SDLRenderer, SDL_PIXELFORMAT_RGBA32,
    SDL_TEXTUREACCESS_STATIC, 2, 2);
  Surf := PatternSurface;
  try
    SDL_UpdateTexture(Raw, nil, Surf.Pixels, Surf.Pitch);
  finally
    Surf.Free;
  end;
  T := cCHXSDL3Texture.CreateFromSDL(FRender, Raw, True, True);
  try
    MustTrue(T.IsLoaded, 'owned convert loaded');
    MustTrue(T.Texture <> Raw, 'owned convert new pointer');
    CheckPixel(T, 0, 1, 0, 0, 255, 255, 'owned convert pixel (0,1)');
  finally
    T.Free;
  end;

  // Owned wrap destroys the texture when the wrapper is freed.
  Raw := SDL_CreateTexture(FRender.SDLRenderer, SDL_PIXELFORMAT_RGBA32,
    SDL_TEXTUREACCESS_STATIC, 2, 2);
  T := cCHXSDL3Texture.CreateFromSDL(FRender, Raw, True, False);
  try
    MustTrue(T.Texture = Raw, 'owned wrap keeps pointer');
  finally
    T.Free;
  end;

  T := cCHXSDL3Texture.CreateFromSDL(FRender, nil);
  try
    MustFalse(T.IsLoaded, 'nil SDL texture unloaded');
  finally
    T.Free;
  end;
end;

procedure cTextureTests.TestFromSurface;
var
  Raw: PSDL_Surface;
  T: cCHXSDL3Texture;
  Surf: cCHXSDL3Surface;
begin
  Raw := SDL_CreateSurface(2, 2, SDL_PIXELFORMAT_RGBA32);
  MustTrue(Raw <> nil, 'raw surface created');
  SDL_WriteSurfacePixel(Raw, 0, 0, 255, 0, 0, 255);
  SDL_WriteSurfacePixel(Raw, 1, 0, 0, 255, 0, 128);
  SDL_WriteSurfacePixel(Raw, 0, 1, 0, 0, 255, 255);
  SDL_WriteSurfacePixel(Raw, 1, 1, 255, 255, 0, 64);
  T := cCHXSDL3Texture.CreateFromSurface(FRender, Raw, False);
  SDL_DestroySurface(Raw);
  try
    MustTrue(T.IsLoaded, 'surface non-owned loaded');
    MustTrue(T.IsTarget, 'surface non-owned target');
    MustEqual(Int64(T.Width), 2, 'surface non-owned Width');
    MustEqual(Int64(T.Height), 2, 'surface non-owned Height');
    CheckPixel(T, 0, 0, 255, 0, 0, 255, 'surface pixel (0,0)');
    CheckPixel(T, 1, 0, 0, 255, 0, 128, 'surface pixel (1,0)');
    CheckPixel(T, 1, 1, 255, 255, 0, 64, 'surface pixel (1,1)');
  finally
    T.Free;
  end;

  Raw := SDL_CreateSurface(2, 2, SDL_PIXELFORMAT_RGBA32);
  SDL_WriteSurfacePixel(Raw, 0, 0, 10, 20, 30, 255);
  T := cCHXSDL3Texture.CreateFromSurface(FRender, Raw, True);
  try
    MustTrue(T.IsLoaded, 'surface owned loaded');
    CheckPixel(T, 0, 0, 10, 20, 30, 255, 'surface owned pixel');
  finally
    T.Free;
  end;

  Surf := PatternSurface;
  T := cCHXSDL3Texture.CreateFromSurface(FRender, Surf);
  Surf.Free;
  try
    MustTrue(T.IsLoaded, 'surface wrapper loaded');
    CheckPixel(T, 1, 0, 0, 255, 0, 255, 'surface wrapper pixel');
  finally
    T.Free;
  end;

  T := cCHXSDL3Texture.CreateFromSurface(FRender, PSDL_Surface(nil));
  try
    MustFalse(T.IsLoaded, 'nil surface unloaded');
  finally
    T.Free;
  end;

  Surf := nil;
  T := cCHXSDL3Texture.CreateFromSurface(FRender, Surf);
  try
    MustFalse(T.IsLoaded, 'nil surface wrapper unloaded');
  finally
    T.Free;
  end;
end;

procedure cTextureTests.TestFromFileAndLoad;
var
  Surf, Surf2: cCHXSDL3Surface;
  T: cCHXSDL3Texture;
  FileName: String;
  Raw: PSDL_Texture;
  CW, CH: CFloat;
begin
  FileName := FDir + 'pattern.bmp';
  Surf := cCHXSDL3Surface.Create(3, 2);
  try
    Surf.WritePixel(0, 0, 10, 20, 30, 255);
    Surf.WritePixel(1, 0, 40, 50, 60, 255);
    Surf.WritePixel(2, 0, 70, 80, 90, 255);
    Surf.WritePixel(0, 1, 100, 110, 120, 255);
    Surf.WritePixel(1, 1, 130, 140, 150, 255);
    Surf.WritePixel(2, 1, 160, 170, 180, 255);
    MustTrue(Surf.SaveBMP(FileName), 'SaveBMP test file');
  finally
    Surf.Free;
  end;

  T := cCHXSDL3Texture.CreateFromFile(FRender, FileName);
  try
    MustTrue(T.IsLoaded, 'file loaded');
    MustTrue(T.IsTarget, 'file target');
    MustEqual(Int64(T.Width), 3, 'file Width');
    MustEqual(Int64(T.Height), 2, 'file Height');
    MustEqual(Int64(T.Format), Int64(SDL_PIXELFORMAT_RGBA32),
      'file Format');
    CheckPixel(T, 0, 0, 10, 20, 30, 255, 'file pixel (0,0)');
    CheckPixel(T, 2, 1, 160, 170, 180, 255, 'file pixel (2,1)');

    MustTrue(T.LoadFromFile(FileName, haCenter, vaBottom),
      'LoadFromFile reload');
    MustTrue(T.HAlign = haCenter, 'LoadFromFile HAlign');
    MustTrue(T.VAlign = vaBottom, 'LoadFromFile VAlign');
    MustEqual(Int64(T.Width), 3, 'LoadFromFile Width');
    CheckPixel(T, 1, 0, 40, 50, 60, 255, 'LoadFromFile pixel (1,0)');

    Surf2 := PatternSurface;
    try
      MustTrue(T.LoadFromSurface(Surf2, haRight, vaMiddle),
        'LoadFromSurface wrapper');
    finally
      Surf2.Free;
    end;
    MustTrue(T.HAlign = haRight, 'LoadFromSurface HAlign');
    MustTrue(T.VAlign = vaMiddle, 'LoadFromSurface VAlign');
    MustEqual(Int64(T.Width), 2, 'LoadFromSurface Width');
    CheckPixel(T, 1, 1, 255, 255, 0, 255,
      'LoadFromSurface pixel (1,1)');

    Raw := SDL_CreateTexture(FRender.SDLRenderer, SDL_PIXELFORMAT_RGBA32,
      SDL_TEXTUREACCESS_STATIC, 2, 2);
    Surf2 := PatternSurface;
    try
      SDL_UpdateTexture(Raw, nil, Surf2.Pixels, Surf2.Pitch);
    finally
      Surf2.Free;
    end;
    MustTrue(T.LoadFromSDL(Raw, False, False, haLeft, vaTop),
      'LoadFromSDL wrap');
    MustTrue(T.Texture = Raw, 'LoadFromSDL keeps pointer');
    MustFalse(T.IsTarget, 'LoadFromSDL wrapped not target');
    MustTrue(T.LoadFromFile(FileName), 'LoadFromFile replaces wrap');
    MustTrue(SDL_GetTextureSize(Raw, @CW, @CH),
      'LoadFromFile keeps non-owned raw alive');
    MustTrue(SameValue(CW, 2, 0.001), 'raw alive width');
    SDL_DestroyTexture(Raw);
    MustEqual(Int64(T.Width), 3, 'after wrap reload Width');

    MustFalse(T.LoadFromFile(''), 'LoadFromFile empty fails');
    MustFalse(T.IsLoaded, 'LoadFromFile empty unloaded');
    MustFalse(T.LoadFromFile(FDir + 'missing.bmp'),
      'LoadFromFile missing fails');
    MustFalse(T.IsLoaded, 'LoadFromFile missing unloaded');
    MustFalse(T.LoadFromSurface(PSDL_Surface(nil)),
      'LoadFromSurface nil fails');
    MustFalse(T.LoadFromSDL(nil), 'LoadFromSDL nil fails');
  finally
    T.Free;
  end;

  T := cCHXSDL3Texture.CreateFromFile(FRender, FDir + 'missing.bmp');
  try
    MustFalse(T.IsLoaded, 'CreateFromFile missing unloaded');
  finally
    T.Free;
  end;

  T := cCHXSDL3Texture.CreateFromFile(FRender, '');
  try
    MustFalse(T.IsLoaded, 'CreateFromFile empty unloaded');
  finally
    T.Free;
  end;
end;

procedure cTextureTests.TestState;
var
  T: cCHXSDL3Texture;
  R8, G8, B8, A8: Byte;
  RF, GF, BF, AF: CFloat;
  Col: TSDL_Color;
  FCol: TSDL_FColor;
  Mode: TSDL_BlendMode;
  SMode: TSDL_ScaleMode;
begin
  T := cCHXSDL3Texture.Create(FRender, 2, 2);
  try
    MustTrue(T.SetColorMod(10, 20, 30), 'SetColorMod bytes');
    MustTrue(T.GetColorMod(R8, G8, B8), 'GetColorMod bytes');
    MustEqual(Int64(R8), 10, 'GetColorMod R');
    MustEqual(Int64(G8), 20, 'GetColorMod G');
    MustEqual(Int64(B8), 30, 'GetColorMod B');
    MustTrue(T.GetColorMod(Col), 'GetColorMod color');
    MustEqual(Int64(Col.r), 10, 'GetColorMod color R');
    MustEqual(Int64(Col.a), 255, 'GetColorMod color A');
    MustTrue(T.GetColorModFloat(RF, GF, BF), 'GetColorModFloat');
    MustTrue(Abs(RF - 10 / 255) < 0.01, 'GetColorModFloat R');
    MustTrue(Abs(GF - 20 / 255) < 0.01, 'GetColorModFloat G');
    MustTrue(Abs(BF - 30 / 255) < 0.01, 'GetColorModFloat B');

    Col := SDLColor(40, 50, 60, 1);
    MustTrue(T.SetColorMod(Col), 'SetColorMod color');
    MustTrue(T.GetColorMod(R8, G8, B8), 'GetColorMod color roundtrip');
    MustEqual(Int64(R8), 40, 'SetColorMod color R');
    MustEqual(Int64(G8), 50, 'SetColorMod color G');
    MustEqual(Int64(B8), 60, 'SetColorMod color B');

    MustTrue(T.SetColorModFloat(0.5, 0.25, 1), 'SetColorModFloat');
    MustTrue(T.GetColorModFloat(RF, GF, BF), 'GetColorModFloat 2');
    MustTrue(Abs(RF - 0.5) < 0.001, 'float R');
    MustTrue(Abs(GF - 0.25) < 0.001, 'float G');
    MustTrue(Abs(BF - 1) < 0.001, 'float B');
    MustTrue(T.GetColorMod(R8, G8, B8), 'GetColorMod after float');
    MustTrue(Abs(R8 - 128) <= 1, 'float to byte R');
    MustTrue(Abs(G8 - 64) <= 1, 'float to byte G');
    MustEqual(Int64(B8), 255, 'float to byte B');

    FCol := SDLFColor(1, 0.5, 0, 0.2);
    MustTrue(T.SetColorModFloat(FCol), 'SetColorModFloat color');
    MustTrue(T.GetColorModFloat(FCol), 'GetColorModFloat color');
    MustTrue(Abs(FCol.r - 1) < 0.001, 'float color R');
    MustTrue(Abs(FCol.a - 1) < 0.001, 'GetColorModFloat color A=1');
    MustTrue(T.GetColorMod(Col), 'GetColorMod after color');
    MustEqual(Int64(Col.a), 255, 'GetColorMod color sets A=255');

    MustTrue(T.SetAlphaMod(123), 'SetAlphaMod');
    MustTrue(T.GetAlphaMod(A8), 'GetAlphaMod');
    MustEqual(Int64(A8), 123, 'GetAlphaMod value');
    MustTrue(T.GetAlphaModFloat(AF), 'GetAlphaModFloat');
    MustTrue(Abs(AF - 123 / 255) < 0.01, 'GetAlphaModFloat value');
    MustTrue(T.SetAlphaModFloat(0.5), 'SetAlphaModFloat');
    MustTrue(T.GetAlphaModFloat(AF), 'GetAlphaModFloat 2');
    MustTrue(Abs(AF - 0.5) < 0.001, 'SetAlphaModFloat value');
    MustTrue(T.GetAlphaMod(A8), 'GetAlphaMod after float');
    MustTrue(Abs(A8 - 128) <= 1, 'alpha float to byte');

    MustTrue(T.SetBlendMode(SDL_BLENDMODE_NONE), 'SetBlendMode none');
    MustTrue(T.GetBlendMode(Mode), 'GetBlendMode none');
    MustEqual(Int64(Mode), Int64(SDL_BLENDMODE_NONE), 'BlendMode none');
    MustTrue(T.SetBlendMode(SDL_BLENDMODE_ADD), 'SetBlendMode add');
    MustTrue(T.GetBlendMode(Mode), 'GetBlendMode add');
    MustEqual(Int64(Mode), Int64(SDL_BLENDMODE_ADD), 'BlendMode add');
    MustTrue(T.SetBlendMode(SDL_BLENDMODE_BLEND),
      'SetBlendMode blend');

    MustTrue(T.SetScaleMode(SDL_SCALEMODE_NEAREST),
      'SetScaleMode nearest');
    MustTrue(T.GetScaleMode(SMode), 'GetScaleMode nearest');
    MustEqual(Int64(SMode), Int64(SDL_SCALEMODE_NEAREST),
      'ScaleMode nearest');
    MustEqual(Int64(T.ScaleMode), Int64(SDL_SCALEMODE_NEAREST),
      'ScaleMode property');
    T.ScaleMode := SDL_SCALEMODE_LINEAR;
    MustTrue(T.GetScaleMode(SMode), 'GetScaleMode linear');
    MustEqual(Int64(SMode), Int64(SDL_SCALEMODE_LINEAR),
      'ScaleMode property set');
  finally
    T.Free;
  end;
end;

procedure cTextureTests.TestTargetRect;
var
  T: cCHXSDL3Texture;
  Src, Dst, Res: TSDL_FRect;
begin
  T := cCHXSDL3Texture.Create(FRender, 2, 2);
  try
    Src.Init(0, 0, 100, 50);
    Dst.Init(10, 20, 200, 200);

    Res := T.TargetRect(Src, Dst, tsmStretchBoth, haCenter, vaMiddle);
    CheckRect(Res, 10, 20, 200, 200, 'TargetRect StretchBoth');

    Res := T.TargetRect(Src, Dst, tsmKeepRatio, haCenter, vaMiddle);
    CheckRect(Res, 10, 70, 200, 100, 'TargetRect KeepRatio');
    Res := T.TargetRect(Src, Dst, tsmKeepRatio, haLeft, vaTop);
    CheckRect(Res, 10, 20, 200, 100, 'TargetRect KeepRatio LT');
    Res := T.TargetRect(Src, Dst, tsmKeepRatio, haRight, vaBottom);
    CheckRect(Res, 10, 120, 200, 100, 'TargetRect KeepRatio RB');

    Res := T.TargetRect(Src, Dst, tsmKeepRatioMax, haCenter, vaMiddle);
    CheckRect(Res, -90, 20, 400, 200, 'TargetRect KeepRatioMax');
    Res := T.TargetRect(Src, Dst, tsmKeepRatioMax, haLeft, vaTop);
    CheckRect(Res, 10, 20, 400, 200, 'TargetRect KeepRatioMax LT');

    Res := T.TargetRect(Src, Dst, tsmStretchWidth, haCenter, vaMiddle);
    CheckRect(Res, 10, 95, 200, 50, 'TargetRect StretchWidth');
    Res := T.TargetRect(Src, Dst, tsmStretchWidthKR, haCenter, vaMiddle);
    CheckRect(Res, 10, 70, 200, 100, 'TargetRect StretchWidthKR');
    Res := T.TargetRect(Src, Dst, tsmStretchHeight, haCenter, vaMiddle);
    CheckRect(Res, 60, 20, 100, 200, 'TargetRect StretchHeight');
    Res := T.TargetRect(Src, Dst, tsmStretchHeightKR, haCenter, vaMiddle);
    CheckRect(Res, -90, 20, 400, 200, 'TargetRect StretchHeightKR');

    Res := T.TargetRect(Src, Dst, tsmKeepRatio, haCenter, vaMiddle, 5);
    CheckRect(Res, 15, 75, 200, 100, 'TargetRect offset');
    Res := T.TargetRect(Src, Dst, tsmKeepRatio, haRight, vaBottom, -5);
    CheckRect(Res, 5, 115, 200, 100, 'TargetRect negative offset');

    Src.Init(20, 10, 100, 50);
    Dst.Init(10, 20, 200, 200);
    Res := T.TargetRect(Src, Dst, tsmStretchBoth, haLeft, vaTop, 3);
    CheckRect(Res, 53, 63, 200, 200, 'TargetRect src offset');
    Res := T.TargetRect(Src, Dst, tsmKeepRatio, haCenter, vaMiddle);
    CheckRect(Res, 50, 90, 200, 100, 'TargetRect src offset center');

    Src.Init(0, 0, 100, 50);
    Dst.Init(10, 20, 0.5, 200);
    Res := T.TargetRect(Src, Dst);
    CheckRect(Res, 0, 0, 0, 0, 'TargetRect tiny dst');
    Dst.Init(10, 20, 200, 200);
    Src.Init(0, 0, 0, 50);
    Res := T.TargetRect(Src, Dst);
    CheckRect(Res, 0, 0, 0, 0, 'TargetRect zero src');
  finally
    T.Free;
  end;
end;

procedure cTextureTests.TestDraw;
var
  Canvas, Src: cCHXSDL3Texture;
  P: TSDL_FPoint;
begin
  Canvas := NewCanvas(16, 16);
  Src := CreatePattern2x2;
  try
    Src.ScaleMode := SDL_SCALEMODE_NEAREST;
    Src.HAlign := haCenter;
    Src.VAlign := vaMiddle;
    P := Src.Offset;
    MustTrue(SameValue(P.x, 1, 0.001), 'Offset center x');
    MustTrue(SameValue(P.y, 1, 0.001), 'Offset center y');

    BeginCanvas(Canvas, 'Draw center');
    try
      MustTrue(Src.Draw(8, 8), 'Draw center returns true');
    finally
      EndCanvas(Canvas, 'Draw center');
    end;
    CheckPixel(Canvas, 7, 7, 255, 0, 0, 255, 'Draw center TL');
    CheckPixel(Canvas, 8, 7, 0, 255, 0, 255, 'Draw center TR');
    CheckPixel(Canvas, 7, 8, 0, 0, 255, 255, 'Draw center BL');
    CheckPixel(Canvas, 8, 8, 255, 255, 0, 255, 'Draw center BR');
    CheckPixel(Canvas, 6, 6, 0, 0, 0, 255, 'Draw center outside');

    MustTrue(Canvas.Clear(SDLFColor(0, 0, 0, 1)), 'canvas clear 2');
    Src.SetOffset(0, 1);
    P := Src.Offset;
    MustTrue(SameValue(P.x, 0, 0.001), 'custom Offset x');
    MustTrue(SameValue(P.y, 1, 0.001), 'custom Offset y');
    BeginCanvas(Canvas, 'Draw custom offset');
    try
      MustTrue(Src.Draw(4, 5), 'Draw custom offset returns true');
    finally
      EndCanvas(Canvas, 'Draw custom offset');
    end;
    CheckPixel(Canvas, 4, 4, 255, 0, 0, 255,
      'Draw custom offset TL');
    CheckPixel(Canvas, 5, 5, 255, 255, 0, 255,
      'Draw custom offset BR');
    CheckPixel(Canvas, 3, 4, 0, 0, 0, 255,
      'Draw custom offset outside');

    Src.HAlign := haRight;
    P := Src.Offset;
    MustTrue(SameValue(P.x, 2, 0.001),
      'align change resets custom offset x');
    MustTrue(SameValue(P.y, 1, 0.001),
      'align change keeps derived offset y');

    // Box variants with tsmKeepRatio: source 2x2 in 8x4 box -> 4x4.
    MustTrue(Canvas.Clear(SDLFColor(0, 0, 0, 1)), 'canvas clear 3');
    BeginCanvas(Canvas, 'Draw box LT');
    try
      MustTrue(Src.Draw(2, 2, 8, 4, tsmKeepRatio, haLeft, vaTop),
        'Draw box LT returns true');
    finally
      EndCanvas(Canvas, 'Draw box LT');
    end;
    CheckPixel(Canvas, 2, 2, 255, 0, 0, 255, 'Draw box LT TL');
    CheckPixel(Canvas, 5, 5, 255, 255, 0, 255, 'Draw box LT BR');
    CheckPixel(Canvas, 6, 2, 0, 0, 0, 255, 'Draw box LT outside');

    MustTrue(Canvas.Clear(SDLFColor(0, 0, 0, 1)), 'canvas clear 4');
    BeginCanvas(Canvas, 'Draw box center');
    try
      MustTrue(Src.Draw(2, 2, 8, 4, tsmKeepRatio, haCenter, vaMiddle),
        'Draw box center returns true');
    finally
      EndCanvas(Canvas, 'Draw box center');
    end;
    CheckPixel(Canvas, 4, 2, 255, 0, 0, 255, 'Draw box center TL');
    CheckPixel(Canvas, 7, 5, 255, 255, 0, 255, 'Draw box center BR');
    CheckPixel(Canvas, 3, 2, 0, 0, 0, 255,
      'Draw box center left outside');

    MustTrue(Canvas.Clear(SDLFColor(0, 0, 0, 1)), 'canvas clear 5');
    BeginCanvas(Canvas, 'Draw box right bottom');
    try
      MustTrue(Src.Draw(2, 2, 8, 4, tsmKeepRatio, haRight, vaBottom),
        'Draw box RB returns true');
    finally
      EndCanvas(Canvas, 'Draw box right bottom');
    end;
    CheckPixel(Canvas, 6, 2, 255, 0, 0, 255, 'Draw box RB TL');
    CheckPixel(Canvas, 9, 5, 255, 255, 0, 255, 'Draw box RB BR');
    CheckPixel(Canvas, 5, 2, 0, 0, 0, 255, 'Draw box RB outside');

    MustTrue(Canvas.Clear(SDLFColor(0, 0, 0, 1)), 'canvas clear 6');
    BeginCanvas(Canvas, 'Draw box offset');
    try
      MustTrue(Src.Draw(2, 2, 8, 4, tsmKeepRatio, haLeft, vaTop, 1),
        'Draw box offset returns true');
    finally
      EndCanvas(Canvas, 'Draw box offset');
    end;
    CheckPixel(Canvas, 3, 3, 255, 0, 0, 255, 'Draw box offset TL');
    CheckPixel(Canvas, 6, 6, 255, 255, 0, 255, 'Draw box offset BR');
    CheckPixel(Canvas, 2, 2, 0, 0, 0, 255, 'Draw box offset outside');

    MustTrue(Canvas.Clear(SDLFColor(0, 0, 0, 1)), 'canvas clear 7');
    BeginCanvas(Canvas, 'Draw box keep ratio max');
    try
      MustTrue(Src.Draw(2, 2, 8, 4, tsmKeepRatioMax, haCenter,
        vaMiddle), 'Draw box KRM returns true');
    finally
      EndCanvas(Canvas, 'Draw box keep ratio max');
    end;
    CheckPixel(Canvas, 2, 0, 255, 0, 0, 255, 'Draw box KRM TL');
    CheckPixel(Canvas, 9, 7, 255, 255, 0, 255, 'Draw box KRM BR');
    CheckPixel(Canvas, 1, 0, 0, 0, 0, 255, 'Draw box KRM outside');
  finally
    Src.Free;
    Canvas.Free;
  end;
end;

procedure cTextureTests.TestDrawRectAndParts;
var
  Canvas, Src: cCHXSDL3Texture;
  ASrc: TSDL_FRect;
begin
  Canvas := NewCanvas(8, 8);
  Src := CreatePattern2x2;
  try
    Src.ScaleMode := SDL_SCALEMODE_NEAREST;
    Src.HAlign := haLeft;
    Src.VAlign := vaTop;
    ASrc.Init(1, 0, 1, 2); // green above yellow column

    BeginCanvas(Canvas, 'DrawRect point');
    try
      MustTrue(Src.DrawRect(ASrc, 4, 4), 'DrawRect point returns true');
    finally
      EndCanvas(Canvas, 'DrawRect point');
    end;
    CheckPixel(Canvas, 4, 4, 0, 255, 0, 255, 'DrawRect point top');
    CheckPixel(Canvas, 4, 5, 255, 255, 0, 255,
      'DrawRect point bottom');
    CheckPixel(Canvas, 5, 4, 0, 0, 0, 255, 'DrawRect point outside');
    CheckPixel(Canvas, 3, 4, 0, 0, 0, 255,
      'DrawRect point outside left');

    MustTrue(Canvas.Clear(SDLFColor(0, 0, 0, 1)), 'canvas clear 8');
    BeginCanvas(Canvas, 'DrawRect box');
    try
      MustTrue(Src.DrawRect(ASrc, 0, 0, 4, 4, tsmStretchBoth,
        haCenter, vaMiddle), 'DrawRect box returns true');
    finally
      EndCanvas(Canvas, 'DrawRect box');
    end;
    CheckPixel(Canvas, 0, 0, 0, 255, 0, 255, 'DrawRect box top-left');
    CheckPixel(Canvas, 3, 1, 0, 255, 0, 255, 'DrawRect box top-right');
    CheckPixel(Canvas, 0, 2, 255, 255, 0, 255,
      'DrawRect box bottom-left');
    CheckPixel(Canvas, 3, 3, 255, 255, 0, 255,
      'DrawRect box bottom-right');

    MustTrue(Canvas.Clear(SDLFColor(0, 0, 0, 1)), 'canvas clear 9');
    BeginCanvas(Canvas, 'DrawRect keep ratio');
    try
      MustTrue(Src.DrawRect(ASrc, 2, 2, 4, 4, tsmKeepRatio,
        haCenter, vaMiddle), 'DrawRect KR returns true');
    finally
      EndCanvas(Canvas, 'DrawRect keep ratio');
    end;
    CheckPixel(Canvas, 3, 2, 0, 255, 0, 255, 'DrawRect KR top');
    CheckPixel(Canvas, 4, 5, 255, 255, 0, 255, 'DrawRect KR bottom');
    CheckPixel(Canvas, 2, 2, 0, 0, 0, 255, 'DrawRect KR outside');

    MustTrue(Canvas.Clear(SDLFColor(0, 0, 0, 1)), 'canvas clear 10');
    BeginCanvas(Canvas, 'DrawPartEx point');
    try
      MustTrue(Src.DrawPartEx(ASrc, 3, 3), 'DrawPartEx point true');
    finally
      EndCanvas(Canvas, 'DrawPartEx point');
    end;
    CheckPixel(Canvas, 3, 3, 0, 255, 0, 255, 'DrawPartEx point top');
    CheckPixel(Canvas, 3, 4, 255, 255, 0, 255,
      'DrawPartEx point bottom');

    MustTrue(Canvas.Clear(SDLFColor(0, 0, 0, 1)), 'canvas clear 11');
    ASrc.Init(0, 0, 2, 2);
    BeginCanvas(Canvas, 'DrawPartEx flip');
    try
      MustTrue(Src.DrawPartEx(ASrc, 0, 0, 2, 2, 0, True,
        SDL_FLIP_HORIZONTAL, tsmStretchBoth, haCenter, vaMiddle),
        'DrawPartEx flip returns true');
    finally
      EndCanvas(Canvas, 'DrawPartEx flip');
    end;
    CheckPixel(Canvas, 0, 0, 0, 255, 0, 255, 'DrawPartEx flip TL');
    CheckPixel(Canvas, 1, 0, 255, 0, 0, 255, 'DrawPartEx flip TR');
    CheckPixel(Canvas, 0, 1, 255, 255, 0, 255, 'DrawPartEx flip BL');
    CheckPixel(Canvas, 1, 1, 0, 0, 255, 255, 'DrawPartEx flip BR');

    MustTrue(Canvas.Clear(SDLFColor(0, 0, 0, 1)), 'canvas clear 12');
    BeginCanvas(Canvas, 'DrawPartEx rotate');
    try
      MustTrue(Src.DrawPartEx(ASrc, 0, 0, 2, 2, 90, True,
        SDL_FLIP_NONE, tsmStretchBoth, haCenter, vaMiddle),
        'DrawPartEx rotate returns true');
    finally
      EndCanvas(Canvas, 'DrawPartEx rotate');
    end;
    CheckPixel(Canvas, 0, 0, 0, 0, 255, 255,
      'DrawPartEx rotate TL');
    CheckPixel(Canvas, 1, 0, 255, 0, 0, 255,
      'DrawPartEx rotate TR');
    CheckPixel(Canvas, 0, 1, 255, 255, 0, 255,
      'DrawPartEx rotate BL');
    CheckPixel(Canvas, 1, 1, 0, 255, 0, 255,
      'DrawPartEx rotate BR');
  finally
    Src.Free;
    Canvas.Free;
  end;
end;

procedure cTextureTests.TestDrawEx;
var
  Canvas, Src: cCHXSDL3Texture;
begin
  Canvas := NewCanvas(8, 8);
  Src := CreatePattern2x2;
  try
    Src.ScaleMode := SDL_SCALEMODE_NEAREST;
    BeginCanvas(Canvas, 'DrawEx box rotate');
    try
      MustTrue(Src.DrawEx(2, 2, 4, 4, 90, True, SDL_FLIP_NONE,
        tsmStretchBoth, haLeft, vaTop), 'DrawEx box 90 returns true');
    finally
      EndCanvas(Canvas, 'DrawEx box rotate');
    end;
    CheckPixel(Canvas, 4, 2, 255, 0, 0, 255, 'DrawEx 90 top-right top');
    CheckPixel(Canvas, 5, 3, 255, 0, 0, 255, 'DrawEx 90 top-right');
    CheckPixel(Canvas, 2, 2, 0, 0, 255, 255, 'DrawEx 90 top-left');
    CheckPixel(Canvas, 5, 5, 0, 255, 0, 255, 'DrawEx 90 bottom-right');
    CheckPixel(Canvas, 2, 5, 255, 255, 0, 255, 'DrawEx 90 bottom-left');

    MustTrue(Canvas.Clear(SDLFColor(0, 0, 0, 1)), 'canvas clear 13');
    BeginCanvas(Canvas, 'DrawEx box flip');
    try
      MustTrue(Src.DrawEx(0, 0, 4, 4, 0, True, SDL_FLIP_HORIZONTAL,
        tsmStretchBoth, haLeft, vaTop), 'DrawEx flip returns true');
    finally
      EndCanvas(Canvas, 'DrawEx box flip');
    end;
    CheckPixel(Canvas, 0, 0, 0, 255, 0, 255, 'DrawEx flip TL');
    CheckPixel(Canvas, 3, 0, 255, 0, 0, 255, 'DrawEx flip TR');
    CheckPixel(Canvas, 0, 3, 255, 255, 0, 255, 'DrawEx flip BL');
    CheckPixel(Canvas, 3, 3, 0, 0, 255, 255, 'DrawEx flip BR');

    Src.HAlign := haLeft;
    Src.VAlign := vaTop;
    MustTrue(Canvas.Clear(SDLFColor(0, 0, 0, 1)), 'canvas clear 14');
    BeginCanvas(Canvas, 'DrawEx point flip V');
    try
      MustTrue(Src.DrawEx(2, 2, 0, False, SDL_FLIP_VERTICAL),
        'DrawEx point flip V returns true');
    finally
      EndCanvas(Canvas, 'DrawEx point flip V');
    end;
    CheckPixel(Canvas, 2, 2, 0, 0, 255, 255, 'DrawEx point flipV TL');
    CheckPixel(Canvas, 3, 2, 255, 255, 0, 255, 'DrawEx point flipV TR');
    CheckPixel(Canvas, 2, 3, 255, 0, 0, 255, 'DrawEx point flipV BL');
    CheckPixel(Canvas, 3, 3, 0, 255, 0, 255, 'DrawEx point flipV BR');

    MustTrue(Canvas.Clear(SDLFColor(0, 0, 0, 1)), 'canvas clear 15');
    BeginCanvas(Canvas, 'DrawEx point pivot');
    try
      MustTrue(Src.DrawEx(4, 4, 45, False, SDL_FLIP_NONE),
        'DrawEx point pivot returns true');
      MustTrue(Src.DrawEx(2, 2, 4, 4, 30, False, SDL_FLIP_NONE,
        tsmStretchBoth, haLeft, vaTop),
        'DrawEx box pivot returns true');
    finally
      EndCanvas(Canvas, 'DrawEx point pivot');
    end;
  finally
    Src.Free;
    Canvas.Free;
  end;
end;

procedure cTextureTests.TestDrawTiled;
var
  Canvas, Src: cCHXSDL3Texture;
  ASrc: TSDL_FRect;
begin
  Canvas := NewCanvas(4, 4);
  Src := CreatePattern2x2;
  try
    Src.ScaleMode := SDL_SCALEMODE_NEAREST;
    BeginCanvas(Canvas, 'DrawTiled 1');
    try
      MustTrue(Src.DrawTiled(0, 0, 4, 4, 1),
        'DrawTiled scale 1 returns true');
    finally
      EndCanvas(Canvas, 'DrawTiled 1');
    end;
    CheckPixel(Canvas, 0, 0, 255, 0, 0, 255, 'DrawTiled (0,0)');
    CheckPixel(Canvas, 1, 0, 0, 255, 0, 255, 'DrawTiled (1,0)');
    CheckPixel(Canvas, 0, 1, 0, 0, 255, 255, 'DrawTiled (0,1)');
    CheckPixel(Canvas, 1, 1, 255, 255, 0, 255, 'DrawTiled (1,1)');
    CheckPixel(Canvas, 2, 0, 255, 0, 0, 255, 'DrawTiled (2,0)');
    CheckPixel(Canvas, 2, 1, 0, 0, 255, 255, 'DrawTiled (2,1)');
    CheckPixel(Canvas, 3, 3, 255, 255, 0, 255, 'DrawTiled (3,3)');

    MustTrue(Src.SetScaleMode(SDL_SCALEMODE_NEAREST),
      'DrawTiled nearest');
    MustTrue(Canvas.Clear(SDLFColor(0, 0, 0, 1)), 'canvas clear 16');
    BeginCanvas(Canvas, 'DrawTiled 2');
    try
      MustTrue(Src.DrawTiled(0, 0, 4, 4, 2),
        'DrawTiled scale 2 returns true');
    finally
      EndCanvas(Canvas, 'DrawTiled 2');
    end;
    CheckPixel(Canvas, 0, 0, 255, 0, 0, 255, 'DrawTiled 2 (0,0)');
    CheckPixel(Canvas, 1, 1, 255, 0, 0, 255, 'DrawTiled 2 (1,1)');
    CheckPixel(Canvas, 2, 0, 0, 255, 0, 255, 'DrawTiled 2 (2,0)');
    CheckPixel(Canvas, 1, 2, 0, 0, 255, 255, 'DrawTiled 2 (1,2)');
    CheckPixel(Canvas, 3, 3, 255, 255, 0, 255, 'DrawTiled 2 (3,3)');

    MustTrue(Canvas.Clear(SDLFColor(0, 0, 0, 1)), 'canvas clear 17');
    ASrc.Init(1, 0, 1, 2);
    BeginCanvas(Canvas, 'DrawTiled src');
    try
      MustTrue(Src.DrawTiled(ASrc, 0, 0, 3, 2, 1),
        'DrawTiled source rect returns true');
    finally
      EndCanvas(Canvas, 'DrawTiled src');
    end;
    CheckPixel(Canvas, 0, 0, 0, 255, 0, 255, 'DrawTiled src (0,0)');
    CheckPixel(Canvas, 2, 0, 0, 255, 0, 255, 'DrawTiled src (2,0)');
    CheckPixel(Canvas, 1, 1, 255, 255, 0, 255, 'DrawTiled src (1,1)');

    MustFalse(Src.DrawTiled(0, 0, 0, 4, 1), 'DrawTiled zero width');
    MustFalse(Src.DrawTiled(0, 0, 4, 4, 0), 'DrawTiled zero scale');
    ASrc.Init(0, 0, 0, 2);
    MustFalse(Src.DrawTiled(ASrc, 0, 0, 4, 4, 1),
      'DrawTiled zero src width');
  finally
    Src.Free;
    Canvas.Free;
  end;
end;

procedure cTextureTests.TestPixelsSlow;
var
  T: cCHXSDL3Texture;
  Surf: cCHXSDL3Surface;
  S: cCHXSDL3Surface;
  PR, PG, PB, PA: Byte;
  Buf: Pointer;
begin
  T := CreatePattern2x2;
  try
    Surf := T.ReadSurface;
    try
      MustTrue(Surf.IsLoaded, 'ReadSurface loaded');
      MustEqual(Int64(Surf.Width), 2, 'ReadSurface Width');
      MustEqual(Int64(Surf.Height), 2, 'ReadSurface Height');
      MustTrue(Surf.ReadPixel(0, 0, PR, PG, PB, PA),
        'ReadSurface pixel read');
      MustEqual(Int64(PR), 255, 'ReadSurface R');
      MustEqual(Int64(PA), 255, 'ReadSurface A');
    finally
      Surf.Free;
    end;

    Surf := cCHXSDL3Surface.Create(2, 2);
    try
      Surf.Fill(SDLColor(10, 20, 30, 255));
      MustTrue(T.UpdateFromSurface(Surf), 'UpdateFromSurface raw');
    finally
      Surf.Free;
    end;
    CheckPixel(T, 1, 1, 10, 20, 30, 255,
      'UpdateFromSurface raw pixel');

    Surf := cCHXSDL3Surface.Create(2, 2);
    try
      Surf.WritePixel(0, 0, 12, 34, 56, 78);
      Surf.WritePixel(1, 0, 90, 100, 110, 255);
      Surf.WritePixel(0, 1, 120, 130, 140, 255);
      Surf.WritePixel(1, 1, 150, 160, 170, 255);
      MustTrue(T.UpdateFromSurface(Surf), 'UpdateFromSurface wrapper');
    finally
      Surf.Free;
    end;
    CheckPixel(T, 0, 0, 12, 34, 56, 78,
      'UpdateFromSurface wrapper pixel');

    // Different size: nearest scaling up.
    Surf := cCHXSDL3Surface.Create(1, 1);
    try
      Surf.WritePixel(0, 0, 200, 100, 50, 255);
      MustTrue(T.UpdateFromSurface(Surf), 'UpdateFromSurface scale up');
    finally
      Surf.Free;
    end;
    CheckPixel(T, 0, 0, 200, 100, 50, 255,
      'UpdateFromSurface scale up (0,0)');
    CheckPixel(T, 1, 1, 200, 100, 50, 255,
      'UpdateFromSurface scale up (1,1)');

    // Different surface format: converted to texture format.
    Surf := cCHXSDL3Surface.Create(2, 2, SDL_PIXELFORMAT_ARGB8888);
    try
      Surf.WritePixel(1, 0, 7, 8, 9, 255);
      MustTrue(T.UpdateFromSurface(Surf), 'UpdateFromSurface convert');
    finally
      Surf.Free;
    end;
    CheckPixel(T, 1, 0, 7, 8, 9, 255,
      'UpdateFromSurface convert pixel');

    // UpdatePixels with a buffer in the texture format.
    Surf := cCHXSDL3Surface.Create(2, 2, T.Format);
    try
      Surf.WritePixel(0, 0, 11, 22, 33, 44);
      Surf.WritePixel(1, 1, 55, 66, 77, 88);
      MustTrue(T.UpdatePixels(Surf.Pixels, Surf.Pitch),
        'UpdatePixels returns true');
    finally
      Surf.Free;
    end;
    CheckPixel(T, 0, 0, 11, 22, 33, 44, 'UpdatePixels pixel (0,0)');
    CheckPixel(T, 1, 1, 55, 66, 77, 88, 'UpdatePixels pixel (1,1)');

    S := nil;
    MustFalse(T.UpdateFromSurface(PSDL_Surface(nil)),
      'UpdateFromSurface nil raw');
    MustFalse(T.UpdateFromSurface(S),
      'UpdateFromSurface nil wrapper');
    MustFalse(T.UpdatePixels(nil, 8), 'UpdatePixels nil buffer');
    GetMem(Buf, 16);
    try
      FillChar(Buf^, 16, 0);
      MustFalse(T.UpdatePixels(Buf, 0), 'UpdatePixels zero pitch');
    finally
      FreeMem(Buf);
    end;
  finally
    T.Free;
  end;
end;

procedure cTextureTests.TestFlip;
var
  T: cCHXSDL3Texture;
  R8, G8, B8, A8: Byte;
  Mode: TSDL_BlendMode;
  SMode: TSDL_ScaleMode;
begin
  T := CreatePattern2x2;
  try
    MustTrue(T.SetColorMod(100, 150, 200), 'Flip state color');
    MustTrue(T.SetAlphaMod(180), 'Flip state alpha');
    MustTrue(T.SetBlendMode(SDL_BLENDMODE_ADD), 'Flip state blend');
    MustTrue(T.SetScaleMode(SDL_SCALEMODE_NEAREST), 'Flip state scale');
    MustTrue(T.FlipH, 'FlipH returns true');
    CheckFlipH(T, 'FlipH');
    MustTrue(T.GetColorMod(R8, G8, B8), 'FlipH color readable');
    MustEqual(Int64(R8), 100, 'FlipH color R');
    MustEqual(Int64(G8), 150, 'FlipH color G');
    MustEqual(Int64(B8), 200, 'FlipH color B');
    MustTrue(T.GetAlphaMod(A8), 'FlipH alpha readable');
    MustEqual(Int64(A8), 180, 'FlipH alpha');
    MustTrue(T.GetBlendMode(Mode), 'FlipH blend readable');
    MustEqual(Int64(Mode), Int64(SDL_BLENDMODE_ADD), 'FlipH blend');
    MustTrue(T.GetScaleMode(SMode), 'FlipH scale readable');
    MustEqual(Int64(SMode), Int64(SDL_SCALEMODE_NEAREST),
      'FlipH scale');
  finally
    T.Free;
  end;

  T := CreatePattern2x2;
  try
    MustTrue(T.FlipV, 'FlipV returns true');
    CheckFlipV(T, 'FlipV');
  finally
    T.Free;
  end;

  T := CreatePattern2x2;
  try
    MustTrue(T.Flip(SDL_FLIP_HORIZONTAL), 'Flip H returns true');
    MustTrue(T.Flip(SDL_FLIP_VERTICAL), 'Flip HV returns true');
    CheckPixel(T, 0, 0, 255, 255, 0, 255, 'Flip HV (0,0)');
    CheckPixel(T, 1, 0, 0, 0, 255, 255, 'Flip HV (1,0)');
    CheckPixel(T, 0, 1, 0, 255, 0, 255, 'Flip HV (0,1)');
    CheckPixel(T, 1, 1, 255, 0, 0, 255, 'Flip HV (1,1)');
    MustTrue(T.Flip(SDL_FLIP_NONE), 'Flip none returns true');
    CheckPixel(T, 0, 0, 255, 255, 0, 255, 'Flip none unchanged');
  finally
    T.Free;
  end;
end;

procedure cTextureTests.TestRotate;
var
  T: cCHXSDL3Texture;
begin
  T := CreatePattern2x2;
  try
    MustTrue(T.Rotate90, 'Rotate90 returns true');
    CheckRotate90(T, 'Rotate90');
    MustEqual(Int64(T.Width), 2, 'Rotate90 square Width');
  finally
    T.Free;
  end;

  T := CreatePattern2x2;
  try
    MustTrue(T.Rotate180, 'Rotate180 returns true');
    CheckRotate180(T, 'Rotate180');
  finally
    T.Free;
  end;

  T := CreatePattern2x2;
  try
    MustTrue(T.Rotate270, 'Rotate270 returns true');
    CheckRotate270(T, 'Rotate270');
  finally
    T.Free;
  end;

  T := CreatePattern4x2;
  try
    MustTrue(T.Rotate90, 'Rotate90 4x2 returns true');
    MustEqual(Int64(T.Width), 2, 'Rotate90 4x2 Width');
    MustEqual(Int64(T.Height), 4, 'Rotate90 4x2 Height');
    CheckPixel(T, 0, 0, 10, 120, 30, 255, 'Rotate90 (0,0)');
    CheckPixel(T, 1, 0, 10, 20, 30, 255, 'Rotate90 (1,0)');
    CheckPixel(T, 0, 3, 130, 120, 30, 255, 'Rotate90 (0,3)');
    CheckPixel(T, 1, 3, 130, 20, 30, 255, 'Rotate90 (1,3)');
  finally
    T.Free;
  end;

  T := CreatePattern4x2;
  try
    MustTrue(T.Rotate270, 'Rotate270 4x2 returns true');
    MustEqual(Int64(T.Width), 2, 'Rotate270 4x2 Width');
    MustEqual(Int64(T.Height), 4, 'Rotate270 4x2 Height');
    CheckPixel(T, 0, 0, 130, 20, 30, 255, 'Rotate270 (0,0)');
    CheckPixel(T, 0, 3, 10, 20, 30, 255, 'Rotate270 (0,3)');
    CheckPixel(T, 1, 3, 10, 120, 30, 255, 'Rotate270 (1,3)');
  finally
    T.Free;
  end;

  T := CreatePattern2x2;
  try
    MustTrue(T.Rotate(0), 'Rotate 0 returns true');
    MustEqual(Int64(T.Width), 2, 'Rotate 0 Width');
    CheckPixel(T, 0, 0, 255, 0, 0, 255, 'Rotate 0 unchanged');
    MustTrue(T.Rotate(90, False), 'Rotate 90 no crop returns true');
    MustEqual(Int64(T.Width), 3, 'Rotate 90 no crop Width');
    MustEqual(Int64(T.Height), 3, 'Rotate 90 no crop Height');
  finally
    T.Free;
  end;

  T := CreatePattern4x2;
  try
    MustTrue(T.Rotate(45, True), 'Rotate 45 crop returns true');
    MustTrue(T.IsLoaded, 'Rotate 45 crop loaded');
    MustTrue(T.Width >= 1, 'Rotate 45 crop Width');
    MustTrue(T.Height >= 1, 'Rotate 45 crop Height');
  finally
    T.Free;
  end;
end;

procedure cTextureTests.TestScaleResize;
var
  T: cCHXSDL3Texture;
begin
  T := CreatePattern2x2;
  try
    MustTrue(T.SetScaleMode(SDL_SCALEMODE_NEAREST), 'Scale nearest');
    MustTrue(T.Scale(2), 'Scale 2 returns true');
    MustEqual(Int64(T.Width), 4, 'Scale 2 Width');
    MustEqual(Int64(T.Height), 4, 'Scale 2 Height');
    CheckPixel(T, 0, 0, 255, 0, 0, 255, 'Scale 2 (0,0)');
    CheckPixel(T, 1, 1, 255, 0, 0, 255, 'Scale 2 (1,1)');
    CheckPixel(T, 2, 0, 0, 255, 0, 255, 'Scale 2 (2,0)');
    CheckPixel(T, 3, 1, 0, 255, 0, 255, 'Scale 2 (3,1)');
    CheckPixel(T, 0, 2, 0, 0, 255, 255, 'Scale 2 (0,2)');
    CheckPixel(T, 3, 3, 255, 255, 0, 255, 'Scale 2 (3,3)');
  finally
    T.Free;
  end;

  T := CreatePattern2x2;
  try
    MustTrue(T.Scale(0.5), 'Scale 0.5 returns true');
    MustEqual(Int64(T.Width), 1, 'Scale 0.5 Width');
    MustEqual(Int64(T.Height), 1, 'Scale 0.5 Height');
  finally
    T.Free;
  end;

  T := CreatePattern2x2;
  try
    MustTrue(T.Scale(2, 3), 'Scale 2x3 returns true');
    MustEqual(Int64(T.Width), 4, 'Scale 2x3 Width');
    MustEqual(Int64(T.Height), 6, 'Scale 2x3 Height');
  finally
    T.Free;
  end;

  T := CreatePattern2x2;
  try
    MustFalse(T.Scale(0), 'Scale 0 fails');
    MustFalse(T.Scale(-1), 'Scale negative fails');
    MustFalse(T.Scale(2, 0), 'Scale zero axis fails');
    MustEqual(Int64(T.Width), 2, 'failed Scale keeps Width');
    MustEqual(Int64(T.Height), 2, 'failed Scale keeps Height');
    CheckPixel(T, 0, 0, 255, 0, 0, 255, 'failed Scale keeps pixel');
  finally
    T.Free;
  end;

  T := CreatePattern2x2;
  try
    MustTrue(T.SetScaleMode(SDL_SCALEMODE_NEAREST), 'Resize nearest');
    MustTrue(T.Resize(4, 4), 'Resize 4x4 returns true');
    MustEqual(Int64(T.Width), 4, 'Resize 4x4 Width');
    MustEqual(Int64(T.Height), 4, 'Resize 4x4 Height');
    CheckPixel(T, 0, 0, 255, 0, 0, 255, 'Resize 4x4 (0,0)');
    CheckPixel(T, 3, 3, 255, 255, 0, 255, 'Resize 4x4 (3,3)');
    MustFalse(T.Resize(0, 2), 'Resize zero fails');
    MustFalse(T.Resize(-1, 2), 'Resize negative fails');
    MustEqual(Int64(T.Width), 4, 'failed Resize keeps Width');
    MustEqual(Int64(T.Height), 4, 'failed Resize keeps Height');
    MustTrue(T.Resize(4, 4), 'Resize same size returns true');
    MustEqual(Int64(T.Width), 4, 'Resize same Width');
  finally
    T.Free;
  end;
end;

procedure cTextureTests.TestCutCrop;
var
  T: cCHXSDL3Texture;
  Surf: cCHXSDL3Surface;
  X, Y: Integer;
begin
  T := CreatePattern4x2;
  try
    MustTrue(T.Cut(1, 0, 2, 2), 'Cut returns true');
    MustEqual(Int64(T.Width), 2, 'Cut Width');
    MustEqual(Int64(T.Height), 2, 'Cut Height');
    CheckPixel(T, 0, 0, 50, 20, 30, 255, 'Cut (0,0)');
    CheckPixel(T, 1, 0, 90, 20, 30, 255, 'Cut (1,0)');
    CheckPixel(T, 0, 1, 50, 120, 30, 255, 'Cut (0,1)');
    CheckPixel(T, 1, 1, 90, 120, 30, 255, 'Cut (1,1)');
    MustFalse(T.Cut(1, 0, 2, 2), 'Cut out of bounds fails');
    MustFalse(T.Cut(-1, 0, 1, 1), 'Cut negative fails');
    MustFalse(T.Cut(0, 0, 0, 1), 'Cut zero fails');
    MustEqual(Int64(T.Width), 2, 'failed Cut keeps Width');
    CheckPixel(T, 0, 0, 50, 20, 30, 255, 'failed Cut keeps pixel');
    MustTrue(T.Cut(0, 0, 2, 2), 'Cut full rect returns true');
    MustEqual(Int64(T.Width), 2, 'Cut full Width');
  finally
    T.Free;
  end;

  Surf := cCHXSDL3Surface.Create(4, 4);
  try
    for Y := 0 to 3 do
      for X := 0 to 3 do
        Surf.WritePixel(X, Y, 0, 0, 0, 0);
    Surf.WritePixel(1, 1, 255, 0, 0, 255);
    Surf.WritePixel(2, 2, 0, 255, 0, 255);
    Surf.WritePixel(3, 3, 0, 0, 255, 64);
    T := cCHXSDL3Texture.CreateFromSurface(FRender, Surf);
  finally
    Surf.Free;
  end;
  try
    MustTrue(T.Crop(0), 'Crop threshold 0 returns true');
    MustEqual(Int64(T.Width), 3, 'Crop 0 Width');
    MustEqual(Int64(T.Height), 3, 'Crop 0 Height');
    CheckPixel(T, 0, 0, 255, 0, 0, 255, 'Crop 0 (0,0)');
    CheckPixel(T, 1, 1, 0, 255, 0, 255, 'Crop 0 (1,1)');
    CheckPixel(T, 2, 2, 0, 0, 255, 64, 'Crop 0 (2,2)');
    CheckPixel(T, 2, 0, 0, 0, 0, 0, 'Crop 0 transparent');
    MustTrue(T.Crop(100), 'Crop threshold 100 returns true');
    MustEqual(Int64(T.Width), 2, 'Crop 100 Width');
    MustEqual(Int64(T.Height), 2, 'Crop 100 Height');
    CheckPixel(T, 0, 0, 255, 0, 0, 255, 'Crop 100 (0,0)');
    CheckPixel(T, 1, 1, 0, 255, 0, 255, 'Crop 100 (1,1)');
    MustTrue(T.Crop(255), 'Crop threshold 255 returns true');
    MustEqual(Int64(T.Width), 2, 'Crop 255 unchanged Width');
  finally
    T.Free;
  end;

  T := CreateSolidTexture(2, 2, 0, 0, 0, 0);
  try
    MustTrue(T.Crop(0), 'Crop transparent returns true');
    MustEqual(Int64(T.Width), 2, 'Crop transparent Width');
    CheckPixel(T, 0, 0, 0, 0, 0, 0, 'Crop transparent pixel');
  finally
    T.Free;
  end;
end;

procedure cTextureTests.TestRenderTargetState;
var
  A, B, T: cCHXSDL3Texture;
  R: PSDL_Renderer;
  Snap: TRendererSnapshot;
  Clip, VP: TSDL_Rect;
  Surf: cCHXSDL3Surface;
  S: cCHXSDL3Surface;
begin
  R := FRender.SDLRenderer;
  A := cCHXSDL3Texture.Create(FRender, 2, 2);
  B := cCHXSDL3Texture.Create(FRender, 2, 2);
  try
    ResetRendererState;
    MustTrue(A.SetAsRenderTarget, 'A SetAsRenderTarget');
    MustTrue(SDL_GetRenderTarget(R) = A.Texture, 'target is A');
    MustTrue(B.SetAsRenderTarget, 'B SetAsRenderTarget');
    MustTrue(SDL_GetRenderTarget(R) = B.Texture, 'target is B');
    MustTrue(B.RestoreRenderTarget, 'B RestoreRenderTarget');
    MustTrue(SDL_GetRenderTarget(R) = A.Texture, 'target back to A');
    MustTrue(A.RestoreRenderTarget, 'A RestoreRenderTarget');
    MustTrue(SDL_GetRenderTarget(R) = nil, 'target back to nil');
    MustFalse(A.RestoreRenderTarget, 'Restore empty stack fails');

    MustTrue(A.SetAsRenderTarget, 'A push 1');
    MustTrue(A.SetAsRenderTarget, 'A push 2');
    MustTrue(SDL_GetRenderTarget(R) = A.Texture, 'target A nested');
    MustTrue(A.RestoreRenderTarget, 'A pop 1');
    MustTrue(SDL_GetRenderTarget(R) = A.Texture, 'target A still');
    MustTrue(A.RestoreRenderTarget, 'A pop 2');
    MustTrue(SDL_GetRenderTarget(R) = nil, 'target nil after pop 2');

    MustTrue(A.SetAsRenderTarget, 'A active before Release');
    A.Release;
    MustFalse(A.IsLoaded, 'A released');
    MustTrue(SDL_GetRenderTarget(R) = nil,
      'Release restores renderer target');

    Surf := PatternSurface;
    try
      MustTrue(A.LoadFromSurface(Surf, haLeft, vaTop),
        'A reload after Release');
    finally
      Surf.Free;
    end;
    MustTrue(A.SetAsRenderTarget, 'A reloaded set target');
    MustTrue(A.RestoreRenderTarget, 'A reloaded restore target');
    MustTrue(SDL_GetRenderTarget(R) = nil, 'target nil after reload');
  finally
    ResetRendererState;
    B.Free;
    A.Free;
  end;

  T := CreatePattern2x2;
  try
    ResetRendererState;
    SDL_SetRenderDrawColorFloat(R, 0.25, 0.5, 0.75, 0.5);
    SDL_SetRenderDrawBlendMode(R, SDL_BLENDMODE_ADD);
    SDL_SetRenderScale(R, 2, 3);
    SDL_SetRenderLogicalPresentation(R, 80, 60,
      SDL_LOGICAL_PRESENTATION_LETTERBOX);
    Clip.Init(4, 5, 20, 15);
    SDL_SetRenderClipRect(R, @Clip);
    VP.Init(3, 4, 30, 25);
    SDL_SetRenderViewport(R, @VP);
    CaptureRendererState(Snap);

    MustTrue(T.Clear(SDLFColor(0.1, 0.2, 0.3, 1)), 'state Clear');
    CheckRendererState(Snap, 'Clear restores state');

    S := T.ReadSurface;
    try
      MustTrue(S.IsLoaded, 'state ReadSurface loaded');
    finally
      S.Free;
    end;
    CheckRendererState(Snap, 'ReadSurface restores state');

    MustTrue(T.FlipH, 'state FlipH');
    CheckRendererState(Snap, 'FlipH restores state');

    MustTrue(T.Scale(2), 'state Scale');
    CheckRendererState(Snap, 'Scale restores state');

    MustTrue(T.Rotate90, 'state Rotate90');
    CheckRendererState(Snap, 'Rotate90 restores state');
  finally
    ResetRendererState;
    T.Free;
  end;
end;

procedure cTextureTests.TestUnloaded;
var
  T, T2: cCHXSDL3Texture;
  R8, G8, B8, A8: Byte;
  RF, GF, BF, AF: CFloat;
  Col: TSDL_Color;
  FCol: TSDL_FColor;
  Mode: TSDL_BlendMode;
  SMode: TSDL_ScaleMode;
  FRect, RectF: TSDL_FRect;
  IRect: TSDL_Rect;
  P: TSDL_FPoint;
  S, Surf: cCHXSDL3Surface;
begin
  T := cCHXSDL3Texture.Create(FRender);
  try
    MustFalse(T.IsLoaded, 'unloaded IsLoaded');
    MustTrue(T.Texture = nil, 'unloaded Texture');
    MustTrue(T.SDLTexture = nil, 'unloaded SDLTexture');
    MustTrue(T.Renderer = FRender, 'unloaded Renderer bound');
    MustTrue(T.SDLRenderer = FRender.SDLRenderer,
      'unloaded SDLRenderer bound');
    MustFalse(T.IsTarget, 'unloaded IsTarget');
    MustEqual(Int64(T.Width), 0, 'unloaded Width');
    MustEqual(Int64(T.Height), 0, 'unloaded Height');
    MustEqual(Int64(T.Format), Int64(SDL_PIXELFORMAT_UNKNOWN),
      'unloaded Format');
    FRect := T.TexRect;
    CheckRect(FRect, 0, 0, 0, 0, 'unloaded TexRect');
    P := T.Offset;
    MustTrue(SameValue(P.x, 0, 0.001), 'unloaded Offset.x');
    MustTrue(SameValue(P.y, 0, 0.001), 'unloaded Offset.y');
    MustTrue(T.HAlign = haLeft, 'unloaded HAlign');
    MustTrue(T.VAlign = vaTop, 'unloaded VAlign');

    MustFalse(T.Clear(SDLFColor(0, 0, 0, 1)), 'unloaded Clear');
    MustFalse(T.SetAsRenderTarget, 'unloaded SetAsRenderTarget');
    MustFalse(T.RestoreRenderTarget, 'unloaded RestoreRenderTarget');

    MustFalse(T.SetColorMod(1, 2, 3), 'unloaded SetColorMod');
    Col := SDLColor(1, 2, 3, 4);
    MustFalse(T.SetColorMod(Col), 'unloaded SetColorMod color');
    MustFalse(T.SetColorModFloat(0.1, 0.2, 0.3),
      'unloaded SetColorModFloat');
    FCol := SDLFColor(0.1, 0.2, 0.3, 0.4);
    MustFalse(T.SetColorModFloat(FCol),
      'unloaded SetColorModFloat color');
    R8 := 9;
    G8 := 9;
    B8 := 9;
    MustFalse(T.GetColorMod(R8, G8, B8), 'unloaded GetColorMod');
    MustEqual(Int64(R8), 0, 'unloaded GetColorMod R');
    MustEqual(Int64(G8), 0, 'unloaded GetColorMod G');
    MustEqual(Int64(B8), 0, 'unloaded GetColorMod B');
    Col.a := 0;
    MustFalse(T.GetColorMod(Col), 'unloaded GetColorMod color');
    MustEqual(Int64(Col.a), 255, 'unloaded GetColorMod color A');
    RF := 9;
    GF := 9;
    BF := 9;
    MustFalse(T.GetColorModFloat(RF, GF, BF),
      'unloaded GetColorModFloat');
    MustTrue(SameValue(RF, 0, 0.001), 'unloaded GetColorModFloat R');
    MustTrue(SameValue(GF, 0, 0.001), 'unloaded GetColorModFloat G');
    MustTrue(SameValue(BF, 0, 0.001), 'unloaded GetColorModFloat B');
    FCol.a := 0;
    MustFalse(T.GetColorModFloat(FCol),
      'unloaded GetColorModFloat color');
    MustTrue(SameValue(FCol.a, 1, 0.001),
      'unloaded GetColorModFloat color A');

    MustFalse(T.SetAlphaMod(10), 'unloaded SetAlphaMod');
    MustFalse(T.SetAlphaModFloat(0.5), 'unloaded SetAlphaModFloat');
    A8 := 9;
    MustFalse(T.GetAlphaMod(A8), 'unloaded GetAlphaMod');
    MustEqual(Int64(A8), 0, 'unloaded GetAlphaMod value');
    AF := 9;
    MustFalse(T.GetAlphaModFloat(AF), 'unloaded GetAlphaModFloat');
    MustTrue(SameValue(AF, 0, 0.001),
      'unloaded GetAlphaModFloat value');

    MustFalse(T.SetBlendMode(SDL_BLENDMODE_BLEND),
      'unloaded SetBlendMode');
    MustFalse(T.GetBlendMode(Mode), 'unloaded GetBlendMode');
    MustEqual(Int64(Mode), Int64(SDL_BLENDMODE_NONE),
      'unloaded GetBlendMode default');
    MustFalse(T.SetScaleMode(SDL_SCALEMODE_NEAREST),
      'unloaded SetScaleMode');
    MustFalse(T.GetScaleMode(SMode), 'unloaded GetScaleMode');
    MustEqual(Int64(SMode), Int64(SDL_SCALEMODE_LINEAR),
      'unloaded GetScaleMode default');

    RectF.Init(0, 0, 1, 1);
    MustFalse(T.Draw(0, 0), 'unloaded Draw');
    MustFalse(T.Draw(0, 0, 4, 4), 'unloaded Draw box');
    MustFalse(T.DrawRect(RectF, 0, 0), 'unloaded DrawRect');
    MustFalse(T.DrawRect(RectF, 0, 0, 4, 4), 'unloaded DrawRect box');
    MustFalse(T.DrawEx(0, 0), 'unloaded DrawEx');
    MustFalse(T.DrawEx(0, 0, 4, 4), 'unloaded DrawEx box');
    MustFalse(T.DrawPartEx(RectF, 0, 0), 'unloaded DrawPartEx');
    MustFalse(T.DrawPartEx(RectF, 0, 0, 4, 4),
      'unloaded DrawPartEx box');
    MustFalse(T.DrawTiled(0, 0, 4, 4), 'unloaded DrawTiled');
    MustFalse(T.DrawTiled(RectF, 0, 0, 4, 4),
      'unloaded DrawTiled part');

    S := T.ReadSurface;
    try
      MustFalse(S.IsLoaded, 'unloaded ReadSurface');
    finally
      S.Free;
    end;
    Surf := nil;
    MustFalse(T.UpdateFromSurface(PSDL_Surface(nil)),
      'unloaded UpdateFromSurface nil');
    MustFalse(T.UpdateFromSurface(Surf),
      'unloaded UpdateFromSurface wrapper');
    MustFalse(T.UpdatePixels(nil, 4), 'unloaded UpdatePixels');

    MustFalse(T.Flip(SDL_FLIP_HORIZONTAL), 'unloaded Flip');
    MustFalse(T.FlipH, 'unloaded FlipH');
    MustFalse(T.FlipV, 'unloaded FlipV');
    MustFalse(T.Rotate90, 'unloaded Rotate90');
    MustFalse(T.Rotate180, 'unloaded Rotate180');
    MustFalse(T.Rotate270, 'unloaded Rotate270');
    MustFalse(T.Rotate(45), 'unloaded Rotate');
    MustFalse(T.Scale(2), 'unloaded Scale');
    MustFalse(T.Scale(2, 2), 'unloaded Scale xy');
    MustFalse(T.Resize(2, 2), 'unloaded Resize');
    MustFalse(T.Cut(0, 0, 1, 1), 'unloaded Cut');
    IRect.Init(0, 0, 1, 1);
    MustFalse(T.Cut(IRect), 'unloaded Cut rect');
    MustFalse(T.Crop(0), 'unloaded Crop');

    T.Release;
    MustFalse(T.IsLoaded, 'unloaded Release safe');
  finally
    T.Free;
  end;

  T2 := cCHXSDL3Texture.Create(nil);
  try
    MustFalse(T2.Clear(SDLFColor(0, 0, 0, 1)),
      'nil renderer Clear');
    MustFalse(T2.Draw(0, 0), 'nil renderer Draw');
    MustFalse(T2.FlipH, 'nil renderer FlipH');
  finally
    T2.Free;
  end;
end;

var
  MainTest: cTextureTests;
  JSONWriter: cCHXTWJSON;

begin
  MainTest := cTextureTests.Create('CHXSDL3 texture tests');
  try
    MainTest.AddWriter(cCHXTWConsole);
    AddJSONWriter(MainTest, 'TestTexture', JSONWriter);
    ExitCode := MainTest.RunAllCases;
    CheckJSONSaveError(JSONWriter, ExitCode);
  finally
    MainTest.Free;
  end;
end.

