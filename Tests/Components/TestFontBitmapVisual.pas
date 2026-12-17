program TestFontBitmapVisual;
{<
  Visual test for cCHXSDL3FontBitmapGray, cCHXSDL3FontBitmapColor and
  cCHXSDL3Label.

  Shows a tinted grayscale bitmap atlas, a multicolor atlas with and without
  a color key, fallback glyphs, alignment/clipping and label components. The
  atlases are the bundled BMP files copied to Fonts/ next to the executable.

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
  ucaCHXSDL3Font, ucCHXSDL3FontBitmap, ucCHXSDL3Label;

const
  kRenderW = 800;
  kRenderH = 540;
  kWinScale = 1;
  kFullScreen = False;
  kRDriver = '';
  kProgVersion = '1.0';

  kGlyphW = 8;
  kGlyphH = 8;
  kColumns = 16;
  kFirstChar = 32;

  kAlignBoxLeftX = 24;
  kAlignBoxRightX = 420;
  kAlignBoxW = 356;
  kAlignBoxH = 24;

  kLabelLeftX = 24;
  kLabelRightX = 420;
  kLabelW = 356;
  kLabelH = 24;
  kLabelTopY = 334;
  kLabelBottomY = 368;

type
  { cFontBitmapVisualEng }

  cFontBitmapVisualEng = class(cCHXSDL3Engine)
  private
    FGray: cCHXSDL3FontBitmapGray;
    FColor: cCHXSDL3FontBitmapColor;
    FColorNoKey: cCHXSDL3FontBitmapColor;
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
      const Color: TSDL_FColor);
    procedure DrawLabelBox(const X, Y, W, H: CFloat);
  public
    MaskFontFile: String;
    ColorFontFile: String;
  end;

{ cFontBitmapVisualEng }

procedure cFontBitmapVisualEng.Setup;
var
  i: Integer;
  Key: TSDL_Color;
  aLabel: cCHXSDL3Label;
begin
  ShowFrameRate := False;
  FSnapshotMode := False;
  FSnapshotRequested := False;
  for i := 1 to ParamCount do
    if LowerCase(ParamStr(i)) = '--snapshot' then
      FSnapshotMode := True;

  Key.r := 0;
  Key.g := 0;
  Key.b := 0;
  Key.a := 255;

  FGray := cCHXSDL3FontBitmapGray.Create(Render,
    SDLFColor(0.88, 0.90, 0.95, 1), MaskFontFile,
    kGlyphW, kGlyphH, kColumns, kFirstChar);
  FColor := cCHXSDL3FontBitmapColor.Create(Render,
    SDLFColor(0.88, 0.90, 0.95, 1), ColorFontFile,
    kGlyphW, kGlyphH, kColumns, kFirstChar, @Key);
  FColorNoKey := cCHXSDL3FontBitmapColor.Create(Render,
    SDLFColor(1, 1, 1, 1), ColorFontFile,
    kGlyphW, kGlyphH, kColumns, kFirstChar, nil);

  if (FGray.Texture = nil) or (FColor.Texture = nil) then Exit;

  aLabel := cCHXSDL3Label.Create('BitmapGrayLeftLabel', kLabelLeftX,
    kLabelTopY, kLabelW, kLabelH, FGray, 'Gray label left');
  aLabel.TextAlign := taLeft;
  AddComponent(aLabel);

  aLabel := cCHXSDL3Label.Create('BitmapColorCenterLabel', kLabelLeftX,
    kLabelBottomY, kLabelW, kLabelH, FColor, 'Color label centered');
  aLabel.TextAlign := taCenter;
  AddComponent(aLabel);

  aLabel := cCHXSDL3Label.Create('BitmapGrayRightLabel', kLabelRightX,
    kLabelTopY, kLabelW, kLabelH, FGray, 'Gray label right');
  aLabel.TextAlign := taRight;
  AddComponent(aLabel);

  aLabel := cCHXSDL3Label.Create('BitmapColorClippedLabel', kLabelRightX,
    kLabelBottomY, kLabelW, kLabelH, FColor,
    'Long centered color label is cropped at box edges');
  aLabel.TextAlign := taCenter;
  AddComponent(aLabel);
end;

procedure cFontBitmapVisualEng.Finish;
begin
  FreeAndNil(FColorNoKey);
  FreeAndNil(FColor);
  FreeAndNil(FGray);
end;

procedure cFontBitmapVisualEng.Compute(var ExitProg: Boolean);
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

procedure cFontBitmapVisualEng.FillBox(const X, Y, W, H: CFloat);
begin
  Render.SetDrawColor(0.13, 0.16, 0.23, 1);
  Render.RectFilled(X, Y, W, H);
end;

