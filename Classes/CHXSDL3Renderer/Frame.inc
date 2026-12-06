{ Frame[x] methods.

  This file is part of ucCHXSDL3Renderer.

  (C) 2026 Chixpy https://github.com/Chixpy
}

{
  Frame
}

function cCHXSDL3Renderer.Frame(const aRect : TSDL_FRect;
  const BorderL, BorderT, BorderR, BorderB : CFloat;
  const BorderC, FillC : TSDL_FColor) : Boolean;
begin
  Result := PushDrawColor(FillC);

  if BorderC = FillC then
  begin
    Result := FrameFilled(aRect, BorderL, BorderT, BorderR, BorderB)
      and Result;
    Exit(PopDrawColor and Result);
  end;

  if FillC.A > 0 then
    Result := FrameFillOnly(aRect, BorderL, BorderT, BorderR, BorderB)
      and Result;

  if BorderC.A > 0 then
  begin
    Result := SetDrawColor(BorderC) and Result;
    Result := FrameBorder(aRect, BorderL, BorderT, BorderR, BorderB)
      and Result;
  end;

  Result := PopDrawColor and Result;
end;

function cCHXSDL3Renderer.Frame(const aRect : TSDL_FRect;
  const BorderV, BorderH : CFloat; const BorderC, FillC : TSDL_FColor)
  : Boolean;
begin
  Result := Frame(aRect, BorderV, BorderH, BorderV, BorderH, BorderC, FillC);
end;

function cCHXSDL3Renderer.Frame(const aRect : TSDL_FRect;
  const BorderW : CFloat; const BorderC, FillC : TSDL_FColor) : Boolean;
begin
  Result := Frame(aRect, BorderW, BorderW, BorderW, BorderW, BorderC, FillC);
end;

function cCHXSDL3Renderer.Frame(const X, Y, W, H, BorderL, BorderT,
  BorderR, BorderB : CFloat; const BorderC, FillC : TSDL_FColor) : Boolean;
begin
  Result := Frame(SDLFRect(X, Y, W, H), BorderL, BorderT, BorderR, BorderB,
    BorderC, FillC);
end;

function cCHXSDL3Renderer.Frame(const X, Y, W, H, BorderV, BorderH : CFloat;
  const BorderC, FillC : TSDL_FColor) : Boolean;
begin
  Result := Frame(SDLFRect(X, Y, W, H), BorderV, BorderH, BorderV, BorderH,
    BorderC, FillC);
end;

function cCHXSDL3Renderer.Frame(const X, Y, W, H, BorderW : CFloat;
  const BorderC, FillC : TSDL_FColor) : Boolean;
begin
  Result := Frame(SDLFRect(X, Y, W, H), BorderW, BorderW, BorderW, BorderW,
    BorderC, FillC);
end;

{
  SPFrame
}

function cCHXSDL3Renderer.SPFrame(const aRect : TSDL_FRect;
  const BorderL, BorderT, BorderR, BorderB : CFloat;
  const BorderC, FillC : TSDL_FColor) : Boolean;
begin
  Result := Frame(aRect, BorderL, BorderT, BorderR, BorderB, BorderC, FillC);
end;

function cCHXSDL3Renderer.SPFrame(const aRect : TSDL_FRect;
  const BorderV, BorderH : CFloat; const BorderC, FillC : TSDL_FColor)
  : Boolean;
begin
  Result := SPFrame(aRect, BorderV, BorderH, BorderV, BorderH, BorderC, FillC);
end;

function cCHXSDL3Renderer.SPFrame(const aRect : TSDL_FRect;
  const BorderW : CFloat; const BorderC, FillC : TSDL_FColor) : Boolean;
begin
  Result := SPFrame(aRect, BorderW, BorderW, BorderW, BorderW, BorderC, FillC);
end;

function cCHXSDL3Renderer.SPFrame(const X, Y, W, H, BorderL, BorderT,
  BorderR, BorderB : CFloat; const BorderC, FillC : TSDL_FColor) : Boolean;
