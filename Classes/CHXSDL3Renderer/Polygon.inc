{%MainUnit ../ucCHXSDL3Renderer.pas}
{ Polygon methods.

  This file is part of ucCHXSDL3Renderer.

  (C) 2026 Chixpy https://github.com/Chixpy
}

{
  Polygon auxiliar methods
}

function cCHXSDL3Renderer.PolygonTriangulate(
  const PArr: TSDLFPointDynArray; const idxFirst, Count : CInt;
  out TriArr : TSDLFPointDynArray) : CInt;

  function Cross(const A, B, C : TSDL_FPoint) : CFloat; inline;
  begin
    Result := (B.X - A.X) * (C.Y - B.Y) - (B.Y - A.Y) * (C.X - B.X);
  end;

  function PointInTriangle(const P, A, B, C : TSDL_FPoint) : Boolean;
  begin
    Result := (Cross(A, B, P) >= 0) and (Cross(B, C, P) >= 0)
      and (Cross(C, A, P) >= 0);
  end;

  function SegmentsCross(const A, B, C, D : TSDL_FPoint) : Boolean;
  var
    Rx, Ry, Sx, Sy, Qx, Qy, Den, T, U : CFloat;
  begin
    Result := False;
    Rx := B.X - A.X;
    Ry := B.Y - A.Y;
    Sx := D.X - C.X;
    Sy := D.Y - C.Y;
    Den := Rx * Sy - Ry * Sx;
    if SameValue(Den, 0) then Exit;
    Qx := C.X - A.X;
    Qy := C.Y - A.Y;
    T := (Qx * Sy - Qy * Sx) / Den;
    U := (Qx * Ry - Qy * Rx) / Den;
    Result := (T > 0) and (T < 1) and (U > 0) and (U < 1);
  end;

var
  V : TSDLFPointDynArray;
  i, j, n, aPrev, aNext, Winding : CInt;
  Area2 : CFloat;
  Found : Boolean;
  Tmp : TSDL_FPoint;
begin
  Result := 0;
  TriArr := nil;
  if Count < 3 then Exit;

  // Working copy without consecutive duplicates.
  SetLength(V, Count);
  n := 0;
  for i := 0 to Count - 1 do
  begin
    if (n > 0) and SameValue(V[n - 1].X, PArr[idxFirst + i].X)
      and SameValue(V[n - 1].Y, PArr[idxFirst + i].Y) then
      Continue;
    V[n] := PArr[idxFirst + i];
    Inc(n);
  end;
  while (n > 1) and SameValue(V[0].X, V[n - 1].X)
    and SameValue(V[0].Y, V[n - 1].Y) do
    Dec(n);
  SetLength(V, n);
  if n < 3 then Exit;

  // Signed area and orientation (counter-clockwise for the ear test).
  Area2 := 0;
  for i := 0 to n - 1 do
    Area2 += V[i].X * V[(i + 1) mod n].Y
      - V[(i + 1) mod n].X * V[i].Y;
  if SameValue(Area2, 0) then Exit;
  if Area2 < 0 then
    for i := 0 to (n div 2) - 1 do
    begin
      Tmp := V[i];
      V[i] := V[n - 1 - i];
      V[n - 1 - i] := Tmp;
    end;

  // Convex: fan from the centroid. Checked before the O(n^2) crossing test
  // because a convex polygon can't self-intersect.
  Found := True;
  for i := 0 to n - 1 do
    if Cross(V[i], V[(i + 1) mod n], V[(i + 2) mod n]) < 0 then
    begin
      Found := False;
      Break;
    end;
  if Found then
  begin
    Tmp.X := 0; Tmp.Y := 0;
    for i := 0 to n - 1 do
    begin
      Tmp.X += V[i].X;
      Tmp.Y += V[i].Y;
    end;
    Tmp.X := Tmp.X / n;
    Tmp.Y := Tmp.Y / n;

    // A star polygon has convex turns too. Its winding number around the
    // centroid is greater than one, so it must not take this shortcut.
    Winding := 0;
    for i := 0 to n - 1 do
    begin
      if V[i].Y <= Tmp.Y then
      begin
        if V[(i + 1) mod n].Y > Tmp.Y then
          if Cross(Tmp, V[i], V[(i + 1) mod n]) > 0 then Inc(Winding);
      end
      else if V[(i + 1) mod n].Y <= Tmp.Y then
        if Cross(Tmp, V[i], V[(i + 1) mod n]) < 0 then Dec(Winding);
    end;

    if Abs(Winding) = 1 then
    begin
      SetLength(TriArr, n * 3);
      for i := 0 to n - 1 do
      begin
        TriArr[i * 3] := Tmp;
        TriArr[i * 3 + 1] := V[i];
        TriArr[i * 3 + 2] := V[(i + 1) mod n];
      end;
      Exit(n);
    end;
  end;

  // Self-intersecting polygons are left to the scanline fallback.
  for i := 0 to n - 1 do
    for j := i + 2 to n - 1 do
    begin
      if (i = 0) and (j = n - 1) then Continue; // Adjacent.
      if SegmentsCross(V[i], V[(i + 1) mod n], V[j], V[(j + 1) mod n]) then
        Exit;
    end;

  SetLength(TriArr, (n - 2) * 3);

  while n > 3 do
  begin
    Found := False;
    for i := 0 to n - 1 do
    begin
      aPrev := (i + n - 1) mod n;
      aNext := (i + 1) mod n;

      if Cross(V[aPrev], V[i], V[aNext]) <= 0 then Continue;

      Found := True;
      for j := 0 to n - 1 do
        if (j <> aPrev) and (j <> i) and (j <> aNext)
          and PointInTriangle(V[j], V[aPrev], V[i], V[aNext]) then
        begin
          Found := False;
          Break;
        end;
      if not Found then Continue;

      TriArr[Result * 3] := V[aPrev];
      TriArr[Result * 3 + 1] := V[i];
      TriArr[Result * 3 + 2] := V[aNext];
      Inc(Result);

      for j := i to n - 2 do
        V[j] := V[j + 1];
      Dec(n);
      Break;
    end;

    if not Found then
    begin
      Result := 0;
      TriArr := nil;
      Exit;
    end;
  end;

  TriArr[Result * 3] := V[0];
  TriArr[Result * 3 + 1] := V[1];
  TriArr[Result * 3 + 2] := V[2];
  Inc(Result);
