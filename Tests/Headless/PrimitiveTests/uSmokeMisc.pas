unit uSmokeMisc;
{< cSmokeMiscTests non-primitive smoke tests for CHXSDL3. }
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

interface

uses
  SysUtils, CTypes, Math, SDL3,
  uCHXSDL3TypeHelpers,
  ucCHXSDL3Renderer,
  ucCHXTestGroup, uSmokeBase;

type

  { cSmokeMiscTests }

  cSmokeMiscTests = class(cSmokeTestBase)
  published
    procedure TestColorStack;
    procedure TestLogicalPresentation;
  end;

implementation

procedure cSmokeMiscTests.TestColorStack;
begin
  // Color stack must stay balanced.
  MustTrue(R.PushDrawColor(1, 0, 0, 1), 'PushDrawColor');
  MustTrue(R.PushDrawColor(1, 0, 0, 1), 'PushDrawColor(same)');
  MustTrue(R.PopDrawColor, 'PopDrawColor');
  MustTrue(R.PopDrawColor, 'PopDrawColor');
end;

procedure cSmokeMiscTests.TestLogicalPresentation;
begin
  // Logical presentation stack must survive failed pushes/pops.
  MustTrue(Win.PushRenderSize(160, 120), 'PushRenderSize');
  MustTrue(Win.PopRenderSize, 'PopRenderSize');
  MustTrue(Win.PushRenderSize(0, 0), 'PushRenderSize(0)');
  MustTrue(Win.PopRenderSize, 'PopRenderSize');
end;

end.