begin
  Result := SPFrame(SDLFRect(X, Y, W, H), BorderL, BorderT, BorderR, BorderB,
    BorderC, FillC);
end;

function cCHXSDL3Renderer.SPFrame(const X, Y, W, H, BorderV, BorderH : CFloat;
  const BorderC, FillC : TSDL_FColor) : Boolean;
begin
  Result := SPFrame(SDLFRect(X, Y, W, H), BorderV, BorderH, BorderV, BorderH,
    BorderC, FillC);
end;

function cCHXSDL3Renderer.SPFrame(const X, Y, W, H, BorderW : CFloat;
  const BorderC, FillC : TSDL_FColor) : Boolean;
begin
  Result := SPFrame(SDLFRect(X, Y, W, H), BorderW, BorderW, BorderW, BorderW,
    BorderC, FillC);
end;

{
  FPFrame
}

function cCHXSDL3Renderer.FPFrame(const aRect : TSDL_FRect;
  BorderL, BorderT, BorderR, BorderB : CFloat;
  const BorderC, FillC : TSDL_FColor) : Boolean;
var
  TempRect : TSDL_FRect;
begin
  TempRect := RoundRect(aRect);
  BorderL := RoundFloat(aRect.X + BorderL) - TempRect.X;
  BorderT := RoundFloat(aRect.Y + BorderT) - TempRect.Y;
  BorderR := TempRect.X + TempRect.W - RoundFloat(aRect.X + aRect.W - BorderR);
  BorderB := TempRect.Y + TempRect.H - RoundFloat(aRect.Y + aRect.H - BorderB);

  Result := Frame(TempRect, BorderL, BorderT, BorderR, BorderB,
    BorderC, FillC);
end;

function cCHXSDL3Renderer.FPFrame(const aRect : TSDL_FRect;
  const BorderV, BorderH : CFloat; const BorderC, FillC : TSDL_FColor)
  : Boolean;
begin
  Result := FPFrame(aRect, BorderV, BorderH, BorderV, BorderH, BorderC, FillC);
end;

function cCHXSDL3Renderer.FPFrame(const aRect : TSDL_FRect;
  const BorderW : CFloat; const BorderC, FillC : TSDL_FColor) : Boolean;
begin
  Result := FPFrame(aRect, BorderW, BorderW, BorderW, BorderW, BorderC, FillC);
end;

function cCHXSDL3Renderer.FPFrame(const X, Y, W, H, BorderL, BorderT,
  BorderR, BorderB : CFloat; const BorderC, FillC : TSDL_FColor) : Boolean;
begin
  Result := FPFrame(SDLFRect(X, Y, W, H), BorderL, BorderT, BorderR, BorderB,
    BorderC, FillC);
end;

function cCHXSDL3Renderer.FPFrame(const X, Y, W, H, BorderV, BorderH : CFloat;
  const BorderC, FillC : TSDL_FColor) : Boolean;
begin
  Result := FPFrame(SDLFRect(X, Y, W, H), BorderV, BorderH, BorderV, BorderH,
    BorderC, FillC);
end;

function cCHXSDL3Renderer.FPFrame(const X, Y, W, H, BorderW : CFloat;
  const BorderC, FillC : TSDL_FColor) : Boolean;
begin
  Result := FPFrame(SDLFRect(X, Y, W, H), BorderW, BorderW, BorderW, BorderW,
    BorderC, FillC);
end;

{
  FrameBorder
}

function cCHXSDL3Renderer.FrameBorder(const aRect : TSDL_FRect;
  const BorderL, BorderT, BorderR, BorderB : CFloat) : Boolean;
var
  aRect2 : TSDL_FRect;
