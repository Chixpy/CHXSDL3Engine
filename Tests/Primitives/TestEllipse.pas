program TestEllipse;
{<
  A simple program with cCHXSDL3Engine for visually comparing Ellipse
  primitives.

  (C) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}
uses
  SysUtils, CTypes, SDL3, ucCHXSDL3Engine, uCHXSDL3TypeHelpers;

const
  kProgVersion = '1.2';
  kRenderH = 50;
  kRenderW = kRenderH * 4 div 3;
  kWinScale = 900 div kRenderH;
  kFullScreen = False;
  kRDriver = '';

  kLenStep = 0.25;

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

    CenterX, CenterY, RadiusX, RadiusY : CFloat;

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
  RadiusX := kRenderW * 0.4;
  RadiusY := kRenderH * 0.3;
end;

procedure cSDL3Eng.Finish;
begin

end;

procedure cSDL3Eng.Compute(var ExitProg : Boolean);
begin

end;

procedure cSDL3Eng.Draw;
begin
  Render.Clear(0.05);

  if (FillMode = fmBorder) then
  begin
    Render.SetDrawColor(BorderColor);
    case DrawMode of
      dmDefault : Render.EllipseBorder(CenterX, CenterY, RadiusX, RadiusY);
      dmSubPixel : Render.FPEllipseBorder(CenterX, CenterY, RadiusX, RadiusY);
      dmFullPixel : Render.FPEllipseBorder(CenterX, CenterY, RadiusX, RadiusY);
    otherwise
      Render.EllipseBorder(CenterX, CenterY, RadiusX, RadiusY);
      Render.FPEllipseBorder(CenterX, CenterY, RadiusX, RadiusY);
      Render.FPEllipseBorder(CenterX, CenterY, RadiusX, RadiusY);
    end;
  end;

  if (FillMode = fmFilled) or (FillMode = fmAll) then
  begin
    Render.SetDrawColor(FillColor);
    case DrawMode of
      dmDefault : Render.EllipseFilled(CenterX, CenterY, RadiusX, RadiusY);
      dmSubPixel : Render.FPEllipseFilled(CenterX, CenterY, RadiusX, RadiusY);
      dmFullPixel : Render.FPEllipseFilled(CenterX, CenterY, RadiusX, RadiusY);
    otherwise
      Render.EllipseFilled(CenterX, CenterY, RadiusX, RadiusY);
      Render.FPEllipseFilled(CenterX, CenterY, RadiusX, RadiusY);
      Render.FPEllipseFilled(CenterX, CenterY, RadiusX, RadiusY);
    end;
  end;

  if (FillMode = fmBorFill) or (FillMode = fmAll) then
    case DrawMode of
      dmDefault : Render.Ellipse(CenterX, CenterY, RadiusX, RadiusY,
        BorderColor, FillColor);
      dmSubPixel : Render.FPEllipse(CenterX, CenterY, RadiusX, RadiusY,
        BorderColor, FillColor);
      dmFullPixel : Render.FPEllipse(CenterX, CenterY, RadiusX, RadiusY,
        BorderColor, FillColor);
    otherwise
      Render.Ellipse(CenterX, CenterY, RadiusX, RadiusY,
        BorderColor, FillColor);
      Render.FPEllipse(CenterX, CenterY, RadiusX, RadiusY,
        BorderColor, FillColor);
      Render.FPEllipse(CenterX, CenterY, RadiusX, RadiusY,
        BorderColor, FillColor);
    end;

  if ShowHelp then DrawHelp;
end;

procedure cSDL3Eng.DrawHelp;
begin
  Window.PushRenderSize(Window.WindowWidth div 2, Window.WindowHeight div 2);
  Render.PushDrawColor(1, 0, 1);
  Render.DebugTextF(0, 0, 'Draw: %s | Fill: %s', [sDrawMode, sFillMode]);
  Render.DebugTextF(0, 10, 'Radius X: %.4f Y: %.4f',
    [RadiusX, RadiusY]);
  Render.DebugText(0, 20, '[F1] Toggle help');
  Render.DebugText(0, 30, '[C] Change color');
  Render.DebugText(0, 40, '[M] Change draw mode');
  Render.DebugText(0, 50, '[F] Change fill mode');
  Render.DebugText(0, 60, '[UP] [DOWN] Change radius Y');
  Render.DebugText(0, 70, '[LEFT] [RIGHT] Change radius X');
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

        SDLK_UP : RadiusY += kLenStep;
        SDLK_DOWN : RadiusY -= kLenStep;
        SDLK_LEFT : RadiusX -= kLenStep;
        SDLK_RIGHT : RadiusX += kLenStep;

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
  ProgName : String;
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
