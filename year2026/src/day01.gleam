import aoc

import gleam/dict
import gleam/int
import gleam/list
import gleam/pair
import gleam/string

pub fn main() -> Nil {
  aoc.run(1, part1, part2)
}

pub fn part1(input: String) -> Int {
  parse(input)
  |> aoc.freq
  |> dict.to_list
  |> list.sort(fn(a, b) { int.compare(b.1, a.1) })
  |> list.take(3)
  |> list.map(pair.first)
  |> int.product
}

pub fn part2(input: String) -> Int {
  parse(input)
  |> aoc.freq
  |> dict.to_list
  |> list.sort(fn(a, b) { int.compare(a.1, b.1) })
  |> list.take(3)
  |> list.map(pair.first)
  |> int.product
}

fn parse(input: String) -> List(Int) {
  input
  |> string.trim
  |> string.split("\n")
  |> list.map(aoc.must_int)
}