begin
  // A frame thinner than the two 1px borders is just a filled band.
  if (BorderL < 2) or (BorderT < 2) or (BorderR < 2) or (BorderB < 2) then
    Exit(FrameFilled(aRect, BorderL, BorderT, BorderR, BorderB));

  // OuterRect
  Result := RectBorder(aRect);

  // Inner border is the last pixel of each frame band.
  aRect2.W := aRect.W - BorderL - BorderR + 2;
  if (aRect2.W <= 0) then Exit;
  aRect2.H := aRect.H - BorderT - BorderB + 2;
  if (aRect2.H <= 0) then Exit;
  aRect2.X := aRect.X + BorderL - 1;
  aRect2.Y := aRect.Y + BorderT - 1;
  Result := RectBorder(aRect2) and Result;
end;

function cCHXSDL3Renderer.FrameBorder(const aRect : TSDL_FRect;
  const BorderV, BorderH : CFloat) : Boolean;
begin
  Result := FrameBorder(aRect, BorderV, BorderH, BorderV, BorderH);
end;

function cCHXSDL3Renderer.FrameBorder(const aRect : TSDL_FRect;
  const BorderW : CFloat) : Boolean;
begin
  Result := FrameBorder(aRect, BorderW, BorderW, BorderW, BorderW);
end;

function cCHXSDL3Renderer.FrameBorder(const X, Y, W, H,
  BorderL, BorderT, BorderR, BorderB : CFloat) : Boolean;
begin
  Result := FrameBorder(SDLFRect(X, Y, W, H),
    BorderL, BorderT, BorderR, BorderB);
end;

function cCHXSDL3Renderer.FrameBorder(const X, Y, W, H,
  BorderV, BorderH : CFloat) : Boolean;
begin
  Result := FrameBorder(SDLFRect(X, Y, W, H),
    BorderV, BorderH, BorderV, BorderH);
end;

function cCHXSDL3Renderer.FrameBorder(const X, Y, W, H, BorderW : CFloat)
  : Boolean;
begin
  Result := FrameBorder(SDLFRect(X, Y, W, H),
    BorderW, BorderW, BorderW, BorderW);
end;

{
  SPFrameBorder
}

function cCHXSDL3Renderer.SPFrameBorder(const aRect : TSDL_FRect;
  const BorderL, BorderT, BorderR, BorderB : CFloat) : Boolean;
begin
  Result := FrameBorder(aRect, BorderL, BorderT, BorderR, BorderB);
end;

function cCHXSDL3Renderer.SPFrameBorder(const aRect : TSDL_FRect;
  const BorderV, BorderH : CFloat) : Boolean;
begin
  Result := SPFrameBorder(aRect, BorderV, BorderH, BorderV, BorderH);
end;

function cCHXSDL3Renderer.SPFrameBorder(const aRect : TSDL_FRect;
  const BorderW : CFloat) : Boolean;
begin
  Result := SPFrameBorder(aRect, BorderW, BorderW, BorderW, BorderW);
end;

function cCHXSDL3Renderer.SPFrameBorder(const X, Y, W, H,
  BorderL, BorderT, BorderR, BorderB : CFloat) : Boolean;
begin
  Result := SPFrameBorder(SDLFRect(X, Y, W, H),
    BorderL, BorderT, BorderR, BorderB);
end;

function cCHXSDL3Renderer.SPFrameBorder(const X, Y, W, H,
  BorderV, BorderH : CFloat) : Boolean;
begin
  Result := SPFrameBorder(SDLFRect(X, Y, W, H),
    BorderV, BorderH, BorderV, BorderH);
end;

function cCHXSDL3Renderer.SPFrameBorder(const X, Y, W, H, BorderW : CFloat)
  : Boolean;
begin
  Result := SPFrameBorder(SDLFRect(X, Y, W, H),
    BorderW, BorderW, BorderW, BorderW);
end;

{
  FPFrameBorder
}

function cCHXSDL3Renderer.FPFrameBorder(const aRect : TSDL_FRect;
  BorderL, BorderT, BorderR, BorderB : CFloat) : Boolean;
var
  TempRect : TSDL_FRect;
