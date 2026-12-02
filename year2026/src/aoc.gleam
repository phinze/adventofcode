//// The bit of harness that lives on the Gleam side: find a day's cached
//// input and print both answers. Fetching is the Go harness's job (see
//// `./aoc input`), so the cookie and User-Agent live in one place.

import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/string
import simplifile

const year = 2026

/// Path to a day's cached input, relative to this project (where `gleam`
/// runs). Matches the Go harness's `aoc.CachePath`.
pub fn input_path(day: Int) -> String {
  "../.aoc-input-cache/" <> int.to_string(year) <> "/" <> int.to_string(day)
}

/// Read a day's input. Panics with a hint if it hasn't been fetched yet.
pub fn input(day: Int) -> String {
  case simplifile.read(input_path(day)) {
    Ok(contents) -> contents
    Error(_) ->
      panic as {
        "no cached input for day "
        <> int.to_string(day)
        <> "; fetch it with: ./aoc input "
        <> int.to_string(day)
      }
  }
}

/// Run both parts against the real input and print the answers. Each
/// `dayNN.main` calls this. Answers can be any type; they're printed with
/// `string.inspect`.
pub fn run(day: Int, part1: fn(String) -> a, part2: fn(String) -> b) -> Nil {
  let input = input(day)
  io.println("day " <> int.to_string(day))
  io.println("  part 1: " <> string.inspect(part1(input)))
  io.println("  part 2: " <> string.inspect(part2(input)))
}

pub fn freq(l: List(a)) -> Dict(a, Int) {
  list.fold(l, dict.new(), fn(c, x) { dict.upsert(c, x, inc) })
}

pub fn inc(x: Option(Int)) -> Int {
  case x {
    Some(i) -> i + 1
    None -> 1
  }
}

pub fn dec(x: Option(Int)) -> Int {
  case x {
    Some(i) -> i - 1
    None -> 0
  }
}

pub fn must_int(s: String) -> Int {
  let assert Ok(n) = int.parse(s)
  n
}