end;

function cCHXSDL3Renderer.PolygonFilledScanlines(
  const PArr: TSDLFPointDynArray; const idxFirst, Count : CInt;
  const LineHeight : CFloat) : Boolean;
{ See FPPolygonFilledUnsafe. Fallback for self-intersecting polygons.

  It's an unsafe method.

  Same even-odd algorithm as FP but with some changes:
  - Float coords supported. Horizontal spans are free; the scanline height
    is configurable with `LineHeight`.
  - Removed 1 px at the right and bottom to keep inside default draw mode.
}
var
  MinX, MaxX, MinY, MaxY, CurrY, X1, X2, xIntersect: CFloat;
  ClipMinX, ClipMinY, ClipMaxX, ClipMaxY: CFloat;
  CurrSeg, aIndex: Integer;
  BoundsOk: Boolean;
  P1, P2: TSDL_FPoint;
  SegList: Array of TCHXSDLFSegment;
  XList: Array of CFloat; // Intersection values
begin
  if Count < 0 then Exit(False);
  if LineHeight <= 0 then Exit(False);

  // ToDo: LineHeight...
  case Count of
  0 : Exit(True);

  1 : Exit(Point(PArr[idxFirst]));

  2 : Exit(Lines(PArr, idxFirst, 2));

  3 : Exit(TriangleFilled(PArr, idxFirst));

  4 : Exit(QuadFilled(PArr, idxFirst));

  otherwise

  Result := True;

  // ToDo: Make a subfunction
  SetLength(SegList, Count);

  // Storing edges of the polygon as segments and computing bounding box.
  P2 := PArr[idxFirst];
  MinX := P2.X; MaxX := P2.X;
  MinY := P2.Y; MaxY := P2.Y;
  SegList[0].P2 := P2; // Close the polygon (1), P1 will be added later.

  aIndex := 1;
  for CurrSeg := 1 to (Count - 1) do
  begin
    P1 := P2;
    P2 := PArr[idxFirst + CurrSeg];
    if P2.X < MinX then MinX := P2.X;
    if P2.X > MaxX then MaxX := P2.X;
    if P2.Y < MinY then MinY := P2.Y;
    if P2.Y > MaxY then MaxY := P2.Y;

    // Don't add horizontal edges.
    if SameValue(P1.Y, P2.Y) then
    begin
      // Removing last position, previous values are kept.
      SetLength(SegList, High(SegList));
      Continue;
    end;

    SegList[aIndex].P1 := P1;
    SegList[aIndex].P2 := P2;
    Inc(aIndex);
  end;

  SegList[0].P1 := P2; // Close the polygon (2)

  // Clip scanlines to the visible renderer area.
  BoundsOk := GetRenderBounds(ClipMinX, ClipMinY, ClipMaxX, ClipMaxY);
  if BoundsOk then
  begin
    if (MaxX < ClipMinX) or (MinX > ClipMaxX)
      or (MaxY < ClipMinY) or (MinY > ClipMaxY) then
      Exit(True); // Completely outside.
    if MinY < ClipMinY then MinY := ClipMinY;
    if MaxY > ClipMaxY then MaxY := ClipMaxY + LineHeight;
  end;

  MaxY -= LineHeight; // Removing last scanline

  if (MaxY - MinY) > (MaxRasterIterations * LineHeight) then
  begin
    SDL_SetError('%s(%s) %s: Polygon is too tall for rasterization',
      [{$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%}]);
    Exit(False);
  end;

  CurrY := MinY - 0.5;
  while CurrY < MaxY do
  begin
    SetLength(XList, 0); // Removing previous intersections

    // Backwards because we will delete not more useful segments
    for CurrSeg := High(SegList) downto 0 do
    begin
      P1 := SegList[CurrSeg].P1;
      P2 := SegList[CurrSeg].P2;

      // Remove segment not useful anymore
      if (P1.Y < CurrY) and (P2.Y < CurrY) then
      begin
        Delete(SegList, CurrSeg, 1);
        Continue;
      end;

      // Check if the scanline intersects the segment
      if ((P1.Y <= CurrY) and (P2.Y > CurrY))
        or ((P1.Y > CurrY) and (P2.Y <= CurrY)) then
      begin
        // Calculate precise X intersection point
        xIntersect := P1.X + (CurrY - P1.Y) * (P2.X - P1.X) / (P2.Y - P1.Y);

        // Simple sorted insertion (maybe it is slow, faster than sort later?)
        aIndex := 0;
        while (aIndex <= High(XList)) and (XList[aIndex] < xIntersect) do
          Inc(aIndex);
        Insert(xIntersect, XList, aIndex);
      end;
    end;

    // Draw horizontal spans between pairs of intersections
    aIndex := 0;
    while aIndex < High(XList) do
    begin
      X1 := XList[aIndex];
      X2 := XList[aIndex + 1];

      if X1 <= X2 then
        Result := SDLRectFilled(X1, CurrY, X2 - X1, LineHeight) and Result;

      Inc(aIndex, 2);
    end;

    CurrY += LineHeight;
  end;
  end; // Case Count of
