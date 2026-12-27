func @simp1(%x: i32) -> i32 {
^bb0:
  %o = arith.constant 1 : i32
  func.return %x : i32
}
