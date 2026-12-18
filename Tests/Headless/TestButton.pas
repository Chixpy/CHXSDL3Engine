program TestButton;
{<
  Non-interactive tests for cCHXSDL3Button, using CHXTests with a software
  renderer.

  (C) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}

uses
  SysUtils, CTypes, Math, SDL3,
  uCHXSDL3TypeHelpers,
  ucCHXSDL3Renderer, ucCHXSDL3Surface, ucCHXSDL3Texture, ucCHXSDL3Button,
  ucCHXSDL3FontDebug,
  ucaCHXSDL3Component, ucaCHXSDL3Font,
  ucCHXTestGroup, ucCHXTWConsole, ucCHXTWJSON, uCHXTestJSON;

const
  kWinW = 160;
  kWinH = 120;

type

  { cButtonTests }

  cButtonTests = class(cCHXTestGroup)
  private
    FWindow: PSDL_Window;
    FRender: cCHXSDL3Renderer;
    FFont: cCHXSDL3FontDebug;
    FGlyph: cCHXSDL3Texture;
    FClickCount: Integer;

    procedure OnClick(const Sender: caCHXSDL3Component);
    function SendEvent(const Btn: cCHXSDL3Button;
      const Event: TSDL_Event): Boolean;
    function MouseEvent(const AType: TSDL_EventType;
      const X, Y: CFloat): TSDL_Event;
    function KeyEvent(const AType: TSDL_EventType;
      const AKey: TSDL_Keycode;
      const ARepeat: Boolean = False): TSDL_Event;
    function NewCanvas(const W, H: Integer): cCHXSDL3Texture;
    procedure BeginCanvas(const ACanvas: cCHXSDL3Texture; const AMsg: String);
    procedure EndCanvas(const ACanvas: cCHXSDL3Texture; const AMsg: String);
    procedure CheckCanvasPixel(const ACanvas: cCHXSDL3Texture;
      const X, Y: Integer; const R, G, B, A: Byte; const AMsg: String);
    function CanvasHasColor(const ACanvas: cCHXSDL3Texture;
      const R, G, B: Byte; const X0, Y0, X1, Y1: Integer): Boolean;
    function CanvasHasBrightPixel(const ACanvas: cCHXSDL3Texture;
      const X0, Y0, X1, Y1: Integer): Boolean;
  protected
    procedure DoBeforeStart; override;
    procedure DoAfterEnd; override;
  published
    procedure TestCreate;
    procedure TestAutoSize;
    procedure TestMouseStates;
    procedure TestClickMouse;
    procedure TestClickKeyboard;
    procedure TestDisabled;
    procedure TestDraw;
    procedure TestDrawDisabled;
    procedure TestNoContent;
  end;

{ cButtonTests }

procedure cButtonTests.OnClick(const Sender: caCHXSDL3Component);
begin
  Inc(FClickCount);
end;

function cButtonTests.SendEvent(const Btn: cCHXSDL3Button;
  const Event: TSDL_Event): Boolean;
var
  Handled, ExitProg: Boolean;
begin
  Handled := False;
  ExitProg := False;
  Btn.HandleEvent(Event, Handled, ExitProg);
  Result := Handled;
end;

function cButtonTests.MouseEvent(const AType: TSDL_EventType;
  const X, Y: CFloat): TSDL_Event;
begin
  FillChar(Result, SizeOf(Result), 0);
  Result.type_ := AType;
  if AType = SDL_EVENT_MOUSE_MOTION then
  begin
    Result.motion.x := X;
    Result.motion.y := Y;
  end
  else
  begin
    Result.button.button := cuint8(SDL_BUTTON_LEFT);
    Result.button.down := AType = SDL_EVENT_MOUSE_BUTTON_DOWN;
    Result.button.x := X;
    Result.button.y := Y;
  end;
end;

function cButtonTests.KeyEvent(const AType: TSDL_EventType;
  const AKey: TSDL_Keycode; const ARepeat: Boolean): TSDL_Event;
begin
  FillChar(Result, SizeOf(Result), 0);
  Result.type_ := AType;
  Result.key.key := AKey;
  Result.key.repeat_ := ARepeat;
end;

function cButtonTests.NewCanvas(const W, H: Integer): cCHXSDL3Texture;
begin
  Result := cCHXSDL3Texture.Create(FRender, W, H);
  Result.Clear(SDLFColor(0, 0, 0, 1));
end;

procedure cButtonTests.BeginCanvas(const ACanvas: cCHXSDL3Texture;
  const AMsg: String);
