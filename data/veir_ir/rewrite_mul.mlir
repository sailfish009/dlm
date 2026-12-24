func @rwmul(%x: i32, %y: i32, %z: i32) -> i32 {
^bb0:
  %t = arith.muli %x, %y : i32
  %u = arith.muli %t, %z : i32
  func.return %u : i32
}
