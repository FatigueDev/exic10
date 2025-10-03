defmodule Exic.Register do
  @moduledoc """
  A module that stores key-value pairs in the process dictionary.
  Keys are from r0 to r16, values are atoms.
  """

  @max_registers 15
  @valid_keys Enum.map(0..@max_registers, &:"r#{&1}")

  @doc """
  Starts the process with an initial state.
  """
  def start do
    # Initialize all registers to nil
    Enum.each(@valid_keys, fn key ->
      Process.put(key, nil)
    end)

    :ok
  end

  def push_dynamic_register() do
    current_state = get_all()

    case next_dynamic_register(current_state) do
      {:ok, target_key} ->
        if Map.has_key?(current_state, target_key) do
          raise "Register #{target_key} already contains a value: #{current_state[target_key]}"
        else
          Process.put(target_key, target_key)
          {:ok, target_key}
        end

      :full ->
        raise "All registers from r0 to r15 are full"
    end
  end

  def pop_dynamic_register() do
    current_state = get_all()

    last_dynamic_register =
      Enum.filter(current_state, fn {k, v} ->
        k == v
      end)
      |> Enum.map(fn {key, _value} -> key end)
      |> List.last()

    if last_dynamic_register != nil do
      replace(last_dynamic_register, nil)
      {:ok, last_dynamic_register}
    else
      {:ok, :r0}
    end
  end

  def peek_dynamic_register() do
    current_state = get_all()

    last_dynamic_register =
      Enum.filter(current_state, fn {k, v} ->
        k == v
      end)
      |> Enum.map(fn {key, _value} -> key end)
      |> List.last()

    if last_dynamic_register != nil do
      {:ok, last_dynamic_register}
    else
      {:ok, :r0}
    end
  end

  @doc """
  Pushes a value starting from r15 and decrements for subsequent values.
  Raises if the target register already has a value.
  """
  def push_static_register(value) when is_atom(value) do
    current_state = get_all()

    existing_value =
      Enum.filter(current_state, fn {_reg_key, reg_value} ->
        reg_value == value
      end)
      |> List.first()

    if existing_value do
      dbg(existing_value)
      {:ok, elem(existing_value, 0)}
    else
      add_static_register(current_state, value)
    end
  end

  defp add_static_register(current_state, value) do
    case next_static_register(current_state) do
      {:ok, target_key} ->
        if Map.has_key?(current_state, target_key) do
          raise "Register #{target_key} already contains a value: #{current_state[target_key]}"
        else
          Process.put(target_key, value)
          {:ok, target_key}
        end

      :full ->
        raise "All registers from r0 to r15 are full"
    end
  end

  @doc """
  Returns all current key-value pairs as a map.
  """
  def get_all do
    Enum.reduce(@valid_keys, %{}, fn key, acc ->
      case Process.get(key) do
        nil -> acc
        value -> Map.put(acc, key, value)
      end
    end)
  end

  @doc """
  Clears all registers.
  """
  def clear do
    Enum.each(@valid_keys, fn key ->
      Process.put(key, nil)
    end)

    :ok
  end

  @doc """
  Gets the value for a specific register.
  """
  def get(register) when register in @valid_keys do
    Process.get(register)
  end

  @doc """
  Replace the value for a specific register.
  """
  def replace(register, value) when register in @valid_keys and is_atom(value) do
    Process.put(register, value)
  end

  defp next_dynamic_register(current_state), do: next_dynamic_register(current_state, 0)

  def next_dynamic_register(current_state, index) when index <= 15 do
    key = :"r#{index}"

    if Map.has_key?(current_state, key) do
      next_dynamic_register(current_state, index + 1)
    else
      {:ok, key}
    end
  end

  def next_dynamic_register(_current_state, _index) do
    :full
  end

  defp next_static_register(current_state),
    do: next_static_register(current_state, @max_registers)

  defp next_static_register(current_state, index) when index >= 0 do
    key = :"r#{index}"

    if Map.has_key?(current_state, key) do
      next_static_register(current_state, index - 1)
    else
      {:ok, key}
    end
  end

  defp next_static_register(_current_state, _index) do
    :full
  end
end
