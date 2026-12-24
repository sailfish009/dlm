func @rwd(%a: i32, %b: i32, %c: i32, %d: i32) -> i32 {
^bb0:
  %bc = arith.muli %b, %c : i32
  %s = arith.addi %bc, %d : i32
  %u = arith.muli %a, %s : i32
  func.return %u : i32
}
