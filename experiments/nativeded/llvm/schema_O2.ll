; ModuleID = 'src/schema.c'
source_filename = "src/schema.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@.str = private unnamed_addr constant [80 x i8] c"SCHEMA A_facts=%d R_facts=%d micro=%ld macro=%ld saved=%ld extract=%ld net=%ld\0A\00", align 1
@.str.1 = private unnamed_addr constant [54 x i8] c"SCHEMA breakeven_facts=%.1f (extract/saved_per_fact)\0A\00", align 1
@.str.2 = private unnamed_addr constant [7 x i8] c"--emit\00", align 1
@.str.3 = private unnamed_addr constant [2 x i8] c"w\00", align 1
@.str.4 = private unnamed_addr constant [57 x i8] c";; \EC\9E\90\EB\8F\99 \EC\83\9D\EC\84\B1: schema.c --emit\0A(define au-pairs (list\00", align 1
@A = internal unnamed_addr global [10 x [10 x i32]] zeroinitializer, align 32
@S = internal unnamed_addr global [10 x [10 x i32]] zeroinitializer, align 16
@.str.5 = private unnamed_addr constant [54 x i8] c" (list (list (quote R) %d %d) (list (quote R) %d %d))\00", align 1
@.str.6 = private unnamed_addr constant [4 x i8] c"))\0A\00", align 1
@.str.7 = private unnamed_addr constant [43 x i8] c"(define au-expect (list (quote R) -1 -2))\0A\00", align 1
@.str.8 = private unnamed_addr constant [22 x i8] c"SCHEMA-EMIT pairs=%d\0A\00", align 1
@.str.10 = private unnamed_addr constant [14 x i8] c"SCHEMA-C-PASS\00", align 1
@.str.11 = private unnamed_addr constant [13 x i8] c"SCHEMA-C-NEG\00", align 1
@P = internal unnamed_addr global [10 x [10 x i32]] zeroinitializer, align 16
@Q = internal unnamed_addr global [10 x [10 x i32]] zeroinitializer, align 16

