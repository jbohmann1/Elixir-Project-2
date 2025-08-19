defmodule TodoCLI.CLI do
  @moduledoc """
  Usage:
    todo add "buy milk"
    todo list
    todo done 2
    todo remove 2
  """

  def main(argv), do: dispatch(argv)

  defp dispatch(["add" | text]), do: add(Enum.join(text, " "))
  defp dispatch(["list"]),        do: list()
  defp dispatch(["done", idx]),   do: done(String.to_integer(idx))
  defp dispatch(["remove", idx]), do: remove(String.to_integer(idx))
  defp dispatch(_),               do: IO.puts(@moduledoc)


  # ---- File helpers (no module attribute) ----
  defp file_path, do: Path.join(File.cwd!(), "todo.json")

  defp load do
    case File.read(file_path()) do
      {:ok, ""} ->
        []

      {:ok, bin} ->
        trimmed = String.trim(bin)
        if trimmed == "" do
          []
        else
          Jason.decode!(trimmed)
        end

      {:error, :enoent} ->
        []

      {:error, reason} ->
        raise File.Error, reason: reason, action: "read file", path: file_path()
    end
  end

  defp save(list) do
    file = file_path()
    file |> Path.dirname() |> File.mkdir_p!()
    File.write!(file, Jason.encode!(list, pretty: true))
  end


  # ---- Commands ----
  defp add(""), do: IO.puts("Nothing to add.")
  defp add(text) do
    item = %{"id" => System.os_time(:millisecond), "text" => text, "done" => false}
    save([item | load()])
    IO.puts("Added: #{text}")
  end

  defp list do
    load()
    |> Enum.reverse()
    |> Enum.with_index(1)
    |> Enum.each(fn {t, i} ->
      mark = if t["done"], do: "[x]", else: "[ ]"
      IO.puts("#{i}. #{mark} #{t["text"]}")
    end)
  end

  defp done(i) when i > 0 do
    todos = load() |> Enum.reverse()
    {chosen, _} = List.pop_at(todos, i - 1)

    case chosen do
      nil -> IO.puts("No such item.")
      t ->
        updated = List.replace_at(todos, i - 1, Map.put(t, "done", true)) |> Enum.reverse()
        save(updated)
        IO.puts("Done: #{t["text"]}")
    end
  end

    defp remove(i) when i > 0 do
    todos = load() |> Enum.reverse()
    {chosen, remaining} = List.pop_at(todos, i - 1)

    case chosen do
      nil ->
        IO.puts("No such item.")
      t ->
        save(Enum.reverse(remaining))
        IO.puts("Removed: #{t["text"]}")
    end
  end
end