end;

function cCHXSDL3Renderer.PolygonFillOnlyScanlines(
  const PArr: TSDLFPointDynArray; const idxFirst, Count : CInt;
  const LineHeight : CFloat) : Boolean;
begin
  if Count < 0 then Exit(False);
  // Nothing to fill inside a point or a line.
  if Count <= 2 then Exit(True);

  // Actually, PolygonFilledScanlines is good too.
  Result := PolygonFilledScanlines(PArr, idxFirst, Count, LineHeight);
end;

{
  Polygon
}

function cCHXSDL3Renderer.PolygonUnsafe(const PArr: TSDLFPointDynArray;
  const idxFirst, Count : CInt; const BorderC, FillC: TSDL_FColor): Boolean;
var
  Pushed : Boolean;
begin
  Pushed := False;
{$IFDEF RELEASE}
  try
{$ENDIF}
    Result := PushDrawColor(FillC);
    if not Result then Exit(False);
    Pushed := True;

    if BorderC = FillC then
    begin
      Result := PolygonFilledUnsafe(PArr, idxFirst, Count)
        and Result;
      Exit(PopDrawColor and Result);
    end;

    if FillC.A > 0 then
      Result := PolygonFillOnlyUnsafe(PArr, idxFirst, Count)
        and Result;

    if BorderC.A > 0 then
      Result := SetDrawColor(BorderC) // Don't Push
        and PolygonBorderUnsafe(PArr, idxFirst, Count)
        and Result;

    Result := PopDrawColor and Result;
{$IFDEF RELEASE}
  except
    on E : Exception do
    begin
      if Pushed then PopDrawColor;
      Result := False;
    end;
  end;
{$ENDIF}
end;

