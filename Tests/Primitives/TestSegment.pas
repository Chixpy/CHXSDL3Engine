program TestSegment;
{<
  A simple program with cCHXSDL3Engine for visually testing Segment primitives
  (SegmentC and SegmentE).

  (C) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}
uses
  SysUtils, CTypes, SDL3, Math, ucCHXSDL3Engine, uCHXSDL3TypeHelpers;

const
  kProgVersion = '1.0';
  kRenderH = 100;
  kRenderW = kRenderH * 4 div 3;
  kWinScale = 900 div kRenderH;
  kFullScreen = False;
  kRDriver = '';

  kLenStep = 0.5;
  kAngleStep = Pi / 36; // 5 degrees.
  kMinRadius = 0.5;

type
  TShapeModeEnum = (smCircle, smEllipse);
  TDrawModeEnum = (dmDefault, dmFullPixel, dmAll);
  TFillModeEnum = (fmBorder, fmFilled, fmBorFill, fmAll);

const
  kShapeNames: array[TShapeModeEnum] of String =
    ('Circle', 'Ellipse');
  kDrawNames: array[TDrawModeEnum] of String =
    ('Default', 'Full Pixel', 'All');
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
    ShapeMode : TShapeModeEnum; sShapeMode : String;
    DrawMode : TDrawModeEnum; sDrawMode : String;
    FillMode : TFillModeEnum; sFillMode : String;
    BorderColor, FillColor : TSDL_FColor;

    CenterX, CenterY : CFloat;
    RadiusX, RadiusY : CFloat;
    StartAngle, EndAngle : CFloat;
    CounterClockwise : Boolean;

    procedure ChangeShape;
    procedure ChangeDrawMode;
    procedure ChangeFillMode;
    procedure ChangeColors;
    procedure ChangeDirection;
    procedure AdjustRadiusX(const Delta : CFloat);
    procedure AdjustRadiusY(const Delta : CFloat);
    procedure DrawBorder;
    procedure DrawFilled;
    procedure DrawColor;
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
  FillMode := High(TFillModeEnum); ChangeFillMode;
  ChangeColors;

  CenterX := kRenderW * 0.5;
  CenterY := kRenderH * 0.5;
  RadiusX := kRenderW * 0.35;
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

procedure cSDL3Eng.DrawBorder;
begin
  case ShapeMode of
    smCircle:
      Render.SegmentCBorder(CenterX, CenterY, RadiusX, StartAngle, EndAngle,
        CounterClockwise);
    smEllipse:
      Render.SegmentEBorder(CenterX, CenterY, RadiusX, RadiusY, StartAngle,
        EndAngle, CounterClockwise);
  end;
end;

procedure cSDL3Eng.DrawFilled;
begin
  case ShapeMode of
    smCircle:
      Render.SegmentCFilled(CenterX, CenterY, RadiusX, StartAngle, EndAngle,
        CounterClockwise);
    smEllipse:
      Render.SegmentEFilled(CenterX, CenterY, RadiusX, RadiusY, StartAngle,
        EndAngle, CounterClockwise);
  end;
end;

procedure cSDL3Eng.DrawColor;
begin
  case ShapeMode of
    smCircle:
      Render.SegmentC(CenterX, CenterY, RadiusX, StartAngle, EndAngle,
        BorderColor, FillColor, CounterClockwise);
    smEllipse:
      Render.SegmentE(CenterX, CenterY, RadiusX, RadiusY, StartAngle,
        EndAngle, BorderColor, FillColor, CounterClockwise);
  end;
end;

procedure cSDL3Eng.Draw;
begin
  Render.Clear(0.05);

  if FillMode = fmBorder then
  begin
    Render.SetDrawColor(BorderColor);
    DrawBorder;
  end;

  if (FillMode = fmFilled) or (FillMode = fmAll) then
  begin
    Render.SetDrawColor(FillColor);
    DrawFilled;
  end;

  if (FillMode = fmBorFill) or (FillMode = fmAll) then
    DrawColor;

  if FillMode = fmAll then
  begin
    Render.SetDrawColor(BorderColor);
    DrawBorder;
  end;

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
  Render.DebugTextF(0, 0, 'Draw: %s | Fill: %s | Shape: %s',
    [sDrawMode, sFillMode, sShapeMode]);
  Render.DebugTextF(0, 10, 'Radius X: %.2f | Radius Y: %.2f',
    [RadiusX, RadiusY]);
  Render.DebugTextF(0, 20, 'Angles: %.1f -> %.1f deg (%s)',
    [StartAngle * 180 / Pi, EndAngle * 180 / Pi, DirStr]);
  Render.DebugText(0, 30, '[F1] Toggle help');
  Render.DebugText(0, 40, '[C] Change colors');
  Render.DebugText(0, 50, '[M] Change draw mode (FP* pending)');
  Render.DebugText(0, 60, '[F] Change fill mode');
  Render.DebugText(0, 70, '[T] Change shape (Circle / Ellipse)');
  Render.DebugText(0, 80, '[D] Change direction (CCW / CW)');
  Render.DebugText(0, 90, '[UP] [DOWN] Change radius Y');
  Render.DebugText(0, 100, '[LEFT] [RIGHT] Change radius X');
  Render.DebugText(0, 110, '[A] [Z] Change start angle');
  Render.DebugText(0, 120, '[S] [X] Change end angle');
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
