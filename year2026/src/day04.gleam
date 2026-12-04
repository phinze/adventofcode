import aoc
import gleam/dict
import gleam/list
import gleam/result
import gleam/string

pub fn main() -> Nil {
  aoc.run(4, part1, part2)
}

pub fn part1(input: String) -> Int {
  input |> parse |> solve1
}

pub fn part2(input: String) -> Int {
  input |> parse2 |> solve2
}

// Swap this alias for a real type once you know the input's shape.
type Puzzle =
  List(Barcode)

type Barcode {
  Barcode(data: List(Color), len: Int)
}

type Color {
  Red
  Orange
  Yellow
  Green
  Blue
  Violet
  Unknown
}

fn to_color(s) -> Color {
  case s {
    "r" -> Red
    "o" -> Orange
    "y" -> Yellow
    "g" -> Green
    "b" -> Blue
    "v" -> Violet
    "?" -> Unknown
    _ -> panic as { "bad color: " <> s }
  }
}

fn parse(input: String) -> Puzzle {
  input
  |> string.trim
  |> string.split("\n")
  |> list.map(fn(line) { string.to_graphemes(line) |> list.map(to_color) })
  |> list.map(fn(colors) { Barcode(data: colors, len: list.length(colors)) })
}

fn parse2(input: String) -> Puzzle {
  input
  |> string.trim
  |> string.split("\n")
  |> string.join("")
  |> string.to_graphemes
  |> list.map(to_color)
  |> fn(colors) { Barcode(data: colors, len: list.length(colors)) }
  |> list.wrap
}

fn solve1(puzzle: Puzzle) -> Int {
  list.fold(puzzle, 0, fn(acc, b) { acc + min_instructions(b) })
}

fn min_instructions(b: Barcode) -> Int {
  find_period(b, 1)
}

fn find_period(b: Barcode, cur: Int) -> Int {
  assert cur <= b.len

  case has_period(b, cur) {
    True -> cur
    False -> find_period(b, cur + 1)
  }
}

fn has_period(b: Barcode, p: Int) -> Bool {
  b.data
  |> list.index_map(fn(a, i) { #(a, i) })
  |> list.try_fold(dict.new(), fn(seen, color_with_index) {
    let #(col, i) = color_with_index
    let pi = i % p
    case col, dict.get(seen, pi) {
      // checking ? always passes, doesn't get recorded
      Unknown, _ -> Ok(seen)
      // first time seeing color at this period index
      _, Error(_) -> Ok(dict.insert(seen, pi, col))
      // seen this color before but it's the same, so ok
      _, Ok(seen_col) if seen_col == col -> Ok(seen)
      // conflict, saw diff color before
      _, Ok(_) -> Error(Nil)
    }
  })
  |> result.is_ok
}

fn solve2(puzzle: Puzzle) -> Int {
  solve1(puzzle)
}
