defmodule Exic.Structs.Literal do
  defstruct [:type, :value]

  @type t :: %__MODULE__{
          type: atom(),
          value: number()
        }

  def parse({type, _, [value]} = ast) do
    dbg(ast)

    %__MODULE__{
      type: type,
      value: value
    }
  end

  def parse(value) when is_integer(value) do
    %__MODULE__{
      type: :integer,
      value: value
    }
  end

  def parse(value) when is_float(value) do
    %__MODULE__{
      type: :float,
      value: value
    }
  end

  # def parse([value]) when is_integer(value) do
  #   %__MODULE__{
  #     type: :integer,
  #     value: value
  #   }
  # end

  # def parse(value), do: value
end
