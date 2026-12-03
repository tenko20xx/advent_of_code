defmodule Day2 do
  @waypoints %{
    0 => "r",
    1 => "o",
    2 => "y",
    3 => "g",
    4 => "b",
    5 => "v"
  }

  @waypoints_len map_size(@waypoints)

  def prepend_n(l, _v, 0), do: l
  def prepend_n(l, v, n), do: [v | prepend_n(l, v, n - 1)]

  def wp_dist(a,b) do
    {t1, _} = Enum.find(@waypoints, fn {_k, v} -> v == a end)
    {t2, _} = Enum.find(@waypoints, fn {_k, v} -> v == b end)
    d = t2 - t1
    if d <= 0, do: d + @waypoints_len, else: d
  end

  def build_next_string(_from, str, freqs) when map_size(freqs) == 0, do: str
  def build_next_string(from, str, freqs) do
    [furthest | _] = Enum.sort_by(freqs, fn {wp, _} -> wp_dist(from, wp) end, :desc)
    {f_wp, f_n} = furthest
    str = prepend_n(str, f_wp, f_n)
    freqs = Map.delete(freqs, f_wp)
    build_next_string(f_wp, str, freqs)
  end

  def parse(input) do
    input
    |> String.split("\n", trim: true)
    |> Enum.map(&String.trim/1)
    |> Enum.map(&String.graphemes/1)
  end

  def robo_dist(waypoints, prog) do
    l = length(Map.keys(waypoints))
    Enum.reduce(prog, 0, fn wp, start ->
      i = rem(start, l)
      {target_i, _val} = Enum.find(waypoints, fn {_k, v} -> v == wp end)
      start = if target_i <= i, do: start + l, else: start
      start + (target_i - i)
    end)
  end

  def optimize_prog(prog) do
    f = Enum.frequencies(prog)
    build_next_string("r", [], f)
    |> Enum.reverse()
  end

  def part1_solve(patterns) do
    patterns
    |> Enum.map( fn prog -> { prog, robo_dist(@waypoints,prog) } end )
  end

  def part1_print(results) do
    Enum.map(results, fn {prog, dist} ->
      IO.puts("A robot with program #{prog} would travel a total distance of #{dist}")
    end)
  end

  def part2_solve(patterns) do
    patterns
    |> Enum.map(fn prog -> {prog, optimize_prog(prog)} end)
    |> Enum.map( fn {prog, oprog} -> { prog, oprog, robo_dist(@waypoints,oprog) } end )
  end

  def part2_print(results) do
    Enum.map(results, fn {prog, oprog, dist} ->
      IO.puts("The program #{prog} could be rearranged into #{oprog}, a total distance of #{dist}")
    end)
  end
end

{us, res} = :timer.tc(fn -> "inputs/day2.input" |> File.read!() |> Day2.parse() |> Day2.part1_solve() end)
Day2.part1_print(res)
IO.puts("Time: #{us/1000}ms")

{us, res} = :timer.tc(fn -> "inputs/day2.input" |> File.read!() |> Day2.parse() |> Day2.part2_solve() end)
Day2.part2_print(res)
IO.puts("Time: #{us/1000}ms")
