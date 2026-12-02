defmodule Day1 do
  def parse(input) do
    input
    |> String.split("\n", trim: true)
    |> Enum.map(&String.trim/1)
    |> Enum.map(&String.to_integer/1)
  end

  def part1_solve(ids) do
    Enum.frequencies(ids)
    |> Enum.sort_by(fn {_, f} -> f end, :asc)
    |> Enum.reverse()
    |> Enum.take(3)
    |> then(fn l -> {Enum.product_by(l,fn {id, _} -> id end), l} end)
    #|> IO.inspect()
  end

  def part1_print({prod, [{id1, f1}, {id2, f2}, {id3, f3}]}, t) do
    IO.puts("The three IDs that appear most often are #{id1}(#{f1}), #{id2}(#{f2}) and #{id3}(#{f3}).")
    IO.puts("Their product is #{prod}")
    IO.puts("Time: #{t}ms")
  end

  def part2_solve(ids) do
    Enum.frequencies(ids)
    |> Enum.sort_by(fn {_, f} -> f end, :asc)
    |> Enum.take(3)
    |> then(fn l -> {Enum.product_by(l,fn {id, _} -> id end), l} end)
    #|> IO.inspect()
  end

  def part2_print({prod, [{id1, f1}, {id2, f2}, {id3, f3}]}, t) do
    IO.puts("The three IDs that appear most often are #{id1}(#{f1}), #{id2}(#{f2}) and #{id3}(#{f3}).")
    IO.puts("Their product is #{prod}")
    IO.puts("Time: #{t}ms")
  end
end

{us, res} = :timer.tc(fn -> "inputs/day1.input" |> File.read!() |> Day1.parse() |> Day1.part1_solve() end)
Day1.part1_print(res, us/1000)

{us, res} = :timer.tc(fn -> "inputs/day1.input" |> File.read!() |> Day1.parse() |> Day1.part2_solve() end)
Day1.part2_print(res, us/1000)
