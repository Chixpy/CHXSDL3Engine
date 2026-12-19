program TestTextEdit;
{<
  Non-interactive tests for cCHXSDL3TextEdit, using CHXTests with a software
  renderer.

  (C) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}

uses
  SysUtils, CTypes, Math, SDL3,
  uCHXSDL3TypeHelpers,
  ucCHXSDL3Renderer, ucCHXSDL3Surface, ucCHXSDL3Texture, ucCHXSDL3TextEdit,
  ucCHXSDL3FontDebug,
  ucaCHXSDL3Component, ucaCHXSDL3Font,
  ucCHXTestGroup, ucCHXTWConsole, ucCHXTWJSON, uCHXTestJSON;

const
  kWinW = 160;
  kWinH = 120;

type

  { cTextEditTests }

  cTextEditTests = class(cCHXTestGroup)
  private
    FWindow: PSDL_Window;
    FRender: cCHXSDL3Renderer;
    FFont: cCHXSDL3FontDebug;

    function NewEdit(const AX, AY, AW, AH: CFloat;
      const AFont: caCHXSDL3Font = nil): cCHXSDL3TextEdit;
    function SendKey(const Edit: cCHXSDL3TextEdit;
      const AType: TSDL_EventType; const AKey: TSDL_Keycode;
      const AMods: TSDL_Keymod = SDL_KMOD_NONE;
      const ARepeat: Boolean = False): Boolean;
    function SendText(const Edit: cCHXSDL3TextEdit;
      const AText: String): Boolean;
    function SendEditing(const Edit: cCHXSDL3TextEdit;
      const AText: String): Boolean;
    function SendMouse(const Edit: cCHXSDL3TextEdit;
      const AType: TSDL_EventType; const X, Y: CFloat): Boolean;
    function NewCanvas(const W, H: Integer): cCHXSDL3Texture;
    procedure BeginCanvas(const ACanvas: cCHXSDL3Texture; const AMsg: String);
    procedure EndCanvas(const ACanvas: cCHXSDL3Texture; const AMsg: String);
    function CanvasHasColor(const ACanvas: cCHXSDL3Texture;
      const R, G, B: Byte; const X0, Y0, X1, Y1: Integer): Boolean;
    function CanvasHasWhite(const ACanvas: cCHXSDL3Texture;
      const X0, Y0, X1, Y1: Integer): Boolean;
    function CanvasHasRed(const ACanvas: cCHXSDL3Texture;
      const X0, Y0, X1, Y1: Integer): Boolean;
  protected
    procedure DoBeforeStart; override;
    procedure DoAfterEnd; override;
  published
    procedure TestCreate;
    procedure TestUTF8Helpers;
    procedure TestSelectionKeyboard;
    procedure TestSelectionMouse;
    procedure TestEditing;
    procedure TestClipboard;
    procedure TestKeyCapture;
    procedure TestCursorVisible;
    procedure TestDrawSelection;
    procedure TestNoFont;
  end;

{ cTextEditTests }

function cTextEditTests.NewEdit(const AX, AY, AW, AH: CFloat;
  const AFont: caCHXSDL3Font): cCHXSDL3TextEdit;
begin
  Result := cCHXSDL3TextEdit.Create('Edit', AX, AY, AW, AH, AFont, FWindow);
end;

function cTextEditTests.SendKey(const Edit: cCHXSDL3TextEdit;
  const AType: TSDL_EventType; const AKey: TSDL_Keycode;
  const AMods: TSDL_Keymod; const ARepeat: Boolean): Boolean;
var
  Ev: TSDL_Event;
  Handled, ExitProg: Boolean;
begin
  FillChar(Ev, SizeOf(Ev), 0);
  Ev.type_ := AType;
  Ev.key.key := AKey;
  Ev.key.mod_ := AMods;
  Ev.key.repeat_ := ARepeat;
  Handled := False;
  ExitProg := False;
  Edit.HandleEvent(Ev, Handled, ExitProg);
  Result := Handled;
end;

function cTextEditTests.SendText(const Edit: cCHXSDL3TextEdit;
  const AText: String): Boolean;
var
  Ev: TSDL_Event;
  Handled, ExitProg: Boolean;
