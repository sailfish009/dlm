; ModuleID = 'src/schema.c'
source_filename = "src/schema.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@.str = private unnamed_addr constant [95 x i8] c"SCHEMA labels=assumed A_facts=%d R_facts=%d micro=%ld macro=%ld saved=%ld extract=%ld net=%ld\0A\00", align 1
@.str.1 = private unnamed_addr constant [54 x i8] c"SCHEMA breakeven_facts=%.1f (extract/saved_per_fact)\0A\00", align 1
@.str.2 = private unnamed_addr constant [105 x i8] c"SCHEMA-OPS labels=measured unit=optest deriveA_ops=%ld countR_ops=%ld extract_ops=%ld au_pairs=%d nr=%d\0A\00", align 1
@g_deriveA_ops = internal unnamed_addr global i64 0, align 8
@g_countR_ops = internal unnamed_addr global i64 0, align 8
@g_extract_ops = internal unnamed_addr global i64 0, align 8
@npairs_sel = internal unnamed_addr global i32 0, align 4
@.str.3 = private unnamed_addr constant [7 x i8] c"--emit\00", align 1
@.str.4 = private unnamed_addr constant [2 x i8] c"w\00", align 1
@.str.5 = private unnamed_addr constant [57 x i8] c";; \EC\9E\90\EB\8F\99 \EC\83\9D\EC\84\B1: schema.c --emit\0A(define au-pairs (list\00", align 1
@.str.6 = private unnamed_addr constant [54 x i8] c" (list (list (quote R) %d %d) (list (quote R) %d %d))\00", align 1
@pair_x = internal unnamed_addr global [20 x i32] zeroinitializer, align 16
@pair_z = internal unnamed_addr global [20 x i32] zeroinitializer, align 16
@pair_x2 = internal unnamed_addr global [20 x i32] zeroinitializer, align 16
@.str.7 = private unnamed_addr constant [4 x i8] c"))\0A\00", align 1
@.str.8 = private unnamed_addr constant [43 x i8] c"(define au-expect (list (quote R) -1 -2))\0A\00", align 1
@.str.9 = private unnamed_addr constant [22 x i8] c"SCHEMA-EMIT pairs=%d\0A\00", align 1
@.str.11 = private unnamed_addr constant [14 x i8] c"SCHEMA-C-PASS\00", align 1
@.str.12 = private unnamed_addr constant [13 x i8] c"SCHEMA-C-NEG\00", align 1
@P = internal unnamed_addr global [10 x [10 x i32]] zeroinitializer, align 16
@Q = internal unnamed_addr global [10 x [10 x i32]] zeroinitializer, align 16
@S = internal unnamed_addr global [10 x [10 x i32]] zeroinitializer, align 16
@A = internal unnamed_addr global [10 x [10 x i32]] zeroinitializer, align 32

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
  %3 = load i64, ptr @g_deriveA_ops, align 8, !tbaa !10
  br label %4

4:                                                ; preds = %27, %2
  %5 = phi i64 [ 0, %2 ], [ %28, %27 ]
  %6 = getelementptr inbounds nuw [40 x i8], ptr @P, i64 %5
  %7 = getelementptr inbounds nuw [40 x i8], ptr @A, i64 %5
  %8 = load i32, ptr %6, align 8, !tbaa !9
  %9 = icmp eq i32 %8, 0
  %10 = getelementptr inbounds nuw i8, ptr %6, i64 4
  %11 = load i32, ptr %10, align 4, !tbaa !9
  %12 = icmp eq i32 %11, 0
  %13 = getelementptr inbounds nuw i8, ptr %6, i64 8
  %14 = load <8 x i32>, ptr %13, align 8, !tbaa !9
  %15 = icmp eq <8 x i32> %14, zeroinitializer
  %16 = extractelement <8 x i1> %15, i64 0
  %17 = extractelement <8 x i1> %15, i64 1
  %18 = extractelement <8 x i1> %15, i64 2
  %19 = extractelement <8 x i1> %15, i64 3
  %20 = extractelement <8 x i1> %15, i64 4
  %21 = extractelement <8 x i1> %15, i64 5
  %22 = extractelement <8 x i1> %15, i64 6
  %23 = extractelement <8 x i1> %15, i64 7
  br label %24

24:                                               ; preds = %97, %4
  %25 = phi i64 [ 0, %4 ], [ %100, %97 ]
  %26 = getelementptr inbounds nuw [4 x i8], ptr @Q, i64 %25
  br i1 %9, label %34, label %30

27:                                               ; preds = %97
  %28 = add nuw nsw i64 %5, 1
  %29 = icmp eq i64 %28, 10
  br i1 %29, label %102, label %4, !llvm.loop !12

30:                                               ; preds = %24
  %31 = load i32, ptr %26, align 4, !tbaa !9
  %32 = icmp ne i32 %31, 0
  %33 = zext i1 %32 to i32
  br label %34

