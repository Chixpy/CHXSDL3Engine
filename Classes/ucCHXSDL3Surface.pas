unit ucCHXSDL3Surface;
{< Unit of cCHXSDL3Surface class, a wrapper around SDL3 surfaces.

  `cCHXSDL3Surface` owns a `PSDL_Surface` by default and frees it on
  destruction. Constructors do not raise exceptions: failures are logged with
  `SDL_LogWarn` and `SDL_GetError()`, leaving an unloaded but safe object
  (`IsLoaded = False`). Methods called on an unloaded object fail safely.

  `SDLSurface` exposes the underlying pointer for interoperability with SDL3
  and for creating textures in other wrappers. `CreateFromSDL` with
  `AOwnsSurface = False` wraps an external surface without taking ownership;
  the caller must keep it alive and free it.

  The class mirrors the most common SDL3 surface operations (pixels, color and
  blend state, clipping, filling, blitting, copying and BMP saving). Methods
  that create a derived surface return a new wrapper; on failure that wrapper
  is unloaded instead of nil.

  (C) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

interface

uses
  Classes, SysUtils, CTypes,
  SDL3;

type
  { cCHXSDL3Surface }

  cCHXSDL3Surface = class(TObject)
  private
    FSurface: PSDL_Surface;
    FOwnsSurface: Boolean;
    function GetIsLoaded: Boolean;
    function GetWidth: CInt;
    function GetHeight: CInt;
    function GetPitch: CInt;
    function GetFormat: TSDL_PixelFormat;
    function GetSurfaceFlags: TSDL_SurfaceFlags;
    function GetPixels: Pointer;
    function WrapNew(const ASurface: PSDL_Surface;
      const AOperation: String): cCHXSDL3Surface;

  public
    property SDLSurface: PSDL_Surface read FSurface;
    {< Underlying SDL3 surface pointer, or nil when not loaded. }
    property IsLoaded: Boolean read GetIsLoaded;
    {< True when an SDL3 surface is available. }
    property Width: CInt read GetWidth;
    {< Surface width in pixels, or 0 when not loaded. }
    property Height: CInt read GetHeight;
    {< Surface height in pixels, or 0 when not loaded. }
    property Pitch: CInt read GetPitch;
    {< Bytes between consecutive rows, or 0 when not loaded. }
    property Format: TSDL_PixelFormat read GetFormat;
    {< Surface pixel format, or `SDL_PIXELFORMAT_UNKNOWN` when not loaded. }
    property SurfaceFlags: TSDL_SurfaceFlags read GetSurfaceFlags;
    {< Surface flags, or 0 when not loaded. }
    property Pixels: Pointer read GetPixels;
    {< Raw pixel buffer, or nil when not loaded.

        Lock the surface with `Lock` when `MustLock` is True before accessing
        the buffer, and call `Unlock` afterwards. }

    constructor Create(const AWidth, AHeight: CInt;
      const AFormat: TSDL_PixelFormat = SDL_PIXELFORMAT_RGBA32);
    {< Allocate an empty surface with the given size and pixel format.

      Non-positive dimensions are rejected (SDL accepts zero-sized surfaces
      without pixel memory). Failures are logged and leave an unloaded object
      (`IsLoaded = False`). }
    constructor CreateFromFile(const AFileName: String);
    {< Load a BMP or PNG image with `SDL_LoadSurface`.

      Empty filenames leave an unloaded object without logging. Load errors
      are logged and also leave an unloaded object (`IsLoaded = False`). }
    constructor CreateFromSDL(const ASurface: PSDL_Surface;
      const AOwnsSurface: Boolean = True);
    {< Wrap an existing SDL3 surface.

      When `AOwnsSurface` is True (default) the wrapper adopts the surface
      and destroys it in the destructor. When False, the caller keeps
      ownership and must keep the surface alive until the wrapper is no
      longer used and destroy it afterwards. A nil surface is allowed and
      leaves an unloaded object. }
    constructor CreateFromPixels(const AWidth, AHeight: CInt;
      const AFormat: TSDL_PixelFormat; const APixels: Pointer;
      const APitch: CInt);
    {< Create a surface that uses existing pixel memory.

      No copy is made of the pixel data: the caller must keep it alive while
      the surface is used. The wrapper owns only the SDL3 surface structure
      and destroys it; it never frees the caller's pixel memory. `APitch` is
      the number of bytes between consecutive rows. Non-positive dimensions
      are rejected; failures are logged and leave an unloaded object
      (`IsLoaded = False`). }
    destructor Destroy; override;
    {< Release the owned surface, if any. }

    procedure Release;
    {< Forget the current surface.

      Frees it first when owned; a non-owned surface is just detached and
      remains owned by the caller. }

  {
    Pixels
  }

    function Lock: Boolean;
    {< Lock the surface for direct pixel access.

      Only needed when `MustLock` is True. Returns False when the surface is
      not loaded or SDL cannot lock it. }
    procedure Unlock;
    {< Unlock a surface locked with `Lock`. Does nothing when unloaded. }
    function MustLock: Boolean;
    {< True when the surface must be locked before accessing `Pixels`. }

    function MapRGB(const R, G, B: Byte): CUInt32; overload;
    function MapRGB(const AColor: TSDL_Color): CUInt32; overload;
    {< Map an RGB color to a pixel value for this surface's format. }
    function MapRGBA(const R, G, B, A: Byte): CUInt32; overload;
    function MapRGBA(const AColor: TSDL_Color): CUInt32; overload;
    {< Map an RGBA color to a pixel value for this surface's format. }

    function ReadPixel(const X, Y: CInt;
      out R, G, B, A: Byte): Boolean; overload;
    function ReadPixel(const X, Y: CInt;
      out AColor: TSDL_Color): Boolean; overload;
    {< Read one pixel as 8-bit RGBA components. }
    function WritePixel(const X, Y: CInt;
      const R, G, B, A: Byte): Boolean; overload;
    function WritePixel(const X, Y: CInt;
      const AColor: TSDL_Color): Boolean; overload;
    {< Write one pixel from 8-bit RGBA components. }

  {
    Surface state
  }

    function SetColorMod(const R, G, B: Byte): Boolean; overload;
    function SetColorMod(const AColor: TSDL_Color): Boolean; overload;
    {< Set the color modulation applied to blits. Alpha is ignored. }
    function GetColorMod(out R, G, B: Byte): Boolean; overload;
    function GetColorMod(out AColor: TSDL_Color): Boolean; overload;
    {< Get the color modulation applied to blits.

        The `TSDL_Color` overload sets `AColor.a` to 255 because color
        modulation has no alpha component. }

    function SetAlphaMod(const AAlpha: Byte): Boolean;
    {< Set the alpha modulation applied to blits. }
    function GetAlphaMod(out AAlpha: Byte): Boolean;
    {< Get the alpha modulation applied to blits. }

    function SetBlendMode(const AMode: TSDL_BlendMode): Boolean;
    {< Set the blend mode used for blit operations. }
    function GetBlendMode(out AMode: TSDL_BlendMode): Boolean;
    {< Get the blend mode used for blit operations. }

    function SetColorKey(const AColor: TSDL_Color;
      const AEnabled: Boolean = True): Boolean; overload;
    {< Enable or disable a color key from an RGB color. Alpha is ignored. }
    function SetColorKey(const AKey: CUInt32;
      const AEnabled: Boolean = True): Boolean; overload;
    {< Enable or disable a color key from a mapped pixel value. }
    function GetColorKey(out AKey: CUInt32): Boolean;
    {< Get the current color key as a mapped pixel value. }
    function HasColorKey: Boolean;
    {< True when the surface has a color key. }

    function SetClipRect(const ARect: TSDL_Rect): Boolean; overload;
    function SetClipRect(const ARect: PSDL_Rect): Boolean; overload;
    {< Set the clip rectangle used as blit destination.

        Passing nil (pointer overload) disables clipping. Returns False when
        the rectangle does not intersect the surface or cannot be applied. }
    function GetClipRect(out ARect: TSDL_Rect): Boolean;
    {< Get the current clip rectangle. }

    function SetRLE(const AEnabled: Boolean): Boolean;
    {< Enable or disable RLE acceleration for blits. }
    function HasRLE: Boolean;
    {< True when RLE acceleration is enabled. }
    function PremultiplyAlpha(const ALinear: Boolean = False): Boolean;
    {< Premultiply the surface alpha in place.

      @param(ALinear Multiply alpha in linear space when True.) }

  {
    Drawing, copying and saving
  }

    function Clear(const AColor: TSDL_FColor): Boolean;
    {< Clear the whole surface with a float RGBA color. }
    function Fill(const AColor: TSDL_Color): Boolean;
    {< Fill the whole surface with a color. }
    function FillRect(const ARect: TSDL_Rect;
      const AColor: TSDL_Color): Boolean;
    {< Fill a rectangle with a color. }

    function BlitTo(const ADest: cCHXSDL3Surface;
      const ASrcRect: PSDL_Rect = nil;
      const ADstRect: PSDL_Rect = nil): Boolean;
    {< Blit this surface into another one.

      `nil` rectangles copy the whole source at the destination origin; the
      destination is clipped to its own clip rectangle. }
    function BlitScaledTo(const ADest: cCHXSDL3Surface;
      const ASrcRect: PSDL_Rect = nil;
      const ADstRect: PSDL_Rect = nil;
      const AMode: TSDL_ScaleMode = SDL_SCALEMODE_NEAREST): Boolean;
    {< Blit this surface into another one, scaling to the destination
        rectangle. }

    function SaveBMP(const AFileName: String): Boolean;
    {< Save the surface to a BMP file. Empty filenames and failures return
        False; SDL errors are logged. }

    function Duplicate: cCHXSDL3Surface;
    {< Return an independent copy, or an unloaded wrapper on failure. }
    function Convert(const AFormat: TSDL_PixelFormat): cCHXSDL3Surface;
    {< Return a copy in another pixel format, or an unloaded wrapper on
        failure. }
    function Scale(const AWidth, AHeight: CInt;
      const AMode: TSDL_ScaleMode = SDL_SCALEMODE_NEAREST): cCHXSDL3Surface;
    {< Return a scaled copy, or an unloaded wrapper on failure.

        Non-positive dimensions are rejected. }
    function Rotate(const AAngle: CFloat): cCHXSDL3Surface;
    {< Return a copy rotated clockwise, or an unloaded wrapper on failure.

        Non-multiple-of-90 angles enlarge the result and fill the background
        with the color key, or transparent white if none is set. }
    function Flip(const AFlip: TSDL_FlipMode): Boolean;
    {< Flip the surface in place. }
  end;

implementation

{ cCHXSDL3Surface }

function cCHXSDL3Surface.GetIsLoaded: Boolean;
begin
  Result := FSurface <> nil;
end;

function cCHXSDL3Surface.GetWidth: CInt;
begin
  if FSurface = nil then
    Result := 0
  else
    Result := FSurface^.w;
end;

function cCHXSDL3Surface.GetHeight: CInt;
begin
  if FSurface = nil then
    Result := 0
  else
    Result := FSurface^.h;
end;

function cCHXSDL3Surface.GetPitch: CInt;
begin
  if FSurface = nil then
    Result := 0
  else
    Result := FSurface^.pitch;
end;

function cCHXSDL3Surface.GetFormat: TSDL_PixelFormat;
begin
  if FSurface = nil then
    Result := SDL_PIXELFORMAT_UNKNOWN
  else
    Result := FSurface^.format;
end;

function cCHXSDL3Surface.GetSurfaceFlags: TSDL_SurfaceFlags;
begin
  if FSurface = nil then
    Result := TSDL_SurfaceFlags(0)
  else
    Result := FSurface^.flags;
end;

function cCHXSDL3Surface.GetPixels: Pointer;
begin
  if FSurface = nil then
    Result := nil
  else
    Result := FSurface^.pixels;
end;

function cCHXSDL3Surface.WrapNew(const ASurface: PSDL_Surface;
  const AOperation: String): cCHXSDL3Surface;
var
  Operation: AnsiString;
begin
  if ASurface = nil then
  begin
    Operation := AnsiString(AOperation);
    SDL_LogWarn(SDL_LOG_CATEGORY_APPLICATION,
      'CHXSDL3Surface: %s failed: %s',
      [PAnsiChar(Operation), SDL_GetError]);
  end;
  Result := cCHXSDL3Surface.CreateFromSDL(ASurface, True);
end;

constructor cCHXSDL3Surface.Create(const AWidth, AHeight: CInt;
  const AFormat: TSDL_PixelFormat);
begin
  inherited Create;
  FSurface := nil;
  FOwnsSurface := False;

  if (AWidth <= 0) or (AHeight <= 0) then
  begin
    SDL_LogWarn(SDL_LOG_CATEGORY_APPLICATION,
      'CHXSDL3Surface: invalid size %dx%d', [AWidth, AHeight]);
    Exit;
  end;

  FSurface := SDL_CreateSurface(AWidth, AHeight, AFormat);
  if FSurface = nil then
  begin
    SDL_LogWarn(SDL_LOG_CATEGORY_APPLICATION,
      'CHXSDL3Surface: cannot create %dx%d surface: %s',
      [AWidth, AHeight, SDL_GetError]);
    Exit;
  end;
  FOwnsSurface := True;
end;

constructor cCHXSDL3Surface.CreateFromFile(const AFileName: String);
var
  FileName: AnsiString;
begin
  inherited Create;
  FSurface := nil;
  FOwnsSurface := False;

  if AFileName = '' then Exit;
  FileName := AnsiString(AFileName);
  FSurface := SDL_LoadSurface(PAnsiChar(FileName));
  if FSurface = nil then
  begin
    SDL_LogWarn(SDL_LOG_CATEGORY_APPLICATION,
      'CHXSDL3Surface: cannot load "%s": %s',
      [PAnsiChar(FileName), SDL_GetError]);
    Exit;
  end;
  FOwnsSurface := True;
end;

constructor cCHXSDL3Surface.CreateFromSDL(const ASurface: PSDL_Surface;
  const AOwnsSurface: Boolean);
begin
  inherited Create;
  FSurface := ASurface;
  FOwnsSurface := (ASurface <> nil) and AOwnsSurface;
end;

constructor cCHXSDL3Surface.CreateFromPixels(const AWidth, AHeight: CInt;
  const AFormat: TSDL_PixelFormat; const APixels: Pointer;
  const APitch: CInt);
begin
  inherited Create;
  FSurface := nil;
  FOwnsSurface := False;

  if (AWidth <= 0) or (AHeight <= 0) then
  begin
    SDL_LogWarn(SDL_LOG_CATEGORY_APPLICATION,
      'CHXSDL3Surface: invalid size %dx%d', [AWidth, AHeight]);
    Exit;
  end;

  FSurface := SDL_CreateSurfaceFrom(AWidth, AHeight, AFormat, APixels,
    APitch);
  if FSurface = nil then
  begin
    SDL_LogWarn(SDL_LOG_CATEGORY_APPLICATION,
      'CHXSDL3Surface: cannot create %dx%d surface from pixels: %s',
      [AWidth, AHeight, SDL_GetError]);
    Exit;
  end;
  FOwnsSurface := True;
end;

destructor cCHXSDL3Surface.Destroy;
begin
  Release;
  inherited Destroy;
end;

procedure cCHXSDL3Surface.Release;
begin
  if (FSurface <> nil) and FOwnsSurface then
    SDL_DestroySurface(FSurface);
  FSurface := nil;
  FOwnsSurface := False;
end;

{ Pixels }

function cCHXSDL3Surface.Lock: Boolean;
begin
  Result := False;
  if FSurface = nil then Exit;
  Result := SDL_LockSurface(FSurface);
end;

procedure cCHXSDL3Surface.Unlock;
begin
  if FSurface <> nil then
    SDL_UnlockSurface(FSurface);
end;

function cCHXSDL3Surface.MustLock: Boolean;
begin
  Result := (FSurface <> nil) and SDL_MUSTLOCK(FSurface);
end;

function cCHXSDL3Surface.MapRGB(const R, G, B: Byte): CUInt32;
begin
  Result := 0;
  if FSurface = nil then Exit;
  Result := SDL_MapSurfaceRGB(FSurface, R, G, B);
end;

function cCHXSDL3Surface.MapRGB(const AColor: TSDL_Color): CUInt32;
begin
  Result := MapRGB(AColor.r, AColor.g, AColor.b);
end;

function cCHXSDL3Surface.MapRGBA(const R, G, B, A: Byte): CUInt32;
begin
  Result := 0;
  if FSurface = nil then Exit;
  Result := SDL_MapSurfaceRGBA(FSurface, R, G, B, A);
end;

function cCHXSDL3Surface.MapRGBA(const AColor: TSDL_Color): CUInt32;
begin
  Result := MapRGBA(AColor.r, AColor.g, AColor.b, AColor.a);
end;

function cCHXSDL3Surface.ReadPixel(const X, Y: CInt;
  out R, G, B, A: Byte): Boolean;
begin
  R := 0;
  G := 0;
  B := 0;
  A := 0;
  Result := False;
  if FSurface = nil then Exit;
  Result := SDL_ReadSurfacePixel(FSurface, X, Y, @R, @G, @B, @A);
end;

function cCHXSDL3Surface.ReadPixel(const X, Y: CInt;
  out AColor: TSDL_Color): Boolean;
begin
  Result := ReadPixel(X, Y, AColor.r, AColor.g, AColor.b, AColor.a);
end;

function cCHXSDL3Surface.WritePixel(const X, Y: CInt;
  const R, G, B, A: Byte): Boolean;
begin
  Result := False;
  if FSurface = nil then Exit;
  Result := SDL_WriteSurfacePixel(FSurface, X, Y, R, G, B, A);
end;

function cCHXSDL3Surface.WritePixel(const X, Y: CInt;
  const AColor: TSDL_Color): Boolean;
begin
  Result := WritePixel(X, Y, AColor.r, AColor.g, AColor.b, AColor.a);
end;

{ Surface state }

function cCHXSDL3Surface.SetColorMod(const R, G, B: Byte): Boolean;
begin
  Result := False;
  if FSurface = nil then Exit;
  Result := SDL_SetSurfaceColorMod(FSurface, R, G, B);
end;

function cCHXSDL3Surface.SetColorMod(const AColor: TSDL_Color): Boolean;
begin
  Result := SetColorMod(AColor.r, AColor.g, AColor.b);
end;

function cCHXSDL3Surface.GetColorMod(out R, G, B: Byte): Boolean;
begin
  R := 0;
  G := 0;
  B := 0;
  Result := False;
  if FSurface = nil then Exit;
  Result := SDL_GetSurfaceColorMod(FSurface, @R, @G, @B);
end;

function cCHXSDL3Surface.GetColorMod(out AColor: TSDL_Color): Boolean;
begin
  Result := GetColorMod(AColor.r, AColor.g, AColor.b);
  AColor.a := 255;
end;

function cCHXSDL3Surface.SetAlphaMod(const AAlpha: Byte): Boolean;
begin
  Result := False;
  if FSurface = nil then Exit;
  Result := SDL_SetSurfaceAlphaMod(FSurface, AAlpha);
end;

function cCHXSDL3Surface.GetAlphaMod(out AAlpha: Byte): Boolean;
begin
  AAlpha := 0;
  Result := False;
  if FSurface = nil then Exit;
  Result := SDL_GetSurfaceAlphaMod(FSurface, @AAlpha);
end;

function cCHXSDL3Surface.SetBlendMode(const AMode: TSDL_BlendMode): Boolean;
begin
  Result := False;
  if FSurface = nil then Exit;
  Result := SDL_SetSurfaceBlendMode(FSurface, AMode);
end;

function cCHXSDL3Surface.GetBlendMode(out AMode: TSDL_BlendMode): Boolean;
begin
  AMode := SDL_BLENDMODE_NONE;
  Result := False;
  if FSurface = nil then Exit;
  Result := SDL_GetSurfaceBlendMode(FSurface, @AMode);
end;

function cCHXSDL3Surface.SetColorKey(const AColor: TSDL_Color;
  const AEnabled: Boolean): Boolean;
begin
  Result := SetColorKey(MapRGB(AColor), AEnabled);
end;

function cCHXSDL3Surface.SetColorKey(const AKey: CUInt32;
  const AEnabled: Boolean): Boolean;
begin
  Result := False;
  if FSurface = nil then Exit;
  Result := SDL_SetSurfaceColorKey(FSurface, AEnabled, AKey);
end;

function cCHXSDL3Surface.GetColorKey(out AKey: CUInt32): Boolean;
begin
  AKey := 0;
  Result := False;
  if FSurface = nil then Exit;
  Result := SDL_GetSurfaceColorKey(FSurface, @AKey);
end;

function cCHXSDL3Surface.HasColorKey: Boolean;
begin
  Result := (FSurface <> nil) and SDL_SurfaceHasColorKey(FSurface);
end;

function cCHXSDL3Surface.SetClipRect(const ARect: TSDL_Rect): Boolean;
var
  Rect: TSDL_Rect;
begin
  Result := False;
  if FSurface = nil then Exit;
  Rect := ARect;
  Result := SDL_SetSurfaceClipRect(FSurface, @Rect);
end;

function cCHXSDL3Surface.SetClipRect(const ARect: PSDL_Rect): Boolean;
begin
  Result := False;
  if FSurface = nil then Exit;
  Result := SDL_SetSurfaceClipRect(FSurface, ARect);
end;

function cCHXSDL3Surface.GetClipRect(out ARect: TSDL_Rect): Boolean;
begin
  ARect.x := 0;
  ARect.y := 0;
  ARect.w := 0;
  ARect.h := 0;
  Result := False;
  if FSurface = nil then Exit;
  Result := SDL_GetSurfaceClipRect(FSurface, @ARect);
end;

function cCHXSDL3Surface.SetRLE(const AEnabled: Boolean): Boolean;
begin
  Result := False;
  if FSurface = nil then Exit;
  Result := SDL_SetSurfaceRLE(FSurface, AEnabled);
end;

function cCHXSDL3Surface.HasRLE: Boolean;
begin
  Result := (FSurface <> nil) and SDL_SurfaceHasRLE(FSurface);
end;

function cCHXSDL3Surface.PremultiplyAlpha(const ALinear: Boolean): Boolean;
begin
  Result := False;
  if FSurface = nil then Exit;
  Result := SDL_PremultiplySurfaceAlpha(FSurface, ALinear);
end;

{ Drawing, copying and saving }

function cCHXSDL3Surface.Clear(const AColor: TSDL_FColor): Boolean;
begin
  Result := False;
  if FSurface = nil then Exit;
  Result := SDL_ClearSurface(FSurface, AColor.r, AColor.g, AColor.b,
    AColor.a);
end;

function cCHXSDL3Surface.Fill(const AColor: TSDL_Color): Boolean;
begin
  Result := False;
  if FSurface = nil then Exit;
  Result := SDL_FillSurfaceRect(FSurface, nil, MapRGBA(AColor));
end;

function cCHXSDL3Surface.FillRect(const ARect: TSDL_Rect;
  const AColor: TSDL_Color): Boolean;
var
  Rect: TSDL_Rect;
begin
  Result := False;
  if FSurface = nil then Exit;
  Rect := ARect;
  Result := SDL_FillSurfaceRect(FSurface, @Rect, MapRGBA(AColor));
end;

function cCHXSDL3Surface.BlitTo(const ADest: cCHXSDL3Surface;
  const ASrcRect: PSDL_Rect; const ADstRect: PSDL_Rect): Boolean;
begin
  Result := False;
  if (FSurface = nil) or (ADest = nil) or (ADest.SDLSurface = nil) then Exit;
  Result := SDL_BlitSurface(FSurface, ASrcRect, ADest.SDLSurface,
    ADstRect);
end;

function cCHXSDL3Surface.BlitScaledTo(const ADest: cCHXSDL3Surface;
  const ASrcRect: PSDL_Rect; const ADstRect: PSDL_Rect;
  const AMode: TSDL_ScaleMode): Boolean;
begin
  Result := False;
  if (FSurface = nil) or (ADest = nil) or (ADest.SDLSurface = nil) then Exit;
  Result := SDL_BlitSurfaceScaled(FSurface, ASrcRect, ADest.SDLSurface,
    ADstRect, AMode);
end;

function cCHXSDL3Surface.SaveBMP(const AFileName: String): Boolean;
var
  FileName: AnsiString;
begin
  Result := False;
  if (FSurface = nil) or (AFileName = '') then Exit;
  FileName := AnsiString(AFileName);
  Result := SDL_SaveBMP(FSurface, PAnsiChar(FileName));
  if not Result then
    SDL_LogWarn(SDL_LOG_CATEGORY_APPLICATION,
      'CHXSDL3Surface: cannot save "%s": %s',
      [PAnsiChar(FileName), SDL_GetError]);
end;

function cCHXSDL3Surface.Duplicate: cCHXSDL3Surface;
begin
  if FSurface = nil then
  begin
    Result := cCHXSDL3Surface.CreateFromSDL(nil, False);
    Exit;
  end;
  Result := WrapNew(SDL_DuplicateSurface(FSurface), 'Duplicate');
end;

function cCHXSDL3Surface.Convert(
  const AFormat: TSDL_PixelFormat): cCHXSDL3Surface;
begin
  if FSurface = nil then
  begin
    Result := cCHXSDL3Surface.CreateFromSDL(nil, False);
    Exit;
  end;
  Result := WrapNew(SDL_ConvertSurface(FSurface, AFormat), 'Convert');
end;

function cCHXSDL3Surface.Scale(const AWidth, AHeight: CInt;
  const AMode: TSDL_ScaleMode): cCHXSDL3Surface;
begin
  if (AWidth <= 0) or (AHeight <= 0) then
  begin
    SDL_LogWarn(SDL_LOG_CATEGORY_APPLICATION,
      'CHXSDL3Surface: invalid scale size %dx%d', [AWidth, AHeight]);
    Result := cCHXSDL3Surface.CreateFromSDL(nil, False);
    Exit;
  end;
  if FSurface = nil then
  begin
    Result := cCHXSDL3Surface.CreateFromSDL(nil, False);
    Exit;
  end;
  Result := WrapNew(SDL_ScaleSurface(FSurface, AWidth, AHeight, AMode),
    'Scale');
end;

function cCHXSDL3Surface.Rotate(const AAngle: CFloat): cCHXSDL3Surface;
begin
  if FSurface = nil then
  begin
    Result := cCHXSDL3Surface.CreateFromSDL(nil, False);
    Exit;
  end;
  Result := WrapNew(SDL_RotateSurface(FSurface, AAngle), 'Rotate');
end;

function cCHXSDL3Surface.Flip(const AFlip: TSDL_FlipMode): Boolean;
begin
  Result := False;
  if FSurface = nil then Exit;
  Result := SDL_FlipSurface(FSurface, AFlip);
end;

end.
