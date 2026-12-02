import aoc
import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/string

type Waypoint {
  Red
  Orange
  Yellow
  Green
  Blue
  Violet
}

pub fn main() -> Nil {
  aoc.run(2, part1, part2)
}

pub fn part1(input: String) -> Int {
  parse(input)
  |> list.prepend(Red)
  |> list.window_by_2
  |> list.map(fn(p) { dist_to_next(p.0, p.1) })
  |> int.sum
}

pub fn part2(input: String) -> Int {
  parse(input)
  |> aoc.freq
  |> longest_path(Red, _, 0)
}

fn parse(input: String) -> List(Waypoint) {
  input
  |> string.trim
  |> string.to_graphemes
  |> list.map(to_waypoint)
}

fn longest_path(cur: Waypoint, rest: Dict(Waypoint, Int), total: Int) -> Int {
  case dict.is_empty(rest) {
    True -> total
    False -> {
      let assert Ok(next) =
        rest
        |> dict.keys
        |> list.max(fn(a, b) {
          int.compare(dist_to_next(cur, a), dist_to_next(cur, b))
        })
      let new_total = total + dist_to_next(cur, next)
      let new_rest =
        rest
        |> dict.upsert(next, aoc.dec)
        |> dict.filter(fn(_, v) { v > 0 })
      longest_path(next, new_rest, new_total)
    }
  }
}

fn to_waypoint(s) -> Waypoint {
  case s {
    "r" -> Red
    "o" -> Orange
    "y" -> Yellow
    "g" -> Green
    "b" -> Blue
    "v" -> Violet
    _ -> panic as { "bad waypoint: " <> s }
  }
}

fn position(w: Waypoint) -> Int {
  case w {
    Red -> 0
    Orange -> 1
    Yellow -> 2
    Green -> 3
    Blue -> 4
    Violet -> 5
  }
}

fn dist_to_next(cur: Waypoint, next: Waypoint) -> Int {
  let d = position(next) - position(cur)
  case d <= 0 {
    True -> d + 6
    False -> d
  }
}