var
  R: PSDL_Renderer;
begin
  MustTrue(ACanvas.SetAsRenderTarget, AMsg + ' (SetAsRenderTarget)');
  R := FRender.SDLRenderer;
  SDL_SetRenderClipRect(R, nil);
  SDL_SetRenderViewport(R, nil);
  SDL_SetRenderScale(R, 1, 1);
  SDL_SetRenderLogicalPresentation(R, 0, 0,
    SDL_LOGICAL_PRESENTATION_DISABLED);
end;

procedure cButtonTests.EndCanvas(const ACanvas: cCHXSDL3Texture;
  const AMsg: String);
var
  R: PSDL_Renderer;
begin
  MustTrue(ACanvas.RestoreRenderTarget, AMsg + ' (RestoreRenderTarget)');
  R := FRender.SDLRenderer;
  SDL_SetRenderTarget(R, nil);
  SDL_SetRenderClipRect(R, nil);
  SDL_SetRenderViewport(R, nil);
  SDL_SetRenderScale(R, 1, 1);
  SDL_SetRenderLogicalPresentation(R, 0, 0,
    SDL_LOGICAL_PRESENTATION_DISABLED);
end;

procedure cButtonTests.CheckCanvasPixel(const ACanvas: cCHXSDL3Texture;
  const X, Y: Integer; const R, G, B, A: Byte; const AMsg: String);
var
  Surf: cCHXSDL3Surface;
  PR, PG, PB, PA: Byte;
begin
  Surf := ACanvas.ReadSurface;
  try
    MustTrue(Surf.IsLoaded, AMsg + ' (ReadSurface)');
    MustTrue(Surf.ReadPixel(X, Y, PR, PG, PB, PA), AMsg + ' (ReadPixel)');
    MustEqual(Int64(PR), Int64(R), AMsg + ' (R)');
    MustEqual(Int64(PG), Int64(G), AMsg + ' (G)');
    MustEqual(Int64(PB), Int64(B), AMsg + ' (B)');
    MustEqual(Int64(PA), Int64(A), AMsg + ' (A)');
  finally
    Surf.Free;
  end;
end;

function cButtonTests.CanvasHasColor(const ACanvas: cCHXSDL3Texture;
  const R, G, B: Byte; const X0, Y0, X1, Y1: Integer): Boolean;
var
  Surf: cCHXSDL3Surface;
  X, Y: Integer;
  PR, PG, PB, PA: Byte;
begin
  Result := False;
  Surf := ACanvas.ReadSurface;
  try
    if not Surf.IsLoaded then Exit;
    for Y := Y0 to Y1 do
      for X := X0 to X1 do
        if Surf.ReadPixel(X, Y, PR, PG, PB, PA)
          and (PR = R) and (PG = G) and (PB = B) then
          Exit(True);
  finally
    Surf.Free;
  end;
end;

function cButtonTests.CanvasHasBrightPixel(const ACanvas: cCHXSDL3Texture;
  const X0, Y0, X1, Y1: Integer): Boolean;
var
  Surf: cCHXSDL3Surface;
  X, Y: Integer;
  PR, PG, PB, PA: Byte;
begin
  Result := False;
  Surf := ACanvas.ReadSurface;
  try
    if not Surf.IsLoaded then Exit;
    for Y := Y0 to Y1 do
      for X := X0 to X1 do
        if Surf.ReadPixel(X, Y, PR, PG, PB, PA)
          and (PR > 180) and (PG > 180) and (PB > 180) then
          Exit(True);
  finally
    Surf.Free;
  end;
end;

procedure cButtonTests.DoBeforeStart;
var
  Raw: PSDL_Renderer;
begin
  inherited DoBeforeStart;

  SDL_Init(SDL_INIT_VIDEO);
  FWindow := SDL_CreateWindow('TestButton', kWinW, kWinH, 0);
  if FWindow = nil then
  begin
    SDL_LogError(SDL_LOG_CATEGORY_APPLICATION,
      'TestButton: cannot create window: %s', [SDL_GetError]);
    Exit;
  end;
  Raw := SDL_CreateRenderer(FWindow, PAnsiChar('software'));
  if Raw = nil then
  begin
    SDL_LogError(SDL_LOG_CATEGORY_APPLICATION,
      'TestButton: cannot create renderer: %s', [SDL_GetError]);
    Exit;
  end;
  FRender := cCHXSDL3Renderer.Create(Raw, True);
  FFont := cCHXSDL3FontDebug.Create(FRender, SDLFColor(1, 1, 1, 1));
  FGlyph := cCHXSDL3Texture.Create(FRender, 2, 2);
  FGlyph.Clear(SDLFColor(1, 0, 0, 1));
