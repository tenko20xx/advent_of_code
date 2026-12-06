defmodule Day3 do
  def plural(sing, plur, n), do: (if n == 1, do: sing, else: plur)

  def parse(input) do
    grid = 
    for {line, y} <- input |> String.split("\n", trim: true) |> Enum.with_index(),
        {char, x} <- line |> String.graphemes() |> Enum.with_index(),
        into: %{},
        do: {{x, y}, char}
    {w, h} = find_bounds(grid)
    {grid, w, h}
  end

  def find_bounds(grid) do
    Enum.reduce(grid, {0, 0}, fn {{x, y}, _}, {w, h} -> 
      w = if x > w, do: x, else: w
      h = if y > h, do: y, else: h
      {w, h}
    end)
  end

  def get_squares_pos({x, y}, offset), do: [{x, y},{x + offset, y},{x, y + offset},{x + offset, y + offset}]

  def get_squares_pos2({x, y}, {ox, oy}) do
    {x1, y1} = {x, y}
    {x2, y2} = {x1 + ox, y1 + oy}
    {x3, y3} = {x2 - oy, y2 + ox}
    {x4, y4} = {x3 - ox, y3 - oy}
    [{x1, y1}, {x2, y2}, {x3, y3}, {x4, y4}]
  end

  def permute_offsets(o) do
    Enum.map(0..(o-1), fn n -> {o-n, n} end)
  end

  def is_square?(grid, {x, y}, offset) do
    Enum.reduce_while(get_squares_pos({x, y}, offset), true, fn pos, _acc -> if Map.get(grid, pos) == "#", do: {:cont, true}, else: {:halt, false} end)
  end

  def is_square2?(grid, {x, y}, {ox, oy}) do
    Enum.reduce_while(get_squares_pos2({x, y}, {ox, oy}), true, fn pos, _acc -> if Map.get(grid, pos) == "#", do: {:cont, true}, else: {:halt, false} end)
  end

  def count_squares(_grid, {_pos, "."}), do: 0
  def count_squares({_grid, w, h}, {{x, y}, "#"}) when x >= w or y >= h, do: 0
  def count_squares({grid, w, h}, {{x,y}, "#"}) do
    #IO.inspect({x, y})
    Enum.reduce(1..Enum.min([(w-x),(h-x)]), 0, fn n, acc -> 
      #IO.inspect({{x, y}, n})
      if is_square?(grid, {x, y}, n), do: acc + 1, else: acc
    end)
  end

  def count_squares2(_grid, {_pos, "."}), do: 0
  def count_squares2({_grid, w, h}, {{x, y}, "#"}) when x >= w or y >= h, do: 0
  def count_squares2({grid, w, _h}, {{x,y}, "#"}) do
    #IO.inspect({x, y})
    Enum.reduce(1..w, 0, fn n, acc -> 
      #IO.inspect({{x, y}, n})
      permute_offsets(n)
      #|> IO.inspect()
      |> Enum.reduce(acc, fn {ox, oy}, acc -> 
        if is_square2?(grid, {x, y}, {ox, oy}), do: acc + 1, else: acc
      end)
    end)
  end

  def part1_solve({grid, w, h}) do
    Enum.reduce(grid, 0, fn el, squares -> squares + count_squares({grid, w, h}, el) end)
  end

  def part1_print(squares) do
    IO.puts("This map contains #{squares} #{plural("square","squares",squares)}")
  end
  def part1_print(input, squares) do
    IO.puts(input)
    IO.puts("^ This map contains #{squares} #{plural("square","squares",squares)}")
  end

  def part2_solve({grid, w, h}) do
    Enum.reduce(grid, 0, fn el, squares -> squares + count_squares2({grid, w, h}, el) end)
  end

  def part2_print(squares) do 
    IO.puts("This map contains #{squares} #{plural("square","squares",squares)}")
  end
  def part2_print(input, squares) do
    IO.puts(input)
    IO.puts("^ This map contains #{squares} #{plural("square","squares",squares)}")
  end
end

IO.puts("=== Part 1 ===")
Enum.reduce(1..10, 1, fn n, _ -> 
  input = "inputs/day3.test#{n}.input" |> File.read!()
  squares = Day3.parse(input) |> Day3.part1_solve()
  Day3.part1_print(input, squares)
  IO.puts("******************************")
  0
end)

{us, res} = :timer.tc(fn -> "inputs/day3.input" |> File.read!() |> Day3.parse() |> Day3.part1_solve() end)
Day3.part1_print(res)
IO.puts("Time: #{us/1000}ms")
IO.puts("\n\n\n")

IO.puts("=== Part 2 ===")
Enum.reduce(11..18, 0, fn n, _ ->
  input = "inputs/day3.test#{n}.input" |> File.read!()
  squares = Day3.parse(input) |> Day3.part2_solve()
  Day3.part2_print(input, squares)
  IO.puts("****************************")
  0
end)

{us, res} = :timer.tc(fn -> "inputs/day3.input" |> File.read!() |> Day3.parse() |> Day3.part2_solve() end)
Day3.part2_print(res)
IO.puts("Time: #{us/1000}ms")

