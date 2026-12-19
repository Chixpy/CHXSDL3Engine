program TestTextEditVisual;
{<
  Visual test for cCHXSDL3TextEdit.

  Shows basic editing, long text with horizontal scrolling (the cursor must
  stay visible), selection highlighting, focused/unfocused borders and an
  empty field.

  Keys:
    Esc / Q       Exit.
    PrintScreen   Save a BMP screenshot (engine feature).
    F11           Toggle FPS display.

  Optional automation:
    --snapshot    Render one frame, request a screenshot and exit.
                  Combine with --screenshot-dir <dir> and --render software.

  (C) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

uses
  SysUtils, CTypes, SDL3,
  uCHXSDL3TypeHelpers, ucCHXSDL3Engine,
  ucCHXSDL3TextEdit, ucaCHXSDL3Font;

const
  kRenderW = 800;
  kRenderH = 540;
  kWinScale = 1;
  kFullScreen = False;
  kRDriver = '';
  kProgVersion = '1.0';

type
  { cTextEditVisualEng }

  cTextEditVisualEng = class(cCHXSDL3Engine)
  private
    FBasic: array[0..2] of cCHXSDL3TextEdit;
    FLongEnd: cCHXSDL3TextEdit;
    FLongStart: cCHXSDL3TextEdit;
    FSelAll: cCHXSDL3TextEdit;
    FSelPart: cCHXSDL3TextEdit;
    FUnfocused: cCHXSDL3TextEdit;
    FEmpty: cCHXSDL3TextEdit;
    FSnapshotMode: Boolean;
    FSnapshotRequested: Boolean;
  protected
    procedure Setup; override;
    procedure Finish; override;
    procedure Compute(var ExitProg: Boolean); override;
    procedure Draw; override;
    procedure HandleEvent(const aEvent: TSDL_Event; var Handled: Boolean;
      var ExitProg: Boolean); override;

    procedure ApplyStyle(const Edit: cCHXSDL3TextEdit);
    function CharCount(const S: String): Integer;
    procedure SendKey(const Edit: cCHXSDL3TextEdit; const AKey: TSDL_Keycode;
      const AMods: TSDL_Keymod = SDL_KMOD_NONE);
    procedure DrawSectionTitle(const X, Y: CFloat; const Text: String);
    procedure DrawCaption(const X, Y: CFloat; const Text: String);
    procedure DrawEdit(const X, Y: CFloat; const Edit: cCHXSDL3TextEdit;
      const Caption: String);
  public
  end;

{ cTextEditVisualEng }

procedure cTextEditVisualEng.ApplyStyle(const Edit: cCHXSDL3TextEdit);
begin
  Edit.BGColor := SDLFColor(0.10, 0.12, 0.18, 1);
  Edit.BDColor := SDLFColor(0.45, 0.55, 0.75, 1);
  Edit.HLColor := SDLFColor(0.95, 0.80, 0.30, 1);
  Edit.SelColor := SDLFColor(0.25, 0.45, 0.85, 0.55);
end;

function cTextEditVisualEng.CharCount(const S: String): Integer;
begin
  Result := cCHXSDL3TextEdit.UTF8CharCount(S);
end;

procedure cTextEditVisualEng.SendKey(const Edit: cCHXSDL3TextEdit;
  const AKey: TSDL_Keycode; const AMods: TSDL_Keymod);
var
  Ev: TSDL_Event;
  Handled, ExitProg: Boolean;
begin
  FillChar(Ev, SizeOf(Ev), 0);
  Ev.type_ := SDL_EVENT_KEY_DOWN;
  Ev.key.key := AKey;
  Ev.key.mod_ := AMods;
  Handled := False;
  ExitProg := False;
  Edit.HandleEvent(Ev, Handled, ExitProg);
end;

procedure cTextEditVisualEng.Setup;
const
  kLongText = 'The quick brown fox jumps over the lazy dog 0123456789';
var
  I: Integer;
begin
  ShowFrameRate := False;
  FSnapshotMode := False;
  FSnapshotRequested := False;
  for I := 1 to ParamCount do
    if LowerCase(ParamStr(I)) = '--snapshot' then
      FSnapshotMode := True;

  FBasic[0] := cCHXSDL3TextEdit.Create('Basic0', 24, 84, 230, 20,
    FontDebug, SDLWindow);
  FBasic[0].Text := 'Hello SDL3!';
  FBasic[0].CursorPos := 5;
  FBasic[0].SetFocus;

  FBasic[1] := cCHXSDL3TextEdit.Create('Basic1', 286, 84, 230, 20,
    FontDebug, SDLWindow);
  FBasic[1].Text := 'UTF-8: aññ text';
  FBasic[1].CursorPos := CharCount(FBasic[1].Text);
  FBasic[1].SetFocus;

  FBasic[2] := cCHXSDL3TextEdit.Create('Basic2', 548, 84, 228, 20,
    FontDebug, SDLWindow);
  FBasic[2].Text := 'Unfocused field';

  FLongEnd := cCHXSDL3TextEdit.Create('LongEnd', 24, 168, 160, 20,
    FontDebug, SDLWindow);
  FLongEnd.Text := kLongText;
  FLongEnd.CursorPos := CharCount(kLongText);
  FLongEnd.SetFocus;

  FLongStart := cCHXSDL3TextEdit.Create('LongStart', 220, 168, 160, 20,
    FontDebug, SDLWindow);
  FLongStart.Text := kLongText;
  FLongStart.CursorPos := 0;
  FLongStart.SetFocus;

  FSelAll := cCHXSDL3TextEdit.Create('SelAll', 24, 252, 230, 20,
    FontDebug, SDLWindow);
  FSelAll.Text := 'Select all with Ctrl+A';
  FSelAll.SelectAll;
  FSelAll.SetFocus;

  FSelPart := cCHXSDL3TextEdit.Create('SelPart', 286, 252, 230, 20,
    FontDebug, SDLWindow);
  FSelPart.Text := 'Partial selection with Shift';
  FSelPart.CursorPos := 8;
  FSelPart.SetFocus;
  SendKey(FSelPart, SDLK_END, SDL_KMOD_SHIFT);

  FUnfocused := cCHXSDL3TextEdit.Create('Unfocused', 548, 252, 228, 20,
    FontDebug, SDLWindow);
  FUnfocused.Text := 'Unfocused border';

  FEmpty := cCHXSDL3TextEdit.Create('Empty', 24, 336, 230, 20,
    FontDebug, SDLWindow);
  FEmpty.SetFocus;

  ApplyStyle(FBasic[0]);
  ApplyStyle(FBasic[1]);
  ApplyStyle(FBasic[2]);
  ApplyStyle(FLongEnd);
  ApplyStyle(FLongStart);
  ApplyStyle(FSelAll);
  ApplyStyle(FSelPart);
  ApplyStyle(FUnfocused);
  ApplyStyle(FEmpty);
end;

procedure cTextEditVisualEng.Finish;
var
  I: Integer;
begin
  FreeAndNil(FEmpty);
  FreeAndNil(FUnfocused);
  FreeAndNil(FSelPart);
  FreeAndNil(FSelAll);
  FreeAndNil(FLongStart);
  FreeAndNil(FLongEnd);
  for I := High(FBasic) downto 0 do
    FreeAndNil(FBasic[I]);
end;

procedure cTextEditVisualEng.Compute(var ExitProg: Boolean);
begin
  if not FSnapshotMode then Exit;
  if not FSnapshotRequested then
  begin
    RequestScreenshot;
    FSnapshotRequested := True;
  end
  else
    ExitProg := True;
end;

procedure cTextEditVisualEng.DrawSectionTitle(const X, Y: CFloat;
  const Text: String);
begin
  FontDebug.Color := SDLFColor(1, 0.82, 0.32, 1);
  FontDebug.RenderDynStr(X, Y, Text);
end;

procedure cTextEditVisualEng.DrawCaption(const X, Y: CFloat;
  const Text: String);
begin
  FontDebug.Color := SDLFColor(0.78, 0.83, 0.92, 1);
  FontDebug.RenderDynStr(X, Y, Text);
end;

procedure cTextEditVisualEng.DrawEdit(const X, Y: CFloat;
  const Edit: cCHXSDL3TextEdit; const Caption: String);
begin
  if Edit = nil then Exit;
  Edit.Draw(Render);
  DrawCaption(X, Y + Edit.Rect.H + 4, Caption);
end;

procedure cTextEditVisualEng.Draw;
begin
  Render.Clear(0.055, 0.065, 0.095, 1);

  FontDebug.Color := SDLFColor(1, 0.92, 0.70, 1);
  FontDebug.RenderDynStr(24, 10, 'CHXSDL3Engine - cCHXSDL3TextEdit');
  FontDebug.Color := SDLFColor(0.72, 0.78, 0.90, 1);
  FontDebug.RenderDynStr(24, 26,
    'Editing, cursor scrolling, selection and focus borders');
  Render.SetDrawColor(0.22, 0.27, 0.38, 1);
  Render.RectFilled(24, 42, kRenderW - 48, 1);

  DrawSectionTitle(24, 54, '1) Basic editing (cursor in the middle / at end / unfocused)');
  DrawEdit(24, 84, FBasic[0], 'Cursor at char 5');
  DrawEdit(286, 84, FBasic[1], 'Cursor at the end (UTF-8)');
  DrawEdit(548, 84, FBasic[2], 'Not focused');

  DrawSectionTitle(24, 138, '2) Long text: cursor stays visible (scrolling)');
  DrawEdit(24, 168, FLongEnd, 'Cursor at end');
  DrawEdit(220, 168, FLongStart, 'Cursor at start');
  DrawCaption(420, 174, 'Same text; scroll keeps cursor.');

  DrawSectionTitle(24, 222, '3) Selection');
  DrawEdit(24, 252, FSelAll, 'SelectAll (Ctrl+A equivalent)');
  DrawEdit(286, 252, FSelPart, 'Shift+End from char 8');
  DrawEdit(548, 252, FUnfocused, 'Unfocused field');

  DrawSectionTitle(24, 306, '4) Empty focused field');
  DrawEdit(24, 336, FEmpty, 'Empty');

  DrawCaption(24, 524,
    'PrintScreen: screenshot   F11: FPS   ESC / Q: quit');
end;

procedure cTextEditVisualEng.HandleEvent(const aEvent: TSDL_Event;
  var Handled: Boolean; var ExitProg: Boolean);
begin
  inherited HandleEvent(aEvent, Handled, ExitProg);
  if ExitProg or Handled then Exit;

  if aEvent.type_ = SDL_EVENT_KEY_DOWN then
    case aEvent.key.key of
      SDLK_Q:
      begin
        ExitProg := True;
        Handled := True;
      end;
    end;
end;

{ Main program }

var
  App: cTextEditVisualEng;
  ProgName: String;
begin
  ProgName := ExtractFileName(ParamStr(0));
  ChDir(ExtractFilePath(ParamStr(0)));

  SDL_SetAppMetadata(PAnsiChar(ProgName), kProgVersion,
    PAnsiChar('com.chixpy.' + ProgName));
  SDL_SetAppMetadataProperty(SDL_PROP_APP_METADATA_CREATOR_STRING, 'Chixpy');
  SDL_SetAppMetadataProperty(SDL_PROP_APP_METADATA_COPYRIGHT_STRING,
    '(C) 2026 Chixpy');
  SDL_SetAppMetadataProperty(SDL_PROP_APP_METADATA_TYPE_STRING, 'application');

  App := cTextEditVisualEng.Create(True, ProgName, kRenderW, kRenderH,
    kWinScale, kFullScreen, kRDriver);
  try
    App.Run;
  finally
    FreeAndNil(App);
  end;
end.
