program TestFontDebugVisual;
{<
  Visual test for cCHXSDL3FontDebug and cCHXSDL3Label.

  Shows RGBA colors, alpha, measurement, ASCII/UTF-8 behavior,
  alignment/clipping and labels using the fixed 8x8 debug font.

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
  ucaCHXSDL3Font, ucCHXSDL3FontDebug, ucCHXSDL3Label;

const
  kRenderW = 800;
  kRenderH = 540;
  kWinScale = 1;
  kFullScreen = False;
  kRDriver = '';
  kProgVersion = '1.0';

  kAlignBoxX = 420;
  kAlignBoxW = 356;
  kAlignBoxH = 24;

  kLabelLeftX = 24;
  kLabelRightX = 420;
  kLabelW = 356;
  kLabelH = 24;
  kLabelTopY = 276;
  kLabelBottomY = 310;

type
  { cFontDebugVisualEng }

  cFontDebugVisualEng = class(cCHXSDL3Engine)
  private
    FFont: cCHXSDL3FontDebug;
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
  end;

{ cFontDebugVisualEng }

procedure cFontDebugVisualEng.Setup;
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

  FFont := cCHXSDL3FontDebug.Create(Render, SDLFColor(0.88, 0.90, 0.95, 1));

  aLabel := cCHXSDL3Label.Create('DebugLeftLabel', kLabelLeftX,
    kLabelTopY, kLabelW, kLabelH, FFont, 'Label left aligned');
  aLabel.TextAlign := taLeft;
  AddComponent(aLabel);

  aLabel := cCHXSDL3Label.Create('DebugCenterLabel', kLabelLeftX,
    kLabelBottomY, kLabelW, kLabelH, FFont, 'Label centered');
  aLabel.TextAlign := taCenter;
  AddComponent(aLabel);

  aLabel := cCHXSDL3Label.Create('DebugRightLabel', kLabelRightX,
    kLabelTopY, kLabelW, kLabelH, FFont, 'Label right aligned');
  aLabel.TextAlign := taRight;
  AddComponent(aLabel);

  aLabel := cCHXSDL3Label.Create('DebugClippedLabel', kLabelRightX,
    kLabelBottomY, kLabelW, kLabelH, FFont,
    'Long centered debug label is cropped at box edges');
  aLabel.TextAlign := taCenter;
  AddComponent(aLabel);
end;

procedure cFontDebugVisualEng.Finish;
begin
  FreeAndNil(FFont);
end;

procedure cFontDebugVisualEng.Compute(var ExitProg: Boolean);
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

procedure cFontDebugVisualEng.FillBox(const X, Y, W, H: CFloat);
begin
  Render.SetDrawColor(0.13, 0.16, 0.23, 1);
  Render.RectFilled(X, Y, W, H);
end;

procedure cFontDebugVisualEng.DrawBoxBorder(const X, Y, W, H: CFloat);
begin
  Render.SetDrawColor(0.48, 0.55, 0.70, 1);
  Render.RectBorder(X, Y, W, H);
end;

procedure cFontDebugVisualEng.DrawSectionTitle(const X, Y: CFloat;
  const Text: String);
begin
  FFont.Color := SDLFColor(1, 0.82, 0.32, 1);
  FFont.RenderDynStr(X, Y, Text);
end;

procedure cFontDebugVisualEng.DrawAlignedSample(const X, Y, W, H: CFloat;
  const Text: String; const Align: TCHXSDL3TextAlign;
  const Color: TSDL_FColor);
var
  TY: CFloat;
begin
  FillBox(X, Y, W, H);
  FFont.Color := Color;
  TY := Y + (H - FFont.LineHeight) / 2;
  if TY < Y then TY := Y;
  FFont.RenderDynStrClipped(X, TY, Text, Trunc(W), Align);
  DrawBoxBorder(X, Y, W, H);
end;

procedure cFontDebugVisualEng.DrawLabelBox(const X, Y, W, H: CFloat);
begin
  FillBox(X, Y, W, H);
  DrawBoxBorder(X, Y, W, H);
end;

procedure cFontDebugVisualEng.Draw;
const
  LongClipText = 'Long centered debug text is cropped visually, not shifted';
var
  CX: CFloat;
begin
  Render.Clear(0.055, 0.065, 0.095, 1);

  // Header
  FFont.Color := SDLFColor(1, 0.92, 0.70, 1);
  FFont.RenderDynStr(24, 14,
    'CHXSDL3Engine - cCHXSDL3FontDebug (fixed 8x8 glyphs)');
  FFont.Color := SDLFColor(0.72, 0.78, 0.90, 1);
  FFont.RenderDynStr(24, 30, Format(
    'LineHeight=%d  MeasureText: A=%d  AB=%d  Aé=%d  empty=%d',
    [FFont.LineHeight, FFont.MeasureText('A'),
    FFont.MeasureText('AB'), FFont.MeasureText('Aé'),
    FFont.MeasureText('')]));
  Render.SetDrawColor(0.22, 0.27, 0.38, 1);
  Render.RectFilled(24, 46, kRenderW - 48, 1);

  // 1) RGBA colors and alpha
  DrawSectionTitle(24, 60, '1) RGBA colors / alpha');
  CX := 24;
  FFont.Color := SDLFColor(1, 0.35, 0.35, 1);
  CX := CX + FFont.RenderDynStr(CX, 80, 'Red') + 16;
  FFont.Color := SDLFColor(0.35, 1, 0.45, 1);
  CX := CX + FFont.RenderDynStr(CX, 80, 'Green') + 16;
  FFont.Color := SDLFColor(0.40, 0.65, 1, 1);
  CX := CX + FFont.RenderDynStr(CX, 80, 'Blue') + 16;
  FFont.Color := SDLFColor(1, 0.85, 0.25, 1);
  FFont.RenderDynStr(CX, 80, 'Yellow');

  Render.SetDrawColor(0.22, 0.30, 0.45, 1);
  Render.RectFilled(24, 104, 356, 26);
  Render.SetDrawColor(0.60, 0.28, 0.34, 1);
  Render.RectFilled(24, 104, 178, 26);
  Render.SetDrawColor(0.24, 0.52, 0.38, 1);
  Render.RectFilled(202, 104, 178, 26);
  FFont.Color := SDLFColor(1, 1, 1, 0.55);
  FFont.RenderDynStr(32, 113, '55% alpha over striped background');

  // 2) UTF-8, measurement and fallback behavior
  DrawSectionTitle(24, 152, '2) UTF-8 / measurement / fallback');
  FFont.Color := SDLFColor(0.90, 0.92, 0.97, 1);
  FFont.RenderDynStr(24, 172, 'ASCII: The quick brown fox 0123456789');
  FFont.Color := SDLFColor(0.68, 0.88, 0.78, 1);
  FFont.RenderDynStr(24, 188, 'UTF-8: áéíóú ñ ü ¿¡ • € Ω Привет');
  FFont.Color := SDLFColor(0.72, 0.78, 0.90, 1);
  FFont.RenderDynStr(24, 204, 'ASCII only; non-ASCII depends on SDL glyphs.');

  // 3) Alignment and clipping
  DrawSectionTitle(kAlignBoxX, 60, '3) Alignment & clipping');
  DrawAlignedSample(kAlignBoxX, 80, kAlignBoxW, kAlignBoxH,
    'Left aligned', taLeft, SDLFColor(0.92, 0.94, 0.98, 1));
  DrawAlignedSample(kAlignBoxX, 112, kAlignBoxW, kAlignBoxH,
    'Centered text', taCenter, SDLFColor(0.92, 0.94, 0.98, 1));
  DrawAlignedSample(kAlignBoxX, 144, kAlignBoxW, kAlignBoxH,
    'Right aligned', taRight, SDLFColor(0.92, 0.94, 0.98, 1));
  DrawAlignedSample(kAlignBoxX, 176, kAlignBoxW, kAlignBoxH,
    LongClipText, taCenter, SDLFColor(1, 0.58, 0.82, 1));

  // 4) Label components (text drawn after Draw by the engine).
  DrawSectionTitle(24, 236,
    '4) cCHXSDL3Label components (Font + TextAlign)');
  DrawLabelBox(kLabelLeftX, kLabelTopY, kLabelW, kLabelH);
  DrawLabelBox(kLabelLeftX, kLabelBottomY, kLabelW, kLabelH);
  DrawLabelBox(kLabelRightX, kLabelTopY, kLabelW, kLabelH);
  DrawLabelBox(kLabelRightX, kLabelBottomY, kLabelW, kLabelH);

  // Full measured width is returned even when clipped.
  FFont.Color := SDLFColor(0.72, 0.78, 0.90, 1);
  FFont.RenderDynStr(24, 356, Format(
    'Clipped render returns full width: %d px (box width %d)',
    [FFont.MeasureText(LongClipText), kAlignBoxW]));

  // Footer.
  FFont.Color := SDLFColor(0.62, 0.68, 0.80, 1);
  FFont.RenderDynStr(24, 500,
    'PrintScreen: screenshot   F11: FPS   ESC / Q: quit');

  // Labels use FFont; keep it white for the component pass.
  FFont.Color := SDLFColor(1, 1, 1, 1);
end;

procedure cFontDebugVisualEng.HandleEvent(const aEvent: TSDL_Event;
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
  App: cFontDebugVisualEng;
  ProgName: String;
begin
  ProgName := ExtractFileName(ParamStr(0));
  ChDir(ExtractFilePath(ParamStr(0)));

  SDL_SetAppMetadata(PAnsiChar(ProgName), kProgVersion,
    PAnsiChar('com.chixpy.' + ProgName));
  SDL_SetAppMetadataProperty(SDL_PROP_APP_METADATA_CREATOR_STRING, 'Chixpy');
  SDL_SetAppMetadataProperty(SDL_PROP_APP_METADATA_COPYRIGHT_STRING,
    '(C) 2026 Chixpy');
  SDL_SetAppMetadataProperty(SDL_PROP_APP_METADATA_URL_STRING,
    'https://github.com/Chixpy');
  SDL_SetAppMetadataProperty(SDL_PROP_APP_METADATA_TYPE_STRING, 'application');

  App := cFontDebugVisualEng.Create(True, ProgName, kRenderW, kRenderH,
    kWinScale, kFullScreen, kRDriver);
  try
    App.Run;
  finally
    FreeAndNil(App);
  end;
end.
