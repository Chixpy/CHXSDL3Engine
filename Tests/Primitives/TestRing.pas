program TestRing;
{<
  A simple program with cCHXSDL3Engine for visually testing Ring primitives
  (RingC and RingE).

  (C) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}
uses
  SysUtils, CTypes, SDL3, Math, ucCHXSDL3Engine, uCHXSDL3TypeHelpers;

const
  kProgVersion = '1.0';
  kRenderH = 50;
  kRenderW = kRenderH * 4 div 3;
  kWinScale = 900 div kRenderH;
  kFullScreen = False;
  kRDriver = '';

  kLenStep = 0.5;
  kMinRadius = 0.5;
  kMinThickness = 0;

type
  TShapeModeEnum = (smCircle, smEllipse, smAll);
  TDrawModeEnum = (dmDefault, dmFullPixel, dmAll);
  TFillModeEnum = (fmBorder, fmFilled, fmBorFill, fmAll);

const
  kShapeNames: array[TShapeModeEnum] of String =
    ('Circle', 'Ellipse', 'C & E');
  kDrawNames: array[TDrawModeEnum] of String =
    ('Default', 'Full Pixel', 'All');
  kFillNames: array[TFillModeEnum] of String =
    ('Border', 'Filled', 'Border + Fill Only', 'All');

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
    FillMode : TFillModeEnum; sFillMode : String;
    BorderColor, FillColor : TSDL_FColor;

    CenterX, CenterY : CFloat;
    RadiusX, RadiusY : CFloat;
    ThicknessX, ThicknessY : CFloat;

    procedure ChangeShape;
    procedure ChangeDrawMode;
    procedure ChangeFillMode;
    procedure ChangeColors;
    procedure AdjustRadiusX(const Delta : CFloat);
    procedure AdjustRadiusY(const Delta : CFloat);
    procedure AdjustThicknessX(const Delta : CFloat);
    procedure AdjustThicknessY(const Delta : CFloat);
    procedure DrawRing;
    procedure DrawRingBorder;
    procedure DrawRingFilled;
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
  begin
    RadiusY := RadiusX;
    ThicknessY := ThicknessX;
  end;
end;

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

procedure cSDL3Eng.AdjustThicknessX(const Delta : CFloat);
begin
  ThicknessX := Max(kMinThickness, ThicknessX + Delta);
  if ShapeMode = smCircle then
    ThicknessY := ThicknessX;
end;

procedure cSDL3Eng.AdjustThicknessY(const Delta : CFloat);
begin
  if ShapeMode = smCircle then
  begin
    ThicknessX := Max(kMinThickness, ThicknessX + Delta);
    ThicknessY := ThicknessX;
  end
  else
    ThicknessY := Max(kMinThickness, ThicknessY + Delta);
end;

procedure cSDL3Eng.Setup;
begin
  ShowFrameRate := True; ShowHelp := True;
  ShapeMode := High(TShapeModeEnum); ChangeShape;
  DrawMode := High(TDrawModeEnum); ChangeDrawMode;
  FillMode := High(TFillModeEnum); ChangeFillMode;
  ChangeColors;

  CenterX := kRenderW * 0.5;
  CenterY := kRenderH * 0.5;
  RadiusX := RoundCFloat(kRenderW * 0.35);
  RadiusY := RadiusX;
  ThicknessX := 8;
  ThicknessY := ThicknessX;
end;

procedure cSDL3Eng.Finish;
begin

end;

procedure cSDL3Eng.Compute(var ExitProg : Boolean);
begin

end;

procedure cSDL3Eng.DrawRing;
begin
  Render.SetDrawColor(BorderColor);

  if ShapeMode in [smAll, smCircle] then
  begin
    if DrawMode in [dmAll, dmDefault] then
      Render.RingC(CenterX, CenterY, RadiusX, ThicknessX,
        BorderColor, FillColor);
    // if DrawMode in [dmAll, dmFullPixel] then
    //   Render.FPRingC(CenterX, CenterY, RadiusX, ThicknessX,
    //     BorderColor, FillColor);
  end;

  if ShapeMode in [smAll, smEllipse] then
  begin
    if DrawMode in [dmAll, dmDefault] then
      Render.RingE(CenterX, CenterY, RadiusX, RadiusY,
        ThicknessX, ThicknessY, BorderColor, FillColor);
    // if DrawMode in [dmAll, dmFullPixel] then
    //   Render.FPRingE(CenterX, CenterY, RadiusX, RadiusY,
    //     ThicknessX, ThicknessY, BorderColor, FillColor);
  end;
