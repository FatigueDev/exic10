defmodule Exic.Structs.Module do
  defstruct type: :module, name: nil, body: nil

  @type t :: %Exic.Structs.Module{
          name: atom(),
          body: map()
        }

  def parse({:defmodule, _meta, [{:__aliases__, _, [module_name]}, [do: body]]} = mo) do
    %Exic.Structs.Module{
      name: module_name,
      body: Exic.Lexer.parse(body)
    }
  end
end