34:                                               ; preds = %30, %24
  %35 = phi i32 [ 0, %24 ], [ %33, %30 ]
  br i1 %12, label %41, label %36

36:                                               ; preds = %34
  %37 = getelementptr inbounds nuw i8, ptr %26, i64 40
  %38 = load i32, ptr %37, align 4, !tbaa !9
  %39 = icmp eq i32 %38, 0
  %40 = select i1 %39, i32 %35, i32 1
  br label %41

41:                                               ; preds = %36, %34
  %42 = phi i32 [ %35, %34 ], [ %40, %36 ]
  br i1 %16, label %48, label %43

43:                                               ; preds = %41
  %44 = getelementptr inbounds nuw i8, ptr %26, i64 80
  %45 = load i32, ptr %44, align 4, !tbaa !9
  %46 = icmp eq i32 %45, 0
  %47 = select i1 %46, i32 %42, i32 1
  br label %48

48:                                               ; preds = %43, %41
  %49 = phi i32 [ %42, %41 ], [ %47, %43 ]
  br i1 %17, label %55, label %50

50:                                               ; preds = %48
  %51 = getelementptr inbounds nuw i8, ptr %26, i64 120
  %52 = load i32, ptr %51, align 4, !tbaa !9
  %53 = icmp eq i32 %52, 0
  %54 = select i1 %53, i32 %49, i32 1
  br label %55

55:                                               ; preds = %50, %48
  %56 = phi i32 [ %49, %48 ], [ %54, %50 ]
  br i1 %18, label %62, label %57

57:                                               ; preds = %55
  %58 = getelementptr inbounds nuw i8, ptr %26, i64 160
  %59 = load i32, ptr %58, align 4, !tbaa !9
  %60 = icmp eq i32 %59, 0
  %61 = select i1 %60, i32 %56, i32 1
  br label %62

62:                                               ; preds = %57, %55
  %63 = phi i32 [ %56, %55 ], [ %61, %57 ]
  br i1 %19, label %69, label %64

64:                                               ; preds = %62
  %65 = getelementptr inbounds nuw i8, ptr %26, i64 200
  %66 = load i32, ptr %65, align 4, !tbaa !9
  %67 = icmp eq i32 %66, 0
  %68 = select i1 %67, i32 %63, i32 1
  br label %69

69:                                               ; preds = %64, %62
  %70 = phi i32 [ %63, %62 ], [ %68, %64 ]
  br i1 %20, label %76, label %71

71:                                               ; preds = %69
  %72 = getelementptr inbounds nuw i8, ptr %26, i64 240
  %73 = load i32, ptr %72, align 4, !tbaa !9
  %74 = icmp eq i32 %73, 0
  %75 = select i1 %74, i32 %70, i32 1
  br label %76

76:                                               ; preds = %71, %69
  %77 = phi i32 [ %70, %69 ], [ %75, %71 ]
  br i1 %21, label %83, label %78

78:                                               ; preds = %76
  %79 = getelementptr inbounds nuw i8, ptr %26, i64 280
  %80 = load i32, ptr %79, align 4, !tbaa !9
  %81 = icmp eq i32 %80, 0
  %82 = select i1 %81, i32 %77, i32 1
  br label %83

83:                                               ; preds = %78, %76
  %84 = phi i32 [ %77, %76 ], [ %82, %78 ]
  br i1 %22, label %90, label %85

85:                                               ; preds = %83
  %86 = getelementptr inbounds nuw i8, ptr %26, i64 320
  %87 = load i32, ptr %86, align 4, !tbaa !9
  %88 = icmp eq i32 %87, 0
  %89 = select i1 %88, i32 %84, i32 1
  br label %90

90:                                               ; preds = %85, %83
  %91 = phi i32 [ %84, %83 ], [ %89, %85 ]
  br i1 %23, label %97, label %92

92:                                               ; preds = %90
  %93 = getelementptr inbounds nuw i8, ptr %26, i64 360
  %94 = load i32, ptr %93, align 4, !tbaa !9
  %95 = icmp eq i32 %94, 0
  %96 = select i1 %95, i32 %91, i32 1
  br label %97

97:                                               ; preds = %92, %90
  %98 = phi i32 [ %91, %90 ], [ %96, %92 ]
  %99 = getelementptr inbounds nuw [4 x i8], ptr %7, i64 %25
  store i32 %98, ptr %99, align 4, !tbaa !9
  %100 = add nuw nsw i64 %25, 1
  %101 = icmp eq i64 %100, 10
  br i1 %101, label %27, label %24, !llvm.loop !14

