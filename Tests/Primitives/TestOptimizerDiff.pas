program TestOptimizerDiff;
{<
  Minimal visual reproducer for optimized-build differences.

  Green shapes use only `SPRectFilled`/`SPPoint`, which are stable in the
  current compiler. Red shapes use `SPLine`.

  Debug build: green and red shapes should match.
  Release build: the red horizontal line starts at X=0, the vertical line is
  missing and the diagonal is shifted.

  Build with `-B` so the renderer units are rebuilt with the selected mode:

    ./build.sh TestOptimizerDiff.pas -B
    ./build.sh TestOptimizerDiff.pas -dRELEASE -B

  (C) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}
uses
  SysUtils, CTypes, SDL3, ucCHXSDL3Engine, uCHXSDL3TypeHelpers;

const
  kProgVersion = '1.0';
  kRenderH = 200;
  kRenderW = 240;
  kWinScale = 4;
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
    ShowHelp : Boolean;

    procedure DrawRefLine(const X1, Y1, X2, Y2 : Integer);
    procedure DrawShapes;
    procedure DrawHelp;
  end;

{ cSDL3Eng }

procedure cSDL3Eng.DrawRefLine(const X1, Y1, X2, Y2 : Integer);
var
  X, Y, DX, DY, SX, SY, Err, E2 : Integer;
begin
  X := X1; Y := Y1;
  DX := Abs(X2 - X1);
  DY := -Abs(Y2 - Y1);
  if X1 < X2 then SX := 1 else SX := -1;
  if Y1 < Y2 then SY := 1 else SY := -1;
  Err := DX + DY;

  while True do
  begin
    Render.SPPoint(X, Y);
    if (X = X2) and (Y = Y2) then Break;

    E2 := 2 * Err;
    if E2 >= DY then
    begin
      Inc(Err, DY);
      Inc(X, SX);
    end;
    if E2 <= DX then
    begin
      Inc(Err, DX);
      Inc(Y, SY);
    end;
  end;
end;

procedure cSDL3Eng.DrawShapes;
begin
  // Horizontal: reference and SPLine on separate rows.
  Render.SetDrawColor(0, 1, 0, 1);
  Render.SPRectFilled(20, 35, 51, 1);

  Render.SetDrawColor(1, 0, 0, 1);
  Render.SPLine(20, 45, 70, 45);

  // Vertical: reference and SPLine side by side.
  Render.SetDrawColor(0, 1, 0, 1);
  Render.SPRectFilled(20, 65, 1, 41);

  Render.SetDrawColor(1, 0, 0, 1);
  Render.SPLine(50, 65, 50, 105);

  // Diagonal: reference and SPLine side by side.
  Render.SetDrawColor(0, 1, 0, 1);
  DrawRefLine(20, 125, 60, 165);

  Render.SetDrawColor(1, 0, 0, 1);
  Render.SPLine(140, 125, 180, 165);
end;

procedure cSDL3Eng.Setup;
begin
  ShowFrameRate := True;
  ShowHelp := True;
end;

procedure cSDL3Eng.Finish;
begin

end;

procedure cSDL3Eng.Compute(var ExitProg : Boolean);
begin

end;

procedure cSDL3Eng.Draw;
begin
  Render.Clear(0.05);
  DrawShapes;

  if ShowHelp then DrawHelp;
end;

procedure cSDL3Eng.DrawHelp;
begin
  Window.PushRenderSize(Window.WindowWidth div 2, Window.WindowHeight div 2);
  Render.PushDrawColor(1, 1, 1);
  Render.DebugText(4, 4, 'Green: reference');
  Render.DebugText(4, 14, 'Red: SPLine');
  Render.DebugText(4, 24, 'Debug: both match');
  Render.DebugText(4, 34, 'Release: red differs');
  Render.DebugText(4, 54, '[F1] Toggle this text');
  Render.DebugText(4, 64, '[Q] Quit');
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

        SDLK_F1 : ShowHelp := not ShowHelp;

        SDLK_Q : ExitProg := True;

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
  at <http://www.gnu.org/copyleft/gpl.html>.  You can also obtain it by writing
  to the Free Software Foundation, Inc., 59 Temple Place - Suite 330, Boston,
  MA 02111-1307, USA.
}
