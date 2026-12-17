program TestFontDebug;
{<
  Non-interactive tests for cCHXSDL3FontDebug, using CHXTests.

  (C) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}

uses
  SysUtils, CTypes, SDL3,
  uCHXSDL3TypeHelpers,
  ucaCHXSDL3Font,
  ucCHXSDL3Renderer, ucCHXSDL3FontDebug,
  ucCHXTestGroup, ucCHXTWConsole, ucCHXTWJSON, uCHXTestJSON;

type
  { cFontDebugTests }

  cFontDebugTests = class(cCHXTestGroup)
  private
    FWindow: PSDL_Window;
    FRender: cCHXSDL3Renderer;
    procedure ClearTarget(const R, G, B: Byte);
    function ReadPixel(const X, Y: Integer;
      out R, G, B, A: Byte): Boolean;
    procedure CheckPixel(const X, Y: Integer;
      const ExpR, ExpG, ExpB, Tol: Integer; const Msg: String);
    function HasPixelNear(const X0, X1: Integer;
      const ExpR, ExpG, ExpB, Tol: Integer): Boolean;
  protected
    procedure DoBeforeStart; override;
    procedure DoAfterEnd; override;
  published
    procedure TestMeasureText;
    procedure TestRenderDynStr;
    procedure TestAlign;
    procedure TestClipPartial;
    procedure TestClipRestoresPrevious;
    procedure TestInvalidInputs;
  end;

{ cFontDebugTests }

procedure cFontDebugTests.DoBeforeStart;
var
  Raw: PSDL_Renderer;
begin
  inherited DoBeforeStart;

  SDL_Init(SDL_INIT_VIDEO);
  FWindow := SDL_CreateWindow('TestFontDebug', 64, 16, 0);
  if FWindow = nil then
  begin
    SDL_LogError(SDL_LOG_CATEGORY_APPLICATION,
      'TestFontDebug: cannot create window: %s', [SDL_GetError]);
    Exit;
  end;
  Raw := SDL_CreateRenderer(FWindow, PAnsiChar('software'));
  if Raw = nil then
  begin
    SDL_LogError(SDL_LOG_CATEGORY_APPLICATION,
      'TestFontDebug: cannot create renderer: %s', [SDL_GetError]);
    Exit;
  end;
  FRender := cCHXSDL3Renderer.Create(Raw, True);
end;

procedure cFontDebugTests.DoAfterEnd;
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

procedure cFontDebugTests.ClearTarget(const R, G, B: Byte);
begin
  FRender.Clear(R / 255, G / 255, B / 255, 1);
end;

function cFontDebugTests.ReadPixel(const X, Y: Integer;
  out R, G, B, A: Byte): Boolean;
var
  Surf: PSDL_Surface;
begin
  R := 0;
  G := 0;
  B := 0;
  A := 0;
  Result := False;
  if FRender = nil then Exit;

  Surf := SDL_RenderReadPixels(FRender.SDLRenderer, nil);
  if Surf = nil then Exit;
  try
    Result := SDL_ReadSurfacePixel(Surf, X, Y, @R, @G, @B, @A);
  finally
    SDL_DestroySurface(Surf);
  end;
end;

procedure cFontDebugTests.CheckPixel(const X, Y: Integer;
  const ExpR, ExpG, ExpB, Tol: Integer; const Msg: String);
var
  R, G, B, A: Byte;
begin
  MustTrue(ReadPixel(X, Y, R, G, B, A), Msg + ': read pixel');
  MustTrue((Abs(R - ExpR) <= Tol) and (Abs(G - ExpG) <= Tol)
    and (Abs(B - ExpB) <= Tol),
    Format('%s: got (%d,%d,%d), expected (%d,%d,%d) +-%d',
    [Msg, R, G, B, ExpR, ExpG, ExpB, Tol]));
end;

function cFontDebugTests.HasPixelNear(const X0, X1: Integer;
  const ExpR, ExpG, ExpB, Tol: Integer): Boolean;