102:                                              ; preds = %27
  %103 = add i64 %3, 2000
  store i64 %103, ptr @g_deriveA_ops, align 8, !tbaa !10
  %104 = load <8 x i32>, ptr @A, align 32, !tbaa !9
  %105 = load i32, ptr getelementptr inbounds nuw (i8, ptr @A, i64 32), align 32, !tbaa !9
  %106 = load i32, ptr getelementptr inbounds nuw (i8, ptr @A, i64 36), align 4, !tbaa !9
  %107 = tail call i32 @llvm.vector.reduce.add.v8i32(<8 x i32> %104)
  %108 = add i32 %107, %105
  %109 = add i32 %108, %106
  %110 = load <8 x i32>, ptr getelementptr inbounds nuw (i8, ptr @A, i64 40), align 8, !tbaa !9
  %111 = load i32, ptr getelementptr inbounds nuw (i8, ptr @A, i64 72), align 8, !tbaa !9
  %112 = load i32, ptr getelementptr inbounds nuw (i8, ptr @A, i64 76), align 4, !tbaa !9
  %113 = tail call i32 @llvm.vector.reduce.add.v8i32(<8 x i32> %110)
  %114 = add i32 %113, %111
  %115 = add i32 %112, %109
  %116 = add i32 %114, %115
  %117 = load <8 x i32>, ptr getelementptr inbounds nuw (i8, ptr @A, i64 80), align 16, !tbaa !9
  %118 = load i32, ptr getelementptr inbounds nuw (i8, ptr @A, i64 112), align 16, !tbaa !9
  %119 = load i32, ptr getelementptr inbounds nuw (i8, ptr @A, i64 116), align 4, !tbaa !9
  %120 = tail call i32 @llvm.vector.reduce.add.v8i32(<8 x i32> %117)
  %121 = add i32 %120, %118
  %122 = add i32 %119, %116
  %123 = add i32 %121, %122
  %124 = load <8 x i32>, ptr getelementptr inbounds nuw (i8, ptr @A, i64 120), align 8, !tbaa !9
  %125 = load i32, ptr getelementptr inbounds nuw (i8, ptr @A, i64 152), align 8, !tbaa !9
  %126 = load i32, ptr getelementptr inbounds nuw (i8, ptr @A, i64 156), align 4, !tbaa !9
  %127 = tail call i32 @llvm.vector.reduce.add.v8i32(<8 x i32> %124)
  %128 = add i32 %127, %125
  %129 = add i32 %126, %123
  %130 = add i32 %128, %129
  %131 = load <8 x i32>, ptr getelementptr inbounds nuw (i8, ptr @A, i64 160), align 32, !tbaa !9
  %132 = load i32, ptr getelementptr inbounds nuw (i8, ptr @A, i64 192), align 32, !tbaa !9
  %133 = load i32, ptr getelementptr inbounds nuw (i8, ptr @A, i64 196), align 4, !tbaa !9
  %134 = tail call i32 @llvm.vector.reduce.add.v8i32(<8 x i32> %131)
  %135 = add i32 %134, %132
  %136 = add i32 %133, %130
  %137 = add i32 %135, %136
  %138 = load <8 x i32>, ptr getelementptr inbounds nuw (i8, ptr @A, i64 200), align 8, !tbaa !9
  %139 = load i32, ptr getelementptr inbounds nuw (i8, ptr @A, i64 232), align 8, !tbaa !9
  %140 = load i32, ptr getelementptr inbounds nuw (i8, ptr @A, i64 236), align 4, !tbaa !9
  %141 = tail call i32 @llvm.vector.reduce.add.v8i32(<8 x i32> %138)
  %142 = add i32 %141, %139
  %143 = add i32 %140, %137
  %144 = add i32 %142, %143
  %145 = load <8 x i32>, ptr getelementptr inbounds nuw (i8, ptr @A, i64 240), align 16, !tbaa !9
  %146 = load i32, ptr getelementptr inbounds nuw (i8, ptr @A, i64 272), align 16, !tbaa !9
  %147 = load i32, ptr getelementptr inbounds nuw (i8, ptr @A, i64 276), align 4, !tbaa !9
  %148 = tail call i32 @llvm.vector.reduce.add.v8i32(<8 x i32> %145)
  %149 = add i32 %148, %146
  %150 = add i32 %147, %144
  %151 = add i32 %149, %150
  %152 = load <8 x i32>, ptr getelementptr inbounds nuw (i8, ptr @A, i64 280), align 8, !tbaa !9
  %153 = load i32, ptr getelementptr inbounds nuw (i8, ptr @A, i64 312), align 8, !tbaa !9
  %154 = load i32, ptr getelementptr inbounds nuw (i8, ptr @A, i64 316), align 4, !tbaa !9
  %155 = tail call i32 @llvm.vector.reduce.add.v8i32(<8 x i32> %152)
  %156 = add i32 %155, %153
  %157 = add i32 %154, %151
  %158 = add i32 %156, %157
  %159 = load <8 x i32>, ptr getelementptr inbounds nuw (i8, ptr @A, i64 320), align 32, !tbaa !9
  %160 = load i32, ptr getelementptr inbounds nuw (i8, ptr @A, i64 352), align 32, !tbaa !9
  %161 = load i32, ptr getelementptr inbounds nuw (i8, ptr @A, i64 356), align 4, !tbaa !9
  %162 = tail call i32 @llvm.vector.reduce.add.v8i32(<8 x i32> %159)
  %163 = add i32 %162, %160
  %164 = add i32 %161, %158
  %165 = add i32 %163, %164
  %166 = load <8 x i32>, ptr getelementptr inbounds nuw (i8, ptr @A, i64 360), align 8, !tbaa !9
  %167 = load i32, ptr getelementptr inbounds nuw (i8, ptr @A, i64 392), align 8, !tbaa !9
  %168 = load i32, ptr getelementptr inbounds nuw (i8, ptr @A, i64 396), align 4, !tbaa !9
  %169 = tail call i32 @llvm.vector.reduce.add.v8i32(<8 x i32> %166)
  %170 = add i32 %169, %167
  %171 = add i32 %168, %165
  %172 = add i32 %170, %171
  %173 = load i64, ptr @g_countR_ops, align 8, !tbaa !10
  br label %174

