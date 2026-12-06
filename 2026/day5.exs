defmodule Day5 do
  def parse(input) do
    input
    |> String.trim()
    |> String.split(" ")
  end

  def repr_buttons(btns) do
    if length(btns) == 0 do
      "(no buttons pushed)"
    else
      Enum.join(btns)
    end
  end

  def oct(n), do: String.to_integer(Integer.to_string(n, 8))
  def bksp(n), do: Integer.floor_div(n, 10)
  def append(n, v), do: n * 10 + v
  def mul(n, v), do: n * v
  def divide(n, v), do: Integer.floor_div(n, v)
  def replace(n, [a, b]) do
    Integer.digits(n)
    |> Enum.map(fn x -> if x == a, do: b, else: x end)
    |> Integer.undigits()
  end

  def process(val, ""), do: val
  def process(val, nil), do: val
  def process(val, button) do
    valid = String.first(button) == "[" and String.last(button) == "]"
    inner = String.slice(button,1,String.length(button)-2)
    is_mult? = Regex.match?(~r/^\*\d$/, inner)
    is_div? = Regex.match?(~r/^\/\d$/, inner)
    is_repl? = Regex.match?(~r/^\d->\d$/, inner)
    is_app? = Regex.match?(~r/^\d$/, inner)
    new_val = 
    cond do
      not valid -> :invalid
      inner == "oct" -> oct(val)
      inner == "bksp" -> bksp(val)
      is_mult? -> mul(val, String.to_integer(String.slice(inner, 1, 1)))
      is_div? -> divide(val, String.to_integer(String.slice(inner, 1, 1)))
      is_repl? -> replace(val, Regex.scan(~r/\d/, inner) |> List.flatten() |> Enum.map(&String.to_integer/1))
      is_app? -> append(val, String.to_integer(inner))
      true -> :invalid
    end
    cond do
      new_val == :invalid -> :invalid
      new_val >= 10000 -> val
      true -> new_val
    end
  end

  def try_all_the_buttons(_, _, 0), do: %{}
  def try_all_the_buttons(start_states, buttons, n) do
    start_states
    |> Enum.map(fn {start_val, btns} ->
      new_vals = Enum.map(buttons, fn btn -> process(start_val, btn) end)
      Enum.reduce(Enum.zip([buttons, new_vals]), %{}, fn {btn, val}, acc ->
        if Map.has_key?(acc,val), do: acc, else: Map.put(acc, val, btn)
      end)
      |> Enum.map(fn {k, v} -> {k, btns ++ [v]} end)
    end)
    |> List.flatten()
    |> Enum.reduce(start_states, fn {val, btns}, state ->
      if Map.has_key?(state, val), do: state, else: Map.put(state, val, btns)
    end)
    |> then(fn new_states -> Map.merge(try_all_the_buttons(new_states, buttons, n-1), new_states) end)
  end

  def try_all_the_buttons_forever(start_states, buttons) do
    new_states = try_all_the_buttons(start_states, buttons, 1)
    old_keys = Map.keys(start_states) |> MapSet.new()
    new_keys = Map.keys(new_states) |> MapSet.new()
    if old_keys == new_keys do
      start_states
    else
      try_all_the_buttons_forever(new_states, buttons)
    end
  end

  def part1_solve(buttons) do
    all_states = try_all_the_buttons(%{0 => []}, buttons, 3)

    {all_states, Enum.reduce(all_states, 0, fn {val, _}, acc -> acc + val end)}
  end

  def part1_print({all_states, sum}) do
    all_states
    |> Enum.sort()
    |> Enum.map(fn {val, btns} -> IO.puts("#{val}: #{repr_buttons(btns)}") end)
    IO.puts("The sum of all the numbers is #{sum}")
  end

  def part2_solve(buttons) do
    all_states = try_all_the_buttons_forever(%{0 => []}, buttons)

    {all_states, Enum.reduce(all_states, 0, fn {val, _}, acc -> acc + val end)}
  end

  def part2_print({all_states, sum}) do
    all_states
    |> Enum.sort()
    |> Enum.map(fn {val, btns} -> IO.puts("#{val}: #{repr_buttons(btns)}") end)
    IO.puts("The sum of all the numbers is #{sum}")
  end
end

{us, res} = :timer.tc(fn -> "inputs/day5.input" |> File.read!() |> Day5.parse() |> Day5.part1_solve() end)
Day5.part1_print(res)
IO.puts("Time: #{us/1000}ms")

{us, res} = :timer.tc(fn -> "inputs/day5.input" |> File.read!() |> Day5.parse() |> Day5.part2_solve() end)
Day5.part2_print(res)
IO.puts("Time: #{us/1000}ms")