; Function Attrs: nofree nounwind sspstrong uwtable
define dso_local noundef i32 @main(i32 noundef %0, ptr nofree noundef readonly captures(none) %1) local_unnamed_addr #0 {
  store <4 x i32> <i32 0, i32 1, i32 1, i32 1>, ptr @P, align 16, !tbaa !9
  store <4 x i32> <i32 0, i32 1, i32 1, i32 1>, ptr getelementptr inbounds nuw (i8, ptr @P, i64 16), align 16, !tbaa !9
  store <4 x i32> <i32 0, i32 1, i32 1, i32 0>, ptr getelementptr inbounds nuw (i8, ptr @P, i64 32), align 16, !tbaa !9
  store <4 x i32> <i32 1, i32 1, i32 1, i32 0>, ptr getelementptr inbounds nuw (i8, ptr @P, i64 48), align 16, !tbaa !9
  store <4 x i32> <i32 1, i32 1, i32 1, i32 0>, ptr getelementptr inbounds nuw (i8, ptr @P, i64 64), align 16, !tbaa !9
  store <4 x i32> <i32 1, i32 1, i32 0, i32 1>, ptr getelementptr inbounds nuw (i8, ptr @P, i64 80), align 16, !tbaa !9
  store <4 x i32> <i32 1, i32 1, i32 0, i32 1>, ptr getelementptr inbounds nuw (i8, ptr @P, i64 96), align 16, !tbaa !9
  store <4 x i32> splat (i32 1), ptr getelementptr inbounds nuw (i8, ptr @P, i64 112), align 16, !tbaa !9
  store <4 x i32> <i32 1, i32 0, i32 1, i32 1>, ptr getelementptr inbounds nuw (i8, ptr @P, i64 128), align 16, !tbaa !9
  store <4 x i32> <i32 1, i32 0, i32 1, i32 1>, ptr getelementptr inbounds nuw (i8, ptr @P, i64 144), align 16, !tbaa !9
  store <4 x i32> <i32 0, i32 1, i32 1, i32 1>, ptr getelementptr inbounds nuw (i8, ptr @P, i64 160), align 16, !tbaa !9
  store <4 x i32> <i32 0, i32 1, i32 1, i32 1>, ptr getelementptr inbounds nuw (i8, ptr @P, i64 176), align 16, !tbaa !9
  store <4 x i32> <i32 0, i32 1, i32 1, i32 0>, ptr getelementptr inbounds nuw (i8, ptr @P, i64 192), align 16, !tbaa !9
  store <4 x i32> <i32 1, i32 1, i32 1, i32 0>, ptr getelementptr inbounds nuw (i8, ptr @P, i64 208), align 16, !tbaa !9
  store <4 x i32> <i32 1, i32 1, i32 1, i32 0>, ptr getelementptr inbounds nuw (i8, ptr @P, i64 224), align 16, !tbaa !9
  store <4 x i32> <i32 1, i32 1, i32 0, i32 1>, ptr getelementptr inbounds nuw (i8, ptr @P, i64 240), align 16, !tbaa !9
  store <4 x i32> <i32 1, i32 1, i32 0, i32 1>, ptr getelementptr inbounds nuw (i8, ptr @P, i64 256), align 16, !tbaa !9
  store <4 x i32> splat (i32 1), ptr getelementptr inbounds nuw (i8, ptr @P, i64 272), align 16, !tbaa !9
  store <4 x i32> <i32 1, i32 0, i32 1, i32 1>, ptr getelementptr inbounds nuw (i8, ptr @P, i64 288), align 16, !tbaa !9
  store <4 x i32> <i32 1, i32 0, i32 1, i32 1>, ptr getelementptr inbounds nuw (i8, ptr @P, i64 304), align 16, !tbaa !9
  store <4 x i32> <i32 0, i32 1, i32 1, i32 1>, ptr getelementptr inbounds nuw (i8, ptr @P, i64 320), align 16, !tbaa !9
  store <4 x i32> <i32 0, i32 1, i32 1, i32 1>, ptr getelementptr inbounds nuw (i8, ptr @P, i64 336), align 16, !tbaa !9
  store <4 x i32> <i32 0, i32 1, i32 1, i32 0>, ptr getelementptr inbounds nuw (i8, ptr @P, i64 352), align 16, !tbaa !9
  store <4 x i32> <i32 1, i32 1, i32 1, i32 0>, ptr getelementptr inbounds nuw (i8, ptr @P, i64 368), align 16, !tbaa !9
  store <4 x i32> <i32 1, i32 1, i32 1, i32 0>, ptr getelementptr inbounds nuw (i8, ptr @P, i64 384), align 16, !tbaa !9
  store <4 x i32> <i32 1, i32 0, i32 1, i32 1>, ptr @Q, align 16, !tbaa !9
  store <4 x i32> <i32 1, i32 1, i32 0, i32 1>, ptr getelementptr inbounds nuw (i8, ptr @Q, i64 16), align 16, !tbaa !9
  store <4 x i32> splat (i32 1), ptr getelementptr inbounds nuw (i8, ptr @Q, i64 32), align 16, !tbaa !9
  store <4 x i32> <i32 1, i32 1, i32 0, i32 1>, ptr getelementptr inbounds nuw (i8, ptr @Q, i64 48), align 16, !tbaa !9
  store <4 x i32> <i32 1, i32 1, i32 1, i32 0>, ptr getelementptr inbounds nuw (i8, ptr @Q, i64 64), align 16, !tbaa !9
  store <4 x i32> <i32 1, i32 1, i32 0, i32 1>, ptr getelementptr inbounds nuw (i8, ptr @Q, i64 80), align 16, !tbaa !9
  store <4 x i32> <i32 1, i32 1, i32 1, i32 0>, ptr getelementptr inbounds nuw (i8, ptr @Q, i64 96), align 16, !tbaa !9
  store <4 x i32> <i32 1, i32 1, i32 0, i32 1>, ptr getelementptr inbounds nuw (i8, ptr @Q, i64 112), align 16, !tbaa !9
  store <4 x i32> <i32 1, i32 1, i32 1, i32 0>, ptr getelementptr inbounds nuw (i8, ptr @Q, i64 128), align 16, !tbaa !9
  store <4 x i32> splat (i32 1), ptr getelementptr inbounds nuw (i8, ptr @Q, i64 144), align 16, !tbaa !9
  store <4 x i32> <i32 1, i32 1, i32 1, i32 0>, ptr getelementptr inbounds nuw (i8, ptr @Q, i64 160), align 16, !tbaa !9
  store <4 x i32> splat (i32 1), ptr getelementptr inbounds nuw (i8, ptr @Q, i64 176), align 16, !tbaa !9
  store <4 x i32> <i32 0, i32 1, i32 1, i32 0>, ptr getelementptr inbounds nuw (i8, ptr @Q, i64 192), align 16, !tbaa !9
  store <4 x i32> splat (i32 1), ptr getelementptr inbounds nuw (i8, ptr @Q, i64 208), align 16, !tbaa !9
  store <4 x i32> <i32 0, i32 1, i32 1, i32 1>, ptr getelementptr inbounds nuw (i8, ptr @Q, i64 224), align 16, !tbaa !9
  store <4 x i32> splat (i32 1), ptr getelementptr inbounds nuw (i8, ptr @Q, i64 240), align 16, !tbaa !9
  store <4 x i32> <i32 0, i32 1, i32 1, i32 1>, ptr getelementptr inbounds nuw (i8, ptr @Q, i64 256), align 16, !tbaa !9
  store <4 x i32> <i32 1, i32 0, i32 1, i32 1>, ptr getelementptr inbounds nuw (i8, ptr @Q, i64 272), align 16, !tbaa !9
  store <4 x i32> <i32 0, i32 1, i32 1, i32 1>, ptr getelementptr inbounds nuw (i8, ptr @Q, i64 288), align 16, !tbaa !9
  store <4 x i32> <i32 1, i32 0, i32 1, i32 1>, ptr getelementptr inbounds nuw (i8, ptr @Q, i64 304), align 16, !tbaa !9
  store <4 x i32> <i32 0, i32 1, i32 1, i32 1>, ptr getelementptr inbounds nuw (i8, ptr @Q, i64 320), align 16, !tbaa !9
  store <4 x i32> <i32 1, i32 0, i32 1, i32 1>, ptr getelementptr inbounds nuw (i8, ptr @Q, i64 336), align 16, !tbaa !9
  store <4 x i32> splat (i32 1), ptr getelementptr inbounds nuw (i8, ptr @Q, i64 352), align 16, !tbaa !9
  store <4 x i32> <i32 1, i32 0, i32 1, i32 1>, ptr getelementptr inbounds nuw (i8, ptr @Q, i64 368), align 16, !tbaa !9
  store <4 x i32> <i32 1, i32 1, i32 0, i32 1>, ptr getelementptr inbounds nuw (i8, ptr @Q, i64 384), align 16, !tbaa !9
  store <4 x i32> <i32 1, i32 1, i32 0, i32 1>, ptr @S, align 16, !tbaa !9
  store <4 x i32> <i32 1, i32 0, i32 1, i32 1>, ptr getelementptr inbounds nuw (i8, ptr @S, i64 16), align 16, !tbaa !9
  store <4 x i32> <i32 0, i32 1, i32 1, i32 0>, ptr getelementptr inbounds nuw (i8, ptr @S, i64 32), align 16, !tbaa !9
  store <4 x i32> <i32 1, i32 1, i32 0, i32 1>, ptr getelementptr inbounds nuw (i8, ptr @S, i64 48), align 16, !tbaa !9
  store <4 x i32> <i32 1, i32 0, i32 1, i32 1>, ptr getelementptr inbounds nuw (i8, ptr @S, i64 64), align 16, !tbaa !9
  store <4 x i32> <i32 0, i32 1, i32 1, i32 0>, ptr getelementptr inbounds nuw (i8, ptr @S, i64 80), align 16, !tbaa !9
  store <4 x i32> <i32 1, i32 1, i32 0, i32 1>, ptr getelementptr inbounds nuw (i8, ptr @S, i64 96), align 16, !tbaa !9
  store <4 x i32> <i32 1, i32 0, i32 1, i32 1>, ptr getelementptr inbounds nuw (i8, ptr @S, i64 112), align 16, !tbaa !9
  store <4 x i32> <i32 0, i32 1, i32 1, i32 0>, ptr getelementptr inbounds nuw (i8, ptr @S, i64 128), align 16, !tbaa !9
  store <4 x i32> <i32 1, i32 1, i32 0, i32 1>, ptr getelementptr inbounds nuw (i8, ptr @S, i64 144), align 16, !tbaa !9
  store <4 x i32> <i32 1, i32 0, i32 1, i32 1>, ptr getelementptr inbounds nuw (i8, ptr @S, i64 160), align 16, !tbaa !9
  store <4 x i32> <i32 0, i32 1, i32 1, i32 0>, ptr getelementptr inbounds nuw (i8, ptr @S, i64 176), align 16, !tbaa !9
  store <4 x i32> <i32 1, i32 1, i32 0, i32 1>, ptr getelementptr inbounds nuw (i8, ptr @S, i64 192), align 16, !tbaa !9
  store <4 x i32> <i32 1, i32 0, i32 1, i32 1>, ptr getelementptr inbounds nuw (i8, ptr @S, i64 208), align 16, !tbaa !9
  store <4 x i32> <i32 0, i32 1, i32 1, i32 0>, ptr getelementptr inbounds nuw (i8, ptr @S, i64 224), align 16, !tbaa !9
  store <4 x i32> <i32 1, i32 1, i32 0, i32 1>, ptr getelementptr inbounds nuw (i8, ptr @S, i64 240), align 16, !tbaa !9
  store <4 x i32> <i32 1, i32 0, i32 1, i32 1>, ptr getelementptr inbounds nuw (i8, ptr @S, i64 256), align 16, !tbaa !9
  store <4 x i32> <i32 0, i32 1, i32 1, i32 0>, ptr getelementptr inbounds nuw (i8, ptr @S, i64 272), align 16, !tbaa !9
  store <4 x i32> <i32 1, i32 1, i32 0, i32 1>, ptr getelementptr inbounds nuw (i8, ptr @S, i64 288), align 16, !tbaa !9
  store <4 x i32> <i32 1, i32 0, i32 1, i32 1>, ptr getelementptr inbounds nuw (i8, ptr @S, i64 304), align 16, !tbaa !9
  store <4 x i32> <i32 0, i32 1, i32 1, i32 0>, ptr getelementptr inbounds nuw (i8, ptr @S, i64 320), align 16, !tbaa !9
  store <4 x i32> <i32 1, i32 1, i32 0, i32 1>, ptr getelementptr inbounds nuw (i8, ptr @S, i64 336), align 16, !tbaa !9
  store <4 x i32> <i32 1, i32 0, i32 1, i32 1>, ptr getelementptr inbounds nuw (i8, ptr @S, i64 352), align 16, !tbaa !9
  store <4 x i32> <i32 0, i32 1, i32 1, i32 0>, ptr getelementptr inbounds nuw (i8, ptr @S, i64 368), align 16, !tbaa !9
  store <4 x i32> <i32 1, i32 1, i32 0, i32 1>, ptr getelementptr inbounds nuw (i8, ptr @S, i64 384), align 16, !tbaa !9
  br label %3

