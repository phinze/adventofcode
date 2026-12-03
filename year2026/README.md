# AoC 2026 in Gleam

Hi! I'm using Advent of Code this year as an excuse to learn Gleam. I write Go most days, so the early solutions are probably a little Go-shaped.

The harness is vibed, the solutions are typed. I had an LLM bot put together the tooling: the `./aoc` script, the input plumbing in `src/aoc.gleam`, the test runner, and `../cmd/aocinput`, which leans on my old Go fetcher. The `src/dayNN.gleam` files and relevant helpers are all me (with some robo-coaching when I get stuck).

To run it yourself, hop into the dev shell from the repo's `flake.nix`, put your AoC session cookie in `../session.cookie`, and:

```sh
./aoc new 3        # stub out a day and fetch its input
./aoc test 3 1     # run just day 3's part 1 tests
./aoc run 3        # both parts against the real input
```
