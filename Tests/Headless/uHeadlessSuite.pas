unit uHeadlessSuite;
{< Shared runner for the headless CHXTests primitive suites. }
{$mode ObjFPC}{$H+}

interface

uses
  ucCHXTestGroup;

type
  THeadlessSuiteSetup = procedure(const aRoot: cCHXTestGroup);

procedure RunHeadlessSuite(const aSuiteName: String;
  const aSetup: THeadlessSuiteSetup);
{< Create the root group, add console/JSON writers and run the suite.

  The setup callback adds the family groups to `aRoot`. SDL video is
  initialized before the tests and quit afterwards; the exit code follows the
  CHXTests conventions and also covers JSON save errors.
}

implementation

uses
  SysUtils, SDL3,
  ucCHXTWConsole, ucCHXTWJSON, uCHXTestJSON;

procedure RunHeadlessSuite(const aSuiteName: String;
  const aSetup: THeadlessSuiteSetup);
var
  Root: cCHXTestGroup;
  JSONWriter: cCHXTWJSON;
begin
  SDL_SetAppMetadata(PAnsiChar(aSuiteName), '1.0',
    PAnsiChar('com.chixpy.' + aSuiteName));
  SDL_Init(SDL_INIT_VIDEO);

  Root := cCHXTestGroup.Create(aSuiteName);
  try
    Root.AddWriter(cCHXTWConsole);
    AddJSONWriter(Root, aSuiteName, JSONWriter);
    aSetup(Root);
    ExitCode := Root.RunAllCases;
    CheckJSONSaveError(JSONWriter, ExitCode);
  finally
    Root.Free;
  end;

  SDL_Quit;
end;

end.
