program TestTextureVisual;
{<
  Visual test for cCHXSDL3Texture.

  Shows stretch modes and alignment, color/alpha modulation, rotation and
  flipping with DrawEx, tiling and partial drawing, and the offline
  preparation transformations (flip, rotate, scale, crop).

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
  ucCHXSDL3Surface, ucCHXSDL3Texture;

const
  kRenderW = 800;
  kRenderH = 540;
  kWinScale = 1;
  kFullScreen = False;
  kRDriver = '';
  kProgVersion = '1.0';

type
  { cTextureVisualEng }

  cTextureVisualEng = class(cCHXSDL3Engine)
  private
    FIcon: cCHXSDL3Texture;
    FGradient: cCHXSDL3Texture;
    FStripes: cCHXSDL3Texture;
    FTransforms: array[0..7] of cCHXSDL3Texture;
    FSnapshotMode: Boolean;
    FSnapshotRequested: Boolean;
  protected
    procedure Setup; override;
    procedure Finish; override;
    procedure Compute(var ExitProg: Boolean); override;
    procedure Draw; override;
    procedure HandleEvent(const aEvent: TSDL_Event; var Handled: Boolean;
      var ExitProg: Boolean); override;

    function BuildIconTexture: cCHXSDL3Texture;
    function BuildGradientTexture: cCHXSDL3Texture;
    function BuildStripesTexture: cCHXSDL3Texture;
    function CloneIconTexture: cCHXSDL3Texture;

    procedure FillBox(const X, Y, W, H: CFloat);
    procedure DrawBoxBorder(const X, Y, W, H: CFloat);
    procedure DrawSectionTitle(const X, Y: CFloat; const Text: String);
    procedure DrawCaption(const X, Y: CFloat; const Text: String);
  public
  end;

{ cTextureVisualEng }

function cTextureVisualEng.BuildIconTexture: cCHXSDL3Texture;
var
  Surf: cCHXSDL3Surface;
  X, Y: Integer;
  R, G, B, A: Byte;
  InF: Boolean;
begin
  Surf := cCHXSDL3Surface.Create(48, 48);
  try
    for Y := 0 to 47 do
      for X := 0 to 47 do
      begin
        R := 230;
        G := 70;
        B := 70;
        A := 255;
        if (X < 4) or (Y < 4) or (X > 43) or (Y > 43) then
          A := 0
        else
        begin
          if X >= 24 then
          begin
            R := 70;
            G := 200;
            B := 110;
          end;
          if Y >= 24 then
          begin
            R := 70;
            G := 120;
            B := 230;
          end;
          if (X >= 24) and (Y >= 24) then
          begin
            R := 240;
            G := 200;
            B := 70;
          end;
          // Asymmetric white "F" to make flips and rotations obvious.
          InF := ((X >= 12) and (X <= 17) and (Y >= 10) and (Y <= 37)) or
            ((X >= 12) and (X <= 34) and (Y >= 10) and (Y <= 15)) or
            ((X >= 12) and (X <= 28) and (Y >= 22) and (Y <= 27));
          if InF then
          begin
            R := 245;
            G := 245;
            B := 245;
          end;
        end;
        Surf.WritePixel(X, Y, R, G, B, A);
      end;
    Result := cCHXSDL3Texture.CreateFromSurface(Render, Surf);
  finally
    Surf.Free;
  end;
end;

function cTextureVisualEng.BuildGradientTexture: cCHXSDL3Texture;
var
  Surf: cCHXSDL3Surface;
  X, Y: Integer;
  R, G, B, A: Byte;
begin
  Surf := cCHXSDL3Surface.Create(64, 64);
  try
    for Y := 0 to 63 do
      for X := 0 to 63 do
      begin
        R := Round(30 + X * 200 / 63);
        G := Round(40 + Y * 170 / 63);
        B := Round(220 - X * 120 / 63);
        A := Round(80 + (X + Y) * 175 / 126);
        Surf.WritePixel(X, Y, R, G, B, A);
      end;
    Result := cCHXSDL3Texture.CreateFromSurface(Render, Surf);
  finally
    Surf.Free;
  end;
end;

function cTextureVisualEng.BuildStripesTexture: cCHXSDL3Texture;
var
  Surf: cCHXSDL3Surface;
  X, Y, Band: Integer;
begin
  Surf := cCHXSDL3Surface.Create(32, 32);
  try
    for Y := 0 to 31 do
      for X := 0 to 31 do
      begin
        Band := ((X + Y) div 8) mod 3;
        case Band of
          0: Surf.WritePixel(X, Y, 35, 105, 175, 255);
          1: Surf.WritePixel(X, Y, 70, 180, 210, 255);
        else
          Surf.WritePixel(X, Y, 245, 210, 90, 255);
        end;
      end;
    Result := cCHXSDL3Texture.CreateFromSurface(Render, Surf);
  finally
    Surf.Free;
  end;
end;

function cTextureVisualEng.CloneIconTexture: cCHXSDL3Texture;
var
  Surf: cCHXSDL3Surface;
  X, Y, R, G, B, A: Byte;
  Src: cCHXSDL3Surface;
begin
  Src := FIcon.ReadSurface;
  try
    Surf := cCHXSDL3Surface.Create(Src.Width, Src.Height);
    try
      for Y := 0 to Src.Height - 1 do
        for X := 0 to Src.Width - 1 do
        begin
          Src.ReadPixel(X, Y, R, G, B, A);
          Surf.WritePixel(X, Y, R, G, B, A);
        end;
      Result := cCHXSDL3Texture.CreateFromSurface(Render, Surf,
        haCenter, vaMiddle);
    finally
      Surf.Free;
    end;
  finally
    Src.Free;
  end;
end;

procedure cTextureVisualEng.Setup;
var
  i: Integer;
begin
  ShowFrameRate := False;
  FSnapshotMode := False;
  FSnapshotRequested := False;
  for i := 1 to ParamCount do
    if LowerCase(ParamStr(i)) = '--snapshot' then
      FSnapshotMode := True;

  FIcon := BuildIconTexture;
  FGradient := BuildGradientTexture;
  FStripes := BuildStripesTexture;

  FTransforms[0] := CloneIconTexture;
  FTransforms[0].FlipH;
  FTransforms[1] := CloneIconTexture;
  FTransforms[1].FlipV;
  FTransforms[2] := CloneIconTexture;
  FTransforms[2].Rotate90;
  FTransforms[3] := CloneIconTexture;
  FTransforms[3].Rotate180;
  FTransforms[4] := CloneIconTexture;
  FTransforms[4].Rotate270;
  FTransforms[5] := CloneIconTexture;
  FTransforms[5].Rotate(30, True);
  FTransforms[6] := CloneIconTexture;
  FTransforms[6].SetScaleMode(SDL_SCALEMODE_LINEAR);
  FTransforms[6].Scale(1.5);
  FTransforms[7] := CloneIconTexture;
  FTransforms[7].Crop(0);
end;

procedure cTextureVisualEng.Finish;
var
  i: Integer;
begin
  for i := 0 to High(FTransforms) do
    FreeAndNil(FTransforms[i]);
  FreeAndNil(FStripes);
  FreeAndNil(FGradient);
  FreeAndNil(FIcon);
end;

procedure cTextureVisualEng.Compute(var ExitProg: Boolean);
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

procedure cTextureVisualEng.FillBox(const X, Y, W, H: CFloat);
begin
  Render.SetDrawColor(0.13, 0.16, 0.23, 1);
  Render.RectFilled(X, Y, W, H);
end;

procedure cTextureVisualEng.DrawBoxBorder(const X, Y, W, H: CFloat);
begin
  Render.SetDrawColor(0.48, 0.55, 0.70, 1);
  Render.RectBorder(X, Y, W, H);
end;

procedure cTextureVisualEng.DrawSectionTitle(const X, Y: CFloat;
  const Text: String);
begin
  FontDebug.Color := SDLFColor(1, 0.82, 0.32, 1);
  FontDebug.RenderDynStr(X, Y, Text);
end;

procedure cTextureVisualEng.DrawCaption(const X, Y: CFloat;
  const Text: String);
begin
  FontDebug.Color := SDLFColor(0.78, 0.83, 0.92, 1);
  FontDebug.RenderDynStr(X, Y, Text);
end;

procedure cTextureVisualEng.Draw;
var
  i: Integer;
  BX, BY: CFloat;
  CellX: CFloat;
  SrcRect: TSDL_FRect;
begin
  Render.Clear(0.055, 0.065, 0.095, 1);

  if (FIcon = nil) or not FIcon.IsLoaded or (FGradient = nil) or
    not FGradient.IsLoaded or (FStripes = nil) or not FStripes.IsLoaded
  then
  begin
    FontDebug.Color := SDLFColor(1, 0.4, 0.4, 1);
    FontDebug.RenderDynStr(24, 24, 'Texture setup failed.');
    Exit;
  end;

  // Header.
  FontDebug.Color := SDLFColor(1, 0.92, 0.70, 1);
  FontDebug.RenderDynStr(24, 10, 'CHXSDL3Engine - cCHXSDL3Texture');
  FontDebug.Color := SDLFColor(0.72, 0.78, 0.90, 1);
  FontDebug.RenderDynStr(24, 26,
    'Draw, align, stretch modes, DrawEx, DrawTiled, DrawRect and offline transforms');
  Render.SetDrawColor(0.22, 0.27, 0.38, 1);
  Render.RectFilled(24, 42, kRenderW - 48, 1);

  // 1) Draw, alignment, stretch modes and color/alpha modulation.
  DrawSectionTitle(24, 52, '1) Draw box: stretch modes and state');
  BY := 70;
  for i := 0 to 4 do
  begin
    BX := 24 + i * 148;
    FillBox(BX, BY, 140, 86);
    DrawBoxBorder(BX, BY, 140, 86);
  end;

  FGradient.Draw(24, BY, 140, 86, tsmKeepRatio, haCenter, vaMiddle);
  FGradient.Draw(172, BY, 140, 86, tsmKeepRatioMax, haCenter,
    vaMiddle);
  FGradient.Draw(320, BY, 140, 86, tsmStretchBoth, haCenter, vaMiddle);
  FGradient.Draw(468, BY, 140, 86, tsmStretchWidthKR, haCenter, vaMiddle);
  FStripes.SetColorMod(255, 150, 150);
  FStripes.SetAlphaMod(160);
  FStripes.SetBlendMode(SDL_BLENDMODE_BLEND);
  FStripes.Draw(616, BY, 140, 86, tsmStretchBoth, haCenter, vaMiddle);
  FStripes.SetColorMod(255, 255, 255);
  FStripes.SetAlphaMod(255);

  DrawCaption(34, 164, 'KeepRatio');
  DrawCaption(194, 164, 'KeepRatioMax');
  DrawCaption(346, 164, 'StretchBoth');
  DrawCaption(482, 164, 'StretchWidthKR');
  DrawCaption(622, 164, 'ColorMod + Alpha');

  // 2) DrawEx: rotation and flipping.
  DrawSectionTitle(24, 190, '2) DrawEx: rotation and flip');
  BY := 208;
  for i := 0 to 5 do
  begin
    BX := 24 + i * 124;
    FillBox(BX, BY, 100, 88);
    DrawBoxBorder(BX, BY, 100, 88);
  end;
  FIcon.DrawEx(26, BY + 1, 96, 86, 0, True, SDL_FLIP_NONE,
    tsmKeepRatio, haCenter, vaMiddle);
  FIcon.DrawEx(150, BY + 1, 96, 86, 30, True, SDL_FLIP_NONE,
    tsmKeepRatio, haCenter, vaMiddle);
  FIcon.DrawEx(274, BY + 1, 96, 86, 90, True, SDL_FLIP_NONE,
    tsmKeepRatio, haCenter, vaMiddle);
  FIcon.DrawEx(398, BY + 1, 96, 86, -45, True, SDL_FLIP_NONE,
    tsmKeepRatio, haCenter, vaMiddle);
  FIcon.DrawEx(522, BY + 1, 96, 86, 0, True, SDL_FLIP_HORIZONTAL,
    tsmKeepRatio, haCenter, vaMiddle);
  FIcon.DrawEx(646, BY + 1, 96, 86, 0, True, SDL_FLIP_VERTICAL,
    tsmKeepRatio, haCenter, vaMiddle);

  DrawCaption(40, 302, '0 deg');
  DrawCaption(160, 302, '30 deg');
  DrawCaption(284, 302, '90 deg');
  DrawCaption(404, 302, '-45 deg');
  DrawCaption(532, 302, 'Flip H');
  DrawCaption(656, 302, 'Flip V');

  // 3) DrawTiled and DrawRect.
  DrawSectionTitle(24, 328, '3) DrawTiled and DrawRect');
  BY := 346;
  FillBox(24, BY, 220, 86);
  DrawBoxBorder(24, BY, 220, 86);
  FStripes.DrawTiled(30, BY + 6, 208, 74, 1);
  FillBox(264, BY, 220, 86);
  DrawBoxBorder(264, BY, 220, 86);
  FIcon.SetColorMod(180, 220, 255);
  FIcon.DrawTiled(282, BY + 8, 184, 70, 2);
  FIcon.SetColorMod(255, 255, 255);
  FillBox(504, BY, 240, 86);
  DrawBoxBorder(504, BY, 240, 86);
  SrcRect.x := 0;
  SrcRect.y := 0;
  SrcRect.w := 16;
  SrcRect.h := 16;
  FStripes.DrawRect(SrcRect, 516, BY + 8, 96, 70, tsmStretchBoth,
    haCenter, vaMiddle);
  SrcRect.w := 24;
  SrcRect.h := 48;
  FIcon.DrawRect(SrcRect, 636, BY + 8, 96, 70, tsmStretchBoth,
    haCenter, vaMiddle);

  DrawCaption(34, 438, 'DrawTiled scale 1');
  DrawCaption(274, 438, 'DrawTiled scale 2');
  DrawCaption(524, 438, 'DrawRect: stripes part / icon half');

  // 4) Offline transforms row.
  DrawSectionTitle(24, 458,
    '4) Offline prep: FlipH FlipV Rot90 Rot180 Rot270 Rot30+Crop Scale Crop');
  BY := 476;
  for i := 0 to High(FTransforms) do
  begin
    CellX := 24 + i * 52;
    FillBox(CellX, BY, 44, 42);
    DrawBoxBorder(CellX, BY, 44, 42);
    if FTransforms[i] <> nil then
      FTransforms[i].Draw(CellX, BY, 44, 42, tsmKeepRatio, haCenter,
        vaMiddle);
  end;

  DrawCaption(24, 524,
    'PrintScreen: screenshot   F11: FPS   ESC / Q: quit');
end;

procedure cTextureVisualEng.HandleEvent(const aEvent: TSDL_Event;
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
  App: cTextureVisualEng;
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

  App := cTextureVisualEng.Create(True, ProgName, kRenderW, kRenderH,
    kWinScale, kFullScreen, kRDriver);
  try
    App.Run;
  finally
    FreeAndNil(App);
  end;
end.
