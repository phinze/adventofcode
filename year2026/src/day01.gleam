import aoc

import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/pair
import gleam/string

pub fn main() -> Nil {
  aoc.run(1, part1, part2)
}

pub fn part1(input: String) -> Int {
  parse(input)
  |> freq
  |> dict.to_list
  |> list.sort(fn(a, b) { int.compare(b.1, a.1) })
  |> list.take(3)
  |> list.map(pair.first)
  |> int.product
}

pub fn part2(input: String) -> Int {
  parse(input)
  |> freq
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
  |> list.map(must_int)
}

fn freq(l: List(Int)) -> Dict(Int, Int) {
  list.fold(l, dict.new(), fn(c, x) { dict.upsert(c, x, inc) })
}

fn inc(x: Option(Int)) -> Int {
  case x {
    Some(i) -> i + 1
    None -> 1
  }
}

fn must_int(s: String) -> Int {
  let assert Ok(n) = int.parse(s)
  n
}
