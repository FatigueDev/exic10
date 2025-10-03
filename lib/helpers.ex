defmodule Exic.Helpers do
  @doc """
  When called, the program will wait for one tick.
  """
  def yield do
  end

  @doc """
  Call at the tail of a nested function to step out of a layer of stored return addresses.

      def main() do
        # Calling a function with `:link` will parse to `jal (function_name)`
        my_function(:link)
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

  The above bock will evaluate to:

      move r15 0
      main:
      jal my_function
      j main
      my_function:
      move r0 ra
      add r15 r15 1
      jal do_something
      j r0
      do_something:
      j ra

  """
  def return do
  end
end
