program TestSDLPointRect;
{<
  Temporary visual test to inspect how SDL draws 1x1 primitives at logical scale.

  Draws at the same position:
  - SDL_RenderFillRect (green)
  - SDL_RenderRect (red border)
  - SDL_RenderPoint (white)

  (C) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}
uses
  SysUtils, CTypes, SDL3, ucCHXSDL3Engine, uCHXSDL3TypeHelpers;

const
  kProgVersion = '0.1';
  kRenderH = 20;
  kRenderW = 30;
  kWinScale = 24;
  kFullScreen = False;
  kRDriver = '';

type
  { cSDL3Eng }

  cSDL3Eng = class(cCHXSDL3Engine)
  protected
    procedure Setup; override;
    procedure Finish; override;
    procedure Compute(var ExitProg : Boolean); override;
    procedure Draw; override;
    procedure HandleEvent(const aEvent : TSDL_Event; var Handled : Boolean;
      var ExitProg : Boolean); override;
  public
    PX, PY: CFloat;
  end;

procedure cSDL3Eng.Setup;
begin
  ShowFrameRate := False;
  PX := 10;
  PY := 10;
end;

procedure cSDL3Eng.Finish;
begin
end;

procedure cSDL3Eng.Compute(var ExitProg : Boolean);
begin
end;

procedure cSDL3Eng.Draw;
var
  R: TSDL_FRect;
begin
  Render.Clear(0, 0, 0, 1);

  R.Init(PX, PY, 1, 1);

  // Filled rect (green): reference area.
  Render.SetDrawColor(0, 0.6, 0, 0.3);
  SDL_RenderFillRect(Render.SDLRenderer, @R);

  // Rect border (red): where SDL draws a 1x1 rect outline.
  Render.SetDrawColor(1, 0, 0, 0.3);
  SDL_RenderRect(Render.SDLRenderer, @R);

  // Point (white): where SDL draws a point.
  Render.SetDrawColor(1, 1, 1, 0.3);
  SDL_RenderPoint(Render.SDLRenderer, PX, PY);

  // Labels / guides
  Window.PushRenderSize(Window.WindowWidth div 2, Window.WindowHeight div 2);
  Render.SetDrawColor(0.5, 0.5, 0.5, 1);
  Render.DebugText(1, 20, 'Green=FillRect  Red=Rect  White=Point');
  Render.DebugTextF(1, 30, 'Pos: %.2f, %.2f  Size: 1x1', [PX, PY]);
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
        SDLK_UP: PY := PY - 1;
        SDLK_DOWN: PY := PY + 1;
        SDLK_LEFT: PX := PX - 1;
        SDLK_RIGHT: PX := PX + 1;
        SDLK_W: PY := PY - 0.1;
        SDLK_S: PY := PY + 0.1;
        SDLK_A: PX := PX - 0.1;
        SDLK_D: PX := PX + 0.1;
      otherwise
        Handled := False;
      end;
    end;
  end;
end;

var
  SDL3Eng : cSDL3Eng;
  ProgName : String;
begin
  ProgName := ExtractFileName(ParamStr(0));
  ChDir(ExtractFilePath(ParamStr(0)));

  SDL_SetAppMetadata(PAnsiChar(ProgName), kProgVersion,
    PAnsiChar('com.chixpy.' + ProgName));

  SDL3Eng := cSDL3Eng.Create(True, ProgName,
    kRenderW, kRenderH, kWinScale, kFullScreen, kRDriver);
  try
    SDL3Eng.Run;
  finally
    SDL3Eng.Free;
  end;
end.
