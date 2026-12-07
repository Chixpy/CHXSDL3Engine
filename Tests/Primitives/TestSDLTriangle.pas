program TestSDLTriangle;
{<
  Temporary visual test: compare SDL_RenderGeometry, SDL lines and FPLine.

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
    P1, P2, P3: TSDL_FPoint;
  end;

procedure cSDL3Eng.Setup;
begin
  ShowFrameRate := False;
  P1.Init(16, 4);
  P2.Init(10, 15);
  P3.Init(24, 10);
end;

procedure cSDL3Eng.Finish;
begin
end;

procedure cSDL3Eng.Compute(var ExitProg : Boolean);
begin
end;

procedure cSDL3Eng.Draw;
var
  V: array[0..2] of TSDL_Vertex;
  C: TSDL_FColor;
begin
  Render.Clear(0, 0, 0, 1);

  // Raw SDL_RenderGeometry (blue, semi-transparent).
  C := SDLFColor(0.2, 0.4, 1, 0.35);
  V[0].position := P1;
  V[0].color := C;
  V[0].tex_coord := SDLFPoint(0, 0);
  V[1].position := P2;
  V[1].color := C;
  V[1].tex_coord := SDLFPoint(0, 0);
  V[2].position := P3;
  V[2].color := C;
  V[2].tex_coord := SDLFPoint(0, 0);
  SDL_RenderGeometry(Render.SDLRenderer, nil, @V[0], 3, nil, 0);

  // SDL lines (red).
  Render.SetDrawColor(1, 0, 0, 0.3);
  SDL_RenderLine(Render.SDLRenderer, P1.X, P1.Y, P2.X, P2.Y);
  SDL_RenderLine(Render.SDLRenderer, P2.X, P2.Y, P3.X, P3.Y);
  SDL_RenderLine(Render.SDLRenderer, P3.X, P3.Y, P1.X, P1.Y);

  // FPLine (green).
  Render.SetDrawColor(0, 1, 0, 0.3);
  Render.FPLine(P1, P2);
  Render.FPLine(P2, P3);
  Render.FPLine(P3, P1);

  // Points.
  Render.SetDrawColor(1, 1, 1, 0.3);
  SDL_RenderPoint(Render.SDLRenderer, P1.X, P1.Y);
  SDL_RenderPoint(Render.SDLRenderer, P2.X, P2.Y);
  Render.SetDrawColor(1, 1, 0, 0.3);
  SDL_RenderPoint(Render.SDLRenderer, P3.X, P3.Y);

  Window.PushRenderSize(Window.WindowWidth div 2, Window.WindowHeight div 2);
  Render.SetDrawColor(0.7, 0.7, 0.7, 1);
  Render.DebugText(1, 1, 'Blue=Geometry Red=SDL lines Green=FPLine');
  Render.DebugTextF(1, 10, 'P3(%.2f,%.2f)', [P3.X, P3.Y]);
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
        SDLK_UP: P3.Y := P3.Y - 1;
        SDLK_DOWN: P3.Y := P3.Y + 1;
        SDLK_LEFT: P3.X := P3.X - 1;
        SDLK_RIGHT: P3.X := P3.X + 1;
        SDLK_W: P3.Y := P3.Y - 0.1;
        SDLK_S: P3.Y := P3.Y + 0.1;
        SDLK_A: P3.X := P3.X - 0.1;
        SDLK_D: P3.X := P3.X + 0.1;
        SDLK_R: P3.Init(24, 10);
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
