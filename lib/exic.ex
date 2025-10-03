defmodule Exic do
  def run do
    # Enum.map(parse_file("./scripts/script.exs"), fn value ->
    #   result_string =
    #     if value.type == :assignment && value.prepend.type == :binary_operation do
    #       dbg("Has binary op!")
    #       "add r0 #{value.prepend.left} #{value.prepend.right}\n"
    #     else
    #       ""
    #     end

    #   result_string <> "move r15 #{value.left} r0\n"
    # end)
    # |> dbg
    Exic.Register.start()

    parsed_file =
      parse_raw_exs("./scripts/script.exs")

    # parsed_file =
    #   Enum.reduce(parsed_file, "", fn line, acc ->
    #     # dbg(line)
    #     line_to_string(line, acc)
    #   end)
    #   |> dbg

    File.write!("./output/script.ic10", parsed_file)
  end

  defp parse_raw_exs(file_path) do
    file = File.read!(file_path)
    {:ok, quoted} = Code.string_to_quoted(file)

    Exic.Lexer.parse(quoted)
    |> Exic.Parser.parse()
  end

  defp ast_to_string(parsed_ast) when is_list(parsed_ast) do
    Enum.reduce(parsed_ast, "", fn el, acc ->
      acc <> ast_to_string(el)
    end)
  end

  defp ast_to_string(parsed_ast) do
    ast_struct_to_string(parsed_ast)
  end

  defp ast_struct_to_string(%Exic.Structs.Module{} = module) do
    body_string = ast_reduce(module.body)

    "# #{module.name}\n#{body_string}"
  end

  defp ast_reduce([head | tail], "" \\ "") do
    ast_reduce(tail, ast_struct_to_string(head))
  end

  defp ast_reduce([head | tail] = current_el, acc) do
    acc = "#{acc}\n#{ast_struct_to_string(head)}"
    ast_reduce(tail, acc)
  end

  defp ast_reduce([head], acc) do
    "#{acc}#{ast_struct_to_string(head)}"
  end

  defp ast_reduce([], acc), do: acc

  # defp ast_reduce(fallthrough, acc), do: acc <> ast_struct_to_string(fallthrough)

  # defp ast_struct_to_string(
  #        %Exic.Structs.ModuleAttribute{value: nil} = module_attribute
  #      ) do
  #   "#{module_attribute.name}"
  # end

  defp ast_struct_to_string(%Exic.Structs.ModuleAttribute{value: nil} = module_attribute) do
    "#{module_attribute.name}"
  end

  defp ast_struct_to_string(%Exic.Structs.ModuleAttribute{} = module_attribute) do
    real_value = ast_struct_to_string(module_attribute.value)

    "define #{module_attribute.name} #{real_value}"
  end

  defp ast_struct_to_string(%Exic.Structs.Literal{} = literal) do
    "#{literal.value}"
  end

  defp ast_struct_to_string(%Exic.Structs.Function{} = function) do
    "#{function.name}:\n#{ast_reduce(function.body)}"
  end

  defp ast_struct_to_string(%Exic.Structs.FunctionCall{} = function_call) do
    "j #{function_call.name}"
  end

  defp ast_struct_to_string(
         %Exic.Structs.Assignment{
           right: [
             %Exic.Structs.BinaryOperation{left: bin_left, right: bin_right} = right
           ]
         } = assignment
       )
       when not is_list(bin_left) and not is_list(bin_right) do
    dbg("Entered binary op thingo")
    dbg(assignment)

    instruction = Exic.Instruction.get_op_instruction(right.operator)

    "#{instruction} #{ast_struct_to_string(assignment.left)} #{ast_struct_to_string(bin_left)} #{ast_struct_to_string(bin_right)}"
  end

  defp ast_struct_to_string(%Exic.Structs.Assignment{left: left, right: right} = assignment)
       when is_list(right) do
    dbg(assignment)

    preamble = ast_reduce(right)

    "#{preamble}\nmove #{left.name} r0"
  end

  defp ast_struct_to_string(%Exic.Structs.Assignment{left: left, right: right} = assignment) do
    dbg(assignment)
    "move #{ast_struct_to_string(left)} #{ast_struct_to_string(right)}"
  end

  defp ast_struct_to_string(%Exic.Structs.Variable{} = variable) do
    "#{variable.name}"
  end

  defp ast_struct_to_string(
         %Exic.Structs.BinaryOperation{
           left: %Exic.Structs.ModuleAttribute{value: nil} = left
         } = operation
       ) do
    instruction = Exic.Instruction.get_op_instruction(operation.operator)
    "#{instruction} r0 #{ast_struct_to_string(left)} #{ast_struct_to_string(operation.right)}"
  end

  defp ast_struct_to_string(
         %Exic.Structs.BinaryOperation{
           right: %Exic.Structs.ModuleAttribute{value: nil} = right
         } = operation
       ) do
    instruction = Exic.Instruction.get_op_instruction(operation.operator)
    "#{instruction} r0 #{ast_struct_to_string(operation.left)} #{ast_struct_to_string(right)}"
  end

  defp ast_struct_to_string(
         %Exic.Structs.BinaryOperation{
           left: %Exic.Structs.ModuleAttribute{value: nil} = left,
           right: %Exic.Structs.ModuleAttribute{value: nil} = right
         } = operation
       ) do
    instruction = Exic.Instruction.get_op_instruction(operation.operator)
    "#{instruction} r0 #{ast_struct_to_string(left)} #{ast_struct_to_string(right)}"
  end

  defp ast_struct_to_string(%Exic.Structs.BinaryOperation{right: right} = operation)
       when is_list(right) do
    preamble = ast_reduce(right)
    instruction = Exic.Instruction.get_op_instruction(operation.operator)

    "#{preamble}\n#{instruction} r0 #{ast_struct_to_string(operation.left)} r1"
  end

  defp ast_struct_to_string(%Exic.Structs.BinaryOperation{} = operation) do
    instruction = Exic.Instruction.get_op_instruction(operation.operator)

    "#{instruction} r0 #{ast_struct_to_string(operation.left)} #{ast_struct_to_string(operation.right)}"
  end

  # defp ast_struct_to_string(nil), do: "0"

  # defp line_to_string(%{type: :assignment} = line, acc) do
  #   assignment_to_string(line, acc)
  # end

  # defp assignment_to_string(%{prepend: [prepend]} = line, acc) do
  #   acc <> assignment_to_string(prepend, acc)
  #   acc <> "move #{line.left} #{line.right}\n"
  # end

  # defp assignment_to_string(%{prepend: []} = line, acc) do
  #   acc <> "move #{line.left} #{line.right}\n"
  # end

  # defp binary_operator_to_string() do
  # end

  # defp line_to_string(
  #        %{type: :assignment, left: left, right: right, prepend: [prepend_head | prepend_tail]},
  #        acc
  #      ) do
  #   acc = line_to_string(prepend_head, "") <> acc
  #   line_to_string(prepend_tail, acc)
  # end

  # defp line_to_string(%{type: :assignment, left: left, right: right, prepend: prepend}, acc) do
  #   acc = line_to_string(prepend, "") <> acc
  #   acc <> "move #{left} #{right}\n"
  # end

  # defp line_to_string(%{type: :assignment, left: left, right: right, prepend: nil}, acc) do
  #   acc <> "move #{left} #{right}\n"
  # end

  # defp line_to_string(
  #        %{
  #          type: :binary_operation,
  #          left: left,
  #          right: right,
  #          operator: :+,
  #          prepend: [prepend_head | prepend_tail]
  #        } =
  #          line,
  #        acc
  #      ) do
  #   acc = line_to_string(prepend_head, "") <> acc
  #   acc <> "add r0 #{left} #{right}\n"
  #   line_to_string(prepend_tail, acc)
  # end

  # defp line_to_string(
  #        %{type: :binary_operation, left: left, right: right, operator: :+, prepend: prepend} =
  #          line,
  #        acc
  #      ) do
  #   acc = line_to_string(prepend, acc) <> acc
  #   acc <> "add r0 #{left} #{right}\n"
  # end

  # defp line_to_string(
  #        %{type: type, left: left, right: right, operator: op, prepend: prepend} = line,
  #        acc
  #      ) do
  #   dbg(prepend)
  #   acc
  # end

  # defp line_to_string(line, acc), do: acc

  # def parse_assignments(ast_string) do
  #   {:ok, ast} = Code.string_to_quoted(ast_string)
  #   find_assignments(ast)
  # end

  # defp find_assignments({:__block__, _, expressions}) when is_list(expressions) do
  #   Enum.flat_map(expressions, &find_assignments/1)
  # end

  # defp find_assignments({:=, _, [left, right]}) do
  #   all_operations = extract_operations_in_order(right)

  #   [
  #     %{
  #       type: :assignment,
  #       left: format_ast(left),
  #       right: format_ast(right),
  #       prepend: if(all_operations != [], do: %{operations: all_operations}, else: nil)
  #     }
  #   ]
  # end

  # defp find_assignments(_other), do: []

  # defp extract_operations_in_order(expr) do
  #   case expr do
  #     {op, _meta, [left, right]} = full_expr when op in [:+, :-, :*, :/, :&&, :||, :==, :!=, :<, :>, :<=, :>=] ->
  #       left_ops = extract_operations_in_order(left)
  #       right_ops = extract_operations_in_order(right)

  #       current_op = %{
  #         type: :binary_operation,
  #         operator: op,
  #         expression: format_ast(full_expr),
  #         left: format_ast(left),
  #         right: format_ast(right),
  #         prepend: %{
  #           left_operations: left_ops,
  #           right_operations: right_ops
  #         }
  #       }

  #       left_ops ++ right_ops ++ [current_op]

  #     {op, _meta, [arg]} = full_expr when op in [:!, :-, :+] ->
  #       arg_ops = extract_operations_in_order(arg)

  #       current_op = %{
  #         type: :unary_operation,
  #         operator: op,
  #         expression: format_ast(full_expr),
  #         operand: format_ast(arg),
  #         prepend: %{
  #           operand_operations: arg_ops
  #         }
  #       }

  #       arg_ops ++ [current_op]

  #     _ ->
  #       []
  #   end
  # end

  # defp format_ast(ast) do
  #   Macro.to_string(ast)
  # end
end