174:                                              ; preds = %198, %102
  %175 = phi i64 [ 0, %102 ], [ %199, %198 ]
  %176 = phi i32 [ 0, %102 ], [ %270, %198 ]
  %177 = getelementptr inbounds nuw [40 x i8], ptr @A, i64 %175
  %178 = load i32, ptr %177, align 8, !tbaa !9
  %179 = icmp eq i32 %178, 0
  %180 = getelementptr inbounds nuw i8, ptr %177, i64 4
  %181 = load i32, ptr %180, align 4, !tbaa !9
  %182 = icmp eq i32 %181, 0
  %183 = getelementptr inbounds nuw i8, ptr %177, i64 8
  %184 = load <8 x i32>, ptr %183, align 8, !tbaa !9
  %185 = icmp eq <8 x i32> %184, zeroinitializer
  %186 = extractelement <8 x i1> %185, i64 0
  %187 = extractelement <8 x i1> %185, i64 1
  %188 = extractelement <8 x i1> %185, i64 2
  %189 = extractelement <8 x i1> %185, i64 3
  %190 = extractelement <8 x i1> %185, i64 4
  %191 = extractelement <8 x i1> %185, i64 5
  %192 = extractelement <8 x i1> %185, i64 6
  %193 = extractelement <8 x i1> %185, i64 7
  br label %194

194:                                              ; preds = %268, %174
  %195 = phi i64 [ 0, %174 ], [ %271, %268 ]
  %196 = phi i32 [ %176, %174 ], [ %270, %268 ]
  %197 = getelementptr inbounds nuw [4 x i8], ptr @S, i64 %195
  br i1 %179, label %205, label %201

198:                                              ; preds = %268
  %199 = add nuw nsw i64 %175, 1
  %200 = icmp eq i64 %199, 10
  br i1 %200, label %273, label %174, !llvm.loop !15

201:                                              ; preds = %194
  %202 = load i32, ptr %197, align 4, !tbaa !9
  %203 = icmp ne i32 %202, 0
  %204 = zext i1 %203 to i32
  br label %205

205:                                              ; preds = %201, %194
  %206 = phi i32 [ 0, %194 ], [ %204, %201 ]
  br i1 %182, label %212, label %207

207:                                              ; preds = %205
  %208 = getelementptr inbounds nuw i8, ptr %197, i64 40
  %209 = load i32, ptr %208, align 4, !tbaa !9
  %210 = icmp eq i32 %209, 0
  %211 = select i1 %210, i32 %206, i32 1
  br label %212

212:                                              ; preds = %207, %205
  %213 = phi i32 [ %206, %205 ], [ %211, %207 ]
  br i1 %186, label %219, label %214

214:                                              ; preds = %212
  %215 = getelementptr inbounds nuw i8, ptr %197, i64 80
  %216 = load i32, ptr %215, align 4, !tbaa !9
  %217 = icmp eq i32 %216, 0
  %218 = select i1 %217, i32 %213, i32 1
  br label %219

219:                                              ; preds = %214, %212
  %220 = phi i32 [ %213, %212 ], [ %218, %214 ]
  br i1 %187, label %226, label %221

221:                                              ; preds = %219
  %222 = getelementptr inbounds nuw i8, ptr %197, i64 120
  %223 = load i32, ptr %222, align 4, !tbaa !9
  %224 = icmp eq i32 %223, 0
  %225 = select i1 %224, i32 %220, i32 1
  br label %226

226:                                              ; preds = %221, %219
  %227 = phi i32 [ %220, %219 ], [ %225, %221 ]
  br i1 %188, label %233, label %228

228:                                              ; preds = %226
  %229 = getelementptr inbounds nuw i8, ptr %197, i64 160
  %230 = load i32, ptr %229, align 4, !tbaa !9
  %231 = icmp eq i32 %230, 0
  %232 = select i1 %231, i32 %227, i32 1
  br label %233

233:                                              ; preds = %228, %226
  %234 = phi i32 [ %227, %226 ], [ %232, %228 ]
  br i1 %189, label %240, label %235

