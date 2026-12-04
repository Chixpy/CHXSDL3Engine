{ Axis Aligned Rectangle (AABB)

  This file is part of ucCHXSDL3Renderer.

  - Normalized TSDL_Rect is expected. Rects are NOT normalized automatically.
  - SDL on W or H negatives:
    - SDL_RenderRect: Draws the border on the outside of the Rect.
    - SDL_RenderFillRect: Draws as expected.

  (C) 2026 Chixpy https://github.com/Chixpy
}

{
  Rect
}

function cCHXSDL3Renderer.Rect(const aRect: TSDL_FRect;
  const BorderC, FillC: TSDL_FColor): Boolean;
begin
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

function cCHXSDL3Renderer.FPRect(const aRect: TSDL_FRect;
  const BorderC, FillC: TSDL_FColor): Boolean;
begin
  Result := SPRect(RoundRect(aRect), BorderC, FillC);
end;

function cCHXSDL3Renderer.FPRect(const X, Y, W, H: CFloat;
  const BorderC, FillC: TSDL_FColor): Boolean;
begin
  Result := FPRect(SDLFRect(X, Y, W, H), BorderC, FillC);
end;

{
  RectBorder
}

function cCHXSDL3Renderer.RectBorder(const aRect: TSDL_FRect): Boolean;
begin
  // SDL_RenderRect overdraws if W or H less than 2.
  // Drawing it as a filled rect with its actual size.
  if InRange(aRect.W, 0, 2) or InRange(aRect.H, 0, 2) then
    Exit(RectFilled(aRect));

  Result := SDL_RenderRect(SDLRenderer, @aRect);
end;

function cCHXSDL3Renderer.RectBorder(const X, Y, W, H: CFloat): Boolean;
begin
  Result := RectBorder(SDLFRect(X, Y, W, H));
end;

function cCHXSDL3Renderer.SPRectBorder(const aRect: TSDL_FRect): Boolean;
begin
  Result := RectBorder(aRect);
end;

function cCHXSDL3Renderer.SPRectBorder(const X, Y, W, H: CFloat): Boolean;
begin
  Result := RectBorder(X, Y, W, H);
end;

function cCHXSDL3Renderer.FPRectBorder(const aRect: TSDL_FRect): Boolean;
begin
  Result := SPRectBorder(RoundRect(aRect));
end;

function cCHXSDL3Renderer.FPRectBorder(const X, Y, W, H: CFloat): Boolean;
begin
  Result := FPRectBorder(SDLFRect(X, Y, W, H));
end;

{
  RectFilled
}

function cCHXSDL3Renderer.RectFilled(const aRect: TSDL_FRect): Boolean;
begin
  Result := SDL_RenderFillRect(SDLRenderer, @aRect);
end;

function cCHXSDL3Renderer.RectFilled(const X, Y, W, H: CFloat): Boolean;
begin
  Result := RectFilled(SDLFRect(X, Y, W, H));
end;

function cCHXSDL3Renderer.SPRectFilled(const aRect: TSDL_FRect): Boolean;
begin
  Result := RectFilled(aRect);
end;

function cCHXSDL3Renderer.SPRectFilled(const X, Y, W, H: CFloat): Boolean;
begin
  Result := RectFilled(X, Y, W, H);
end;

function cCHXSDL3Renderer.FPRectFilled(const aRect: TSDL_FRect): Boolean;
begin
  Result := SPRectFilled(RoundRect(aRect));
end;

function cCHXSDL3Renderer.FPRectFilled(const X, Y, W, H: CFloat): Boolean;
begin
  Result := FPRectFilled(SDLFRect(X, Y, W, H));
end;

{
  RectFillOnly
}

function cCHXSDL3Renderer.RectFillOnly(aRect: TSDL_FRect): Boolean;
begin
  if InRange(aRect.W, 0, 2) or InRange(aRect.H, 0, 2) then
    Exit(True); // Nothing to fill, but OK.

  aRect.X += 1; aRect.W -= 2;
  aRect.Y += 1; aRect.H -= 2;

  Result := SDL_RenderFillRect(SDLRenderer, @aRect);
end;

function cCHXSDL3Renderer.RectFillOnly(const X, Y, W, H: CFloat): Boolean;
begin
  Result := RectFillOnly(SDLFRect(X, Y, W, H));
end;

function cCHXSDL3Renderer.SPRectFillOnly(const aRect: TSDL_FRect): Boolean;
begin
  Result := RectFillOnly(aRect);
end;

function cCHXSDL3Renderer.SPRectFillOnly(const X, Y, W, H: CFloat): Boolean;
begin
  Result := RectFillOnly(X, Y, W, H);
end;

function cCHXSDL3Renderer.FPRectFillOnly(const aRect: TSDL_FRect): Boolean;
begin
  Result := SPRectFillOnly(RoundRect(aRect));
end;

function cCHXSDL3Renderer.FPRectFillOnly(const X, Y, W, H: CFloat): Boolean;
begin
  Result := FPRectFillOnly(SDLFRect(X, Y, W, H));
end;

(*
  RectsBorder

  ToDo: We can only expose SDL_RenderRects[x] or:
    - SP and FP methods.
    - FillOnly
*)

function cCHXSDL3Renderer.RectsBorderUnsafe(const RArr: TSDLFRectDynArray;
  const idxFirst, Count : CInt): Boolean;
begin
  Result := SDL_RenderRects(SDLRenderer, @RArr[idxFirst], Count)
end;

function cCHXSDL3Renderer.RectsBorder(const RArr: TSDLFRectDynArray;
  const idxFirst : CInt; Count : CInt): Boolean;
begin
  Result := IsValidArrayRange(Length(RArr), idxFirst, Count, 1,
    {$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%});

  if Count > 0 then
    Result := RectsBorderUnsafe(RArr, idxFirst, Count) and Result;
end;

{
  RectsFilled
}

function cCHXSDL3Renderer.RectsFilledUnsafe(const RArr: TSDLFRectDynArray;
  const idxFirst, Count : CInt): Boolean;
begin
  Result := SDL_RenderFillRects(SDLRenderer, @RArr[idxFirst], Count)
end;

function cCHXSDL3Renderer.RectsFilled(const RArr: TSDLFRectDynArray;
  const idxFirst : CInt; Count : CInt): Boolean;
begin
  Result := IsValidArrayRange(Length(RArr), idxFirst, Count, 1,
    {$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%});

  if Count > 0 then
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
