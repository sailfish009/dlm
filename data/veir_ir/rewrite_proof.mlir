func @rwproof(%a: i32, %b: i32, %c: i32, %d: i32) -> i32 {
^bb0:
  %t1 = arith.addi %a, %b : i32
  %t2 = arith.addi %d, %c : i32
  %t3 = arith.addi %t1, %t2 : i32
  func.return %t3 : i32
}