235:                                              ; preds = %233
  %236 = getelementptr inbounds nuw i8, ptr %197, i64 200
  %237 = load i32, ptr %236, align 4, !tbaa !9
  %238 = icmp eq i32 %237, 0
  %239 = select i1 %238, i32 %234, i32 1
  br label %240

240:                                              ; preds = %235, %233
  %241 = phi i32 [ %234, %233 ], [ %239, %235 ]
  br i1 %190, label %247, label %242

242:                                              ; preds = %240
  %243 = getelementptr inbounds nuw i8, ptr %197, i64 240
  %244 = load i32, ptr %243, align 4, !tbaa !9
  %245 = icmp eq i32 %244, 0
  %246 = select i1 %245, i32 %241, i32 1
  br label %247

247:                                              ; preds = %242, %240
  %248 = phi i32 [ %241, %240 ], [ %246, %242 ]
  br i1 %191, label %254, label %249

249:                                              ; preds = %247
  %250 = getelementptr inbounds nuw i8, ptr %197, i64 280
  %251 = load i32, ptr %250, align 4, !tbaa !9
  %252 = icmp eq i32 %251, 0
  %253 = select i1 %252, i32 %248, i32 1
  br label %254

254:                                              ; preds = %249, %247
  %255 = phi i32 [ %248, %247 ], [ %253, %249 ]
  br i1 %192, label %261, label %256

256:                                              ; preds = %254
  %257 = getelementptr inbounds nuw i8, ptr %197, i64 320
  %258 = load i32, ptr %257, align 4, !tbaa !9
  %259 = icmp eq i32 %258, 0
  %260 = select i1 %259, i32 %255, i32 1
  br label %261

261:                                              ; preds = %256, %254
  %262 = phi i32 [ %255, %254 ], [ %260, %256 ]
  br i1 %193, label %268, label %263

263:                                              ; preds = %261
  %264 = getelementptr inbounds nuw i8, ptr %197, i64 360
  %265 = load i32, ptr %264, align 4, !tbaa !9
  %266 = icmp eq i32 %265, 0
  %267 = select i1 %266, i32 %262, i32 1
  br label %268

268:                                              ; preds = %263, %261
  %269 = phi i32 [ %262, %261 ], [ %267, %263 ]
  %270 = add nsw i32 %269, %196
  %271 = add nuw nsw i64 %195, 1
  %272 = icmp eq i64 %271, 10
  br i1 %272, label %198, label %194, !llvm.loop !16

273:                                              ; preds = %198
  %274 = add i64 %173, 2000
  store i64 %274, ptr @g_countR_ops, align 8, !tbaa !10
  store i32 0, ptr @npairs_sel, align 4, !tbaa !9
  %275 = load i64, ptr @g_extract_ops, align 8
  br label %276

276:                                              ; preds = %297, %273
  %277 = phi i64 [ 0, %273 ], [ %281, %297 ]
  %278 = phi i32 [ 0, %273 ], [ %441, %297 ]
  %279 = phi i64 [ %275, %273 ], [ %442, %297 ]
  %280 = getelementptr inbounds nuw [40 x i8], ptr @A, i64 %277
  %281 = add nuw nsw i64 %277, 1
  %282 = icmp eq i64 %281, 10
  %283 = trunc nuw nsw i64 %281 to i32
  %284 = select i1 %282, i32 0, i32 %283
  %285 = zext nneg i32 %284 to i64
  %286 = getelementptr inbounds nuw [40 x i8], ptr @A, i64 %285
  %287 = getelementptr inbounds nuw i8, ptr %280, i64 4
  %288 = getelementptr inbounds nuw i8, ptr %280, i64 8
  %289 = getelementptr inbounds nuw i8, ptr %280, i64 12
  %290 = getelementptr inbounds nuw i8, ptr %280, i64 16
  %291 = getelementptr inbounds nuw i8, ptr %280, i64 20
  %292 = getelementptr inbounds nuw i8, ptr %280, i64 24
  %293 = getelementptr inbounds nuw i8, ptr %280, i64 28
  %294 = getelementptr inbounds nuw i8, ptr %280, i64 32
  %295 = getelementptr inbounds nuw i8, ptr %280, i64 36
  %296 = trunc nuw nsw i64 %277 to i32
  br label %301

297:                                              ; preds = %440
  %298 = icmp samesign ult i64 %277, 9
  %299 = icmp slt i32 %441, 20
  %300 = select i1 %298, i1 %299, i1 false
  br i1 %300, label %276, label %448, !llvm.loop !17

301:                                              ; preds = %440, %276
  %302 = phi i64 [ 0, %276 ], [ %444, %440 ]
  %303 = phi i32 [ %278, %276 ], [ %441, %440 ]
  %304 = phi i32 [ %278, %276 ], [ %443, %440 ]
  %305 = phi i64 [ %279, %276 ], [ %442, %440 ]
  %306 = add nsw i64 %305, 2
  %307 = getelementptr inbounds nuw [4 x i8], ptr %280, i64 %302
  %308 = load i32, ptr %307, align 4, !tbaa !9
  %309 = icmp eq i32 %308, 0
  br i1 %309, label %440, label %310

