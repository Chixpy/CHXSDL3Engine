unit ucCHXSDL3TextEdit;
{< Unit of cCHXSDL3TextEdit component (basic, single line).

  A single-line UTF-8 text editor with cursor, selection (mouse and keyboard),
  clipboard shortcuts and horizontal scrolling that keeps the cursor visible.

  While it is focused, the component captures printable key events (with any
  modifier, so Shift and AltGr combinations are included) and text input
  events, marking them as handled so they do not reach other components or
  the engine. The text itself comes from `SDL_EVENT_TEXT_INPUT`; the key
  events are only captured.

  (C) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

interface

uses
  Classes, SysUtils, CTypes,
  SDL3,
  uCHXSDL3TypeHelpers, ucCHXSDL3Renderer,
  ucaCHXSDL3Component, ucaCHXSDL3Font;

type
  { cCHXSDL3TextEdit }

  cCHXSDL3TextEdit = class(caCHXSDL3Component)
  private
    FText: string;
    FCursorPos: Integer; // character (codepoint) index, 0..LengthInChars
    FScrollOffsetChars: Integer;
    FSelAnchor: Integer; // selection anchor, character index
    FDragging: Boolean;

    procedure SetText(const AValue: string);
    procedure SetCursorPos(const AValue: Integer);
    procedure EnsureCursorInRange;
    procedure EnsureCursorVisible;
    function MaxChars: Integer;
    function PointInside(const X, Y: CFloat): Boolean;
    function CharIndexAtX(const ALocalX: CFloat): Integer;
    procedure MoveCursor(const ANewPos: Integer; const AExtend: Boolean);
    procedure MoveCursorToX(const AX: CFloat; const AExtend: Boolean);
    function HasSelection: Boolean;
    function GetSelectionStart: Integer;
    function GetSelectionEnd: Integer;
    function GetSelectedText: string;
    function DeleteSelection: Boolean;
    procedure CopySelection;
    procedure CutSelection;
    procedure PasteClipboard;
  public
    Font: caCHXSDL3Font;
    Window: PSDL_Window;
    SelColor: TSDL_FColor;

    property Text: string read FText write SetText;
    property CursorPos: Integer read FCursorPos write SetCursorPos;
    property SelectionStart: Integer read GetSelectionStart;
    property SelectionEnd: Integer read GetSelectionEnd;
    property SelectedText: string read GetSelectedText;
    {< Text between `SelectionStart` and `SelectionEnd`, or '' if empty. }

    procedure SelectAll;
    procedure ClearSelection;

    constructor Create(const AID: String; const X, Y, W, H: CFloat;
      const AFont: caCHXSDL3Font = nil; const AWindow: PSDL_Window = nil);
    destructor Destroy; override;

    procedure SetFocus; override;
    procedure UnsetFocus; override;

    procedure Setup; override;
    procedure Finish; override;
    procedure Compute(const FrameTime: CUInt32; var ExitProg: Boolean); override;
    procedure Draw(const Render: cCHXSDL3Renderer); override;
    procedure HandleEvent(const aEvent: TSDL_Event;
      var Handled, ExitProg: Boolean); override;

    // UTF-8 helpers
    class function UTF8CharCount(const S: string): Integer;
    class function UTF8ByteIndexOfChar(const S: string; CharIdx: Integer): Integer;
    class procedure UTF8DeleteCharAt(var S: string; CharIdx: Integer);
    class procedure UTF8InsertAt(var S: string; CharIdx: Integer; const InsertStr: string);
  end;

function CHXSDL3TextEditIsTextKey(const AKey: TSDL_Keycode): Boolean;
{< True for printable text keys. Works for ASCII and for Unicode keycodes
  (SDL uses the codepoint for printable characters). Modifier state is not
  considered, so Shift/AltGr combinations are included.
}

implementation

function CHXSDL3TextEditIsTextKey(const AKey: TSDL_Keycode): Boolean;
begin
  // Non-printable keycodes carry SDL_SCANCODE_MASK or are control codes.
  Result := (AKey >= 32) and (AKey <> 127) and
    ((AKey and SDLK_SCANCODE_MASK) = 0);
end;

{ cCHXSDL3TextEdit }

class function cCHXSDL3TextEdit.UTF8CharCount(const S: string): Integer;
var
  i: Integer;
begin
  Result := 0;
  i := 1;
  while i <= Length(S) do
  begin
    Inc(Result);
    Inc(i);
    while (i <= Length(S)) and ((Ord(S[i]) and $C0) = $80) do
      Inc(i);
  end;
end;

class function cCHXSDL3TextEdit.UTF8ByteIndexOfChar(const S: string; CharIdx: Integer): Integer;
var
  i, Count: Integer;
begin
  if CharIdx <= 0 then
  begin
    Result := 1;
    Exit;
  end;
  i := 1;
  Count := 0;
  while (i <= Length(S)) and (Count < CharIdx) do
  begin
    Inc(Count);
    Inc(i);
    while (i <= Length(S)) and ((Ord(S[i]) and $C0) = $80) do
      Inc(i);
  end;
  Result := i;
end;

class procedure cCHXSDL3TextEdit.UTF8DeleteCharAt(var S: string; CharIdx: Integer);
var
  StartByte, EndByte: Integer;
begin
  if (CharIdx < 0) or (CharIdx >= UTF8CharCount(S)) then Exit;
  StartByte := UTF8ByteIndexOfChar(S, CharIdx);
  EndByte := UTF8ByteIndexOfChar(S, CharIdx + 1);
  Delete(S, StartByte, EndByte - StartByte);
end;

class procedure cCHXSDL3TextEdit.UTF8InsertAt(var S: string; CharIdx: Integer; const InsertStr: string);
var
  ByteIdx: Integer;
begin
  if CharIdx < 0 then CharIdx := 0;
  if CharIdx > UTF8CharCount(S) then CharIdx := UTF8CharCount(S);
  ByteIdx := UTF8ByteIndexOfChar(S, CharIdx);
  Insert(InsertStr, S, ByteIdx);
end;

function cCHXSDL3TextEdit.MaxChars: Integer;
begin
  Result := UTF8CharCount(FText);
end;

function cCHXSDL3TextEdit.PointInside(const X, Y: CFloat): Boolean;
begin
  Result := (X >= Rect.X) and (Y >= Rect.Y) and
    (X < Rect.X + Rect.W) and (Y < Rect.Y + Rect.H);
end;

procedure cCHXSDL3TextEdit.SetText(const AValue: string);
begin
  FText := AValue;
  EnsureCursorInRange;
  FSelAnchor := FCursorPos;
  EnsureCursorVisible;
end;

procedure cCHXSDL3TextEdit.SetCursorPos(const AValue: Integer);
begin
  FCursorPos := AValue;
  EnsureCursorInRange;
  FSelAnchor := FCursorPos;
  EnsureCursorVisible;
end;

procedure cCHXSDL3TextEdit.EnsureCursorInRange;
var
  N: Integer;
begin
  N := MaxChars;
  if FCursorPos < 0 then FCursorPos := 0;
  if FCursorPos > N then FCursorPos := N;
  if FSelAnchor < 0 then FSelAnchor := 0;
  if FSelAnchor > N then FSelAnchor := N;
  if FScrollOffsetChars < 0 then FScrollOffsetChars := 0;
  if FScrollOffsetChars > N then FScrollOffsetChars := N;
end;

procedure cCHXSDL3TextEdit.EnsureCursorVisible;
var
  AvailW, W: Integer;
  ByteStart, ByteEnd: Integer;
begin
  if Font = nil then Exit;
  AvailW := Trunc(Rect.W) - 4;
  if AvailW < 1 then AvailW := 1;
  if FCursorPos < FScrollOffsetChars then
    FScrollOffsetChars := FCursorPos;
  ByteStart := UTF8ByteIndexOfChar(FText, FScrollOffsetChars);
  ByteEnd := UTF8ByteIndexOfChar(FText, FCursorPos);
  W := Font.MeasureText(Copy(FText, ByteStart, ByteEnd - ByteStart));
  while (W > AvailW) and (FScrollOffsetChars < FCursorPos) do
  begin
    Inc(FScrollOffsetChars);
    ByteStart := UTF8ByteIndexOfChar(FText, FScrollOffsetChars);
    W := Font.MeasureText(Copy(FText, ByteStart, ByteEnd - ByteStart));
  end;
end;

function cCHXSDL3TextEdit.CharIndexAtX(const ALocalX: CFloat): Integer;
var
  N, I, Count: Integer;
  ByteStart, BytePos: Integer;
  PrevW, CurW: Integer;
begin
  N := MaxChars;
  Result := FScrollOffsetChars;
  if Font = nil then Exit;
  if FScrollOffsetChars >= N then Exit(N);
  Count := N - FScrollOffsetChars;
  ByteStart := UTF8ByteIndexOfChar(FText, FScrollOffsetChars);
  PrevW := 0;
  for I := 1 to Count do
  begin
    BytePos := UTF8ByteIndexOfChar(FText, FScrollOffsetChars + I);
    CurW := Font.MeasureText(Copy(FText, ByteStart, BytePos - ByteStart));
    if ALocalX < (PrevW + CurW) / 2 then Exit(FScrollOffsetChars + I - 1);
    PrevW := CurW;
  end;
  Result := N;
end;

procedure cCHXSDL3TextEdit.MoveCursor(const ANewPos: Integer;
  const AExtend: Boolean);
begin
  FCursorPos := ANewPos;
  EnsureCursorInRange;
  if not AExtend then
    FSelAnchor := FCursorPos;
  EnsureCursorVisible;
end;

procedure cCHXSDL3TextEdit.MoveCursorToX(const AX: CFloat;
  const AExtend: Boolean);
begin
  MoveCursor(CharIndexAtX(AX - (Rect.X + 2)), AExtend);
end;

function cCHXSDL3TextEdit.HasSelection: Boolean;
begin
  Result := FSelAnchor <> FCursorPos;
end;

function cCHXSDL3TextEdit.GetSelectionStart: Integer;
begin
  if FSelAnchor < FCursorPos then
    Result := FSelAnchor
  else
    Result := FCursorPos;
end;

function cCHXSDL3TextEdit.GetSelectionEnd: Integer;
begin
  if FSelAnchor > FCursorPos then
    Result := FSelAnchor
  else
    Result := FCursorPos;
end;

function cCHXSDL3TextEdit.GetSelectedText: string;
var
  ByteStart, ByteEnd: Integer;
begin
  Result := '';
  if not HasSelection then Exit;
  ByteStart := UTF8ByteIndexOfChar(FText, GetSelectionStart);
  ByteEnd := UTF8ByteIndexOfChar(FText, GetSelectionEnd);
  Result := Copy(FText, ByteStart, ByteEnd - ByteStart);
end;

function cCHXSDL3TextEdit.DeleteSelection: Boolean;
var
  ByteStart, ByteEnd, Start: Integer;
begin
  Result := HasSelection;
  if not Result then Exit;
  Start := GetSelectionStart;
  ByteStart := UTF8ByteIndexOfChar(FText, Start);
  ByteEnd := UTF8ByteIndexOfChar(FText, GetSelectionEnd);
  Delete(FText, ByteStart, ByteEnd - ByteStart);
  FCursorPos := Start;
  FSelAnchor := Start;
  EnsureCursorInRange;
  EnsureCursorVisible;
end;

procedure cCHXSDL3TextEdit.CopySelection;
var
  S: String;
begin
  S := GetSelectedText;
  if S = '' then Exit;
  if not SDL_SetClipboardText(PAnsiChar(S)) then
    SDL_LogWarn(SDL_LOG_CATEGORY_APPLICATION,
      'TextEdit: cannot set clipboard: %s', [SDL_GetError]);
end;

procedure cCHXSDL3TextEdit.CutSelection;
begin
  if not HasSelection then Exit;
  CopySelection;
  DeleteSelection;
end;

procedure cCHXSDL3TextEdit.PasteClipboard;
var
  P: PAnsiChar;
  S: string;
begin
  if not SDL_HasClipboardText then Exit;
  P := SDL_GetClipboardText;
  if P = nil then Exit;
  try
    S := string(P);
  finally
    SDL_free(P);
  end;
  if S = '' then Exit;
  DeleteSelection;
  UTF8InsertAt(FText, FCursorPos, S);
  Inc(FCursorPos, UTF8CharCount(S));
  FSelAnchor := FCursorPos;
  EnsureCursorInRange;
  EnsureCursorVisible;
end;

procedure cCHXSDL3TextEdit.SelectAll;
begin
  FSelAnchor := 0;
  FCursorPos := MaxChars;
  EnsureCursorVisible;
end;

procedure cCHXSDL3TextEdit.ClearSelection;
begin
  FSelAnchor := FCursorPos;
end;

constructor cCHXSDL3TextEdit.Create(const AID: String; const X, Y, W, H: CFloat;
  const AFont: caCHXSDL3Font; const AWindow: PSDL_Window);
begin
  inherited Create(AID, X, Y, W, H);
  Font := AFont;
  Window := AWindow;
  FText := '';
  FCursorPos := 0;
  FScrollOffsetChars := 0;
  FSelAnchor := 0;
  FDragging := False;
  SelColor := SDLFColor(0.20, 0.40, 0.80, 0.55);
end;

destructor cCHXSDL3TextEdit.Destroy;
begin
  if Focused and Assigned(Window) then
    SDL_StopTextInput(Window);
  inherited Destroy;
end;

procedure cCHXSDL3TextEdit.SetFocus;
begin
  inherited SetFocus;
  if Assigned(Window) then
    SDL_StartTextInput(Window);
end;

procedure cCHXSDL3TextEdit.UnsetFocus;
begin
  if Assigned(Window) then
    SDL_StopTextInput(Window);
  FDragging := False;
  inherited UnsetFocus;
end;

procedure cCHXSDL3TextEdit.Setup;
begin
  // nothing
end;

procedure cCHXSDL3TextEdit.Finish;
begin
  // nothing
end;

procedure cCHXSDL3TextEdit.Compute(const FrameTime: CUInt32; var ExitProg: Boolean);
begin
  // nothing
end;

procedure cCHXSDL3TextEdit.Draw(const Render: cCHXSDL3Renderer);
var
  TY, CursorX, ClipX1, ClipX2, SelX1, SelX2: CFloat;
  AvailW, TextW, SelStart, SelEnd: Integer;
  ByteStart, ByteEnd, PrefixByte: Integer;
begin
  if Assigned(Render) then
  begin
    Render.PushDrawColor(BGColor);
    Render.RectFilled(Rect);
    Render.PopDrawColor;
    if Focused then
      Render.SetDrawColor(HLColor)
    else
      Render.SetDrawColor(BDColor);
    Render.RectBorder(Rect);
  end;

  if (Font = nil) then Exit;

  TY := Rect.Y + (Rect.H - Font.LineHeight) / 2;
  if TY < Rect.Y then TY := Rect.Y;

  AvailW := Trunc(Rect.W) - 4;
  if AvailW < 1 then AvailW := 1;
  ClipX1 := Rect.X + 2;
  ClipX2 := ClipX1 + AvailW;

  ByteStart := UTF8ByteIndexOfChar(FText, FScrollOffsetChars);

  // Selection highlight behind the text, clipped to the visible box.
  if Assigned(Render) and HasSelection then
  begin
    SelStart := GetSelectionStart;
    SelEnd := GetSelectionEnd;
    if SelStart < FScrollOffsetChars then SelStart := FScrollOffsetChars;
    if SelEnd > MaxChars then SelEnd := MaxChars;
    if SelEnd > SelStart then
    begin
      PrefixByte := UTF8ByteIndexOfChar(FText, SelStart);
      ByteEnd := UTF8ByteIndexOfChar(FText, SelEnd);
      SelX1 := ClipX1 + Font.MeasureText(
        Copy(FText, ByteStart, PrefixByte - ByteStart));
      SelX2 := ClipX1 + Font.MeasureText(
        Copy(FText, ByteStart, ByteEnd - ByteStart));
      if SelX1 < ClipX1 then SelX1 := ClipX1;
      if SelX2 > ClipX2 then SelX2 := ClipX2;
      if SelX2 > SelX1 then
      begin
        Render.SetDrawColor(SelColor);
        Render.RectFilled(SelX1, TY, SelX2 - SelX1, Font.LineHeight);
      end;
    end;
  end;

  if FText <> '' then
    Font.RenderDynStrClipped(ClipX1, TY, Copy(FText, ByteStart, MaxInt),
      AvailW, taLeft);

  if Focused then
  begin
    ByteEnd := UTF8ByteIndexOfChar(FText, FCursorPos);
    TextW := Font.MeasureText(Copy(FText, ByteStart, ByteEnd - ByteStart));
    CursorX := ClipX1 + TextW;
    if CursorX < ClipX1 then CursorX := ClipX1;
    if CursorX > ClipX2 - 1 then CursorX := ClipX2 - 1;
    if Assigned(Render) then
    begin
      Render.SetDrawColor(1, 1, 1, 1);
      Render.Line(CursorX, Rect.Y + 2, CursorX, Rect.Y + Rect.H - 2);
    end;
  end;
end;

procedure cCHXSDL3TextEdit.HandleEvent(const aEvent: TSDL_Event;
  var Handled, ExitProg: Boolean);
var
  KeyCode: TSDL_Keycode;
  Ctrl, Shift, Extend: Boolean;
  Pos: Integer;
begin
  if ExitProg then Exit;

  inherited HandleEvent(aEvent, Handled, ExitProg);
  if ExitProg then Exit;
  if not Focused then Exit;

  case aEvent.type_ of
    SDL_EVENT_KEY_DOWN:
    begin
      KeyCode := aEvent.key.key;
      Ctrl := (aEvent.key.mod_ and SDL_KMOD_CTRL) <> 0;
      Shift := (aEvent.key.mod_ and SDL_KMOD_SHIFT) <> 0;

      if Ctrl then
        case KeyCode of
          SDLK_A: begin SelectAll; Handled := True; Exit; end;
          SDLK_C: begin CopySelection; Handled := True; Exit; end;
          SDLK_X: begin CutSelection; Handled := True; Exit; end;
          SDLK_V: begin PasteClipboard; Handled := True; Exit; end;
        end;

      case KeyCode of
        SDLK_BACKSPACE:
        begin
          if (not DeleteSelection) and (FCursorPos > 0) then
          begin
            UTF8DeleteCharAt(FText, FCursorPos - 1);
            Dec(FCursorPos);
            FSelAnchor := FCursorPos;
            EnsureCursorInRange;
            EnsureCursorVisible;
          end;
          Handled := True;
        end;
        SDLK_DELETE:
        begin
          if (not DeleteSelection) and (FCursorPos < MaxChars) then
          begin
            UTF8DeleteCharAt(FText, FCursorPos);
            EnsureCursorInRange;
            EnsureCursorVisible;
          end;
          Handled := True;
        end;
        SDLK_LEFT:
        begin
          Pos := FCursorPos;
          if HasSelection and (not Shift) then
            Pos := GetSelectionStart
          else if Pos > 0 then
            Dec(Pos);
          MoveCursor(Pos, Shift);
          Handled := True;
        end;
        SDLK_RIGHT:
        begin
          Pos := FCursorPos;
          if HasSelection and (not Shift) then
            Pos := GetSelectionEnd
          else if Pos < MaxChars then
            Inc(Pos);
          MoveCursor(Pos, Shift);
          Handled := True;
        end;
        SDLK_HOME:
        begin
          MoveCursor(0, Shift);
          Handled := True;
        end;
        SDLK_END:
        begin
          MoveCursor(MaxChars, Shift);
          Handled := True;
        end;
        SDLK_RETURN, SDLK_KP_ENTER:
        begin
          // Unfocus on Enter (simple behavior)
          UnsetFocus;
          Handled := True;
        end;
        SDLK_ESCAPE:
        begin
          // Don't consume ESC (global exit in engine)
          Handled := False;
        end;
      else
        // Capture printable text keys (any modifier: Shift, AltGr...),
        // so they don't reach other components. The text itself is
        // inserted from SDL_EVENT_TEXT_INPUT.
        Handled := CHXSDL3TextEditIsTextKey(KeyCode);
      end;
    end;

    SDL_EVENT_KEY_UP:
    begin
      Handled := CHXSDL3TextEditIsTextKey(aEvent.key.key);
    end;

    SDL_EVENT_TEXT_INPUT:
    begin
      if aEvent.text.text <> nil then
      begin
        DeleteSelection;
        UTF8InsertAt(FText, FCursorPos, string(aEvent.text.text));
        Inc(FCursorPos, UTF8CharCount(string(aEvent.text.text)));
        FSelAnchor := FCursorPos;
        EnsureCursorInRange;
        EnsureCursorVisible;
      end;
      Handled := True;
    end;

    SDL_EVENT_TEXT_EDITING:
    begin
      // For basic version, ignore composition preview
      Handled := True;
    end;

    SDL_EVENT_MOUSE_BUTTON_DOWN:
    begin
      if aEvent.button.button <> SDL_BUTTON_LEFT then Exit;
      if not PointInside(aEvent.button.x, aEvent.button.y) then Exit;
      Extend := (SDL_GetModState and SDL_KMOD_SHIFT) <> 0;
      MoveCursorToX(aEvent.button.x, Extend);
      FDragging := True;
      Handled := True;
    end;

    SDL_EVENT_MOUSE_MOTION:
    begin
      if not FDragging then Exit;
      if (aEvent.motion.state and SDL_BUTTON_LMASK) = 0 then
      begin
        FDragging := False;
        Exit;
      end;
      MoveCursorToX(aEvent.motion.x, True);
    end;

    SDL_EVENT_MOUSE_BUTTON_UP:
    begin
      if aEvent.button.button = SDL_BUTTON_LEFT then
        FDragging := False;
    end;
  end;
end;

end.
