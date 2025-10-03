defmodule Exic.Parser do
  alias Exic.Register
  alias Exic.Structs.Assignment
  alias Exic.Structs.Variable
  alias Exic.Structs.Literal
  alias Exic.Structs.BinaryOperation
  alias Exic.Structs.FunctionCall
  import Exic.Instructions

  def parse(%Exic.Structs.Module{} = module) do
    dbg(module)
    body_string = parse_body(module.body, "")
    "# #{module.name}\n#{body_string}"
  end

  def parse_body([nil | tail], acc) do
    # acc = "#{parse(head)}\n"
    parse_body(tail, acc)
  end

  def parse_body([head | tail], "") do
    dbg(head)
    acc = "#{parse(head)}\n"
    parse_body(tail, acc)
  end

  def parse_body([head], acc) do
    dbg(head)
    "#{acc}#{parse(head)}"
  end

  def parse_body([head | tail], acc) do
    dbg(head)
    acc = "#{acc}#{parse(head)}\n"
    parse_body(tail, acc)
  end

  def parse_body([], acc) do
    "#{acc}"
  end

  def parse_body(fallthrough, acc), do: "#{acc}#{parse(fallthrough)}\n"

  def parse(
        %Exic.Structs.ModuleAttribute{value: %Exic.Structs.BinaryOperation{} = binary_operation} =
          module_attribute
      ) do
    binary_string = parse(binary_operation)
    "#{binary_string}\ndefine #{module_attribute.name} r0"
  end

  def parse(%Exic.Structs.ModuleAttribute{} = module_attribute) do
    "define #{module_attribute.name} #{parse(module_attribute.value)}"
  end

  def parse(%Exic.Structs.ModuleAttributeCall{} = module_attribute) do
    "#{module_attribute.name}"
  end

  def parse(%Exic.Structs.Function{nested: true} = function) do
    {:ok, stored_return_address} = Register.push_dynamic_register()
    body_string = parse_body(function.body, "")
    "#{function.name}:\nmove #{stored_return_address} ra\n#{body_string}"
  end

  def parse(%Exic.Structs.Function{} = function) do
    body_string = parse_body(function.body, "")
    "#{function.name}:\n#{body_string}"
  end

  def parse(%FunctionCall{name: :yield}), do: "yield"

  def parse(%FunctionCall{link: true} = function_call),
    do: "jal #{function_call.name}"

  def parse(%FunctionCall{name: :return}) do
    {:ok, return_address} = Register.peek_dynamic_register()
    "j #{return_address}"
  end

  def parse(%FunctionCall{} = function_call) do
    "j #{function_call.name}"
  end

  # def parse(
  #       %Exic.Structs.Assignment{
  #         left:
  #           %Exic.Structs.BinaryOperation{
  #             left: binary_left,
  #             right: binary_right,
  #             operator: binary_operator
  #           } = binary_argument
  #       } = assignment
  #     ) do
  # end

  # def parse(
  #       %Exic.Structs.Assignment{
  #         right:
  #           %Exic.Structs.BinaryOperation{
  #             left: binary_left,
  #             right: binary_right,
  #             operator: binary_operator
  #           } = binary_argument
  #       } = assignment
  #     ) do
  #   binary_operator = Exic.Instructions.get_binary_instruction(binary_operator)

  #   binary_left = get_binary_operation_child(binary_left)
  #   binary_right = get_binary_operation_child(binary_right)
  #   left_parsed = parse(assignment.left)

  #   cond do
  #     is_struct(binary_left, BinaryOperation) and is_struct(binary_right, BinaryOperation) ->
  #       dbg("Left Right struct op")

  #       "#{parse(binary_left)}#{parse(binary_right)}#{binary_operator} #{left_parsed} (temp_reg_1) (temp_reg_2)"

  #     is_struct(binary_right, BinaryOperation) ->
  #       dbg("Right struct op")
  #       "#{parse(binary_right)}#{binary_operator} #{left_parsed} #{binary_left} (temp_reg_1)"

  #     is_struct(binary_left, BinaryOperation) ->
  #       dbg("Left struct op")
  #       "#{parse(binary_left)}#{binary_operator} #{left_parsed} (temp_reg_1) #{binary_right}"

  #     true ->
  #       dbg("not struct op")
  #       "#{binary_operator} #{left_parsed} #{binary_left} #{binary_right}"
  #   end
  # end

  def parse(%BinaryOperation{} = binary_operation),
    do: Exic.Parser.BinaryOperation.parse(binary_operation)

  # def parse(%BinaryOperation{left: %BinaryOperation{}} = binary_operation), do: Exic.Parser.BinaryOperation.parse(binary_operation)

  # def parse(%BinaryOperation{left: %Variable{}, right: %BinaryOperation{}} = binary_operation) do
  #   dbg("Binary: L var, R Binary")
  #   operator = get_binary_instruction(binary_operation.operator)
  #   {:ok, last_register} = Register.peek_dynamic_register()
  #   {:ok, op_reg} = Register.push_dynamic_register()
  #   preamble = parse(binary_operation.right)
  #   "#{preamble}\n#{operator} #{last_register} #{parse(binary_operation.left)} #{op_reg}"
  # end

  # def parse(%BinaryOperation{right: %BinaryOperation{}} = binary_operation) do
  #   dbg("Binary: R Binary")
  #   operator = get_binary_instruction(binary_operation.operator)
  #   {:ok, last_register} = Register.peek_dynamic_register()
  #   {:ok, op_reg} = Register.push_dynamic_register()
  #   preamble = parse(binary_operation.right)
  #   "#{preamble}\n#{operator} #{last_register} #{parse(binary_operation.left)} #{op_reg}"
  # end

  # def parse(%BinaryOperation{right: %BinaryOperation{}} = binary_operation) do
  #   operator = get_binary_instruction(binary_operation.operator)
  #   preamble = parse(binary_operation.right)
  #   # {:ok, last_register} = Register.pop()
  #   {:ok, op_reg} = Register.push_dynamic_register()
  #   dbg("Right_Assign Reg: #{op_reg}")
  #   "#{preamble}\n#{operator} r1 #{parse(binary_operation.left)} r2"
  # end

  def parse(%Exic.Structs.Assignment{} = assignment), do: Exic.Parser.Assignment.parse(assignment)

  # def parse(%Exic.Structs.Assignment{right: %Exic.Structs.Variable{} = right} = assignment) do
  #   # preamble_left = parse(assignment.left)
  #   # preamble_right = parse(assignment.right)
  #   # "move #{assignment.left} #{right.name}"
  #   "Right assignment"
  # end

  # def parse(%Exic.Structs.Assignment{left: left} = assignment) do
  #   preamble = parse(left)
  #   "#{preamble}move r0 #{assignment.right}"
  # end

  # def parse(%Exic.Structs.Assignment{} = assignment) do
  #   # preamble_left = parse(assignment.left)
  #   # preamble_right = parse(assignment.right)
  #   "move #{assignment.left} #{assignment.right}"
  # end

  # def parse(
  #       %Exic.Structs.BinaryOperation{left: %Exic.Structs.BinaryOperation{} = left} =
  #         binary_operation
  #     ) do
  #   op = get_binary_instruction(binary_operation.operator)
  #   left_evaluation = parse(left)
  #   "#{op} r0 #{left_evaluation} #{parse(binary_operation.right)}\n"
  # end

  # def parse(
  #       %Exic.Structs.BinaryOperation{
  #         right: %Exic.Structs.BinaryOperation{} = binary_operation_nested
  #       } =
  #         binary_operation
  #     ) do
  #   op = get_binary_instruction(binary_operation.operator)
  #   left = parse(binary_operation.left)
  #   binary_string = parse(binary_operation_nested)
  #   "#{binary_string}\n#{op} r0 #{left} r1"
  # end

  def parse(%Exic.Structs.Literal{} = literal) do
    "#{literal.value}"
  end

  def parse(%Exic.Structs.Variable{} = variable) do
    {:ok, register} = Register.push_static_register(variable.name)
    "#{register}"
  end

  # defp get_binary_operation_child(binary_operator_child) do
  #   case binary_operator_child do
  #     %Exic.Structs.Variable{} = v -> parse(v)
  #     %Exic.Structs.Literal{} = v -> parse(v)
  #     %Exic.Structs.ModuleAttributeCall{} = v -> v.name
  #     %BinaryOperation{} = v -> v
  #     # binary_operator_child
  #     _ -> raise "Binary Operator Child could not be handled."
  #   end
  # end

  # def parse(value) when is_number(value), do: value
end