begin
  TempRect := RoundRect(aRect);
  BorderL := RoundFloat(aRect.X + BorderL) - TempRect.X;
  BorderT := RoundFloat(aRect.Y + BorderT) - TempRect.Y;
  BorderR := TempRect.X + TempRect.W - RoundFloat(aRect.X + aRect.W - BorderR);
  BorderB := TempRect.Y + TempRect.H - RoundFloat(aRect.Y + aRect.H - BorderB);

  Result := FrameBorder(TempRect, BorderL, BorderT, BorderR, BorderB);
end;

function cCHXSDL3Renderer.FPFrameBorder(const aRect : TSDL_FRect;
  const BorderV, BorderH : CFloat) : Boolean;
begin
  Result := FPFrameBorder(aRect, BorderV, BorderH, BorderV, BorderH);
end;

function cCHXSDL3Renderer.FPFrameBorder(const aRect : TSDL_FRect;
  const BorderW : CFloat) : Boolean;
begin
  Result := FPFrameBorder(aRect, BorderW, BorderW, BorderW, BorderW);
end;

function cCHXSDL3Renderer.FPFrameBorder(const X, Y, W, H,
  BorderL, BorderT, BorderR, BorderB : CFloat) : Boolean;
begin
  Result := FPFrameBorder(SDLFRect(X, Y, W, H),
    BorderL, BorderT, BorderR, BorderB);
end;

function cCHXSDL3Renderer.FPFrameBorder(const X, Y, W, H,
  BorderV, BorderH : CFloat) : Boolean;
begin
  Result := FPFrameBorder(SDLFRect(X, Y, W, H),
    BorderV, BorderH, BorderV, BorderH);
end;

function cCHXSDL3Renderer.FPFrameBorder(const X, Y, W, H, BorderW : CFloat)
  : Boolean;
begin
  Result := FPFrameBorder(SDLFRect(X, Y, W, H),
    BorderW, BorderW, BorderW, BorderW);
end;

{
  FrameFilled
}

function cCHXSDL3Renderer.FrameFilled(const aRect : TSDL_FRect;
  const BorderL, BorderT, BorderR, BorderB : CFloat) : Boolean;
var
  aBand : TSDL_FRect;
  R : TSDL_FRect;
begin
  // Centered stroke: expand logical rect by 0.5 on each side.
  R.X := aRect.X - 0.5; R.Y := aRect.Y - 0.5;
  R.W := aRect.W + 1;   R.H := aRect.H + 1;

  // Left
  aBand.X := R.X; aBand.Y := R.Y + BorderT;
  aBand.W := BorderL; aBand.H := R.H - BorderT;
  Result := RectFilled(aBand);

  // Top
  aBand.X := R.X; aBand.Y := R.Y;
  aBand.W := R.W - BorderR; aBand.H := BorderT;
  Result := RectFilled(aBand) and Result;

  // Right
  aBand.X := R.X + R.W - BorderR; aBand.Y := R.Y;
  aBand.W := BorderR; aBand.H := R.H - BorderB;
  Result := RectFilled(aBand) and Result;

  // Bottom
  aBand.X := R.X + BorderL; aBand.Y := R.Y + R.H - BorderB;
  aBand.W := R.W - BorderL; aBand.H := BorderB;
  Result := RectFilled(aBand) and Result;
end;

function cCHXSDL3Renderer.FrameFilled(const aRect : TSDL_FRect;
  const BorderV, BorderH : CFloat) : Boolean;
begin
  Result := FrameFilled(aRect, BorderV, BorderH, BorderV, BorderH);
end;

function cCHXSDL3Renderer.FrameFilled(const aRect : TSDL_FRect;
  const BorderW : CFloat) : Boolean;
begin
  Result := FrameFilled(aRect, BorderW, BorderW, BorderW, BorderW);
end;

function cCHXSDL3Renderer.FrameFilled(const X, Y, W, H,
  BorderL, BorderT, BorderR, BorderB : CFloat) : Boolean;
