{%MainUnit ../ucCHXSDL3Renderer.pas}
{ Circle methods.

  This file is part of ucCHXSDL3Renderer.

  ToDo:
  - We can simplify FP algorithms a little, see RndRect (and Ellipse maybe).

  (C) 2026 Chixpy https://github.com/Chixpy
}

{
  Circle Auxiliar methods
}

function cCHXSDL3Renderer.CircleOctPoints(const R : CFloat;
  OctPoints : CInt) : CInt;
begin
  if OctPoints < MinOctCircleVertices then
  begin
    if Abs(R) < 1e9 then
      OctPoints := Round(AutoOctCircleVerticesRatio * SqRt(Abs(R)))
    else
      OctPoints := MaxOctCircleVertices;
  end;

  Result := EnsureRange(OctPoints, MinOctCircleVertices,
    MaxOctCircleVertices);
end;

procedure cCHXSDL3Renderer.CircleVertices(var PArr : TSDLFPointDynArray;
  const X, Y, R : CFloat; var OctPoints : CInt);
var
  Angle, dAng, aSin, aCos : CFloat;
  i, k : Integer;
begin
  // ToDo:
  //   - Use only 4 points for R < 1|2|3. Maybe check pixel size on this cases.

  OctPoints := CircleOctPoints(R, OctPoints);

  SetLength(PArr, (OctPoints + 1) * 8);

  // Basic points
  aSin := kSin45 * R; // Temp var for 45º position
  k := (OctPoints + 1);
  PArr[0].Init(X + R, Y);
  PArr[k].Init(X + aSin, Y - aSin);
  PArr[k * 2].Init(X, Y - R);
  PArr[k * 3].Init(X - aSin, Y - aSin);
  PArr[k * 4].Init(X - R, Y);
  PArr[k * 5].Init(X - aSin, Y + aSin);
  PArr[k * 6].Init(X, Y + R);
  PArr[k * 7].Init(X + aSin, Y + aSin);

  if OctPoints <= 0 then Exit;

  // Rest of the points.
  Angle := 0;
  dAng := (2 * Pi) / Length(PArr);
  // k := (OctPoints + 1); // Already set
  for i := 1 to OctPoints do
  begin
    Angle += dAng;
    SinCos(Angle, aSin, aCos);
    aSin *= R; aCos *= R;

    PArr[i].Init(X + aCos, Y - aSin);
    PArr[Length(PArr) - i].Init(X + aCos, Y + aSin);

    PArr[(k * 2) - i].Init(X + aSin, Y - aCos);
    PArr[(k * 2) + i].Init(X - aSin, Y - aCos);

    PArr[(k * 4) - i].Init(X - aCos, Y - aSin);
    PArr[(k * 4) + i].Init(X - aCos, Y + aSin);

    PArr[(k * 6) - i].Init(X - aSin, Y + aCos);
    PArr[(k * 6) + i].Init(X + aSin, Y + aCos);
  end;
end;

procedure cCHXSDL3Renderer.CircleVertices(var PArr : TSDLFPointDynArray;
  const X, Y, R : CFloat);
var
  OctPoints : CInt;
begin
  OctPoints := -1;
  CircleVertices(PArr, X, Y, R, OctPoints);
end;

{
  Default mode Circle methods
}

function cCHXSDL3Renderer.Circle(const X, Y, R : CFloat;
  const BorderC, FillC : TSDL_FColor; const OctPoints : CInt) : Boolean;
begin
  Result := PushDrawColor(FillC);

  if BorderC = FillC then
  begin
    Result := CircleFilled(X, Y, R, OctPoints)
      and Result;
    Exit(PopDrawColor and Result);
  end;

  if FillC.A > 0 then
    Result := CircleFillOnly(X, Y, R, OctPoints)
      and Result;

  if BorderC.A > 0 then
    Result := SetDrawColor(BorderC) // Don't Push
      and CircleBorder(X, Y, R, OctPoints)
      and Result;

  Result := PopDrawColor and Result;
end;

function cCHXSDL3Renderer.CircleBorder(const X, Y, R : CFloat;
  const OctPoints : CInt) : Boolean;