end;

procedure cButtonTests.DoAfterEnd;
begin
  FreeAndNil(FGlyph);
  FreeAndNil(FFont);
  FreeAndNil(FRender);
  if FWindow <> nil then
  begin
    SDL_DestroyWindow(FWindow);
    FWindow := nil;
  end;
  SDL_Quit;
  inherited DoAfterEnd;
end;

procedure cButtonTests.TestCreate;
var
  Btn: cCHXSDL3Button;
begin
  Btn := cCHXSDL3Button.Create('B1', 10, 10, 40, 20);
  try
    MustTrue(Btn.ID = 'B1', 'create ID');
    MustTrue(SameValue(Btn.Rect.X, 10, 0.001), 'create Rect.X');
    MustTrue(SameValue(Btn.Rect.Y, 10, 0.001), 'create Rect.Y');
    MustTrue(SameValue(Btn.Rect.W, 40, 0.001), 'create Rect.W');
    MustTrue(SameValue(Btn.Rect.H, 20, 0.001), 'create Rect.H');
    MustTrue(Btn.Enabled, 'create Enabled');
    MustTrue(Btn.State = bsNormal, 'create State');
    MustTrue(Btn.Caption = '', 'create Caption');
    MustTrue(Btn.Font = nil, 'create Font');
    MustTrue(Btn.Glyph = nil, 'create Glyph');
    MustTrue(SameValue(Btn.Padding, 2, 0.001), 'create Padding');
    MustTrue(SameValue(Btn.Gap, 2, 0.001), 'create Gap');
    MustTrue(Btn.CaptionAlign = taCenter, 'create CaptionAlign');
    MustFalse(Btn.Focused, 'create not focused');
  finally
    Btn.Free;
  end;

  Btn := cCHXSDL3Button.Create('B2', 0, 0, 5, 4, FFont, 'Go', FGlyph);
  try
    MustTrue(SameValue(Btn.Rect.W, 10, 0.001), 'min Width');
    MustTrue(SameValue(Btn.Rect.H, 10, 0.001), 'min Height');
    MustTrue(Btn.Font = FFont, 'create Font assigned');
    MustTrue(Btn.Glyph = FGlyph, 'create Glyph assigned');
    MustTrue(Btn.Caption = 'Go', 'create Caption assigned');

    Btn.Padding := -3;
    MustTrue(SameValue(Btn.Padding, 0, 0.001), 'negative Padding clamped');
    Btn.Gap := -1;
    MustTrue(SameValue(Btn.Gap, 0, 0.001), 'negative Gap clamped');
    Btn.Padding := 4;
    Btn.Gap := 3;
    MustTrue(SameValue(Btn.Padding, 4, 0.001), 'Padding set');
    MustTrue(SameValue(Btn.Gap, 3, 0.001), 'Gap set');
  finally
    Btn.Free;
  end;
end;

procedure cButtonTests.TestAutoSize;
var
  Btn: cCHXSDL3Button;
  TextW: Integer;
begin
  Btn := cCHXSDL3Button.Create('B', 0, 0, 1, 1);
  try
    Btn.AutoSize;
    MustTrue(SameValue(Btn.Rect.W, 10, 0.001), 'empty AutoSize Width');
    MustTrue(SameValue(Btn.Rect.H, 10, 0.001), 'empty AutoSize Height');
  finally
    Btn.Free;
  end;

  Btn := cCHXSDL3Button.Create('B', 0, 0, 1, 1, FFont, 'AB');
  try
    TextW := FFont.MeasureText('AB');
    Btn.AutoSize;
    MustTrue(SameValue(Btn.Rect.W, TextW + 4, 0.001),
      'caption AutoSize Width');
    MustTrue(SameValue(Btn.Rect.H, FFont.LineHeight + 4, 0.001),
      'caption AutoSize Height');
  finally
    Btn.Free;
  end;

  Btn := cCHXSDL3Button.Create('B', 0, 0, 1, 1, nil, '', FGlyph);
  try
    Btn.AutoSize;
    MustTrue(SameValue(Btn.Rect.W, 10, 0.001), 'glyph AutoSize min Width');
    MustTrue(SameValue(Btn.Rect.H, 10, 0.001), 'glyph AutoSize min Height');
  finally
    Btn.Free;
  end;

  Btn := cCHXSDL3Button.Create('B', 0, 0, 1, 1, FFont, 'AB', FGlyph);
  try
    TextW := FFont.MeasureText('AB');
    Btn.AutoSize;
    MustTrue(SameValue(Btn.Rect.W, TextW + FGlyph.Width + 2 + 4, 0.001),
      'glyph+caption AutoSize Width');
    MustTrue(SameValue(Btn.Rect.H, Math.Max(FFont.LineHeight,
      FGlyph.Height) + 4, 0.001), 'glyph+caption AutoSize Height');
  finally
    Btn.Free;
  end;
