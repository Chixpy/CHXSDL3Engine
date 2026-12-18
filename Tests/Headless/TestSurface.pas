program TestSurface;
{<
  Non-interactive tests for cCHXSDL3Surface, using CHXTests.

  Temporary BMP files are written to `testsurface_tmp` next to the
  executable and removed at the end.

  (C) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}

uses
  SysUtils, Classes, CTypes, SDL3,
  uCHXSDL3TypeHelpers,
  ucCHXSDL3Surface,
  ucCHXTestGroup, ucCHXTWConsole, ucCHXTWJSON, uCHXTestJSON;

type
  { cSurfaceTests }

  cSurfaceTests = class(cCHXTestGroup)
  private
    FDir: String;
    procedure CheckPixel(const ASurface: cCHXSDL3Surface;
      const X, Y: Integer; const R, G, B, A: Byte; const AMsg: String);
  protected
    procedure DoBeforeStart; override;
    procedure DoAfterEnd; override;
  published
    procedure TestCreate;
    procedure TestInvalidCreate;
    procedure TestFromSDL;
    procedure TestFromPixels;
    procedure TestPixels;
    procedure TestState;
    procedure TestCopy;
    procedure TestFlip;
    procedure TestBlit;
    procedure TestBMP;
    procedure TestUnloaded;
  end;

procedure RemoveDirRecursive(const ADir: String);
var
  SearchRec: TSearchRec;
  Path: String;
begin
  if not DirectoryExists(ADir) then Exit;
  if FindFirst(IncludeTrailingPathDelimiter(ADir) + '*', faAnyFile,
    SearchRec) = 0 then
  begin
    repeat
      if (SearchRec.Name <> '.') and (SearchRec.Name <> '..') then
      begin
        Path := IncludeTrailingPathDelimiter(ADir) + SearchRec.Name;
        if (SearchRec.Attr and faDirectory) <> 0 then
          RemoveDirRecursive(Path)
        else
          DeleteFile(Path);
      end;
    until FindNext(SearchRec) <> 0;
    FindClose(SearchRec);
  end;
  RemoveDir(ADir);
end;

{ cSurfaceTests }

procedure cSurfaceTests.DoBeforeStart;
begin
  inherited DoBeforeStart;

  FDir := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0))) +
    'testsurface_tmp';
  FDir := IncludeTrailingPathDelimiter(FDir);
  RemoveDirRecursive(FDir);
  ForceDirectories(FDir);

  SDL_Init(SDL_INIT_VIDEO);
end;

procedure cSurfaceTests.DoAfterEnd;
begin
  SDL_Quit;
  RemoveDirRecursive(FDir);
  inherited DoAfterEnd;
end;

procedure cSurfaceTests.CheckPixel(const ASurface: cCHXSDL3Surface;
  const X, Y: Integer; const R, G, B, A: Byte; const AMsg: String);
var
  PR, PG, PB, PA: Byte;
begin
  MustTrue(ASurface.ReadPixel(X, Y, PR, PG, PB, PA),
    AMsg + ' (ReadPixel)');
  MustEqual(Int64(PR), Int64(R), AMsg + ' (R)');
  MustEqual(Int64(PG), Int64(G), AMsg + ' (G)');
  MustEqual(Int64(PB), Int64(B), AMsg + ' (B)');
  MustEqual(Int64(PA), Int64(A), AMsg + ' (A)');
end;

procedure cSurfaceTests.TestCreate;
var
  S: cCHXSDL3Surface;
begin
  S := cCHXSDL3Surface.Create(4, 3);
  try
    MustTrue(S.IsLoaded, 'create IsLoaded');
    MustTrue(S.SDLSurface <> nil, 'create SDLSurface');
    MustEqual(Int64(S.Width), 4, 'create Width');
    MustEqual(Int64(S.Height), 3, 'create Height');
    MustEqual(Int64(S.Format), Int64(SDL_PIXELFORMAT_RGBA32),
      'create Format');
    MustTrue(S.Pitch >= 4 * 4, 'create Pitch');
    MustTrue(S.Pixels <> nil, 'create Pixels');
    MustFalse(S.MustLock, 'create MustLock');
    MustEqual(Int64(S.SurfaceFlags) and SDL_SURFACE_PREALLOCATED, 0,
      'create not preallocated');
  finally
    S.Free;
  end;

  S := cCHXSDL3Surface.Create(5, 7, SDL_PIXELFORMAT_ARGB8888);
  try
    MustTrue(S.IsLoaded, 'create custom format IsLoaded');
    MustEqual(Int64(S.Width), 5, 'create custom Width');
    MustEqual(Int64(S.Height), 7, 'create custom Height');
    MustEqual(Int64(S.Format), Int64(SDL_PIXELFORMAT_ARGB8888),
      'create custom Format');
  finally
    S.Free;
  end;

  S := cCHXSDL3Surface.Create(4, 3);
  try
    S.Release;
    MustFalse(S.IsLoaded, 'Release unloads');
    MustTrue(S.SDLSurface = nil, 'Release clears SDLSurface');
    MustEqual(Int64(S.Width), 0, 'Release Width');
    MustEqual(Int64(S.Pitch), 0, 'Release Pitch');
    S.Release; // idempotent
    MustFalse(S.IsLoaded, 'Release twice');
  finally
    S.Free;
  end;