var
  PArr : TSDLFPointDynArray;
  ResolvedOct : CInt;
begin
  ResolvedOct := OctPoints;
  CircleVertices(PArr, X, Y, R, ResolvedOct);
  if Length(PArr) <= 0 then Exit(False);

  Result := PolygonBorder(PArr);
end;

function cCHXSDL3Renderer.CircleFilled(const X, Y, R : CFloat;
  const OctPoints : CInt) : Boolean;
var
  PArr : TSDLFPointDynArray;
  Indices : Array of Cardinal;
  FColor : TSDL_FColor;
  i, j : CInt;
  ResolvedOct : CInt;
begin
  // SDL geometry: border is centered by the line/polygon border path.
  ResolvedOct := OctPoints;
  CircleVertices(PArr, X, Y, R, ResolvedOct);
  if Length(PArr) < 3 then Exit(False);

  SetLength(Indices, Length(PArr) * 3);

  // Adding center point for creating triangles
  SetLength(PArr, Length(PArr) + 1);
  PArr[High(PArr)] := SDLFPoint(X, Y);

  for i := 0 to (High(PArr) - 2) do
  begin
    j := i * 3;
    Indices[j] := Cardinal(High(PArr));
    Indices[j + 1] := Cardinal(i);
    Indices[j + 2] := Cardinal(i + 1);
  end;
  j := (High(PArr) - 1) * 3;
  Indices[j] := Cardinal(High(PArr));
  Indices[j + 1] := Cardinal(High(PArr) - 1);
  Indices[j + 2] := Cardinal(Low(PArr));

  Result := GetDrawColor(FColor)
    and SDL_RenderGeometryRaw(SDLRenderer, nil,
      @PArr[0], SizeOf(TSDL_FPoint), // Puntos
      @FColor, 0, // Colores
      nil, 0, // uv
      CInt(Length(PArr)), @Indices[0], CInt(Length(Indices)),
      SizeOf(Cardinal)); // Indices
end;

function cCHXSDL3Renderer.CircleFillOnly(const X, Y, R : CFloat;
  const OctPoints : CInt) : Boolean;
var
  RInset : CFloat;
begin
  // Inset radius by 0.5 px for a centered 1 px border.
  RInset := R - 0.5;
  if RInset <= 0 then Exit(True);
  Result := CircleFilled(X, Y, RInset, OctPoints);
end;

{
  FP Methods
}

function cCHXSDL3Renderer.FPCircle(const X, Y, R : CFloat;
  const BorderC, FillC : TSDL_FColor) : Boolean;
begin
  Result := PushDrawColor(FillC);

  if BorderC = FillC then
  begin
    Result := FPCircleFilled(X, Y, R)
      and Result;
    Exit(PopDrawColor and Result);
  end;

  if FillC.A > 0 then
    Result := FPCircleFillOnly(X, Y, R)
      and Result;

  if BorderC.A > 0 then
    Result := SetDrawColor(BorderC) // Don't Push
      and FPCircleBorder(X, Y, R)
      and Result;

  Result := PopDrawColor and Result;
end;

function cCHXSDL3Renderer.FPCircleBorder(const X, Y, R : CFloat)
  : Boolean;
var
  Filter : TFPArcFilter;
  MinX, MinY, MaxX, MaxY : CFloat;
begin
  if R < 0 then Exit(FPCircleBorder(X, Y, -R));
  if R < 1 then Exit(FPRectFilled(X - R, Y - R, R + R, R + R));

  if GetRenderBounds(MinX, MinY, MaxX, MaxY)
    and ((X + R < MinX) or (X - R > MaxX)
      or (Y + R < MinY) or (Y - R > MaxY)) then
    Exit(True); // Completely outside the visible area.

  if R > MaxRasterIterations then
  begin
    SDL_SetError('%s(%s) %s: Radius(%f) > %d',
      [{$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%},
      R, MaxRasterIterations]);
    Exit(False);
  end;

  Filter.Enabled := False;
  Result := FPCircleBorderRaster(X, Y, R, Filter);
