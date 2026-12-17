unit ucCHXSDL3FontDebug;
{< Debug font wrapper using SDL_RenderDebugText (fixed 8x8 glyphs).

  (C) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

interface

uses
  Classes, SysUtils, CTypes, fgl,
  SDL3,
  uCHXSDL3TypeHelpers,
  ucaCHXSDL3Font,
  ucCHXSDL3Renderer;

const
  CHXSDL3DebugFontCharW = 8;
  CHXSDL3DebugFontCharH = 8;

type
  cSDL3FontList = specialize TFPGObjectList<caCHXSDL3Font>;

  { cCHXSDL3FontDebug }

  cCHXSDL3FontDebug = class(caCHXSDL3Font)
  protected
    function GetLineHeight: Integer; override;
    function UTF8CharCount(const S: string): Integer;

  public
    function MeasureText(const Text: string): Integer; override;
    function RenderDynStr(X, Y: CFloat; const Text: string): Integer; override;
    function RenderDynStrClipped(X, Y: CFloat; const Text: string;
      ClipWidth: Integer; Align: TCHXSDL3TextAlign): Integer; override;

    constructor Create(const ARenderer: cCHXSDL3Renderer;
      const AColor: TSDL_FColor); override;
    destructor Destroy; override;
  end;

implementation

{ cCHXSDL3FontDebug }

function cCHXSDL3FontDebug.UTF8CharCount(const S: string): Integer;
var
  i: Integer;
begin
  Result := 0;
  i := 1;
  while i <= Length(S) do
  begin
    Inc(Result);
    // Skip UTF-8 continuation bytes (10xxxxxx)
    Inc(i);
    while (i <= Length(S)) and ((Ord(S[i]) and $C0) = $80) do
      Inc(i);
  end;
end;

function cCHXSDL3FontDebug.GetLineHeight: Integer;
begin
  Result := CHXSDL3DebugFontCharH;
end;

function cCHXSDL3FontDebug.MeasureText(const Text: string): Integer;
begin
  Result := UTF8CharCount(Text) * CHXSDL3DebugFontCharW;
end;

function cCHXSDL3FontDebug.RenderDynStr(X, Y: CFloat; const Text: string): Integer;
begin
  Result := 0;
  if (FRender = nil) or (Text = '') then Exit;

  Result := MeasureText(Text);
  if Result <= 0 then Exit;

  // Set draw color from font color before drawing debug text
  FRender.SetDrawColor(Color);
  FRender.DebugText(X, Y, Text);
end;

function cCHXSDL3FontDebug.RenderDynStrClipped(X, Y: CFloat;
  const Text: string; ClipWidth: Integer; Align: TCHXSDL3TextAlign): Integer;
var
  TotalW: Integer;
  DrawX: CFloat;
  OldClipRect: TSDL_Rect;
  OldClipEnabled: Boolean;
begin
  Result := 0;
  if (FRender = nil) or (Text = '') or (ClipWidth <= 0) then Exit;

  TotalW := MeasureText(Text);
  if TotalW <= 0 then Exit;
  DrawX := AlignedTextX(X, TotalW, ClipWidth, Align);
  if not BeginClipBox(X, ClipWidth, OldClipRect, OldClipEnabled) then
  begin
    Result := TotalW;
    Exit;
  end;

  try
    RenderDynStr(DrawX, Y, Text);
  finally
    EndClipBox(OldClipRect, OldClipEnabled);
  end;
  Result := TotalW;
end;

constructor cCHXSDL3FontDebug.Create(const ARenderer: cCHXSDL3Renderer;
  const AColor: TSDL_FColor);
begin
  inherited Create(ARenderer, AColor);
end;

destructor cCHXSDL3FontDebug.Destroy;
begin
  inherited Destroy;
end;

end.