end;

procedure cSurfaceTests.TestInvalidCreate;
var
  S, Base: cCHXSDL3Surface;
  Buf: Pointer;
begin
  S := cCHXSDL3Surface.Create(0, 3);
  try
    MustFalse(S.IsLoaded, 'create zero width');
    MustEqual(Int64(S.Width), 0, 'zero width Width');
    MustEqual(Int64(S.Format), Int64(SDL_PIXELFORMAT_UNKNOWN),
      'zero width Format');
    MustTrue(S.Pixels = nil, 'zero width Pixels');
  finally
    S.Free;
  end;

  S := cCHXSDL3Surface.Create(3, 0);
  try
    MustFalse(S.IsLoaded, 'create zero height');
  finally
    S.Free;
  end;

  S := cCHXSDL3Surface.Create(-2, 3);
  try
    MustFalse(S.IsLoaded, 'create negative width');
  finally
    S.Free;
  end;

  GetMem(Buf, 16);
  try
    FillChar(Buf^, 16, 0);
    S := cCHXSDL3Surface.CreateFromPixels(0, 3, SDL_PIXELFORMAT_RGBA32,
      Buf, 0);
    try
      MustFalse(S.IsLoaded, 'from pixels zero width');
    finally
      S.Free;
    end;
  finally
    FreeMem(Buf);
  end;

  Base := cCHXSDL3Surface.Create(4, 4);
  try
    S := Base.Scale(0, 2);
    try
      MustFalse(S.IsLoaded, 'scale zero width');
    finally
      S.Free;
    end;
    S := Base.Scale(2, -1);
    try
      MustFalse(S.IsLoaded, 'scale negative height');
    finally
      S.Free;
    end;
  finally
    Base.Free;
  end;
end;

procedure cSurfaceTests.TestFromSDL;
var
  Raw: PSDL_Surface;
  W: cCHXSDL3Surface;
begin
  Raw := SDL_CreateSurface(3, 2, SDL_PIXELFORMAT_RGBA32);
  MustTrue(Raw <> nil, 'raw surface created');
  W := cCHXSDL3Surface.CreateFromSDL(Raw, False);
  try
    MustTrue(W.IsLoaded, 'wrap non-owned IsLoaded');
    MustTrue(W.SDLSurface = Raw, 'wrap non-owned pointer');
    MustEqual(Int64(W.Width), 3, 'wrap non-owned Width');
  finally
    W.Free;
  end;
  // The wrapper must not have destroyed the caller's surface.
  MustEqual(Int64(Raw^.w), 3, 'non-owned surface still alive');
  SDL_DestroySurface(Raw);

  Raw := SDL_CreateSurface(2, 2, SDL_PIXELFORMAT_RGBA32);
  MustTrue(Raw <> nil, 'raw surface created for adoption');
  W := cCHXSDL3Surface.CreateFromSDL(Raw);
  try
    MustTrue(W.IsLoaded, 'wrap owned IsLoaded');
    MustTrue(W.SDLSurface = Raw, 'wrap owned pointer');
  finally
    W.Free;
  end;

  W := cCHXSDL3Surface.CreateFromSDL(nil, True);
  try
    MustFalse(W.IsLoaded, 'wrap nil IsLoaded');
    MustTrue(W.SDLSurface = nil, 'wrap nil SDLSurface');
  finally
    W.Free;
  end;
end;

procedure cSurfaceTests.TestFromPixels;
var
  Buf: Pointer;
  W: cCHXSDL3Surface;
