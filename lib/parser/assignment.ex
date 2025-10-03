defmodule Exic.Parser.Assignment do
  import Exic.Instructions
  alias Exic.Register
  alias Exic.Structs.Assignment
  alias Exic.Structs.BinaryOperation
  alias Exic.Structs.Variable
  alias Exic.Structs.Literal

  def parse(%Assignment{left: %Variable{}, right: %Variable{}} = assignment) do
    dbg("Assign: L var, R var")
    {:ok, register_left} = Register.push_static_register(assignment.left.name)
    {:ok, register_right} = Register.push_static_register(assignment.right.name)
    dbg(register_left)
    dbg(register_right)
    # preamble = parse(assignment.right)
    # dbg(register_value)
    "move #{register_left} #{register_right}"
  end

  def parse(%Assignment{left: %Variable{}, right: %Literal{}} = assignment) do
    dbg("Assign: L var, R var")
    left_val = Exic.Parser.parse(assignment.left)
    right_val = Exic.Parser.parse(assignment.right)
    # {:ok, register_right} = Register.push_static_register(assignment.right.name)
    # preamble = parse(assignment.right)
    # dbg(register_value)
    "move #{left_val} #{right_val}"
  end

  def parse(%Assignment{left: %Variable{}, right: %BinaryOperation{}} = assignment) do
    dbg("Assign: L var, R ops")

    # if assignment.left == assignment.right.left do
    #   dbg("THEY ARE THE SAME!!")
    {:ok, register_value} = Register.push_static_register(assignment.left.name)
    parse_binary_with_static_register(assignment.right, register_value)
    # else
    #   {:ok, static_register} = Register.push_static_register(assignment.left.name)
    #   preamble = parse(assignment.right)
    #   {:ok, binary_reg} = Register.pop_dynamic_register()
    #   "#{preamble}\nmove #{static_register} #{binary_reg}"
    # end
  end

  def parse(%Assignment{left: %BinaryOperation{}} = assignment) do
    dbg("Assign: L ops")
    {:ok, register_value} = Register.peek_dynamic_register()
    preamble = Exic.Parser.parse(assignment.left)
    dbg(register_value)
    "#{preamble}\nmove #{register_value} #{Exic.Parser.parse(assignment.right)}"
  end

  def parse(%Assignment{right: %BinaryOperation{}} = assignment) do
    dbg("Assign: R ops")
    {:ok, register_value} = Register.peek_dynamic_register()
    preamble = Exic.Parser.parse(assignment.right)
    dbg(register_value)
    "#{preamble}\nmove #{Exic.Parser.parse(assignment.left)} #{register_value}"
  end

  def parse(%Exic.Structs.Assignment{} = assignment) do
    dbg("Assign: None")
    left_parsed = Exic.Parser.parse(assignment.left)
    right_parsed = Exic.Parser.parse(assignment.right)
    # preamble_left = parse(assignment.left)
    # preamble_right = parse(assignment.right)
    # "move #{left.name} #{assignment.right}"
    "move #{left_parsed} #{right_parsed}"
  end

  defp parse_binary_with_static_register(
         %BinaryOperation{right: %BinaryOperation{left: %Literal{}, right: %Literal{}}} =
           binary_operation,
         static_register
       ) do
    operator = get_binary_instruction(binary_operation.operator)
    left_value = Exic.Parser.parse(binary_operation.left)
    right_value = parse(binary_operation.right)
    "#{operator} #{static_register} #{left_value} #{right_value}"
  end

  defp parse_binary_with_static_register(
         %BinaryOperation{left: %Variable{}, right: %Variable{}} = binary_operation,
         static_register
       ) do
    operator = get_binary_instruction(binary_operation.operator)
    {:ok, register_left} = Register.push_static_register(binary_operation.left.name)
    {:ok, register_right} = Register.push_static_register(binary_operation.right.name)

    "#{operator} #{static_register} #{register_left} #{register_right}"
  end

  defp parse_binary_with_static_register(
         %BinaryOperation{left: %Variable{}, right: %Literal{}} = binary_operation,
         static_register
       ) do
    operator = get_binary_instruction(binary_operation.operator)
    {:ok, register_left} = Register.push_static_register(binary_operation.left.name)
    right_parsed = Exic.Parser.parse(binary_operation.right)

    "#{operator} #{static_register} #{register_left} #{right_parsed}"
  end

  defp parse_binary_with_static_register(
         %BinaryOperation{right: %Literal{}} = binary_operation,
         static_register
       ) do
    operator = get_binary_instruction(binary_operation.operator)

    "#{operator} #{static_register} #{static_register} #{Exic.Parser.parse(binary_operation.right)}"
  end

  defp parse_binary_with_static_register(
         %BinaryOperation{right: %BinaryOperation{}} = binary_operation,
         static_register
       ) do
    dbg(binary_operation.right)
    operator = get_binary_instruction(binary_operation.operator)
    preamble = Exic.Parser.parse(binary_operation.right)
    {:ok, register_right} = Register.pop_dynamic_register()
    "#{preamble}\n#{operator} #{static_register} #{static_register} #{register_right}"
  end
end