begin
  Result := FrameFilled(SDLFRect(X, Y, W, H),
    BorderL, BorderT, BorderR, BorderB);
end;

function cCHXSDL3Renderer.FrameFilled(const X, Y, W, H,
  BorderV, BorderH : CFloat) : Boolean;
begin
  Result := FrameFilled(SDLFRect(X, Y, W, H),
    BorderV, BorderH, BorderV, BorderH);
end;

function cCHXSDL3Renderer.FrameFilled(const X, Y, W, H, BorderW : CFloat)
  : Boolean;
begin
  Result := FrameFilled(SDLFRect(X, Y, W, H),
    BorderW, BorderW, BorderW, BorderW);
end;

{
  SPFrameFilled
}

function cCHXSDL3Renderer.SPFrameFilled(const aRect : TSDL_FRect;
  const BorderL, BorderT, BorderR, BorderB : CFloat) : Boolean;
begin
  Result := FrameFilled(aRect, BorderL, BorderT, BorderR, BorderB);
end;

function cCHXSDL3Renderer.SPFrameFilled(const aRect : TSDL_FRect;
  const BorderV, BorderH : CFloat) : Boolean;
begin
  Result := SPFrameFilled(aRect, BorderV, BorderH, BorderV, BorderH);
end;

function cCHXSDL3Renderer.SPFrameFilled(const aRect : TSDL_FRect;
  const BorderW : CFloat) : Boolean;
begin
  Result := SPFrameFilled(aRect, BorderW, BorderW, BorderW, BorderW);
end;

function cCHXSDL3Renderer.SPFrameFilled(const X, Y, W, H,
  BorderL, BorderT, BorderR, BorderB : CFloat) : Boolean;
begin
  Result := SPFrameFilled(SDLFRect(X, Y, W, H),
    BorderL, BorderT, BorderR, BorderB);
end;

function cCHXSDL3Renderer.SPFrameFilled(const X, Y, W, H,
  BorderV, BorderH : CFloat) : Boolean;
begin
  Result := SPFrameFilled(SDLFRect(X, Y, W, H),
    BorderV, BorderH, BorderV, BorderH);
end;

function cCHXSDL3Renderer.SPFrameFilled(const X, Y, W, H, BorderW : CFloat)
  : Boolean;
begin
  Result := SPFrameFilled(SDLFRect(X, Y, W, H),
    BorderW, BorderW, BorderW, BorderW);
end;

{
  FPFrameFilled
}

function cCHXSDL3Renderer.FPFrameFilled(const aRect : TSDL_FRect;
  BorderL, BorderT, BorderR, BorderB : CFloat) : Boolean;
var
  TempRect : TSDL_FRect;
begin
  TempRect := RoundRect(aRect);
  BorderL := RoundFloat(aRect.X + BorderL) - TempRect.X;
  BorderT := RoundFloat(aRect.Y + BorderT) - TempRect.Y;
  BorderR := TempRect.X + TempRect.W - RoundFloat(aRect.X + aRect.W - BorderR);
  BorderB := TempRect.Y + TempRect.H - RoundFloat(aRect.Y + aRect.H - BorderB);

  Result := FrameFilled(TempRect, BorderL, BorderT, BorderR, BorderB);
end;

function cCHXSDL3Renderer.FPFrameFilled(const aRect : TSDL_FRect;
  const BorderV, BorderH : CFloat) : Boolean;
begin
  Result := FPFrameFilled(aRect, BorderV, BorderH, BorderV, BorderH);
end;

function cCHXSDL3Renderer.FPFrameFilled(const aRect : TSDL_FRect;
  const BorderW : CFloat) : Boolean;
begin
  Result := FPFrameFilled(aRect, BorderW, BorderW, BorderW, BorderW);
end;

function cCHXSDL3Renderer.FPFrameFilled(const X, Y, W, H,
  BorderL, BorderT, BorderR, BorderB : CFloat) : Boolean;