end;

procedure cButtonTests.TestMouseStates;
var
  Btn: cCHXSDL3Button;
begin
  Btn := cCHXSDL3Button.Create('B', 10, 10, 40, 20);
  try
    SendEvent(Btn, MouseEvent(SDL_EVENT_MOUSE_MOTION, 20, 20));
    MustTrue(Btn.State = bsHover, 'motion inside hovers');
    SendEvent(Btn, MouseEvent(SDL_EVENT_MOUSE_MOTION, 5, 5));
    MustTrue(Btn.State = bsNormal, 'motion outside clears hover');
    SendEvent(Btn, MouseEvent(SDL_EVENT_MOUSE_MOTION, 10, 10));
    MustTrue(Btn.State = bsHover, 'motion top-left edge hovers');
    SendEvent(Btn, MouseEvent(SDL_EVENT_MOUSE_MOTION, 50, 29));
    MustTrue(Btn.State = bsNormal, 'motion right edge is outside');
    SendEvent(Btn, MouseEvent(SDL_EVENT_MOUSE_MOTION, 49, 30));
    MustTrue(Btn.State = bsNormal, 'motion bottom edge is outside');

    MustTrue(SendEvent(Btn, MouseEvent(SDL_EVENT_MOUSE_BUTTON_DOWN,
      20, 20)), 'mouse down handled inside');
    MustTrue(Btn.State = bsPressed, 'mouse down presses');
    MustTrue(Btn.Focused, 'mouse down focuses');
    MustTrue(SendEvent(Btn, MouseEvent(SDL_EVENT_MOUSE_BUTTON_UP,
      20, 20)), 'mouse up handled inside');
    MustTrue(Btn.State = bsHover, 'mouse up returns to hover');
  finally
    Btn.Free;
  end;
end;

procedure cButtonTests.TestClickMouse;
var
  Btn: cCHXSDL3Button;
begin
  FClickCount := 0;
  Btn := cCHXSDL3Button.Create('B', 10, 10, 40, 20);
  Btn.OnClick := @OnClick;
  try
    SendEvent(Btn, MouseEvent(SDL_EVENT_MOUSE_BUTTON_DOWN, 20, 20));
    SendEvent(Btn, MouseEvent(SDL_EVENT_MOUSE_BUTTON_UP, 20, 20));
    MustEqual(Int64(FClickCount), 1, 'click inside');

    // Release outside cancels the click.
    SendEvent(Btn, MouseEvent(SDL_EVENT_MOUSE_BUTTON_DOWN, 20, 20));
    SendEvent(Btn, MouseEvent(SDL_EVENT_MOUSE_BUTTON_UP, 100, 100));
    MustEqual(Int64(FClickCount), 1, 'release outside cancels');

    // Down outside does not press.
    SendEvent(Btn, MouseEvent(SDL_EVENT_MOUSE_BUTTON_DOWN, 100, 100));
    MustTrue(Btn.State <> bsPressed, 'down outside does not press');
    SendEvent(Btn, MouseEvent(SDL_EVENT_MOUSE_BUTTON_UP, 100, 100));
    MustEqual(Int64(FClickCount), 1, 'down/up outside does nothing');

    // Another click inside increments again.
    SendEvent(Btn, MouseEvent(SDL_EVENT_MOUSE_BUTTON_DOWN, 20, 20));
    SendEvent(Btn, MouseEvent(SDL_EVENT_MOUSE_BUTTON_UP, 20, 20));
    MustEqual(Int64(FClickCount), 2, 'second click inside');
  finally
    Btn.Free;
  end;
end;

procedure cButtonTests.TestClickKeyboard;
var
  Btn: cCHXSDL3Button;
