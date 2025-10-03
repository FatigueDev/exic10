defmodule Exic.Structs.BinaryOperation do
  require Exic.Instructions

  defstruct type: :binary_operation, left: nil, operator: nil, right: nil

  @type t :: %__MODULE__{
          left: any(),
          operator: atom(),
          right: any()
        }

  def parse({op, _, [left, right]} = ast)
      when Exic.Instructions.is_binary_operation(op) or Exic.Instructions.is_binary_comparison(op) do
    %__MODULE__{
      operator: op,
      left: Exic.Lexer.parse(left),
      right: Exic.Lexer.parse(right)
    }
  end
end
