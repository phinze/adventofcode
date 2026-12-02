import gleeunit

// `gleam test` runs every `pub fn *_test` under test/.
// `gleam test -- day02_test` runs one module (`./aoc test 2`), and
// `gleam test -- day02_test.part1_test` runs one test (`./aoc test 2 1`).
pub fn main() -> Nil {
  case args() {
    [] -> gleeunit.main()
    modules -> run(modules)
  }
}

@external(erlang, "aoc_test_ffi", "args")
fn args() -> List(String)

@external(erlang, "aoc_test_ffi", "run")
fn run(modules: List(String)) -> Nil