end;

procedure cSDL3Eng.DrawRingBorder;
begin
  Render.SetDrawColor(BorderColor);

  if ShapeMode in [smAll, smCircle] then
  begin
    if DrawMode in [dmAll, dmDefault] then
      Render.RingCBorder(CenterX, CenterY, RadiusX, ThicknessX);
    // if DrawMode in [dmAll, dmFullPixel] then
    //   Render.FPRingCBorder(CenterX, CenterY, RadiusX, ThicknessX);
  end;

  if ShapeMode in [smAll, smEllipse] then
  begin
    if DrawMode in [dmAll, dmDefault] then
      Render.RingEBorder(CenterX, CenterY, RadiusX, RadiusY,
        ThicknessX, ThicknessY);
    // if DrawMode in [dmAll, dmFullPixel] then
    //   Render.FPRingEBorder(CenterX, CenterY, RadiusX, RadiusY,
    //     ThicknessX, ThicknessY);
  end;
end;

procedure cSDL3Eng.DrawRingFilled;
begin
  Render.SetDrawColor(FillColor);

  if ShapeMode in [smAll, smCircle] then
  begin
    if DrawMode in [dmAll, dmDefault] then
      Render.RingCFilled(CenterX, CenterY, RadiusX, ThicknessX);
    // if DrawMode in [dmAll, dmFullPixel] then
    //   Render.FPRingCFilled(CenterX, CenterY, RadiusX, ThicknessX);
  end;

  if ShapeMode in [smAll, smEllipse] then
  begin
    if DrawMode in [dmAll, dmDefault] then
      Render.RingEFilled(CenterX, CenterY, RadiusX, RadiusY,
        ThicknessX, ThicknessY);
    // if DrawMode in [dmAll, dmFullPixel] then
    //   Render.FPRingEFilled(CenterX, CenterY, RadiusX, RadiusY,
    //     ThicknessX, ThicknessY);
  end;
end;

procedure cSDL3Eng.Draw;
begin
  Render.Clear(0.05);

  if FillMode in [fmBorder] then DrawRingBorder;
  if FillMode in [fmAll, fmFilled] then DrawRingFilled;
  if FillMode in [fmAll, fmBorFill] then DrawRing;

  if ShowHelp then DrawHelp;
end;

procedure cSDL3Eng.DrawHelp;
begin
  Window.PushRenderSize(Window.WindowWidth div 2, Window.WindowHeight div 2);
  Render.PushDrawColor(1, 0, 1);
  Render.DebugTextF(0, 0, 'Draw: %s | Fill: %s | Shape: %s',
    [sDrawMode, sFillMode, sShapeMode]);
  Render.DebugTextF(0, 10, 'Radius X: %.2f | Radius Y: %.2f',
    [RadiusX, RadiusY]);
  Render.DebugTextF(0, 20, 'Border X: %.2f | Border Y: %.2f',
    [ThicknessX, ThicknessY]);
  Render.DebugText(0, 30, '[F1] Toggle help');
  Render.DebugText(0, 40, '[C] Change color');
  Render.DebugText(0, 50, '[M] Change draw mode');
  Render.DebugText(0, 60, '[F] Change fill mode');
  Render.DebugText(0, 70, '[T] Change shape (Circle / Ellipse)');
  Render.DebugText(0, 80, '[UP] [DOWN] Change radius Y');
  Render.DebugText(0, 90, '[LEFT] [RIGHT] Change radius X');
  Render.DebugText(0, 100, '[A] [Z] Change border X');
  Render.DebugText(0, 110, '[S] [X] Change border Y');
  Render.DebugText(0, 120, '[Q] Quit');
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

        SDLK_F : ChangeFillMode;

        SDLK_M : ChangeDrawMode;

        SDLK_T : ChangeShape;

        SDLK_UP : AdjustRadiusY(kLenStep);
        SDLK_DOWN : AdjustRadiusY(-kLenStep);
        SDLK_LEFT : AdjustRadiusX(-kLenStep);
        SDLK_RIGHT : AdjustRadiusX(kLenStep);

        SDLK_A : AdjustThicknessX(kLenStep);
        SDLK_Z : AdjustThicknessX(-kLenStep);
        SDLK_S : AdjustThicknessY(kLenStep);
        SDLK_X : AdjustThicknessY(-kLenStep);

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