310:                                              ; preds = %301
  %311 = getelementptr inbounds nuw [40 x i8], ptr @S, i64 %302
  %312 = getelementptr inbounds nuw [4 x i8], ptr %311, i64 %277
  %313 = load i32, ptr %312, align 4, !tbaa !9
  %314 = icmp eq i32 %313, 0
  br i1 %314, label %440, label %315

315:                                              ; preds = %310
  %316 = add nsw i64 %305, 4
  %317 = getelementptr inbounds nuw [4 x i8], ptr %286, i64 %302
  %318 = load i32, ptr %317, align 4, !tbaa !9
  %319 = icmp eq i32 %318, 0
  br i1 %319, label %440, label %320

320:                                              ; preds = %315
  %321 = getelementptr inbounds nuw [4 x i8], ptr %311, i64 %285
  %322 = load i32, ptr %321, align 4, !tbaa !9
  %323 = icmp eq i32 %322, 0
  br i1 %323, label %440, label %324

324:                                              ; preds = %320
  %325 = getelementptr inbounds nuw [4 x i8], ptr @S, i64 %302
  %326 = add i64 %305, 24
  %327 = load i32, ptr %280, align 8, !tbaa !9
  %328 = icmp eq i32 %327, 0
  br i1 %328, label %333, label %329

329:                                              ; preds = %324
  %330 = load i32, ptr %325, align 4, !tbaa !9
  %331 = icmp eq i32 %330, 0
  %332 = sext i1 %331 to i32
  br label %333

333:                                              ; preds = %329, %324
  %334 = phi i1 [ true, %324 ], [ %331, %329 ]
  %335 = phi i32 [ -1, %324 ], [ %332, %329 ]
  %336 = load i32, ptr %287, align 4, !tbaa !9
  %337 = icmp eq i32 %336, 0
  br i1 %337, label %345, label %338

338:                                              ; preds = %333
  %339 = add nsw i64 %305, 8
  %340 = getelementptr inbounds nuw i8, ptr %325, i64 40
  %341 = load i32, ptr %340, align 4, !tbaa !9
  %342 = icmp eq i32 %341, 0
  %343 = or i1 %334, %342
  %344 = select i1 %342, i32 %335, i32 1
  br i1 %343, label %345, label %432

345:                                              ; preds = %338, %333
  %346 = phi i32 [ %335, %333 ], [ %344, %338 ]
  %347 = add nsw i64 %305, 10
  %348 = load i32, ptr %288, align 8, !tbaa !9
  %349 = icmp eq i32 %348, 0
  br i1 %349, label %356, label %350

350:                                              ; preds = %345
  %351 = getelementptr inbounds nuw i8, ptr %325, i64 80
  %352 = load i32, ptr %351, align 4, !tbaa !9
  %353 = icmp eq i32 %352, 0
  br i1 %353, label %356, label %354

354:                                              ; preds = %350
  %355 = icmp slt i32 %346, 0
  br i1 %355, label %356, label %432

356:                                              ; preds = %354, %350, %345
  %357 = phi i32 [ %346, %345 ], [ %346, %350 ], [ 2, %354 ]
  %358 = add nsw i64 %305, 12
  %359 = load i32, ptr %289, align 4, !tbaa !9
  %360 = icmp eq i32 %359, 0
  br i1 %360, label %367, label %361

361:                                              ; preds = %356
  %362 = getelementptr inbounds nuw i8, ptr %325, i64 120
  %363 = load i32, ptr %362, align 4, !tbaa !9
  %364 = icmp eq i32 %363, 0
  br i1 %364, label %367, label %365

365:                                              ; preds = %361
  %366 = icmp slt i32 %357, 0
  br i1 %366, label %367, label %432

367:                                              ; preds = %365, %361, %356
  %368 = phi i32 [ %357, %356 ], [ %357, %361 ], [ 3, %365 ]
  %369 = add nsw i64 %305, 14
  %370 = load i32, ptr %290, align 8, !tbaa !9
  %371 = icmp eq i32 %370, 0
  br i1 %371, label %378, label %372

372:                                              ; preds = %367
  %373 = getelementptr inbounds nuw i8, ptr %325, i64 160
  %374 = load i32, ptr %373, align 4, !tbaa !9
  %375 = icmp eq i32 %374, 0
  br i1 %375, label %378, label %376

376:                                              ; preds = %372
  %377 = icmp slt i32 %368, 0
  br i1 %377, label %378, label %432

378:                                              ; preds = %376, %372, %367
  %379 = phi i32 [ %368, %367 ], [ %368, %372 ], [ 4, %376 ]
  %380 = add nsw i64 %305, 16
  %381 = load i32, ptr %291, align 4, !tbaa !9
  %382 = icmp eq i32 %381, 0
  br i1 %382, label %389, label %383