begin
  FillChar(Ev, SizeOf(Ev), 0);
  Ev.type_ := SDL_EVENT_TEXT_INPUT;
  Ev.text.text := PAnsiChar(AText);
  Handled := False;
  ExitProg := False;
  Edit.HandleEvent(Ev, Handled, ExitProg);
  Result := Handled;
end;

function cTextEditTests.SendEditing(const Edit: cCHXSDL3TextEdit;
  const AText: String): Boolean;
var
  Ev: TSDL_Event;
  Handled, ExitProg: Boolean;
begin
  FillChar(Ev, SizeOf(Ev), 0);
  Ev.type_ := SDL_EVENT_TEXT_EDITING;
  Ev.edit.text := PAnsiChar(AText);
  Handled := False;
  ExitProg := False;
  Edit.HandleEvent(Ev, Handled, ExitProg);
  Result := Handled;
end;

function cTextEditTests.SendMouse(const Edit: cCHXSDL3TextEdit;
  const AType: TSDL_EventType; const X, Y: CFloat): Boolean;
var
  Ev: TSDL_Event;
  Handled, ExitProg: Boolean;
begin
  FillChar(Ev, SizeOf(Ev), 0);
  Ev.type_ := AType;
  if AType = SDL_EVENT_MOUSE_MOTION then
  begin
    Ev.motion.x := X;
    Ev.motion.y := Y;
    Ev.motion.state := SDL_BUTTON_LMASK;
  end
  else
  begin
    Ev.button.button := cuint8(SDL_BUTTON_LEFT);
    Ev.button.down := AType = SDL_EVENT_MOUSE_BUTTON_DOWN;
    Ev.button.x := X;
    Ev.button.y := Y;
  end;
  Handled := False;
  ExitProg := False;
  Edit.HandleEvent(Ev, Handled, ExitProg);
  Result := Handled;
end;

function cTextEditTests.NewCanvas(const W, H: Integer): cCHXSDL3Texture;
begin
  Result := cCHXSDL3Texture.Create(FRender, W, H);
  Result.Clear(SDLFColor(0, 0, 0, 1));
end;