begin
  GetMem(Buf, 16);
  try
    FillChar(Buf^, 16, 0);
    W := cCHXSDL3Surface.CreateFromPixels(2, 2, SDL_PIXELFORMAT_RGBA32,
      Buf, 8);
    try
      MustTrue(W.IsLoaded, 'from pixels IsLoaded');
      MustTrue(W.Pixels = Buf, 'from pixels uses buffer');
      MustEqual(Int64(W.Width), 2, 'from pixels Width');
      MustEqual(Int64(W.Height), 2, 'from pixels Height');
      MustEqual(Int64(W.Pitch), 8, 'from pixels Pitch');
      MustTrue(W.WritePixel(0, 0, 255, 0, 0, 255),
        'from pixels WritePixel');
      CheckPixel(W, 0, 0, 255, 0, 0, 255, 'from pixels round trip');
      CheckPixel(W, 1, 1, 0, 0, 0, 0, 'from pixels untouched');
      MustTrue((PByte(Buf)[0] <> 0) or (PByte(Buf)[1] <> 0) or
        (PByte(Buf)[2] <> 0) or (PByte(Buf)[3] <> 0),
        'from pixels writes through buffer');
    finally
      W.Free;
    end;
    // Buffer is caller-owned and still usable after the wrapper is freed.
    PByte(Buf)[0] := 42;
    MustEqual(Int64(PByte(Buf)[0]), 42, 'pixel buffer survives wrapper');
  finally
    FreeMem(Buf);
  end;
end;

procedure cSurfaceTests.TestPixels;
var
  S: cCHXSDL3Surface;
  Col: TSDL_Color;
  Rect: TSDL_Rect;
  PR, PG, PB, PA: Byte;
begin
  S := cCHXSDL3Surface.Create(4, 3);
  try
    Col := SDLColor(10, 20, 30, 40);
    MustTrue(S.Fill(Col), 'Fill');
    CheckPixel(S, 0, 0, 10, 20, 30, 40, 'Fill (0,0)');
    CheckPixel(S, 3, 2, 10, 20, 30, 40, 'Fill (3,2)');

    MustTrue(S.WritePixel(1, 1, 255, 0, 0, 255), 'WritePixel bytes');
    CheckPixel(S, 1, 1, 255, 0, 0, 255, 'WritePixel bytes (1,1)');

    Col := SDLColor(0, 255, 0, 128);
    MustTrue(S.WritePixel(2, 0, Col), 'WritePixel color');
    CheckPixel(S, 2, 0, 0, 255, 0, 128, 'WritePixel color (2,0)');
    MustTrue(S.ReadPixel(2, 0, Col), 'ReadPixel color');
    MustEqual(Int64(Col.r), 0, 'ReadPixel color R');
    MustEqual(Int64(Col.g), 255, 'ReadPixel color G');
    MustEqual(Int64(Col.b), 0, 'ReadPixel color B');
    MustEqual(Int64(Col.a), 128, 'ReadPixel color A');

    Rect.x := 0;
    Rect.y := 0;
    Rect.w := 2;
    Rect.h := 2;
    MustTrue(S.FillRect(Rect, SDLColor(0, 0, 255, 255)),
      'FillRect');
    CheckPixel(S, 0, 0, 0, 0, 255, 255, 'FillRect inside (0,0)');
    CheckPixel(S, 1, 1, 0, 0, 255, 255, 'FillRect inside (1,1)');
    CheckPixel(S, 2, 0, 0, 255, 0, 128, 'FillRect outside (2,0)');
    CheckPixel(S, 3, 2, 10, 20, 30, 40, 'FillRect outside (3,2)');

    MustFalse(S.ReadPixel(4, 0, PR, PG, PB, PA),
      'ReadPixel out of range');
    MustFalse(S.ReadPixel(-1, 0, PR, PG, PB, PA),
      'ReadPixel negative');
    MustFalse(S.WritePixel(0, 3, 1, 1, 1, 1),
      'WritePixel out of range');

    MustEqual(Int64(S.MapRGB(255, 0, 0)),
      Int64(S.MapRGBA(255, 0, 0, 255)), 'MapRGB matches opaque MapRGBA');
    MustNotEqual(Int64(S.MapRGBA(0, 0, 0, 0)),
      Int64(S.MapRGBA(0, 0, 0, 255)), 'MapRGBA keeps alpha');
    MustEqual(Int64(S.MapRGB(SDLColor(1, 2, 3, 99))),
      Int64(S.MapRGB(1, 2, 3)), 'MapRGB color overload');

    MustTrue(S.Lock, 'Lock');
    MustTrue(S.Pixels <> nil, 'Pixels while locked');
    S.Unlock;
  finally
    S.Free;
  end;

  S := cCHXSDL3Surface.Create(2, 2);
  try
    MustTrue(S.Clear(SDLFColor(1, 0, 0, 1)), 'Clear');
    CheckPixel(S, 0, 0, 255, 0, 0, 255, 'Clear (0,0)');
    CheckPixel(S, 1, 1, 255, 0, 0, 255, 'Clear (1,1)');
  finally
    S.Free;
  end;