383:                                              ; preds = %378
  %384 = getelementptr inbounds nuw i8, ptr %325, i64 200
  %385 = load i32, ptr %384, align 4, !tbaa !9
  %386 = icmp eq i32 %385, 0
  br i1 %386, label %389, label %387

387:                                              ; preds = %383
  %388 = icmp slt i32 %379, 0
  br i1 %388, label %389, label %432

389:                                              ; preds = %387, %383, %378
  %390 = phi i32 [ %379, %378 ], [ %379, %383 ], [ 5, %387 ]
  %391 = add nsw i64 %305, 18
  %392 = load i32, ptr %292, align 8, !tbaa !9
  %393 = icmp eq i32 %392, 0
  br i1 %393, label %400, label %394

394:                                              ; preds = %389
  %395 = getelementptr inbounds nuw i8, ptr %325, i64 240
  %396 = load i32, ptr %395, align 4, !tbaa !9
  %397 = icmp eq i32 %396, 0
  br i1 %397, label %400, label %398

398:                                              ; preds = %394
  %399 = icmp slt i32 %390, 0
  br i1 %399, label %400, label %432

400:                                              ; preds = %398, %394, %389
  %401 = phi i32 [ %390, %389 ], [ %390, %394 ], [ 6, %398 ]
  %402 = add nsw i64 %305, 20
  %403 = load i32, ptr %293, align 4, !tbaa !9
  %404 = icmp eq i32 %403, 0
  br i1 %404, label %411, label %405

405:                                              ; preds = %400
  %406 = getelementptr inbounds nuw i8, ptr %325, i64 280
  %407 = load i32, ptr %406, align 4, !tbaa !9
  %408 = icmp eq i32 %407, 0
  br i1 %408, label %411, label %409

409:                                              ; preds = %405
  %410 = icmp slt i32 %401, 0
  br i1 %410, label %411, label %432

411:                                              ; preds = %409, %405, %400
  %412 = phi i32 [ %401, %400 ], [ %401, %405 ], [ 7, %409 ]
  %413 = add nsw i64 %305, 22
  %414 = load i32, ptr %294, align 8, !tbaa !9
  %415 = icmp eq i32 %414, 0
  br i1 %415, label %422, label %416

416:                                              ; preds = %411
  %417 = getelementptr inbounds nuw i8, ptr %325, i64 320
  %418 = load i32, ptr %417, align 4, !tbaa !9
  %419 = icmp eq i32 %418, 0
  br i1 %419, label %422, label %420

420:                                              ; preds = %416
  %421 = icmp slt i32 %412, 0
  br i1 %421, label %422, label %432

422:                                              ; preds = %420, %416, %411
  %423 = phi i32 [ %412, %411 ], [ %412, %416 ], [ 8, %420 ]
  %424 = load i32, ptr %295, align 4, !tbaa !9
  %425 = icmp eq i32 %424, 0
  br i1 %425, label %440, label %426

426:                                              ; preds = %422
  %427 = getelementptr inbounds nuw i8, ptr %325, i64 360
  %428 = load i32, ptr %427, align 4, !tbaa !9
  %429 = icmp eq i32 %428, 0
  %430 = icmp slt i32 %423, 0
  %431 = select i1 %429, i1 true, i1 %430
  br i1 %431, label %440, label %432

432:                                              ; preds = %426, %420, %409, %398, %387, %376, %365, %354, %338
  %433 = phi i64 [ %326, %426 ], [ %339, %338 ], [ %347, %354 ], [ %358, %365 ], [ %369, %376 ], [ %380, %387 ], [ %391, %398 ], [ %402, %409 ], [ %413, %420 ]
  %434 = sext i32 %304 to i64
  %435 = getelementptr inbounds [4 x i8], ptr @pair_x, i64 %434
  store i32 %296, ptr %435, align 4, !tbaa !9
  %436 = getelementptr inbounds [4 x i8], ptr @pair_z, i64 %434
  %437 = trunc nuw nsw i64 %302 to i32
  store i32 %437, ptr %436, align 4, !tbaa !9
  %438 = getelementptr inbounds [4 x i8], ptr @pair_x2, i64 %434
  store i32 %284, ptr %438, align 4, !tbaa !9
  %439 = add nsw i32 %304, 1
  store i32 %439, ptr @npairs_sel, align 4, !tbaa !9
  br label %440

440:                                              ; preds = %432, %426, %422, %320, %315, %310, %301
  %441 = phi i32 [ %303, %310 ], [ %303, %320 ], [ %303, %315 ], [ %439, %432 ], [ %303, %301 ], [ %303, %422 ], [ %303, %426 ]
  %442 = phi i64 [ %306, %310 ], [ %316, %320 ], [ %316, %315 ], [ %433, %432 ], [ %306, %301 ], [ %326, %422 ], [ %326, %426 ]
  %443 = phi i32 [ %304, %310 ], [ %304, %320 ], [ %304, %315 ], [ %439, %432 ], [ %304, %301 ], [ %304, %422 ], [ %304, %426 ]
  %444 = add nuw nsw i64 %302, 1
  %445 = icmp samesign ult i64 %302, 9
  %446 = icmp slt i32 %443, 20
  %447 = select i1 %445, i1 %446, i1 false
  br i1 %447, label %301, label %297, !llvm.loop !18