3:                                                ; preds = %26, %2
  %4 = phi i64 [ 0, %2 ], [ %27, %26 ]
  %5 = getelementptr inbounds nuw [40 x i8], ptr @P, i64 %4
  %6 = getelementptr inbounds nuw [40 x i8], ptr @A, i64 %4
  %7 = load i32, ptr %5, align 8, !tbaa !9
  %8 = icmp eq i32 %7, 0
  %9 = getelementptr inbounds nuw i8, ptr %5, i64 4
  %10 = load i32, ptr %9, align 4, !tbaa !9
  %11 = icmp eq i32 %10, 0
  %12 = getelementptr inbounds nuw i8, ptr %5, i64 8
  %13 = load <8 x i32>, ptr %12, align 8, !tbaa !9
  %14 = icmp eq <8 x i32> %13, zeroinitializer
  %15 = extractelement <8 x i1> %14, i64 0
  %16 = extractelement <8 x i1> %14, i64 1
  %17 = extractelement <8 x i1> %14, i64 2
  %18 = extractelement <8 x i1> %14, i64 3
  %19 = extractelement <8 x i1> %14, i64 4
  %20 = extractelement <8 x i1> %14, i64 5
  %21 = extractelement <8 x i1> %14, i64 6
  %22 = extractelement <8 x i1> %14, i64 7
  br label %23

23:                                               ; preds = %96, %3
  %24 = phi i64 [ 0, %3 ], [ %99, %96 ]
  %25 = getelementptr inbounds nuw [4 x i8], ptr @Q, i64 %24
  br i1 %8, label %33, label %29

26:                                               ; preds = %96
  %27 = add nuw nsw i64 %4, 1
  %28 = icmp eq i64 %27, 10
  br i1 %28, label %101, label %3, !llvm.loop !10

29:                                               ; preds = %23
  %30 = load i32, ptr %25, align 4, !tbaa !9
  %31 = icmp ne i32 %30, 0
  %32 = zext i1 %31 to i32
  br label %33

33:                                               ; preds = %29, %23
  %34 = phi i32 [ 0, %23 ], [ %32, %29 ]
  br i1 %11, label %40, label %35

35:                                               ; preds = %33
  %36 = getelementptr inbounds nuw i8, ptr %25, i64 40
  %37 = load i32, ptr %36, align 4, !tbaa !9
  %38 = icmp eq i32 %37, 0
  %39 = select i1 %38, i32 %34, i32 1
  br label %40

40:                                               ; preds = %35, %33
  %41 = phi i32 [ %34, %33 ], [ %39, %35 ]
  br i1 %15, label %47, label %42

42:                                               ; preds = %40
  %43 = getelementptr inbounds nuw i8, ptr %25, i64 80
  %44 = load i32, ptr %43, align 4, !tbaa !9
  %45 = icmp eq i32 %44, 0
  %46 = select i1 %45, i32 %41, i32 1
  br label %47

47:                                               ; preds = %42, %40
  %48 = phi i32 [ %41, %40 ], [ %46, %42 ]
  br i1 %16, label %54, label %49

