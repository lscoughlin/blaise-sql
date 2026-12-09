{ Test runner for blaise-sql. Pulls in every suite via Test.Registry and
  runs them with the text runner. Exits 0 when everything passes and 1
  otherwise, so it is CI-friendly. }

program TestRunner;

uses
  blaise.testing,
  blaise.testing.runner.text,
  Test.Registry;

begin
  Halt(RunAll());
end.
