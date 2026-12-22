;; memset lines 11-29
define weak dso_local ptr @memset(ptr %dst, i32 %val, %word %len) {
entry:
  %end = getelementptr i8, ptr %dst, %word %len
  %val8 = trunc i32 %val to i8
  br label %loop

loop:
  %cur = phi ptr [ %dst, %entry ], [ %next, %store ]
  %done = icmp eq ptr %cur, %end
  br i1 %done, label %exit, label %store

store:
  store i8 %val8, ptr %cur
  %next = getelementptr i8, ptr %cur, %word 1
  br label %loop

exit:
  ret ptr %dst
}

;; strlen lines 31-50
define weak dso_local i64 @strlen(ptr %str) {
entry:
  br label %loop

loop:
  ; %cur starts as %str, then advances by 1 each iteration
  %cur = phi ptr [ %str, %entry ], [ %next, %loop ]

  %ch = load i8, ptr %cur
  %zero = icmp eq i8 %ch, 0
  %next = getelementptr i8, ptr %cur, i64 1
  br i1 %zero, label %exit, label %loop

exit:
  %endptr = phi ptr [ %cur, %loop ]
  %start = ptrtoint ptr %str to i64
  %end   = ptrtoint ptr %endptr to i64
  %len   = sub i64 %end, %start
  ret i64 %len
}

;; m_caar.code lines 5708-5713
define %oop @m_caar.code(%oop %x) {
entry:
	%r1 = call %oop @m_car.code(%oop %x)
	%r3 = tail call %oop @m_car.code(%oop %r1)
	ret %oop %r3
}