end;

function cCHXSDL3Renderer.FPCircleBorderRaster(const X, Y, R : CFloat;
  const Filter : TFPArcFilter) : Boolean;
{ Uses Jesko's method for circle rasterization with some modifications:
  - Some safety checks and edge cases.
  - Avoid redrawing pixels at cardinal/diagonal angles.
  - Minor initialization optimization.
  - Extended: Adapted to subpixels of Logical Presentation.
  - Shared with FPArcC through the optional angular filter.
}
var
  t1, t2, CurrX, CurrY : Integer;
  FracR : CFloat; // Subpixel Radius Offset.
begin
  CurrX := Floor(R);
  FracR := R - CurrX;

  // 1st iteration unrolled:
  //   - Draw cardinal angles (0°, 90°, 180°, and 270°) only once.
  //   - Subpixel offset.
  if IsZero(FracR) then
    Result := FPMirrorVFiltered(X, R, Y, Filter)
      and FPMirrorHFiltered(R, Y, X, Filter)
  else
    Result := FPArcRect(SDLFRect(X - FracR, Y - R, FracR + FracR + 1, 1),
        Filter)
      and FPArcRect(SDLFRect(X - FracR, Y + R, FracR + FracR + 1, 1), Filter)
      and FPArcRect(SDLFRect(X - R, Y - FracR, 1, FracR + FracR + 1), Filter)
      and FPArcRect(SDLFRect(X + R, Y - FracR, 1, FracR + FracR + 1), Filter);

  CurrY := 1; t1 := 1 + (CurrX div 16); t2 := t1 - CurrX;
  if t2 >= 0 then
  begin
    t1 := t2; Dec(CurrX);
  end;

  // Main Loop
  while CurrX > CurrY do
  begin
    Result := FPMirrorHVFiltered(CurrX + FracR, CurrY + FracR, X, Y, Filter)
      and FPMirrorHVFiltered(CurrY + FracR, CurrX + FracR, X, Y, Filter)
      and Result;

    Inc(CurrY); Inc(t1, CurrY); t2 := t1 - CurrX;
    if t2 >= 0 then
    begin
      t1 := t2; Dec(CurrX);
    end;
  end;

  // Drawing diagonal angles (45°, 135°, 225°, 315°) only once
  if CurrX = CurrY then
    Result := FPMirrorHVFiltered(CurrX + FracR, CurrY + FracR, X, Y, Filter)
      and Result;
end;

function cCHXSDL3Renderer.FPCircleFilled(const X, Y, R : CFloat)
  : Boolean;
{ Uses Jesko's method for circle rasterization with some modifications:
  - Draw filled with horizontal lines.
  - Some safety checks and edge cases.
  - Avoid redrawing pixels.
  - Minor initialization optimization.
  - Extended: Adapted to subpixels of Logical Presentation.
}
var
  t1, t2, CurrX, CurrY : Integer;
  FracR : CFloat; // Subpixel Radius Offset.
  MinX, MinY, MaxX, MaxY : CFloat;
