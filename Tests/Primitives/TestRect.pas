program TestRect;
{<
  A simple program with cCHXSDL3Engine for testing Rect primitive.

  Note: FPRect rounds opposite edges after X/Y are centered. Therefore a
  centered W=2.99/H=3.01 can produce 2x4 even though round(W)=round(H)=3:
  X and X+W (Y and Y+H) are rounded separately.

  (C) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}
uses
  SysUtils, CTypes, SDL3, ucCHXSDL3Engine, uCHXSDL3TypeHelpers;

const
  kProgVersion = '1.3';

  // kRenderH = 10;
  // kRenderW = kRenderH * 4 div 3;
  // kWinScale = 900 div kRenderH;
  kRenderH = 300;
  kRenderW = 300;
  kWinScale = 1;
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

    aRect : TSDL_FRect;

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

  aRect.Init(100,100,99,99);
  // aRect.W := RoundFloat(kRenderW * 0.8);
  // aRect.H := RoundFloat(kRenderH * 0.7);
end;

procedure cSDL3Eng.Finish;
begin

end;

procedure cSDL3Eng.Compute(var ExitProg : Boolean);
begin
  // aRect.X := (kRenderW - aRect.W) * 0.5;
  // aRect.Y := (kRenderH - aRect.H) * 0.5;
end;

procedure cSDL3Eng.Draw;
begin
  Render.Clear(0.2);

  if (FillMode = fmBorder) then
  begin
    Render.SetDrawColor(BorderColor);
    case DrawMode of
      dmDefault : Render.RectBorder(aRect);
      dmSubPixel : Render.SPRectBorder(aRect);
      dmFullPixel : Render.FPRectBorder(aRect);
    otherwise
      Render.RectBorder(aRect);
      Render.SPRectBorder(aRect);
      Render.FPRectBorder(aRect);
    end;
  end;

  if (FillMode = fmFilled) or (FillMode = fmAll) then
  begin
    Render.SetDrawColor(FillColor);
    case DrawMode of
      dmDefault : Render.RectFilled(aRect);
      dmSubPixel : Render.SPRectFilled(aRect);
      dmFullPixel : Render.FPRectFilled(aRect);
    otherwise
      Render.RectFilled(aRect);
      Render.SPRectFilled(aRect);
      Render.FPRectFilled(aRect);
    end;
  end;

  if (FillMode = fmBorFill) or (FillMode = fmAll) then
    case DrawMode of
      dmDefault : Render.Rect(aRect, BorderColor, FillColor);
      dmSubPixel : Render.SPRect(aRect, BorderColor, FillColor);
      dmFullPixel : Render.FPRect(aRect, BorderColor, FillColor);
    otherwise
      Render.Rect(aRect, BorderColor, FillColor);
      Render.SPRect(aRect, BorderColor, FillColor);
      Render.FPRect(aRect, BorderColor, FillColor);
    end;

  if ShowHelp then DrawHelp;
end;

procedure cSDL3Eng.DrawHelp;
begin
  Window.PushRenderSize(Window.WindowWidth div 2, Window.WindowHeight div 2);
  Render.PushDrawColor(1, 0, 1);
  Render.DebugTextF(0, 0, 'Draw: %s | Fill: %s', [sDrawMode, sFillMode]);
  Render.DebugTextF(0, 10, 'W: %.4f H: %.4f', [aRect.W, aRect.H]);
  Render.DebugText(0, 20, '[F1] Toggle help');
  Render.DebugText(0, 30, '[C] Change color');
  Render.DebugText(0, 40, '[M] Change draw mode');
  Render.DebugText(0, 50, '[F] Change fill mode');
  Render.DebugText(0, 60, '[ARROWS] Change rectangle size');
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

        SDLK_UP : aRect.H += kLenStep;
        SDLK_DOWN : aRect.H -= kLenStep;
        SDLK_LEFT : aRect.W -= kLenStep;
        SDLK_RIGHT : aRect.W += kLenStep;

        SDLK_Q : ExitProg := True;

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