begin
  Result := FPFrameFilled(SDLFRect(X, Y, W, H),
    BorderL, BorderT, BorderR, BorderB);
end;

function cCHXSDL3Renderer.FPFrameFilled(const X, Y, W, H,
  BorderV, BorderH : CFloat) : Boolean;
begin
  Result := FPFrameFilled(SDLFRect(X, Y, W, H),
    BorderV, BorderH, BorderV, BorderH);
end;

function cCHXSDL3Renderer.FPFrameFilled(const X, Y, W, H, BorderW : CFloat)
  : Boolean;
begin
  Result := FPFrameFilled(SDLFRect(X, Y, W, H),
    BorderW, BorderW, BorderW, BorderW);
end;

{
  FrameFillOnly
}

function cCHXSDL3Renderer.FrameFillOnly(aRect : TSDL_FRect;
  BorderL, BorderT, BorderR, BorderB : CFloat) : Boolean;
var
  aBand : TSDL_FRect;
  R : TSDL_FRect;
begin
  // Centered stroke: inset logical rect by 0.5 on each side.
  R.X := aRect.X + 0.5; R.Y := aRect.Y + 0.5;
  R.W := aRect.W - 1;   R.H := aRect.H - 1;

  if (R.W <= 0) or (R.H <= 0) then Exit(True);

  // BWidth includes the 1px border; remove it for fill-only.
  if BorderL <= 1 then BorderL := 0 else BorderL -= 1;
  if BorderT <= 1 then BorderT := 0 else BorderT -= 1;
  if BorderR <= 1 then BorderR := 0 else BorderR -= 1;
  if BorderB <= 1 then BorderB := 0 else BorderB -= 1;

  // Left
  aBand.X := R.X; aBand.Y := R.Y + BorderT;
  aBand.W := BorderL; aBand.H := R.H - BorderT;
  Result := RectFilled(aBand);

  // Top
  aBand.X := R.X; aBand.Y := R.Y;
  aBand.W := R.W - BorderR; aBand.H := BorderT;
  Result := RectFilled(aBand) and Result;

  // Right
  aBand.X := R.X + R.W - BorderR; aBand.Y := R.Y;
  aBand.W := BorderR; aBand.H := R.H - BorderB;
  Result := RectFilled(aBand) and Result;

  // Bottom
  aBand.X := R.X + BorderL; aBand.Y := R.Y + R.H - BorderB;
  aBand.W := R.W - BorderL; aBand.H := BorderB;
  Result := RectFilled(aBand) and Result;
end;

function cCHXSDL3Renderer.FrameFillOnly(const aRect : TSDL_FRect;
  const BorderV, BorderH : CFloat) : Boolean;
begin
  Result := FrameFillOnly(aRect, BorderV, BorderH, BorderV, BorderH);
end;

function cCHXSDL3Renderer.FrameFillOnly(const aRect : TSDL_FRect;
  const BorderW : CFloat) : Boolean;
begin
  Result := FrameFillOnly(aRect, BorderW, BorderW, BorderW, BorderW);
end;

function cCHXSDL3Renderer.FrameFillOnly(const X, Y, W, H,
  BorderL, BorderT, BorderR, BorderB : CFloat) : Boolean;
begin
  Result := FrameFillOnly(SDLFRect(X, Y, W, H),
    BorderL, BorderT, BorderR, BorderB);
end;

function cCHXSDL3Renderer.FrameFillOnly(const X, Y, W, H,
  BorderV, BorderH : CFloat) : Boolean;
begin
  Result := FrameFillOnly(X, Y, W, H, BorderV, BorderH, BorderV, BorderH);
end;

function cCHXSDL3Renderer.FrameFillOnly(const X, Y, W, H, BorderW : CFloat)
  : Boolean;
begin
  Result := FrameFillOnly(X, Y, W, H, BorderW, BorderW, BorderW, BorderW);
end;

{
  SPFrameFillOnly
}

