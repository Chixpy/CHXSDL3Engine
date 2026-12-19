{%MainUnit ../ucCHXSDL3Renderer.pas}
{ RingC / RingE methods.

  This file is part of ucCHXSDL3Renderer.

  (C) 2026 Chixpy https://github.com/Chixpy
}

{
  Ring auxiliar methods
}

function cCHXSDL3Renderer.RingBandFilled(
  const POuter, PInner : TSDLFPointDynArray) : Boolean;
var
  PArr : TSDLFPointDynArray;
  Indices : array of Cardinal;
  FColor : TSDL_FColor;
  N, i, j, NextI : CInt;
begin
  N := Length(POuter);
  if (N < 3) or (Length(PInner) <> N) then Exit(False);

  // Both outlines are stored together: [outer 0..N-1] + [inner 0..N-1].
  SetLength(PArr, N * 2);
  for i := 0 to N - 1 do
  begin
    PArr[i] := POuter[i];
    PArr[N + i] := PInner[i];
  end;

  // Every segment is a quad: O[i], O[i+1], I[i+1], I[i].
  SetLength(Indices, N * 6);
  for i := 0 to N - 1 do
  begin
    NextI := (i + 1) mod N;
    j := i * 6;
    Indices[j] := Cardinal(i);
    Indices[j + 1] := Cardinal(NextI);
    Indices[j + 2] := Cardinal(N + NextI);
    Indices[j + 3] := Cardinal(i);
    Indices[j + 4] := Cardinal(N + NextI);
    Indices[j + 5] := Cardinal(N + i);
  end;

  Result := GetDrawColor(FColor)
    and SDL_RenderGeometryRaw(SDLRenderer, nil,
      @PArr[0], SizeOf(TSDL_FPoint), // Points
      @FColor, 0, // Colors
      nil, 0, // UV
      CInt(Length(PArr)), @Indices[0], CInt(Length(Indices)),
      SizeOf(Cardinal)); // Indices
end;

{
  Default mode RingC methods
}

function cCHXSDL3Renderer.RingC(const X, Y, R, Thickness : CFloat;
  const BorderC, FillC : TSDL_FColor; const OctPoints : CInt) : Boolean;
begin
  Result := PushDrawColor(FillC);

  if BorderC = FillC then
  begin
    Result := RingCFilled(X, Y, R, Thickness, OctPoints)
      and Result;
    Exit(PopDrawColor and Result);
  end;

  if FillC.A > 0 then
    Result := RingCFillOnly(X, Y, R, Thickness, OctPoints)
      and Result;

  if BorderC.A > 0 then
    Result := SetDrawColor(BorderC) // Don't Push
      and RingCBorder(X, Y, R, Thickness, OctPoints)
      and Result;

  Result := PopDrawColor and Result;
end;

function cCHXSDL3Renderer.RingCBorder(const X, Y, R, Thickness : CFloat;
  const OctPoints : CInt) : Boolean;
var
  POuter, PInner : TSDLFPointDynArray;
  RAbs, RIn : CFloat;
  ResolvedOct : CInt;
begin
  RAbs := Abs(R);
  if (RAbs <= 0) or (Abs(Thickness) <= 0) then Exit(True);

  RIn := RAbs - Abs(Thickness);

  // Both outlines share the same points so Border matches Filled/FillOnly.
  ResolvedOct := OctPoints;
  CircleVertices(POuter, X, Y, RAbs, ResolvedOct);
  Result := PolygonBorder(POuter);
  if RIn > 0 then
  begin
    CircleVertices(PInner, X, Y, RIn, ResolvedOct);
    Result := PolygonBorder(PInner) and Result;
  end;
end;

function cCHXSDL3Renderer.RingCFilled(const X, Y, R, Thickness : CFloat;
  const OctPoints : CInt) : Boolean;
var
  POuter, PInner : TSDLFPointDynArray;
  RAbs, RIn : CFloat;
  ResolvedOct : CInt;
begin
  RAbs := Abs(R);
  if (RAbs <= 0) or (Abs(Thickness) <= 0) then Exit(True);

  RIn := RAbs - Abs(Thickness);
  if RIn <= 0 then Exit(CircleFilled(X, Y, RAbs, OctPoints));

  ResolvedOct := OctPoints;
  CircleVertices(POuter, X, Y, RAbs, ResolvedOct);
  CircleVertices(PInner, X, Y, RIn, ResolvedOct);
  Result := RingBandFilled(POuter, PInner);
end;

function cCHXSDL3Renderer.RingCFillOnly(const X, Y, R, Thickness : CFloat;
  const OctPoints : CInt) : Boolean;
var
  RAbs, RIn : CFloat;
  ResolvedOct : CInt;
begin
  RAbs := Abs(R);
  if (RAbs <= 0) or (Abs(Thickness) <= 0) then Exit(True);

  RIn := RAbs - Abs(Thickness);
  if RIn <= 0 then Exit(CircleFillOnly(X, Y, RAbs, OctPoints));

  // A band of 1 px or less has no fill after reserving the borders.
  if Abs(Thickness) <= 1 then Exit(True);

  // Resolve the density from the nominal outline so Border, Filled and
  // FillOnly share the same points, then draw the inset band.
  ResolvedOct := CircleOctPoints(RAbs, OctPoints);
  Result := RingCFilled(X, Y, RAbs - 0.5, Abs(Thickness) - 1, ResolvedOct);
