{ Axis Aligned Rectangle (AABB)

  This file is part of ucCHXSDL3Renderer.

  (C) 2026 Chixpy https://github.com/Chixpy
}

resourcestring
  ksInfiniteRectFmt = '%s(%s) %s: Non-finite rectangle';

function CHXSDL3FPRectFinite(const aRect : TSDL_FRect) : Boolean; inline;
begin
  Result := CHXSDL3IsFinite(aRect.X) and CHXSDL3IsFinite(aRect.Y)
    and CHXSDL3IsFinite(aRect.W) and CHXSDL3IsFinite(aRect.H);
end;

function CHXSDL3RoundFPRect(const aRect : TSDL_FRect) : TSDL_FRect;
var
  RoundedX, RoundedY, RoundedRight, RoundedBottom : CFloat;
begin
  RoundedX := CHXSDL3Round(aRect.X);
  RoundedY := CHXSDL3Round(aRect.Y);
  RoundedRight := CHXSDL3Round(aRect.X + aRect.W);
  RoundedBottom := CHXSDL3Round(aRect.Y + aRect.H);

  Result.X := RoundedX;
  Result.Y := RoundedY;
  // Full Pixel rounds both edges; X+W/Y+H remains exclusive for filled rects.
  Result.W := RoundedRight - RoundedX;
  Result.H := RoundedBottom - RoundedY;
end;

{
  Rect[x]
}

function cCHXSDL3Renderer.Rect(const aRect: TSDL_FRect;
  const BorderC, FillC: TSDL_FColor): Boolean;
begin
  if not CHXSDL3FPRectFinite(aRect) then
  begin
    SDL_SetError(PChar(ksInfiniteRectFmt),
      [{$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%}]);
    Exit(False);
  end;

  Result := PushDrawColor(FillC);

  if BorderC = FillC then
  begin
    Result := RectFilled(aRect)
      and Result;
    Exit(PopDrawColor and Result);
  end;

  if FillC.A > 0 then
    Result := RectFillOnly(aRect)
      and Result;

  if BorderC.A > 0 then
    Result := SetDrawColor(BorderC) // Don't Push
      and RectBorder(aRect)
      and Result;

  Result := PopDrawColor and Result;
end;

function cCHXSDL3Renderer.Rect(const X, Y, W, H: CFloat;
  const BorderC, FillC: TSDL_FColor): Boolean;
begin
  Result := Rect(SDLFRect(X, Y, W, H), BorderC, FillC);
end;

function cCHXSDL3Renderer.RectBorder(aRect: TSDL_FRect): Boolean;
begin
  if not CHXSDL3FPRectFinite(aRect) then
  begin
    SDL_SetError(PChar(ksInfiniteRectFmt),
      [{$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%}]);
    Exit(False);
  end;

  {$IFDEF InvertDraw}
  // Crazy hack:
  //   In my tests, drawing with negative Rects is faster that normalized ones.
  if aRect.W > 0 then
    begin aRect.X += aRect.W; aRect.W := -aRect.W end;
  if aRect.H > 0 then
    begin aRect.Y += aRect.H; aRect.H := -aRect.H end;
  {$ENDIF}

  // Overdraws itself if W or H less than 2. Draw it as a filled rect with
  // its actual size.
  if (Abs(aRect.W) < 2) or (Abs(aRect.H) < 2) then
    Exit(SDL_RenderFillRect(SDLRenderer, @aRect));

  // When rendering a Rect with negative W or H values SDL draws its borders
  // in the outside of the Rect. We want to keep consistency in border
  // position with positive ones.
  if aRect.W < 0 then
    begin aRect.X -= 1; aRect.W += 2; end;
  if aRect.H < 0 then
    begin aRect.Y -= 1; aRect.H += 2; end;

  // SDL draws a 1px border, including corners once; W/H may be negative.
  Result := SDL_RenderRect(SDLRenderer, @aRect);
end;

function cCHXSDL3Renderer.RectBorder(const X, Y, W, H: CFloat): Boolean;
begin
  Result := RectBorder(SDLFRect(X, Y, W, H));
end;