end;

procedure cSurfaceTests.TestState;
var
  S: cCHXSDL3Surface;
  R, G, B, A: Byte;
  Col: TSDL_Color;
  Mode: TSDL_BlendMode;
  Key: CUInt32;
  Rect, Clip: TSDL_Rect;
begin
  S := cCHXSDL3Surface.Create(4, 3);
  try
    MustTrue(S.SetColorMod(10, 20, 30), 'SetColorMod');
    MustTrue(S.GetColorMod(R, G, B), 'GetColorMod');
    MustEqual(Int64(R), 10, 'GetColorMod R');
    MustEqual(Int64(G), 20, 'GetColorMod G');
    MustEqual(Int64(B), 30, 'GetColorMod B');
    MustTrue(S.GetColorMod(Col), 'GetColorMod color');
    MustEqual(Int64(Col.r), 10, 'GetColorMod color R');
    MustEqual(Int64(Col.a), 255, 'GetColorMod color A');
    MustTrue(S.SetColorMod(SDLColor(4, 5, 6, 7)), 'SetColorMod color');
    MustTrue(S.GetColorMod(R, G, B), 'GetColorMod after color');
    MustEqual(Int64(R), 4, 'SetColorMod color R');
    MustEqual(Int64(G), 5, 'SetColorMod color G');
    MustEqual(Int64(B), 6, 'SetColorMod color B');

    MustTrue(S.SetAlphaMod(128), 'SetAlphaMod');
    MustTrue(S.GetAlphaMod(A), 'GetAlphaMod');
    MustEqual(Int64(A), 128, 'GetAlphaMod value');

    MustTrue(S.SetBlendMode(SDL_BLENDMODE_BLEND), 'SetBlendMode');
    MustTrue(S.GetBlendMode(Mode), 'GetBlendMode');
    MustEqual(Int64(Mode), Int64(SDL_BLENDMODE_BLEND),
      'GetBlendMode value');
    MustTrue(S.SetBlendMode(SDL_BLENDMODE_ADD), 'SetBlendMode add');
    MustTrue(S.GetBlendMode(Mode), 'GetBlendMode add');
    MustEqual(Int64(Mode), Int64(SDL_BLENDMODE_ADD), 'GetBlendMode add');

    MustTrue(S.SetColorKey(SDLColor(10, 20, 30, 0)), 'SetColorKey');
    MustTrue(S.HasColorKey, 'HasColorKey');
    MustTrue(S.GetColorKey(Key), 'GetColorKey');
    MustEqual(Int64(Key), Int64(S.MapRGB(10, 20, 30)),
      'GetColorKey value');
    MustTrue(S.SetColorKey(Key, False), 'disable color key');
    MustFalse(S.HasColorKey, 'no color key');
    MustFalse(S.GetColorKey(Key), 'GetColorKey disabled');
    MustTrue(S.SetColorKey(S.MapRGB(1, 2, 3)), 'SetColorKey mapped');
    MustTrue(S.HasColorKey, 'HasColorKey mapped');
    MustTrue(S.GetColorKey(Key), 'GetColorKey mapped');
    MustEqual(Int64(Key), Int64(S.MapRGB(1, 2, 3)),
      'GetColorKey mapped value');
    MustTrue(S.SetColorKey(Key, False), 'disable mapped color key');

    Rect.x := 1;
    Rect.y := 1;
    Rect.w := 2;
    Rect.h := 1;
    MustTrue(S.SetClipRect(Rect), 'SetClipRect');
    MustTrue(S.GetClipRect(Clip), 'GetClipRect');
    MustEqual(Int64(Clip.x), 1, 'GetClipRect x');
    MustEqual(Int64(Clip.y), 1, 'GetClipRect y');
    MustEqual(Int64(Clip.w), 2, 'GetClipRect w');
    MustEqual(Int64(Clip.h), 1, 'GetClipRect h');

    MustTrue(S.SetClipRect(@Rect), 'SetClipRect pointer');
    MustTrue(S.SetClipRect(nil), 'SetClipRect nil');
    MustTrue(S.GetClipRect(Clip), 'GetClipRect after nil');
    MustEqual(Int64(Clip.x), 0, 'GetClipRect nil x');
    MustEqual(Int64(Clip.y), 0, 'GetClipRect nil y');
    MustEqual(Int64(Clip.w), 4, 'GetClipRect nil w');
    MustEqual(Int64(Clip.h), 3, 'GetClipRect nil h');

    Rect.x := -10;
    Rect.y := -10;
    Rect.w := 5;
    Rect.h := 5;
    MustFalse(S.SetClipRect(Rect), 'SetClipRect outside');
    MustTrue(S.SetClipRect(nil), 'Reset clip after outside');

    MustTrue(S.SetRLE(True), 'SetRLE on');
    MustTrue(S.HasRLE, 'HasRLE on');
    MustTrue(S.SetRLE(False), 'SetRLE off');
    MustFalse(S.HasRLE, 'HasRLE off');
  finally
    S.Free;
  end;

  S := cCHXSDL3Surface.Create(2, 2);
  try
    S.Fill(SDLColor(255, 0, 0, 128));
    MustTrue(S.PremultiplyAlpha(False), 'PremultiplyAlpha');
    MustTrue(S.ReadPixel(0, 0, R, G, B, A), 'PremultiplyAlpha read');
    MustEqual(Int64(A), 128, 'PremultiplyAlpha keeps alpha');
    MustEqual(Int64(G), 0, 'PremultiplyAlpha keeps G');
    MustEqual(Int64(B), 0, 'PremultiplyAlpha keeps B');
    MustTrue((R >= 124) and (R <= 132), 'PremultiplyAlpha scales R');
  finally
    S.Free;
  end;