448:                                              ; preds = %297
  store i64 %442, ptr @g_extract_ops, align 8, !tbaa !10
  %449 = sext i32 %270 to i64
  %450 = shl nsw i64 %449, 2
  %451 = shl nsw i64 %449, 1
  %452 = add nsw i64 %451, -120
  %453 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str, i32 noundef %172, i32 noundef %270, i64 noundef %450, i64 noundef %451, i64 noundef %451, i64 noundef 120, i64 noundef %452)
  %454 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.1, double noundef 6.000000e+01)
  %455 = load i64, ptr @g_deriveA_ops, align 8, !tbaa !10
  %456 = load i64, ptr @g_countR_ops, align 8, !tbaa !10
  %457 = load i64, ptr @g_extract_ops, align 8, !tbaa !10
  %458 = load i32, ptr @npairs_sel, align 4, !tbaa !9
  %459 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.2, i64 noundef %455, i64 noundef %456, i64 noundef %457, i32 noundef %458, i32 noundef %270)
  %460 = icmp sgt i32 %0, 2
  br i1 %460, label %461, label %492

461:                                              ; preds = %448
  %462 = getelementptr inbounds nuw i8, ptr %1, i64 8
  %463 = load ptr, ptr %462, align 8, !tbaa !19
  %464 = tail call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %463, ptr noundef nonnull dereferenceable(7) @.str.3) #5
  %465 = icmp eq i32 %464, 0
  br i1 %465, label %466, label %492

466:                                              ; preds = %461
  %467 = getelementptr inbounds nuw i8, ptr %1, i64 16
  %468 = load ptr, ptr %467, align 8, !tbaa !19
  %469 = tail call noalias ptr @fopen(ptr noundef %468, ptr noundef nonnull @.str.4)
  %470 = tail call i64 @fwrite(ptr nonnull @.str.5, i64 56, i64 1, ptr %469)
  %471 = load i32, ptr @npairs_sel, align 4, !tbaa !9
  %472 = icmp sgt i32 %471, 0
  br i1 %472, label %479, label %473

473:                                              ; preds = %479, %466
  %474 = tail call i64 @fwrite(ptr nonnull @.str.7, i64 3, i64 1, ptr %469)
  %475 = tail call i64 @fwrite(ptr nonnull @.str.8, i64 42, i64 1, ptr %469)
  %476 = tail call i32 @fclose(ptr noundef %469)
  %477 = load i32, ptr @npairs_sel, align 4, !tbaa !9
  %478 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.9, i32 noundef %477)
  br label %492

479:                                              ; preds = %466, %479
  %480 = phi i64 [ %488, %479 ], [ 0, %466 ]
  %481 = getelementptr inbounds nuw [4 x i8], ptr @pair_x, i64 %480
  %482 = load i32, ptr %481, align 4, !tbaa !9
  %483 = getelementptr inbounds nuw [4 x i8], ptr @pair_z, i64 %480
  %484 = load i32, ptr %483, align 4, !tbaa !9
  %485 = getelementptr inbounds nuw [4 x i8], ptr @pair_x2, i64 %480
  %486 = load i32, ptr %485, align 4, !tbaa !9
  %487 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %469, ptr noundef nonnull @.str.6, i32 noundef %482, i32 noundef %484, i32 noundef %486, i32 noundef %484) #6
  %488 = add nuw nsw i64 %480, 1
  %489 = load i32, ptr @npairs_sel, align 4, !tbaa !9
  %490 = sext i32 %489 to i64
  %491 = icmp slt i64 %488, %490
  br i1 %491, label %479, label %473, !llvm.loop !22

492:                                              ; preds = %473, %461, %448
  %493 = icmp sgt i32 %270, 60
  %494 = select i1 %493, ptr @.str.11, ptr @.str.12
  %495 = tail call i32 @puts(ptr nonnull dereferenceable(1) %494)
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
!10 = !{!11, !11, i64 0}
!11 = !{!"long", !7, i64 0}
!12 = distinct !{!12, !13}
!13 = !{!"llvm.loop.mustprogress"}
!14 = distinct !{!14, !13}
!15 = distinct !{!15, !13}
!16 = distinct !{!16, !13}
!17 = distinct !{!17, !13}
!18 = distinct !{!18, !13}
!19 = !{!20, !20, i64 0}
!20 = !{!"p1 omnipotent char", !21, i64 0}
!21 = !{!"any pointer", !7, i64 0}
!22 = distinct !{!22, !13}