function cCHXSDL3Renderer.RectFilled(aRect: TSDL_FRect): Boolean;
begin
  if not CHXSDL3FPRectFinite(aRect) then
  begin
    SDL_SetError(PChar(ksInfiniteRectFmt),
      [{$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%}]);
    Exit(False);
  end;

  {$IFDEF InvertDraw}
  // Crazy hack:
  //   In my tests, drawing with negative Rects is faster that normalized ones.
  if aRect.W > 0 then
    begin aRect.X += aRect.W; aRect.W := -aRect.W end;
  if aRect.H > 0 then
    begin aRect.Y += aRect.H; aRect.H := -aRect.H end;
  {$ENDIF}

  Result := SDL_RenderFillRect(SDLRenderer, @aRect);
end;

function cCHXSDL3Renderer.RectFilled(const X, Y, W, H: CFloat): Boolean;
begin
  Result := RectFilled(SDLFRect(X, Y, W, H));
end;

function cCHXSDL3Renderer.RectFillOnly(aRect: TSDL_FRect): Boolean;
begin
  if not CHXSDL3FPRectFinite(aRect) then
  begin
    SDL_SetError(PChar(ksInfiniteRectFmt),
      [{$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%}]);
    Exit(False);
  end;

  {$IFDEF InvertDraw}
    // Crazy hack:
    // In my tests, drawing with negative Rects is faster that normalized ones.
    if aRect.W > 0 then
      begin aRect.X += aRect.W; aRect.W := -aRect.W end;
    if aRect.H > 0 then
      begin aRect.Y += aRect.H; aRect.H := -aRect.H end;
  {$ENDIF}

  // Nothing to fill but OK.
  if (Abs(aRect.W) <= 2) or (Abs(aRect.H) <= 2) then
    Exit(True);

  // Inner Rect
  if aRect.W > 0 then
  begin aRect.X += 1; aRect.W -= 2; end
  else begin aRect.X -= 1; aRect.W += 2; end;

  if aRect.H > 0 then
  begin aRect.Y += 1; aRect.H -= 2; end
  else begin aRect.Y -= 1; aRect.H += 2; end;

  Result := SDL_RenderFillRect(SDLRenderer, @aRect);
end;

function cCHXSDL3Renderer.RectFillOnly(const X, Y, W, H: CFloat): Boolean;
begin
  Result := RectFillOnly(SDLFRect(X, Y, W, H));
end;

{
  SPRect[x]
}

function cCHXSDL3Renderer.SPRect(const aRect: TSDL_FRect;
  const BorderC, FillC: TSDL_FColor): Boolean;
begin
  Result := Rect(aRect, BorderC, FillC);
end;

function cCHXSDL3Renderer.SPRect(const X, Y, W, H: CFloat;
  const BorderC, FillC: TSDL_FColor): Boolean;
begin
  Result := Rect(X, Y, W, H, BorderC, FillC);
end;

function cCHXSDL3Renderer.SPRectBorder(const aRect: TSDL_FRect): Boolean;
begin
  Result := RectBorder(aRect);
end;

function cCHXSDL3Renderer.SPRectBorder(const X, Y, W, H: CFloat): Boolean;
begin
  Result := RectBorder(X, Y, W, H);
end;

function cCHXSDL3Renderer.SPRectFilled(const aRect: TSDL_FRect): Boolean;
begin
  Result := RectFilled(aRect);
end;

function cCHXSDL3Renderer.SPRectFilled(const X, Y, W, H: CFloat): Boolean;
begin
  Result := RectFilled(X, Y, W, H);
end;

function cCHXSDL3Renderer.SPRectFillOnly(const aRect: TSDL_FRect): Boolean;
begin
  Result := RectFillOnly(aRect);
end;

function cCHXSDL3Renderer.SPRectFillOnly(const X, Y, W, H: CFloat): Boolean;
begin
  Result := RectFillOnly(X, Y, W, H);
end;

{
  FPRect[x]: Full Pixel axis-aligned rectangle.
}

function cCHXSDL3Renderer.FPRect(const aRect: TSDL_FRect;
  const BorderC, FillC: TSDL_FColor): Boolean;