function cCHXSDL3Renderer.Polygon(const PArr: TSDLFPointDynArray;
  const idxFirst : CInt; Count : CInt; const BorderC, FillC: TSDL_FColor)
  : Boolean; overload;
begin
  Result := IsValidArrayRange(Length(PArr), idxFirst, Count, 1,
    {$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%});
  if Count <= 0 then Exit;

  Result := PolygonUnsafe(PArr, idxFirst, Count, BorderC, FillC);
end;

function cCHXSDL3Renderer.Polygon(const PArr: TSDLFPointDynArray;
  const BorderC, FillC: TSDL_FColor): Boolean;
begin
  Result := Polygon(PArr, 0, 0, BorderC, FillC);
end;

{
  PolygonBorder
}

function cCHXSDL3Renderer.PolygonBorderUnsafe(const PArr: TSDLFPointDynArray;
  const idxFirst, Count : CInt): Boolean;
var
  PArr2: TSDLFPointDynArray;
begin
{$IFDEF RELEASE}
  try
{$ENDIF}
    if Count < 0 then Exit(False);

    case Count of
    0: Exit(True);
    1: Exit(Point(PArr[idxFirst]));
    2: Exit(Lines(PArr, idxFirst, Count));
    otherwise
      // Closing the polygon
      PArr2 := Copy(PArr, idxFirst, Count);
      SetLength(PArr2, Length(PArr2) + 1);
      PArr2[High(PArr2)] := PArr2[0];
      Result := LinesUnsafe(PArr2, 0, Length(PArr2));
    end;
{$IFDEF RELEASE}
  except
    on E : Exception do Result := False;
  end;
{$ENDIF}
end;

function cCHXSDL3Renderer.PolygonBorder(const PArr: TSDLFPointDynArray;
  const idxFirst : CInt; Count : CInt): Boolean;
begin
  Result := IsValidArrayRange(Length(PArr), idxFirst, Count, 1,
    {$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%});
  if Count <= 0 then Exit; // It can return True

  Result := PolygonBorderUnsafe(PArr, idxFirst, Count) and Result;
end;

{
  PolygonFilled
}

function cCHXSDL3Renderer.PolygonFilledUnsafe(const PArr: TSDLFPointDynArray;
  const idxFirst, Count : CInt): Boolean;
var
  TriArr : TSDLFPointDynArray;
  TriCount : CInt;
  FColor : TSDL_FColor;
begin
{$IFDEF RELEASE}
  try
{$ENDIF}
    if Count < 0 then Exit(False);

    case Count of
    0: Exit(True);
    1: Exit(Point(PArr[idxFirst]));
    2: Exit(LinesUnsafe(PArr, idxFirst, 2));
    3: Exit(TriangleFilledUnsafe(PArr, idxFirst));
    4: Exit(QuadFilledUnsafe(PArr, idxFirst));

    otherwise
      TriCount := PolygonTriangulate(PArr, idxFirst, Count, TriArr);
      if TriCount <= 0 then
        // Self-intersecting or degenerate: general even-odd scanline.
        Exit(PolygonFilledScanlines(PArr, idxFirst, Count));

      // One geometry call for the whole triangle list.
      Result := GetDrawColor(FColor)
        and SDL_RenderGeometryRaw(SDLRenderer, nil,
          @TriArr[0], SizeOf(TSDL_FPoint), // Points
          @FColor, 0, // Colors
          nil, 0, // UV
          CInt(Length(TriArr)), nil, 0, 0);
    end;
{$IFDEF RELEASE}
  except
    on E : Exception do Result := False;
  end;
{$ENDIF}
end;

function cCHXSDL3Renderer.PolygonFilled(const PArr: TSDLFPointDynArray;
  const idxFirst : CInt; Count : CInt): Boolean;
begin
  Result := IsValidArrayRange(Length(PArr), idxFirst, Count, 1,
    {$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%});
  if Count <= 0 then Exit; // It can be True

  Result := PolygonFilledUnsafe(PArr, idxFirst, Count) and Result;
end;

{
  PolygonFillOnly
}

function cCHXSDL3Renderer.PolygonFillOnlyUnsafe(const PArr: TSDLFPointDynArray;
  const idxFirst, Count : CInt): Boolean;
