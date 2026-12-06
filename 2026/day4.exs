defmodule Day4 do
  def parse(input) do
    input
    |> String.split("\n", trim: true)
    |> Enum.map(&String.trim/1)
    #|> Enum.map(&String.graphemes/1)
  end  

  def find_longest_seq_occurance(str, ch) do
    str_l = String.length(str)
    if not String.contains?(str,ch) do
      {0, 0}
    else
      Enum.reduce(0..str_l, {0, 0}, fn n, {start, len} ->
        if String.at(str, n) != ch do
          {start, len}
        else
          new_len = Enum.reduce_while((n+1)..str_l, 1, fn n2, acc ->
            if String.at(str,n2) == ch, do: {:cont, acc + 1}, else: {:halt, acc}
          end)
          if new_len > len, do: {n, new_len}, else: {start, len}
        end
      end)
    end
  end

  def cycle_char(str,char) do
    if not (String.first(str) == char) do
      str
    else
      cycle_char(String.slice(str,1,String.length(str)) <> char, char)
    end
  end

  def optimize_wildcards(barcode) do
    barcode = if Enum.all?(String.graphemes(barcode), &(&1 == "?")), do: "?", else: barcode
    if String.length(barcode) == 1 or not String.contains?(barcode , "?") do
      barcode
    else
      barcode = 
      barcode
      #|> IO.inspect()
      |> cycle_char("?")
      #|> IO.inspect()
      {start, len} = find_longest_seq_occurance(barcode, "?")
      String.replace(barcode,String.slice(barcode,start,len),"", global: false)
    end
  end

  def is_repeating_sequence?(str, seq) do
    str_l = String.length(str)
    seq_l = String.length(seq)
    if str_l == 0 do
      true
    else
      if str_l < seq_l do
        String.slice(seq, 0, str_l) == str
      else
        if String.slice(str, 0, seq_l) == seq do
          is_repeating_sequence?(String.slice(str, seq_l, str_l), seq)
        else
          false
        end
      end
    end
  end

  defp expand_wildcard("?"), do: ["?"]
  defp expand_wildcard(str) do
    str
    |> String.graphemes()
    |> Enum.uniq()
    |> Enum.filter(fn x -> x != "?" end)
    |> Enum.map(fn col -> String.replace(str, "?", col, global: false) end)
  end

  def expand_wildcards(strs) do
    strs
    |> Enum.map(fn s -> 
      s = if Enum.all?(String.graphemes(s), fn x -> x == "?" end), do: "?", else: s  
      if String.length(s) > 1 and String.contains?(s, "?") do
        expanded = expand_wildcard(s)
        #IO.puts("#{s} -> #{Enum.join(expanded,", ")}")
        expand_wildcards(expanded)
      else
        [s]
      end
    end)
    |> Enum.reduce([], fn sl, l -> l ++ sl end)
  end

  def find_shortest_repeat(barcode) do
    Enum.reduce_while(1..String.length(barcode), "", fn n, _ ->
      seq = String.slice(barcode, 0, n)
      if is_repeating_sequence?(barcode, seq), do: {:halt, seq}, else: {:cont, seq}
    end)
  end

  def optimize_result(str) do
    if Enum.all?(String.graphemes(str), fn x -> x == "?" end) do
      "?"
    else
      String.trim_trailing(str, "?")
    end
  end

  def find_best_shortest_repeat(barcodes) do
    barcodes
    |> Enum.map(&find_shortest_repeat/1)
    #|> IO.inspect()
    |> Enum.min(fn a, b -> String.length(a) < String.length(b) end)
    #|> IO.inspect()
  end

  def match_with_wildcards([], []), do: []
  def match_with_wildcards([], l2), do: l2
  def match_with_wildcards(_l1, []), do: :no_match
  def match_with_wildcards(l1, l2) do
    [h1 | r1] = l1
    [h2 | r2] = l2
    {h2, match_rest} =
    cond do
      h1 == "?" -> {h2, match_with_wildcards(r1, r2)}
      h1 == h2 -> {h2, match_with_wildcards(r1, r2)}
      h2 == "?" -> {h1, match_with_wildcards(r1, r2)}
      true -> {nil, :no_match}
    end
    if h2 == nil or match_rest == :no_match, do: :no_match, else: [h2 | match_rest]
  end

  def find_repeating_sequence_with_wildcards([], seq_chars), do: seq_chars
  def find_repeating_sequence_with_wildcards(barcode_chars, seq_chars) do
    l = length(seq_chars)
    #IO.puts("#{barcode_chars} -- #{seq_chars}")
    new_seq_chars = match_with_wildcards(Enum.take(barcode_chars, l), seq_chars)
    #IO.puts("#{new_seq_chars}")
    if new_seq_chars == :no_match do
      nil
    else
      find_repeating_sequence_with_wildcards(Enum.drop(barcode_chars, l), new_seq_chars)
    end
  end

  def find_shortest_repeat2(barcode) do
    {_wc_seq, resolved_seq} = 
    Enum.reduce_while(1..String.length(barcode), nil, fn n, _ ->
      seq = String.slice(barcode, 0, n)
      barcode_chars = String.graphemes(barcode)
      seq_chars = String.graphemes(seq)
      seq2 = find_repeating_sequence_with_wildcards(barcode_chars, seq_chars)
      if seq2 == nil, do: {:cont, nil}, else: {:halt, {seq,Enum.join(seq2)}}
    end)
    #IO.puts("#{wc_seq} -- #{resolved_seq}")
    resolved_seq
  end

  def part1_solve(barcodes) do
    #optimized_barcodes = Enum.map(barcodes, &optimize_wildcards/1)
    #expanded_barcodes = Enum.map(optimized_barcodes, fn x -> expand_wildcards([x]) end)
    expanded_barcodes = 
    barcodes
    |> Enum.map(fn bc -> String.trim_trailing(bc, "?") end)
    |> Enum.map(fn bc -> expand_wildcards([bc]) end)
    expanded_barcodes
    #|> IO.inspect()
    |> Enum.map(&find_best_shortest_repeat/1)
    #|> IO.inspect()
    #shortest_repeats = Enum.map(optimized_barcodes, &find_shortest_repeat/1)
    #optimized_repeats = Enum.map(shortest_repeats, &optimize_result/1)
    #IO.inspect(Enum.zip([barcodes, optimized_barcodes, shortest_repeats, optimized_repeats]))
    #optimized_repeats
    |> Enum.map(fn o -> {o, String.length(o)} end)
    #|> IO.inspect()
    |> then(&({&1, Enum.reduce(&1, 0, fn {_, l}, acc -> acc + l end)}))
    #|> IO.inspect()
  end

  def part1_solve2(barcodes) do
    shortest_seqs = Enum.map(barcodes, &find_shortest_repeat2/1)
    counts = Enum.map(shortest_seqs, &String.length/1)
    {Enum.zip([barcodes, shortest_seqs, counts]), Enum.sum(counts)}
  end

  def part1_print({instructions, total}) do
    IO.inspect(instructions)
    IO.puts("The total number of required instructions is #{total}")
  end

  def part2_solve(barcodes) do
    seq = 
    barcodes
    |> Enum.join()
    |> find_shortest_repeat2()
    {seq, String.length(seq)}
  end
end

{us, res} = :timer.tc(fn -> "inputs/day4.input" |> File.read!() |> Day4.parse() |> Day4.part1_solve2() end)
Day4.part1_print(res)
IO.puts("Time: #{us/1000}ms")

{us, res} = :timer.tc(fn -> "inputs/day4.input" |> File.read!() |> Day4.parse() |> Day4.part2_solve() end)
Day4.part1_print(res)
IO.puts("Time: #{us/1000}ms")
