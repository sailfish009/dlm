func @foldv(%x: i32) -> i32 {
^bb0:
  %a = arith.constant 2 : i32
  %b = arith.constant 3 : i32
  %s = arith.addi %a, %b : i32
  %t = arith.constant 4 : i32
  %u = arith.muli %s, %t : i32
  %w = arith.constant 7 : i32
  %v = arith.muli %u, %w : i32
  func.return %v : i32
}
