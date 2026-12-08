unit uSmokeBase;
{< Common base for CHXSDL3 renderer smoke tests. }
{$mode ObjFPC}{$H+}{$INLINE ON}{$WARN 6058 OFF}

interface

uses
  SysUtils, SDL3,
  ucCHXSDL3Window, ucCHXSDL3Renderer,
  ucCHXTestGroup;

type

  { cSmokeTestBase }

  cSmokeTestBase = class(cCHXTestGroup)
  protected
    Win: cCHXSDL3Window;
    R: cCHXSDL3Renderer;

    procedure DoGroupStart; override;
    procedure DoGroupEnd; override;
  end;

implementation

procedure cSmokeTestBase.DoGroupStart;
begin
  inherited DoGroupStart;

  Win := cCHXSDL3Window.Create('Smoke primitives', 320, 240, 1, False,
    'software');
  R := Win.Renderer;
end;

procedure cSmokeTestBase.DoGroupEnd;
begin
  Win.Free;
  Win := nil;
  R := nil;

  inherited DoGroupEnd;
end;

end.
