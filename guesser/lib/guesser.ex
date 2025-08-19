defmodule Guesser do
  @spec play() :: :ok
  def play do
    IO.puts("I'm thinking of a number 1..100. Guess!")
    target = :rand.uniform(100)
    loop(target, 1)
  end

  def hint(guess, target) when guess < target, do: :higher
  def hint(guess, target) when guess > target, do: :lower
  def hint(guess, target) when guess == target, do: :equal

  defp loop(target, tries) do
    case IO.gets("> ") do
      :eof -> IO.puts("Bye!")
      input ->
        case Integer.parse(String.trim(input)) do
          {n, _} ->
            case hint(n, target) do
              :higher -> IO.puts("higher"); loop(target, tries + 1)
              :lower  -> IO.puts("lower");  loop(target, tries + 1)
              :equal  -> IO.puts("correct in #{tries} tries!")
            end
          _ ->
            IO.puts("please enter a number"); loop(target, tries)
        end
    end
  end
end
