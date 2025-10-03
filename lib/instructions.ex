defmodule Exic.Instructions do
  @binary_operations [:+, :-, :*, :/]
  @binary_comparisons [:&&, :||, :==, :!=, :<, :>, :<=, :>=]
  @unary_operations [:!, :-, :+]
  @bitwise_operations [:&&&, :|||, :<<<, :>>>]

  defguard is_binary_operation(value) when value in @binary_operations
  defguard is_binary_comparison(value) when value in @binary_comparisons
  defguard is_unary_operation(value) when value in @unary_operations
  defguard is_bitwise_operation(value) when value in @bitwise_operations

  def get_binary_instruction(op) when is_binary_operation(op) do
    case op do
      :+ -> "add"
      :- -> "sub"
      :* -> "mul"
      :/ -> "div"
    end
  end

  def get_binary_instruction(op) when is_binary_comparison(op) do
    case op do
      :> -> "sgt"
      :< -> "slt"
      :>= -> "sge"
      :<= -> "sle"
      :== -> "seq"
      :!= -> "sne"
    end
  end

  def get_binary_instruction(op) when is_bitwise_operation(op) do
    case op do
      :&&& -> "and"
      :||| -> "or"
      :<<< -> "sll"
      :>>> -> "srl"
    end
  end
end
