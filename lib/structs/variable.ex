defmodule Exic.Structs.Variable do
  defstruct type: :variable, name: nil

  @type t :: %__MODULE__{
          name: atom()
        }

  def parse({name, _, nil}) when is_atom(name) do
    %__MODULE__{
      type: :variable,
      name: name
    }
  end

  # def parse({name, _, [value]}) when is_atom(name) do
  #   %__MODULE__{
  #     type: :variable,
  #     name: name
  #   }
  # end
end
