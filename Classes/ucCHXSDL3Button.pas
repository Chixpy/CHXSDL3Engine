unit ucCHXSDL3Button;
{< Unit of cCHXSDL3Button class.

  A simple push button component with an optional font caption and an optional
  texture glyph. It tracks the normal, hover, pressed and disabled states from
  mouse and keyboard events and calls `OnClick` when it is activated.

  (C) 2024-2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

interface

uses
  Classes, SysUtils, Math, CTypes,
  SDL3,
  uCHXSDL3TypeHelpers, ucCHXSDL3Renderer, ucCHXSDL3Texture,
  ucaCHXSDL3Component, ucaCHXSDL3Font;

const
  MinSizeButton = 10;

type
  TCHXSDL3ButtonState = (bsNormal, bsHover, bsPressed, bsDisabled);
  {< Visual state of a button.

    `bsDisabled` wins over the rest; `bsPressed` wins over `bsHover`. }

  TCHXSDL3ButtonStyle = record
    BGColor: TSDL_FColor;
    BorderColor: TSDL_FColor;
  end;
  {< Background and border colors for a button state. }

  TCHXSDL3ButtonStyles = array[TCHXSDL3ButtonState] of TCHXSDL3ButtonStyle;

  { cCHXSDL3Button }

  cCHXSDL3Button = class(caCHXSDL3Component)
  private
    FCaption: string;
    FFont: caCHXSDL3Font;
    FGlyph: cCHXSDL3Texture;
    FEnabled: Boolean;
    FHover: Boolean;
    FPressed: Boolean;
    FPressedByKey: Boolean;
    FPadding: CFloat;
    FGap: CFloat;
    FCaptionAlign: TCHXSDL3TextAlign;

    procedure SetCaption(const AValue: string);
    procedure SetFont(const AValue: caCHXSDL3Font);
    procedure SetGlyph(const AValue: cCHXSDL3Texture);
    procedure SetEnabled(const AValue: Boolean);
    procedure SetPadding(const AValue: CFloat);
    procedure SetGap(const AValue: CFloat);
    function GetState: TCHXSDL3ButtonState;
    function PointInside(const X, Y: CFloat): Boolean;
  public
    OnClick: TComponentCB;

    Styles: TCHXSDL3ButtonStyles;
    {< Colors used for each visual state. They are initialized from
        `BGColor`, `BDColor` and `HLColor` in the constructor and can be
        customized per instance. }

    property Caption: string read FCaption write SetCaption;
    property Font: caCHXSDL3Font read FFont write SetFont;
    {< Font used to draw `Caption`. It is not owned by the button. }
    property Glyph: cCHXSDL3Texture read FGlyph write SetGlyph;
    {< Optional glyph drawn before the caption. It is not owned by the
        button. }
    property Enabled: Boolean read FEnabled write SetEnabled;
    property State: TCHXSDL3ButtonState read GetState;
    {< Current visual state, derived from `Enabled` and the mouse/keyboard
        interaction. }
    property Padding: CFloat read FPadding write SetPadding;
    {< Space between the button border and its content. }
    property Gap: CFloat read FGap write SetGap;
    {< Space between the glyph and the caption. }
    property CaptionAlign: TCHXSDL3TextAlign read FCaptionAlign
      write FCaptionAlign;

    constructor Create(const AID: String; const X, Y, W, H: CFloat;
      const AFont: caCHXSDL3Font = nil; const ACaption: string = '';
      const AGlyph: cCHXSDL3Texture = nil);
    destructor Destroy; override;

    procedure AutoSize;
    {< Resize the button to fit its glyph and measured caption, keeping
        `MinSizeButton` as minimum. }

    procedure Setup; override;
    procedure Finish; override;
    procedure Compute(const FrameTime: CUInt32; var ExitProg: Boolean);
      override;
    procedure Draw(const Render: cCHXSDL3Renderer); override;
    procedure HandleEvent(const aEvent: TSDL_Event;
      var Handled, ExitProg: Boolean); override;
  end;

implementation

{ cCHXSDL3Button }

procedure cCHXSDL3Button.SetCaption(const AValue: string);
begin
  FCaption := AValue;
end;

procedure cCHXSDL3Button.SetFont(const AValue: caCHXSDL3Font);
begin
  FFont := AValue;
end;

procedure cCHXSDL3Button.SetGlyph(const AValue: cCHXSDL3Texture);
begin
  FGlyph := AValue;
end;

procedure cCHXSDL3Button.SetEnabled(const AValue: Boolean);
begin
  if FEnabled = AValue then Exit;
  FEnabled := AValue;
  if not FEnabled then
  begin
    FPressed := False;
    FHover := False;
    if Focused then UnsetFocus;
  end;
end;

procedure cCHXSDL3Button.SetPadding(const AValue: CFloat);
begin
  if AValue < 0 then
    FPadding := 0
  else
    FPadding := AValue;
end;

procedure cCHXSDL3Button.SetGap(const AValue: CFloat);
begin
  if AValue < 0 then
    FGap := 0
  else
    FGap := AValue;
end;

function cCHXSDL3Button.GetState: TCHXSDL3ButtonState;
begin
  if not FEnabled then
    Result := bsDisabled
  else if FPressed then
    Result := bsPressed
  else if FHover then
    Result := bsHover
  else
    Result := bsNormal;
end;

function cCHXSDL3Button.PointInside(const X, Y: CFloat): Boolean;
begin
  Result := (X >= Rect.X) and (Y >= Rect.Y) and
    (X < Rect.X + Rect.W) and (Y < Rect.Y + Rect.H);
end;

constructor cCHXSDL3Button.Create(const AID: String; const X, Y, W, H: CFloat;
  const AFont: caCHXSDL3Font; const ACaption: string;
  const AGlyph: cCHXSDL3Texture);
var
  BaseBG, BaseBorder, HoverBorder: TSDL_FColor;
begin
  inherited Create(AID, X, Y, W, H);

  if H < MinSizeButton then
    Rect.H := MinSizeButton; // Min size
  if W < MinSizeButton then
    Rect.W := MinSizeButton; // Min size

  FFont := AFont;
  FCaption := ACaption;
  FGlyph := AGlyph;
  FEnabled := True;
  FHover := False;
  FPressed := False;
  FPressedByKey := False;
  FPadding := 2;
  FGap := 2;
  FCaptionAlign := taCenter;

  // Default styles derived from the base component colors.
  BaseBG := BGColor;
  BaseBorder := BDColor;
  HoverBorder := HLColor;

  Styles[bsNormal].BGColor := BaseBG;
  Styles[bsNormal].BorderColor := BaseBorder;

  Styles[bsHover].BGColor := SDLFColor(
    Min(BaseBG.r + 0.10, 1), Min(BaseBG.g + 0.10, 1),
    Min(BaseBG.b + 0.10, 1), BaseBG.a);
  Styles[bsHover].BorderColor := HoverBorder;

  Styles[bsPressed].BGColor := SDLFColor(
    BaseBG.r * 0.75, BaseBG.g * 0.75, BaseBG.b * 0.75, BaseBG.a);
  Styles[bsPressed].BorderColor := HoverBorder;

  Styles[bsDisabled].BGColor := SDLFColor(0.15, 0.15, 0.15, 1);
  Styles[bsDisabled].BorderColor := SDLFColor(0.35, 0.35, 0.35, 1);
end;

destructor cCHXSDL3Button.Destroy;
begin
  // Font and glyph are not owned.
  inherited Destroy;
end;

procedure cCHXSDL3Button.AutoSize;
var
  TextW, TextH, GlyphW, GlyphH, NewW, NewH: CFloat;
begin
  TextW := 0;
  TextH := 0;
  if (FFont <> nil) and (FCaption <> '') then
  begin
    TextW := FFont.MeasureText(FCaption);
    TextH := FFont.LineHeight;
  end;

  GlyphW := 0;
  GlyphH := 0;
  if (FGlyph <> nil) and FGlyph.IsLoaded then
  begin
    GlyphW := FGlyph.Width;
    GlyphH := FGlyph.Height;
  end;

  NewW := TextW + GlyphW;
  if (TextW > 0) and (GlyphW > 0) then
    NewW := NewW + FGap;
  NewW := NewW + 2 * FPadding;

  if TextH > GlyphH then
    NewH := TextH
  else
    NewH := GlyphH;
  NewH := NewH + 2 * FPadding;

  if NewW < MinSizeButton then
    NewW := MinSizeButton;
  if NewH < MinSizeButton then
    NewH := MinSizeButton;

  Rect.W := NewW;
  Rect.H := NewH;
end;

procedure cCHXSDL3Button.Setup;
begin

end;

procedure cCHXSDL3Button.Finish;
begin

end;

procedure cCHXSDL3Button.Compute(const FrameTime: CUInt32;
  var ExitProg: Boolean);
begin

end;

procedure cCHXSDL3Button.Draw(const Render: cCHXSDL3Renderer);
var
  Style: TCHXSDL3ButtonStyle;
  ContentX, ContentY, ContentW, ContentH: CFloat;
  GlyphW, GlyphH, CaptionY: CFloat;
  OldColor: TSDL_FColor;
begin
  Style := Styles[State];
  if Focused and ((State = bsNormal) or (State = bsHover)) then
    Style.BorderColor := HLColor;

  Render.Rect(Rect, Style.BorderColor, Style.BGColor);

  ContentX := Rect.X + FPadding;
  ContentY := Rect.Y + FPadding;
  ContentW := Rect.W - 2 * FPadding;
  ContentH := Rect.H - 2 * FPadding;
  if (ContentW <= 0) or (ContentH <= 0) then Exit;

  // Glyph on the left, fitted to the available height.
  if (FGlyph <> nil) and FGlyph.IsLoaded and (FGlyph.Width > 0)
    and (FGlyph.Height > 0) then
  begin
    GlyphH := ContentH;
    GlyphW := GlyphH * FGlyph.Width / FGlyph.Height;
    if GlyphW > ContentW then
    begin
      GlyphW := ContentW;
      GlyphH := GlyphW * FGlyph.Height / FGlyph.Width;
    end;
    FGlyph.Draw(ContentX, ContentY + (ContentH - GlyphH) / 2,
      GlyphW, GlyphH, tsmKeepRatio, haCenter, vaMiddle);
    ContentX := ContentX + GlyphW + FGap;
    ContentW := ContentW - GlyphW - FGap;
  end;

  // Caption in the remaining area.
  if (FFont = nil) or (FCaption = '') or (ContentW <= 0) then Exit;
  CaptionY := Rect.Y + (Rect.H - FFont.LineHeight) / 2;
  if CaptionY < Rect.Y then
    CaptionY := Rect.Y;

  OldColor := FFont.Color;
  try
    if State = bsDisabled then
      FFont.Color := SDLFColor(OldColor.r, OldColor.g, OldColor.b,
        OldColor.a * 0.5);
    FFont.RenderDynStrClipped(ContentX, CaptionY, FCaption,
      Trunc(ContentW), FCaptionAlign);
  finally
    FFont.Color := OldColor;
  end;
end;

procedure cCHXSDL3Button.HandleEvent(const aEvent: TSDL_Event;
  var Handled, ExitProg: Boolean);
var
  Inside: Boolean;
begin
  if ExitProg or (not FEnabled) then Exit;

  inherited HandleEvent(aEvent, Handled, ExitProg);
  if ExitProg then Exit;

  case aEvent.type_ of
    SDL_EVENT_MOUSE_MOTION:
    begin
      FHover := PointInside(aEvent.motion.x, aEvent.motion.y);
    end;

    SDL_EVENT_MOUSE_BUTTON_DOWN:
    begin
      if aEvent.button.button <> SDL_BUTTON_LEFT then Exit;
      Inside := PointInside(aEvent.button.x, aEvent.button.y);
      FHover := Inside;
      if Inside then
      begin
        FPressed := True;
        FPressedByKey := False;
        SetFocus;
        Handled := True;
      end;
    end;

    SDL_EVENT_MOUSE_BUTTON_UP:
    begin
      if (aEvent.button.button <> SDL_BUTTON_LEFT) or (not FPressed)
        or FPressedByKey then Exit;
      Inside := PointInside(aEvent.button.x, aEvent.button.y);
      FPressed := False;
      if Inside then
      begin
        if Assigned(OnClick) then OnClick(Self);
        Handled := True;
      end;
    end;

    SDL_EVENT_KEY_DOWN:
    begin
      if (not Focused) or aEvent.key.repeat_ then Exit;
      case aEvent.key.key of
        SDLK_SPACE, SDLK_RETURN, SDLK_KP_ENTER:
        begin
          FPressed := True;
          FPressedByKey := True;
          Handled := True;
        end;
      end;
    end;

    SDL_EVENT_KEY_UP:
    begin
      if (not FPressed) or (not FPressedByKey) then Exit;
      case aEvent.key.key of
        SDLK_SPACE, SDLK_RETURN, SDLK_KP_ENTER:
        begin
          FPressed := False;
          if Focused and Assigned(OnClick) then OnClick(Self);
          Handled := True;
        end;
      end;
    end;
  end;
end;

end.
{< This source is free software; you can redistribute it and/or modify it under
  the terms of the GNU General Public License as published by the Free
  Software Foundation; either version 3 of the License, or (at your option)
  any later version.

  This code is distributed in the hope that it will be useful, but WITHOUT ANY
  WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
  FOR A PARTICULAR PURPOSE.  See the GNU General Public License for more
  details.

  A copy of the GNU General Public License is available on the World Wide Web
  at <http://www.gnu.org/copyleft/gpl.html>. You can also obtain it by writing
  to the Free Software Foundation, Inc., 59 Temple Place - Suite 330, Boston,
  MA 02111-1307, USA.
}