begin
{$IFDEF RELEASE}
  try
{$ENDIF}
    if Count < 0 then Exit(False);
    if Count <= 2 then Exit(True);

    case Count of
    // 0, 1, 2 : Exit(True);
    3 : Exit(TriangleFillOnlyUnsafe(PArr, idxFirst));
    4 : Exit(QuadFillOnlyUnsafe(PArr, idxFirst));

    otherwise
      // ToDo: Make a proper Polygon Only Fill. A geometric inset is complex for
      // concave polygons, so the float scanline (raw spans) is kept for now.
      Result := PolygonFillOnlyScanlines(PArr, idxFirst, Count, 1);
    end;
{$IFDEF RELEASE}
  except
    on E : Exception do Result := False;
  end;
{$ENDIF}
end;

function cCHXSDL3Renderer.PolygonFillOnly(const PArr: TSDLFPointDynArray;
  const idxFirst : CInt; Count : CInt): Boolean;
begin
  Result := IsValidArrayRange(Length(PArr), idxFirst, Count, 1,
    {$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%});
  if Count <= 2 then Exit;

  Result := PolygonFillOnlyUnsafe(PArr, idxFirst, Count) and Result;
end;

{
  FPPolygon
}

function cCHXSDL3Renderer.FPPolygonUnsafe(const PArr: TSDLFPointDynArray;
  const idxFirst, Count : CInt; const BorderC, FillC: TSDL_FColor): Boolean;
var
  Pushed : Boolean;
begin
  Pushed := False;
{$IFDEF RELEASE}
  try
{$ENDIF}
    Result := PushDrawColor(FillC);
    if not Result then Exit(False);
    Pushed := True;

    if BorderC = FillC then
    begin
      Result := FPPolygonFilledUnsafe(PArr, idxFirst, Count)
        and Result;
      Exit(PopDrawColor and Result);
    end;

    if FillC.A > 0 then
      Result := FPPolygonFillOnlyUnsafe(PArr, idxFirst, Count)
        and Result;

    if BorderC.A > 0 then
      Result := SetDrawColor(BorderC) // Don't Push
        and FPPolygonBorderUnsafe(PArr, idxFirst, Count)
        and Result;

    Result := PopDrawColor and Result;
{$IFDEF RELEASE}
  except
    on E : Exception do
    begin
      if Pushed then PopDrawColor;
      Result := False;
    end;
  end;
{$ENDIF}
end;

function cCHXSDL3Renderer.FPPolygon(const PArr: TSDLFPointDynArray;
  const idxFirst : CInt; Count : CInt; const BorderC, FillC: TSDL_FColor)
  : Boolean; overload;
begin
  Result := IsValidArrayRange(Length(PArr), idxFirst, Count, 1,
    {$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%});
  if Count <= 0 then Exit;

  Result := FPPolygonUnsafe(PArr, idxFirst, Count, BorderC, FillC);
end;

function cCHXSDL3Renderer.FPPolygon(const PArr: TSDLFPointDynArray;
  const BorderC, FillC: TSDL_FColor): Boolean;
begin
  Result := FPPolygon(PArr, 0, 0, BorderC, FillC);
end;

{
  FPPolygonBorder
}

function cCHXSDL3Renderer.FPPolygonBorderUnsafe(const PArr: TSDLFPointDynArray;
  const idxFirst, Count : CInt): Boolean;
var
  i : CInt;
begin
{$IFDEF RELEASE}
  try
{$ENDIF}
    if Count < 0 then Exit(False);

    case Count of
    0 : Exit(True);
    1 : Exit(FPPoint(PArr[idxFirst]));
    2 : Exit(FPLinesUnsafe(PArr, idxFirst, Count));

    otherwise
      i := idxFirst + Count - 1;
      Result := FPLine(PArr[i].X, PArr[i].Y, PArr[idxFirst].X, PArr[idxFirst].Y,
        True);
      for i := idxFirst to (i - 1) do // LOL
        Result := FPLine(PArr[i].X, PArr[i].Y,
          PArr[i + 1].X, PArr[i + 1].Y, True) and Result;
    end;
{$IFDEF RELEASE}
  except
    on E : Exception do Result := False;
  end;
{$ENDIF}
end;

function cCHXSDL3Renderer.FPPolygonBorder(const PArr: TSDLFPointDynArray;
  const idxFirst : CInt; Count : CInt): Boolean;