49:                                               ; preds = %47
  %50 = getelementptr inbounds nuw i8, ptr %25, i64 120
  %51 = load i32, ptr %50, align 4, !tbaa !9
  %52 = icmp eq i32 %51, 0
  %53 = select i1 %52, i32 %48, i32 1
  br label %54

54:                                               ; preds = %49, %47
  %55 = phi i32 [ %48, %47 ], [ %53, %49 ]
  br i1 %17, label %61, label %56

56:                                               ; preds = %54
  %57 = getelementptr inbounds nuw i8, ptr %25, i64 160
  %58 = load i32, ptr %57, align 4, !tbaa !9
  %59 = icmp eq i32 %58, 0
  %60 = select i1 %59, i32 %55, i32 1
  br label %61

61:                                               ; preds = %56, %54
  %62 = phi i32 [ %55, %54 ], [ %60, %56 ]
  br i1 %18, label %68, label %63

63:                                               ; preds = %61
  %64 = getelementptr inbounds nuw i8, ptr %25, i64 200
  %65 = load i32, ptr %64, align 4, !tbaa !9
  %66 = icmp eq i32 %65, 0
  %67 = select i1 %66, i32 %62, i32 1
  br label %68

68:                                               ; preds = %63, %61
  %69 = phi i32 [ %62, %61 ], [ %67, %63 ]
  br i1 %19, label %75, label %70

70:                                               ; preds = %68
  %71 = getelementptr inbounds nuw i8, ptr %25, i64 240
  %72 = load i32, ptr %71, align 4, !tbaa !9
  %73 = icmp eq i32 %72, 0
  %74 = select i1 %73, i32 %69, i32 1
  br label %75

75:                                               ; preds = %70, %68
  %76 = phi i32 [ %69, %68 ], [ %74, %70 ]
  br i1 %20, label %82, label %77

77:                                               ; preds = %75
  %78 = getelementptr inbounds nuw i8, ptr %25, i64 280
  %79 = load i32, ptr %78, align 4, !tbaa !9
  %80 = icmp eq i32 %79, 0
  %81 = select i1 %80, i32 %76, i32 1
  br label %82

82:                                               ; preds = %77, %75
  %83 = phi i32 [ %76, %75 ], [ %81, %77 ]
  br i1 %21, label %89, label %84

84:                                               ; preds = %82
  %85 = getelementptr inbounds nuw i8, ptr %25, i64 320
  %86 = load i32, ptr %85, align 4, !tbaa !9
  %87 = icmp eq i32 %86, 0
  %88 = select i1 %87, i32 %83, i32 1
  br label %89

89:                                               ; preds = %84, %82
  %90 = phi i32 [ %83, %82 ], [ %88, %84 ]
  br i1 %22, label %96, label %91

91:                                               ; preds = %89
  %92 = getelementptr inbounds nuw i8, ptr %25, i64 360
  %93 = load i32, ptr %92, align 4, !tbaa !9
  %94 = icmp eq i32 %93, 0
  %95 = select i1 %94, i32 %90, i32 1
  br label %96

96:                                               ; preds = %91, %89
  %97 = phi i32 [ %90, %89 ], [ %95, %91 ]
  %98 = getelementptr inbounds nuw [4 x i8], ptr %6, i64 %24
  store i32 %97, ptr %98, align 4, !tbaa !9
  %99 = add nuw nsw i64 %24, 1
  %100 = icmp eq i64 %99, 10
  br i1 %100, label %26, label %23, !llvm.loop !12

