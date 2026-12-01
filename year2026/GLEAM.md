# Gleam for AoC, from Go

A short field guide for doing Advent of Code in Gleam when your muscle memory
is Go. It covers the handful of ideas AoC puzzles actually lean on, then
points at where to look things up. It is not a tour of the language; the
[official tour](https://tour.gleam.run/) does that well and takes about an
hour. Do the tour first, then keep this open beside you.

Versions here: Gleam 1.19, gleam_stdlib 1.2, Erlang/OTP 28.

## The daily loop

```sh
./aoc new 3        # writes src/day03.gleam + test/day03_test.gleam, fetches input
# paste the example into the test, fill in the expected answer
./aoc test         # gleam test: red until you solve it
./aoc run 3        # both parts against your real input
```

Each `dayNN` module has its own `main`, so `./aoc run 3` is just
`gleam run -m day03`. There's no dispatch table to maintain.

Inputs come from the Go harness (`../cmd/aocinput`), which owns the session
cookie, the cache in `../.aoc-input-cache`, and the polite User-Agent. If a
fetch fails with "Puzzle inputs differ by user", the cookie in
`session.cookie` has expired. Grab a fresh `session` value from your browser's
dev tools.

## The big mental shifts

**No loops, no mutation.** There is no `for`, no `x += 1`, no `append`
that changes a slice in place. Every value is immutable. You transform
collections with `list.map`, `list.filter`, and friends, and you fold when you
need to carry state through a sequence. When none of those fit, you recurse.
On the Erlang target tail calls are optimized, so recursion is the loop.

```gleam
// Go: for _, x := range xs { total += x * 2 }
let total = list.fold(xs, 0, fn(acc, x) { acc + x * 2 })

// A hand-rolled loop: recurse with an accumulator.
fn count_down(n: Int, acc: List(Int)) -> List(Int) {
  case n {
    0 -> acc
    _ -> count_down(n - 1, [n, ..acc])
  }
}
```

"Updating" a record means making a new one with the spread syntax:
`State(..state, pos: new_pos)`.

**Pipes instead of nested calls.** `a |> f(b)` means `f(a, b)`. When the
value you're piping isn't the first argument, put `_` where it goes:
`"Bob" |> string.append("Hi, ", _)`. Most AoC parsing reads as one pipeline:

```gleam
input
|> string.trim
|> string.split("\n")
|> list.map(parse_line)
```

**No exceptions, no nil.** Fallible functions return `Result(value, error)`
instead of Go's `(value, err)`. Maybe-absent values are `Option(a)`
(`Some(x)` / `None`). Watch out: the stdlib often uses `Result(a, Nil)` where
you might expect Option. `int.parse` and `dict.get` both return a `Result`.

**Pattern matching is your `switch`, your destructuring, and half your
parser.** `case` matches on shape, and the compiler makes you handle every
case.

```gleam
case list {
  [] -> "empty"
  [only] -> "one: " <> only
  [first, second, ..rest] -> ...
}

// String prefixes match too, which makes for very nice line parsers.
case line {
  "move " <> rest -> parse_move(rest)
  "turn " <> dir -> parse_turn(dir)
  _ -> panic as { "bad line: " <> line }
}

// Guards for extra conditions.
case n {
  x if x < 0 -> Negative
  0 -> Zero
  _ -> Positive
}
```

## Handling Results without drowning

Three tools, from bluntest to most careful.

**`let assert` for input you trust.** AoC input is well formed, and crashing
loudly on surprise input is fine. This is the AoC equivalent of
`must.Get(...)`:

```gleam
let assert Ok(n) = int.parse(s)
let assert [left, right] = string.split(line, " | ")
```

**`result.try` / `result.map` / `result.unwrap`** for piping through
fallible steps when you want to keep the error.

**`use`** is the one bit of syntax that looks like magic. It flattens a
callback into the lines after it. These two are identical:

```gleam
result.try(int.parse(a), fn(x) {
  result.try(int.parse(b), fn(y) {
    Ok(x + y)
  })
})

use x <- result.try(int.parse(a))
use y <- result.try(int.parse(b))
Ok(x + y)
```

Read `use x <- f(args)` as "call `f(args, fn(x) { ...rest of the block... })`".
It works with any function whose last argument is a callback, not just
Results. You'll mostly see it with `result.try`, and it's the closest thing
Gleam has to Go's `if err != nil { return }` ladder.

## Collections

**Lists** are linked lists: `[a, ..rest]` to prepend or destructure, cheap at
the front, linear to index. There's no `xs[i]`. If you're reaching for
indexing, you probably want a `Dict`, or `list.index_map` to pair items with
their positions.

**Dicts** (`gleam/dict`) are your Go maps. **Sets** (`gleam/set`) are your
`map[T]struct{}`. Both are immutable, so `dict.insert` returns a new dict.

The classic AoC grid is a dict keyed by coordinate tuples:

```gleam
let grid: Dict(#(Int, Int), String) =
  input
  |> string.trim
  |> string.split("\n")
  |> list.index_map(fn(line, y) {
    line
    |> string.to_graphemes
    |> list.index_map(fn(ch, x) { #(#(x, y), ch) })
  })
  |> list.flatten
  |> dict.from_list
```

`dict.get` returns `Result(v, Nil)`, so an out-of-bounds neighbor is just an
`Error(Nil)`. That's very convenient when you walk off the grid edge.

**Ranges are folds now.** `list.range` is gone. `int.range(from:, to:, with:,
run:)` folds over `from` up to but not including `to`. To get an actual list,
fold into one with `list.prepend` and reverse it, or recurse.

**Lazy sequences** (Go's iterator funcs / channels) used to be
`gleam/iterator`. That moved out of the stdlib into the
[`gleam_yielder`](https://hexdocs.pm/gleam_yielder/) package. You rarely need
it for AoC: lists and recursion cover almost everything. Reach for it when a
puzzle wants an infinite or very long sequence you'll `take` from.

## Numbers and strings

On the Erlang target, `Int` is arbitrary precision. Part 2 answers that
overflow Go's int64 just work. Int and Float don't mix: float math has its
own operators (`+.`, `*.`) and you convert with `int.to_float` and
`float.truncate`.

`<>` concatenates strings. A `String` is UTF-8. Use `string.to_graphemes` to
get characters, and `string.split`, `string.split_once`, and `string.trim` for
most parsing.

## Debugging

`echo` is a keyword. `echo x` prints `x` with its file and line, then
returns it, so you can drop it into the middle of a pipeline:

```gleam
input |> parse |> echo |> solve
```

`string.inspect(anything)` turns any value into a readable string. `todo` and
`panic as "msg"` crash with a message. The day template starts with `todo`,
which is why the tests are red.

Tests use the plain `assert` keyword (`assert part1(example) == 142`). On
failure, gleeunit shows both sides.

## Stdlib modules worth skimming once

Skim these index pages the first week. Most "how do I…" answers are already a
function in one of them.

- [`gleam/list`](https://hexdocs.pm/gleam_stdlib/gleam/list.html): `map`,
  `filter`, `fold`, `index_map`, `filter_map`, `flat_map`, `zip`,
  `window_by_2`, `combination_pairs`, `transpose`, `sort`, `unique`,
  `group`, `fold_until`, `sized_chunk`, `count`, `key_find`
- [`gleam/string`](https://hexdocs.pm/gleam_stdlib/gleam/string.html):
  `split`, `split_once`, `trim`, `to_graphemes`, `pop_grapheme`, `inspect`
- [`gleam/int`](https://hexdocs.pm/gleam_stdlib/gleam/int.html): `parse`,
  `to_string`, `sum`, `product`, `absolute_value`, `range`
- [`gleam/dict`](https://hexdocs.pm/gleam_stdlib/gleam/dict.html):
  `from_list`, `get`, `insert`, `upsert` (the counter-map move), `fold`, `keys`
- [`gleam/set`](https://hexdocs.pm/gleam_stdlib/gleam/set.html):
  `from_list`, `contains`, `insert`, `intersection`, `union`
- [`gleam/result`](https://hexdocs.pm/gleam_stdlib/gleam/result.html) and
  [`gleam/option`](https://hexdocs.pm/gleam_stdlib/gleam/option.html):
  `try`, `map`, `unwrap`, `all`

## Looking things up

- [Language tour](https://tour.gleam.run/): interactive, the best first stop.
- [Stdlib docs on HexDocs](https://hexdocs.pm/gleam_stdlib/): every module,
  with examples.
- [Writing Gleam](https://gleam.run/documentation/): language reference,
  `gleam.toml`, and cheatsheets for people coming from other languages.
- [packages.gleam.run](https://packages.gleam.run/): search third-party
  packages. `gleam add <name>` installs one.
- `gleam lsp` is built in. Hover types and go-to-definition into the stdlib
  are a fast way to read docs without leaving the editor.
- Docs for anything in `build/packages/` are right there as source too.
  `rg 'pub fn' build/packages/gleam_stdlib/src/gleam/list.gleam` is a
  quick "what's in list?".
