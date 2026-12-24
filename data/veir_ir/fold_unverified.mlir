func @unv() -> i32 {
^bb0:
  %a = arith.constant 11 : i32
  %b = arith.constant 12 : i32
  %s = arith.addi %a, %b : i32
  func.return %s : i32
}