begin
  Result := IsValidArrayRange(Length(PArr), idxFirst, Count, 1,
    {$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%});
  if Count <= 0 then Exit; // It can be True

  Result := FPPolygonBorderUnsafe(PArr, idxFirst, Count) and Result;
end;

{
  FPPolygonFilled
}

function cCHXSDL3Renderer.FPPolygonFilledUnsafe(const PArr: TSDLFPointDynArray;
  const idxFirst, Count : CInt): Boolean;
{ Algorithm rationale & theoretical breakdown:

  In the absence of a precise, pre-packaged hardware algorithm, polygon filling
  is implemented using the Even-Odd Rule scanline algorithm.

  Each horizontal line (row) is scanned across the polygon's bounding box,
  finding edge intersections, sorting them by X coordinate, and filling
  scanline spans between paired intersections.

  Originally an _integer_ algorithm float coords are snaped to integer grid
  for consistent polygon draw.

  More flexible algorithm with some Logical Presentation subpixel adaptation
  can be seen in `PolygonFilledScanlines` fallback for complex concave and
  self-intersecting polygons.

  Surprisingly, using floats seems to be less problematic than actual
  integer implementation.

  Line Intersection Mathematics, given:

  - P1, P2: Endpoints of a polygon edge.
  - PI: Intersection point along the scanline.
  - CurrY: Current active scanline Y-coordinate.

  Interpolation formulas:

  - U = (CurrY - P1.Y) / (P2.Y - P1.Y)
  - PI.X = P1.X + U * (P2.X - P1.X)
  - PI.Y = CurrY

  Edge Cases & Constraints:

  - If (P2.Y - P1.Y) = 0: Division by zero occurs because the edge
    is completely horizontal.
  - If U NOT in [0..1]: The intersection point lies outside the physical
    segment/edge bounds.

  Both edge cases and are resolved via logical checks prior to division:

  1. Zero check: If the line is horizontal (P1.Y = P2.Y), it is ignored and
    this helps to fix concave corners (`^` and `v`) too
  2. Removing segments: If both endpoint Y are less than CurrY then segment
    is not useful any more and it can be deleted from list of segments.
  3. Bounds check: If both endpoints Y are simultaneously below
    CurrY, no intersection is possible. Calculating U is skipped entirely.
}
var
  MinX, MaxX, MinY, MaxY, CurrY, X1, X2, xIntersect: CFloat;
  ClipMinX, ClipMinY, ClipMaxX, ClipMaxY: CFloat;
  CurrSeg, aIndex: Integer;
  BoundsOk: Boolean;
  P1, P2: TSDL_FPoint;
  SegList: Array of TCHXSDLFSegment;
  XList: Array of CFloat; // Intersection values
