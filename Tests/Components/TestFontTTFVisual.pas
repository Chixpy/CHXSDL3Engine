program TestFontTTFVisual;
{<
  Visual test for cCHXSDL3FontTTF and cCHXSDL3Label.

  Shows different point sizes, UTF-8 text, variable widths, RGBA colors,
  alpha, alignment/clipping and labels using a TTF font. The test font is
  the bundled DejaVuSansCondensed.ttf copied next to the executable.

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
  ucaCHXSDL3Font, ucCHXSDL3FontTTF, ucCHXSDL3Label;

const
  kRenderW = 800;
  kRenderH = 540;
  kWinScale = 1;
  kFullScreen = False;
  kRDriver = '';
  kProgVersion = '1.0';

  // Direct RenderDynStrClipped boxes.
  kAlignBoxX = 420;
  kAlignBoxW = 356;
  kAlignBoxH = 32;

  // Label component boxes.
  kLabelLeftX = 24;
  kLabelRightX = 420;
  kLabelW = 356;
  kLabelH = 32;
  kLabelTopY = 400;
  kLabelBottomY = 440;

type
  { cFontTTFVisualEng }

  cFontTTFVisualEng = class(cCHXSDL3Engine)
  private
    FFont16: cCHXSDL3FontTTF;
    FFont20: cCHXSDL3FontTTF;
    FFont24: cCHXSDL3FontTTF;
    FFont32: cCHXSDL3FontTTF;
    FSnapshotMode: Boolean;
    FSnapshotRequested: Boolean;
  protected
    procedure Setup; override;
    procedure Finish; override;
    procedure Compute(var ExitProg: Boolean); override;
    procedure Draw; override;
    procedure HandleEvent(const aEvent: TSDL_Event; var Handled: Boolean;
      var ExitProg: Boolean); override;

    procedure FillBox(const X, Y, W, H: CFloat);
    procedure DrawBoxBorder(const X, Y, W, H: CFloat);
    procedure DrawSectionTitle(const X, Y: CFloat; const Text: String);
    procedure DrawAlignedSample(const X, Y, W, H: CFloat;
      const Text: String; const Align: TCHXSDL3TextAlign;
      const Font: cCHXSDL3FontTTF; const Color: TSDL_FColor);
    procedure DrawLabelBox(const X, Y, W, H: CFloat);
  public
    FontFile: String;
  end;

{ cFontTTFVisualEng }

procedure cFontTTFVisualEng.Setup;
var
  i: Integer;
  aLabel: cCHXSDL3Label;
begin
  ShowFrameRate := False;
  FSnapshotMode := False;
  FSnapshotRequested := False;
  for i := 1 to ParamCount do
    if LowerCase(ParamStr(i)) = '--snapshot' then
      FSnapshotMode := True;

  FFont16 := cCHXSDL3FontTTF.Create(Render, SDLFColor(0.88, 0.90, 0.95, 1),
    FontFile, 16);
  FFont20 := cCHXSDL3FontTTF.Create(Render, SDLFColor(1, 1, 1, 1),
    FontFile, 20);
  FFont24 := cCHXSDL3FontTTF.Create(Render, SDLFColor(1, 1, 1, 1),
    FontFile, 24);
  FFont32 := cCHXSDL3FontTTF.Create(Render, SDLFColor(1, 0.92, 0.70, 1),
    FontFile, 32);

  if not FFont20.IsLoaded then Exit;

  aLabel := cCHXSDL3Label.Create('TTFLeftLabel', kLabelLeftX,
    kLabelTopY, kLabelW, kLabelH, FFont20, 'Label left aligned');
  aLabel.TextAlign := taLeft;
  AddComponent(aLabel);

  aLabel := cCHXSDL3Label.Create('TTFCenterLabel', kLabelLeftX,
    kLabelBottomY, kLabelW, kLabelH, FFont20, 'Label centered');
  aLabel.TextAlign := taCenter;
  AddComponent(aLabel);

  aLabel := cCHXSDL3Label.Create('TTFRightLabel', kLabelRightX,
    kLabelTopY, kLabelW, kLabelH, FFont20, 'Label right aligned');
  aLabel.TextAlign := taRight;
  AddComponent(aLabel);

  aLabel := cCHXSDL3Label.Create('TTFClippedLabel', kLabelRightX,
    kLabelBottomY, kLabelW, kLabelH, FFont20,
    'Long centered label is also cropped at box edges');
  aLabel.TextAlign := taCenter;
  AddComponent(aLabel);
end;

procedure cFontTTFVisualEng.Finish;
begin
  FreeAndNil(FFont16);
  FreeAndNil(FFont20);
  FreeAndNil(FFont24);
  FreeAndNil(FFont32);
end;

procedure cFontTTFVisualEng.Compute(var ExitProg: Boolean);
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

procedure cFontTTFVisualEng.FillBox(const X, Y, W, H: CFloat);
begin
  Render.SetDrawColor(0.13, 0.16, 0.23, 1);
  Render.RectFilled(X, Y, W, H);
end;

procedure cFontTTFVisualEng.DrawBoxBorder(const X, Y, W, H: CFloat);
begin
  Render.SetDrawColor(0.48, 0.55, 0.70, 1);
  Render.RectBorder(X, Y, W, H);
end;

procedure cFontTTFVisualEng.DrawSectionTitle(const X, Y: CFloat;
  const Text: String);
begin
  FFont16.Color := SDLFColor(1, 0.82, 0.32, 1);
  FFont16.RenderDynStr(X, Y, Text);
end;

procedure cFontTTFVisualEng.DrawAlignedSample(const X, Y, W, H: CFloat;
  const Text: String; const Align: TCHXSDL3TextAlign;
  const Font: cCHXSDL3FontTTF; const Color: TSDL_FColor);
var
  TY: CFloat;
begin
  FillBox(X, Y, W, H);
  Font.Color := Color;
  TY := Y + (H - Font.LineHeight) / 2;
  if TY < Y then TY := Y;
  Font.RenderDynStrClipped(X, TY, Text, Trunc(W), Align);
  DrawBoxBorder(X, Y, W, H);
end;

procedure cFontTTFVisualEng.DrawLabelBox(const X, Y, W, H: CFloat);
begin
  FillBox(X, Y, W, H);
  DrawBoxBorder(X, Y, W, H);
end;

procedure cFontTTFVisualEng.Draw;
var
  CX: CFloat;
  Height: Integer;
begin
  Render.Clear(0.055, 0.065, 0.095, 1);

  if not FFont32.IsLoaded then
  begin
    FontDebug.Color := SDLFColor(1, 0.4, 0.4, 1);
    FontDebug.RenderDynStr(24, 24, 'TTF font could not be loaded.');
    FontDebug.RenderDynStr(24, 44, 'DejaVuSansCondensed.ttf');
    FontDebug.RenderDynStr(24, 64, FontFile);
    Exit;
  end;

  // Header
  FFont32.Color := SDLFColor(1, 0.92, 0.70, 1);
  FFont32.RenderDynStr(24, 12, 'CHXSDL3Engine - cCHXSDL3FontTTF');
  FFont16.Color := SDLFColor(0.72, 0.78, 0.90, 1);
  FFont16.RenderDynStr(24, 54,
    'SDL3_ttf | DejaVu Sans Condensed | single-line UTF-8 | variable widths');
  Render.SetDrawColor(0.22, 0.27, 0.38, 1);
  Render.RectFilled(24, 76, kRenderW - 48, 1);

  // 1) Sizes, UTF-8 and variable widths
  DrawSectionTitle(24, 86, '1) Point sizes / UTF-8 / variable widths');
  FFont16.Color := SDLFColor(0.90, 0.92, 0.97, 1);
  FFont16.RenderDynStr(24, 110, '16 pt: The quick brown fox.');
  FFont24.Color := SDLFColor(0.90, 0.92, 0.97, 1);
  FFont24.RenderDynStr(24, 132, '24 pt: ¡Hola, mundo! ñ é ü');
  FFont32.Color := SDLFColor(0.90, 0.92, 0.97, 1);
  FFont32.RenderDynStr(24, 164, '32 pt: Ñandú € 123');
  FFont16.Color := SDLFColor(0.68, 0.88, 0.78, 1);
  FFont16.RenderDynStr(24, 214,
    'UTF-8: áéíóú ñ ü ¿¡ • € © — Ω αβγ Привет');
  FFont16.Color := SDLFColor(0.72, 0.78, 0.90, 1);
  FFont16.RenderDynStr(24, 240, Format(
    'Widths (20 pt): iiii=%d px  WWWW=%d px',
    [FFont20.MeasureText('iiii'), FFont20.MeasureText('WWWW')]));

  // 2) RGBA colors and alpha
  DrawSectionTitle(24, 270, '2) RGBA colors / alpha');
  CX := 24;
  FFont20.Color := SDLFColor(1, 0.35, 0.35, 1);
  CX := CX + FFont20.RenderDynStr(CX, 294, 'Red') + 18;
  FFont20.Color := SDLFColor(0.35, 1, 0.45, 1);
  CX := CX + FFont20.RenderDynStr(CX, 294, 'Green') + 18;
  FFont20.Color := SDLFColor(0.40, 0.65, 1, 1);
  CX := CX + FFont20.RenderDynStr(CX, 294, 'Blue') + 18;
  FFont20.Color := SDLFColor(1, 0.85, 0.25, 1);
  FFont20.RenderDynStr(CX, 294, 'Yellow');

  // Background strips for alpha test.
  Render.SetDrawColor(0.22, 0.30, 0.45, 1);
  Render.RectFilled(24, 322, 356, 34);
  Render.SetDrawColor(0.60, 0.28, 0.34, 1);
  Render.RectFilled(24, 322, 178, 34);
  Render.SetDrawColor(0.24, 0.52, 0.38, 1);
  Render.RectFilled(202, 322, 178, 34);
  FFont20.Color := SDLFColor(1, 1, 1, 0.55);
  Height := FFont20.LineHeight;
  FFont20.RenderDynStr(32, 322 + (34 - Height) / 2,
    '55% alpha over striped background');

  // 3) Alignment and clipping
  DrawSectionTitle(kAlignBoxX, 86,
    '3) Alignment & clipping (RenderDynStrClipped)');
  DrawAlignedSample(kAlignBoxX, 110, kAlignBoxW, kAlignBoxH,
    'Left aligned', taLeft, FFont20, SDLFColor(0.92, 0.94, 0.98, 1));
  DrawAlignedSample(kAlignBoxX, 150, kAlignBoxW, kAlignBoxH,
    'Centered text', taCenter, FFont20, SDLFColor(0.92, 0.94, 0.98, 1));
  DrawAlignedSample(kAlignBoxX, 190, kAlignBoxW, kAlignBoxH,
    'Right aligned', taRight, FFont20, SDLFColor(0.92, 0.94, 0.98, 1));
  DrawAlignedSample(kAlignBoxX, 230, kAlignBoxW, 42,
    'Long centered text is cropped visually, not shifted',
    taCenter, FFont20, SDLFColor(1, 0.58, 0.82, 1));

  // 4) Label components (text drawn after Draw by the engine).
  DrawSectionTitle(24, 374,
    '4) cCHXSDL3Label components (Font + TextAlign)');
  DrawLabelBox(kLabelLeftX, kLabelTopY, kLabelW, kLabelH);
  DrawLabelBox(kLabelLeftX, kLabelBottomY, kLabelW, kLabelH);
  DrawLabelBox(kLabelRightX, kLabelTopY, kLabelW, kLabelH);
  DrawLabelBox(kLabelRightX, kLabelBottomY, kLabelW, kLabelH);

  // Footer.
  FFont16.Color := SDLFColor(0.62, 0.68, 0.80, 1);
  FFont16.RenderDynStr(24, 500,
    'PrintScreen: screenshot   F11: FPS   ESC / Q: quit');

  // Labels use FFont20; keep it white for the component pass.
  FFont20.Color := SDLFColor(1, 1, 1, 1);
end;

procedure cFontTTFVisualEng.HandleEvent(const aEvent: TSDL_Event;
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
  App: cFontTTFVisualEng;
  ProgName, FontFile: String;
begin
  ProgName := ExtractFileName(ParamStr(0));
  FontFile := ExpandFileName(ExtractFilePath(ParamStr(0)) +
    'Fonts' + PathDelim + 'DejaVuSansCondensed.ttf');
  ChDir(ExtractFilePath(ParamStr(0)));

  SDL_SetAppMetadata(PAnsiChar(ProgName), kProgVersion,
    PAnsiChar('com.chixpy.' + ProgName));
  SDL_SetAppMetadataProperty(SDL_PROP_APP_METADATA_CREATOR_STRING, 'Chixpy');
  SDL_SetAppMetadataProperty(SDL_PROP_APP_METADATA_COPYRIGHT_STRING,
    '(C) 2026 Chixpy');
  SDL_SetAppMetadataProperty(SDL_PROP_APP_METADATA_URL_STRING,
    'https://github.com/Chixpy');
  SDL_SetAppMetadataProperty(SDL_PROP_APP_METADATA_TYPE_STRING, 'application');

  App := cFontTTFVisualEng.Create(True, ProgName, kRenderW, kRenderH,
    kWinScale, kFullScreen, kRDriver);
  try
    App.FontFile := FontFile;
    App.Run;
  finally
    FreeAndNil(App);
  end;
end.
