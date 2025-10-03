defmodule Exic.Lexer do
  alias Exic.Register

  require Logger
  require Exic.Instructions

  # Module
  def parse({:defmodule, _meta, [{:__aliases__, _, _module_name}, [do: _body]]} = ast),
    do: Exic.Structs.Module.parse(ast)

  # Module Attribute
  def parse({:@, _, [{_name, _, [_value]}]} = ast), do: Exic.Structs.ModuleAttribute.parse(ast)

  # Module Attribute Call
  def parse({:@, _, [{_name, _, nil}]} = ast), do: Exic.Structs.ModuleAttributeCall.parse(ast)

  # Code Block - Not very special :^)
  def parse({:__block__, _, args}) when is_list(args) do
    Enum.map(args, &Exic.Lexer.parse/1)
  end

  # Function
  def parse({:def, _, [{_function_name, _, [:cache_return]}, [do: _body]]} = ast),
    do: Exic.Structs.Function.parse(ast)

  def parse({:def, _, [{_function_name, _, _}, [do: _body]]} = ast),
    do: Exic.Structs.Function.parse(ast)

  # Function Call
  def parse({_function_name, _, []} = ast), do: Exic.Structs.FunctionCall.parse(ast)
  def parse({_function_name, _, [:link]} = ast), do: Exic.Structs.FunctionCall.parse(ast)

  # Assignment
  def parse({:=, _, [_left, _right]} = ast), do: Exic.Structs.Assignment.parse(ast)

  # Binary Operation
  def parse({op, _, [_left, _right]} = ast)
      when Exic.Instructions.is_binary_operation(op) or Exic.Instructions.is_binary_comparison(op),
      do: Exic.Structs.BinaryOperation.parse(ast)

  # Unary Operation
  def parse({op, _, [_value]} = ast) when Exic.Instructions.is_unary_operation(op),
    do: Exic.Structs.UnaryOperation.parse(ast)

  # Variable
  def parse({name, _, nil} = ast) when is_atom(name), do: Exic.Structs.Variable.parse(ast)

  # Literal
  def parse({_type, _, [value]} = ast) when is_number(value), do: Exic.Structs.Literal.parse(ast)
  def parse(value) when is_number(value), do: Exic.Structs.Literal.parse(value)

  # Fallthrough / Defaults
  # def parse([value]), do: Exic.Structs.Literal.parse(value)
  # def parse(value), do: Exic.Structs.Literal.parse(value)

  def parse({:import, _, _}), do: nil

  def(parse({:sgt, _, [into, left, right]})) do
    into = Exic.Lexer.parse(into)
    left = Exic.Lexer.parse(left)
    right = Exic.Lexer.parse(right)

    %Exic.Structs.Assignment{
      left: into,
      right: %Exic.Structs.BinaryOperation{left: left, operator: :>, right: right}
    }
  end

  def parse(element) do
    Logger.warning(element)
    []
  end
end