var
  X, Y: Integer;
  R, G, B, A: Byte;
begin
  Result := False;
  for Y := 0 to 7 do
    for X := X0 to X1 do
      if ReadPixel(X, Y, R, G, B, A)
        and (Abs(R - ExpR) <= Tol) and (Abs(G - ExpG) <= Tol)
        and (Abs(B - ExpB) <= Tol) then
        Exit(True);
end;

procedure cFontDebugTests.TestMeasureText;
var
  F: cCHXSDL3FontDebug;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');
  F := cCHXSDL3FontDebug.Create(FRender, SDLFColor(1, 1, 1, 1));
  try
    MustTrue(F.LineHeight = CHXSDL3DebugFontCharH, 'line height');
    MustTrue(F.MeasureText('') = 0, 'empty text');
    MustTrue(F.MeasureText('A') = CHXSDL3DebugFontCharW, 'one ASCII char');
    MustTrue(F.MeasureText('AB') = 2 * CHXSDL3DebugFontCharW,
      'two ASCII chars');
    MustTrue(F.MeasureText('A' + #$C3#$A9) = 2 * CHXSDL3DebugFontCharW,
      'UTF-8 multibyte counts as one char');
  finally
    F.Free;
  end;
end;

procedure cFontDebugTests.TestRenderDynStr;
var
  F: cCHXSDL3FontDebug;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');
  F := cCHXSDL3FontDebug.Create(FRender, SDLFColor(1, 0, 0, 1));
  try
    ClearTarget(0, 0, 255);
    MustTrue(F.RenderDynStr(0, 0, 'H') = CHXSDL3DebugFontCharW,
      'render: returns width');
    CheckPixel(60, 15, 0, 0, 255, 8, 'render: background remains');
    MustTrue(HasPixelNear(0, 7, 255, 0, 0, 8),
      'render: foreground drawn with font color');
  finally
    F.Free;
  end;
end;

procedure cFontDebugTests.TestAlign;
var
  F: cCHXSDL3FontDebug;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');
  F := cCHXSDL3FontDebug.Create(FRender, SDLFColor(1, 1, 1, 1));
  try
    ClearTarget(0, 0, 255);
    MustTrue(F.RenderDynStrClipped(0, 0, 'H', 24, taLeft)
      = CHXSDL3DebugFontCharW, 'align left: returns width');
    MustTrue(HasPixelNear(0, 7, 255, 255, 255, 8),
      'align left: drawn in first cell');
    MustTrue(not HasPixelNear(8, 23, 255, 255, 255, 8),
      'align left: no white outside cell');

    ClearTarget(0, 0, 255);
    MustTrue(F.RenderDynStrClipped(0, 0, 'H', 24, taCenter)
      = CHXSDL3DebugFontCharW, 'align center: returns width');
    MustTrue(not HasPixelNear(0, 7, 255, 255, 255, 8),
      'align center: left cell empty');
    MustTrue(HasPixelNear(8, 15, 255, 255, 255, 8),
      'align center: drawn in middle cell');
    MustTrue(not HasPixelNear(16, 23, 255, 255, 255, 8),
      'align center: right cell empty');

    ClearTarget(0, 0, 255);
    MustTrue(F.RenderDynStrClipped(0, 0, 'H', 24, taRight)
      = CHXSDL3DebugFontCharW, 'align right: returns width');
    MustTrue(not HasPixelNear(0, 15, 255, 255, 255, 8),
      'align right: left cells empty');
    MustTrue(HasPixelNear(16, 23, 255, 255, 255, 8),
      'align right: drawn in right cell');
  finally
    F.Free;
  end;
end;

procedure cFontDebugTests.TestClipPartial;
var
  F: cCHXSDL3FontDebug;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');
  F := cCHXSDL3FontDebug.Create(FRender, SDLFColor(1, 1, 1, 1));
  try
    ClearTarget(0, 0, 255);
    MustTrue(F.RenderDynStrClipped(0, 0, 'HH', 4, taLeft)
      = 2 * CHXSDL3DebugFontCharW, 'partial clip: returns full width');
    MustTrue(HasPixelNear(0, 3, 255, 255, 255, 8),
      'partial clip: inside pixels drawn');
    MustTrue(not HasPixelNear(4, 63, 255, 255, 255, 8),
      'partial clip: outside pixels cropped');
  finally
    F.Free;
  end;
end;

procedure cFontDebugTests.TestClipRestoresPrevious;
var
  F: cCHXSDL3FontDebug;
  OldRect, GotRect: TSDL_Rect;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');
  F := cCHXSDL3FontDebug.Create(FRender, SDLFColor(1, 1, 1, 1));
  OldRect.x := 1;
  OldRect.y := 0;
  OldRect.w := 4;
  OldRect.h := 16;
  try
    ClearTarget(0, 0, 255);
    MustTrue(SDL_SetRenderClipRect(FRender.SDLRenderer, @OldRect),
      'clip state: set previous clip');
    MustTrue(F.RenderDynStrClipped(0, 0, 'H', CHXSDL3DebugFontCharW, taLeft)
      = CHXSDL3DebugFontCharW, 'clip state: returns full width');
    MustTrue(not HasPixelNear(0, 0, 255, 255, 255, 8),
      'clip state: clipped left outside intersection');
    MustTrue(HasPixelNear(1, 4, 255, 255, 255, 8),
      'clip state: drawn inside intersection');
    MustTrue(not HasPixelNear(5, 63, 255, 255, 255, 8),
      'clip state: clipped right outside intersection');
    MustTrue(SDL_RenderClipEnabled(FRender.SDLRenderer),
      'clip state: previous clip still enabled');
    MustTrue(SDL_GetRenderClipRect(FRender.SDLRenderer, @GotRect),
      'clip state: query restored clip');
    MustTrue((GotRect.x = OldRect.x) and (GotRect.y = OldRect.y)
      and (GotRect.w = OldRect.w) and (GotRect.h = OldRect.h),
      'clip state: previous clip restored');
  finally
    SDL_SetRenderClipRect(FRender.SDLRenderer, nil);
    F.Free;
  end;
end;

procedure cFontDebugTests.TestInvalidInputs;
var
  F: cCHXSDL3FontDebug;
begin
  MustTrue(Assigned(FRender), 'setup: renderer');
  F := cCHXSDL3FontDebug.Create(FRender, SDLFColor(1, 1, 1, 1));
  try
    MustTrue(F.RenderDynStr(0, 0, '') = 0, 'invalid: empty draws 0');
    MustTrue(F.RenderDynStrClipped(0, 0, 'H', 0, taLeft) = 0,
      'invalid: zero clip width draws 0');
    MustTrue(F.RenderDynStrClipped(0, 0, 'H', -4, taLeft) = 0,
      'invalid: negative clip width draws 0');
  finally
    F.Free;
  end;

  F := cCHXSDL3FontDebug.Create(nil, SDLFColor(1, 1, 1, 1));
  try
    MustTrue(F.MeasureText('H') = CHXSDL3DebugFontCharW,
      'invalid: nil renderer still measures');
    MustTrue(F.RenderDynStr(0, 0, 'H') = 0,
      'invalid: nil renderer draws 0');
    MustTrue(F.RenderDynStrClipped(0, 0, 'H', 8, taLeft) = 0,
      'invalid: nil renderer clipped draws 0');
  finally
    F.Free;
  end;
end;

var
  MainTest: cFontDebugTests;
  JSONWriter: cCHXTWJSON;

begin
  MainTest := cFontDebugTests.Create('CHXSDL3 debug font tests');
  try
    MainTest.AddWriter(cCHXTWConsole);
    AddJSONWriter(MainTest, 'TestFontDebug', JSONWriter);
    ExitCode := MainTest.RunAllCases;
    CheckJSONSaveError(JSONWriter, ExitCode);
  finally
    MainTest.Free;
  end;
end.
