func @bad(%x: i32) -> i32 {
^bb0:
  %y = arith.addi %x, %z : i32
  %z = arith.constant 1 : i32
  func.return %y : i32
}
