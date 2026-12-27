func @const3(%x: i32) -> i32 {
^bb0:
  %c = arith.constant 5 : i32
  %r = arith.muli %x, %c : i32
  func.return %r : i32
}
