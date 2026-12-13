program TestPointMirror;
{<
  A simple program with cCHXSDL3Engine for testing Point Mirror primitives.

  (C) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}
uses
  SysUtils, CTypes, SDL3, ucCHXSDL3Engine, uCHXSDL3TypeHelpers;

const
  kMoveStep = 0.2;

  kProgVersion = '1.1';
  kRenderH = 20;
  kRenderW = kRenderH * 4 div 3;
  kWinScale = 900 div kRenderH;
  kFullScreen = False;
  kRDriver = '';

type
  TDrawModeEnum = (dmDefault, dmFullPixel, dmAll);
  TStateEnum = (stPoint, stHMirror, stVMirror, stHVMirror, stHVMirrorF);

const
  kDrawNames: array[TDrawModeEnum] of String =
    ('Default', 'Full Pixel', 'All');
  kStateNames: array[TStateEnum] of String =
    ('Point', 'H Mirror', 'V Mirror', 'HV Mirror (No Fill)', 'HV Mirror Filled');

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
    State : TStateEnum; sState : String;
    Color1, Color2 : TSDL_FColor;

    X, Y, X0, Y0, ProjX, ProjY: CFloat;

    DrawHLine, DrawVLine: Boolean;

    procedure ChangeState;
    procedure ChangeDrawMode;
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

procedure cSDL3Eng.ChangeState;
begin
  if State = High(TStateEnum) then
    State := Low(TStateEnum)
  else
    Inc(State);

  sState := kStateNames[State];
end;

procedure cSDL3Eng.ChangeColors;
begin
  Color1.Init(Random, Random, Random, Random);
  //Color2.Init(Random, Random, Random, Random);
end;

procedure cSDL3Eng.Setup;
begin
  ShowFrameRate := True; ShowHelp := True;
  State := High(TStateEnum); ChangeState;
  DrawMode := High(TDrawModeEnum); ChangeDrawMode;
  ChangeColors;

  X :=  RoundCFloat(kRenderW * 0.25); Y :=  RoundCFloat(kRenderH * 0.25);
  X0 :=  RoundCFloat(kRenderW * 0.5); Y0 :=  RoundCFloat(kRenderH * 0.5);
  DrawHLine := False; DrawVLine := False;
end;

procedure cSDL3Eng.Finish;
begin

end;

procedure cSDL3Eng.Compute(var ExitProg : Boolean);
begin
  ProjX := X0 + X; ProjY := Y0 + Y;
end;

procedure cSDL3Eng.Draw;
begin
  Render.Clear(0.05);

  Render.SetDrawColor(1, 0.3);
  Render.Line(X0, 0, X0, kRenderH);
  Render.Line(0, Y0, kRenderW, Y0);

  Render.SetDrawColor(Color1);
  case State of
  stPoint :
    case DrawMode of
      dmDefault : Render.Point(ProjX, ProjY);
      dmFullPixel : Render.FPPoint(ProjX, ProjY);
    otherwise
      Render.Point(ProjX, ProjY);
      Render.FPPoint(ProjX, ProjY);
    end;

  stHMirror:
    case DrawMode of
      dmDefault :
        if DrawHLine then
          Render.PointMirrorHFilled(X, ProjY, X0)
        else
          Render.PointMirrorH(X, ProjY, X0);
      dmFullPixel :
        if DrawHLine then
          Render.FPPointMirrorHFilled(X, ProjY, X0)
        else
          Render.FPPointMirrorH(X, ProjY, X0);

    otherwise
      if DrawHLine then
      begin
        Render.PointMirrorHFilled(X, ProjY, X0);
        Render.FPPointMirrorHFilled(X, ProjY, X0);
      end
      else
      begin
        Render.PointMirrorH(X, ProjY, X0);
        Render.FPPointMirrorH(X, ProjY, X0);
      end;
    end;

    stVMirror:
    case DrawMode of
      dmDefault :
        if DrawVLine then
          Render.PointMirrorVFilled(ProjX, Y, Y0)
        else
          Render.PointMirrorV(ProjX, Y, Y0);
      dmFullPixel :
        if DrawVLine then
          Render.FPPointMirrorVFilled(ProjX, Y, Y0)
        else
          Render.FPPointMirrorV(ProjX, Y, Y0);

    otherwise
      if DrawVLine then
      begin
          Render.PointMirrorVFilled(ProjX, Y, Y0);
          Render.FPPointMirrorVFilled(ProjX, Y, Y0);
      end
      else
      begin
          Render.PointMirrorV(ProjX, Y, Y0);
          Render.FPPointMirrorV(ProjX, Y, Y0);
      end;
    end;

    stHVMirror:
    case DrawMode of
      dmDefault : Render.PointMirrorHV(X, Y, X0, Y0);
      dmFullPixel : Render.FPPointMirrorHV(X, Y, X0, Y0);

    otherwise
      Render.PointMirrorHV(X, Y, X0, Y0);
      Render.FPPointMirrorHV(X, Y, X0, Y0);
    end;

    stHVMirrorF:
    case DrawMode of
      dmDefault :
        Render.PointMirrorHVFilled(X, Y, DrawHLine, DrawVLine, X0, Y0);
      dmFullPixel :
        Render.FPPointMirrorHVFilled(X, Y, DrawHLine, DrawVLine, X0, Y0);

    otherwise
      Render.PointMirrorHVFilled(X, Y, DrawHLine, DrawVLine, X0, Y0);
      Render.FPPointMirrorHVFilled(X, Y, DrawHLine, DrawVLine, X0, Y0);
    end;

  otherwise ;
  end;

  if ShowHelp then DrawHelp;
end;

procedure cSDL3Eng.DrawHelp;
begin
  Window.PushRenderSize(Window.WindowWidth div 2, Window.WindowHeight div 2);
  Render.PushDrawColor(1, 0, 1);
  Render.DebugTextF(0, 0, 'Draw: %s | Method: %s', [sDrawMode, sState]);
  Render.DebugTextF(0, 10, 'X: %.4f Y: %.4f', [X, Y]);
  Render.DebugText(0, 20, '[F1] Toggle help');
  Render.DebugText(0, 30, '[F] Change mirror Mode');
  Render.DebugText(0, 40, '[M] Change draw Mode');
  Render.DebugText(0, 50, '[C] Change colors');
  Render.DebugText(0, 60, '[ARROWS] Move point');
  Render.DebugText(0, 70, '[H] Horizontal lines');
  Render.DebugText(0, 80, '[V] Vertical lines');
  Render.PopDrawColor;
  Window.PopRenderSize;
end;

procedure cSDL3Eng.HandleEvent(const aEvent : TSDL_Event;
var Handled : Boolean; var ExitProg : Boolean);
begin
  inherited;
  if ExitProg or Handled then Exit;

  case aEvent.type_ of
    SDL_EVENT_KEY_DOWN:
    begin
      Handled := True;
      case aEvent.key.key of
        // ESC, F10, F11, F12 handled by cCHXSDL3Engine

        SDLK_F1: ShowHelp := not ShowHelp;

        SDLK_F: ChangeState;

        SDLK_M: ChangeDrawMode;

        SDLK_C: ChangeColors;

        SDLK_UP: Y -= kMoveStep;
        SDLK_DOWN: Y += kMoveStep;
        SDLK_LEFT: X -= kMoveStep;
        SDLK_RIGHT: X += kMoveStep;

        SDLK_H: DrawHLine := not DrawHLine;

        SDLK_V: DrawVLine := not DrawVLine;

        SDLK_Q: ExitProg := True;

      otherwise
        Handled := False;
      end;
    end;
  otherwise
    ;
  end;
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
