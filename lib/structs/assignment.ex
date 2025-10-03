defmodule Exic.Structs.Assignment do
  defstruct type: :assignment, left: nil, operator: :=, right: nil

  @type t :: %__MODULE__{
          # type: :assignment,
          # operator: :=,
          left: any(),
          right: any()
        }

  def parse({:=, _, [left, right]}) do
    %__MODULE__{
      left: Exic.Lexer.parse(left),
      right: Exic.Lexer.parse(right)
    }
  end
end
