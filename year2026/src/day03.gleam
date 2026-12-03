import aoc
import gleam/int
import gleam/list
import gleam/set.{type Set}
import gleam/string

pub fn main() -> Nil {
  aoc.run(3, part1, part2)
}

pub fn part1(input: String) -> Int {
  parse(input)
  |> solve1
}

pub fn part2(input: String) -> Int {
  parse(input)
  |> solve2
}

type Point =
  #(Int, Int)

type Vec =
  #(Int, Int)

type Map {
  Map(grid: Set(Point), width: Int, height: Int)
}

fn solve1(m: Map) -> Int {
  m.grid
  |> set.fold(0, fn(acc, pos) {
    let #(x, y) = pos
    acc + check_squares(m, x, y)
  })
}

fn solve2(m: Map) -> Int {
  let total =
    m.grid
    |> set.to_list
    |> list.combination_pairs
    // scan thru all edges
    |> list.fold(0, fn(acc, edge) {
      let #(p1, p2) = edge
      let delta = sub(p2, p1)
      // look for square on either 90deg side
      acc
      + list.count(
        [
          square_on_side(m, p1, p2, rot90(delta)),
          square_on_side(m, p1, p2, rotneg90(delta)),
        ],
        fn(found) { found },
      )
    })

  // since we hit all edge will find 4x total num squares
  total / 4
}

fn sub(p1: Point, p2: Point) -> Vec {
  let #(x1, y1) = p1
  let #(x2, y2) = p2

  #(x1 - x2, y1 - y2)
}

fn add(p: Point, v: Vec) -> Point {
  let #(x, y) = p
  let #(dx, dy) = v

  #(x + dx, y + dy)
}

fn rot90(v: Vec) -> Vec {
  let #(dx, dy) = v
  #(-dy, dx)
}

fn rotneg90(v: Vec) -> Vec {
  let #(dx, dy) = v
  #(dy, -dx)
}

fn square_on_side(m: Map, p1: Point, p2: Point, perp: Vec) -> Bool {
  tree_at_point(m, add(p1, perp)) && tree_at_point(m, add(p2, perp))
}

fn tree_at_point(m: Map, p: Point) -> Bool {
  set.contains(m.grid, p)
}

fn check_squares(m: Map, x: Int, y: Int) -> Int {
  // size 1, check (x, y+1), (x+1, y), (x+1, y+1), if all trees inc 1
  // ...
  // size s, check (x, y+s), (x+s, y), (x+s, y+s), if all trees inc 1
  int.range(1, m.width - x, 0, fn(square_count, s) {
    let ne = set.contains(m.grid, #(x + s, y))
    let sw = set.contains(m.grid, #(x, y + s))
    let se = set.contains(m.grid, #(x + s, y + s))
    case ne && sw && se {
      True -> {
        square_count + 1
      }
      False -> square_count
    }
  })
}

fn parse(input: String) -> Map {
  let lines =
    input
    |> string.trim
    |> string.split("\n")

  let assert [first, ..] = lines

  let height = list.length(lines)
  let width = string.length(first)

  lines
  |> list.index_map(fn(line, y) {
    line
    |> string.to_graphemes
    |> list.index_map(fn(spot, x) { #(#(x, y), spot == "#") })
  })
  |> list.flatten
  |> list.filter_map(fn(spot) {
    let #(pos, tree) = spot
    case tree {
      True -> Ok(pos)
      False -> Error(Nil)
    }
  })
  |> set.from_list
  |> Map(grid: _, width: width, height: height)
}
