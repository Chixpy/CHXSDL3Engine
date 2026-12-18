unit ucCHXSDL3Texture;
{< Unit of cCHXSDL3Texture class, a wrapper around SDL3 textures.

  `cCHXSDL3Texture` owns a `PSDL_Texture` (a render target texture by
  default) and frees it on destruction. Constructors and loaders do not raise
  exceptions: failures are logged with `SDL_LogWarn` and `SDL_GetError()`,
  leaving an unloaded but safe object (`IsLoaded = False`). Methods called on
  an unloaded object fail safely.

  The internal model follows the original `cCHXSDL2Texture` notes: textures
  are normally converted to `SDL_TEXTUREACCESS_TARGET` so the renderer can
  draw into them, and slow pixel access is done through `SDL_RenderReadPixels`
  and `SDL_UpdateTexture`. Wrapping an existing SDL texture without conversion
  is possible with `AConvertToTarget = False`; in that case methods that
  require a target fail safely when the wrapped texture is not a target.

  Drawing helpers extend `SDL_RenderTexture` with stretch modes, alignment,
  anchor offsets, rotation and flipping. `DrawTiled` exposes
  `SDL_RenderTextureTiled`.

  In-place transformations (`Flip`, `Rotate90`, `Rotate180`, `Rotate270`,
  `Rotate`, `Scale`, `Resize`, `Cut` and `Crop`) replace the internal texture.
  They are offline preparation operations, not meant to be called every frame:
  each one allocates a new target texture, renders the old one into it and
  destroys the old texture. They restore the renderer target and state, and
  leave the texture untouched if they fail.

  (C) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

interface

uses
  Classes, SysUtils, CTypes,
  SDL3,
  uCHXSDL3TypeHelpers,
  ucCHXSDL3Renderer, ucCHXSDL3Surface;

type
  TCHXSDL3StretchMode = (tsmStretchBoth, tsmKeepRatio, tsmKeepRatioMax,
    tsmStretchWidth, tsmStretchWidthKR, tsmStretchHeight,
    tsmStretchHeightKR);
  {< How a source rectangle is fitted into a destination box.

    - `tsmStretchBoth`: stretch to the destination box.
    - `tsmKeepRatio`: largest uniform scale that fits inside the box.
    - `tsmKeepRatioMax`: largest uniform scale that covers the box.
    - `tsmStretchWidth` / `tsmStretchHeight`: stretch one dimension and keep
      the other one at its source size.
    - `tsmStretchWidthKR` / `tsmStretchHeightKR`: stretch one dimension and
      scale the other one proportionally.
  }

  TCHXSDL3HAlign = (haLeft, haCenter, haRight);
  {< Horizontal alignment (anchor or placement inside a destination box). }

  TCHXSDL3VAlign = (vaTop, vaMiddle, vaBottom);
  {< Vertical alignment (anchor or placement inside a destination box). }

  TCHXSDL3RendererState = record
    { Internal renderer state saved around target switches. }
    Target: PSDL_Texture;
    DrawColor: TSDL_FColor;
    DrawBlendMode: TSDL_BlendMode;
    ClipRect: TSDL_Rect;
    ClipEnabled: Boolean;
    ScaleX, ScaleY: CFloat;
    Viewport: TSDL_Rect;
    ViewportSet: Boolean;
    LogicalW, LogicalH: CInt;
    LogicalMode: TSDL_RendererLogicalPresentation;
  end;

  { cCHXSDL3Texture }

  cCHXSDL3Texture = class(TObject)
  private
    FTexture: PSDL_Texture;
    FOwnsTexture: Boolean;
    FRender: cCHXSDL3Renderer;
    FSDLRenderer: PSDL_Renderer;
    FHAlign: TCHXSDL3HAlign;
    FVAlign: TCHXSDL3VAlign;
    FCustomOffset: Boolean;
    FOffset: TSDL_FPoint;
    FTargetStack: array of PSDL_Texture;

    function GetIsLoaded: Boolean;
    function GetIsTarget: Boolean;
    function GetWidth: CInt;
    function GetHeight: CInt;
    function GetFormat: TSDL_PixelFormat;
    function GetAccess: TSDL_TextureAccess;
    function GetTexRect: TSDL_FRect;
    function GetOffset: TSDL_FPoint;
    function GetScaleModeProp: TSDL_ScaleMode;
    procedure SetScaleModeProp(const AMode: TSDL_ScaleMode);
    procedure SetHAlign(const AValue: TCHXSDL3HAlign);
    procedure SetVAlign(const AValue: TCHXSDL3VAlign);
    function AnchorFor(const AWidth, AHeight: CFloat): TSDL_FPoint;

    procedure InitEmpty(const ARender: cCHXSDL3Renderer;
      const AHAlign: TCHXSDL3HAlign = haLeft;
      const AVAlign: TCHXSDL3VAlign = vaTop);
    function CreateTargetTexture(const AWidth, AHeight: CInt;
      const AFormat: TSDL_PixelFormat;
      out ATexture: PSDL_Texture): Boolean;
    function SaveRendererState(out AState: TCHXSDL3RendererState): Boolean;
    procedure RestoreRendererState(const AState: TCHXSDL3RendererState);
    function PushTextureTarget(const ATexture: PSDL_Texture;
      const AResetState: Boolean;
      out AState: TCHXSDL3RendererState): Boolean;
    procedure PopTextureTarget(const AState: TCHXSDL3RendererState);
    function CreateTargetFromTexture(const ASource: PSDL_Texture;
      const AFormat: TSDL_PixelFormat;
      out ANewTexture: PSDL_Texture): Boolean;
    function TransformToNewTexture(const ANewWidth, ANewHeight: CInt;
      const AFormat: TSDL_PixelFormat; const ASrcRect, ADstRect: TSDL_FRect;
      const AAngle: Double; const ACenter: TSDL_FPoint;
      const AUseCenter: Boolean; const AFlip: TSDL_FlipMode;
      out ANewTexture: PSDL_Texture): Boolean;
    function ReplaceTexture(const ANewTexture: PSDL_Texture): Boolean;
    function LoadFromSDLInternal(const ATexture: PSDL_Texture;
      const AOwnsTexture, AConvertToTarget: Boolean): Boolean;
    function LoadFromSurfaceInternal(const ASurface: PSDL_Surface;
      const AOwnsSurface: Boolean): Boolean;
    function LoadFromFileInternal(const AFileName: String): Boolean;
    function RotateFixed(const AAngle: Double): Boolean;

  public
    property Texture: PSDL_Texture read FTexture;
    {< Underlying SDL3 texture pointer, or nil when not loaded. }
    property SDLTexture: PSDL_Texture read FTexture;
    {< Alias of `Texture` for consistency with `cCHXSDL3Surface`. }
    property Renderer: cCHXSDL3Renderer read FRender;
    {< Renderer wrapper used by this texture, or nil. }
    property SDLRenderer: PSDL_Renderer read FSDLRenderer;
    {< Raw SDK renderer pointer, or nil. }
    property IsLoaded: Boolean read GetIsLoaded;
    {< True when an SDL3 texture is available. }
    property IsTarget: Boolean read GetIsTarget;
    {< True when the texture can be used as a renderer target. }
    property Width: CInt read GetWidth;
    {< Texture width in pixels, or 0 when not loaded. }
    property Height: CInt read GetHeight;
    {< Texture height in pixels, or 0 when not loaded. }
    property Format: TSDL_PixelFormat read GetFormat;
    {< Texture pixel format, or `SDL_PIXELFORMAT_UNKNOWN` when not loaded. }
    property Access: TSDL_TextureAccess read GetAccess;
    {< Texture access mode (`STATIC`, `STREAMING` or `TARGET`). }
    property TexRect: TSDL_FRect read GetTexRect;
    {< `(0, 0, Width, Height)` rectangle, or all zeros when not loaded. }
    property Offset: TSDL_FPoint read GetOffset;
    {< Anchor point inside the texture used by simple draw methods.

        It is derived from `HAlign`/`VAlign` (or set explicitly with
        `SetOffset`). }
    property HAlign: TCHXSDL3HAlign read FHAlign write SetHAlign;
    {< Horizontal anchor used by simple draw methods. }
    property VAlign: TCHXSDL3VAlign read FVAlign write SetVAlign;
    {< Vertical anchor used by simple draw methods. }
    property ScaleMode: TSDL_ScaleMode read GetScaleModeProp
      write SetScaleModeProp;
    {< Texture scale mode used when SDL scales it while rendering. }

    constructor Create(const ARender: cCHXSDL3Renderer); overload;
    {< Create an unloaded wrapper bound to a renderer.

      A nil renderer leaves an unloaded object and logs a warning. }
    constructor Create(const ARender: cCHXSDL3Renderer;
      const AWidth, AHeight: CInt;
      const AFormat: TSDL_PixelFormat = SDL_PIXELFORMAT_RGBA32;
      const AHAlign: TCHXSDL3HAlign = haLeft;
      const AVAlign: TCHXSDL3VAlign = vaTop); overload;
    {< Create an empty target texture with the given size and format.

      Non-positive dimensions are rejected; failures are logged and leave an
      unloaded object (`IsLoaded = False`). }
    constructor CreateFromSDL(const ARender: cCHXSDL3Renderer;
      const ATexture: PSDL_Texture; const AOwnsTexture: Boolean = True;
      const AConvertToTarget: Boolean = True;
      const AHAlign: TCHXSDL3HAlign = haLeft;
      const AVAlign: TCHXSDL3VAlign = vaTop);
    {< Create from an existing SDL3 texture.

      When `AConvertToTarget` is True (default) the texture is copied into a
      new internal `RGBA32` target texture, and the source is kept intact.
      When False, the source texture is wrapped directly; `IsTarget` reflects
      its actual access mode.

      When `AOwnsTexture` is True (default) the wrapper takes ownership of
      `ATexture` and destroys it, whether it was converted or wrapped and even
      if loading fails. When False, the caller keeps ownership and must keep
      the source alive while the wrapper uses it. }
    constructor CreateFromSurface(const ARender: cCHXSDL3Renderer;
      const ASurface: PSDL_Surface; const AOwnsSurface: Boolean = False;
      const AHAlign: TCHXSDL3HAlign = haLeft;
      const AVAlign: TCHXSDL3VAlign = vaTop); overload;
    {< Create from an SDL3 surface.

      The surface is only used during creation; it is not retained by the
      texture. When `AOwnsSurface` is True it is destroyed after creating the
      texture (or on failure). }
    constructor CreateFromSurface(const ARender: cCHXSDL3Renderer;
      const ASurface: cCHXSDL3Surface;
      const AHAlign: TCHXSDL3HAlign = haLeft;
      const AVAlign: TCHXSDL3VAlign = vaTop); overload;
    {< Create from a `cCHXSDL3Surface` wrapper without taking ownership. }
    constructor CreateFromFile(const ARender: cCHXSDL3Renderer;
      const AFileName: String;
      const AHAlign: TCHXSDL3HAlign = haLeft;
      const AVAlign: TCHXSDL3VAlign = vaTop);
    {< Load a BMP or PNG file with `SDL_LoadSurface` and create a target
        texture from it.

      Empty filenames leave an unloaded object without logging. Load errors
      are logged and also leave an unloaded object. }
    destructor Destroy; override;
    {< Release the texture, if owned, and destroy the object. }

    procedure Release;
    {< Release or detach the current texture and reset the wrapper state.

      An owned texture is destroyed; a non-owned one is just detached. If the
      texture is currently set as the renderer target, the previous target is
      restored (or nil) before releasing it. The renderer reference is kept so
      the object can be reloaded. }

    function LoadFromSDL(const ATexture: PSDL_Texture;
      const AOwnsTexture: Boolean = True;
      const AConvertToTarget: Boolean = True;
      const AHAlign: TCHXSDL3HAlign = haLeft;
      const AVAlign: TCHXSDL3VAlign = vaTop): Boolean;
    {< Replace the current texture with one created from an SDL texture. }
    function LoadFromSurface(const ASurface: PSDL_Surface;
      const AOwnsSurface: Boolean = False;
      const AHAlign: TCHXSDL3HAlign = haLeft;
      const AVAlign: TCHXSDL3VAlign = vaTop): Boolean; overload;
    {< Replace the current texture with one created from an SDL surface. }
    function LoadFromSurface(const ASurface: cCHXSDL3Surface;
      const AHAlign: TCHXSDL3HAlign = haLeft;
      const AVAlign: TCHXSDL3VAlign = vaTop): Boolean; overload;
    {< Replace the current texture from a surface wrapper (no ownership). }
    function LoadFromFile(const AFileName: String;
      const AHAlign: TCHXSDL3HAlign = haLeft;
      const AVAlign: TCHXSDL3VAlign = vaTop): Boolean;
    {< Replace the current texture with one loaded from a file. }

    procedure SetOffset(const X, Y: CFloat);
    {< Set a custom anchor point inside the texture for simple draw methods.

      It overrides the offset derived from `HAlign`/`VAlign` until one of
      those alignments is changed again. }
    procedure SetOffset(const APoint: TSDL_FPoint);
    {< Set a custom anchor point from a point record. }

  {
    Texture state
  }

    function SetColorMod(const R, G, B: Byte): Boolean; overload;
    function SetColorMod(const AColor: TSDL_Color): Boolean; overload;
    {< Set the color modulation applied when drawing. Alpha is ignored. }
    function SetColorModFloat(const R, G, B: CFloat): Boolean; overload;
    function SetColorModFloat(const AColor: TSDL_FColor): Boolean; overload;
    {< Set the float color modulation applied when drawing. Alpha is
        ignored. }
    function GetColorMod(out R, G, B: Byte): Boolean; overload;
    function GetColorMod(out AColor: TSDL_Color): Boolean; overload;
    {< Get the color modulation applied when drawing.

        The `TSDL_Color` overload sets `AColor.a` to 255. }
    function GetColorModFloat(out R, G, B: CFloat): Boolean; overload;
    function GetColorModFloat(out AColor: TSDL_FColor): Boolean; overload;
    {< Get the float color modulation applied when drawing.

        The `TSDL_FColor` overload sets `AColor.a` to 1.0. }

    function SetAlphaMod(const AAlpha: Byte): Boolean;
    {< Set the alpha modulation applied when drawing. }
    function SetAlphaModFloat(const AAlpha: CFloat): Boolean;
    {< Set the float alpha modulation applied when drawing. }
    function GetAlphaMod(out AAlpha: Byte): Boolean;
    {< Get the alpha modulation applied when drawing. }
    function GetAlphaModFloat(out AAlpha: CFloat): Boolean;
    {< Get the float alpha modulation applied when drawing. }

    function SetBlendMode(const AMode: TSDL_BlendMode): Boolean;
    {< Set the blend mode used when drawing the texture. }
    function GetBlendMode(out AMode: TSDL_BlendMode): Boolean;
    {< Get the blend mode used when drawing the texture. }

    function SetScaleMode(const AMode: TSDL_ScaleMode): Boolean;
    {< Set the scale mode used for filtered drawing. }
    function GetScaleMode(out AMode: TSDL_ScaleMode): Boolean;
    {< Get the scale mode used for filtered drawing. }

  {
    Render target
  }

    function SetAsRenderTarget: Boolean;
    {< Make this texture the renderer target, pushing the previous one.

      Only target textures are accepted. Returns False when not loaded, not a
      target, or when SDL rejects the change. }
    function RestoreRenderTarget: Boolean;
    {< Restore the target pushed by the matching `SetAsRenderTarget` call. }

    function Clear(const AColor: TSDL_FColor): Boolean;
    {< Clear the whole target texture with a float RGBA color.

      Requires a target texture. The renderer state is restored afterwards. }

  {
    TargetRect and drawing
  }

    function TargetRect(const ASrc, ADst: TSDL_FRect;
      const AStretchMode: TCHXSDL3StretchMode = tsmStretchBoth;
      const AHAlign: TCHXSDL3HAlign = haCenter;
      const AVAlign: TCHXSDL3VAlign = vaMiddle;
      const AOffsetVal: CFloat = 0): TSDL_FRect;
    {< Compute the final rectangle for a source rectangle fitted in `ADst`.

      This is a pure calculation and does not draw. Alignment places the
      resulting rectangle inside `ADst`; `AOffsetVal` is added to both
      coordinates. Non-positive (or below 1) sizes return an empty rectangle.
    }

    function Draw(const X, Y: CFloat): Boolean; overload;
    {< Draw the whole texture with its aligned anchor at `X, Y`. }
    function Draw(const X, Y, W, H: CFloat;
      const AStretchMode: TCHXSDL3StretchMode = tsmStretchBoth;
      const AHAlign: TCHXSDL3HAlign = haCenter;
      const AVAlign: TCHXSDL3VAlign = vaMiddle;
      const AOffsetVal: CFloat = 0): Boolean; overload;
    {< Draw the whole texture fitted inside the `X, Y, W, H` box. }

    function DrawRect(const ASrcRect: TSDL_FRect;
      const X, Y: CFloat): Boolean; overload;
    {< Draw a source part with its aligned anchor at `X, Y`. }
    function DrawRect(const ASrcRect: TSDL_FRect;
      const X, Y, W, H: CFloat;
      const AStretchMode: TCHXSDL3StretchMode = tsmStretchBoth;
      const AHAlign: TCHXSDL3HAlign = haCenter;
      const AVAlign: TCHXSDL3VAlign = vaMiddle;
      const AOffsetVal: CFloat = 0): Boolean; overload;
    {< Draw a source part fitted inside the `X, Y, W, H` box. }

    function DrawEx(const X, Y: CFloat; const AAngle: Double = 0;
      const ARotCenter: Boolean = True;
      const AFlip: TSDL_FlipMode = SDL_FLIP_NONE): Boolean; overload;
    {< Draw the whole texture rotated and/or flipped.

      `ARotCenter = True` rotates around the destination rectangle center.
      `ARotCenter = False` rotates around the aligned anchor mapped into the
      destination rectangle. }
    function DrawEx(const X, Y, W, H: CFloat; const AAngle: Double = 0;
      const ARotCenter: Boolean = True;
      const AFlip: TSDL_FlipMode = SDL_FLIP_NONE;
      const AStretchMode: TCHXSDL3StretchMode = tsmStretchBoth;
      const AHAlign: TCHXSDL3HAlign = haCenter;
      const AVAlign: TCHXSDL3VAlign = vaMiddle;
      const AOffsetVal: CFloat = 0): Boolean; overload;
    {< Draw the whole texture fitted in a box, rotated and/or flipped. }

    function DrawPartEx(const ASrcRect: TSDL_FRect;
      const X, Y: CFloat; const AAngle: Double = 0;
      const ARotCenter: Boolean = True;
      const AFlip: TSDL_FlipMode = SDL_FLIP_NONE): Boolean; overload;
    {< Draw a source part rotated and/or flipped. }
    function DrawPartEx(const ASrcRect: TSDL_FRect;
      const X, Y, W, H: CFloat; const AAngle: Double = 0;
      const ARotCenter: Boolean = True;
      const AFlip: TSDL_FlipMode = SDL_FLIP_NONE;
      const AStretchMode: TCHXSDL3StretchMode = tsmStretchBoth;
      const AHAlign: TCHXSDL3HAlign = haCenter;
      const AVAlign: TCHXSDL3VAlign = vaMiddle;
      const AOffsetVal: CFloat = 0): Boolean; overload;
    {< Draw a source part fitted in a box, rotated and/or flipped. }

    function DrawTiled(const X, Y, W, H: CFloat;
      const AScale: CFloat = 1): Boolean; overload;
    {< Tile the whole texture to fill the destination rectangle. }
    function DrawTiled(const ASrcRect: TSDL_FRect;
      const X, Y, W, H: CFloat;
      const AScale: CFloat = 1): Boolean; overload;
    {< Tile a source part to fill the destination rectangle. }

  {
    Slow pixel access
  }

    function ReadSurface: cCHXSDL3Surface;
    {< Read the whole target texture into a new surface wrapper.

      Requires a target texture. Returns an unloaded wrapper on failure. }
    function UpdateFromSurface(const ASurface: PSDL_Surface): Boolean;
      overload;
    {< Update the texture pixels from an SDL surface (slow path).

      The surface is converted to the texture format and scaled with nearest
      sampling when its size differs from the texture size. The surface is not
      modified or retained. }
    function UpdateFromSurface(const ASurface: cCHXSDL3Surface): Boolean;
      overload;
    {< Update the texture pixels from a surface wrapper (slow path). }
    function UpdatePixels(const APixels: Pointer;
      const APitch: CInt): Boolean;
    {< Update the whole texture from a contiguous pixel buffer in the texture
        format (slow path). `APitch` is the number of bytes per row. }

  {
    Offline in-place transformations (preparation, not per frame)
  }

    function Flip(const AFlip: TSDL_FlipMode): Boolean;
    {< Flip the texture in place (horizontal, vertical or both). }
    function FlipH: Boolean;
    {< Flip the texture horizontally in place. }
    function FlipV: Boolean;
    {< Flip the texture vertically in place. }

    function Rotate90: Boolean;
    {< Rotate the texture 90 degrees clockwise in place. }
    function Rotate180: Boolean;
    {< Rotate the texture 180 degrees in place. }
    function Rotate270: Boolean;
    {< Rotate the texture 270 degrees clockwise in place. }
    function Rotate(const AAngle: Double; const ADoCrop: Boolean = True;
      const AThreshold: Byte = 0): Boolean;
    {< Rotate the texture by an arbitrary angle in place.

      The result is rendered centered (not stretched) on a square canvas with
      the texture diagonal as side. When `ADoCrop` is True the texture is
      cropped before and after rotation with `AThreshold`. }

    function Scale(const AFactor: Double): Boolean; overload;
    {< Scale the texture uniformly in place. }
    function Scale(const AFactorX, AFactorY: Double): Boolean; overload;
    {< Scale the texture independently in each axis in place. }
    function Resize(const AWidth, AHeight: CInt): Boolean;
    {< Resize the texture in place, stretching its content. }

    function Cut(const X, Y, W, H: CInt): Boolean; overload;
    {< Keep only the given sub-rectangle in place. }
    function Cut(const ARect: TSDL_Rect): Boolean; overload;
    {< Keep only the given sub-rectangle in place.

      The rectangle must be inside the current texture. }
    function Crop(const AThreshold: Byte = 0): Boolean;
    {< Remove fully transparent borders in place.

      Pixels with alpha greater than `AThreshold` are considered visible. A
      completely transparent texture is left unchanged. }
  end;

implementation

const
  kDefaultFormat = SDL_PIXELFORMAT_RGBA32;

type
  TTextureVisualState = record
    BlendMode: TSDL_BlendMode;
    ColorR, ColorG, ColorB: CFloat;
    Alpha: CFloat;
    ScaleMode: TSDL_ScaleMode;
    Valid: Boolean;
  end;

function TextureWidthOf(const ATexture: PSDL_Texture): CInt;
var
  Props: TSDL_PropertiesID;
begin
  if ATexture = nil then
  begin
    Result := 0;
    Exit;
  end;
  Props := SDL_GetTextureProperties(ATexture);
  Result := CInt(SDL_GetNumberProperty(Props,
    SDL_PROP_TEXTURE_WIDTH_NUMBER, 0));
end;

function TextureHeightOf(const ATexture: PSDL_Texture): CInt;
var
  Props: TSDL_PropertiesID;
begin
  if ATexture = nil then
  begin
    Result := 0;
    Exit;
  end;
  Props := SDL_GetTextureProperties(ATexture);
  Result := CInt(SDL_GetNumberProperty(Props,
    SDL_PROP_TEXTURE_HEIGHT_NUMBER, 0));
end;

function TextureFormatOf(const ATexture: PSDL_Texture): TSDL_PixelFormat;
var
  Props: TSDL_PropertiesID;
begin
  if ATexture = nil then
  begin
    Result := SDL_PIXELFORMAT_UNKNOWN;
    Exit;
  end;
  Props := SDL_GetTextureProperties(ATexture);
  Result := TSDL_PixelFormat(SDL_GetNumberProperty(Props,
    SDL_PROP_TEXTURE_FORMAT_NUMBER, Ord(SDL_PIXELFORMAT_UNKNOWN)));
end;

function TextureAccessOf(const ATexture: PSDL_Texture): TSDL_TextureAccess;
var
  Props: TSDL_PropertiesID;
begin
  if ATexture = nil then
  begin
    Result := SDL_TEXTUREACCESS_STATIC;
    Exit;
  end;
  Props := SDL_GetTextureProperties(ATexture);
  Result := TSDL_TextureAccess(SDL_GetNumberProperty(Props,
    SDL_PROP_TEXTURE_ACCESS_NUMBER, Ord(SDL_TEXTUREACCESS_STATIC)));
end;

procedure GetTextureVisualState(const ATexture: PSDL_Texture;
  out AState: TTextureVisualState);
var
  R, G, B, A: CFloat;
begin
  AState.BlendMode := SDL_BLENDMODE_BLEND;
  AState.ColorR := 1;
  AState.ColorG := 1;
  AState.ColorB := 1;
  AState.Alpha := 1;
  AState.ScaleMode := SDL_SCALEMODE_LINEAR;
  AState.Valid := False;
  if ATexture = nil then Exit;

  SDL_GetTextureBlendMode(ATexture, @AState.BlendMode);
  if SDL_GetTextureColorModFloat(ATexture, @R, @G, @B) then
  begin
    AState.ColorR := R;
    AState.ColorG := G;
    AState.ColorB := B;
  end;
  SDL_GetTextureAlphaModFloat(ATexture, @A);
  AState.Alpha := A;
  SDL_GetTextureScaleMode(ATexture, @AState.ScaleMode);
  AState.Valid := True;
end;

procedure ApplyTextureVisualState(const ATexture: PSDL_Texture;
  const AState: TTextureVisualState);
begin
  if (ATexture = nil) or not AState.Valid then Exit;
  SDL_SetTextureBlendMode(ATexture, AState.BlendMode);
  SDL_SetTextureColorModFloat(ATexture, AState.ColorR, AState.ColorG,
    AState.ColorB);
  SDL_SetTextureAlphaModFloat(ATexture, AState.Alpha);
  SDL_SetTextureScaleMode(ATexture, AState.ScaleMode);
end;

procedure ResetTextureForCopy(const ATexture: PSDL_Texture);
begin
  if ATexture = nil then Exit;
  SDL_SetTextureBlendMode(ATexture, SDL_BLENDMODE_NONE);
  SDL_SetTextureColorModFloat(ATexture, 1, 1, 1);
  SDL_SetTextureAlphaModFloat(ATexture, 1);
end;

{ cCHXSDL3Texture }

function cCHXSDL3Texture.GetIsLoaded: Boolean;
begin
  Result := FTexture <> nil;
end;

function cCHXSDL3Texture.GetIsTarget: Boolean;
begin
  Result := (FTexture <> nil) and
    (TextureAccessOf(FTexture) = SDL_TEXTUREACCESS_TARGET);
end;

function cCHXSDL3Texture.GetWidth: CInt;
begin
  Result := TextureWidthOf(FTexture);
end;

function cCHXSDL3Texture.GetHeight: CInt;
begin
  Result := TextureHeightOf(FTexture);
end;

function cCHXSDL3Texture.GetFormat: TSDL_PixelFormat;
begin
  Result := TextureFormatOf(FTexture);
end;

function cCHXSDL3Texture.GetAccess: TSDL_TextureAccess;
begin
  Result := TextureAccessOf(FTexture);
end;

function cCHXSDL3Texture.GetTexRect: TSDL_FRect;
begin
  if FTexture = nil then
    Result.Init(0, 0, 0, 0)
  else
    Result.Init(0, 0, GetWidth, GetHeight);
end;

function cCHXSDL3Texture.AnchorFor(const AWidth,
  AHeight: CFloat): TSDL_FPoint;
var
  AX, AY: CFloat;
begin
  if FCustomOffset then
  begin
    Result.X := FOffset.X;
    Result.Y := FOffset.Y;
    Exit;
  end;

  case FHAlign of
    haLeft: AX := 0;
    haCenter: AX := AWidth / 2;
    haRight: AX := AWidth;
  else
    AX := 0;
  end;
  case FVAlign of
    vaTop: AY := 0;
    vaMiddle: AY := AHeight / 2;
    vaBottom: AY := AHeight;
  else
    AY := 0;
  end;
  Result.X := AX;
  Result.Y := AY;
end;

function cCHXSDL3Texture.GetOffset: TSDL_FPoint;
begin
  if FTexture = nil then
  begin
    if FCustomOffset then
      Result := FOffset
    else
      Result.Init(0, 0);
    Exit;
  end;
  Result := AnchorFor(GetWidth, GetHeight);
end;

function cCHXSDL3Texture.GetScaleModeProp: TSDL_ScaleMode;
var
  Mode: TSDL_ScaleMode;
begin
  if GetScaleMode(Mode) then
    Result := Mode
  else
    Result := SDL_SCALEMODE_LINEAR;
end;

procedure cCHXSDL3Texture.SetScaleModeProp(const AMode: TSDL_ScaleMode);
begin
  SetScaleMode(AMode);
end;

procedure cCHXSDL3Texture.SetHAlign(const AValue: TCHXSDL3HAlign);
begin
  FHAlign := AValue;
  FCustomOffset := False;
end;

procedure cCHXSDL3Texture.SetVAlign(const AValue: TCHXSDL3VAlign);
begin
  FVAlign := AValue;
  FCustomOffset := False;
end;

procedure cCHXSDL3Texture.InitEmpty(const ARender: cCHXSDL3Renderer;
  const AHAlign: TCHXSDL3HAlign; const AVAlign: TCHXSDL3VAlign);
begin
  FTexture := nil;
  FOwnsTexture := False;
  FRender := ARender;
  FSDLRenderer := nil;
  FHAlign := AHAlign;
  FVAlign := AVAlign;
  FCustomOffset := False;
  FOffset.Init(0, 0);
  SetLength(FTargetStack, 0);

  if ARender <> nil then
    FSDLRenderer := ARender.SDLRenderer
  else
    SDL_LogWarn(SDL_LOG_CATEGORY_APPLICATION,
      'CHXSDL3Texture: renderer is nil');
end;

function cCHXSDL3Texture.CreateTargetTexture(const AWidth, AHeight: CInt;
  const AFormat: TSDL_PixelFormat; out ATexture: PSDL_Texture): Boolean;
begin
  Result := False;
  ATexture := nil;
  if FSDLRenderer = nil then Exit;
  if (AWidth <= 0) or (AHeight <= 0) then
  begin
    SDL_LogWarn(SDL_LOG_CATEGORY_APPLICATION,
      'CHXSDL3Texture: invalid size %dx%d', [AWidth, AHeight]);
    Exit;
  end;
  if AFormat = SDL_PIXELFORMAT_UNKNOWN then
  begin
    SDL_LogWarn(SDL_LOG_CATEGORY_APPLICATION,
      'CHXSDL3Texture: invalid pixel format');
    Exit;
  end;
  ATexture := SDL_CreateTexture(FSDLRenderer, AFormat,
    SDL_TEXTUREACCESS_TARGET, AWidth, AHeight);
  if ATexture = nil then
  begin
    SDL_LogWarn(SDL_LOG_CATEGORY_APPLICATION,
      'CHXSDL3Texture: cannot create %dx%d target: %s',
      [AWidth, AHeight, SDL_GetError]);
    Exit;
  end;
  Result := True;
end;

function cCHXSDL3Texture.SaveRendererState(
  out AState: TCHXSDL3RendererState): Boolean;
begin
  Result := False;
  if FSDLRenderer = nil then Exit;

  AState.Target := SDL_GetRenderTarget(FSDLRenderer);
  AState.DrawColor.Init(0, 0, 0, 1);
  AState.DrawBlendMode := SDL_BLENDMODE_BLEND;
  AState.ClipRect.Init(0, 0, 0, 0);
  AState.ClipEnabled := False;
  AState.ScaleX := 1;
  AState.ScaleY := 1;
  AState.Viewport.Init(0, 0, 0, 0);
  AState.ViewportSet := False;
  AState.LogicalW := 0;
  AState.LogicalH := 0;
  AState.LogicalMode := SDL_LOGICAL_PRESENTATION_DISABLED;

  SDL_GetRenderDrawColorFloat(FSDLRenderer, @AState.DrawColor.r,
    @AState.DrawColor.g, @AState.DrawColor.b, @AState.DrawColor.a);
  SDL_GetRenderDrawBlendMode(FSDLRenderer, @AState.DrawBlendMode);
  AState.ClipEnabled := SDL_RenderClipEnabled(FSDLRenderer);
  SDL_GetRenderClipRect(FSDLRenderer, @AState.ClipRect);
  SDL_GetRenderScale(FSDLRenderer, @AState.ScaleX, @AState.ScaleY);
  AState.ViewportSet := SDL_RenderViewportSet(FSDLRenderer);
  SDL_GetRenderViewport(FSDLRenderer, @AState.Viewport);
  SDL_GetRenderLogicalPresentation(FSDLRenderer, @AState.LogicalW,
    @AState.LogicalH, @AState.LogicalMode);
  Result := True;
end;

procedure cCHXSDL3Texture.RestoreRendererState(
  const AState: TCHXSDL3RendererState);
begin
  if FSDLRenderer = nil then Exit;

  // Clip rect and viewport belong to each render target, so switch back
  // before restoring them. The rest of the state is renderer-wide.
  SDL_SetRenderTarget(FSDLRenderer, AState.Target);
  SDL_SetRenderDrawColorFloat(FSDLRenderer, AState.DrawColor.r,
    AState.DrawColor.g, AState.DrawColor.b, AState.DrawColor.a);
  SDL_SetRenderDrawBlendMode(FSDLRenderer, AState.DrawBlendMode);
  SDL_SetRenderScale(FSDLRenderer, AState.ScaleX, AState.ScaleY);
  SDL_SetRenderLogicalPresentation(FSDLRenderer, AState.LogicalW,
    AState.LogicalH, AState.LogicalMode);
  if AState.ViewportSet then
    SDL_SetRenderViewport(FSDLRenderer, @AState.Viewport)
  else
    SDL_SetRenderViewport(FSDLRenderer, nil);
  if AState.ClipEnabled then
    SDL_SetRenderClipRect(FSDLRenderer, @AState.ClipRect)
  else
    SDL_SetRenderClipRect(FSDLRenderer, nil);
end;

function cCHXSDL3Texture.PushTextureTarget(const ATexture: PSDL_Texture;
  const AResetState: Boolean;
  out AState: TCHXSDL3RendererState): Boolean;
begin
  Result := False;
  if (FSDLRenderer = nil) or (ATexture = nil) then Exit;

  if not SaveRendererState(AState) then Exit;
  if not SDL_SetRenderTarget(FSDLRenderer, ATexture) then
  begin
    RestoreRendererState(AState);
    Exit;
  end;

  if AResetState then
  begin
    SDL_SetRenderClipRect(FSDLRenderer, nil);
    SDL_SetRenderViewport(FSDLRenderer, nil);
    SDL_SetRenderScale(FSDLRenderer, 1, 1);
    SDL_SetRenderLogicalPresentation(FSDLRenderer, 0, 0,
      SDL_LOGICAL_PRESENTATION_DISABLED);
  end;
  Result := True;
end;

procedure cCHXSDL3Texture.PopTextureTarget(
  const AState: TCHXSDL3RendererState);
begin
  if FSDLRenderer = nil then Exit;
  RestoreRendererState(AState);
end;

function cCHXSDL3Texture.CreateTargetFromTexture(
  const ASource: PSDL_Texture; const AFormat: TSDL_PixelFormat;
  out ANewTexture: PSDL_Texture): Boolean;
var
  W, H: CInt;
  State: TCHXSDL3RendererState;
  VisualState: TTextureVisualState;
  ClearOK, RenderOK: Boolean;
begin
  Result := False;
  ANewTexture := nil;
  if (FSDLRenderer = nil) or (ASource = nil) then Exit;

  W := TextureWidthOf(ASource);
  H := TextureHeightOf(ASource);
  if (W <= 0) or (H <= 0) then
  begin
    SDL_LogWarn(SDL_LOG_CATEGORY_APPLICATION,
      'CHXSDL3Texture: source texture has invalid size %dx%d', [W, H]);
    Exit;
  end;

  if not CreateTargetTexture(W, H, AFormat, ANewTexture) then Exit;
  if not PushTextureTarget(ANewTexture, True, State) then
  begin
    SDL_DestroyTexture(ANewTexture);
    ANewTexture := nil;
    Exit;
  end;

  GetTextureVisualState(ASource, VisualState);
  SDL_SetRenderDrawColorFloat(FSDLRenderer, 0, 0, 0, 0);
  ClearOK := SDL_RenderClear(FSDLRenderer);
  ResetTextureForCopy(ASource);
  RenderOK := SDL_RenderTexture(FSDLRenderer, ASource, nil, nil);
  ApplyTextureVisualState(ASource, VisualState);
  PopTextureTarget(State);

  if not (ClearOK and RenderOK) then
  begin
    SDL_LogWarn(SDL_LOG_CATEGORY_APPLICATION,
      'CHXSDL3Texture: cannot copy texture to target: %s',
      [SDL_GetError]);
    SDL_DestroyTexture(ANewTexture);
    ANewTexture := nil;
    Exit;
  end;
  Result := True;
end;

function cCHXSDL3Texture.TransformToNewTexture(
  const ANewWidth, ANewHeight: CInt; const AFormat: TSDL_PixelFormat;
  const ASrcRect, ADstRect: TSDL_FRect; const AAngle: Double;
  const ACenter: TSDL_FPoint; const AUseCenter: Boolean;
  const AFlip: TSDL_FlipMode; out ANewTexture: PSDL_Texture): Boolean;
var
  NewTex: PSDL_Texture;
  State: TCHXSDL3RendererState;
  VisualState: TTextureVisualState;
  ClearOK, RenderOK: Boolean;
  Src, Dst: TSDL_FRect;
  CenterPoint: TSDL_FPoint;
  CenterPtr: PSDL_FPoint;
  SrcPtr, DstPtr: PSDL_FRect;
begin
  Result := False;
  ANewTexture := nil;
  if (FSDLRenderer = nil) or (FTexture = nil) or not IsTarget then Exit;

  if not CreateTargetTexture(ANewWidth, ANewHeight, AFormat, NewTex) then Exit;
  if not PushTextureTarget(NewTex, True, State) then
  begin
    SDL_DestroyTexture(NewTex);
    Exit;
  end;

  GetTextureVisualState(FTexture, VisualState);
  SDL_SetRenderDrawColorFloat(FSDLRenderer, 0, 0, 0, 0);
  ClearOK := SDL_RenderClear(FSDLRenderer);
  ResetTextureForCopy(FTexture);

  Src := ASrcRect;
  Dst := ADstRect;
  SrcPtr := @Src;
  DstPtr := @Dst;
  CenterPoint := ACenter;
  if AUseCenter then
    CenterPtr := @CenterPoint
  else
    CenterPtr := nil;
  RenderOK := SDL_RenderTextureRotated(FSDLRenderer, FTexture, SrcPtr,
    DstPtr, AAngle, CenterPtr, AFlip);

  ApplyTextureVisualState(FTexture, VisualState);
  PopTextureTarget(State);

  if not (ClearOK and RenderOK) then
  begin
    SDL_LogWarn(SDL_LOG_CATEGORY_APPLICATION,
      'CHXSDL3Texture: cannot transform texture: %s', [SDL_GetError]);
    SDL_DestroyTexture(NewTex);
    Exit;
  end;

  ApplyTextureVisualState(NewTex, VisualState);
  ANewTexture := NewTex;
  Result := True;
end;

function cCHXSDL3Texture.ReplaceTexture(
  const ANewTexture: PSDL_Texture): Boolean;
var
  OldTexture: PSDL_Texture;
  OldOwns: Boolean;
  OldW, OldH, NewW, NewH: CInt;
  CurrentTarget: PSDL_Texture;
  i: Integer;
begin
  Result := False;
  if ANewTexture = nil then Exit;

  OldTexture := FTexture;
  OldOwns := FOwnsTexture;
  OldW := GetWidth;
  OldH := GetHeight;
  NewW := TextureWidthOf(ANewTexture);
  NewH := TextureHeightOf(ANewTexture);

  if FSDLRenderer <> nil then
  begin
    CurrentTarget := SDL_GetRenderTarget(FSDLRenderer);
    if (OldTexture <> nil) and (CurrentTarget = OldTexture) then
      SDL_SetRenderTarget(FSDLRenderer, ANewTexture);
    for i := 0 to High(FTargetStack) do
      if FTargetStack[i] = OldTexture then
        FTargetStack[i] := ANewTexture;
  end;

  FTexture := ANewTexture;
  FOwnsTexture := True;

  if FCustomOffset and (OldW > 0) and (OldH > 0) then
  begin
    FOffset.X := FOffset.X * (NewW / OldW);
    FOffset.Y := FOffset.Y * (NewH / OldH);
  end;

  if (OldTexture <> nil) and OldOwns and (OldTexture <> ANewTexture) then
    SDL_DestroyTexture(OldTexture);

  Result := True;
end;

function cCHXSDL3Texture.LoadFromSDLInternal(const ATexture: PSDL_Texture;
  const AOwnsTexture, AConvertToTarget: Boolean): Boolean;
var
  NewTex: PSDL_Texture;
begin
  Result := False;
  if ATexture = nil then
    Exit;

  if FSDLRenderer = nil then
  begin
    if AOwnsTexture then
      SDL_DestroyTexture(ATexture);
    Exit;
  end;

  if not AConvertToTarget then
  begin
    FTexture := ATexture;
    FOwnsTexture := AOwnsTexture;
    Result := True;
    Exit;
  end;

  if not CreateTargetFromTexture(ATexture, kDefaultFormat, NewTex) then
  begin
    if AOwnsTexture then
      SDL_DestroyTexture(ATexture);
    Exit;
  end;

  if AOwnsTexture then
    SDL_DestroyTexture(ATexture);
  FTexture := NewTex;
  FOwnsTexture := True;
  Result := True;
end;

function cCHXSDL3Texture.LoadFromSurfaceInternal(
  const ASurface: PSDL_Surface; const AOwnsSurface: Boolean): Boolean;
var
  Tex: PSDL_Texture;
begin
  Result := False;
  if ASurface = nil then
    Exit;

  if FSDLRenderer = nil then
  begin
    if AOwnsSurface then
      SDL_DestroySurface(ASurface);
    Exit;
  end;

  Tex := SDL_CreateTextureFromSurface(FSDLRenderer, ASurface);
  if AOwnsSurface then
    SDL_DestroySurface(ASurface);
  if Tex = nil then
  begin
    SDL_LogWarn(SDL_LOG_CATEGORY_APPLICATION,
      'CHXSDL3Texture: cannot create texture from surface: %s',
      [SDL_GetError]);
    Exit;
  end;

  Result := LoadFromSDLInternal(Tex, True, True);
end;

function cCHXSDL3Texture.LoadFromFileInternal(
  const AFileName: String): Boolean;
var
  FileName: AnsiString;
  Surf: PSDL_Surface;
begin
  Result := False;
  if AFileName = '' then
    Exit;
  FileName := AnsiString(AFileName);
  Surf := SDL_LoadSurface(PAnsiChar(FileName));
  if Surf = nil then
  begin
    SDL_LogWarn(SDL_LOG_CATEGORY_APPLICATION,
      'CHXSDL3Texture: cannot load "%s": %s',
      [PAnsiChar(FileName), SDL_GetError]);
    Exit;
  end;
  Result := LoadFromSurfaceInternal(Surf, True);
end;

constructor cCHXSDL3Texture.Create(const ARender: cCHXSDL3Renderer);
begin
  inherited Create;
  InitEmpty(ARender);
end;

constructor cCHXSDL3Texture.Create(const ARender: cCHXSDL3Renderer;
  const AWidth, AHeight: CInt; const AFormat: TSDL_PixelFormat;
  const AHAlign: TCHXSDL3HAlign; const AVAlign: TCHXSDL3VAlign);
var
  NewTex: PSDL_Texture;
begin
  inherited Create;
  InitEmpty(ARender, AHAlign, AVAlign);
  if FSDLRenderer = nil then Exit;
  if not CreateTargetTexture(AWidth, AHeight, AFormat, NewTex) then Exit;
  FTexture := NewTex;
  FOwnsTexture := True;
end;

constructor cCHXSDL3Texture.CreateFromSDL(
  const ARender: cCHXSDL3Renderer; const ATexture: PSDL_Texture;
  const AOwnsTexture: Boolean; const AConvertToTarget: Boolean;
  const AHAlign: TCHXSDL3HAlign; const AVAlign: TCHXSDL3VAlign);
begin
  inherited Create;
  InitEmpty(ARender, AHAlign, AVAlign);
  LoadFromSDLInternal(ATexture, AOwnsTexture, AConvertToTarget);
end;

constructor cCHXSDL3Texture.CreateFromSurface(
  const ARender: cCHXSDL3Renderer; const ASurface: PSDL_Surface;
  const AOwnsSurface: Boolean; const AHAlign: TCHXSDL3HAlign;
  const AVAlign: TCHXSDL3VAlign);
begin
  inherited Create;
  InitEmpty(ARender, AHAlign, AVAlign);
  LoadFromSurfaceInternal(ASurface, AOwnsSurface);
end;

constructor cCHXSDL3Texture.CreateFromSurface(
  const ARender: cCHXSDL3Renderer; const ASurface: cCHXSDL3Surface;
  const AHAlign: TCHXSDL3HAlign; const AVAlign: TCHXSDL3VAlign);
begin
  inherited Create;
  InitEmpty(ARender, AHAlign, AVAlign);
  if ASurface = nil then Exit;
  LoadFromSurfaceInternal(ASurface.SDLSurface, False);
end;

constructor cCHXSDL3Texture.CreateFromFile(
  const ARender: cCHXSDL3Renderer; const AFileName: String;
  const AHAlign: TCHXSDL3HAlign; const AVAlign: TCHXSDL3VAlign);
begin
  inherited Create;
  InitEmpty(ARender, AHAlign, AVAlign);
  LoadFromFileInternal(AFileName);
end;

destructor cCHXSDL3Texture.Destroy;
begin
  Release;
  inherited Destroy;
end;

procedure cCHXSDL3Texture.Release;
var
  i: Integer;
  PrevTarget: PSDL_Texture;
begin
  if (FSDLRenderer <> nil) and (FTexture <> nil) then
  begin
    if SDL_GetRenderTarget(FSDLRenderer) = FTexture then
    begin
      PrevTarget := nil;
      for i := High(FTargetStack) downto 0 do
        if FTargetStack[i] <> FTexture then
        begin
          PrevTarget := FTargetStack[i];
          Break;
        end;
      SDL_SetRenderTarget(FSDLRenderer, PrevTarget);
    end;
  end;
  SetLength(FTargetStack, 0);

  if (FTexture <> nil) and FOwnsTexture then
    SDL_DestroyTexture(FTexture);
  FTexture := nil;
  FOwnsTexture := False;
  FHAlign := haLeft;
  FVAlign := vaTop;
  FCustomOffset := False;
  FOffset.Init(0, 0);
end;

function cCHXSDL3Texture.LoadFromSDL(const ATexture: PSDL_Texture;
  const AOwnsTexture, AConvertToTarget: Boolean;
  const AHAlign: TCHXSDL3HAlign; const AVAlign: TCHXSDL3VAlign): Boolean;
begin
  Release;
  FHAlign := AHAlign;
  FVAlign := AVAlign;
  Result := LoadFromSDLInternal(ATexture, AOwnsTexture, AConvertToTarget);
end;

function cCHXSDL3Texture.LoadFromSurface(const ASurface: PSDL_Surface;
  const AOwnsSurface: Boolean; const AHAlign: TCHXSDL3HAlign;
  const AVAlign: TCHXSDL3VAlign): Boolean;
begin
  Release;
  FHAlign := AHAlign;
  FVAlign := AVAlign;
  Result := LoadFromSurfaceInternal(ASurface, AOwnsSurface);
end;

function cCHXSDL3Texture.LoadFromSurface(const ASurface: cCHXSDL3Surface;
  const AHAlign: TCHXSDL3HAlign; const AVAlign: TCHXSDL3VAlign): Boolean;
begin
  Release;
  FHAlign := AHAlign;
  FVAlign := AVAlign;
  if ASurface = nil then
  begin
    Result := False;
    Exit;
  end;
  Result := LoadFromSurfaceInternal(ASurface.SDLSurface, False);
end;

function cCHXSDL3Texture.LoadFromFile(const AFileName: String;
  const AHAlign: TCHXSDL3HAlign; const AVAlign: TCHXSDL3VAlign): Boolean;
begin
  Release;
  FHAlign := AHAlign;
  FVAlign := AVAlign;
  Result := LoadFromFileInternal(AFileName);
end;

procedure cCHXSDL3Texture.SetOffset(const X, Y: CFloat);
begin
  FCustomOffset := True;
  FOffset.Init(X, Y);
end;

procedure cCHXSDL3Texture.SetOffset(const APoint: TSDL_FPoint);
begin
  SetOffset(APoint.X, APoint.Y);
end;

{ Texture state }

function cCHXSDL3Texture.SetColorMod(const R, G, B: Byte): Boolean;
begin
  Result := False;
  if FTexture = nil then Exit;
  Result := SDL_SetTextureColorMod(FTexture, R, G, B);
end;

function cCHXSDL3Texture.SetColorMod(const AColor: TSDL_Color): Boolean;
begin
  Result := SetColorMod(AColor.r, AColor.g, AColor.b);
end;

function cCHXSDL3Texture.SetColorModFloat(const R, G, B: CFloat): Boolean;
begin
  Result := False;
  if FTexture = nil then Exit;
  Result := SDL_SetTextureColorModFloat(FTexture, R, G, B);
end;

function cCHXSDL3Texture.SetColorModFloat(
  const AColor: TSDL_FColor): Boolean;
begin
  Result := SetColorModFloat(AColor.r, AColor.g, AColor.b);
end;

function cCHXSDL3Texture.GetColorMod(out R, G, B: Byte): Boolean;
begin
  R := 0;
  G := 0;
  B := 0;
  Result := False;
  if FTexture = nil then Exit;
  Result := SDL_GetTextureColorMod(FTexture, @R, @G, @B);
end;

function cCHXSDL3Texture.GetColorMod(out AColor: TSDL_Color): Boolean;
begin
  Result := GetColorMod(AColor.r, AColor.g, AColor.b);
  AColor.a := 255;
end;

function cCHXSDL3Texture.GetColorModFloat(
  out R, G, B: CFloat): Boolean;
begin
  R := 0;
  G := 0;
  B := 0;
  Result := False;
  if FTexture = nil then Exit;
  Result := SDL_GetTextureColorModFloat(FTexture, @R, @G, @B);
end;

function cCHXSDL3Texture.GetColorModFloat(
  out AColor: TSDL_FColor): Boolean;
begin
  Result := GetColorModFloat(AColor.r, AColor.g, AColor.b);
  AColor.a := 1;
end;

function cCHXSDL3Texture.SetAlphaMod(const AAlpha: Byte): Boolean;
begin
  Result := False;
  if FTexture = nil then Exit;
  Result := SDL_SetTextureAlphaMod(FTexture, AAlpha);
end;

function cCHXSDL3Texture.SetAlphaModFloat(const AAlpha: CFloat): Boolean;
begin
  Result := False;
  if FTexture = nil then Exit;
  Result := SDL_SetTextureAlphaModFloat(FTexture, AAlpha);
end;

function cCHXSDL3Texture.GetAlphaMod(out AAlpha: Byte): Boolean;
begin
  AAlpha := 0;
  Result := False;
  if FTexture = nil then Exit;
  Result := SDL_GetTextureAlphaMod(FTexture, @AAlpha);
end;

function cCHXSDL3Texture.GetAlphaModFloat(out AAlpha: CFloat): Boolean;
begin
  AAlpha := 0;
  Result := False;
  if FTexture = nil then Exit;
  Result := SDL_GetTextureAlphaModFloat(FTexture, @AAlpha);
end;

function cCHXSDL3Texture.SetBlendMode(
  const AMode: TSDL_BlendMode): Boolean;
begin
  Result := False;
  if FTexture = nil then Exit;
  Result := SDL_SetTextureBlendMode(FTexture, AMode);
end;

function cCHXSDL3Texture.GetBlendMode(out AMode: TSDL_BlendMode): Boolean;
begin
  AMode := SDL_BLENDMODE_NONE;
  Result := False;
  if FTexture = nil then Exit;
  Result := SDL_GetTextureBlendMode(FTexture, @AMode);
end;

function cCHXSDL3Texture.SetScaleMode(
  const AMode: TSDL_ScaleMode): Boolean;
begin
  Result := False;
  if FTexture = nil then Exit;
  Result := SDL_SetTextureScaleMode(FTexture, AMode);
end;

function cCHXSDL3Texture.GetScaleMode(out AMode: TSDL_ScaleMode): Boolean;
begin
  AMode := SDL_SCALEMODE_LINEAR;
  Result := False;
  if FTexture = nil then Exit;
  Result := SDL_GetTextureScaleMode(FTexture, @AMode);
end;

{ Render target }

function cCHXSDL3Texture.SetAsRenderTarget: Boolean;
var
  OldTarget: PSDL_Texture;
begin
  Result := False;
  if (FSDLRenderer = nil) or (FTexture = nil) or not IsTarget then
    Exit;
  OldTarget := SDL_GetRenderTarget(FSDLRenderer);
  if not SDL_SetRenderTarget(FSDLRenderer, FTexture) then Exit;
  SetLength(FTargetStack, Length(FTargetStack) + 1);
  FTargetStack[High(FTargetStack)] := OldTarget;
  Result := True;
end;

function cCHXSDL3Texture.RestoreRenderTarget: Boolean;
var
  OldTarget: PSDL_Texture;
begin
  Result := False;
  if (FSDLRenderer = nil) or (Length(FTargetStack) = 0) then Exit;
  OldTarget := FTargetStack[High(FTargetStack)];
  if not SDL_SetRenderTarget(FSDLRenderer, OldTarget) then Exit;
  SetLength(FTargetStack, Length(FTargetStack) - 1);
  Result := True;
end;

function cCHXSDL3Texture.Clear(const AColor: TSDL_FColor): Boolean;
var
  State: TCHXSDL3RendererState;
begin
  Result := False;
  if (FSDLRenderer = nil) or (FTexture = nil) or not IsTarget then Exit;
  if not PushTextureTarget(FTexture, True, State) then Exit;
  SDL_SetRenderDrawColorFloat(FSDLRenderer, AColor.r, AColor.g, AColor.b,
    AColor.a);
  Result := SDL_RenderClear(FSDLRenderer);
  PopTextureTarget(State);
  if not Result then
    SDL_LogWarn(SDL_LOG_CATEGORY_APPLICATION,
      'CHXSDL3Texture: cannot clear target: %s', [SDL_GetError]);
end;

{ TargetRect and drawing }

function cCHXSDL3Texture.TargetRect(const ASrc, ADst: TSDL_FRect;
  const AStretchMode: TCHXSDL3StretchMode;
  const AHAlign: TCHXSDL3HAlign; const AVAlign: TCHXSDL3VAlign;
  const AOffsetVal: CFloat): TSDL_FRect;
var
  ScaleX, ScaleY, ScaleFactor, BaseX, BaseY: CFloat;
begin
  if (ADst.W < 1) or (ADst.H < 1) or (ASrc.W < 1) or (ASrc.H < 1) then
  begin
    Result.Init(0, 0, 0, 0);
    Exit;
  end;

  ScaleX := ADst.W / ASrc.W;
  ScaleY := ADst.H / ASrc.H;

  case AStretchMode of
    tsmStretchBoth:
    begin
      Result.W := ADst.W;
      Result.H := ADst.H;
    end;
    tsmKeepRatio:
    begin
      ScaleFactor := ScaleX;
      if ScaleY < ScaleFactor then ScaleFactor := ScaleY;
      Result.W := ASrc.W * ScaleFactor;
      Result.H := ASrc.H * ScaleFactor;
    end;
    tsmKeepRatioMax:
    begin
      ScaleFactor := ScaleX;
      if ScaleY > ScaleFactor then ScaleFactor := ScaleY;
      Result.W := ASrc.W * ScaleFactor;
      Result.H := ASrc.H * ScaleFactor;
    end;
    tsmStretchWidth:
    begin
      Result.W := ADst.W;
      Result.H := ASrc.H;
    end;
    tsmStretchWidthKR:
    begin
      Result.W := ADst.W;
      Result.H := ASrc.H * ScaleX;
    end;
    tsmStretchHeight:
    begin
      Result.W := ASrc.W;
      Result.H := ADst.H;
    end;
    tsmStretchHeightKR:
    begin
      Result.W := ASrc.W * ScaleY;
      Result.H := ADst.H;
    end;
  else
    begin
      Result.W := ADst.W;
      Result.H := ADst.H;
    end;
  end;

  ScaleX := Result.W / ASrc.W;
  ScaleY := Result.H / ASrc.H;
  BaseX := ADst.X + (ASrc.X * ScaleX);
  BaseY := ADst.Y + (ASrc.Y * ScaleY);

  case AHAlign of
    haLeft: Result.X := BaseX + AOffsetVal;
    haCenter: Result.X := BaseX + (ADst.W - Result.W) / 2 + AOffsetVal;
    haRight: Result.X := BaseX + (ADst.W - Result.W) + AOffsetVal;
  else
    Result.X := BaseX + AOffsetVal;
  end;
  case AVAlign of
    vaTop: Result.Y := BaseY + AOffsetVal;
    vaMiddle: Result.Y := BaseY + (ADst.H - Result.H) / 2 + AOffsetVal;
    vaBottom: Result.Y := BaseY + (ADst.H - Result.H) + AOffsetVal;
  else
    Result.Y := BaseY + AOffsetVal;
  end;
end;

function cCHXSDL3Texture.Draw(const X, Y: CFloat): Boolean;
var
  Dst: TSDL_FRect;
  Anchor: TSDL_FPoint;
begin
  Result := False;
  if (FSDLRenderer = nil) or (FTexture = nil) then Exit;
  Anchor := AnchorFor(GetWidth, GetHeight);
  Dst.Init(X - Anchor.X, Y - Anchor.Y, GetWidth, GetHeight);
  Result := SDL_RenderTexture(FSDLRenderer, FTexture, nil, @Dst);
end;

function cCHXSDL3Texture.Draw(const X, Y, W, H: CFloat;
  const AStretchMode: TCHXSDL3StretchMode;
  const AHAlign: TCHXSDL3HAlign; const AVAlign: TCHXSDL3VAlign;
  const AOffsetVal: CFloat): Boolean;
var
  Src, DstBox, Dst: TSDL_FRect;
begin
  Result := False;
  if (FSDLRenderer = nil) or (FTexture = nil) then Exit;
  Src.Init(0, 0, GetWidth, GetHeight);
  DstBox.Init(X, Y, W, H);
  Dst := TargetRect(Src, DstBox, AStretchMode, AHAlign, AVAlign,
    AOffsetVal);
  if (Dst.W <= 0) or (Dst.H <= 0) then Exit;
  Result := SDL_RenderTexture(FSDLRenderer, FTexture, @Src, @Dst);
end;

function cCHXSDL3Texture.DrawRect(const ASrcRect: TSDL_FRect;
  const X, Y: CFloat): Boolean;
var
  Dst: TSDL_FRect;
  Anchor: TSDL_FPoint;
  Src: TSDL_FRect;
begin
  Result := False;
  if (FSDLRenderer = nil) or (FTexture = nil) then Exit;
  if (ASrcRect.W <= 0) or (ASrcRect.H <= 0) then Exit;
  Anchor := AnchorFor(ASrcRect.W, ASrcRect.H);
  Dst.Init(X - Anchor.X, Y - Anchor.Y, ASrcRect.W, ASrcRect.H);
  Src := ASrcRect;
  Result := SDL_RenderTexture(FSDLRenderer, FTexture, @Src, @Dst);
end;

function cCHXSDL3Texture.DrawRect(const ASrcRect: TSDL_FRect;
  const X, Y, W, H: CFloat;
  const AStretchMode: TCHXSDL3StretchMode;
  const AHAlign: TCHXSDL3HAlign; const AVAlign: TCHXSDL3VAlign;
  const AOffsetVal: CFloat): Boolean;
var
  Src, SrcSize, DstBox, Dst: TSDL_FRect;
begin
  Result := False;
  if (FSDLRenderer = nil) or (FTexture = nil) then Exit;
  if (ASrcRect.W <= 0) or (ASrcRect.H <= 0) then Exit;
  Src := ASrcRect;
  SrcSize.Init(0, 0, ASrcRect.W, ASrcRect.H);
  DstBox.Init(X, Y, W, H);
  Dst := TargetRect(SrcSize, DstBox, AStretchMode, AHAlign, AVAlign,
    AOffsetVal);
  if (Dst.W <= 0) or (Dst.H <= 0) then Exit;
  Result := SDL_RenderTexture(FSDLRenderer, FTexture, @Src, @Dst);
end;

function cCHXSDL3Texture.DrawEx(const X, Y: CFloat;
  const AAngle: Double; const ARotCenter: Boolean;
  const AFlip: TSDL_FlipMode): Boolean;
var
  Dst: TSDL_FRect;
  Anchor: TSDL_FPoint;
  Pivot: TSDL_FPoint;
  CenterPtr: PSDL_FPoint;
begin
  Result := False;
  if (FSDLRenderer = nil) or (FTexture = nil) then Exit;
  Anchor := AnchorFor(GetWidth, GetHeight);
  Dst.Init(X - Anchor.X, Y - Anchor.Y, GetWidth, GetHeight);
  if ARotCenter then
    CenterPtr := nil
  else
  begin
    Pivot.Init(Anchor.X, Anchor.Y);
    CenterPtr := @Pivot;
  end;
  Result := SDL_RenderTextureRotated(FSDLRenderer, FTexture, nil, @Dst,
    AAngle, CenterPtr, AFlip);
end;

function cCHXSDL3Texture.DrawEx(const X, Y, W, H: CFloat;
  const AAngle: Double; const ARotCenter: Boolean;
  const AFlip: TSDL_FlipMode;
  const AStretchMode: TCHXSDL3StretchMode;
  const AHAlign: TCHXSDL3HAlign; const AVAlign: TCHXSDL3VAlign;
  const AOffsetVal: CFloat): Boolean;
var
  Src, DstBox, Dst: TSDL_FRect;
  Anchor: TSDL_FPoint;
  Pivot: TSDL_FPoint;
  CenterPtr: PSDL_FPoint;
  TexW, TexH: CInt;
begin
  Result := False;
  if (FSDLRenderer = nil) or (FTexture = nil) then Exit;
  TexW := GetWidth;
  TexH := GetHeight;
  if (TexW <= 0) or (TexH <= 0) then Exit;
  Src.Init(0, 0, TexW, TexH);
  DstBox.Init(X, Y, W, H);
  Dst := TargetRect(Src, DstBox, AStretchMode, AHAlign, AVAlign,
    AOffsetVal);
  if (Dst.W <= 0) or (Dst.H <= 0) then Exit;

  if ARotCenter then
    CenterPtr := nil
  else
  begin
    Anchor := AnchorFor(TexW, TexH);
    Pivot.Init(Anchor.X * (Dst.W / TexW),
      Anchor.Y * (Dst.H / TexH));
    CenterPtr := @Pivot;
  end;
  Result := SDL_RenderTextureRotated(FSDLRenderer, FTexture, @Src, @Dst,
    AAngle, CenterPtr, AFlip);
end;

function cCHXSDL3Texture.DrawPartEx(const ASrcRect: TSDL_FRect;
  const X, Y: CFloat; const AAngle: Double;
  const ARotCenter: Boolean; const AFlip: TSDL_FlipMode): Boolean;
var
  Src, Dst: TSDL_FRect;
  Anchor: TSDL_FPoint;
  Pivot: TSDL_FPoint;
  CenterPtr: PSDL_FPoint;
begin
  Result := False;
  if (FSDLRenderer = nil) or (FTexture = nil) then Exit;
  if (ASrcRect.W <= 0) or (ASrcRect.H <= 0) then Exit;
  Src := ASrcRect;
  Anchor := AnchorFor(Src.W, Src.H);
  Dst.Init(X - Anchor.X, Y - Anchor.Y, Src.W, Src.H);
  if ARotCenter then
    CenterPtr := nil
  else
  begin
    Pivot.Init(Anchor.X, Anchor.Y);
    CenterPtr := @Pivot;
  end;
  Result := SDL_RenderTextureRotated(FSDLRenderer, FTexture, @Src, @Dst,
    AAngle, CenterPtr, AFlip);
end;

function cCHXSDL3Texture.DrawPartEx(const ASrcRect: TSDL_FRect;
  const X, Y, W, H: CFloat; const AAngle: Double;
  const ARotCenter: Boolean; const AFlip: TSDL_FlipMode;
  const AStretchMode: TCHXSDL3StretchMode;
  const AHAlign: TCHXSDL3HAlign; const AVAlign: TCHXSDL3VAlign;
  const AOffsetVal: CFloat): Boolean;
var
  Src, SrcSize, DstBox, Dst: TSDL_FRect;
  Anchor: TSDL_FPoint;
  Pivot: TSDL_FPoint;
  CenterPtr: PSDL_FPoint;
begin
  Result := False;
  if (FSDLRenderer = nil) or (FTexture = nil) then Exit;
  if (ASrcRect.W <= 0) or (ASrcRect.H <= 0) then Exit;
  Src := ASrcRect;
  SrcSize.Init(0, 0, ASrcRect.W, ASrcRect.H);
  DstBox.Init(X, Y, W, H);
  Dst := TargetRect(SrcSize, DstBox, AStretchMode, AHAlign, AVAlign,
    AOffsetVal);
  if (Dst.W <= 0) or (Dst.H <= 0) then Exit;

  if ARotCenter then
    CenterPtr := nil
  else
  begin
    Anchor := AnchorFor(Src.W, Src.H);
    Pivot.Init(Anchor.X * (Dst.W / Src.W),
      Anchor.Y * (Dst.H / Src.H));
    CenterPtr := @Pivot;
  end;
  Result := SDL_RenderTextureRotated(FSDLRenderer, FTexture, @Src, @Dst,
    AAngle, CenterPtr, AFlip);
end;

function cCHXSDL3Texture.DrawTiled(const X, Y, W, H: CFloat;
  const AScale: CFloat): Boolean;
var
  Dst: TSDL_FRect;
begin
  Result := False;
  if (FSDLRenderer = nil) or (FTexture = nil) then Exit;
  if (W <= 0) or (H <= 0) or (AScale <= 0) then Exit;
  Dst.Init(X, Y, W, H);
  Result := SDL_RenderTextureTiled(FSDLRenderer, FTexture, nil, AScale,
    @Dst);
end;

function cCHXSDL3Texture.DrawTiled(const ASrcRect: TSDL_FRect;
  const X, Y, W, H: CFloat; const AScale: CFloat): Boolean;
var
  Src, Dst: TSDL_FRect;
begin
  Result := False;
  if (FSDLRenderer = nil) or (FTexture = nil) then Exit;
  if (W <= 0) or (H <= 0) or (AScale <= 0) then Exit;
  if (ASrcRect.W <= 0) or (ASrcRect.H <= 0) then Exit;
  Src := ASrcRect;
  Dst.Init(X, Y, W, H);
  Result := SDL_RenderTextureTiled(FSDLRenderer, FTexture, @Src, AScale,
    @Dst);
end;

{ Slow pixel access }

function cCHXSDL3Texture.ReadSurface: cCHXSDL3Surface;
var
  State: TCHXSDL3RendererState;
  Surf: PSDL_Surface;
begin
  if (FSDLRenderer = nil) or (FTexture = nil) or not IsTarget then
  begin
    Result := cCHXSDL3Surface.CreateFromSDL(nil, False);
    Exit;
  end;
  if not PushTextureTarget(FTexture, True, State) then
  begin
    Result := cCHXSDL3Surface.CreateFromSDL(nil, False);
    Exit;
  end;
  Surf := SDL_RenderReadPixels(FSDLRenderer, nil);
  PopTextureTarget(State);
  if Surf = nil then
  begin
    SDL_LogWarn(SDL_LOG_CATEGORY_APPLICATION,
      'CHXSDL3Texture: cannot read pixels: %s', [SDL_GetError]);
    Result := cCHXSDL3Surface.CreateFromSDL(nil, False);
    Exit;
  end;
  Result := cCHXSDL3Surface.CreateFromSDL(Surf, True);
end;

function cCHXSDL3Texture.UpdateFromSurface(
  const ASurface: PSDL_Surface): Boolean;
var
  TargetFormat: TSDL_PixelFormat;
  TargetW, TargetH: CInt;
  Src, Converted, Scaled: PSDL_Surface;
  Locked: Boolean;
begin
  Result := False;
  if (FTexture = nil) or (ASurface = nil) then Exit;

  TargetFormat := GetFormat;
  TargetW := GetWidth;
  TargetH := GetHeight;
  Converted := nil;
  Scaled := nil;
  Src := ASurface;

  if Src^.format <> TargetFormat then
  begin
    Converted := SDL_ConvertSurface(Src, TargetFormat);
    if Converted = nil then
    begin
      SDL_LogWarn(SDL_LOG_CATEGORY_APPLICATION,
        'CHXSDL3Texture: cannot convert surface: %s', [SDL_GetError]);
      Exit;
    end;
    Src := Converted;
  end;

  if (Src^.w <> TargetW) or (Src^.h <> TargetH) then
  begin
    Scaled := SDL_ScaleSurface(Src, TargetW, TargetH, SDL_SCALEMODE_NEAREST);
    if Scaled = nil then
    begin
      SDL_LogWarn(SDL_LOG_CATEGORY_APPLICATION,
        'CHXSDL3Texture: cannot scale surface: %s', [SDL_GetError]);
      if Converted <> nil then SDL_DestroySurface(Converted);
      Exit;
    end;
    Src := Scaled;
  end;

  Locked := False;
  if SDL_MUSTLOCK(Src) then
  begin
    Locked := SDL_LockSurface(Src);
    if not Locked then
    begin
      SDL_LogWarn(SDL_LOG_CATEGORY_APPLICATION,
        'CHXSDL3Texture: cannot lock surface: %s', [SDL_GetError]);
      if Scaled <> nil then SDL_DestroySurface(Scaled);
      if Converted <> nil then SDL_DestroySurface(Converted);
      Exit;
    end;
  end;

  Result := SDL_UpdateTexture(FTexture, nil, Src^.pixels, Src^.pitch);
  if Locked then SDL_UnlockSurface(Src);
  if not Result then
    SDL_LogWarn(SDL_LOG_CATEGORY_APPLICATION,
      'CHXSDL3Texture: cannot update pixels: %s', [SDL_GetError]);

  if Scaled <> nil then SDL_DestroySurface(Scaled);
  if Converted <> nil then SDL_DestroySurface(Converted);
end;

function cCHXSDL3Texture.UpdateFromSurface(
  const ASurface: cCHXSDL3Surface): Boolean;
begin
  Result := False;
  if ASurface = nil then Exit;
  Result := UpdateFromSurface(ASurface.SDLSurface);
end;

function cCHXSDL3Texture.UpdatePixels(const APixels: Pointer;
  const APitch: CInt): Boolean;
begin
  Result := False;
  if (FTexture = nil) or (APixels = nil) or (APitch <= 0) then Exit;
  Result := SDL_UpdateTexture(FTexture, nil, APixels, APitch);
  if not Result then
    SDL_LogWarn(SDL_LOG_CATEGORY_APPLICATION,
      'CHXSDL3Texture: cannot update pixels: %s', [SDL_GetError]);
end;

{ Offline in-place transformations }

function cCHXSDL3Texture.Flip(const AFlip: TSDL_FlipMode): Boolean;
var
  Src, Dst: TSDL_FRect;
  NewTex: PSDL_Texture;
  Zero: TSDL_FPoint;
  TexFormat: TSDL_PixelFormat;
begin
  Result := False;
  if (FSDLRenderer = nil) or (FTexture = nil) or not IsTarget then Exit;
  if AFlip = SDL_FLIP_NONE then
  begin
    Result := True;
    Exit;
  end;
  Src.Init(0, 0, GetWidth, GetHeight);
  Dst := Src;
  TexFormat := GetFormat;
  if TexFormat = SDL_PIXELFORMAT_UNKNOWN then TexFormat := kDefaultFormat;
  Zero.Init(0, 0);
  if not TransformToNewTexture(GetWidth, GetHeight, TexFormat, Src, Dst, 0,
    Zero, False, AFlip, NewTex) then Exit;
  if not ReplaceTexture(NewTex) then
  begin
    SDL_DestroyTexture(NewTex);
    Exit;
  end;
  Result := True;
end;

function cCHXSDL3Texture.FlipH: Boolean;
begin
  Result := Flip(SDL_FLIP_HORIZONTAL);
end;

function cCHXSDL3Texture.FlipV: Boolean;
begin
  Result := Flip(SDL_FLIP_VERTICAL);
end;

function cCHXSDL3Texture.RotateFixed(const AAngle: Double): Boolean;
var
  W, H, NewW, NewH: CInt;
  Src, Dst: TSDL_FRect;
  NewTex: PSDL_Texture;
  Zero: TSDL_FPoint;
  TexFormat: TSDL_PixelFormat;
begin
  Result := False;
  if (FSDLRenderer = nil) or (FTexture = nil) or not IsTarget then Exit;
  W := GetWidth;
  H := GetHeight;
  if (W <= 0) or (H <= 0) then Exit;

  if Abs(AAngle - 90) < 0.000001 then
  begin
    NewW := H;
    NewH := W;
  end
  else if Abs(AAngle - 270) < 0.000001 then
  begin
    NewW := H;
    NewH := W;
  end
  else
  begin
    NewW := W;
    NewH := H;
  end;

  Src.Init(0, 0, W, H);
  Dst.Init((NewW - W) / 2, (NewH - H) / 2, W, H);
  TexFormat := GetFormat;
  if TexFormat = SDL_PIXELFORMAT_UNKNOWN then TexFormat := kDefaultFormat;
  Zero.Init(0, 0);
  if not TransformToNewTexture(NewW, NewH, TexFormat, Src, Dst, AAngle, Zero,
    False, SDL_FLIP_NONE, NewTex) then Exit;
  if not ReplaceTexture(NewTex) then
  begin
    SDL_DestroyTexture(NewTex);
    Exit;
  end;
  Result := True;
end;

function cCHXSDL3Texture.Rotate90: Boolean;
begin
  Result := RotateFixed(90);
end;

function cCHXSDL3Texture.Rotate180: Boolean;
begin
  Result := RotateFixed(180);
end;

function cCHXSDL3Texture.Rotate270: Boolean;
begin
  Result := RotateFixed(270);
end;

function cCHXSDL3Texture.Rotate(const AAngle: Double;
  const ADoCrop: Boolean; const AThreshold: Byte): Boolean;
var
  Angle, W, H: Double;
  WInt, HInt, Diag: CInt;
  Src, Dst: TSDL_FRect;
  NewTex: PSDL_Texture;
  Zero: TSDL_FPoint;
  TexFormat: TSDL_PixelFormat;
begin
  Result := False;
  if (FSDLRenderer = nil) or (FTexture = nil) or not IsTarget then Exit;

  Angle := AAngle - 360 * Trunc(AAngle / 360);
  if Abs(Angle) < 0.000001 then Angle := 0;

  if ADoCrop then
  begin
    if not Crop(AThreshold) then Exit;
  end;
  if Angle = 0 then
  begin
    Result := True;
    Exit;
  end;

  WInt := GetWidth;
  HInt := GetHeight;
  if (WInt <= 0) or (HInt <= 0) then Exit;
  W := WInt;
  H := HInt;
  Diag := Round(Sqrt(W * W + H * H));
  if Diag < 1 then Diag := 1;

  Src.Init(0, 0, WInt, HInt);
  Dst.Init((Diag - WInt) / 2, (Diag - HInt) / 2, WInt, HInt);
  TexFormat := GetFormat;
  if TexFormat = SDL_PIXELFORMAT_UNKNOWN then TexFormat := kDefaultFormat;
  Zero.Init(0, 0);
  if not TransformToNewTexture(Diag, Diag, TexFormat, Src, Dst, Angle, Zero,
    False, SDL_FLIP_NONE, NewTex) then Exit;
  if not ReplaceTexture(NewTex) then
  begin
    SDL_DestroyTexture(NewTex);
    Exit;
  end;

  if ADoCrop then
    Result := Crop(AThreshold)
  else
    Result := True;
end;

function cCHXSDL3Texture.Scale(const AFactor: Double): Boolean;
begin
  Result := Scale(AFactor, AFactor);
end;

function cCHXSDL3Texture.Scale(const AFactorX, AFactorY: Double): Boolean;
var
  WRaw, HRaw: Double;
  NewW, NewH: CInt;
begin
  Result := False;
  if (FSDLRenderer = nil) or (FTexture = nil) or not IsTarget then Exit;
  if (AFactorX <= 0) or (AFactorY <= 0) then
  begin
    SDL_LogWarn(SDL_LOG_CATEGORY_APPLICATION,
      'CHXSDL3Texture: invalid scale factors %.3f, %.3f',
      [AFactorX, AFactorY]);
    Exit;
  end;
  WRaw := GetWidth * AFactorX;
  HRaw := GetHeight * AFactorY;
  if (WRaw < 1) or (HRaw < 1) or (WRaw > High(CInt)) or
    (HRaw > High(CInt)) then
  begin
    SDL_LogWarn(SDL_LOG_CATEGORY_APPLICATION,
      'CHXSDL3Texture: invalid scaled size %.3fx%.3f', [WRaw, HRaw]);
    Exit;
  end;
  NewW := Round(WRaw);
  NewH := Round(HRaw);
  Result := Resize(NewW, NewH);
end;

function cCHXSDL3Texture.Resize(const AWidth, AHeight: CInt): Boolean;
var
  Src, Dst: TSDL_FRect;
  NewTex: PSDL_Texture;
  Zero: TSDL_FPoint;
  TexFormat: TSDL_PixelFormat;
begin
  Result := False;
  if (FSDLRenderer = nil) or (FTexture = nil) or not IsTarget then Exit;
  if (AWidth <= 0) or (AHeight <= 0) then
  begin
    SDL_LogWarn(SDL_LOG_CATEGORY_APPLICATION,
      'CHXSDL3Texture: invalid resize %dx%d', [AWidth, AHeight]);
    Exit;
  end;
  if (AWidth = GetWidth) and (AHeight = GetHeight) then
  begin
    Result := True;
    Exit;
  end;
  Src.Init(0, 0, GetWidth, GetHeight);
  Dst.Init(0, 0, AWidth, AHeight);
  TexFormat := GetFormat;
  if TexFormat = SDL_PIXELFORMAT_UNKNOWN then TexFormat := kDefaultFormat;
  Zero.Init(0, 0);
  if not TransformToNewTexture(AWidth, AHeight, TexFormat, Src, Dst, 0, Zero,
    False, SDL_FLIP_NONE, NewTex) then Exit;
  if not ReplaceTexture(NewTex) then
  begin
    SDL_DestroyTexture(NewTex);
    Exit;
  end;
  Result := True;
end;

function cCHXSDL3Texture.Cut(const X, Y, W, H: CInt): Boolean;
var
  Rect: TSDL_Rect;
begin
  Rect.Init(X, Y, W, H);
  Result := Cut(Rect);
end;

function cCHXSDL3Texture.Cut(const ARect: TSDL_Rect): Boolean;
var
  Src, Dst: TSDL_FRect;
  NewTex: PSDL_Texture;
  Zero: TSDL_FPoint;
  TexFormat: TSDL_PixelFormat;
begin
  Result := False;
  if (FSDLRenderer = nil) or (FTexture = nil) or not IsTarget then Exit;
  if (ARect.w <= 0) or (ARect.h <= 0) or (ARect.x < 0) or
    (ARect.y < 0) or (ARect.x + ARect.w > GetWidth) or
    (ARect.y + ARect.h > GetHeight) then
  begin
    SDL_LogWarn(SDL_LOG_CATEGORY_APPLICATION,
      'CHXSDL3Texture: invalid cut %d,%d %dx%d',
      [ARect.x, ARect.y, ARect.w, ARect.h]);
    Exit;
  end;
  if (ARect.x = 0) and (ARect.y = 0) and (ARect.w = GetWidth) and
    (ARect.h = GetHeight) then
  begin
    Result := True;
    Exit;
  end;
  Src.Init(ARect.x, ARect.y, ARect.w, ARect.h);
  Dst.Init(0, 0, ARect.w, ARect.h);
  TexFormat := GetFormat;
  if TexFormat = SDL_PIXELFORMAT_UNKNOWN then TexFormat := kDefaultFormat;
  Zero.Init(0, 0);
  if not TransformToNewTexture(ARect.w, ARect.h, TexFormat, Src, Dst, 0, Zero,
    False, SDL_FLIP_NONE, NewTex) then Exit;
  if not ReplaceTexture(NewTex) then
  begin
    SDL_DestroyTexture(NewTex);
    Exit;
  end;
  Result := True;
end;

function cCHXSDL3Texture.Crop(const AThreshold: Byte): Boolean;
var
  W, H, X, Y, MinX, MinY, MaxX, MaxY: CInt;
  R, G, B, A: Byte;
  Found: Boolean;
  Surf: cCHXSDL3Surface;
begin
  Result := False;
  if (FSDLRenderer = nil) or (FTexture = nil) or not IsTarget then Exit;
  W := GetWidth;
  H := GetHeight;
  if (W <= 0) or (H <= 0) then Exit;

  Surf := ReadSurface;
  if Surf = nil then Exit;
  try
    if not Surf.IsLoaded then Exit;
    Found := False;
    MinX := W;
    MinY := H;
    MaxX := -1;
    MaxY := -1;
    for Y := 0 to H - 1 do
      for X := 0 to W - 1 do
      begin
        if not Surf.ReadPixel(X, Y, R, G, B, A) then
        begin
          SDL_LogWarn(SDL_LOG_CATEGORY_APPLICATION,
            'CHXSDL3Texture: cannot read pixel at %d,%d', [X, Y]);
          Exit;
        end;
        if A > AThreshold then
        begin
          if X < MinX then MinX := X;
          if Y < MinY then MinY := Y;
          if X > MaxX then MaxX := X;
          if Y > MaxY then MaxY := Y;
          Found := True;
        end;
      end;
  finally
    Surf.Free;
  end;

  if not Found then
  begin
    Result := True;
    Exit;
  end;
  if (MinX = 0) and (MinY = 0) and (MaxX = W - 1) and (MaxY = H - 1) then
  begin
    Result := True;
    Exit;
  end;
  Result := Cut(MinX, MinY, MaxX - MinX + 1, MaxY - MinY + 1);
end;

end.
