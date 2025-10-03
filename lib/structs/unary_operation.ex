defmodule Exic.Structs.UnaryOperation do
  require Exic.Instructions
  defstruct type: :unary_operation, operator: nil, value: nil

  @type t :: %__MODULE__{
          # type: :unary_operation,
          operator: atom(),
          value: number() | nil
        }

  def parse({op, _, [value]}) when Exic.Instructions.is_unary_operation(op) do
    Exic.Lexer.parse(-value)
  end
end
