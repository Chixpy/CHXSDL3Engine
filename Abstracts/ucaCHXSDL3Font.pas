unit ucaCHXSDL3Font;
{< Abstract font interface for CHXSDL3Engine.

  Fonts are the single abstraction used by components and engine code for
  text measurement and dynamic rendering (logical renderer coordinates).

  (C) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

interface

uses
  Classes, SysUtils, CTypes, Math,
  SDL3,
  uCHXSDL3TypeHelpers,
  ucCHXSDL3Renderer;

type
  TCHXSDL3TextAlign = (
    taLeft,
    taCenter,
    taRight
  );

  { caCHXSDL3Font }

  caCHXSDL3Font = class(TPersistent)
  protected
    FRender: cCHXSDL3Renderer;
    function GetLineHeight: Integer; virtual; abstract;
    function GetRenderer: PSDL_Renderer;
    function ColorToByte(const Value: CFloat): Byte;
    function GetSDLColor: TSDL_Color;
    {< Convert the current Color to 8-bit SDL color components. }
    function AlignedTextX(const X: CFloat; const TextWidth, ClipWidth: Integer;
      const Align: TCHXSDL3TextAlign): CFloat;
    {< Left edge of a line of TextWidth aligned inside [X, X + ClipWidth). }
    function BeginClipBox(const X: CFloat; const ClipWidth: Integer;
      out AOldRect: TSDL_Rect; out AOldEnabled: Boolean): Boolean;
    {< Intersect [X, X + ClipWidth) with the current renderer clip and apply
        it. Returns False when the intersection is empty or cannot be applied;
        AOldRect/AOldEnabled then need no restore. }
    procedure EndClipBox(const AOldRect: TSDL_Rect; const AOldEnabled: Boolean);
    {< Restore the renderer clip captured by BeginClipBox. }

  public
    Color: TSDL_FColor;
    property LineHeight: Integer read GetLineHeight;
    {< Line height in pixels for a single line of text. Containers use it to
        center text vertically; render calls take Y as the top of that line
        box. Implementations should read Color on every render call. }
    property Render: cCHXSDL3Renderer read FRender;
    property Renderer: PSDL_Renderer read GetRenderer;

    function MeasureText(const Text: string): Integer; virtual; abstract;
    {< Measure text width for a single line (UTF-8).
        Must return 0 for empty text or an unavailable font. }

    function RenderDynStr(X, Y: CFloat; const Text: string): Integer;
      virtual; abstract;
    {< Render a single line at logical coordinates using the current Color.
        (X, Y) is the top-left of the layout line. Returns the measured width
        (same value as MeasureText for the same text), or 0 when nothing is
        drawn. }

    function RenderDynStrClipped(X, Y: CFloat; const Text: string;
      ClipWidth: Integer; Align: TCHXSDL3TextAlign): Integer;
      virtual; abstract;
    {< Render a single line aligned inside the logical box
        [X, X + ClipWidth). Alignment uses the full measured width of the
        text: taLeft anchors the line at X, taCenter centers it in the box and
        taRight aligns its right edge with X + ClipWidth. Overflow is cropped
        visually to the box without truncating the measured string, preserving
        alignment, and any previous renderer clip state must be restored.
        Returns the full measured width, or 0 when nothing is drawn (empty
        text, unavailable font or ClipWidth <= 0). }

    constructor Create(const ARenderer: cCHXSDL3Renderer;
      const AColor: TSDL_FColor); virtual;
    destructor Destroy; override;
  end;

implementation

{ caCHXSDL3Font }

function caCHXSDL3Font.GetRenderer: PSDL_Renderer;
begin
  if Assigned(FRender) then
    Result := FRender.SDLRenderer
  else
    Result := nil;
end;

function caCHXSDL3Font.ColorToByte(const Value: CFloat): Byte;
begin
  if Value <= 0 then
    Result := 0
  else if Value >= 1 then
    Result := 255
  else
    Result := Round(Value * 255);
end;

function caCHXSDL3Font.GetSDLColor: TSDL_Color;
begin
  Result.r := ColorToByte(Color.r);
  Result.g := ColorToByte(Color.g);
  Result.b := ColorToByte(Color.b);
  Result.a := ColorToByte(Color.a);
end;

function caCHXSDL3Font.AlignedTextX(const X: CFloat;
  const TextWidth, ClipWidth: Integer; const Align: TCHXSDL3TextAlign): CFloat;
begin
  case Align of
    taCenter: Result := X + (ClipWidth - TextWidth) / 2;
    taRight: Result := X + ClipWidth - TextWidth;
  else
    Result := X;
  end;
end;

function caCHXSDL3Font.BeginClipBox(const X: CFloat;
  const ClipWidth: Integer; out AOldRect: TSDL_Rect;
  out AOldEnabled: Boolean): Boolean;
var
  P: PSDL_Renderer;
  CurRect, NewRect: TSDL_Rect;
  LogW, LogH, OutW, OutH: cint;
  Mode: TSDL_RendererLogicalPresentation;
  ReqLeft, ReqRight, CurLeft, CurRight, NewLeft, NewRight: Int64;
begin
  Result := False;
  AOldRect.x := 0;
  AOldRect.y := 0;
  AOldRect.w := 0;
  AOldRect.h := 0;
  AOldEnabled := False;
  P := Renderer;
  if (P = nil) or (ClipWidth <= 0) then Exit;
  // Keep Floor() bounded before converting to integer coordinates.
  if (X < -1.0e9) or (X > 1.0e9) then Exit;

  if SDL_RenderClipEnabled(P) then
  begin
    if not SDL_GetRenderClipRect(P, @AOldRect) then
    begin
      SDL_LogWarn(SDL_LOG_CATEGORY_APPLICATION,
        'Font: cannot query clip rect: %s', [SDL_GetError]);
      Exit;
    end;
    AOldEnabled := True;
    CurRect := AOldRect;
  end
  else
  begin
    if SDL_GetRenderLogicalPresentation(P, @LogW, @LogH, @Mode)
      and (Mode <> SDL_LOGICAL_PRESENTATION_DISABLED)
      and (LogW > 0) and (LogH > 0) then
    begin
      CurRect.x := 0;
      CurRect.y := 0;
      CurRect.w := LogW;
      CurRect.h := LogH;
    end
    else if SDL_GetCurrentRenderOutputSize(P, @OutW, @OutH)
      and (OutW > 0) and (OutH > 0) then
    begin
      CurRect.x := 0;
      CurRect.y := 0;
      CurRect.w := OutW;
      CurRect.h := OutH;
    end
    else
    begin
      SDL_LogWarn(SDL_LOG_CATEGORY_APPLICATION,
        'Font: cannot determine render target bounds: %s', [SDL_GetError]);
      Exit;
    end;
  end;

  ReqLeft := Floor(X);
  ReqRight := ReqLeft + ClipWidth;
  CurLeft := CurRect.x;
  CurRight := CurLeft + CurRect.w;
  NewLeft := ReqLeft;
  if CurLeft > NewLeft then NewLeft := CurLeft;
  NewRight := ReqRight;
  if CurRight < NewRight then NewRight := CurRight;
  if NewRight <= NewLeft then Exit;

  NewRect.x := NewLeft;
  NewRect.y := CurRect.y;
  NewRect.w := NewRight - NewLeft;
  NewRect.h := CurRect.h;
  if not SDL_SetRenderClipRect(P, @NewRect) then
  begin
    SDL_LogWarn(SDL_LOG_CATEGORY_APPLICATION,
      'Font: cannot set clip rect: %s', [SDL_GetError]);
    Exit;
  end;
  Result := True;
end;

procedure caCHXSDL3Font.EndClipBox(const AOldRect: TSDL_Rect;
  const AOldEnabled: Boolean);
var
  P: PSDL_Renderer;
begin
  P := Renderer;
  if P = nil then Exit;
  if AOldEnabled then
  begin
    if not SDL_SetRenderClipRect(P, @AOldRect) then
      SDL_LogWarn(SDL_LOG_CATEGORY_APPLICATION,
        'Font: cannot restore clip rect: %s', [SDL_GetError]);
  end
  else
  begin
    if not SDL_SetRenderClipRect(P, nil) then
      SDL_LogWarn(SDL_LOG_CATEGORY_APPLICATION,
        'Font: cannot clear clip rect: %s', [SDL_GetError]);
  end;
end;

constructor caCHXSDL3Font.Create(const ARenderer: cCHXSDL3Renderer;
  const AColor: TSDL_FColor);
begin
  inherited Create;
  FRender := ARenderer;
  Color := AColor;
end;

destructor caCHXSDL3Font.Destroy;
begin
  inherited Destroy;
end;

end.
