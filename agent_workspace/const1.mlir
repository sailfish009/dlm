func @const1(%x: i32) -> i32 {
^bb0:
  %c = arith.constant 3 : i32
  %r = arith.muli %x, %c : i32
  func.return %r : i32
}