end;

procedure cSurfaceTests.TestCopy;
var
  S, D, C: cCHXSDL3Surface;
begin
  S := cCHXSDL3Surface.Create(4, 2);
  try
    S.Fill(SDLColor(255, 0, 0, 255));

    D := S.Duplicate;
    try
      MustTrue(D.IsLoaded, 'Duplicate loaded');
      MustEqual(Int64(D.Width), 4, 'Duplicate Width');
      MustEqual(Int64(D.Height), 2, 'Duplicate Height');
      MustEqual(Int64(D.Format), Int64(S.Format), 'Duplicate Format');
      CheckPixel(D, 0, 0, 255, 0, 0, 255, 'Duplicate pixels');
      MustTrue(D.WritePixel(0, 0, 0, 255, 0, 255),
        'Duplicate WritePixel');
      CheckPixel(D, 0, 0, 0, 255, 0, 255, 'Duplicate changed');
      CheckPixel(S, 0, 0, 255, 0, 0, 255, 'Original unchanged');
    finally
      D.Free;
    end;

    C := S.Convert(SDL_PIXELFORMAT_ARGB8888);
    try
      MustTrue(C.IsLoaded, 'Convert loaded');
      MustEqual(Int64(C.Width), 4, 'Convert Width');
      MustEqual(Int64(C.Height), 2, 'Convert Height');
      MustEqual(Int64(C.Format), Int64(SDL_PIXELFORMAT_ARGB8888),
        'Convert Format');
      CheckPixel(C, 3, 1, 255, 0, 0, 255, 'Convert pixels');
    finally
      C.Free;
    end;

    C := S.Scale(8, 4);
    try
      MustTrue(C.IsLoaded, 'Scale loaded');
      MustEqual(Int64(C.Width), 8, 'Scale Width');
      MustEqual(Int64(C.Height), 4, 'Scale Height');
      CheckPixel(C, 0, 0, 255, 0, 0, 255, 'Scale (0,0)');
      CheckPixel(C, 7, 3, 255, 0, 0, 255, 'Scale (7,3)');
    finally
      C.Free;
    end;

    C := S.Scale(8, 4, SDL_SCALEMODE_LINEAR);
    try
      MustTrue(C.IsLoaded, 'Scale linear loaded');
      MustEqual(Int64(C.Width), 8, 'Scale linear Width');
    finally
      C.Free;
    end;

    C := S.Rotate(90);
    try
      MustTrue(C.IsLoaded, 'Rotate loaded');
      MustEqual(Int64(C.Width), 2, 'Rotate Width');
      MustEqual(Int64(C.Height), 4, 'Rotate Height');
      CheckPixel(C, 0, 0, 255, 0, 0, 255, 'Rotate pixel');
    finally
      C.Free;
    end;

    C := S.Rotate(0);
    try
      MustTrue(C.IsLoaded, 'Rotate 0 loaded');
      MustEqual(Int64(C.Width), 4, 'Rotate 0 Width');
      MustEqual(Int64(C.Height), 2, 'Rotate 0 Height');
    finally
      C.Free;
    end;
  finally
    S.Free;
  end;
