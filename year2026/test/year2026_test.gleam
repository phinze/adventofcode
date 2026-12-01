import gleeunit

// `gleam test` runs this, which finds every `pub fn *_test` under test/.
pub fn main() -> Nil {
  gleeunit.main()
}
