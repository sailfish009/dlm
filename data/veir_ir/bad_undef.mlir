func @bad(%x: i32) -> i32 {
^bb0:
  %y = arith.addi %x, %q : i32
  func.return %y : i32
}
