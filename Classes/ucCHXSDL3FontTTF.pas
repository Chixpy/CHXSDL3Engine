unit ucCHXSDL3FontTTF;
{< Unit of cCHXSDL3FontTTF class (TrueType/OpenType fonts via SDL3_ttf).

  This unit requires SDL3_ttf at compile/link time and runtime when used.
  Other CHXSDL3Engine fonts do not depend on it.

  (C) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

interface

uses
  Classes, SysUtils, CTypes,
  SDL3, SDL3_ttf,
  uCHXSDL3TypeHelpers,
  ucaCHXSDL3Font,
  ucCHXSDL3Renderer;

type
  { cCHXSDL3FontTTF }

  cCHXSDL3FontTTF = class(caCHXSDL3Font)
  private
    FFont: PTTF_Font;
    FFontFile: string;
    FPointSize: CFloat;
    FTTFInitialized: Boolean;
  protected
    function GetLineHeight: Integer; override;
    function GetIsLoaded: Boolean;
  public
    property Font: PTTF_Font read FFont;
    {< Underlying SDL3_ttf font handle, or nil when not loaded. }
    property FontFile: string read FFontFile;
    {< Font file path passed to the constructor. }
    property PointSize: CFloat read FPointSize;
    {< Requested point size passed to the constructor. }
    property IsLoaded: Boolean read GetIsLoaded;
    {< True when the SDL3_ttf font handle is open. }

    constructor Create(const ARenderer: cCHXSDL3Renderer;
      const AColor: TSDL_FColor; const AFontFile: string;
      const APointSize: CFloat); reintroduce; virtual;
    {< Load a TTF/OTF font at APointSize. Failures are logged and leave an
        unusable but safe object (IsLoaded = False). }
    destructor Destroy; override;
    {< Free the font handle and release this instance's SDL3_ttf reference. }

    function MeasureText(const Text: string): Integer; override;
    {< Measure single-line UTF-8 text width using TTF_GetStringSize. }
    function RenderDynStr(X, Y: CFloat; const Text: string): Integer; override;
    {< Render single-line UTF-8 text at (X, Y) with the current Color. }
    function RenderDynStrClipped(X, Y: CFloat; const Text: string;
      ClipWidth: Integer; Align: TCHXSDL3TextAlign): Integer; override;
    {< Render single-line UTF-8 text aligned and clipped to
        [X, X + ClipWidth), restoring any previous renderer clip. }
  end;

implementation

{ cCHXSDL3FontTTF }

function cCHXSDL3FontTTF.GetLineHeight: Integer;
begin
  if FFont = nil then
    Result := 0
  else
    Result := TTF_GetFontLineSkip(FFont);
end;

function cCHXSDL3FontTTF.GetIsLoaded: Boolean;
begin
  Result := FFont <> nil;
end;

constructor cCHXSDL3FontTTF.Create(const ARenderer: cCHXSDL3Renderer;
  const AColor: TSDL_FColor; const AFontFile: string;
  const APointSize: CFloat);
begin
  inherited Create(ARenderer, AColor);
  FFont := nil;
  FFontFile := AFontFile;
  FPointSize := APointSize;
  FTTFInitialized := False;
  if (ARenderer = nil) or (AFontFile = '') then Exit;

  if not TTF_Init then
  begin
    SDL_LogWarn(SDL_LOG_CATEGORY_APPLICATION,
      'FontTTF: TTF_Init failed: %s', [SDL_GetError]);
    Exit;
  end;
  FTTFInitialized := True;

  FFont := TTF_OpenFont(PAnsiChar(AnsiString(AFontFile)), APointSize);
  if FFont = nil then
  begin
    SDL_LogWarn(SDL_LOG_CATEGORY_APPLICATION,
      'FontTTF: cannot open "%s": %s',
      [PAnsiChar(AnsiString(AFontFile)), SDL_GetError]);
    TTF_Quit;
    FTTFInitialized := False;
  end;
end;

destructor cCHXSDL3FontTTF.Destroy;
begin
  if FFont <> nil then
  begin
    TTF_CloseFont(FFont);
    FFont := nil;
  end;
  if FTTFInitialized then
  begin
    TTF_Quit;
    FTTFInitialized := False;
  end;
  inherited Destroy;
end;

function cCHXSDL3FontTTF.MeasureText(const Text: string): Integer;
var
  TextUtf8: AnsiString;
  W, H: cint;
begin
  Result := 0;
  if (FFont = nil) or (Text = '') then Exit;

  TextUtf8 := AnsiString(Text);
  if TTF_GetStringSize(FFont, PAnsiChar(TextUtf8), Length(TextUtf8),
    @W, @H) then
    Result := W
  else
    SDL_LogWarn(SDL_LOG_CATEGORY_APPLICATION,
      'FontTTF: cannot measure text: %s', [SDL_GetError]);
end;

function cCHXSDL3FontTTF.RenderDynStr(X, Y: CFloat;
  const Text: string): Integer;
begin
  Result := RenderDynStrClipped(X, Y, Text, High(Integer), taLeft);
end;

function cCHXSDL3FontTTF.RenderDynStrClipped(X, Y: CFloat;
  const Text: string; ClipWidth: Integer; Align: TCHXSDL3TextAlign): Integer;
var
  TextW, SurfW, SurfH: Integer;
  DrawX: CFloat;
  TextUtf8: AnsiString;
  SDLColor: TSDL_Color;
  Surf: PSDL_Surface;
  Tex: PSDL_Texture;
  DstRect: TSDL_FRect;
  OldClipRect: TSDL_Rect;
  OldClipEnabled: Boolean;
begin
  Result := 0;
  if (FRender = nil) or (FFont = nil) or (Text = '') or (ClipWidth <= 0) then
    Exit;

  TextW := MeasureText(Text);
  if TextW <= 0 then Exit;

  DrawX := AlignedTextX(X, TextW, ClipWidth, Align);
  if not BeginClipBox(X, ClipWidth, OldClipRect, OldClipEnabled) then
  begin
    Result := TextW;
    Exit;
  end;

  Surf := nil;
  Tex := nil;
  try
    SDLColor := GetSDLColor;
    TextUtf8 := AnsiString(Text);
    Surf := TTF_RenderText_Blended(FFont, PAnsiChar(TextUtf8),
      Length(TextUtf8), SDLColor);
    if Surf = nil then
    begin
      SDL_LogWarn(SDL_LOG_CATEGORY_APPLICATION,
        'FontTTF: cannot render text: %s', [SDL_GetError]);
      Exit;
    end;
    SurfW := Surf^.w;
    SurfH := Surf^.h;

    Tex := SDL_CreateTextureFromSurface(FRender.SDLRenderer, Surf);
    if Tex = nil then
    begin
      SDL_LogWarn(SDL_LOG_CATEGORY_APPLICATION,
        'FontTTF: cannot create text texture: %s', [SDL_GetError]);
      Exit;
    end;
    SDL_SetTextureBlendMode(Tex, SDL_BLENDMODE_BLEND);
    DstRect := SDLFRect(DrawX, Y, SurfW, SurfH);
    if not FRender.RenderTexture(Tex, nil, @DstRect) then
    begin
      SDL_LogWarn(SDL_LOG_CATEGORY_APPLICATION,
        'FontTTF: cannot draw text texture: %s', [SDL_GetError]);
      Exit;
    end;
    Result := TextW;
  finally
    if Tex <> nil then
      SDL_DestroyTexture(Tex);
    if Surf <> nil then
      SDL_DestroySurface(Surf);
    EndClipBox(OldClipRect, OldClipEnabled);
  end;
end;

end.
