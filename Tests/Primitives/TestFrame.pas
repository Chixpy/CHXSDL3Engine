program TestFrame;
{<
  A simple program with cCHXSDL3Engine for visually comparing Frame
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
  TDrawModeEnum = (dmDefault, dmSP, dmFP, dmAll);
  TFillModeEnum = (fmBorder, fmFilled, fmBorFill, fmAll);
  TBorderModeEnum = (bmSymmetric, bmWidthWH, bmSides);

const
  kDrawNames: array[TDrawModeEnum] of String =
    ('Default', 'SubPixel', 'Full Pixel', 'All');
  kFillNames: array[TFillModeEnum] of String =
    ('Border', 'Filled', 'Border + Only Fill', 'All');
  kBorderNames: array[TBorderModeEnum] of String =
    ('Symmetric', 'Vert/Horz', 'Different');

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
    BorderMode : TBorderModeEnum; sBorderMode : String;
    BorderColor, FillColor : TSDL_FColor;

    FRect : TSDL_FRect;
    FBorder : CFloat;

    procedure ChangeDrawMode;
    procedure ChangeFillMode;
    procedure ChangeBorderMode;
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

procedure cSDL3Eng.ChangeBorderMode;
begin
  if BorderMode = High(TBorderModeEnum) then
    BorderMode := Low(TBorderModeEnum)
  else
    Inc(BorderMode);

  sBorderMode := kBorderNames[BorderMode];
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
  BorderMode := Low(TBorderModeEnum); ChangeBorderMode;
  ChangeColors;

  FRect.W := kRenderW * 3 div 4;
  FRect.H := kRenderH * 3 div 4;
  if FRect.W < FRect.H then
    FBorder := Trunc(FRect.W * 0.15)
  else
    FBorder := Trunc(FRect.H * 0.15);
end;

procedure cSDL3Eng.Finish;
begin

end;

procedure cSDL3Eng.Compute(var ExitProg : Boolean);
begin
  FRect.X := (kRenderW - FRect.W) * 0.5;
  FRect.Y := (kRenderH - FRect.H) * 0.5;
end;

procedure cSDL3Eng.Draw;
var
  BorderW, BorderH : CFloat;
  BorderL, BorderT, BorderR, BorderB : CFloat;
begin
  Render.Clear(0.05);

  BorderW := FBorder; BorderH := FBorder * 1.5;
  BorderL := FBorder; BorderT := FBorder * 1.5;
  BorderR := FBorder * 2; BorderB := FBorder * 2.5;

  if (FillMode = fmBorder) then
  begin
    Render.SetDrawColor(BorderColor);
    case BorderMode of
      bmSymmetric :
        case DrawMode of
          dmDefault : Render.FrameBorder(FRect, FBorder);
          dmSP : Render.SPFrameBorder(FRect, FBorder);
          dmFP : Render.FPFrameBorder(FRect, FBorder);
        otherwise
          Render.FrameBorder(FRect, FBorder);
          Render.SPFrameBorder(FRect, FBorder);
          Render.FPFrameBorder(FRect, FBorder);
        end;
      bmWidthWH :
        case DrawMode of
          dmDefault : Render.FrameBorder(FRect, BorderW, BorderH);
          dmSP : Render.SPFrameBorder(FRect, BorderW, BorderH);
          dmFP : Render.FPFrameBorder(FRect, BorderW, BorderH);
        otherwise
          Render.FrameBorder(FRect, BorderW, BorderH);
          Render.SPFrameBorder(FRect, BorderW, BorderH);
          Render.FPFrameBorder(FRect, BorderW, BorderH);
        end;
      bmSides :
        case DrawMode of
          dmDefault : Render.FrameBorder(FRect,
            BorderL, BorderT, BorderR, BorderB);
          dmSP : Render.SPFrameBorder(FRect,
            BorderL, BorderT, BorderR, BorderB);
          dmFP : Render.FPFrameBorder(FRect,
            BorderL, BorderT, BorderR, BorderB);
        otherwise
          Render.FrameBorder(FRect, BorderL, BorderT, BorderR, BorderB);
          Render.SPFrameBorder(FRect, BorderL, BorderT, BorderR, BorderB);
          Render.FPFrameBorder(FRect, BorderL, BorderT, BorderR, BorderB);
        end;
    end;
  end;

  if (FillMode = fmFilled) or (FillMode = fmAll) then
  begin
    Render.SetDrawColor(FillColor);
    case BorderMode of
      bmSymmetric :
        case DrawMode of
          dmDefault : Render.FrameFilled(FRect, FBorder);
          dmSP : Render.SPFrameFilled(FRect, FBorder);
          dmFP : Render.FPFrameFilled(FRect, FBorder);
        otherwise
          Render.FrameFilled(FRect, FBorder);
          Render.SPFrameFilled(FRect, FBorder);
          Render.FPFrameFilled(FRect, FBorder);
        end;
      bmWidthWH :
        case DrawMode of
          dmDefault : Render.FrameFilled(FRect, BorderW, BorderH);
          dmSP : Render.SPFrameFilled(FRect, BorderW, BorderH);
          dmFP : Render.FPFrameFilled(FRect, BorderW, BorderH);
        otherwise
          Render.FrameFilled(FRect, BorderW, BorderH);
          Render.SPFrameFilled(FRect, BorderW, BorderH);
          Render.FPFrameFilled(FRect, BorderW, BorderH);
        end;
      bmSides :
        case DrawMode of
          dmDefault : Render.FrameFilled(FRect,
            BorderL, BorderT, BorderR, BorderB);
          dmSP : Render.SPFrameFilled(FRect,
            BorderL, BorderT, BorderR, BorderB);
          dmFP : Render.FPFrameFilled(FRect,
            BorderL, BorderT, BorderR, BorderB);
        otherwise
          Render.FrameFilled(FRect, BorderL, BorderT, BorderR, BorderB);
          Render.SPFrameFilled(FRect, BorderL, BorderT, BorderR, BorderB);
          Render.FPFrameFilled(FRect, BorderL, BorderT, BorderR, BorderB);
        end;
    end;
  end;

  if (FillMode = fmBorFill) or (FillMode = fmAll) then
    case BorderMode of
      bmSymmetric :
        case DrawMode of
          dmDefault : Render.Frame(FRect, FBorder, BorderColor, FillColor);
          dmSP : Render.SPFrame(FRect, FBorder, BorderColor, FillColor);
          dmFP : Render.FPFrame(FRect, FBorder, BorderColor, FillColor);
        otherwise
          Render.Frame(FRect, FBorder, BorderColor, FillColor);
          Render.SPFrame(FRect, FBorder, BorderColor, FillColor);
          Render.FPFrame(FRect, FBorder, BorderColor, FillColor);
        end;
      bmWidthWH :
        case DrawMode of
          dmDefault : Render.Frame(FRect, BorderW, BorderH,
            BorderColor, FillColor);
          dmSP : Render.SPFrame(FRect, BorderW, BorderH,
            BorderColor, FillColor);
          dmFP : Render.FPFrame(FRect, BorderW, BorderH,
            BorderColor, FillColor);
        otherwise
          Render.Frame(FRect, BorderW, BorderH, BorderColor, FillColor);
          Render.SPFrame(FRect, BorderW, BorderH, BorderColor, FillColor);
          Render.FPFrame(FRect, BorderW, BorderH, BorderColor, FillColor);
        end;
      bmSides :
        case DrawMode of
          dmDefault : Render.Frame(FRect, BorderL, BorderT, BorderR, BorderB,
            BorderColor, FillColor);
          dmSP : Render.SPFrame(FRect, BorderL, BorderT, BorderR, BorderB,
            BorderColor, FillColor);
          dmFP : Render.FPFrame(FRect, BorderL, BorderT, BorderR, BorderB,
            BorderColor, FillColor);
        otherwise
          Render.Frame(FRect, BorderL, BorderT, BorderR, BorderB,
            BorderColor, FillColor);
          Render.SPFrame(FRect, BorderL, BorderT, BorderR, BorderB,
            BorderColor, FillColor);
          Render.FPFrame(FRect, BorderL, BorderT, BorderR, BorderB,
            BorderColor, FillColor);
        end;
    end;

  if ShowHelp then DrawHelp;
end;

procedure cSDL3Eng.DrawHelp;
begin
  Window.PushRenderSize(Window.WindowWidth div 2, Window.WindowHeight div 2);
  Render.PushDrawColor(1, 0, 1);
  Render.DebugTextF(0, 0, 'Draw: %s | Fill: %s | Border sizes: %s',
    [sDrawMode, sFillMode, sBorderMode]);
  Render.DebugTextF(0, 10, 'W: %.4f H: %.4f Border: %.4f',
    [FRect.W, FRect.H, FBorder]);
  Render.DebugText(0, 20, '[F1] Toggle help');
  Render.DebugText(0, 30, '[M] Change draw mode');
  Render.DebugText(0, 40, '[F] Change fill mode');
  Render.DebugText(0, 50, '[B] Change border width mode');
  Render.DebugText(0, 60, '[C] Change color');
  Render.DebugText(0, 70, '[ARROWS] Change size');
  Render.DebugText(0, 80, '[A] [Z] Change border');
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
        SDLK_B : ChangeBorderMode;
        SDLK_UP: FRect.H :=  FRect.H + kLenStep;
        SDLK_DOWN: FRect.H :=  FRect.H - kLenStep;
        SDLK_RIGHT: FRect.W :=  FRect.W + kLenStep;
        SDLK_LEFT: FRect.W :=  FRect.W - kLenStep;
        SDLK_A: FBorder += kLenStep;
        SDLK_Z: FBorder -= kLenStep;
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
