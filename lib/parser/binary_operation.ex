defmodule Exic.Parser.BinaryOperation do
  import Exic.Instructions
  alias Exic.Register
  alias Exic.Structs.Variable
  alias Exic.Structs.BinaryOperation

  def parse(
        %BinaryOperation{left: %BinaryOperation{}, right: %BinaryOperation{}} = binary_operation
      ) do
    dbg("Binary: LR Binary")
    operator = get_binary_instruction(binary_operation.operator)
    {:ok, last_register} = Register.peek_dynamic_register()

    preamble = parse(binary_operation.left)
    {:ok, op_reg_left} = Register.peek_dynamic_register()
    preamble = preamble <> parse(binary_operation.right)
    dbg(preamble)
    {:ok, op_reg_right} = Register.peek_dynamic_register()
    "#{preamble}\n#{operator} #{last_register} #{op_reg_left} #{op_reg_right}"
  end

  def parse(%BinaryOperation{left: %BinaryOperation{}} = binary_operation) do
    dbg("Binary: L Binary")
    operator = get_binary_instruction(binary_operation.operator)
    {:ok, last_register} = Register.peek_dynamic_register()
    {:ok, op_reg} = Register.push_dynamic_register()
    preamble = parse(binary_operation.left)

    "#{preamble}\n#{operator} #{last_register} #{op_reg} #{Exic.Parser.parse(binary_operation.right)}"
  end

  def parse(%BinaryOperation{left: %Variable{}, right: %BinaryOperation{}} = binary_operation) do
    dbg("Binary: L var, R Binary")
    operator = get_binary_instruction(binary_operation.operator)
    {:ok, last_register} = Register.peek_dynamic_register()
    {:ok, op_reg} = Register.push_dynamic_register()
    preamble = parse(binary_operation.right)

    "#{preamble}\n#{operator} #{last_register} #{Exic.Parser.parse(binary_operation.left)} #{op_reg}"
  end

  def parse(%BinaryOperation{right: %BinaryOperation{}} = binary_operation) do
    dbg("Binary: R Binary")
    operator = get_binary_instruction(binary_operation.operator)
    {:ok, last_register} = Register.peek_dynamic_register()
    {:ok, op_reg} = Register.push_dynamic_register()
    preamble = parse(binary_operation.right)

    "#{preamble}\n#{operator} #{last_register} #{Exic.Parser.parse(binary_operation.left)} #{op_reg}"
  end

  def parse(%Exic.Structs.BinaryOperation{} = binary_operation) do
    op = get_binary_instruction(binary_operation.operator)
    {:ok, register} = Register.push_dynamic_register()
    left = Exic.Parser.parse(binary_operation.left)
    right = Exic.Parser.parse(binary_operation.right)
    "#{op} #{register} #{left} #{right}"
  end
end