end;

procedure cSurfaceTests.TestFlip;
var
  S: cCHXSDL3Surface;
begin
  S := cCHXSDL3Surface.Create(2, 2);
  try
    MustTrue(S.WritePixel(0, 0, 255, 0, 0, 255), 'flip write (0,0)');
    MustTrue(S.WritePixel(1, 0, 0, 255, 0, 255), 'flip write (1,0)');
    MustTrue(S.WritePixel(0, 1, 0, 0, 255, 255), 'flip write (0,1)');
    MustTrue(S.WritePixel(1, 1, 255, 255, 255, 255),
      'flip write (1,1)');

    MustTrue(S.Flip(SDL_FLIP_HORIZONTAL), 'Flip horizontal');
    CheckPixel(S, 0, 0, 0, 255, 0, 255, 'Flip H (0,0)');
    CheckPixel(S, 1, 0, 255, 0, 0, 255, 'Flip H (1,0)');
    CheckPixel(S, 0, 1, 255, 255, 255, 255, 'Flip H (0,1)');
    CheckPixel(S, 1, 1, 0, 0, 255, 255, 'Flip H (1,1)');

    MustTrue(S.Flip(SDL_FLIP_VERTICAL), 'Flip vertical');
    CheckPixel(S, 0, 0, 255, 255, 255, 255, 'Flip V (0,0)');
    CheckPixel(S, 1, 0, 0, 0, 255, 255, 'Flip V (1,0)');
    CheckPixel(S, 0, 1, 0, 255, 0, 255, 'Flip V (0,1)');
    CheckPixel(S, 1, 1, 255, 0, 0, 255, 'Flip V (1,1)');
  finally
    S.Free;
  end;
end;

procedure cSurfaceTests.TestBlit;
var
  Src, Dst: cCHXSDL3Surface;
  Rect, Clip: TSDL_Rect;
begin
  Src := cCHXSDL3Surface.Create(2, 2);
  Dst := cCHXSDL3Surface.Create(4, 4);
  try
    Src.Fill(SDLColor(255, 0, 0, 255));

    Dst.Fill(SDLColor(0, 0, 255, 255));
    Rect.x := 1;
    Rect.y := 1;
    Rect.w := 2;
    Rect.h := 2;
    MustTrue(Src.BlitTo(Dst, nil, @Rect), 'BlitTo');
    CheckPixel(Dst, 1, 1, 255, 0, 0, 255, 'BlitTo dest (1,1)');
    CheckPixel(Dst, 2, 2, 255, 0, 0, 255, 'BlitTo dest (2,2)');
    CheckPixel(Dst, 0, 0, 0, 0, 255, 255, 'BlitTo dest (0,0)');
    CheckPixel(Dst, 3, 3, 0, 0, 255, 255, 'BlitTo dest (3,3)');

    Dst.Fill(SDLColor(0, 0, 255, 255));
    Rect.x := 0;
    Rect.y := 0;
    Rect.w := 4;
    Rect.h := 4;
    MustTrue(Src.BlitScaledTo(Dst, nil, @Rect, SDL_SCALEMODE_NEAREST),
      'BlitScaledTo');
    CheckPixel(Dst, 0, 0, 255, 0, 0, 255, 'BlitScaledTo (0,0)');
    CheckPixel(Dst, 3, 3, 255, 0, 0, 255, 'BlitScaledTo (3,3)');

    Dst.Fill(SDLColor(0, 0, 255, 255));
    Clip.x := 0;
    Clip.y := 0;
    Clip.w := 2;
    Clip.h := 2;
    MustTrue(Dst.SetClipRect(Clip), 'Blit clip set');
    Rect.x := 1;
    Rect.y := 1;
    Rect.w := 2;
    Rect.h := 2;
    MustTrue(Src.BlitTo(Dst, nil, @Rect), 'BlitTo clipped');
    CheckPixel(Dst, 1, 1, 255, 0, 0, 255, 'Blit clipped inside');
    CheckPixel(Dst, 2, 2, 0, 0, 255, 255, 'Blit clipped outside');
    MustTrue(Dst.SetClipRect(nil), 'Blit clip reset');

    MustFalse(Src.BlitTo(nil), 'BlitTo nil dest');
    MustFalse(Src.BlitScaledTo(nil), 'BlitScaledTo nil dest');
  finally
    Dst.Free;
    Src.Free;
  end;
