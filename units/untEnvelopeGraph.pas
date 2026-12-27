unit untEnvelopeGraph;

{$mode objfpc}{$H+}

interface

function SymbolicEnvelopeStageWidth(const ARate, AMaximumRate: integer): double;

implementation

uses
  Math;

const
  MinimumSymbolicStageWidth = 12.0;
  MaximumSymbolicStageWidth = 60.0;

function SymbolicEnvelopeStageWidth(const ARate, AMaximumRate: integer): double;
var
  ClampedRate: integer;
begin
  if AMaximumRate <= 0 then
    Exit(MinimumSymbolicStageWidth);

  ClampedRate := EnsureRange(ARate, 0, AMaximumRate);
  Result := MinimumSymbolicStageWidth +
    ((MaximumSymbolicStageWidth - MinimumSymbolicStageWidth) *
    (AMaximumRate - ClampedRate) / AMaximumRate);
end;

end.