begin
  if R < 0 then Exit(FPCircleFilled(X, Y, -R));
  if InRange(R, -1, 1) then Exit(FPRectFilled(X - R, Y - R, R + R, R + R));

  if GetRenderBounds(MinX, MinY, MaxX, MaxY)
    and ((X + R < MinX) or (X - R > MaxX)
      or (Y + R < MinY) or (Y - R > MaxY)) then
    Exit(True); // Completely outside the visible area.

  if R > MaxRasterIterations then
  begin
    SDL_SetError('%s(%s) %s: Radius(%f) > %d',
      [{$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%},
      R, MaxRasterIterations]);
    Exit(False);
  end;

  CurrX := Floor(R);
  FracR := R - CurrX;

  // 1st iteration unrolled:
  //   - Draw cardinal angles (0°, 90°, 180°, and 270°) only once.
  //   - Subpixel offset.
  if IsZero(FracR) then
    Result := FPPointMirrorHFilled(R, Y, X)
  else
    Result := RectFilled(
      SDLFRect(X - R, Y - FracR, R + R + 1, FracR + FracR + 1));

  CurrY := 1; t1 := 1 + (CurrX div 16); t2 := t1 - CurrX;

  if t2 >= 0 then
  begin
    t1 := t2; Dec(CurrX);
    if IsZero(FracR) then
      Result := FPPointMirrorV(X, R, Y) and Result
    else
      Result := FPPointMirrorHVFilled(FracR, R, True, False, X, Y)
        and Result;
  end;

  // Main Loop
  while CurrX > CurrY do
  begin
    Result := FPPointMirrorHVFilled(CurrX + FracR, CurrY + FracR,
        True, False, X, Y) and Result;

    Inc(CurrY); Inc(t1, CurrY); t2 := t1 - CurrX;
    if t2 >= 0 then
    begin
      t1 := t2; Dec(CurrX);
      Result := FPPointMirrorHVFilled(CurrY + FracR - 1, CurrX + FracR + 1,
        True, False, X, Y) and Result;
    end;
  end;

  // Drawing diagonal angles (45°, 135°, 225°, 315°) only once
  if (t2 >= 0) and (CurrY = CurrX) then
    Result := FPPointMirrorHVFilled(CurrX + FracR, CurrY + FracR,
      True, False, X, Y) and Result;
end;

function cCHXSDL3Renderer.FPCircleFillOnly(const X, Y, R : CFloat)
  : Boolean;
{ Uses Jesko's method for circle rasterization with some modifications:
  - Draw filled with horizontal lines without overdrawimg a border.
  - Some safety checks and edge cases.
  - Avoid redrawing pixels.
  - Minor initialization optimization.
  - Extended: Adapted to subpixels of Logical Presentation.
}
var
  t1, t2, CurrX, CurrY : Integer;
  DrawLine : Boolean;
  FracR : CFloat; // Subpixel Radius Offset.
  MinX, MinY, MaxX, MaxY : CFloat;
begin
  if R < 0 then Exit(FPCircleFillOnly(X, Y, -R));
  if R < 1 then Exit(True); // Nothing to fill

  if GetRenderBounds(MinX, MinY, MaxX, MaxY)
    and ((X + R < MinX) or (X - R > MaxX)
      or (Y + R < MinY) or (Y - R > MaxY)) then
    Exit(True); // Completely outside the visible area.

  if R > MaxRasterIterations then
  begin
    SDL_SetError('%s(%s) %s: Radius(%f) > %d',
      [{$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%},
      R, MaxRasterIterations]);
    Exit(False);
  end;

  CurrX := Floor(R);
  FracR := R - CurrX;

  // 1st iteration unrolled:
  //   - Draw cardinal angles (0°, 90°, 180°, and 270°) only once.
  //   - Subpixel adjust.
  if IsZero(FracR) then
    Result := FPPointMirrorHFilled(R - 1, Y, X)
  else
    Result := RectFilled(
      SDLFRect(X - R + 1, Y - FracR, R + R - 1, R + R + 1));

  CurrY := 1; t1 := 1 + (CurrX div 16); t2 := t1 - CurrX;
  DrawLine := t2 >= 0;
  if DrawLine then
  begin
    t1 := t2; Dec(CurrX);
  end;

  // Main Loop
  while CurrX > CurrY do
  begin
    Result := FPPointMirrorHVFilled(CurrX + FracR - 1, CurrY + FracR,
        True, False, X, Y) and Result;
    if DrawLine then
      Result := FPPointMirrorHVFilled(CurrY + FracR - 1, CurrX + FracR,
        True, False, X, Y) and Result;

    Inc(CurrY); Inc(t1, CurrY); t2 := t1 - CurrX;
    DrawLine := t2 >= 0;
    if DrawLine then
    begin
      t1 := t2; Dec(CurrX);
    end;
  end;

  // Drawing diagonal angles (45°, 135°, 225°, 315°) only once
  if DrawLine and (CurrY = CurrX) then
    Result := FPPointMirrorHVFilled(CurrX + FracR - 1, CurrY + FracR,
      True, False, X, Y) and Result;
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