end;

procedure cSurfaceTests.TestBMP;
var
  S, L: cCHXSDL3Surface;
  FileName: String;
  PR, PG, PB, PA: Byte;
  BadFile: TStringList;
begin
  FileName := FDir + 'surface.bmp';
  S := cCHXSDL3Surface.Create(3, 2);
  try
    S.Fill(SDLColor(0, 0, 0, 255));
    MustTrue(S.WritePixel(0, 0, 255, 0, 0, 255), 'bmp write red');
    MustTrue(S.WritePixel(2, 1, 0, 255, 0, 255), 'bmp write green');
    MustTrue(S.SaveBMP(FileName), 'SaveBMP');
    MustTrue(FileExists(FileName), 'SaveBMP creates file');
    MustFalse(S.SaveBMP(''), 'SaveBMP empty name');
    MustFalse(S.SaveBMP(FDir + 'missing' + PathDelim + 'x.bmp'),
      'SaveBMP bad directory');
  finally
    S.Free;
  end;

  L := cCHXSDL3Surface.CreateFromFile(FileName);
  try
    MustTrue(L.IsLoaded, 'CreateFromFile loaded');
    MustEqual(Int64(L.Width), 3, 'CreateFromFile Width');
    MustEqual(Int64(L.Height), 2, 'CreateFromFile Height');
    MustTrue(L.ReadPixel(0, 0, PR, PG, PB, PA), 'BMP read (0,0)');
    MustEqual(Int64(PR), 255, 'BMP (0,0) R');
    MustEqual(Int64(PG), 0, 'BMP (0,0) G');
    MustEqual(Int64(PB), 0, 'BMP (0,0) B');
    MustTrue(L.ReadPixel(2, 1, PR, PG, PB, PA), 'BMP read (2,1)');
    MustEqual(Int64(PR), 0, 'BMP (2,1) R');
    MustEqual(Int64(PG), 255, 'BMP (2,1) G');
    MustEqual(Int64(PB), 0, 'BMP (2,1) B');
    MustTrue(L.ReadPixel(1, 0, PR, PG, PB, PA), 'BMP read (1,0)');
    MustEqual(Int64(PR), 0, 'BMP (1,0) R');
    MustEqual(Int64(PG), 0, 'BMP (1,0) G');
    MustEqual(Int64(PB), 0, 'BMP (1,0) B');
  finally
    L.Free;
  end;

  L := cCHXSDL3Surface.CreateFromFile(FDir + 'missing.bmp');
  try
    MustFalse(L.IsLoaded, 'CreateFromFile missing');
  finally
    L.Free;
  end;

  BadFile := TStringList.Create;
  try
    BadFile.Add('not a bitmap');
    BadFile.SaveToFile(FDir + 'corrupt.bmp');
  finally
    BadFile.Free;
  end;
  L := cCHXSDL3Surface.CreateFromFile(FDir + 'corrupt.bmp');
  try
    MustFalse(L.IsLoaded, 'CreateFromFile corrupt');
  finally
    L.Free;
  end;
  DeleteFile(FDir + 'corrupt.bmp');

  L := cCHXSDL3Surface.CreateFromFile('');
  try
    MustFalse(L.IsLoaded, 'CreateFromFile empty name');
  finally
    L.Free;
  end;

  DeleteFile(FileName);
end;

procedure cSurfaceTests.TestUnloaded;
var
  S, Other, D: cCHXSDL3Surface;
  R, G, B, A: Byte;
  Col: TSDL_Color;
  Mode: TSDL_BlendMode;
  Key: CUInt32;
  Rect, Clip: TSDL_Rect;
