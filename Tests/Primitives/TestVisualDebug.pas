program TestVisualDebug;
{<
  Quick visual debug: draws centered-stroke rect/frame cases and saves a PNG.

  Usage:
    ./TestVisualDebug [output.png]
}
{$mode ObjFPC}{$H+}
uses
  SysUtils, CTypes, SDL3, SDL3_image,
  ucCHXSDL3Engine, uCHXSDL3TypeHelpers;

const
  kProgVersion = '0.1';
  kRenderW = 220;
  kRenderH = 180;
  kWinScale = 1;
  kFullScreen = False;
  kRDriver = '';

type
  cVis = class(cCHXSDL3Engine)
  protected
    Saved: Boolean;
    OutName: string;
    procedure Setup; override;
    procedure Finish; override;
    procedure Compute(var ExitProg: Boolean); override;
    procedure Draw; override;
    procedure HandleEvent(const aEvent: TSDL_Event; var Handled: Boolean;
      var ExitProg: Boolean); override;
  end;

procedure cVis.Setup;
begin
  ShowFrameRate := False;
  Saved := False;
  OutName := 'visual_debug.png';
  if ParamCount > 0 then OutName := ParamStr(1);
end;

procedure cVis.Finish;
begin
end;

procedure cVis.Compute(var ExitProg: Boolean);
begin
  if Saved then ExitProg := True;
end;

procedure cVis.Draw;
var
  Surf: PSDL_Surface;
begin
  Render.Clear(0.08, 0.08, 0.08, 1);

  // Case 1: user's case RectBorder(0,0,100,100)
  Render.SetDrawColor(0.15, 0.15, 0.25, 1);
  Render.RectFilled(0, 0, 100, 100);
  Render.SetDrawColor(1, 1, 0, 1);
  Render.RectBorder(0, 0, 100, 100);

  // Mark corners
  Render.SetDrawColor(1, 0, 1, 1);
  Render.Point(0, 0);
  Render.Point(99, 99);

  // Case 2: RectFilled + RectBorder (should border sit half-outside)
  Render.SetDrawColor(0, 0, 0.5, 1);
  Render.RectFilled(120, 10, 40, 30);
  Render.SetDrawColor(1, 0, 0, 1);
  Render.RectBorder(120, 10, 40, 30);

  // Case 3: RectFillOnly + RectBorder (should not overlap)
  Render.SetDrawColor(0, 0.6, 0, 1);
  Render.RectFillOnly(120, 60, 40, 30);
  Render.SetDrawColor(1, 0, 0, 1);
  Render.RectBorder(120, 60, 40, 30);

  // Case 4: combined Rect()
  Render.Rect(120, 110, 40, 30, SDLFColor(1, 0, 0, 1), SDLFColor(0, 0, 0.7, 1));

  // Case 5: FrameFilled + FrameBorder
  Render.SetDrawColor(0, 0, 0.5, 1);
  Render.FrameFilled(10, 120, 40, 30, 4);
  Render.SetDrawColor(1, 0, 0, 1);
  Render.FrameBorder(10, 120, 40, 30, 4);

  // Case 6: Frame() combined
  Render.Frame(60, 120, 40, 30, 4, SDLFColor(1, 0, 0, 1), SDLFColor(0, 0, 0.7, 1));

  // Labels
  Window.PushRenderSize(Window.WindowWidth, Window.WindowHeight);
  Render.SetDrawColor(0.8, 0.8, 0.8, 1);
  Render.DebugText(2, 102, '1: Border(0,0,100,100) yellow on fill');
  Render.DebugText(122, 2, '2: Filled+Border');
  Render.DebugText(122, 52, '3: FillOnly+Border');
  Render.DebugText(122, 102, '4: Rect()');
  Render.DebugText(2, 152, '5: FrameFilled+Border');
  Render.DebugText(62, 152, '6: Frame()');
  Window.PopRenderSize;


  if not Saved then
  begin
    Surf := SDL_RenderReadPixels(Render.SDLRenderer, nil);
    if Surf = nil then
      WriteLn('SDL_RenderReadPixels failed: ', SDL_GetError)
    else
    begin
      if IMG_SavePNG(Surf, PAnsiChar(AnsiString(OutName))) then
        WriteLn('Saved: ', OutName)
      else
        WriteLn('IMG_SavePNG failed: ', SDL_GetError);
      SDL_DestroySurface(Surf);
    end;
    Saved := True;
  end;
end;

procedure cVis.HandleEvent(const aEvent: TSDL_Event; var Handled: Boolean;
  var ExitProg: Boolean);
begin
  inherited HandleEvent(aEvent, Handled, ExitProg);
end;

var
  App: cVis;
  ProgName: string;
begin
  ProgName := ExtractFileName(ParamStr(0));
  ChDir(ExtractFilePath(ParamStr(0)));

  SDL_SetAppMetadata(PAnsiChar(ProgName), kProgVersion,
    PAnsiChar('com.chixpy.' + ProgName));

  App := cVis.Create(True, ProgName, kRenderW, kRenderH, kWinScale,
    kFullScreen, kRDriver);
  try
    App.Run;
  finally
    FreeAndNil(App);
  end;
end.