101:                                              ; preds = %26
  %102 = load <8 x i32>, ptr @A, align 32, !tbaa !9
  %103 = load i32, ptr getelementptr inbounds nuw (i8, ptr @A, i64 32), align 32, !tbaa !9
  %104 = load i32, ptr getelementptr inbounds nuw (i8, ptr @A, i64 36), align 4, !tbaa !9
  %105 = tail call i32 @llvm.vector.reduce.add.v8i32(<8 x i32> %102)
  %106 = add i32 %105, %103
  %107 = add i32 %106, %104
  %108 = load <8 x i32>, ptr getelementptr inbounds nuw (i8, ptr @A, i64 40), align 8, !tbaa !9
  %109 = load i32, ptr getelementptr inbounds nuw (i8, ptr @A, i64 72), align 8, !tbaa !9
  %110 = load i32, ptr getelementptr inbounds nuw (i8, ptr @A, i64 76), align 4, !tbaa !9
  %111 = tail call i32 @llvm.vector.reduce.add.v8i32(<8 x i32> %108)
  %112 = add i32 %111, %109
  %113 = add i32 %110, %107
  %114 = add i32 %112, %113
  %115 = load <8 x i32>, ptr getelementptr inbounds nuw (i8, ptr @A, i64 80), align 16, !tbaa !9
  %116 = load i32, ptr getelementptr inbounds nuw (i8, ptr @A, i64 112), align 16, !tbaa !9
  %117 = load i32, ptr getelementptr inbounds nuw (i8, ptr @A, i64 116), align 4, !tbaa !9
  %118 = tail call i32 @llvm.vector.reduce.add.v8i32(<8 x i32> %115)
  %119 = add i32 %118, %116
  %120 = add i32 %117, %114
  %121 = add i32 %119, %120
  %122 = load <8 x i32>, ptr getelementptr inbounds nuw (i8, ptr @A, i64 120), align 8, !tbaa !9
  %123 = load i32, ptr getelementptr inbounds nuw (i8, ptr @A, i64 152), align 8, !tbaa !9
  %124 = load i32, ptr getelementptr inbounds nuw (i8, ptr @A, i64 156), align 4, !tbaa !9
  %125 = tail call i32 @llvm.vector.reduce.add.v8i32(<8 x i32> %122)
  %126 = add i32 %125, %123
  %127 = add i32 %124, %121
  %128 = add i32 %126, %127
  %129 = load <8 x i32>, ptr getelementptr inbounds nuw (i8, ptr @A, i64 160), align 32, !tbaa !9
  %130 = load i32, ptr getelementptr inbounds nuw (i8, ptr @A, i64 192), align 32, !tbaa !9
  %131 = load i32, ptr getelementptr inbounds nuw (i8, ptr @A, i64 196), align 4, !tbaa !9
  %132 = tail call i32 @llvm.vector.reduce.add.v8i32(<8 x i32> %129)
  %133 = add i32 %132, %130
  %134 = add i32 %131, %128
  %135 = add i32 %133, %134
  %136 = load <8 x i32>, ptr getelementptr inbounds nuw (i8, ptr @A, i64 200), align 8, !tbaa !9
  %137 = load i32, ptr getelementptr inbounds nuw (i8, ptr @A, i64 232), align 8, !tbaa !9
  %138 = load i32, ptr getelementptr inbounds nuw (i8, ptr @A, i64 236), align 4, !tbaa !9
  %139 = tail call i32 @llvm.vector.reduce.add.v8i32(<8 x i32> %136)
  %140 = add i32 %139, %137
  %141 = add i32 %138, %135
  %142 = add i32 %140, %141
  %143 = load <8 x i32>, ptr getelementptr inbounds nuw (i8, ptr @A, i64 240), align 16, !tbaa !9
  %144 = load i32, ptr getelementptr inbounds nuw (i8, ptr @A, i64 272), align 16, !tbaa !9
  %145 = load i32, ptr getelementptr inbounds nuw (i8, ptr @A, i64 276), align 4, !tbaa !9
  %146 = tail call i32 @llvm.vector.reduce.add.v8i32(<8 x i32> %143)
  %147 = add i32 %146, %144
  %148 = add i32 %145, %142
  %149 = add i32 %147, %148
  %150 = load <8 x i32>, ptr getelementptr inbounds nuw (i8, ptr @A, i64 280), align 8, !tbaa !9
  %151 = load i32, ptr getelementptr inbounds nuw (i8, ptr @A, i64 312), align 8, !tbaa !9
  %152 = load i32, ptr getelementptr inbounds nuw (i8, ptr @A, i64 316), align 4, !tbaa !9
  %153 = tail call i32 @llvm.vector.reduce.add.v8i32(<8 x i32> %150)
  %154 = add i32 %153, %151
  %155 = add i32 %152, %149
  %156 = add i32 %154, %155
  %157 = load <8 x i32>, ptr getelementptr inbounds nuw (i8, ptr @A, i64 320), align 32, !tbaa !9
  %158 = load i32, ptr getelementptr inbounds nuw (i8, ptr @A, i64 352), align 32, !tbaa !9
  %159 = load i32, ptr getelementptr inbounds nuw (i8, ptr @A, i64 356), align 4, !tbaa !9
  %160 = tail call i32 @llvm.vector.reduce.add.v8i32(<8 x i32> %157)
  %161 = add i32 %160, %158
  %162 = add i32 %159, %156
  %163 = add i32 %161, %162
  %164 = load <8 x i32>, ptr getelementptr inbounds nuw (i8, ptr @A, i64 360), align 8, !tbaa !9
  %165 = load i32, ptr getelementptr inbounds nuw (i8, ptr @A, i64 392), align 8, !tbaa !9
  %166 = load i32, ptr getelementptr inbounds nuw (i8, ptr @A, i64 396), align 4, !tbaa !9
  %167 = tail call i32 @llvm.vector.reduce.add.v8i32(<8 x i32> %164)
  %168 = add i32 %167, %165
  %169 = add i32 %166, %163
  %170 = add i32 %168, %169
  br label %171

171:                                              ; preds = %101, %195
  %172 = phi i64 [ %196, %195 ], [ 0, %101 ]
  %173 = phi i32 [ %267, %195 ], [ 0, %101 ]
  %174 = getelementptr inbounds nuw [40 x i8], ptr @A, i64 %172
  %175 = load i32, ptr %174, align 8, !tbaa !9
  %176 = icmp eq i32 %175, 0
  %177 = getelementptr inbounds nuw i8, ptr %174, i64 4
  %178 = load i32, ptr %177, align 4, !tbaa !9
  %179 = icmp eq i32 %178, 0
  %180 = getelementptr inbounds nuw i8, ptr %174, i64 8
  %181 = load <8 x i32>, ptr %180, align 8, !tbaa !9
  %182 = icmp eq <8 x i32> %181, zeroinitializer
  %183 = extractelement <8 x i1> %182, i64 0
  %184 = extractelement <8 x i1> %182, i64 1
  %185 = extractelement <8 x i1> %182, i64 2
  %186 = extractelement <8 x i1> %182, i64 3
  %187 = extractelement <8 x i1> %182, i64 4
  %188 = extractelement <8 x i1> %182, i64 5
  %189 = extractelement <8 x i1> %182, i64 6
  %190 = extractelement <8 x i1> %182, i64 7
  br label %191

191:                                              ; preds = %265, %171
  %192 = phi i64 [ 0, %171 ], [ %268, %265 ]
  %193 = phi i32 [ %173, %171 ], [ %267, %265 ]
  %194 = getelementptr inbounds nuw [4 x i8], ptr @S, i64 %192
  br i1 %176, label %202, label %198

195:                                              ; preds = %265
  %196 = add nuw nsw i64 %172, 1
  %197 = icmp eq i64 %196, 10
  br i1 %197, label %270, label %171, !llvm.loop !13

198:                                              ; preds = %191
  %199 = load i32, ptr %194, align 4, !tbaa !9
  %200 = icmp ne i32 %199, 0
  %201 = zext i1 %200 to i32
  br label %202

202:                                              ; preds = %198, %191
  %203 = phi i32 [ 0, %191 ], [ %201, %198 ]
  br i1 %179, label %209, label %204

204:                                              ; preds = %202
  %205 = getelementptr inbounds nuw i8, ptr %194, i64 40
  %206 = load i32, ptr %205, align 4, !tbaa !9
  %207 = icmp eq i32 %206, 0
  %208 = select i1 %207, i32 %203, i32 1
  br label %209

209:                                              ; preds = %204, %202
  %210 = phi i32 [ %203, %202 ], [ %208, %204 ]
  br i1 %183, label %216, label %211

211:                                              ; preds = %209
  %212 = getelementptr inbounds nuw i8, ptr %194, i64 80
  %213 = load i32, ptr %212, align 4, !tbaa !9
  %214 = icmp eq i32 %213, 0
  %215 = select i1 %214, i32 %210, i32 1
  br label %216

