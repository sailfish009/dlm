func @bad(%x: i32) -> i32 {
^bb0:
  %c = arith.constant 1 : i32
  func.return %x : i32
  func.return %c : i32
}