procedure cFontBitmapVisualEng.DrawBoxBorder(const X, Y, W, H: CFloat);
begin
  Render.SetDrawColor(0.48, 0.55, 0.70, 1);
  Render.RectBorder(X, Y, W, H);
end;

procedure cFontBitmapVisualEng.DrawSectionTitle(const X, Y: CFloat;
  const Text: String);
begin
  FGray.Color := SDLFColor(1, 0.82, 0.32, 1);
  FGray.RenderDynStr(X, Y, Text);
end;

procedure cFontBitmapVisualEng.DrawAlignedSample(const X, Y, W, H: CFloat;
  const Text: String; const Align: TCHXSDL3TextAlign;
  const Color: TSDL_FColor);
var
  TY: CFloat;
begin
  FillBox(X, Y, W, H);
  FGray.Color := Color;
  TY := Y + (H - FGray.LineHeight) / 2;
  if TY < Y then TY := Y;
  FGray.RenderDynStrClipped(X, TY, Text, Trunc(W), Align);
  DrawBoxBorder(X, Y, W, H);
end;

procedure cFontBitmapVisualEng.DrawLabelBox(const X, Y, W, H: CFloat);
begin
  FillBox(X, Y, W, H);
  DrawBoxBorder(X, Y, W, H);
end;

procedure cFontBitmapVisualEng.Draw;
const
  LongClipText =
    'Long centered bitmap text is cropped visually, not shifted';
var
  CX: CFloat;
begin
  Render.Clear(0.055, 0.065, 0.095, 1);

  if (FGray.Texture = nil) or (FColor.Texture = nil) then
  begin
    FontDebug.Color := SDLFColor(1, 0.4, 0.4, 1);
    FontDebug.RenderDynStr(24, 24, 'Bitmap atlas could not be loaded.');
    FontDebug.RenderDynStr(24, 44, MaskFontFile);
    FontDebug.RenderDynStr(24, 60, ColorFontFile);
    Exit;
  end;

  // Header
  FGray.Color := SDLFColor(1, 0.92, 0.70, 1);
  FGray.RenderDynStr(24, 14, 'CHXSDL3Engine - cCHXSDL3FontBitmap');
  FGray.Color := SDLFColor(0.72, 0.78, 0.90, 1);
  FGray.RenderDynStr(24, 30,
    '8x8 glyphs | 16 columns | FirstChar 32 | Gray mask + Color atlas');
  Render.SetDrawColor(0.22, 0.27, 0.38, 1);
  Render.RectFilled(24, 46, kRenderW - 48, 1);

  // 1) Gray bitmap mask: tint, alpha and fallback
  DrawSectionTitle(24, 60,
    '1) Gray bitmap (cCHXSDL3FontBitmapGray)');
  CX := 24;
  FGray.Color := SDLFColor(1, 0.35, 0.35, 1);
  CX := CX + FGray.RenderDynStr(CX, 80, 'Red') + 16;
  FGray.Color := SDLFColor(0.35, 1, 0.45, 1);
  CX := CX + FGray.RenderDynStr(CX, 80, 'Green') + 16;
  FGray.Color := SDLFColor(0.40, 0.65, 1, 1);
  CX := CX + FGray.RenderDynStr(CX, 80, 'Blue') + 16;
  FGray.Color := SDLFColor(1, 0.85, 0.25, 1);
  FGray.RenderDynStr(CX, 80, 'Yellow');

  Render.SetDrawColor(0.22, 0.30, 0.45, 1);
  Render.RectFilled(24, 104, 356, 26);
  Render.SetDrawColor(0.60, 0.28, 0.34, 1);
  Render.RectFilled(24, 104, 178, 26);
  Render.SetDrawColor(0.24, 0.52, 0.38, 1);
  Render.RectFilled(202, 104, 178, 26);
  FGray.Color := SDLFColor(1, 1, 1, 0.55);
  FGray.RenderDynStr(32, 113, '55% alpha over striped background');

  FGray.Color := SDLFColor(0.68, 0.88, 0.78, 1);
  FGray.RenderDynStr(24, 148, 'UTF-8: áéíóú ñ ü ¿¡ • €');
  FGray.Color := SDLFColor(0.72, 0.78, 0.90, 1);
  FGray.RenderDynStr(24, 164, 'Fallback glyph: ''?'' for non-ASCII bytes.');
  FGray.RenderDynStr(24, 180, Format(
    'Measure: A=%d  AB=%d  Aé=%d  empty=%d',
    [FGray.MeasureText('A'), FGray.MeasureText('AB'),
    FGray.MeasureText('Aé'), FGray.MeasureText('')]));
  FGray.Color := SDLFColor(0.90, 0.92, 0.97, 1);
  FGray.RenderDynStr(24, 196, 'ASCII: The quick brown fox 0123456789');

  // 2) Multicolor atlas with and without color key
  DrawSectionTitle(420, 60,
    '2) Color atlas (cCHXSDL3FontBitmapColor)');
  FColor.Color := SDLFColor(1, 0.2, 0.2, 1);
  FColor.RenderDynStr(420, 80, 'Multicolor glyphs ignore Font.Color');
  FGray.Color := SDLFColor(0.72, 0.78, 0.90, 1);
  FGray.RenderDynStr(420, 96,
    'Same glyphs, ColorKey black vs no key:');

  // Light background to compare color key behavior.
  Render.SetDrawColor(0.72, 0.78, 0.86, 1);
  Render.RectFilled(420, 116, 356, 48);
  FGray.Color := SDLFColor(0.06, 0.07, 0.10, 1);
  FGray.RenderDynStr(426, 124, 'Keyed:');
  FColor.RenderDynStr(486, 124, 'ABCD 0123 xyz');
  FGray.RenderDynStr(426, 144, 'No key:');
  FColorNoKey.RenderDynStr(486, 144, 'ABCD 0123 xyz');

  FGray.Color := SDLFColor(0.72, 0.78, 0.90, 1);
  FGray.RenderDynStr(420, 174,
    'No key = black tiles; ColorKey = transparent.');

  // 3) Alignment and clipping
  DrawSectionTitle(24, 216,
    '3) Alignment & clipping (RenderDynStrClipped)');
  DrawAlignedSample(kAlignBoxLeftX, 236, kAlignBoxW, kAlignBoxH,
    'Left aligned', taLeft, SDLFColor(0.92, 0.94, 0.98, 1));
  DrawAlignedSample(kAlignBoxLeftX, 268, kAlignBoxW, kAlignBoxH,
    'Centered text', taCenter, SDLFColor(0.92, 0.94, 0.98, 1));
  DrawAlignedSample(kAlignBoxRightX, 236, kAlignBoxW, kAlignBoxH,
    'Right aligned', taRight, SDLFColor(0.92, 0.94, 0.98, 1));
  DrawAlignedSample(kAlignBoxRightX, 268, kAlignBoxW, kAlignBoxH,
    LongClipText, taCenter, SDLFColor(1, 0.58, 0.82, 1));

  // 4) Label components (text drawn after Draw by the engine).
  DrawSectionTitle(24, 310,
    '4) cCHXSDL3Label components (Font + TextAlign)');
  DrawLabelBox(kLabelLeftX, kLabelTopY, kLabelW, kLabelH);
  DrawLabelBox(kLabelLeftX, kLabelBottomY, kLabelW, kLabelH);
  DrawLabelBox(kLabelRightX, kLabelTopY, kLabelW, kLabelH);
  DrawLabelBox(kLabelRightX, kLabelBottomY, kLabelW, kLabelH);

  // Footer.
  FGray.Color := SDLFColor(0.62, 0.68, 0.80, 1);
  FGray.RenderDynStr(24, 500,
    'PrintScreen: screenshot   F11: FPS   ESC / Q: quit');

  // Gray labels use FGray; keep it white for the component pass.
  FGray.Color := SDLFColor(1, 1, 1, 1);
