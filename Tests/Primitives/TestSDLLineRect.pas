program TestSDLLineRect;
{<
  Temporary visual test: compare SDL_RenderLine, FPLine and Rect from (1,1).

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
    X1, Y1, X2, Y2: CFloat;
  end;

procedure cSDL3Eng.Setup;
begin
  ShowFrameRate := False;
  X1 := 14;
  Y1 := 9;
  X2 := 20;
  Y2 := 15;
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

  // Rect from origin to destination (size +1 as suggested).
  R.Init(X1, Y1, (X2 - X1) + 1, (Y2 - Y1) + 1);
  Render.SetDrawColor(0, 0.4, 1, 0.25);
  SDL_RenderFillRect(Render.SDLRenderer, @R);
  Render.SetDrawColor(0, 0.6, 1, 0.8);
  SDL_RenderRect(Render.SDLRenderer, @R);

  // SDL line (red).
  Render.SetDrawColor(1, 0, 0, 0.7);
  SDL_RenderLine(Render.SDLRenderer, X1, Y1, X2, Y2);

  // FPLine (green).
  Render.SetDrawColor(0, 1, 0, 0.7);
  Render.FPLine(X1, Y1, X2, Y2);

  // Endpoints
  Render.SetDrawColor(1, 1, 1, 1);
  SDL_RenderPoint(Render.SDLRenderer, X1, Y1);
  Render.SetDrawColor(1, 1, 0, 1);
  SDL_RenderPoint(Render.SDLRenderer, X2, Y2);

  Window.PushRenderSize(Window.WindowWidth div 2, Window.WindowHeight div 2);
  Render.SetDrawColor(0.7, 0.7, 0.7, 1);
  Render.DebugText(1, 40, 'R=SDL line G=FPLine B=Rect W=origin Y=dest');
  Render.DebugTextF(1, 50, 'P1(%.2f,%.2f) P2(%.2f,%.2f)', [X1, Y1, X2, Y2]);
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
        SDLK_UP: Y2 := Y2 - 1;
        SDLK_DOWN: Y2 := Y2 + 1;
        SDLK_LEFT: X2 := X2 - 1;
        SDLK_RIGHT: X2 := X2 + 1;
        SDLK_W: Y2 := Y2 - 0.1;
        SDLK_S: Y2 := Y2 + 0.1;
        SDLK_A: X2 := X2 - 0.1;
        SDLK_D: X2 := X2 + 0.1;
        SDLK_R:
        begin
          X2 := 10;
          Y2 := 6;
        end;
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