216:                                              ; preds = %211, %209
  %217 = phi i32 [ %210, %209 ], [ %215, %211 ]
  br i1 %184, label %223, label %218

218:                                              ; preds = %216
  %219 = getelementptr inbounds nuw i8, ptr %194, i64 120
  %220 = load i32, ptr %219, align 4, !tbaa !9
  %221 = icmp eq i32 %220, 0
  %222 = select i1 %221, i32 %217, i32 1
  br label %223

223:                                              ; preds = %218, %216
  %224 = phi i32 [ %217, %216 ], [ %222, %218 ]
  br i1 %185, label %230, label %225

225:                                              ; preds = %223
  %226 = getelementptr inbounds nuw i8, ptr %194, i64 160
  %227 = load i32, ptr %226, align 4, !tbaa !9
  %228 = icmp eq i32 %227, 0
  %229 = select i1 %228, i32 %224, i32 1
  br label %230

230:                                              ; preds = %225, %223
  %231 = phi i32 [ %224, %223 ], [ %229, %225 ]
  br i1 %186, label %237, label %232

232:                                              ; preds = %230
  %233 = getelementptr inbounds nuw i8, ptr %194, i64 200
  %234 = load i32, ptr %233, align 4, !tbaa !9
  %235 = icmp eq i32 %234, 0
  %236 = select i1 %235, i32 %231, i32 1
  br label %237

237:                                              ; preds = %232, %230
  %238 = phi i32 [ %231, %230 ], [ %236, %232 ]
  br i1 %187, label %244, label %239

239:                                              ; preds = %237
  %240 = getelementptr inbounds nuw i8, ptr %194, i64 240
  %241 = load i32, ptr %240, align 4, !tbaa !9
  %242 = icmp eq i32 %241, 0
  %243 = select i1 %242, i32 %238, i32 1
  br label %244

244:                                              ; preds = %239, %237
  %245 = phi i32 [ %238, %237 ], [ %243, %239 ]
  br i1 %188, label %251, label %246

246:                                              ; preds = %244
  %247 = getelementptr inbounds nuw i8, ptr %194, i64 280
  %248 = load i32, ptr %247, align 4, !tbaa !9
  %249 = icmp eq i32 %248, 0
  %250 = select i1 %249, i32 %245, i32 1
  br label %251

251:                                              ; preds = %246, %244
  %252 = phi i32 [ %245, %244 ], [ %250, %246 ]
  br i1 %189, label %258, label %253

253:                                              ; preds = %251
  %254 = getelementptr inbounds nuw i8, ptr %194, i64 320
  %255 = load i32, ptr %254, align 4, !tbaa !9
  %256 = icmp eq i32 %255, 0
  %257 = select i1 %256, i32 %252, i32 1
  br label %258

258:                                              ; preds = %253, %251
  %259 = phi i32 [ %252, %251 ], [ %257, %253 ]
  br i1 %190, label %265, label %260

260:                                              ; preds = %258
  %261 = getelementptr inbounds nuw i8, ptr %194, i64 360
  %262 = load i32, ptr %261, align 4, !tbaa !9
  %263 = icmp eq i32 %262, 0
  %264 = select i1 %263, i32 %259, i32 1
  br label %265

265:                                              ; preds = %260, %258
  %266 = phi i32 [ %259, %258 ], [ %264, %260 ]
  %267 = add nsw i32 %266, %193
  %268 = add nuw nsw i64 %192, 1
  %269 = icmp eq i64 %268, 10
  br i1 %269, label %195, label %191, !llvm.loop !14

270:                                              ; preds = %195
  %271 = sext i32 %267 to i64
  %272 = shl nsw i64 %271, 2
  %273 = shl nsw i64 %271, 1
  %274 = add nsw i64 %273, -120
  %275 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str, i32 noundef %170, i32 noundef %267, i64 noundef %272, i64 noundef %273, i64 noundef %273, i64 noundef 120, i64 noundef %274)
  %276 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.1, double noundef 6.000000e+01)
  %277 = icmp sgt i32 %0, 2
  br i1 %277, label %278, label %444

278:                                              ; preds = %270
  %279 = getelementptr inbounds nuw i8, ptr %1, i64 8
  %280 = load ptr, ptr %279, align 8, !tbaa !15
  %281 = tail call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %280, ptr noundef nonnull dereferenceable(7) @.str.2) #5
  %282 = icmp eq i32 %281, 0
  br i1 %282, label %283, label %444

283:                                              ; preds = %278
  %284 = getelementptr inbounds nuw i8, ptr %1, i64 16
  %285 = load ptr, ptr %284, align 8, !tbaa !15
  %286 = tail call noalias ptr @fopen(ptr noundef %285, ptr noundef nonnull @.str.3)
  %287 = tail call i64 @fwrite(ptr nonnull @.str.4, i64 56, i64 1, ptr %286)
  br label %288

288:                                              ; preds = %283, %313
  %289 = phi i64 [ 0, %283 ], [ %292, %313 ]
  %290 = phi i32 [ 0, %283 ], [ %439, %313 ]
  %291 = getelementptr inbounds nuw [40 x i8], ptr @A, i64 %289
  %292 = add nuw nsw i64 %289, 1
  %293 = icmp eq i64 %292, 10
  %294 = trunc nuw nsw i64 %292 to i32
  %295 = select i1 %293, i32 0, i32 %294
  %296 = zext nneg i32 %295 to i64
  %297 = getelementptr inbounds nuw [40 x i8], ptr @A, i64 %296
  %298 = getelementptr inbounds nuw i8, ptr %291, i64 4
  %299 = getelementptr inbounds nuw i8, ptr %291, i64 8
  %300 = getelementptr inbounds nuw i8, ptr %291, i64 12
  %301 = getelementptr inbounds nuw i8, ptr %291, i64 16
  %302 = getelementptr inbounds nuw i8, ptr %291, i64 20
  %303 = getelementptr inbounds nuw i8, ptr %291, i64 24
  %304 = getelementptr inbounds nuw i8, ptr %291, i64 28
  %305 = getelementptr inbounds nuw i8, ptr %291, i64 32
  %306 = getelementptr inbounds nuw i8, ptr %291, i64 36
  %307 = trunc nuw nsw i64 %289 to i32
  br label %316