end;

procedure cFontBitmapVisualEng.HandleEvent(const aEvent: TSDL_Event;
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
  App: cFontBitmapVisualEng;
  ProgName, ExeDir: String;
begin
  ProgName := ExtractFileName(ParamStr(0));
  ExeDir := ExtractFilePath(ParamStr(0));
  ChDir(ExeDir);

  SDL_SetAppMetadata(PAnsiChar(ProgName), kProgVersion,
    PAnsiChar('com.chixpy.' + ProgName));
  SDL_SetAppMetadataProperty(SDL_PROP_APP_METADATA_CREATOR_STRING, 'Chixpy');
  SDL_SetAppMetadataProperty(SDL_PROP_APP_METADATA_COPYRIGHT_STRING,
    '(C) 2026 Chixpy');
  SDL_SetAppMetadataProperty(SDL_PROP_APP_METADATA_URL_STRING,
    'https://github.com/Chixpy');
  SDL_SetAppMetadataProperty(SDL_PROP_APP_METADATA_TYPE_STRING, 'application');

  App := cFontBitmapVisualEng.Create(True, ProgName, kRenderW, kRenderH,
    kWinScale, kFullScreen, kRDriver);
  try
    App.MaskFontFile := ExpandFileName(ExeDir + 'Fonts' + PathDelim +
      'font8x8.bmp');
    App.ColorFontFile := ExpandFileName(ExeDir + 'Fonts' + PathDelim +
      'font8x8_color.bmp');
    App.Run;
  finally
    FreeAndNil(App);
  end;
end.
