defmodule TestScript do

  import Exic.Helpers

  def main() do
    # Calling a function with `:link` will parse to `jal (function_name)`
    my_function(:link)

    case x do
      value > 5 ->
        new_function()
      value < 5 ->
        other_new_function()
      _ -> nil
    end

    main()
  end

  # The `:cache_return` atom in the parameters for the function stores `ra` into a dynamic register.
  def my_function(:cache_return) do
    x = x + 1
    # Calling a function with `:link` will parse to `jal (function_name)`
    do_something(:link)
    # The `return()` function will call `j r0`,
    # because r0 was assigned the return address when we entered the block.
    return()
  end

  # As you can see, we don't need to store another return address since this is the end of the call stack.
  def do_something() do
    # This will `j ra`, which will be where we left off in `my_function`.
    ra()
  end

end
