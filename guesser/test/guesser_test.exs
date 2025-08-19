defmodule GuesserTest do
  use ExUnit.Case
  import Guesser

  test "hint logic" do
    assert hint(3, 5) == :higher
    assert hint(7, 5) == :lower
    assert hint(5, 5) == :equal
  end
end
