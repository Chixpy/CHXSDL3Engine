program TestArc;
{<
  A simple program with cCHXSDL3Engine for visually testing Arc primitives
  (ArcC and ArcE).

  (C) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}
uses
  SysUtils, CTypes, SDL3, Math, ucCHXSDL3Engine, uCHXSDL3TypeHelpers;

const
  kProgVersion = '1.1';
  kRenderH = 50;
  kRenderW = kRenderH * 4 div 3;
  kWinScale = 900 div kRenderH;
  kFullScreen = False;
  kRDriver = '';

  kLenStep = 0.5;
  kAngleStep = Pi / 36; // 5 degrees.
  kMinRadius = 0.5;
  kDegree = 180 / Pi;

type
  TShapeModeEnum = (smCircle, smEllipse, smAll);
  TDrawModeEnum = (dmDefault, dmFullPixel, dmAll);

const
  kShapeNames: array[TShapeModeEnum] of String =
    ('Circle', 'Ellipse', 'C & E');
  kDrawNames: array[TDrawModeEnum] of String =
    ('Default', 'Full Pixel', 'All');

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
    ShapeMode : TShapeModeEnum; sShapeMode : String;
    DrawMode : TDrawModeEnum; sDrawMode : String;
    ArcColor : TSDL_FColor;

    CenterX, CenterY : CFloat;
    RadiusX, RadiusY : CFloat;
    StartAngle, EndAngle : CFloat;
    CounterClockwise : Boolean;

    procedure ChangeShape;
    procedure ChangeDrawMode;
    procedure ChangeColor;
    procedure ChangeDirection;
    procedure AdjustRadiusX(const Delta : CFloat);
    procedure AdjustRadiusY(const Delta : CFloat);
    procedure DrawDefaultArc;
    procedure DrawFPArc;
    procedure DrawHelp;
  end;

{ cSDL3Eng }

procedure cSDL3Eng.ChangeShape;
begin
  if ShapeMode = High(TShapeModeEnum) then
    ShapeMode := Low(TShapeModeEnum)
  else
    Inc(ShapeMode);

  sShapeMode := kShapeNames[ShapeMode];

  if ShapeMode = smCircle then
    RadiusY := RadiusX;
end;

procedure cSDL3Eng.ChangeDrawMode;
begin
  if DrawMode = High(TDrawModeEnum) then
    DrawMode := Low(TDrawModeEnum)
  else
    Inc(DrawMode);

  sDrawMode := kDrawNames[DrawMode];
end;

procedure cSDL3Eng.ChangeColor;
begin
  ArcColor.Init(Random, Random, Random, Random);
end;

procedure cSDL3Eng.ChangeDirection;
begin
  CounterClockwise := not CounterClockwise;
end;

procedure cSDL3Eng.AdjustRadiusX(const Delta : CFloat);
begin
  RadiusX := Max(kMinRadius, RadiusX + Delta);
  if ShapeMode = smCircle then
    RadiusY := RadiusX;
end;

procedure cSDL3Eng.AdjustRadiusY(const Delta : CFloat);
begin
  if ShapeMode = smCircle then
  begin
    RadiusX := Max(kMinRadius, RadiusX + Delta);
    RadiusY := RadiusX;
  end
  else
    RadiusY := Max(kMinRadius, RadiusY + Delta);
end;

procedure cSDL3Eng.Setup;
begin
  ShowFrameRate := True; ShowHelp := True;
  ShapeMode := High(TShapeModeEnum); ChangeShape;
  DrawMode := High(TDrawModeEnum); ChangeDrawMode;
  ChangeColor;

  CenterX := kRenderW * 0.5;
  CenterY := kRenderH * 0.5;
  RadiusX := RoundCFloat(kRenderW * 0.35);
  RadiusY := RadiusX;
  StartAngle := 0;
  EndAngle := Pi * 0.5;
  CounterClockwise := True;
end;

procedure cSDL3Eng.Finish;
begin

end;

procedure cSDL3Eng.Compute(var ExitProg : Boolean);
begin

end;

procedure cSDL3Eng.DrawDefaultArc;
begin
  if ShapeMode in [smCircle, smAll] then
    Render.ArcC(CenterX, CenterY, RadiusX, StartAngle, EndAngle,
      CounterClockwise);

  if ShapeMode in [smEllipse, smAll] then
    Render.ArcE(CenterX, CenterY, RadiusX, RadiusY, StartAngle, EndAngle,
      CounterClockwise);
end;

procedure cSDL3Eng.DrawFPArc;
begin
  if ShapeMode in [smCircle, smAll] then
    Render.FPArcC(CenterX, CenterY, RadiusX, StartAngle, EndAngle,
      CounterClockwise);

  if ShapeMode in [smEllipse, smAll] then
    Render.FPArcE(CenterX, CenterY, RadiusX, RadiusY, StartAngle, EndAngle,
      CounterClockwise);
end;

procedure cSDL3Eng.Draw;
begin
  Render.Clear(0.05);

  Render.SetDrawColor(ArcColor);

  if DrawMode in [dmDefault, dmAll] then DrawDefaultArc;
  if DrawMode in [dmFullPixel, dmAll] then DrawFPArc;

  if ShowHelp then DrawHelp;
end;

procedure cSDL3Eng.DrawHelp;
var
  DirStr : String;
begin
  if CounterClockwise then
    DirStr := 'CCW'
  else
    DirStr := 'CW';

  Window.PushRenderSize(Window.WindowWidth div 2, Window.WindowHeight div 2);
  Render.PushDrawColor(1, 0, 1);
  Render.DebugTextF(0, 0, 'Draw: %s | Shape: %s', [sDrawMode, sShapeMode]);
  Render.DebugTextF(0, 10, 'Radius X: %.2f | Radius Y: %.2f',
    [RadiusX, RadiusY]);
  Render.DebugTextF(0, 20, 'Angles: %.1f -> %.1f deg (%s)',
    [StartAngle * kDegree, EndAngle * kDegree, DirStr]);
  Render.DebugText(0, 30, '[F1] Toggle help');
  Render.DebugText(0, 40, '[C] Change color');
  Render.DebugText(0, 50, '[M] Change draw mode');
  Render.DebugText(0, 60, '[T] Change shape (Circle / Ellipse)');
  Render.DebugText(0, 70, '[D] Change direction (CCW / CW)');
  Render.DebugText(0, 80, '[UP] [DOWN] Change radius Y');
  Render.DebugText(0, 90, '[LEFT] [RIGHT] Change radius X');
  Render.DebugText(0, 100, '[A] [Z] Change start angle');
  Render.DebugText(0, 110, '[S] [X] Change end angle');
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

        SDLK_C : ChangeColor;

        SDLK_M : ChangeDrawMode;

        SDLK_T : ChangeShape;

        SDLK_D : ChangeDirection;

        SDLK_UP : AdjustRadiusY(kLenStep);
        SDLK_DOWN : AdjustRadiusY(-kLenStep);
        SDLK_LEFT : AdjustRadiusX(-kLenStep);
        SDLK_RIGHT : AdjustRadiusX(kLenStep);

        SDLK_A : StartAngle += kAngleStep;
        SDLK_Z : StartAngle -= kAngleStep;
        SDLK_S : EndAngle += kAngleStep;
        SDLK_X : EndAngle -= kAngleStep;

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