procedure cTextEditTests.BeginCanvas(const ACanvas: cCHXSDL3Texture;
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

procedure cTextEditTests.EndCanvas(const ACanvas: cCHXSDL3Texture;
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

function cTextEditTests.CanvasHasColor(const ACanvas: cCHXSDL3Texture;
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

function cTextEditTests.CanvasHasWhite(const ACanvas: cCHXSDL3Texture;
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
          and (PR > 200) and (PG > 200) and (PB > 200) then
          Exit(True);
  finally
    Surf.Free;
  end;
end;

function cTextEditTests.CanvasHasRed(const ACanvas: cCHXSDL3Texture;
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
          and (PR > 150) and (PG < 100) and (PB < 100) then
          Exit(True);
  finally
    Surf.Free;
  end;
end;

procedure cTextEditTests.DoBeforeStart;
var
  Raw: PSDL_Renderer;
begin
  inherited DoBeforeStart;

  SDL_Init(SDL_INIT_VIDEO);
  FWindow := SDL_CreateWindow('TestTextEdit', kWinW, kWinH, 0);
  if FWindow = nil then
  begin
    SDL_LogError(SDL_LOG_CATEGORY_APPLICATION,
      'TestTextEdit: cannot create window: %s', [SDL_GetError]);
    Exit;
  end;
  Raw := SDL_CreateRenderer(FWindow, PAnsiChar('software'));
  if Raw = nil then
  begin
    SDL_LogError(SDL_LOG_CATEGORY_APPLICATION,
      'TestTextEdit: cannot create renderer: %s', [SDL_GetError]);
    Exit;
  end;
  FRender := cCHXSDL3Renderer.Create(Raw, True);
  FFont := cCHXSDL3FontDebug.Create(FRender, SDLFColor(1, 1, 1, 1));
end;

procedure cTextEditTests.DoAfterEnd;
begin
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

procedure cTextEditTests.TestCreate;
var
  Edit: cCHXSDL3TextEdit;
begin
  Edit := NewEdit(10, 20, 100, 16, FFont);
  try
    MustTrue(Edit.ID = 'Edit', 'create ID');
    MustTrue(Edit.Text = '', 'create Text');
    MustEqual(Int64(Edit.CursorPos), 0, 'create CursorPos');
    MustEqual(Int64(Edit.SelectionStart), 0, 'create SelectionStart');
    MustEqual(Int64(Edit.SelectionEnd), 0, 'create SelectionEnd');
    MustFalse(Edit.SelectedText <> '', 'create no selection');
    MustTrue(Edit.Font = FFont, 'create Font');
    MustTrue(Edit.Window = FWindow, 'create Window');
    MustTrue(Edit.SelColor.A > 0, 'create SelColor alpha');

    Edit.Text := 'abc';
    MustTrue(Edit.Text = 'abc', 'Text set');
    Edit.CursorPos := 100;
    MustEqual(Int64(Edit.CursorPos), 3, 'CursorPos clamps');
    Edit.CursorPos := -5;
    MustEqual(Int64(Edit.CursorPos), 0, 'CursorPos clamps negative');

    Edit.SelectAll;
    MustEqual(Int64(Edit.SelectionStart), 0, 'SelectAll start');
    MustEqual(Int64(Edit.SelectionEnd), 3, 'SelectAll end');
    MustTrue(Edit.SelectedText = 'abc', 'SelectAll text');
    Edit.ClearSelection;
    MustEqual(Int64(Edit.SelectionStart), Int64(Edit.SelectionEnd),
      'ClearSelection empties');
  finally
    Edit.Free;
  end;
end;

procedure cTextEditTests.TestUTF8Helpers;
var
  S: string;
begin
  S := 'a' + #$C3#$B1 + 'b'; // 'añb'
  MustEqual(Int64(cCHXSDL3TextEdit.UTF8CharCount(S)), 3,
    'UTF8CharCount');
  MustEqual(Int64(cCHXSDL3TextEdit.UTF8ByteIndexOfChar(S, 0)), 1,
    'UTF8ByteIndexOfChar 0');
  MustEqual(Int64(cCHXSDL3TextEdit.UTF8ByteIndexOfChar(S, 1)), 2,
    'UTF8ByteIndexOfChar 1');
  MustEqual(Int64(cCHXSDL3TextEdit.UTF8ByteIndexOfChar(S, 2)), 4,
    'UTF8ByteIndexOfChar 2');
  MustEqual(Int64(cCHXSDL3TextEdit.UTF8ByteIndexOfChar(S, 3)), 5,
    'UTF8ByteIndexOfChar end');

  cCHXSDL3TextEdit.UTF8DeleteCharAt(S, 1);
  MustTrue(S = 'ab', 'UTF8DeleteCharAt');
  cCHXSDL3TextEdit.UTF8InsertAt(S, 1, #$C3#$B1);
  MustTrue(S = 'añb', 'UTF8InsertAt');
  cCHXSDL3TextEdit.UTF8InsertAt(S, 100, 'X');
  MustTrue(S = 'añbX', 'UTF8InsertAt clamps');
end;

procedure cTextEditTests.TestSelectionKeyboard;
var
  Edit: cCHXSDL3TextEdit;
begin
  Edit := NewEdit(0, 0, 80, 16, FFont);
  try
    Edit.Text := 'abcd';
    Edit.SetFocus;
    MustTrue(Edit.Focused, 'keyboard focused');

    SendKey(Edit, SDL_EVENT_KEY_DOWN, SDLK_RIGHT, SDL_KMOD_SHIFT);
    MustEqual(Int64(Edit.SelectionStart), 0, 'shift right start');
    MustEqual(Int64(Edit.SelectionEnd), 1, 'shift right end');
    MustTrue(Edit.SelectedText = 'a', 'shift right text');

    SendKey(Edit, SDL_EVENT_KEY_DOWN, SDLK_RIGHT, SDL_KMOD_SHIFT);
    MustEqual(Int64(Edit.SelectionEnd), 2, 'shift right twice');
    MustTrue(Edit.SelectedText = 'ab', 'shift right twice text');

    SendKey(Edit, SDL_EVENT_KEY_DOWN, SDLK_RIGHT);
    MustEqual(Int64(Edit.CursorPos), 2, 'right collapses to end');
    MustEqual(Int64(Edit.SelectionStart), Int64(Edit.SelectionEnd),
      'right collapses selection');

    SendKey(Edit, SDL_EVENT_KEY_DOWN, SDLK_LEFT, SDL_KMOD_SHIFT);
    MustEqual(Int64(Edit.SelectionStart), 1, 'shift left start');
    MustEqual(Int64(Edit.SelectionEnd), 2, 'shift left end');

    SendKey(Edit, SDL_EVENT_KEY_DOWN, SDLK_LEFT);
    MustEqual(Int64(Edit.CursorPos), 1, 'left collapses to start');

    SendKey(Edit, SDL_EVENT_KEY_DOWN, SDLK_END, SDL_KMOD_SHIFT);
    MustEqual(Int64(Edit.SelectionStart), 1, 'shift end start');
    MustEqual(Int64(Edit.SelectionEnd), 4, 'shift end end');
    SendKey(Edit, SDL_EVENT_KEY_DOWN, SDLK_HOME, SDL_KMOD_SHIFT);
    MustEqual(Int64(Edit.SelectionStart), 0, 'shift home start');
    MustEqual(Int64(Edit.SelectionEnd), 1, 'shift home end');

    SendKey(Edit, SDL_EVENT_KEY_DOWN, SDLK_A, SDL_KMOD_CTRL);
    MustEqual(Int64(Edit.SelectionStart), 0, 'ctrl+a start');
    MustEqual(Int64(Edit.SelectionEnd), 4, 'ctrl+a end');
  finally
    Edit.Free;
  end;
end;

procedure cTextEditTests.TestSelectionMouse;
var
  Edit: cCHXSDL3TextEdit;
begin
  Edit := NewEdit(10, 10, 120, 16, FFont);
  try
    Edit.Text := 'abcdef';
    // Click after the first two 8px glyphs (content starts at X + 2).
    MustTrue(SendMouse(Edit, SDL_EVENT_MOUSE_BUTTON_DOWN, 10 + 2 + 16, 15),
      'mouse down handled');
    MustTrue(Edit.Focused, 'mouse down focuses');
    MustEqual(Int64(Edit.CursorPos), 2, 'mouse click cursor');
    MustFalse(Edit.SelectedText <> '', 'mouse click clears selection');

    SendMouse(Edit, SDL_EVENT_MOUSE_MOTION, 10 + 2 + 40, 15);
    MustEqual(Int64(Edit.CursorPos), 5, 'mouse drag cursor');
    MustEqual(Int64(Edit.SelectionStart), 2, 'mouse drag start');
    MustEqual(Int64(Edit.SelectionEnd), 5, 'mouse drag end');
    MustTrue(Edit.SelectedText = 'cde', 'mouse drag text');

    SendMouse(Edit, SDL_EVENT_MOUSE_BUTTON_UP, 10 + 2 + 40, 15);
    SendMouse(Edit, SDL_EVENT_MOUSE_MOTION, 10 + 2 + 8, 15);
    MustEqual(Int64(Edit.CursorPos), 5, 'motion after release keeps cursor');

    // Click near the right edge clamps to the end.
    SendMouse(Edit, SDL_EVENT_MOUSE_BUTTON_DOWN, 129, 15);
    MustEqual(Int64(Edit.CursorPos), 6, 'mouse click clamps to end');
  finally
    Edit.Free;
  end;
end;

procedure cTextEditTests.TestEditing;
var
  Edit: cCHXSDL3TextEdit;
begin
  Edit := NewEdit(0, 0, 80, 16, FFont);
  try
    Edit.SetFocus;
    Edit.Text := 'abcd';
    Edit.CursorPos := 1;
    SendKey(Edit, SDL_EVENT_KEY_DOWN, SDLK_RIGHT, SDL_KMOD_SHIFT);
    SendKey(Edit, SDL_EVENT_KEY_DOWN, SDLK_RIGHT, SDL_KMOD_SHIFT);
    MustTrue(Edit.SelectedText = 'bc', 'editing selection');
    MustTrue(SendText(Edit, 'XY'), 'text input handled');
    MustTrue(Edit.Text = 'aXYd', 'text input replaces selection');
    MustEqual(Int64(Edit.CursorPos), 3, 'text input cursor');

    SendKey(Edit, SDL_EVENT_KEY_DOWN, SDLK_BACKSPACE);
    MustTrue(Edit.Text = 'aXd', 'backspace');
    Edit.CursorPos := 0;
    SendKey(Edit, SDL_EVENT_KEY_DOWN, SDLK_BACKSPACE);
    MustTrue(Edit.Text = 'aXd', 'backspace at start is a no-op');

    SendKey(Edit, SDL_EVENT_KEY_DOWN, SDLK_DELETE);
    MustTrue(Edit.Text = 'Xd', 'delete');
    Edit.CursorPos := 2;
    SendKey(Edit, SDL_EVENT_KEY_DOWN, SDLK_DELETE);
    MustTrue(Edit.Text = 'Xd', 'delete at end is a no-op');

    Edit.SelectAll;
    SendKey(Edit, SDL_EVENT_KEY_DOWN, SDLK_BACKSPACE);
    MustTrue(Edit.Text = '', 'backspace deletes selection');
    MustEqual(Int64(Edit.CursorPos), 0, 'backspace selection cursor');

    MustTrue(SendEditing(Edit, 'composing'), 'text editing handled');
  finally
    Edit.Free;
  end;
end;

procedure cTextEditTests.TestClipboard;
var
  Edit: cCHXSDL3TextEdit;
begin
  Edit := NewEdit(0, 0, 80, 16, FFont);
  try
    Edit.SetFocus;
    Edit.Text := 'hello';
    Edit.SelectAll;
    SendKey(Edit, SDL_EVENT_KEY_DOWN, SDLK_C, SDL_KMOD_CTRL);
    Edit.Text := '';
    SendKey(Edit, SDL_EVENT_KEY_DOWN, SDLK_V, SDL_KMOD_CTRL);
    MustTrue(Edit.Text = 'hello', 'copy/paste');

    Edit.SelectAll;
    SendKey(Edit, SDL_EVENT_KEY_DOWN, SDLK_X, SDL_KMOD_CTRL);
    MustTrue(Edit.Text = '', 'cut clears');
    SendKey(Edit, SDL_EVENT_KEY_DOWN, SDLK_V, SDL_KMOD_CTRL);
    MustTrue(Edit.Text = 'hello', 'cut/paste');

    Edit.Text := 'abcd';
    Edit.CursorPos := 1;
    SendKey(Edit, SDL_EVENT_KEY_DOWN, SDLK_RIGHT, SDL_KMOD_SHIFT);
    SendKey(Edit, SDL_EVENT_KEY_DOWN, SDLK_V, SDL_KMOD_CTRL);
    MustTrue(Edit.Text = 'ahellocd', 'paste replaces selection');
    MustEqual(Int64(Edit.CursorPos), 6, 'paste cursor');
  finally
    Edit.Free;
  end;
end;

procedure cTextEditTests.TestKeyCapture;
var
  Edit: cCHXSDL3TextEdit;
begin
  Edit := NewEdit(0, 0, 80, 16, FFont);
  try
    // Not focused: text keys are not captured.
    MustFalse(SendKey(Edit, SDL_EVENT_KEY_DOWN, SDLK_Q),
      'unfocused key not captured');

    Edit.SetFocus;
    MustTrue(SendKey(Edit, SDL_EVENT_KEY_DOWN, SDLK_Q),
      'text key captured');
    MustTrue(SendKey(Edit, SDL_EVENT_KEY_DOWN, SDLK_Q, SDL_KMOD_SHIFT),
      'shift text key captured');
    MustTrue(SendKey(Edit, SDL_EVENT_KEY_DOWN, SDLK_Q,
      SDL_KMOD_CTRL or SDL_KMOD_ALT), 'AltGr-like text key captured');
    MustTrue(SendKey(Edit, SDL_EVENT_KEY_UP, SDLK_Q), 'key up captured');
    MustTrue(SendKey(Edit, SDL_EVENT_KEY_DOWN, SDLK_SPACE),
      'space captured');

    MustFalse(SendKey(Edit, SDL_EVENT_KEY_DOWN, SDLK_F1),
      'F1 not captured');
    MustFalse(SendKey(Edit, SDL_EVENT_KEY_DOWN, SDLK_ESCAPE),
      'escape not captured');
    MustFalse(SendKey(Edit, SDL_EVENT_KEY_DOWN, SDLK_TAB),
      'tab not captured');

    MustTrue(SendKey(Edit, SDL_EVENT_KEY_DOWN, SDLK_BACKSPACE),
      'backspace captured');
    MustTrue(SendKey(Edit, SDL_EVENT_KEY_DOWN, SDLK_LEFT),
      'left captured');
    MustTrue(SendText(Edit, 'x'), 'text input captured');
    MustTrue(SendEditing(Edit, 'x'), 'text editing captured');
  finally
    Edit.Free;
  end;
end;

procedure cTextEditTests.TestCursorVisible;
var
  Edit: cCHXSDL3TextEdit;
  Canvas: cCHXSDL3Texture;
begin
  Canvas := NewCanvas(40, 20);
  Edit := NewEdit(0, 0, 20, 16, FFont);
  try
    FFont.Color := SDLFColor(1, 0, 0, 1); // red text, white cursor
    Edit.Text := 'abcdefghij'; // 80px wide, 4x the component
    Edit.CursorPos := 10;
    Edit.SetFocus;
    BeginCanvas(Canvas, 'cursor visible');
    try
      Edit.Draw(FRender);
    finally
      EndCanvas(Canvas, 'cursor visible');
    end;
    MustTrue(CanvasHasRed(Canvas, 0, 0, 19, 15), 'text is drawn');
    MustTrue(CanvasHasWhite(Canvas, 0, 0, 19, 15),
      'cursor visible with long text');
    MustFalse(CanvasHasWhite(Canvas, 20, 0, 39, 15),
      'cursor not drawn outside component');

    Edit.CursorPos := 0;
    BeginCanvas(Canvas, 'cursor at start');
    try
      Edit.Draw(FRender);
    finally
      EndCanvas(Canvas, 'cursor at start');
    end;
    MustTrue(CanvasHasWhite(Canvas, 0, 0, 19, 15), 'cursor visible at start');
  finally
    FFont.Color := SDLFColor(1, 1, 1, 1);
    Edit.Free;
    Canvas.Free;
  end;
end;

procedure cTextEditTests.TestDrawSelection;
var
  Edit: cCHXSDL3TextEdit;
  Canvas: cCHXSDL3Texture;
begin
  Canvas := NewCanvas(40, 20);
  Edit := NewEdit(2, 2, 32, 16, FFont);
  try
    Edit.SelColor := SDLFColor(0, 1, 0, 1);
    Edit.Text := 'abcd';
    Edit.SelectAll;
    BeginCanvas(Canvas, 'draw selection');
    try
      Edit.Draw(FRender);
    finally
      EndCanvas(Canvas, 'draw selection');
    end;
    MustTrue(CanvasHasColor(Canvas, 0, 255, 0, 4, 4, 33, 15),
      'selection highlight drawn');
  finally
    Edit.Free;
    Canvas.Free;
  end;
end;

procedure cTextEditTests.TestNoFont;
var
  Edit: cCHXSDL3TextEdit;
  Canvas: cCHXSDL3Texture;
begin
  Canvas := NewCanvas(40, 20);
  Edit := NewEdit(0, 0, 40, 16, nil);
  try
    Edit.Text := 'abc';
    Edit.CursorPos := 1;
    Edit.SetFocus;
    BeginCanvas(Canvas, 'no font');
    try
      Edit.Draw(FRender);
    finally
      EndCanvas(Canvas, 'no font');
    end;
    MustTrue(SendText(Edit, 'x'), 'no font text input handled');
    MustTrue(Edit.Text = 'axbc', 'no font still edits text');
  finally
    Edit.Free;
    Canvas.Free;
  end;
end;

var
  MainTest: cTextEditTests;
  JSONWriter: cCHXTWJSON;

begin
  MainTest := cTextEditTests.Create('CHXSDL3 text edit tests');
  try
    MainTest.AddWriter(cCHXTWConsole);
    AddJSONWriter(MainTest, 'TestTextEdit', JSONWriter);
    ExitCode := MainTest.RunAllCases;
    CheckJSONSaveError(JSONWriter, ExitCode);
  finally
    MainTest.Free;
  end;
end.
