func @rwmula(%a: i32, %b: i32, %c: i32) -> i32 {
^bb0:
  %t = arith.muli %a, %b : i32
  %u = arith.muli %t, %c : i32
  func.return %u : i32
}
