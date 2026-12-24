func @pick(%x: i32, %y: i32) -> i32 {
^bb0:
  %z = arith.constant 0 : i32
  %p = arith.cmpi ne, %x, %z : i32
  cf.cond_br %p, ^bb1, ^bb2
^bb1:
  %a = arith.addi %x, %y : i32
  func.return %a : i32
^bb2:
  %b = arith.subi %x, %y : i32
  func.return %b : i32
}
