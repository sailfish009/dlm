func @bad(%x: i32) -> i64 {
^bb0:
  %y = arith.addi %x, %x : i32
  func.return %y : i64
}