begin
{$IFDEF RELEASE}
  try
{$ENDIF}
  if Count < 0 then Exit(False);
  case Count of
  0 : Exit(True);
  1 : Exit(FPPoint(PArr[idxFirst]));
  2 : Exit(FPLinesUnsafe(PArr, idxFirst, 2))

  // Triangles can have an optimized method
  // 3 : Exit(FPTriangleUnsafe(PArr, idxFirst))

  // Circular call
  // 4 : Exit(FPQuadUnsafe(PArr, idxFirst))

  otherwise

  Result := True;
  SetLength(SegList, Count);

  // Storing edges of the polygon as segments and computing bounding box.
  P2 := PArr[idxFirst].RoundF;
  MinX := P2.X; MaxX := P2.X;
  MinY := P2.Y; MaxY := P2.Y;
  SegList[0].P2 := P2; // Close the polygon (1), P1 will be added later.

  aIndex := 1;
  for CurrSeg := 1 to (Count - 1) do
  begin
    P1 := P2;
    P2 := PArr[idxFirst + CurrSeg].RoundF;
    if P2.X < MinX then MinX := P2.X;
    if P2.X > MaxX then MaxX := P2.X;
    if P2.Y < MinY then MinY := P2.Y;
    if P2.Y > MaxY then MaxY := P2.Y;

    // Don't add horizontal edges.
    if SameValue(P1.Y, P2.Y) then
    begin
      // Removing last position, previous values are kept.
      SetLength(SegList, High(SegList));
      Continue;
    end;

    SegList[aIndex].P1 := P1;
    SegList[aIndex].P2 := P2;
    Inc(aIndex);
  end;

  SegList[0].P1 := P2; // Close the polygon (2)

  // Clip scanlines to the visible renderer area.
  BoundsOk := GetRenderBounds(ClipMinX, ClipMinY, ClipMaxX, ClipMaxY);
  if BoundsOk then
  begin
    if (MaxX < ClipMinX) or (MinX > ClipMaxX)
      or (MaxY < ClipMinY) or (MinY > ClipMaxY) then
      Exit(True); // Completely outside.
    if MinY < ClipMinY then MinY := ClipMinY;
    if MaxY > ClipMaxY then MaxY := ClipMaxY;
  end;

  if (MaxY - MinY) > MaxRasterIterations then
  begin
    SDL_SetError('%s(%s) %s: Polygon is too tall for rasterization',
      [{$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%}]);
    Exit(False);
  end;

  // Scanlines and intersections are snapped to the integer pixel grid, as
  // FP vertices are.
  CurrY := MinY;
  while CurrY < MaxY do
  begin
    SetLength(XList, 0); // Removing previous intersections

    // Backwards because we will delete not more useful segments
    for CurrSeg := High(SegList) downto 0 do
    begin
      P1 := SegList[CurrSeg].P1;
      P2 := SegList[CurrSeg].P2;

      // Remove segment not useful anymore
      if (P1.Y < CurrY) and (P2.Y < CurrY) then
      begin
        Delete(SegList, CurrSeg, 1);
        Continue;
      end;

      // Check if the scanline intersects the segment
      if ((P1.Y <= CurrY) and (P2.Y > CurrY))
        or ((P1.Y > CurrY) and (P2.Y <= CurrY)) then
      begin
        // Calculate precise X intersection point
        xIntersect := P1.X + (CurrY - P1.Y) * (P2.X - P1.X) / (P2.Y - P1.Y);

        // Simple sorted insertion (maybe it is slow)
        aIndex := 0;
        while (aIndex <= High(XList)) and (XList[aIndex] < xIntersect) do
          Inc(aIndex);
        Insert(xIntersect, XList, aIndex);
      end;
    end;

    // Draw horizontal spans between pairs of intersections
    aIndex := 0;
    while aIndex < High(XList) do
    begin
      X1 := RoundCFloat(XList[aIndex]);
      X2 := RoundCFloat(XList[aIndex + 1]);

      if X1 <= X2 then
        Result := SDLLine(X1, CurrY, X2, CurrY) and Result;

      Inc(aIndex, 2);
    end;

    CurrY += 1;
  end;
  end; //case Count of
{$IFDEF RELEASE}
  except
    on E : Exception do Result := False;
  end;
{$ENDIF}
end;

function cCHXSDL3Renderer.FPPolygonFilled(const PArr: TSDLFPointDynArray;
  const idxFirst : CInt; Count : CInt): Boolean;
begin
  Result := IsValidArrayRange(Length(PArr), idxFirst, Count, 1,
    {$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%});
  if Count <= 0 then Exit;

  Result := FPPolygonFilledUnsafe(PArr, idxFirst, Count) and Result;
end;

{
  FPPolygonFillOnly
}

function cCHXSDL3Renderer.FPPolygonFillOnlyUnsafe(const PArr: TSDLFPointDynArray;
  const idxFirst, Count : CInt): Boolean;
{ See `cCHXSDL3Renderer.FPPolygonFilledUnsafe`

  Modified to draw only interior without borders and Floats.
}
var
  MinX, MaxX, MinY, MaxY, CurrY, X1, X2, xIntersect: CFloat;
  ClipMinX, ClipMinY, ClipMaxX, ClipMaxY: CFloat;
  CurrSeg, aIndex: Integer;
  BoundsOk: Boolean;
  P1, P2: TSDL_FPoint;
  SegList: Array of TCHXSDLFSegment;
  XList: Array of CFloat; // Intersection values
