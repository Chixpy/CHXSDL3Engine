program TestButtonVisual;
{<
  Visual test for cCHXSDL3Button.

  Shows every visual state (normal, hover, pressed, disabled), caption
  alignment, glyph-only and caption-only buttons, custom styles, padding/gap
  and automatic sizing.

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
  ucCHXSDL3Surface, ucCHXSDL3Texture, ucCHXSDL3Button, ucaCHXSDL3Font;

const
  kRenderW = 800;
  kRenderH = 540;
  kWinScale = 1;
  kFullScreen = False;
  kRDriver = '';
  kProgVersion = '1.0';

type
  { cButtonVisualEng }

  cButtonVisualEng = class(cCHXSDL3Engine)
  private
    FGlyph: cCHXSDL3Texture;
    FStates: array[0..3] of cCHXSDL3Button;
    FAligns: array[0..4] of cCHXSDL3Button;
    FCustom: array[0..3] of cCHXSDL3Button;
    FAutoSized: array[0..2] of cCHXSDL3Button;
    FSnapshotMode: Boolean;
    FSnapshotRequested: Boolean;
  protected
    procedure Setup; override;
    procedure Finish; override;
    procedure Compute(var ExitProg: Boolean); override;
    procedure Draw; override;
    procedure HandleEvent(const aEvent: TSDL_Event; var Handled: Boolean;
      var ExitProg: Boolean); override;

    function BuildGlyphTexture: cCHXSDL3Texture;
    procedure ApplyNormalStyle(const Btn: cCHXSDL3Button);
    procedure SendMotion(const Btn: cCHXSDL3Button);
    procedure SendMouseDown(const Btn: cCHXSDL3Button);
    procedure DrawSectionTitle(const X, Y: CFloat; const Text: String);
    procedure DrawCaption(const X, Y: CFloat; const Text: String);
  public
  end;

{ cButtonVisualEng }

function cButtonVisualEng.BuildGlyphTexture: cCHXSDL3Texture;
var
  Surf: cCHXSDL3Surface;
  X, Y: Integer;
  InArrow: Boolean;
begin
  // A white play/arrow glyph over transparent pixels.
  Surf := cCHXSDL3Surface.Create(24, 24);
  try
    for Y := 0 to 23 do
      for X := 0 to 23 do
      begin
        InArrow := (X >= 6) and (X <= 17) and
          (Abs(Y - 11.5) <= (X - 6) * 0.55);
        if InArrow then
          Surf.WritePixel(X, Y, 255, 255, 255, 255)
        else
          Surf.WritePixel(X, Y, 0, 0, 0, 0);
      end;
    Result := cCHXSDL3Texture.CreateFromSurface(Render, Surf);
  finally
    Surf.Free;
  end;
end;

procedure cButtonVisualEng.ApplyNormalStyle(const Btn: cCHXSDL3Button);
begin
  Btn.Styles[bsNormal].BGColor := SDLFColor(0.16, 0.20, 0.30, 1);
  Btn.Styles[bsNormal].BorderColor := SDLFColor(0.45, 0.55, 0.75, 1);
  Btn.Styles[bsHover].BGColor := SDLFColor(0.24, 0.32, 0.46, 1);
  Btn.Styles[bsHover].BorderColor := SDLFColor(0.95, 0.80, 0.30, 1);
  Btn.Styles[bsPressed].BGColor := SDLFColor(0.55, 0.30, 0.12, 1);
  Btn.Styles[bsPressed].BorderColor := SDLFColor(1.0, 0.60, 0.20, 1);
  Btn.Styles[bsDisabled].BGColor := SDLFColor(0.12, 0.12, 0.13, 1);
  Btn.Styles[bsDisabled].BorderColor := SDLFColor(0.30, 0.30, 0.32, 1);
end;

procedure cButtonVisualEng.SendMotion(const Btn: cCHXSDL3Button);
var
  Event: TSDL_Event;
  Handled, ExitProg: Boolean;
begin
  FillChar(Event, SizeOf(Event), 0);
  Event.type_ := SDL_EVENT_MOUSE_MOTION;
  Event.motion.x := Btn.Rect.X + Btn.Rect.W / 2;
  Event.motion.y := Btn.Rect.Y + Btn.Rect.H / 2;
  Handled := False;
  ExitProg := False;
  Btn.HandleEvent(Event, Handled, ExitProg);
end;

procedure cButtonVisualEng.SendMouseDown(const Btn: cCHXSDL3Button);
var
  Event: TSDL_Event;
  Handled, ExitProg: Boolean;
begin
  FillChar(Event, SizeOf(Event), 0);
  Event.type_ := SDL_EVENT_MOUSE_BUTTON_DOWN;
  Event.button.button := cuint8(SDL_BUTTON_LEFT);
  Event.button.down := True;
  Event.button.x := Btn.Rect.X + Btn.Rect.W / 2;
  Event.button.y := Btn.Rect.Y + Btn.Rect.H / 2;
  Handled := False;
  ExitProg := False;
  Btn.HandleEvent(Event, Handled, ExitProg);
end;

procedure cButtonVisualEng.Setup;
var
  i: Integer;
  X: CFloat;
begin
  ShowFrameRate := False;
  FSnapshotMode := False;
  FSnapshotRequested := False;
  for i := 1 to ParamCount do
    if LowerCase(ParamStr(i)) = '--snapshot' then
      FSnapshotMode := True;

  FGlyph := BuildGlyphTexture;

  // Row 1: visual states.
  for i := 0 to 3 do
  begin
    FStates[i] := cCHXSDL3Button.Create('State' + IntToStr(i),
      24 + i * 188, 76, 176, 34, FontDebug, 'State ' + IntToStr(i), FGlyph);
    ApplyNormalStyle(FStates[i]);
  end;
  FStates[3].Enabled := False;
  SendMotion(FStates[1]);
  SendMotion(FStates[2]);
  SendMouseDown(FStates[2]);

  // Row 2: caption alignment, glyph only, caption only.
  X := 24;
  FAligns[0] := cCHXSDL3Button.Create('AlignL', X, 152, 150, 32,
    FontDebug, 'Left', FGlyph);
  FAligns[0].CaptionAlign := taLeft;
  X := X + 158;
  FAligns[1] := cCHXSDL3Button.Create('AlignC', X, 152, 150, 32,
    FontDebug, 'Center', FGlyph);
  X := X + 158;
  FAligns[2] := cCHXSDL3Button.Create('AlignR', X, 152, 150, 32,
    FontDebug, 'Right', FGlyph);
  FAligns[2].CaptionAlign := taRight;
  X := X + 158;
  FAligns[3] := cCHXSDL3Button.Create('GlyphOnly', X, 152, 60, 32,
    FontDebug, '', FGlyph);
  X := X + 68;
  FAligns[4] := cCHXSDL3Button.Create('CaptionOnly', X, 152, 100, 32,
    FontDebug, 'Caption', nil);
  for i := 0 to 4 do
    ApplyNormalStyle(FAligns[i]);

  // Row 3: custom styles, padding and gap.
  FCustom[0] := cCHXSDL3Button.Create('Green', 24, 228, 176, 34,
    FontDebug, 'Green', FGlyph);
  FCustom[0].Styles[bsNormal].BGColor := SDLFColor(0.10, 0.30, 0.16, 1);
  FCustom[0].Styles[bsNormal].BorderColor := SDLFColor(0.35, 0.85, 0.45, 1);
  FCustom[1] := cCHXSDL3Button.Create('Red', 208, 228, 176, 34,
    FontDebug, 'Red', FGlyph);
  FCustom[1].Styles[bsNormal].BGColor := SDLFColor(0.34, 0.10, 0.12, 1);
  FCustom[1].Styles[bsNormal].BorderColor := SDLFColor(0.95, 0.40, 0.40, 1);
  FCustom[2] := cCHXSDL3Button.Create('Pad8Gap8', 392, 228, 176, 34,
    FontDebug, 'Pad8 Gap8', FGlyph);
  FCustom[2].Padding := 8;
  FCustom[2].Gap := 8;
  ApplyNormalStyle(FCustom[2]);
  FCustom[3] := cCHXSDL3Button.Create('NoGlyph', 576, 228, 176, 34,
    FontDebug, 'No glyph', nil);
  ApplyNormalStyle(FCustom[3]);

  // Row 4: AutoSize with different contents.
  FAutoSized[0] := cCHXSDL3Button.Create('Auto1', 24, 304, 1, 1,
    FontDebug, 'Auto caption', nil);
  FAutoSized[0].AutoSize;
  FAutoSized[1] := cCHXSDL3Button.Create('Auto2', 208, 304, 1, 1,
    FontDebug, '', FGlyph);
  FAutoSized[1].AutoSize;
  FAutoSized[2] := cCHXSDL3Button.Create('Auto3', 392, 304, 1, 1,
    FontDebug, 'Glyph + caption', FGlyph);
  FAutoSized[2].AutoSize;
  for i := 0 to 2 do
    ApplyNormalStyle(FAutoSized[i]);
end;

procedure cButtonVisualEng.Finish;
var
  i: Integer;
begin
  for i := 0 to High(FAutoSized) do
    FreeAndNil(FAutoSized[i]);
  for i := 0 to High(FCustom) do
    FreeAndNil(FCustom[i]);
  for i := 0 to High(FAligns) do
    FreeAndNil(FAligns[i]);
  for i := 0 to High(FStates) do
    FreeAndNil(FStates[i]);
  FreeAndNil(FGlyph);
end;

procedure cButtonVisualEng.Compute(var ExitProg: Boolean);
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

procedure cButtonVisualEng.DrawSectionTitle(const X, Y: CFloat;
  const Text: String);
begin
  FontDebug.Color := SDLFColor(1, 0.82, 0.32, 1);
  FontDebug.RenderDynStr(X, Y, Text);
end;

procedure cButtonVisualEng.DrawCaption(const X, Y: CFloat;
  const Text: String);
begin
  FontDebug.Color := SDLFColor(0.78, 0.83, 0.92, 1);
  FontDebug.RenderDynStr(X, Y, Text);
end;

procedure cButtonVisualEng.Draw;
var
  i: Integer;
begin
  Render.Clear(0.055, 0.065, 0.095, 1);

  FontDebug.Color := SDLFColor(1, 0.92, 0.70, 1);
  FontDebug.RenderDynStr(24, 10, 'CHXSDL3Engine - cCHXSDL3Button');
  FontDebug.Color := SDLFColor(0.72, 0.78, 0.90, 1);
  FontDebug.RenderDynStr(24, 26,
    'States, caption alignment, glyph, padding/gap, custom styles and AutoSize');
  Render.SetDrawColor(0.22, 0.27, 0.38, 1);
  Render.RectFilled(24, 42, kRenderW - 48, 1);

  DrawSectionTitle(24, 56, '1) States: Normal, Hover, Pressed, Disabled');
  for i := 0 to 3 do
    FStates[i].Draw(Render);
  DrawCaption(24, 112, 'bsNormal');
  DrawCaption(212, 112, 'bsHover');
  DrawCaption(400, 112, 'bsPressed');
  DrawCaption(588, 112, 'bsDisabled');

  DrawSectionTitle(24, 132,
    '2) Caption alignment, glyph only and caption only');
  for i := 0 to 4 do
    FAligns[i].Draw(Render);
  DrawCaption(24, 186, 'taLeft / taCenter / taRight / glyph / caption');

  DrawSectionTitle(24, 208, '3) Custom styles, padding and gap');
  for i := 0 to 3 do
    FCustom[i].Draw(Render);

  DrawSectionTitle(24, 284, '4) AutoSize');
  for i := 0 to 2 do
    FAutoSized[i].Draw(Render);

  DrawCaption(24, 524,
    'PrintScreen: screenshot   F11: FPS   ESC / Q: quit');
end;

procedure cButtonVisualEng.HandleEvent(const aEvent: TSDL_Event;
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
  App: cButtonVisualEng;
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

  App := cButtonVisualEng.Create(True, ProgName, kRenderW, kRenderH,
    kWinScale, kFullScreen, kRDriver);
  try
    App.Run;
  finally
    FreeAndNil(App);
  end;
end.
