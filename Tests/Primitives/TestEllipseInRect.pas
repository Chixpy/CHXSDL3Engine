program TestEllipseInRect;
{<
  A simple program with cCHXSDL3Engine for testing Ellipse primitive inside
  a Rect.

  1. Initial test program.
    1. TState changed to TDrawMode and TFillMode.

  (C) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}
uses
  SysUtils, CTypes, SDL3, ucCHXSDL3Engine, uCHXSDL3TypeHelpers;

const
  kDiamStep = 0.25;

  kRenderH = 50;
  kRenderW = kRenderH * 4 div 3;
  kWinScale = 900 div kRenderH;
  kFullScreen = False;
  kRDriver = '';
  kProgVersion = '1.1';

type
  TDrawModeEnum = (dmDefault, dmSubPixel, dmFullPixel, dmAll);
  TFillModeEnum = (fmBorder, fmFilled, fmBorFill, fmAll);

const
  kDrawNames: array[TDrawModeEnum] of String =
    ('Default', 'SubPixel', 'Full Pixel', 'All');
  kFillNames: array[TFillModeEnum] of String =
    ('Border', 'Filled', 'Border + Only Fill', 'All');

type
  { cSDL3Eng }

  cSDL3Eng = class(cCHXSDL3Engine)
  protected
    procedure Setup; override; { It's abstract. }
    procedure Finish; override; { It's abstract. }
    procedure Compute(var ExitProg : Boolean); override; { It's abstract. }
    procedure Draw; override; { It's abstract. }
    procedure HandleEvent(const aEvent : TSDL_Event; var Handled : Boolean;
      var ExitProg : Boolean); override; { It's virtual. }

  public
    ShowHelp : Boolean;
    DrawMode : TDrawModeEnum; sDrawMode : String;
    FillMode : TFillModeEnum; sFillMode : String;
    BorderColor, FillColor : TSDL_FColor;

    CenterX, CenterY: CFloat;
    Rect: TSDL_FRect;

    procedure ChangeDrawMode;
    procedure ChangeFillMode;
    procedure ChangeColors;
    procedure DrawHelp;
  end;

{ cSDL3Eng }

procedure cSDL3Eng.ChangeDrawMode;
begin
  if DrawMode = High(TDrawModeEnum) then
    DrawMode := Low(TDrawModeEnum)
  else
    Inc(DrawMode);

  sDrawMode := kDrawNames[DrawMode];
end;

procedure cSDL3Eng.ChangeFillMode;
begin
  if FillMode = High(TFillModeEnum) then
    FillMode := Low(TFillModeEnum)
  else
    Inc(FillMode);

  sFillMode := kFillNames[FillMode];
end;

procedure cSDL3Eng.ChangeColors;
begin
  BorderColor.Init(Random, Random, Random, Random);
  FillColor.Init(Random, Random, Random, Random);
end;

procedure cSDL3Eng.Setup;
begin
  ShowFrameRate := True; ShowHelp := True;
  DrawMode := High(TDrawModeEnum); ChangeDrawMode;
  FillMode := High(TFillModeEnum); ChangeFillMode;
  ChangeColors;

  CenterX := kRenderW * 0.5;
  CenterY := kRenderH * 0.5;
  // Centered automatically in Compute
  Rect.Init(0, 0, kRenderW * 0.9, kRenderH * 0.8);
end;

procedure cSDL3Eng.Finish;
begin

end;

procedure cSDL3Eng.Compute(var ExitProg : Boolean);
begin
  // We can calculate only when something changed...
  Rect.Init((kRenderW - Rect.W) * 0.5, (kRenderH - Rect.H) * 0.5,
    Rect.W, Rect.H);
end;

procedure cSDL3Eng.Draw;
begin
  Render.Clear(0.05);

  if (FillMode = fmBorder) then
  begin
    Render.SetDrawColor(BorderColor);
    case DrawMode of
      dmDefault : Render.EllipseInRectBorder(Rect);
      dmSubPixel : Render.FPEllipseInRectBorder(Rect);
      dmFullPixel : Render.FPEllipseInRectBorder(Rect);
    otherwise
      Render.EllipseInRectBorder(Rect);
      Render.FPEllipseInRectBorder(Rect);
      Render.FPEllipseInRectBorder(Rect);
    end;
  end;

  if (FillMode = fmFilled) or (FillMode = fmAll) then
  begin
    Render.SetDrawColor(FillColor);
    case DrawMode of
      dmDefault : Render.EllipseInRectFilled(Rect);
      dmSubPixel : Render.FPEllipseInRectFilled(Rect);
      dmFullPixel : Render.FPEllipseInRectFilled(Rect);
    otherwise
      Render.EllipseInRectFilled(Rect);
      Render.FPEllipseInRectFilled(Rect);
      Render.FPEllipseInRectFilled(Rect);
    end;
  end;

  if (FillMode = fmBorFill) or (FillMode = fmAll) then
    case DrawMode of
      dmDefault : Render.EllipseInRect(Rect, BorderColor, FillColor);
      dmSubPixel : Render.FPEllipseInRect(Rect, BorderColor, FillColor);
      dmFullPixel : Render.FPEllipseInRect(Rect, BorderColor, FillColor);
    otherwise
      Render.EllipseInRect(Rect, BorderColor, FillColor);
      Render.FPEllipseInRect(Rect, BorderColor, FillColor);
      Render.FPEllipseInRect(Rect, BorderColor, FillColor);
    end;

  // Reference Rect
  Render.SetDrawColor(1, 1, 1, 0.2);
  Render.RectBorder(Rect);

  if ShowHelp then DrawHelp;
end;

procedure cSDL3Eng.DrawHelp;
begin
  Window.PushRenderSize(Window.WindowWidth div 2, Window.WindowHeight div 2);
  Render.PushDrawColor(1, 0, 1);
  Render.DebugTextF(0, 0, 'Draw: %s | Fill: %s', [sDrawMode, sFillMode]);
  Render.DebugTextF(0, 10, 'DiamX = %.4f DiamY = %.4f', [Rect.W, Rect.H]);
  Render.DebugText(0, 20, '[F1] Toggle help');
  Render.DebugText(0, 30, '[C] Change color');
  Render.DebugText(0, 40, '[M] Change draw mode');
  Render.DebugText(0, 50, '[F] Change fill mode');
  Render.DebugText(0, 60, '[UP] [DOWN] Change diameter X');
  Render.DebugText(0, 70, '[LEFT] [RIGHT] Change diameter Y');
  Render.PopDrawColor;
  Window.PopRenderSize;
end;

procedure cSDL3Eng.HandleEvent(const aEvent : TSDL_Event;
var Handled : Boolean; var ExitProg : Boolean);
begin
  inherited;
  if ExitProg or Handled then Exit;

  case aEvent.type_ of
    SDL_EVENT_KEY_DOWN :
    begin
      Handled := True;
      case aEvent.key.key of
        // ESC, F10, F11, F12 handled by cCHXSDL3Engine

        SDLK_F1 : ShowHelp := not ShowHelp;

        SDLK_C : ChangeColors;

        SDLK_M : ChangeDrawMode;

        SDLK_F : ChangeFillMode;

        SDLK_UP : Rect.Y += kDiamStep;
        SDLK_DOWN : Rect.Y -= kDiamStep;
        SDLK_LEFT : Rect.X -= kDiamStep;
        SDLK_RIGHT : Rect.X += kDiamStep;

        SDLK_Q: ExitProg := True;

      otherwise
        Handled := False;
      end; // case aEvent.key.key of
    end; // SDL_EVENT_KEY_DOWN :
  end; // case aEvent.type_ of
end;

  { Main program }

var
  SDL3Eng : cSDL3Eng;
  ProgName: String;
begin
  ProgName := ExtractFileName(ParamStr(0));
  ChDir(ExtractFilePath(ParamStr(0)));

  // Application metadata
  SDL_SetAppMetadata(PAnsiChar(ProgName), kProgVersion,
    PAnsiChar('com.chixpy.' + ProgName));
  SDL_SetAppMetadataProperty(SDL_PROP_APP_METADATA_CREATOR_STRING, 'Chixpy');
  SDL_SetAppMetadataProperty(SDL_PROP_APP_METADATA_COPYRIGHT_STRING,
    '(C) 2026 Chixpy');
  SDL_SetAppMetadataProperty(SDL_PROP_APP_METADATA_URL_STRING,
    'https://github.com/Chixpy');
  SDL_SetAppMetadataProperty(SDL_PROP_APP_METADATA_TYPE_STRING, 'application');

  SDL3Eng := cSDL3Eng.Create(True, ExtractFileName(ParamStr(0)),
    kRenderW, kRenderH, kWinScale, kFullScreen, kRDriver);
  try
    SDL3Eng.Run;
  finally
    SDL3Eng.Free;
  end;
end.
{
  This source is free software; you can redistribute it and/or modify it under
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