308:                                              ; preds = %313
  %309 = tail call i64 @fwrite(ptr nonnull @.str.6, i64 3, i64 1, ptr %286)
  %310 = tail call i64 @fwrite(ptr nonnull @.str.7, i64 42, i64 1, ptr %286)
  %311 = tail call i32 @fclose(ptr noundef %286)
  %312 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.8, i32 noundef %439)
  br label %444

313:                                              ; preds = %438
  %314 = icmp samesign ult i64 %289, 9
  %315 = select i1 %314, i1 %442, i1 false
  br i1 %315, label %288, label %308, !llvm.loop !18

316:                                              ; preds = %288, %438
  %317 = phi i64 [ 0, %288 ], [ %440, %438 ]
  %318 = phi i32 [ %290, %288 ], [ %439, %438 ]
  %319 = getelementptr inbounds nuw [4 x i8], ptr %291, i64 %317
  %320 = load i32, ptr %319, align 4, !tbaa !9
  %321 = icmp eq i32 %320, 0
  br i1 %321, label %438, label %322

322:                                              ; preds = %316
  %323 = getelementptr inbounds nuw [40 x i8], ptr @S, i64 %317
  %324 = getelementptr inbounds nuw [4 x i8], ptr %323, i64 %289
  %325 = load i32, ptr %324, align 4, !tbaa !9
  %326 = icmp eq i32 %325, 0
  br i1 %326, label %438, label %327

327:                                              ; preds = %322
  %328 = getelementptr inbounds nuw [4 x i8], ptr %297, i64 %317
  %329 = load i32, ptr %328, align 4, !tbaa !9
  %330 = icmp eq i32 %329, 0
  br i1 %330, label %438, label %331

331:                                              ; preds = %327
  %332 = getelementptr inbounds nuw [4 x i8], ptr %323, i64 %296
  %333 = load i32, ptr %332, align 4, !tbaa !9
  %334 = icmp eq i32 %333, 0
  br i1 %334, label %438, label %335

335:                                              ; preds = %331
  %336 = getelementptr inbounds nuw [4 x i8], ptr @S, i64 %317
  %337 = load i32, ptr %291, align 8, !tbaa !9
  %338 = icmp eq i32 %337, 0
  br i1 %338, label %343, label %339

339:                                              ; preds = %335
  %340 = load i32, ptr %336, align 4, !tbaa !9
  %341 = icmp eq i32 %340, 0
  %342 = sext i1 %341 to i32
  br label %343

343:                                              ; preds = %339, %335
  %344 = phi i1 [ true, %335 ], [ %341, %339 ]
  %345 = phi i32 [ -1, %335 ], [ %342, %339 ]
  %346 = load i32, ptr %298, align 4, !tbaa !9
  %347 = icmp eq i32 %346, 0
  br i1 %347, label %354, label %348

348:                                              ; preds = %343
  %349 = getelementptr inbounds nuw i8, ptr %336, i64 40
  %350 = load i32, ptr %349, align 4, !tbaa !9
  %351 = icmp eq i32 %350, 0
  %352 = or i1 %351, %344
  %353 = select i1 %351, i32 %345, i32 1
  br i1 %352, label %354, label %434

354:                                              ; preds = %348, %343
  %355 = phi i32 [ %345, %343 ], [ %353, %348 ]
  %356 = load i32, ptr %299, align 8, !tbaa !9
  %357 = icmp eq i32 %356, 0
  br i1 %357, label %364, label %358

358:                                              ; preds = %354
  %359 = getelementptr inbounds nuw i8, ptr %336, i64 80
  %360 = load i32, ptr %359, align 4, !tbaa !9
  %361 = icmp eq i32 %360, 0
  br i1 %361, label %364, label %362

362:                                              ; preds = %358
  %363 = icmp slt i32 %355, 0
  br i1 %363, label %364, label %434

364:                                              ; preds = %362, %358, %354
  %365 = phi i32 [ %355, %354 ], [ %355, %358 ], [ 2, %362 ]
  %366 = load i32, ptr %300, align 4, !tbaa !9
  %367 = icmp eq i32 %366, 0
  br i1 %367, label %374, label %368

368:                                              ; preds = %364
  %369 = getelementptr inbounds nuw i8, ptr %336, i64 120
  %370 = load i32, ptr %369, align 4, !tbaa !9
  %371 = icmp eq i32 %370, 0
  br i1 %371, label %374, label %372

372:                                              ; preds = %368
  %373 = icmp slt i32 %365, 0
  br i1 %373, label %374, label %434

374:                                              ; preds = %372, %368, %364
  %375 = phi i32 [ %365, %364 ], [ %365, %368 ], [ 3, %372 ]
  %376 = load i32, ptr %301, align 8, !tbaa !9
  %377 = icmp eq i32 %376, 0
  br i1 %377, label %384, label %378

378:                                              ; preds = %374
  %379 = getelementptr inbounds nuw i8, ptr %336, i64 160
  %380 = load i32, ptr %379, align 4, !tbaa !9
  %381 = icmp eq i32 %380, 0
  br i1 %381, label %384, label %382

382:                                              ; preds = %378
  %383 = icmp slt i32 %375, 0
  br i1 %383, label %384, label %434

384:                                              ; preds = %382, %378, %374
  %385 = phi i32 [ %375, %374 ], [ %375, %378 ], [ 4, %382 ]
  %386 = load i32, ptr %302, align 4, !tbaa !9
  %387 = icmp eq i32 %386, 0
  br i1 %387, label %394, label %388

388:                                              ; preds = %384
  %389 = getelementptr inbounds nuw i8, ptr %336, i64 200
  %390 = load i32, ptr %389, align 4, !tbaa !9
  %391 = icmp eq i32 %390, 0
  br i1 %391, label %394, label %392

392:                                              ; preds = %388
  %393 = icmp slt i32 %385, 0
  br i1 %393, label %394, label %434

394:                                              ; preds = %392, %388, %384
  %395 = phi i32 [ %385, %384 ], [ %385, %388 ], [ 5, %392 ]
  %396 = load i32, ptr %303, align 8, !tbaa !9
  %397 = icmp eq i32 %396, 0
  br i1 %397, label %404, label %398