begin
  Other := cCHXSDL3Surface.Create(2, 2);
  S := cCHXSDL3Surface.CreateFromSDL(nil);
  try
    MustFalse(S.IsLoaded, 'unloaded IsLoaded');
    MustTrue(S.SDLSurface = nil, 'unloaded SDLSurface');
    MustEqual(Int64(S.Width), 0, 'unloaded Width');
    MustEqual(Int64(S.Height), 0, 'unloaded Height');
    MustEqual(Int64(S.Pitch), 0, 'unloaded Pitch');
    MustEqual(Int64(S.Format), Int64(SDL_PIXELFORMAT_UNKNOWN),
      'unloaded Format');
    MustEqual(Int64(S.SurfaceFlags), 0, 'unloaded SurfaceFlags');
    MustTrue(S.Pixels = nil, 'unloaded Pixels');

    MustFalse(S.Lock, 'unloaded Lock');
    S.Unlock;
    MustFalse(S.MustLock, 'unloaded MustLock');
    MustEqual(Int64(S.MapRGB(1, 2, 3)), 0, 'unloaded MapRGB');
    MustEqual(Int64(S.MapRGBA(1, 2, 3, 4)), 0, 'unloaded MapRGBA');
    MustFalse(S.ReadPixel(0, 0, R, G, B, A), 'unloaded ReadPixel');
    MustFalse(S.WritePixel(0, 0, 1, 2, 3, 4),
      'unloaded WritePixel');

    MustFalse(S.SetColorMod(1, 2, 3), 'unloaded SetColorMod');
    MustFalse(S.GetColorMod(R, G, B), 'unloaded GetColorMod');
    Col := SDLColor(0, 0, 0, 0);
    MustFalse(S.GetColorMod(Col), 'unloaded GetColorMod color');
    MustEqual(Int64(Col.a), 255, 'unloaded GetColorMod color A');
    MustFalse(S.SetAlphaMod(10), 'unloaded SetAlphaMod');
    MustFalse(S.GetAlphaMod(A), 'unloaded GetAlphaMod');
    MustFalse(S.SetBlendMode(SDL_BLENDMODE_BLEND),
      'unloaded SetBlendMode');
    MustFalse(S.GetBlendMode(Mode), 'unloaded GetBlendMode');
    MustFalse(S.SetColorKey(SDLColor(1, 2, 3, 255)),
      'unloaded SetColorKey');
    MustFalse(S.GetColorKey(Key), 'unloaded GetColorKey');
    MustFalse(S.HasColorKey, 'unloaded HasColorKey');

    Rect.x := 0;
    Rect.y := 0;
    Rect.w := 1;
    Rect.h := 1;
    MustFalse(S.SetClipRect(Rect), 'unloaded SetClipRect');
    MustFalse(S.SetClipRect(nil), 'unloaded SetClipRect nil');
    MustFalse(S.GetClipRect(Clip), 'unloaded GetClipRect');
    MustFalse(S.SetRLE(True), 'unloaded SetRLE');
    MustFalse(S.HasRLE, 'unloaded HasRLE');
    MustFalse(S.PremultiplyAlpha, 'unloaded PremultiplyAlpha');

    MustFalse(S.Clear(SDLFColor(0, 0, 0, 1)), 'unloaded Clear');
    MustFalse(S.Fill(SDLColor(0, 0, 0, 255)), 'unloaded Fill');
    MustFalse(S.FillRect(Rect, SDLColor(0, 0, 0, 255)),
      'unloaded FillRect');
    MustFalse(S.BlitTo(Other), 'unloaded BlitTo');
    MustFalse(S.BlitScaledTo(Other), 'unloaded BlitScaledTo');
    MustFalse(Other.BlitTo(S), 'loaded BlitTo unloaded');
    MustFalse(S.SaveBMP(FDir + 'unloaded.bmp'), 'unloaded SaveBMP');
    MustFalse(FileExists(FDir + 'unloaded.bmp'),
      'unloaded SaveBMP creates no file');
    MustFalse(S.Flip(SDL_FLIP_HORIZONTAL), 'unloaded Flip');

    D := S.Duplicate;
    try
      MustFalse(D.IsLoaded, 'unloaded Duplicate');
    finally
      D.Free;
    end;
    D := S.Convert(SDL_PIXELFORMAT_ARGB8888);
    try
      MustFalse(D.IsLoaded, 'unloaded Convert');
    finally
      D.Free;
    end;
    D := S.Scale(2, 2);
    try
      MustFalse(D.IsLoaded, 'unloaded Scale');
    finally
      D.Free;
    end;
    D := S.Rotate(90);
    try
      MustFalse(D.IsLoaded, 'unloaded Rotate');
    finally
      D.Free;
    end;
  finally
    S.Free;
    Other.Free;
  end;
end;

var
  MainTest : cSurfaceTests;
  JSONWriter : cCHXTWJSON;

begin
  MainTest := cSurfaceTests.Create('CHXSDL3 surface tests');
  try
    MainTest.AddWriter(cCHXTWConsole);
    AddJSONWriter(MainTest, 'TestSurface', JSONWriter);
    ExitCode := MainTest.RunAllCases;
    CheckJSONSaveError(JSONWriter, ExitCode);
  finally
    MainTest.Free;
  end;
end.
