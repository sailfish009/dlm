func @const0(%x: i32) -> i32 {
^bb0:
  %c = arith.constant 2 : i32
  %r = arith.addi %x, %c : i32
  func.return %r : i32
}