398:                                              ; preds = %394
  %399 = getelementptr inbounds nuw i8, ptr %336, i64 240
  %400 = load i32, ptr %399, align 4, !tbaa !9
  %401 = icmp eq i32 %400, 0
  br i1 %401, label %404, label %402

402:                                              ; preds = %398
  %403 = icmp slt i32 %395, 0
  br i1 %403, label %404, label %434

404:                                              ; preds = %402, %398, %394
  %405 = phi i32 [ %395, %394 ], [ %395, %398 ], [ 6, %402 ]
  %406 = load i32, ptr %304, align 4, !tbaa !9
  %407 = icmp eq i32 %406, 0
  br i1 %407, label %414, label %408

408:                                              ; preds = %404
  %409 = getelementptr inbounds nuw i8, ptr %336, i64 280
  %410 = load i32, ptr %409, align 4, !tbaa !9
  %411 = icmp eq i32 %410, 0
  br i1 %411, label %414, label %412

412:                                              ; preds = %408
  %413 = icmp slt i32 %405, 0
  br i1 %413, label %414, label %434

414:                                              ; preds = %412, %408, %404
  %415 = phi i32 [ %405, %404 ], [ %405, %408 ], [ 7, %412 ]
  %416 = load i32, ptr %305, align 8, !tbaa !9
  %417 = icmp eq i32 %416, 0
  br i1 %417, label %424, label %418

418:                                              ; preds = %414
  %419 = getelementptr inbounds nuw i8, ptr %336, i64 320
  %420 = load i32, ptr %419, align 4, !tbaa !9
  %421 = icmp eq i32 %420, 0
  br i1 %421, label %424, label %422

422:                                              ; preds = %418
  %423 = icmp slt i32 %415, 0
  br i1 %423, label %424, label %434

424:                                              ; preds = %422, %418, %414
  %425 = phi i32 [ %415, %414 ], [ %415, %418 ], [ 8, %422 ]
  %426 = load i32, ptr %306, align 4, !tbaa !9
  %427 = icmp eq i32 %426, 0
  br i1 %427, label %438, label %428

428:                                              ; preds = %424
  %429 = getelementptr inbounds nuw i8, ptr %336, i64 360
  %430 = load i32, ptr %429, align 4, !tbaa !9
  %431 = icmp eq i32 %430, 0
  %432 = icmp slt i32 %425, 0
  %433 = select i1 %431, i1 true, i1 %432
  br i1 %433, label %438, label %434

434:                                              ; preds = %428, %348, %422, %412, %402, %392, %382, %372, %362
  %435 = trunc nuw nsw i64 %317 to i32
  %436 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %286, ptr noundef nonnull @.str.5, i32 noundef %307, i32 noundef %435, i32 noundef %295, i32 noundef %435) #6
  %437 = add nsw i32 %318, 1
  br label %438

438:                                              ; preds = %424, %428, %331, %327, %434, %316, %322
  %439 = phi i32 [ %318, %316 ], [ %318, %322 ], [ %318, %327 ], [ %318, %331 ], [ %437, %434 ], [ %318, %424 ], [ %318, %428 ]
  %440 = add nuw nsw i64 %317, 1
  %441 = icmp samesign ult i64 %317, 9
  %442 = icmp slt i32 %439, 20
  %443 = select i1 %441, i1 %442, i1 false
  br i1 %443, label %316, label %313, !llvm.loop !19

444:                                              ; preds = %308, %278, %270
  %445 = icmp sgt i32 %267, 60
  %446 = select i1 %445, ptr @.str.10, ptr @.str.11
  %447 = tail call i32 @puts(ptr nonnull dereferenceable(1) %446)
  ret i32 0
}

; Function Attrs: nofree nounwind
declare noundef i32 @printf(ptr noundef readonly captures(none), ...) local_unnamed_addr #1

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read)
declare i32 @strcmp(ptr noundef captures(none), ptr noundef captures(none)) local_unnamed_addr #2

; Function Attrs: nofree nounwind
declare noalias noundef ptr @fopen(ptr noundef readonly captures(none), ptr noundef readonly captures(none)) local_unnamed_addr #1

; Function Attrs: nofree nounwind
declare noundef i32 @fprintf(ptr noundef captures(none), ptr noundef readonly captures(none), ...) local_unnamed_addr #1

; Function Attrs: nofree nounwind
declare noundef i32 @fclose(ptr noundef captures(none)) local_unnamed_addr #1

; Function Attrs: nofree nounwind
declare noundef i64 @fwrite(ptr noundef readonly captures(none), i64 noundef, i64 noundef, ptr noundef captures(none)) local_unnamed_addr #3

; Function Attrs: nofree nounwind
declare noundef i32 @puts(ptr noundef readonly captures(none)) local_unnamed_addr #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.vector.reduce.add.v8i32(<8 x i32>) #4

attributes #0 = { nofree nounwind sspstrong uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nofree nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nofree nounwind }
attributes #4 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #5 = { nounwind willreturn memory(read) }
attributes #6 = { nounwind }

!llvm.module.flags = !{!0, !1, !2}
!llvm.ident = !{!3}
!llvm.errno.tbaa = !{!4}

!0 = !{i32 8, !"PIC Level", i32 2}
!1 = !{i32 7, !"PIE Level", i32 2}
!2 = !{i32 7, !"uwtable", i32 2}
!3 = !{!"clang version 23.1.5"}
!4 = !{!5, !6, i64 0}
!5 = !{!"__libc_errno", !6, i64 0}
!6 = !{!"int", !7, i64 0}
!7 = !{!"omnipotent char", !8, i64 0}
!8 = !{!"Simple C/C++ TBAA"}
!9 = !{!6, !6, i64 0}
!10 = distinct !{!10, !11}
!11 = !{!"llvm.loop.mustprogress"}
!12 = distinct !{!12, !11}
!13 = distinct !{!13, !11}
!14 = distinct !{!14, !11}
!15 = !{!16, !16, i64 0}
!16 = !{!"p1 omnipotent char", !17, i64 0}
!17 = !{!"any pointer", !7, i64 0}
!18 = distinct !{!18, !11}
!19 = distinct !{!19, !11}