end;

{
  Default mode RingE methods
}

function cCHXSDL3Renderer.RingE(const X, Y, RX, RY, ThicknessX, ThicknessY
  : CFloat; const BorderC, FillC : TSDL_FColor;
  const QuadPoints : CInt) : Boolean;
begin
  Result := PushDrawColor(FillC);

  if BorderC = FillC then
  begin
    Result := RingEFilled(X, Y, RX, RY, ThicknessX, ThicknessY, QuadPoints)
      and Result;
    Exit(PopDrawColor and Result);
  end;

  if FillC.A > 0 then
    Result := RingEFillOnly(X, Y, RX, RY, ThicknessX, ThicknessY, QuadPoints)
      and Result;

  if BorderC.A > 0 then
    Result := SetDrawColor(BorderC) // Don't Push
      and RingEBorder(X, Y, RX, RY, ThicknessX, ThicknessY, QuadPoints)
      and Result;

  Result := PopDrawColor and Result;
end;

function cCHXSDL3Renderer.RingEBorder(const X, Y, RX, RY, ThicknessX,
  ThicknessY : CFloat; const QuadPoints : CInt) : Boolean;
var
  POuter, PInner : TSDLFPointDynArray;
  RXAbs, RYAbs, RXIn, RYIn : CFloat;
  ResolvedQuad : CInt;
begin
  RXAbs := Abs(RX); RYAbs := Abs(RY);
  if (RXAbs <= 0) or (RYAbs <= 0)
    or (Abs(ThicknessX) <= 0) or (Abs(ThicknessY) <= 0) then Exit(True);

  RXIn := RXAbs - Abs(ThicknessX);
  RYIn := RYAbs - Abs(ThicknessY);

  // Both outlines share the same points so Border matches Filled/FillOnly.
  ResolvedQuad := QuadPoints;
  EllipseVertices(POuter, X, Y, RXAbs, RYAbs, ResolvedQuad);
  Result := PolygonBorder(POuter);
  if (RXIn > 0) and (RYIn > 0) then
  begin
    EllipseVertices(PInner, X, Y, RXIn, RYIn, ResolvedQuad);
    Result := PolygonBorder(PInner) and Result;
  end;
end;

function cCHXSDL3Renderer.RingEFilled(const X, Y, RX, RY, ThicknessX,
  ThicknessY : CFloat; const QuadPoints : CInt) : Boolean;
var
  POuter, PInner : TSDLFPointDynArray;
  RXAbs, RYAbs, RXIn, RYIn : CFloat;
  ResolvedQuad : CInt;
begin
  RXAbs := Abs(RX); RYAbs := Abs(RY);
  if (RXAbs <= 0) or (RYAbs <= 0)
    or (Abs(ThicknessX) <= 0) or (Abs(ThicknessY) <= 0) then Exit(True);

  RXIn := RXAbs - Abs(ThicknessX);
  RYIn := RYAbs - Abs(ThicknessY);
  if (RXIn <= 0) or (RYIn <= 0) then
    Exit(EllipseFilled(X, Y, RXAbs, RYAbs, QuadPoints));

  ResolvedQuad := QuadPoints;
  EllipseVertices(POuter, X, Y, RXAbs, RYAbs, ResolvedQuad);
  EllipseVertices(PInner, X, Y, RXIn, RYIn, ResolvedQuad);
  Result := RingBandFilled(POuter, PInner);
end;

function cCHXSDL3Renderer.RingEFillOnly(const X, Y, RX, RY, ThicknessX,
  ThicknessY : CFloat; const QuadPoints : CInt) : Boolean;
var
  RXAbs, RYAbs, RXIn, RYIn : CFloat;
  ResolvedQuad : CInt;
begin
  RXAbs := Abs(RX); RYAbs := Abs(RY);
  if (RXAbs <= 0) or (RYAbs <= 0)
    or (Abs(ThicknessX) <= 0) or (Abs(ThicknessY) <= 0) then Exit(True);

  RXIn := RXAbs - Abs(ThicknessX);
  RYIn := RYAbs - Abs(ThicknessY);
  if (RXIn <= 0) or (RYIn <= 0) then
    Exit(EllipseFillOnly(X, Y, RXAbs, RYAbs, QuadPoints));

  // A band of 1 px or less has no fill after reserving the borders.
  if (Abs(ThicknessX) <= 1) or (Abs(ThicknessY) <= 1) then Exit(True);

  // Resolve the density from the nominal outline so Border, Filled and
  // FillOnly share the same points, then draw the inset band.
  ResolvedQuad := EllipseQuadPoints(RXAbs, RYAbs, QuadPoints);
  Result := RingEFilled(X, Y, RXAbs - 0.5, RYAbs - 0.5,
    Abs(ThicknessX) - 1, Abs(ThicknessY) - 1, ResolvedQuad);
end;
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
  at <http://www.gnu.org/copyleft/gpl.html>. You can also obtain it by writing
  to the Free Software Foundation, Inc., 59 Temple Place - Suite 330, Boston,
  MA 02111-1307, USA.
}