function cCHXSDL3Renderer.SPFrameFillOnly(const aRect : TSDL_FRect;
  const BorderL, BorderT, BorderR, BorderB : CFloat) : Boolean;
begin
  Result := FrameFillOnly(aRect, BorderL, BorderT, BorderR, BorderB);
end;

function cCHXSDL3Renderer.SPFrameFillOnly(const aRect : TSDL_FRect;
  const BorderV, BorderH : CFloat) : Boolean;
begin
  Result := SPFrameFillOnly(aRect, BorderV, BorderH, BorderV, BorderH);
end;

function cCHXSDL3Renderer.SPFrameFillOnly(const aRect : TSDL_FRect;
  const BorderW : CFloat) : Boolean;
begin
  Result := SPFrameFillOnly(aRect, BorderW, BorderW, BorderW, BorderW);
end;

function cCHXSDL3Renderer.SPFrameFillOnly(const X, Y, W, H,
  BorderL, BorderT, BorderR, BorderB : CFloat) : Boolean;
begin
  Result := SPFrameFillOnly(SDLFRect(X, Y, W, H),
    BorderL, BorderT, BorderR, BorderB);
end;

function cCHXSDL3Renderer.SPFrameFillOnly(const X, Y, W, H,
  BorderV, BorderH : CFloat) : Boolean;
begin
  Result := SPFrameFillOnly(X, Y, W, H, BorderV, BorderH, BorderV, BorderH);
end;

function cCHXSDL3Renderer.SPFrameFillOnly(const X, Y, W, H, BorderW : CFloat)
  : Boolean;
begin
  Result := SPFrameFillOnly(X, Y, W, H, BorderW, BorderW, BorderW, BorderW);
end;

{
  FPFrameFillOnly
}

function cCHXSDL3Renderer.FPFrameFillOnly(const aRect : TSDL_FRect;
  BorderL, BorderT, BorderR, BorderB : CFloat) : Boolean;
var
  TempRect : TSDL_FRect;
begin
  TempRect := RoundRect(aRect);
  BorderL := RoundFloat(aRect.X + BorderL) - TempRect.X;
  BorderT := RoundFloat(aRect.Y + BorderT) - TempRect.Y;
  BorderR := TempRect.X + TempRect.W - RoundFloat(aRect.X + aRect.W - BorderR);
  BorderB := TempRect.Y + TempRect.H - RoundFloat(aRect.Y + aRect.H - BorderB);

  Result := FrameFillOnly(TempRect, BorderL, BorderT, BorderR, BorderB);
end;

function cCHXSDL3Renderer.FPFrameFillOnly(const aRect : TSDL_FRect;
  const BorderV, BorderH : CFloat) : Boolean;
begin
  Result := FPFrameFillOnly(aRect, BorderV, BorderH, BorderV, BorderH);
end;

function cCHXSDL3Renderer.FPFrameFillOnly(const aRect : TSDL_FRect;
  const BorderW : CFloat) : Boolean;
begin
  Result := FPFrameFillOnly(aRect, BorderW, BorderW, BorderW, BorderW);
end;

function cCHXSDL3Renderer.FPFrameFillOnly(const X, Y, W, H,
  BorderL, BorderT, BorderR, BorderB : CFloat) : Boolean;
begin
  Result := FPFrameFillOnly(SDLFRect(X, Y, W, H),
    BorderL, BorderT, BorderR, BorderB);
end;

function cCHXSDL3Renderer.FPFrameFillOnly(const X, Y, W, H,
  BorderV, BorderH : CFloat) : Boolean;
begin
  Result := FPFrameFillOnly(X, Y, W, H, BorderV, BorderH, BorderV, BorderH);
end;

function cCHXSDL3Renderer.FPFrameFillOnly(const X, Y, W, H, BorderW : CFloat)
  : Boolean;
begin
  Result := FPFrameFillOnly(X, Y, W, H, BorderW, BorderW, BorderW, BorderW);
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
