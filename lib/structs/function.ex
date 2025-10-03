defmodule Exic.Structs.Function do
  defstruct type: :function, name: nil, body: nil, nested: false

  @type t :: %__MODULE__{
          name: atom(),
          body: map(),
          nested: false | true
        }

  def parse({:def, _, [{function_name, _, [:cache_return]}, [do: body]]} = func) do
    %Exic.Structs.Function{
      name: function_name,
      body: Exic.Lexer.parse(body),
      nested: true
    }
  end

  def parse({:def, _, [{function_name, _, _args}, [do: body]]} = func) do
    %Exic.Structs.Function{
      name: function_name,
      body: Exic.Lexer.parse(body)
    }
  end
end

defmodule Exic.Structs.FunctionCall do
  defstruct type: :function_call, name: nil, link: false

  @type t :: %__MODULE__{
          name: atom(),
          link: false | true
        }

  def parse({function_name, _, []}) do
    %__MODULE__{
      name: function_name
    }
  end

  def parse({function_name, _, [:link]}) do
    %__MODULE__{
      name: function_name,
      link: true
    }
  end
end
