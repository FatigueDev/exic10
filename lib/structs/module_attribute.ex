defmodule Exic.Structs.ModuleAttribute do
  defstruct type: :module_attribute, name: nil, value: nil

  @type t :: %__MODULE__{
          name: atom(),
          value: any()
        }

  def parse({:@, _, [{name, _, [value]}]}) do
    %__MODULE__{
      name: name,
      value: Exic.Lexer.parse(value)
    }
  end
end

defmodule Exic.Structs.ModuleAttributeCall do
  defstruct type: :module_attribute_call, name: nil

  @type t :: %__MODULE__{
          name: atom()
        }

  def parse({:@, _, [{name, _, nil}]}) do
    %__MODULE__{
      name: name
    }
  end
end
