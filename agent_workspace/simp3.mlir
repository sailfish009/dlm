func @simp3(%x: i32) -> i32 {
^bb0:
  %z = arith.constant 0 : i32
  func.return %x : i32
}
