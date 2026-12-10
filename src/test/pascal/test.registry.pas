{ Central registry of blaise-sql test units. Each suite self-registers in
  its initialization section; this unit pulls them into the runner. }

unit Test.Registry;

interface

uses
  Sql.C1C2.Tests, Sql.F0.Tests, Sql.K0.Tests, Sql.L1.Tests,
  Sql.O1.Tests, Sql.O2.Tests, Sql.O3.Tests, Sql.O4.Tests,
  Sql.O5.Tests, Sql.P1.Tests, Sql.R1.Tests, Sql.R2.Tests,
  Sql.S1X1.Tests, Sql.S2.Tests, Sql.T1.Tests, Sql.V1.Tests,
  Sql.V2.Tests, Sql.Config.Tests;

implementation

end.