begin
{$IFDEF RELEASE}
  try
{$ENDIF}
  if Count < 0 then Exit(False);
  if Count <= 2 then Exit(True);

  //case Count of
  // Triangles can have an optimized method
  // 3 : Exit(FPTriangleUnsafe(PArr, idxFirst))

  // Circular call
  // 4 : Exit(FPQuadUnsafe(PArr, idxFirst))

  //otherwise
  Result := True;
  SetLength(SegList, Count);

  // Storing edges of the polygon as segments and computing bounding box.
  P2 := PArr[idxFirst].RoundF;
  MinX := P2.X; MaxX := P2.X;
  MinY := P2.Y; MaxY := P2.Y;
  SegList[0].P2 := P2; // Close the polygon (1), P1 will be added later.

  aIndex := 1;
  for CurrSeg := 1 to (Count - 1) do
  begin
    P1 := P2;
    P2 := PArr[idxFirst + CurrSeg].RoundF;

    if P2.X < MinX then MinX := P2.X;
    if P2.X > MaxX then MaxX := P2.X;
    if P2.Y < MinY then MinY := P2.Y;
    if P2.Y > MaxY then MaxY := P2.Y;

    // Don't add horizontal edges.
    if SameValue(P1.Y, P2.Y) then
    begin
      // Removing last position, previous values are kept.
      SetLength(SegList, High(SegList));
      Continue;
    end;

    SegList[aIndex].P1 := P1;
    SegList[aIndex].P2 := P2;
    Inc(aIndex);
  end;

  SegList[0].P1 := P2; // Close the polygon (2)

  // Nothing to fill
  if ((MaxX - MinX) < 2) or ((MaxY - MinY) < 2) then
    Exit(True);

  // Clip scanlines to the visible renderer area.
  BoundsOk := GetRenderBounds(ClipMinX, ClipMinY, ClipMaxX, ClipMaxY);
  if BoundsOk then
  begin
    if (MaxX < ClipMinX) or (MinX > ClipMaxX)
      or (MaxY < ClipMinY) or (MinY > ClipMaxY) then
      Exit(True); // Completely outside.
    if MinY < ClipMinY then MinY := ClipMinY;
    if MaxY > ClipMaxY then MaxY := ClipMaxY;
  end;

  if (MaxY - MinY) > MaxRasterIterations then
  begin
    SDL_SetError('%s(%s) %s: Polygon is too tall for rasterization',
      [{$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%}]);
    Exit(False);
  end;

  CurrY := MinY + 1; // Skip border
  while CurrY < MaxY do
  begin
    SetLength(XList, 0); // Removing previous intersections

    // Backwards because we wil delete not more useful segments
    for CurrSeg := High(SegList) downto 0 do
    begin
      P1 := SegList[CurrSeg].P1;
      P2 := SegList[CurrSeg].P2;

      // Remove segment not useful anymore
      if (P1.Y < CurrY) and (P2.Y < CurrY) then
      begin
        Delete(SegList, CurrSeg, 1);
        Continue;
      end;

      // Check if the scanline intersects the segment
      if ((P1.Y <= CurrY) and (P2.Y > CurrY))
        or ((P1.Y > CurrY) and (P2.Y <= CurrY)) then
      begin
        // Calculate precise X intersection point
        xIntersect := P1.X + (CurrY - P1.Y) * (P2.X - P1.X) / (P2.Y - P1.Y);

        // Simple sorted insertion (maybe is slow)
        aIndex := 0;
        while (aIndex <= High(XList)) and (XList[aIndex] < xIntersect) do
          Inc(aIndex);
        Insert(xIntersect, XList, aIndex);
      end;
    end;

    // Draw horizontal spans between pairs of intersections
    aIndex := 0;
    while aIndex < High(XList) do
    begin
      X1 := RoundCFloat(XList[aIndex] + 1);
      X2 := RoundCFloat(XList[aIndex + 1] - 1);

      if X1 <= X2 then
        Result := Self.SDLLine(X1, CurrY, X2, CurrY) and Result;

      Inc(aIndex, 2);
    end;

    CurrY += 1;
  end;
  //end; // case Count of
{$IFDEF RELEASE}
  except
    on E : Exception do Result := False;
  end;
{$ENDIF}
end;

function cCHXSDL3Renderer.FPPolygonFillOnly(const PArr: TSDLFPointDynArray;
  const idxFirst : CInt; Count : CInt): Boolean;
begin
  Result := IsValidArrayRange(Length(PArr), idxFirst, Count, 1,
    {$I %FILE%}, {$I %LINE%}, {$I %CURRENTROUTINE%});
  // `Count <= 2` includes:
  //  - Result = False
  //  - 1, 2: Point or line, nothing to fill inside.
  if Count <= 2 then Exit;

  // ToDo: If TriangleFillOnly has an optimized method...
  // if Count = 3 then
  //   Exit(TriangleFillOnlyUnsafe(PArr, idxFirst));

  Result := FPPolygonFillOnlyUnsafe(PArr, idxFirst, Count) and Result;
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
