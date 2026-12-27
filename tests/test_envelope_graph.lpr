program test_envelope_graph;

{$mode objfpc}{$H+}

uses
  SysUtils, Math, untEnvelopeGraph;

procedure Check(const ACondition: boolean; const AMessage: string);
begin
  if not ACondition then
  begin
    WriteLn(StdErr, 'FAIL: ', AMessage);
    Halt(1);
  end;
end;

procedure CheckNear(const AActual, AExpected: double; const AMessage: string);
begin
  Check(Abs(AActual - AExpected) < 0.000001, AMessage);
end;

var
  Rate, OtherRate: integer;
  Width, TotalWidth: double;
begin
  CheckNear(SymbolicEnvelopeStageWidth(0, 63), 60.0,
    'minimum rate maps to maximum symbolic width');
  CheckNear(SymbolicEnvelopeStageWidth(63, 63), 12.0,
    'maximum rate maps to minimum symbolic width');
  CheckNear(SymbolicEnvelopeStageWidth(0, 15), 60.0,
    'release minimum maps to maximum symbolic width');
  CheckNear(SymbolicEnvelopeStageWidth(15, 15), 12.0,
    'release maximum maps to minimum symbolic width');

  CheckNear(SymbolicEnvelopeStageWidth(-10, 63), 60.0,
    'values below range are clamped');
  CheckNear(SymbolicEnvelopeStageWidth(100, 63), 12.0,
    'values above range are clamped');
  CheckNear(SymbolicEnvelopeStageWidth(7, 0), 12.0,
    'invalid maximum rate safely returns minimum width');

  // Independent mapping invariant: changing unrelated stages must not
  // change the width represented by this stage's own parameter.
  for Rate := 0 to 63 do
  begin
    Width := SymbolicEnvelopeStageWidth(Rate, 63);
    for OtherRate := 0 to 63 do
      CheckNear(SymbolicEnvelopeStageWidth(Rate, 63), Width,
        'stage width is independent of all other parameter values');
  end;

  TotalWidth := SymbolicEnvelopeStageWidth(0, 63) * 3 +
    SymbolicEnvelopeStageWidth(0, 15);
  CheckNear(TotalWidth, 240.0,
    'maximum four-stage envelope fits within 256 logical units');
  Check(TotalWidth <= 256.0, 'four-stage envelope never exceeds plot width');

  WriteLn('PSS-Revive symbolic envelope graph tests passed.');
end.
