func @rwadd(%x: i32, %y: i32, %z: i32) -> i32 {
^bb0:
  %t = arith.addi %x, %y : i32
  %u = arith.addi %t, %z : i32
  func.return %u : i32
}
