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

function cCHXSDL3Renderer.FrameBorder(aRect : TSDL_FRect;
  BorderL, BorderT, BorderR, BorderB : CFloat) : Boolean;
var
  aValue : CFloat;
begin
  if (aRect.W <= 0)  or (aRect.H <= 0) then
    Exit(True);

  // OuterRect
  Result := RectBorder(aRect);

  // InnerRect
  aRect.W := aRect.W - BorderL - BorderR;
  if (aRect.W < -1) then Exit;
  aRect.H := aRect.H - BorderT - BorderB;
  if (aRect.H < -1) then Exit;
  aRect.X := aRect.X + BorderL;
  aRect.Y := aRect.Y + BorderT;

  if (BorderL >= 1) and (BorderT >= 1)
    and (BorderR >= 1) and (BorderB >= 1) then
    Exit(RectBorder(aRect) and Result);

  // InnerRect overlaps OuterRect.
  if (BorderL < 1) then
  begin
    aValue := (0.5 - BorderL);
    aRect.X += aValue; aRect.W -= aValue;
  end
  else
  begin
    aRect.X -= 0.5; aRect.W += 0.5; BorderL := 1;
  end;

  if (BorderT < 1) then
  begin
    aValue := (0.5 - BorderT);
    aRect.Y += aValue; aRect.H -= aValue;
  end
  else
  begin
    aRect.Y -= 0.5; aRect.H += 0.5; BorderT := 1;
  end;

  if (BorderR < 1) then
  begin
    aRect.W := aRect.W + BorderR - 0.5;
  end
  else
  begin
    aRect.W += 0.5; BorderR := 1;
  end;

  if (BorderB < 1) then
  begin
    aRect.H := aRect.H + BorderB - 0.5;
  end
  else
  begin
  aRect.H += 0.5; BorderB := 1;
  end;

  Result := FrameFilled(aRect, BorderL, BorderT, BorderR, BorderB) and Result;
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
begin
  if (aRect.W <= 0)  or (aRect.H <= 0) then
    Exit(True);

  if (aRect.W <= BorderL + BorderR)
  or (aRect.H <= BorderT + BorderB) then
    Exit(RectFilled(aRect));

  Result := True;

  // Left
  aBand.W := BorderL; aBand.H := aRect.H - BorderT;
  if not((aBand.W <= 0) or (aBand.H <= 0)) then
  begin
    aBand.X := aRect.X; aBand.Y := aRect.Y + BorderT;
    Result := RectFilled(aBand) and Result;
  end;

  // Top
  aBand.W := aRect.W - BorderR; aBand.H := BorderT;
  if not((aBand.W <= 0) or (aBand.H <= 0)) then
  begin
    aBand.X := aRect.X; aBand.Y := aRect.Y;
    Result := RectFilled(aBand) and Result;
  end;

  // Right
  aBand.W := BorderR; aBand.H := aRect.H - BorderB;
  if not((aBand.W <= 0) or (aBand.H <= 0)) then
  begin
    aBand.X := aRect.X + aRect.W - BorderR; aBand.Y := aRect.Y;
    Result := RectFilled(aBand) and Result;
  end;

  // Bottom
  aBand.W := aRect.W - BorderL; aBand.H := BorderB;
  if not((aBand.W <= 0) or (aBand.H <= 0)) then
  begin
    aBand.X := aRect.X + BorderL; aBand.Y := aRect.Y + aRect.H - BorderB;
    Result := RectFilled(aBand) and Result;
  end;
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
begin
  if (aRect.W <= 1)  or (aRect.H <= 1) then
    Exit(True);

  // Centered stroke: inset logical rect by 0.5 on each side.
  aRect.X += 0.5; aRect.Y += 0.5; aRect.W -= 1; aRect.H -= 1;
  BorderL -= 1; BorderT -= 1; BorderR -= 1; BorderB -= 1;

  Result := FrameFilled(aRect, BorderL, BorderT, BorderR, BorderB);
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