begin
  FClickCount := 0;
  Btn := cCHXSDL3Button.Create('B', 10, 10, 40, 20);
  Btn.OnClick := @OnClick;
  try
    // Without focus the key is ignored.
    SendEvent(Btn, KeyEvent(SDL_EVENT_KEY_DOWN, SDLK_SPACE));
    MustTrue(Btn.State = bsNormal, 'unfocused key ignored');
    SendEvent(Btn, KeyEvent(SDL_EVENT_KEY_UP, SDLK_SPACE));
    MustEqual(Int64(FClickCount), 0, 'unfocused key no click');

    Btn.SetFocus;
    MustTrue(SendEvent(Btn, KeyEvent(SDL_EVENT_KEY_DOWN, SDLK_SPACE)),
      'space down handled');
    MustTrue(Btn.State = bsPressed, 'space presses');
    MustTrue(SendEvent(Btn, KeyEvent(SDL_EVENT_KEY_UP, SDLK_SPACE)),
      'space up handled');
    MustEqual(Int64(FClickCount), 1, 'space click');
    MustTrue(Btn.State = bsNormal, 'space up releases');

    SendEvent(Btn, KeyEvent(SDL_EVENT_KEY_DOWN, SDLK_RETURN));
    SendEvent(Btn, KeyEvent(SDL_EVENT_KEY_UP, SDLK_RETURN));
    MustEqual(Int64(FClickCount), 2, 'return click');

    // Repeated key down is ignored.
    SendEvent(Btn, KeyEvent(SDL_EVENT_KEY_DOWN, SDLK_SPACE, True));
    MustTrue(Btn.State = bsNormal, 'repeated key down ignored');
    SendEvent(Btn, KeyEvent(SDL_EVENT_KEY_UP, SDLK_SPACE));
    MustEqual(Int64(FClickCount), 2, 'repeated key no click');

    // A mouse press is not released by a key up.
    SendEvent(Btn, MouseEvent(SDL_EVENT_MOUSE_BUTTON_DOWN, 20, 20));
    SendEvent(Btn, KeyEvent(SDL_EVENT_KEY_UP, SDLK_SPACE));
    MustEqual(Int64(FClickCount), 2, 'key up does not release mouse press');
    SendEvent(Btn, MouseEvent(SDL_EVENT_MOUSE_BUTTON_UP, 20, 20));
    MustEqual(Int64(FClickCount), 3, 'mouse press released by mouse up');
  finally
    Btn.Free;
  end;
end;

procedure cButtonTests.TestDisabled;
var
  Btn: cCHXSDL3Button;
begin
  FClickCount := 0;
  Btn := cCHXSDL3Button.Create('B', 10, 10, 40, 20);
  Btn.OnClick := @OnClick;
  try
    Btn.SetFocus;
    SendEvent(Btn, MouseEvent(SDL_EVENT_MOUSE_MOTION, 20, 20));
    MustTrue(Btn.State = bsHover, 'hover before disable');

    Btn.Enabled := False;
    MustTrue(Btn.State = bsDisabled, 'disabled state');
    MustFalse(Btn.Focused, 'disable clears focus');

    SendEvent(Btn, MouseEvent(SDL_EVENT_MOUSE_MOTION, 20, 20));
    SendEvent(Btn, MouseEvent(SDL_EVENT_MOUSE_BUTTON_DOWN, 20, 20));
    SendEvent(Btn, MouseEvent(SDL_EVENT_MOUSE_BUTTON_UP, 20, 20));
    SendEvent(Btn, KeyEvent(SDL_EVENT_KEY_DOWN, SDLK_SPACE));
    SendEvent(Btn, KeyEvent(SDL_EVENT_KEY_UP, SDLK_SPACE));
    MustEqual(Int64(FClickCount), 0, 'disabled ignores input');
    MustTrue(Btn.State = bsDisabled, 'disabled stays disabled');

    Btn.Enabled := True;
    MustTrue(Btn.State = bsNormal, 're-enabled normal');
    SendEvent(Btn, MouseEvent(SDL_EVENT_MOUSE_BUTTON_DOWN, 20, 20));
    SendEvent(Btn, MouseEvent(SDL_EVENT_MOUSE_BUTTON_UP, 20, 20));
    MustEqual(Int64(FClickCount), 1, 're-enabled clicks again');
  finally
    Btn.Free;
  end;
end;

procedure cButtonTests.TestDraw;
var
  Canvas: cCHXSDL3Texture;
  Btn: cCHXSDL3Button;
  OldColor: TSDL_FColor;
