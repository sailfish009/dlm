func @simp2(%x: i32) -> i32 {
^bb0:
  %r = arith.constant 0 : i32
  func.return %r : i32
}