begin
  if not CHXSDL3FPRectFinite(aRect) then
  begin
    SDL_SetError(PChar(ksInfiniteRectFmt),
      [{$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%}]);
    Exit(False);
  end;

  Result := SPRect(CHXSDL3RoundFPRect(aRect), BorderC, FillC);
end;

function cCHXSDL3Renderer.FPRect(const X, Y, W, H: CFloat;
  const BorderC, FillC: TSDL_FColor): Boolean;
begin
  Result := FPRect(SDLFRect(X, Y, W, H), BorderC, FillC);
end;

function cCHXSDL3Renderer.FPRectBorder(const aRect: TSDL_FRect): Boolean;
begin
  if not CHXSDL3FPRectFinite(aRect) then
  begin
    SDL_SetError(PChar(ksInfiniteRectFmt),
      [{$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%}]);
    Exit(False);
  end;

  Result := SPRectBorder(CHXSDL3RoundFPRect(aRect));
end;

function cCHXSDL3Renderer.FPRectBorder(const X, Y, W, H: CFloat): Boolean;
begin
  Result := FPRectBorder(SDLFRect(X, Y, W, H));
end;

function cCHXSDL3Renderer.FPRectFilled(const aRect: TSDL_FRect): Boolean;
begin
  if not CHXSDL3FPRectFinite(aRect) then
  begin
    SDL_SetError(PChar(ksInfiniteRectFmt),
      [{$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%}]);
    Exit(False);
  end;

  Result := SPRectFilled(CHXSDL3RoundFPRect(aRect));
end;

function cCHXSDL3Renderer.FPRectFilled(const X, Y, W, H: CFloat): Boolean;
begin
  Result := FPRectFilled(SDLFRect(X, Y, W, H));
end;

function cCHXSDL3Renderer.FPRectFillOnly(const aRect: TSDL_FRect): Boolean;
begin
  if not CHXSDL3FPRectFinite(aRect) then
  begin
    SDL_SetError(PChar(ksInfiniteRectFmt),
      [{$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%}]);
    Exit(False);
  end;

  Result := SPRectFillOnly(CHXSDL3RoundFPRect(aRect));
end;

function cCHXSDL3Renderer.FPRectFillOnly(const X, Y, W, H: CFloat): Boolean;
begin
  Result := FPRectFillOnly(SDLFRect(X, Y, W, H));
end;

(*
  Rects

  ToDo:

  - ¿"Optimize" Rects with {.$IFDEF InvertDraw}?
    It doesn't seem to be worth copying and modifying an array.
    But more testing is needed.
  - SP and FP methods.
*)

function cCHXSDL3Renderer.RectsBorderUnsafe(const RArr: TSDLFRectDynArray;
  const idxFirst, Count : CInt): Boolean;
begin
  Result := SDL_RenderRects(SDLRenderer, @RArr[idxFirst], Count)
end;

function cCHXSDL3Renderer.RectsBorder(const RArr: TSDLFRectDynArray;
  const idxFirst : CInt; Count : CInt): Boolean;
begin
  Result := IsValidArrayRange(Length(RArr), idxFirst, Count,
    {$I %LINE%}, {$I %CURRENTROUTINE%});
  if Count <= 0 then Exit;
  // Draw althougth Result = False. Count is updated with valid number of items
  Result := RectsBorderUnsafe(RArr, idxFirst, Count) and Result;
end;

function cCHXSDL3Renderer.RectsFilledUnsafe(const RArr: TSDLFRectDynArray;
  const idxFirst, Count : CInt): Boolean;
begin
  Result := SDL_RenderFillRects(SDLRenderer, @RArr[idxFirst], Count)
end;

function cCHXSDL3Renderer.RectsFilled(const RArr: TSDLFRectDynArray;
  const idxFirst : CInt; Count : CInt): Boolean;
begin
  Result := IsValidArrayRange(Length(RArr), idxFirst, Count,
    {$I %LINE%}, {$I %CURRENTROUTINE%});
  if Count <= 0 then Exit;
  // Draw althougth Result = False. Count is updated with valid number of items
  Result := RectsFilledUnsafe(RArr, idxFirst, Count) and Result;
end;
{< This source is free software; you can redistribute it and/or modify it under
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