begin
  Canvas := NewCanvas(80, 40);
  Btn := cCHXSDL3Button.Create('B', 4, 4, 48, 20, FFont, 'X', FGlyph);
  try
    Btn.Styles[bsNormal].BGColor := SDLFColor(0, 0, 1, 1);
    Btn.Styles[bsNormal].BorderColor := SDLFColor(0, 1, 0, 1);
    OldColor := FFont.Color;

    BeginCanvas(Canvas, 'draw');
    try
      Btn.Draw(FRender);
    finally
      EndCanvas(Canvas, 'draw');
    end;

    CheckCanvasPixel(Canvas, 28, 14, 0, 0, 255, 255, 'draw background');
    CheckCanvasPixel(Canvas, 7, 7, 255, 0, 0, 255, 'draw glyph');
    MustTrue(CanvasHasColor(Canvas, 0, 255, 0, 2, 2, 9, 9),
      'draw border');
    MustTrue(CanvasHasBrightPixel(Canvas, 24, 10, 50, 17),
      'draw caption');
    MustTrue((FFont.Color.r = OldColor.r) and (FFont.Color.g = OldColor.g)
      and (FFont.Color.b = OldColor.b) and (FFont.Color.a = OldColor.a),
      'draw restores font color');

    // Hover style is used when the mouse is over the button.
    Btn.Styles[bsHover].BGColor := SDLFColor(1, 1, 0, 1);
    SendEvent(Btn, MouseEvent(SDL_EVENT_MOUSE_MOTION, 20, 10));
    MustTrue(Btn.State = bsHover, 'draw hover state');
    BeginCanvas(Canvas, 'draw hover');
    try
      Btn.Draw(FRender);
    finally
      EndCanvas(Canvas, 'draw hover');
    end;
    CheckCanvasPixel(Canvas, 28, 14, 255, 255, 0, 255, 'draw hover background');
  finally
    Btn.Free;
    Canvas.Free;
  end;
end;

procedure cButtonTests.TestDrawDisabled;
var
  Canvas: cCHXSDL3Texture;
  Btn: cCHXSDL3Button;
begin
  Canvas := NewCanvas(80, 40);
  Btn := cCHXSDL3Button.Create('B', 4, 4, 48, 20, FFont, 'X', FGlyph);
  try
    Btn.Styles[bsDisabled].BGColor := SDLFColor(0.2, 0.2, 0.2, 1);
    Btn.Styles[bsDisabled].BorderColor := SDLFColor(1, 0, 1, 1);
    Btn.Enabled := False;

    BeginCanvas(Canvas, 'draw disabled');
    try
      Btn.Draw(FRender);
    finally
      EndCanvas(Canvas, 'draw disabled');
    end;

    CheckCanvasPixel(Canvas, 28, 14, 51, 51, 51, 255,
      'draw disabled background');
    MustTrue(CanvasHasColor(Canvas, 255, 0, 255, 2, 2, 9, 9),
      'draw disabled border');
    CheckCanvasPixel(Canvas, 7, 7, 255, 0, 0, 255,
      'draw disabled keeps glyph');
  finally
    Btn.Free;
    Canvas.Free;
  end;
end;

procedure cButtonTests.TestNoContent;
var
  Canvas: cCHXSDL3Texture;
  Btn: cCHXSDL3Button;
  EmptyTex: cCHXSDL3Texture;
begin
  Canvas := NewCanvas(80, 40);
  Btn := cCHXSDL3Button.Create('B', 4, 4, 20, 16);
  EmptyTex := cCHXSDL3Texture.Create(FRender);
  try
    BeginCanvas(Canvas, 'no content');
    try
      Btn.Draw(FRender);
      Btn.Glyph := EmptyTex; // Unloaded glyph must be ignored.
      Btn.Caption := 'ignored without font';
      Btn.Draw(FRender);
    finally
      EndCanvas(Canvas, 'no content');
    end;
    CheckCanvasPixel(Canvas, 14, 12, 64, 64, 64, 255,
      'no content background');
  finally
    EmptyTex.Free;
    Btn.Free;
    Canvas.Free;
  end;
end;

var
  MainTest: cButtonTests;
  JSONWriter: cCHXTWJSON;

begin
  MainTest := cButtonTests.Create('CHXSDL3 button tests');
  try
    MainTest.AddWriter(cCHXTWConsole);
    AddJSONWriter(MainTest, 'TestButton', JSONWriter);
    ExitCode := MainTest.RunAllCases;
    CheckJSONSaveError(JSONWriter, ExitCode);
  finally
    MainTest.Free;
  end;
end.
