; ModuleID = 'src/idem.c'
source_filename = "src/idem.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@.str = private unnamed_addr constant [7 x i8] c"--emit\00", align 1
@__const.main.ms = private unnamed_addr constant [5 x i32] [i32 1, i32 2, i32 4, i32 8, i32 16], align 16
@.str.1 = private unnamed_addr constant [99 x i8] c"IDEM m=%2d | bool conf=%d/5 false=%d q=%.1f brier=%.3f | sum conf=%d/5 false=%d q=%.1f brier=%.3f\0A\00", align 1
@rs = internal unnamed_addr global i64 0, align 8
@.str.3 = private unnamed_addr constant [2 x i8] c"w\00", align 1
@.str.4 = private unnamed_addr constant [90 x i8] c";; \EC\9E\90\EB\8F\99 \EC\83\9D\EC\84\B1: idem.c --emit m=%d\0A(define sc-n %d)\0A(define sc-L %d)\0A(define sc-eps 0)\0A\00", align 1
@.str.5 = private unnamed_addr constant [23 x i8] c"(define sc-edges (list\00", align 1
@mult = internal unnamed_addr global [32 x [32 x i32]] zeroinitializer, align 16
@.str.6 = private unnamed_addr constant [14 x i8] c" (list %d %d)\00", align 1
@.str.7 = private unnamed_addr constant [31 x i8] c"))\0A(define sc-S (list %d %d))\0A\00", align 1
@.str.8 = private unnamed_addr constant [21 x i8] c"(define sc-obs (list\00", align 1
@.str.9 = private unnamed_addr constant [17 x i8] c" (list %d %d %d)\00", align 1
@.str.10 = private unnamed_addr constant [4 x i8] c"))\0A\00", align 1
@.str.11 = private unnamed_addr constant [16 x i8] c"IDEM-EMIT m=%d\0A\00", align 1
@adj = internal unnamed_addr global [32 x i64] zeroinitializer, align 16
@run.C = internal unnamed_addr global [600 x i64] zeroinitializer, align 16
@run.RC = internal unnamed_addr global [600 x [32 x i64]] zeroinitializer, align 16
@run.lw = internal unnamed_addr global [600 x double] zeroinitializer, align 16
@run.asked = internal unnamed_addr global [32 x [32 x i32]] zeroinitializer, align 16
@path_log.cur = internal unnamed_addr global [32 x double] zeroinitializer, align 16
@path_log.nxt = internal unnamed_addr global [32 x double] zeroinitializer, align 16
@str = private unnamed_addr constant [13 x i8] c"IDEM-SUMMARY\00", align 1

; Function Attrs: nofree nounwind sspstrong uwtable
define dso_local noundef i32 @main(i32 noundef %0, ptr nofree noundef readonly captures(none) %1) local_unnamed_addr #0 {
  %3 = alloca [32 x i64], align 16
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca double, align 8
  %9 = alloca double, align 8
  %10 = alloca double, align 8
  %11 = alloca double, align 8
  %12 = icmp sgt i32 %0, 3
  br i1 %12, label %14, label %13

13:                                               ; preds = %14, %2
  br label %133

14:                                               ; preds = %2
  %15 = getelementptr inbounds nuw i8, ptr %1, i64 8
  %16 = load ptr, ptr %15, align 8, !tbaa !9
  %17 = tail call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %16, ptr noundef nonnull dereferenceable(7) @.str) #14
  %18 = icmp eq i32 %17, 0
  br i1 %18, label %19, label %13

19:                                               ; preds = %14
  %20 = getelementptr inbounds nuw i8, ptr %1, i64 24
  %21 = load ptr, ptr %20, align 8, !tbaa !9
  %22 = getelementptr inbounds nuw i8, ptr %1, i64 16
  %23 = load ptr, ptr %22, align 8, !tbaa !9
  %24 = tail call i64 @strtol(ptr noundef nonnull captures(none) %23, ptr noundef null, i32 noundef 10) #15, !inline_history !12
  %25 = trunc i64 %24 to i32
  store i64 88172645463325252, ptr @rs, align 8, !tbaa !13
  tail call fastcc void @build(i32 noundef %25)
  call void @llvm.lifetime.start.p0(ptr nonnull %3) #15
  br label %26

26:                                               ; preds = %53, %19
  %27 = phi i64 [ 0, %19 ], [ %55, %53 ]
  %28 = shl nuw nsw i64 1, %27
  br label %29

29:                                               ; preds = %48, %26
  %30 = phi i64 [ %28, %26 ], [ %50, %48 ]
  %31 = phi i64 [ %28, %26 ], [ %51, %48 ]
  br label %32

32:                                               ; preds = %45, %29
  %33 = phi i64 [ %30, %29 ], [ %37, %45 ]
  %34 = phi i64 [ 0, %29 ], [ %46, %45 ]
  %35 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %33, i1 true)
  %36 = add i64 %33, -1
  %37 = and i64 %36, %33
  %38 = shl nuw i64 1, %35
  %39 = and i64 %38, 2098176
  %40 = icmp eq i64 %39, 0
  br i1 %40, label %41, label %45, !llvm.loop !15

41:                                               ; preds = %32
  %42 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %35
  %43 = load i64, ptr %42, align 8, !tbaa !13
  %44 = or i64 %43, %34
  br label %45

45:                                               ; preds = %41, %32
  %46 = phi i64 [ %44, %41 ], [ %34, %32 ]
  %47 = icmp eq i64 %37, 0
  br i1 %47, label %48, label %32

48:                                               ; preds = %45
  %49 = xor i64 %31, -1
  %50 = and i64 %46, %49
  %51 = or i64 %46, %31
  %52 = icmp eq i64 %50, 0
  br i1 %52, label %53, label %29, !llvm.loop !17

53:                                               ; preds = %48
  %54 = getelementptr inbounds nuw [8 x i8], ptr %3, i64 %27
  store i64 %51, ptr %54, align 8, !tbaa !13
  %55 = add nuw nsw i64 %27, 1
  %56 = icmp eq i64 %55, 32
  br i1 %56, label %57, label %26, !llvm.loop !18

57:                                               ; preds = %53
  %58 = tail call noalias ptr @fopen(ptr noundef readonly %21, ptr noundef nonnull @.str.3)
  %59 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %58, ptr noundef nonnull @.str.4, i32 noundef %25, i32 noundef 32, i32 noundef 12) #15
  %60 = tail call i64 @fwrite(ptr nonnull @.str.5, i64 22, i64 1, ptr %58)
  %61 = icmp slt i32 %25, 1
  br label %62

62:                                               ; preds = %69, %57
  %63 = phi i64 [ 0, %57 ], [ %70, %69 ]
  %64 = getelementptr inbounds nuw [128 x i8], ptr @mult, i64 %63
  %65 = trunc nuw nsw i64 %63 to i32
  br label %72

66:                                               ; preds = %69
  %67 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %58, ptr noundef nonnull @.str.7, i32 noundef 10, i32 noundef 21) #15
  %68 = tail call i64 @fwrite(ptr nonnull @.str.8, i64 20, i64 1, ptr %58)
  br label %88

69:                                               ; preds = %85
  %70 = add nuw nsw i64 %63, 1
  %71 = icmp eq i64 %70, 32
  br i1 %71, label %66, label %62, !llvm.loop !19

72:                                               ; preds = %85, %62
  %73 = phi i64 [ 0, %62 ], [ %86, %85 ]
  %74 = getelementptr inbounds nuw [4 x i8], ptr %64, i64 %73
  %75 = load i32, ptr %74, align 4, !tbaa !20
  %76 = icmp slt i32 %75, 1
  %77 = or i1 %61, %76
  br i1 %77, label %85, label %78

78:                                               ; preds = %72
  %79 = trunc nuw nsw i64 %73 to i32
  br label %80

80:                                               ; preds = %80, %78
  %81 = phi i32 [ %83, %80 ], [ 0, %78 ]
  %82 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %58, ptr noundef nonnull @.str.6, i32 noundef %65, i32 noundef %79) #15
  %83 = add nuw nsw i32 %81, 1
  %84 = icmp eq i32 %83, %25
  br i1 %84, label %85, label %80, !llvm.loop !21

85:                                               ; preds = %80, %72
  %86 = add nuw nsw i64 %73, 1
  %87 = icmp eq i64 %86, 32
  br i1 %87, label %69, label %72, !llvm.loop !22

88:                                               ; preds = %88, %66
  %89 = phi i32 [ 0, %66 ], [ %125, %88 ]
  %90 = load i64, ptr @rs, align 8, !tbaa !13
  %91 = shl i64 %90, 13
  %92 = xor i64 %91, %90
  %93 = lshr i64 %92, 7
  %94 = xor i64 %93, %92
  %95 = shl i64 %94, 17
  %96 = xor i64 %95, %94
  %97 = lshr i64 %96, 11
  %98 = uitofp nneg i64 %97 to double
  %99 = fmul nnan double %98, f0x3CA0000000000000
  %100 = fmul nnan double %99, 3.100000e+01
  %101 = fptosi double %100 to i32
  %102 = add nsw i32 %101, 1
  %103 = shl i64 %96, 13
  %104 = xor i64 %103, %96
  %105 = lshr i64 %104, 7
  %106 = xor i64 %105, %104
  %107 = shl i64 %106, 17
  %108 = xor i64 %107, %106
  store i64 %108, ptr @rs, align 8, !tbaa !13
  %109 = lshr i64 %108, 11
  %110 = uitofp nneg i64 %109 to double
  %111 = fmul nnan double %110, f0x3CA0000000000000
  %112 = sub i32 31, %101
  %113 = sitofp i32 %112 to double
  %114 = fmul double %111, %113
  %115 = fptosi double %114 to i32
  %116 = add nsw i32 %102, %115
  %117 = sext i32 %101 to i64
  %118 = getelementptr inbounds [8 x i8], ptr %3, i64 %117
  %119 = load i64, ptr %118, align 8, !tbaa !13
  %120 = zext nneg i32 %116 to i64
  %121 = lshr i64 %119, %120
  %122 = trunc i64 %121 to i32
  %123 = and i32 %122, 1
  %124 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %58, ptr noundef nonnull @.str.9, i32 noundef %101, i32 noundef %116, i32 noundef %123) #15
  %125 = add nuw nsw i32 %89, 1
  %126 = icmp eq i32 %125, 30
  br i1 %126, label %127, label %88, !llvm.loop !23

127:                                              ; preds = %88
  %128 = tail call i64 @fwrite(ptr nonnull @.str.10, i64 3, i64 1, ptr %58)
  %129 = tail call i32 @fclose(ptr noundef %58)
  %130 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.11, i32 noundef %25)
  call void @llvm.lifetime.end.p0(ptr nonnull %3) #15
  br label %158

131:                                              ; preds = %133
  %132 = tail call i32 @puts(ptr nonnull dereferenceable(1) @str)
  br label %158

133:                                              ; preds = %13, %133
  %134 = phi i64 [ %156, %133 ], [ 0, %13 ]
  %135 = getelementptr inbounds nuw [4 x i8], ptr @__const.main.ms, i64 %134
  %136 = load i32, ptr %135, align 4, !tbaa !20
  call void @llvm.lifetime.start.p0(ptr nonnull %4) #15
  store i32 0, ptr %4, align 4, !tbaa !20
  call void @llvm.lifetime.start.p0(ptr nonnull %5) #15
  store i32 0, ptr %5, align 4, !tbaa !20
  call void @llvm.lifetime.start.p0(ptr nonnull %6) #15
  store i32 0, ptr %6, align 4, !tbaa !20
  call void @llvm.lifetime.start.p0(ptr nonnull %7) #15
  store i32 0, ptr %7, align 4, !tbaa !20
  call void @llvm.lifetime.start.p0(ptr nonnull %8) #15
  store double 0.000000e+00, ptr %8, align 8, !tbaa !24
  call void @llvm.lifetime.start.p0(ptr nonnull %9) #15
  store double 0.000000e+00, ptr %9, align 8, !tbaa !24
  call void @llvm.lifetime.start.p0(ptr nonnull %10) #15
  store double 0.000000e+00, ptr %10, align 8, !tbaa !24
  call void @llvm.lifetime.start.p0(ptr nonnull %11) #15
  store double 0.000000e+00, ptr %11, align 8, !tbaa !24
  call fastcc void @run(i32 noundef 0, i32 noundef %136, i32 noundef 0, ptr noundef %4, ptr noundef %5, ptr noundef %8, ptr noundef %10)
  call fastcc void @run(i32 noundef 1, i32 noundef %136, i32 noundef 0, ptr noundef %6, ptr noundef %7, ptr noundef %9, ptr noundef %11)
  call fastcc void @run(i32 noundef 0, i32 noundef %136, i32 noundef 1, ptr noundef %4, ptr noundef %5, ptr noundef %8, ptr noundef %10)
  call fastcc void @run(i32 noundef 1, i32 noundef %136, i32 noundef 1, ptr noundef %6, ptr noundef %7, ptr noundef %9, ptr noundef %11)
  call fastcc void @run(i32 noundef 0, i32 noundef %136, i32 noundef 2, ptr noundef %4, ptr noundef %5, ptr noundef %8, ptr noundef %10)
  call fastcc void @run(i32 noundef 1, i32 noundef %136, i32 noundef 2, ptr noundef %6, ptr noundef %7, ptr noundef %9, ptr noundef %11)
  call fastcc void @run(i32 noundef 0, i32 noundef %136, i32 noundef 3, ptr noundef %4, ptr noundef %5, ptr noundef %8, ptr noundef %10)
  call fastcc void @run(i32 noundef 1, i32 noundef %136, i32 noundef 3, ptr noundef %6, ptr noundef %7, ptr noundef %9, ptr noundef %11)
  call fastcc void @run(i32 noundef 0, i32 noundef %136, i32 noundef 4, ptr noundef %4, ptr noundef %5, ptr noundef %8, ptr noundef %10)
  call fastcc void @run(i32 noundef 1, i32 noundef %136, i32 noundef 4, ptr noundef %6, ptr noundef %7, ptr noundef %9, ptr noundef %11)
  %137 = load i32, ptr %4, align 4, !tbaa !20
  %138 = load i32, ptr %5, align 4, !tbaa !20
  %139 = load double, ptr %8, align 8, !tbaa !24
  %140 = load double, ptr %10, align 8, !tbaa !24
  %141 = insertelement <2 x double> poison, double %139, i64 0
  %142 = insertelement <2 x double> %141, double %140, i64 1
  %143 = fdiv <2 x double> %142, splat (double 5.000000e+00)
  %144 = load i32, ptr %6, align 4, !tbaa !20
  %145 = load i32, ptr %7, align 4, !tbaa !20
  %146 = load double, ptr %9, align 8, !tbaa !24
  %147 = load double, ptr %11, align 8, !tbaa !24
  %148 = insertelement <2 x double> poison, double %146, i64 0
  %149 = insertelement <2 x double> %148, double %147, i64 1
  %150 = fdiv <2 x double> %149, splat (double 5.000000e+00)
  %151 = extractelement <2 x double> %143, i64 0
  %152 = extractelement <2 x double> %143, i64 1
  %153 = extractelement <2 x double> %150, i64 0
  %154 = extractelement <2 x double> %150, i64 1
  %155 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.1, i32 noundef %136, i32 noundef %137, i32 noundef %138, double noundef %151, double noundef %152, i32 noundef %144, i32 noundef %145, double noundef %153, double noundef %154)
  call void @llvm.lifetime.end.p0(ptr nonnull %11) #15
  call void @llvm.lifetime.end.p0(ptr nonnull %10) #15
  call void @llvm.lifetime.end.p0(ptr nonnull %9) #15
  call void @llvm.lifetime.end.p0(ptr nonnull %8) #15
  call void @llvm.lifetime.end.p0(ptr nonnull %7) #15
  call void @llvm.lifetime.end.p0(ptr nonnull %6) #15
  call void @llvm.lifetime.end.p0(ptr nonnull %5) #15
  call void @llvm.lifetime.end.p0(ptr nonnull %4) #15
  %156 = add nuw nsw i64 %134, 1
  %157 = icmp eq i64 %156, 5
  br i1 %157, label %131, label %133, !llvm.loop !26

158:                                              ; preds = %131, %127
  ret i32 0
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read)
declare i32 @strcmp(ptr noundef captures(none), ptr noundef captures(none)) local_unnamed_addr #1

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #2

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #2

; Function Attrs: nofree norecurse nosync nounwind sspstrong memory(readwrite, inaccessiblemem: none, target_mem: none) uwtable
define internal fastcc void @run(i32 noundef range(i32 0, 2) %0, i32 noundef %1, i32 noundef range(i32 -2147483648, 5) %2, ptr nofree noundef nonnull captures(none) %3, ptr nofree noundef nonnull captures(none) %4, ptr nofree noundef nonnull captures(none) %5, ptr nofree noundef nonnull captures(none) %6) unnamed_addr #3 {
  %8 = alloca [32 x i64], align 16
  %9 = alloca [32 x double], align 16
  %10 = mul nsw i32 %2, 1000
  %11 = sext i32 %10 to i64
  %12 = add nsw i64 %11, 88172645463325252
  store i64 %12, ptr @rs, align 8, !tbaa !13
  tail call fastcc void @build(i32 noundef %1)
  call void @llvm.lifetime.start.p0(ptr nonnull %8) #15
  br label %13

13:                                               ; preds = %40, %7
  %14 = phi i64 [ 0, %7 ], [ %42, %40 ]
  %15 = shl nuw nsw i64 1, %14
  br label %16

16:                                               ; preds = %35, %13
  %17 = phi i64 [ %15, %13 ], [ %37, %35 ]
  %18 = phi i64 [ %15, %13 ], [ %38, %35 ]
  br label %19

19:                                               ; preds = %32, %16
  %20 = phi i64 [ %17, %16 ], [ %24, %32 ]
  %21 = phi i64 [ 0, %16 ], [ %33, %32 ]
  %22 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %20, i1 true)
  %23 = add i64 %20, -1
  %24 = and i64 %23, %20
  %25 = shl nuw i64 1, %22
  %26 = and i64 %25, 2098176
  %27 = icmp eq i64 %26, 0
  br i1 %27, label %28, label %32, !llvm.loop !15

28:                                               ; preds = %19
  %29 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %22
  %30 = load i64, ptr %29, align 8, !tbaa !13
  %31 = or i64 %30, %21
  br label %32

32:                                               ; preds = %28, %19
  %33 = phi i64 [ %31, %28 ], [ %21, %19 ]
  %34 = icmp eq i64 %24, 0
  br i1 %34, label %35, label %19

35:                                               ; preds = %32
  %36 = xor i64 %18, -1
  %37 = and i64 %33, %36
  %38 = or i64 %33, %18
  %39 = icmp eq i64 %37, 0
  br i1 %39, label %40, label %16, !llvm.loop !17

40:                                               ; preds = %35
  %41 = getelementptr inbounds nuw [8 x i8], ptr %8, i64 %14
  store i64 %38, ptr %41, align 8, !tbaa !13
  %42 = add nuw nsw i64 %14, 1
  %43 = icmp eq i64 %42, 32
  br i1 %43, label %44, label %13, !llvm.loop !18

44:                                               ; preds = %40
  %45 = load i64, ptr @rs, align 8, !tbaa !13
  br label %47

46:                                               ; preds = %47
  store i64 %67, ptr @rs, align 8, !tbaa !13
  br label %93

47:                                               ; preds = %44, %47
  %48 = phi i32 [ 0, %44 ], [ %68, %47 ]
  %49 = phi i64 [ %45, %44 ], [ %67, %47 ]
  %50 = shl i64 %49, 13
  %51 = xor i64 %50, %49
  %52 = lshr i64 %51, 7
  %53 = xor i64 %52, %51
  %54 = shl i64 %53, 17
  %55 = xor i64 %54, %53
  %56 = shl i64 %55, 13
  %57 = xor i64 %56, %55
  %58 = lshr i64 %57, 7
  %59 = xor i64 %58, %57
  %60 = shl i64 %59, 17
  %61 = xor i64 %60, %59
  %62 = shl i64 %61, 13
  %63 = xor i64 %62, %61
  %64 = lshr i64 %63, 7
  %65 = xor i64 %64, %63
  %66 = shl i64 %65, 17
  %67 = xor i64 %66, %65
  %68 = add nuw nsw i32 %48, 1
  %69 = icmp eq i32 %68, 60
  br i1 %69, label %46, label %47, !llvm.loop !27

70:                                               ; preds = %140
  %71 = trunc nsw i64 %141 to i32
  br label %72

72:                                               ; preds = %70, %93
  %73 = phi i32 [ %96, %93 ], [ %71, %70 ]
  %74 = add nuw nsw i64 %95, 1
  %75 = icmp eq i64 %97, 32
  br i1 %75, label %76, label %93, !llvm.loop !28

76:                                               ; preds = %72
  %77 = icmp sgt i32 %73, 0
  br i1 %77, label %78, label %144

78:                                               ; preds = %76
  %79 = zext nneg i32 %73 to i64
  %80 = icmp ult i32 %73, 4
  br i1 %80, label %91, label %81

81:                                               ; preds = %78
  %82 = and i64 %79, 2147483644
  br label %83

83:                                               ; preds = %83, %81
  %84 = phi i64 [ 0, %81 ], [ %87, %83 ]
  %85 = getelementptr inbounds nuw [8 x i8], ptr @run.lw, i64 %84
  %86 = getelementptr inbounds nuw i8, ptr %85, i64 16
  store <2 x double> splat (double -1.000000e+00), ptr %85, align 16, !tbaa !24
  store <2 x double> splat (double -1.000000e+00), ptr %86, align 16, !tbaa !24
  %87 = add nuw i64 %84, 4
  %88 = icmp eq i64 %87, %82
  br i1 %88, label %89, label %83, !llvm.loop !29

89:                                               ; preds = %83
  %90 = icmp eq i64 %82, %79
  br i1 %90, label %144, label %91

91:                                               ; preds = %78, %89
  %92 = phi i64 [ 0, %78 ], [ %82, %89 ]
  br label %173

93:                                               ; preds = %46, %72
  %94 = phi i64 [ 0, %46 ], [ %97, %72 ]
  %95 = phi i64 [ 1, %46 ], [ %74, %72 ]
  %96 = phi i32 [ 0, %46 ], [ %73, %72 ]
  %97 = add nuw nsw i64 %94, 1
  %98 = icmp samesign ult i64 %94, 31
  br i1 %98, label %99, label %72

99:                                               ; preds = %93
  %100 = shl nuw nsw i64 1, %94
  %101 = sext i32 %96 to i64
  br label %102

102:                                              ; preds = %99, %140
  %103 = phi i64 [ %95, %99 ], [ %142, %140 ]
  %104 = phi i64 [ %101, %99 ], [ %141, %140 ]
  %105 = shl nuw nsw i64 1, %103
  %106 = or i64 %105, %100
  %107 = getelementptr inbounds [8 x i8], ptr @run.C, i64 %104
  store i64 %106, ptr %107, align 8, !tbaa !13
  %108 = getelementptr inbounds [256 x i8], ptr @run.RC, i64 %104
  br label %109

109:                                              ; preds = %136, %102
  %110 = phi i64 [ 0, %102 ], [ %138, %136 ]
  %111 = shl nuw nsw i64 1, %110
  br label %112

112:                                              ; preds = %131, %109
  %113 = phi i64 [ %111, %109 ], [ %133, %131 ]
  %114 = phi i64 [ %111, %109 ], [ %134, %131 ]
  br label %115

115:                                              ; preds = %128, %112
  %116 = phi i64 [ %113, %112 ], [ %120, %128 ]
  %117 = phi i64 [ 0, %112 ], [ %129, %128 ]
  %118 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %116, i1 true)
  %119 = add i64 %116, -1
  %120 = and i64 %119, %116
  %121 = shl nuw i64 1, %118
  %122 = and i64 %121, %106
  %123 = icmp eq i64 %122, 0
  br i1 %123, label %124, label %128, !llvm.loop !15

124:                                              ; preds = %115
  %125 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %118
  %126 = load i64, ptr %125, align 8, !tbaa !13
  %127 = or i64 %126, %117
  br label %128

128:                                              ; preds = %124, %115
  %129 = phi i64 [ %127, %124 ], [ %117, %115 ]
  %130 = icmp eq i64 %120, 0
  br i1 %130, label %131, label %115

131:                                              ; preds = %128
  %132 = xor i64 %114, -1
  %133 = and i64 %129, %132
  %134 = or i64 %129, %114
  %135 = icmp eq i64 %133, 0
  br i1 %135, label %136, label %112, !llvm.loop !17

136:                                              ; preds = %131
  %137 = getelementptr inbounds nuw [8 x i8], ptr %108, i64 %110
  store i64 %134, ptr %137, align 8, !tbaa !13
  %138 = add nuw nsw i64 %110, 1
  %139 = icmp eq i64 %138, 32
  br i1 %139, label %140, label %109, !llvm.loop !18

140:                                              ; preds = %136
  %141 = add nsw i64 %104, 1
  %142 = add nuw nsw i64 %103, 1
  %143 = icmp eq i64 %142, 32
  br i1 %143, label %70, label %102, !llvm.loop !32

144:                                              ; preds = %173, %89, %76
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(4096) @run.asked, i8 0, i64 4096, i1 false)
  %145 = icmp sgt i32 %73, 1
  %146 = icmp eq i32 %0, 0
  %147 = zext i32 %73 to i64
  %148 = zext nneg i32 %73 to i64
  %149 = zext nneg i32 %73 to i64
  %150 = zext nneg i32 %73 to i64
  %151 = add nsw i64 %147, -1
  %152 = add nsw i64 %147, -2
  %153 = and i64 %151, 1
  %154 = icmp eq i64 %152, 0
  %155 = and i64 %151, -2
  %156 = icmp eq i64 %153, 0
  %157 = trunc i64 %151 to i1
  %158 = getelementptr inbounds nuw i8, ptr %9, i64 16
  %159 = getelementptr inbounds nuw i8, ptr %9, i64 32
  %160 = getelementptr inbounds nuw i8, ptr %9, i64 48
  %161 = getelementptr inbounds nuw i8, ptr %9, i64 64
  %162 = getelementptr inbounds nuw i8, ptr %9, i64 80
  %163 = getelementptr inbounds nuw i8, ptr %9, i64 96
  %164 = getelementptr inbounds nuw i8, ptr %9, i64 112
  %165 = getelementptr inbounds nuw i8, ptr %9, i64 128
  %166 = getelementptr inbounds nuw i8, ptr %9, i64 144
  %167 = getelementptr inbounds nuw i8, ptr %9, i64 160
  %168 = getelementptr inbounds nuw i8, ptr %9, i64 176
  %169 = getelementptr inbounds nuw i8, ptr %9, i64 192
  %170 = getelementptr inbounds nuw i8, ptr %9, i64 208
  %171 = getelementptr inbounds nuw i8, ptr %9, i64 224
  %172 = getelementptr inbounds nuw i8, ptr %9, i64 240
  br label %178

173:                                              ; preds = %91, %173
  %174 = phi i64 [ %176, %173 ], [ %92, %91 ]
  %175 = getelementptr inbounds nuw [8 x i8], ptr @run.lw, i64 %174
  store double -1.000000e+00, ptr %175, align 8, !tbaa !24
  %176 = add nuw nsw i64 %174, 1
  %177 = icmp eq i64 %176, %79
  br i1 %177, label %144, label %173, !llvm.loop !33

178:                                              ; preds = %144, %483
  %179 = phi i32 [ 0, %144 ], [ %484, %483 ]
  %180 = phi i64 [ %67, %144 ], [ %329, %483 ]
  %181 = load double, ptr @run.lw, align 16, !tbaa !24
  br i1 %145, label %182, label %183

182:                                              ; preds = %178
  br i1 %154, label %185, label %194

183:                                              ; preds = %178
  br i1 %77, label %192, label %210

184:                                              ; preds = %194
  br i1 %156, label %192, label %185

185:                                              ; preds = %184, %182
  %186 = phi i64 [ 1, %182 ], [ %207, %184 ]
  %187 = phi double [ %181, %182 ], [ %206, %184 ]
  tail call void @llvm.assume(i1 %157)
  %188 = getelementptr inbounds nuw [8 x i8], ptr @run.lw, i64 %186
  %189 = load double, ptr %188, align 8, !tbaa !24
  %190 = fcmp ogt double %189, %187
  %191 = select i1 %190, double %189, double %187
  br label %192

192:                                              ; preds = %185, %184, %183
  %193 = phi double [ %181, %183 ], [ %206, %184 ], [ %191, %185 ]
  br label %215

194:                                              ; preds = %182, %194
  %195 = phi i64 [ %207, %194 ], [ 1, %182 ]
  %196 = phi double [ %206, %194 ], [ %181, %182 ]
  %197 = phi i64 [ %208, %194 ], [ 0, %182 ]
  %198 = getelementptr inbounds nuw [8 x i8], ptr @run.lw, i64 %195
  %199 = load double, ptr %198, align 8, !tbaa !24
  %200 = fcmp ogt double %199, %196
  %201 = select i1 %200, double %199, double %196
  %202 = getelementptr inbounds nuw [8 x i8], ptr @run.lw, i64 %195
  %203 = getelementptr inbounds nuw i8, ptr %202, i64 8
  %204 = load double, ptr %203, align 8, !tbaa !24
  %205 = fcmp ogt double %204, %201
  %206 = select i1 %205, double %204, double %201
  %207 = add nuw nsw i64 %195, 2
  %208 = add nuw i64 %197, 2
  %209 = icmp eq i64 %208, %155
  br i1 %209, label %184, label %194, !llvm.loop !34

210:                                              ; preds = %215, %183
  %211 = phi double [ %181, %183 ], [ %193, %215 ]
  %212 = phi double [ 0.000000e+00, %183 ], [ %222, %215 ]
  %213 = fdiv double 1.000000e+00, %212
  %214 = fcmp ult double %213, f0x3FEE666666666666
  br i1 %214, label %229, label %486

215:                                              ; preds = %192, %215
  %216 = phi i64 [ 0, %192 ], [ %223, %215 ]
  %217 = phi double [ 0.000000e+00, %192 ], [ %222, %215 ]
  %218 = getelementptr inbounds nuw [8 x i8], ptr @run.lw, i64 %216
  %219 = load double, ptr %218, align 8, !tbaa !24
  %220 = fsub double %219, %193
  %221 = tail call double @exp(double noundef %220) #15
  %222 = fadd double %217, %221
  %223 = add nuw nsw i64 %216, 1
  %224 = icmp eq i64 %223, %148
  br i1 %224, label %210, label %215, !llvm.loop !35

225:                                              ; preds = %307
  store i64 %251, ptr @rs, align 8, !tbaa !13
  %226 = icmp slt i32 %308, 0
  %227 = fcmp ole double %309, 0.000000e+00
  %228 = select i1 %226, i1 true, i1 %227
  br i1 %228, label %486, label %312

229:                                              ; preds = %210, %307
  %230 = phi i32 [ %310, %307 ], [ 0, %210 ]
  %231 = phi double [ %309, %307 ], [ -1.000000e+00, %210 ]
  %232 = phi i32 [ %308, %307 ], [ -1, %210 ]
  %233 = phi i64 [ %251, %307 ], [ %180, %210 ]
  %234 = shl i64 %233, 13
  %235 = xor i64 %234, %233
  %236 = lshr i64 %235, 7
  %237 = xor i64 %236, %235
  %238 = shl i64 %237, 17
  %239 = xor i64 %238, %237
  %240 = lshr i64 %239, 11
  %241 = uitofp nneg i64 %240 to double
  %242 = fmul nnan double %241, f0x3CA0000000000000
  %243 = fmul nnan double %242, 3.100000e+01
  %244 = fptosi double %243 to i32
  %245 = add nsw i32 %244, 1
  %246 = shl i64 %239, 13
  %247 = xor i64 %246, %239
  %248 = lshr i64 %247, 7
  %249 = xor i64 %248, %247
  %250 = shl i64 %249, 17
  %251 = xor i64 %250, %249
  %252 = lshr i64 %251, 11
  %253 = uitofp nneg i64 %252 to double
  %254 = fmul nnan double %253, f0x3CA0000000000000
  %255 = sub i32 31, %244
  %256 = sitofp i32 %255 to double
  %257 = fmul double %254, %256
  %258 = fptosi double %257 to i32
  %259 = add nsw i32 %245, %258
  %260 = sext i32 %244 to i64
  %261 = getelementptr inbounds [128 x i8], ptr @run.asked, i64 %260
  %262 = sext i32 %259 to i64
  %263 = getelementptr inbounds [4 x i8], ptr %261, i64 %262
  %264 = load i32, ptr %263, align 4, !tbaa !20
  %265 = icmp eq i32 %264, 0
  br i1 %265, label %266, label %307

266:                                              ; preds = %229
  %267 = getelementptr [8 x i8], ptr @run.RC, i64 %260
  br i1 %77, label %268, label %300

268:                                              ; preds = %266
  %269 = zext nneg i32 %259 to i64
  %270 = shl nuw i64 1, %269
  br label %275

271:                                              ; preds = %289
  %272 = fcmp ole double %290, f0x3D719799812DEA11
  %273 = fcmp oge double %290, f0x3FEFFFFFFFFFDCD1
  %274 = or i1 %272, %273
  br i1 %274, label %300, label %293

275:                                              ; preds = %268, %289
  %276 = phi i64 [ 0, %268 ], [ %291, %289 ]
  %277 = phi double [ 0.000000e+00, %268 ], [ %290, %289 ]
  %278 = getelementptr [256 x i8], ptr %267, i64 %276
  %279 = load i64, ptr %278, align 8, !tbaa !13
  %280 = and i64 %279, %270
  %281 = icmp eq i64 %280, 0
  br i1 %281, label %289, label %282

282:                                              ; preds = %275
  %283 = getelementptr inbounds nuw [8 x i8], ptr @run.lw, i64 %276
  %284 = load double, ptr %283, align 8, !tbaa !24
  %285 = fsub double %284, %211
  %286 = tail call double @exp(double noundef %285) #15
  %287 = fdiv double %286, %212
  %288 = fadd double %277, %287
  br label %289

289:                                              ; preds = %275, %282
  %290 = phi double [ %288, %282 ], [ %277, %275 ]
  %291 = add nuw nsw i64 %276, 1
  %292 = icmp eq i64 %291, %149
  br i1 %292, label %271, label %275, !llvm.loop !36

293:                                              ; preds = %271
  %294 = tail call double @llvm.log.f64(double %290)
  %295 = fsub double 1.000000e+00, %290
  %296 = tail call double @log(double noundef %295) #15
  %297 = fmul double %295, %296
  %298 = tail call double @llvm.fmuladd.f64(double %290, double %294, double %297)
  %299 = fneg double %298
  br label %300

300:                                              ; preds = %266, %271, %293
  %301 = phi double [ %299, %293 ], [ 0.000000e+00, %271 ], [ 0.000000e+00, %266 ]
  %302 = fcmp ogt double %301, %231
  %303 = mul nsw i32 %244, 1000
  %304 = add nsw i32 %259, %303
  %305 = select i1 %302, i32 %304, i32 %232
  %306 = select i1 %302, double %301, double %231
  br label %307

307:                                              ; preds = %229, %300
  %308 = phi i32 [ %305, %300 ], [ %232, %229 ]
  %309 = phi double [ %306, %300 ], [ %231, %229 ]
  %310 = add nuw nsw i32 %230, 1
  %311 = icmp eq i32 %310, 200
  br i1 %311, label %225, label %229, !llvm.loop !37

312:                                              ; preds = %225
  %313 = udiv i32 %308, 1000
  %314 = urem i32 %308, 1000
  %315 = zext nneg i32 %313 to i64
  %316 = getelementptr inbounds nuw [128 x i8], ptr @run.asked, i64 %315
  %317 = zext nneg i32 %314 to i64
  %318 = getelementptr inbounds nuw [4 x i8], ptr %316, i64 %317
  store i32 1, ptr %318, align 4, !tbaa !20
  %319 = getelementptr inbounds nuw [8 x i8], ptr %8, i64 %315
  %320 = load i64, ptr %319, align 8, !tbaa !13
  %321 = lshr i64 %320, %317
  %322 = trunc i64 %321 to i32
  %323 = and i32 %322, 1
  %324 = shl i64 %251, 13
  %325 = xor i64 %324, %251
  %326 = lshr i64 %325, 7
  %327 = xor i64 %326, %325
  %328 = shl i64 %327, 17
  %329 = xor i64 %328, %327
  store i64 %329, ptr @rs, align 8, !tbaa !13
  %330 = lshr i64 %329, 11
  %331 = uitofp nneg i64 %330 to double
  %332 = fmul nnan double %331, f0x3CA0000000000000
  %333 = fmul nnan double %332, 1.000000e+02
  %334 = fptosi double %333 to i32
  %335 = icmp slt i32 %334, 5
  %336 = zext i1 %335 to i32
  %337 = xor i32 %323, %336
  %338 = getelementptr inbounds nuw [8 x i8], ptr @run.RC, i64 %315
  br i1 %77, label %339, label %483

339:                                              ; preds = %312
  %340 = getelementptr inbounds nuw [8 x i8], ptr @path_log.cur, i64 %315
  %341 = getelementptr inbounds nuw [8 x i8], ptr %9, i64 %317
  %342 = icmp eq i32 %323, %336
  br label %343

343:                                              ; preds = %339, %476
  %344 = phi i64 [ 0, %339 ], [ %481, %476 ]
  br i1 %146, label %345, label %353

345:                                              ; preds = %343
  %346 = getelementptr inbounds nuw [256 x i8], ptr %338, i64 %344
  %347 = load i64, ptr %346, align 8, !tbaa !13
  %348 = lshr i64 %347, %317
  %349 = trunc i64 %348 to i32
  %350 = and i32 %349, 1
  %351 = icmp eq i32 %350, %337
  %352 = select i1 %351, double f0xBFAA431D5BCC193E, double f0xC007F7427B73E391
  br label %476

353:                                              ; preds = %343
  call void @llvm.lifetime.start.p0(ptr nonnull %9) #15
  %354 = getelementptr inbounds nuw [8 x i8], ptr @run.C, i64 %344
  %355 = load i64, ptr %354, align 8, !tbaa !13
  store <2 x double> splat (double -1.000000e+308), ptr @path_log.cur, align 16, !tbaa !24
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.cur, i64 16), align 16, !tbaa !24
  store <2 x double> splat (double -1.000000e+308), ptr %9, align 16, !tbaa !24
  store <2 x double> splat (double -1.000000e+308), ptr %158, align 16, !tbaa !24
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.cur, i64 32), align 16, !tbaa !24
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.cur, i64 48), align 16, !tbaa !24
  store <2 x double> splat (double -1.000000e+308), ptr %159, align 16, !tbaa !24
  store <2 x double> splat (double -1.000000e+308), ptr %160, align 16, !tbaa !24
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.cur, i64 64), align 16, !tbaa !24
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.cur, i64 80), align 16, !tbaa !24
  store <2 x double> splat (double -1.000000e+308), ptr %161, align 16, !tbaa !24
  store <2 x double> splat (double -1.000000e+308), ptr %162, align 16, !tbaa !24
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.cur, i64 96), align 16, !tbaa !24
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.cur, i64 112), align 16, !tbaa !24
  store <2 x double> splat (double -1.000000e+308), ptr %163, align 16, !tbaa !24
  store <2 x double> splat (double -1.000000e+308), ptr %164, align 16, !tbaa !24
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.cur, i64 128), align 16, !tbaa !24
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.cur, i64 144), align 16, !tbaa !24
  store <2 x double> splat (double -1.000000e+308), ptr %165, align 16, !tbaa !24
  store <2 x double> splat (double -1.000000e+308), ptr %166, align 16, !tbaa !24
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.cur, i64 160), align 16, !tbaa !24
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.cur, i64 176), align 16, !tbaa !24
  store <2 x double> splat (double -1.000000e+308), ptr %167, align 16, !tbaa !24
  store <2 x double> splat (double -1.000000e+308), ptr %168, align 16, !tbaa !24
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.cur, i64 192), align 16, !tbaa !24
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.cur, i64 208), align 16, !tbaa !24
  store <2 x double> splat (double -1.000000e+308), ptr %169, align 16, !tbaa !24
  store <2 x double> splat (double -1.000000e+308), ptr %170, align 16, !tbaa !24
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.cur, i64 224), align 16, !tbaa !24
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.cur, i64 240), align 16, !tbaa !24
  store <2 x double> splat (double -1.000000e+308), ptr %171, align 16, !tbaa !24
  store <2 x double> splat (double -1.000000e+308), ptr %172, align 16, !tbaa !24
  store double 0.000000e+00, ptr %340, align 8, !tbaa !24
  br label %356

356:                                              ; preds = %431, %353
  %357 = phi i32 [ 0, %353 ], [ %432, %431 ]
  store <2 x double> splat (double -1.000000e+308), ptr @path_log.nxt, align 16, !tbaa !24
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.nxt, i64 16), align 16, !tbaa !24
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.nxt, i64 32), align 16, !tbaa !24
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.nxt, i64 48), align 16, !tbaa !24
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.nxt, i64 64), align 16, !tbaa !24
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.nxt, i64 80), align 16, !tbaa !24
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.nxt, i64 96), align 16, !tbaa !24
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.nxt, i64 112), align 16, !tbaa !24
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.nxt, i64 128), align 16, !tbaa !24
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.nxt, i64 144), align 16, !tbaa !24
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.nxt, i64 160), align 16, !tbaa !24
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.nxt, i64 176), align 16, !tbaa !24
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.nxt, i64 192), align 16, !tbaa !24
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.nxt, i64 208), align 16, !tbaa !24
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.nxt, i64 224), align 16, !tbaa !24
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.nxt, i64 240), align 16, !tbaa !24
  br label %358

358:                                              ; preds = %391, %356
  %359 = phi i64 [ 0, %356 ], [ %392, %391 ]
  %360 = getelementptr inbounds nuw [8 x i8], ptr @path_log.cur, i64 %359
  %361 = load double, ptr %360, align 8, !tbaa !24
  %362 = fcmp olt double %361, -1.000000e+300
  br i1 %362, label %391, label %363

363:                                              ; preds = %358
  %364 = shl nuw nsw i64 1, %359
  %365 = and i64 %364, %355
  %366 = icmp eq i64 %365, 0
  br i1 %366, label %367, label %391

367:                                              ; preds = %363
  %368 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %359
  %369 = load i64, ptr %368, align 8, !tbaa !13
  %370 = icmp eq i64 %369, 0
  br i1 %370, label %391, label %371

371:                                              ; preds = %367
  %372 = getelementptr inbounds nuw [128 x i8], ptr @mult, i64 %359
  br label %373

373:                                              ; preds = %389, %371
  %374 = phi i64 [ %369, %371 ], [ %377, %389 ]
  %375 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %374, i1 true)
  %376 = add i64 %374, -1
  %377 = and i64 %376, %374
  %378 = getelementptr inbounds nuw [4 x i8], ptr %372, i64 %375
  %379 = load i32, ptr %378, align 4, !tbaa !20
  %380 = icmp sgt i32 %379, 0
  %381 = uitofp nneg i32 %379 to double
  %382 = select i1 %380, double %381, double 1.000000e+00
  %383 = tail call double @log(double noundef %382) #15
  %384 = fadd double %361, %383
  %385 = getelementptr inbounds nuw [8 x i8], ptr @path_log.nxt, i64 %375
  %386 = load double, ptr %385, align 8, !tbaa !24
  %387 = fcmp ogt double %384, %386
  br i1 %387, label %388, label %389

388:                                              ; preds = %373
  store double %384, ptr %385, align 8, !tbaa !24
  br label %389

389:                                              ; preds = %388, %373
  %390 = icmp eq i64 %377, 0
  br i1 %390, label %391, label %373, !llvm.loop !38

391:                                              ; preds = %389, %367, %363, %358
  %392 = add nuw nsw i64 %359, 1
  %393 = icmp eq i64 %392, 32
  br i1 %393, label %394, label %358, !llvm.loop !39

394:                                              ; preds = %391
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 16 dereferenceable(256) @path_log.cur, ptr noundef nonnull align 16 dereferenceable(256) @path_log.nxt, i64 256, i1 false), !tbaa !24
  br label %395

395:                                              ; preds = %428, %394
  %396 = phi i64 [ 0, %394 ], [ %429, %428 ]
  %397 = getelementptr inbounds nuw [8 x i8], ptr @path_log.nxt, i64 %396
  %398 = getelementptr inbounds nuw i8, ptr %397, i64 16
  %399 = load <2 x double>, ptr %397, align 16, !tbaa !24
  %400 = load <2 x double>, ptr %398, align 16, !tbaa !24
  %401 = getelementptr inbounds nuw [8 x i8], ptr %9, i64 %396
  %402 = getelementptr inbounds nuw i8, ptr %401, i64 16
  %403 = load <2 x double>, ptr %401, align 16, !tbaa !24
  %404 = load <2 x double>, ptr %402, align 16, !tbaa !24
  %405 = fcmp ogt <2 x double> %399, %403
  %406 = fcmp ogt <2 x double> %400, %404
  %407 = extractelement <2 x i1> %405, i64 0
  br i1 %407, label %408, label %410

408:                                              ; preds = %395
  %409 = extractelement <2 x double> %399, i64 0
  store double %409, ptr %401, align 16, !tbaa !24
  br label %410

410:                                              ; preds = %408, %395
  %411 = extractelement <2 x i1> %405, i64 1
  br i1 %411, label %412, label %416

412:                                              ; preds = %410
  %413 = getelementptr inbounds nuw [8 x i8], ptr %9, i64 %396
  %414 = getelementptr inbounds nuw i8, ptr %413, i64 8
  %415 = extractelement <2 x double> %399, i64 1
  store double %415, ptr %414, align 8, !tbaa !24
  br label %416

416:                                              ; preds = %412, %410
  %417 = extractelement <2 x i1> %406, i64 0
  br i1 %417, label %418, label %422

418:                                              ; preds = %416
  %419 = getelementptr inbounds nuw [8 x i8], ptr %9, i64 %396
  %420 = getelementptr inbounds nuw i8, ptr %419, i64 16
  %421 = extractelement <2 x double> %400, i64 0
  store double %421, ptr %420, align 16, !tbaa !24
  br label %422

422:                                              ; preds = %418, %416
  %423 = extractelement <2 x i1> %406, i64 1
  br i1 %423, label %424, label %428

424:                                              ; preds = %422
  %425 = getelementptr inbounds nuw [8 x i8], ptr %9, i64 %396
  %426 = getelementptr inbounds nuw i8, ptr %425, i64 24
  %427 = extractelement <2 x double> %400, i64 1
  store double %427, ptr %426, align 8, !tbaa !24
  br label %428

428:                                              ; preds = %424, %422
  %429 = add nuw i64 %396, 4
  %430 = icmp eq i64 %429, 32
  br i1 %430, label %431, label %395, !llvm.loop !40

431:                                              ; preds = %428
  %432 = add nuw nsw i32 %357, 1
  %433 = icmp eq i32 %432, 12
  br i1 %433, label %434, label %356, !llvm.loop !41

434:                                              ; preds = %431
  %435 = load double, ptr %341, align 8, !tbaa !24
  br label %450

436:                                              ; preds = %472
  %437 = fcmp ogt double %435, 7.000000e+02
  %438 = select i1 %437, double 7.000000e+02, double %435
  %439 = tail call double @exp(double noundef %438) #15
  %440 = fadd double %439, 1.000000e+00
  %441 = fcmp ogt double %473, 7.000000e+02
  %442 = select i1 %441, double 7.000000e+02, double %473
  %443 = tail call double @exp(double noundef %442) #15
  %444 = fadd double %443, 1.000000e+00
  %445 = select i1 %342, double %444, double %440
  %446 = fadd double %440, %444
  %447 = fdiv double %445, %446
  %448 = fadd double %447, f0x3D719799812DEA11
  %449 = tail call double @log(double noundef %448) #15
  call void @llvm.lifetime.end.p0(ptr nonnull %9) #15
  br label %476

450:                                              ; preds = %472, %434
  %451 = phi i64 [ 0, %434 ], [ %474, %472 ]
  %452 = phi double [ -1.000000e+308, %434 ], [ %473, %472 ]
  %453 = shl nuw nsw i64 1, %451
  %454 = and i64 %453, %355
  %455 = icmp eq i64 %454, 0
  br i1 %455, label %461, label %456

456:                                              ; preds = %450
  %457 = getelementptr inbounds nuw [8 x i8], ptr %9, i64 %451
  %458 = load double, ptr %457, align 16, !tbaa !24
  %459 = fcmp ogt double %458, %452
  br i1 %459, label %460, label %461

460:                                              ; preds = %456
  br label %461

461:                                              ; preds = %450, %456, %460
  %462 = phi double [ %458, %460 ], [ %452, %456 ], [ %452, %450 ]
  %463 = shl nuw nsw i64 2, %451
  %464 = and i64 %463, %355
  %465 = icmp eq i64 %464, 0
  br i1 %465, label %472, label %466

466:                                              ; preds = %461
  %467 = getelementptr inbounds nuw [8 x i8], ptr %9, i64 %451
  %468 = getelementptr inbounds nuw i8, ptr %467, i64 8
  %469 = load double, ptr %468, align 8, !tbaa !24
  %470 = fcmp ogt double %469, %462
  br i1 %470, label %471, label %472

471:                                              ; preds = %466
  br label %472

472:                                              ; preds = %471, %466, %461
  %473 = phi double [ %469, %471 ], [ %462, %466 ], [ %462, %461 ]
  %474 = add nuw nsw i64 %451, 2
  %475 = icmp eq i64 %474, 32
  br i1 %475, label %436, label %450, !llvm.loop !42

476:                                              ; preds = %436, %345
  %477 = phi double [ %352, %345 ], [ %449, %436 ]
  %478 = getelementptr inbounds nuw [8 x i8], ptr @run.lw, i64 %344
  %479 = load double, ptr %478, align 8, !tbaa !24
  %480 = fadd double %477, %479
  store double %480, ptr %478, align 8, !tbaa !24
  %481 = add nuw nsw i64 %344, 1
  %482 = icmp eq i64 %481, %150
  br i1 %482, label %483, label %343, !llvm.loop !43

483:                                              ; preds = %476, %312
  %484 = add nuw nsw i32 %179, 1
  %485 = icmp eq i32 %484, 60
  br i1 %485, label %486, label %178

486:                                              ; preds = %225, %210, %483
  %487 = phi i32 [ %179, %225 ], [ %179, %210 ], [ 60, %483 ]
  br i1 %145, label %488, label %511

488:                                              ; preds = %486
  %489 = load double, ptr @run.lw, align 16, !tbaa !24
  %490 = and i64 %151, 1
  %491 = icmp eq i64 %152, 0
  br i1 %491, label %496, label %492

492:                                              ; preds = %488
  %493 = and i64 %151, -2
  br label %517

494:                                              ; preds = %517
  %495 = icmp eq i64 %490, 0
  br i1 %495, label %506, label %496

496:                                              ; preds = %494, %488
  %497 = phi double [ %489, %488 ], [ %535, %494 ]
  %498 = phi i64 [ 1, %488 ], [ %534, %494 ]
  %499 = phi i32 [ 0, %488 ], [ %533, %494 ]
  %500 = trunc i64 %151 to i1
  tail call void @llvm.assume(i1 %500)
  %501 = getelementptr inbounds nuw [8 x i8], ptr @run.lw, i64 %498
  %502 = load double, ptr %501, align 8, !tbaa !24
  %503 = fcmp ogt double %502, %497
  %504 = trunc nuw nsw i64 %498 to i32
  %505 = select i1 %503, i32 %504, i32 %499
  br label %506

506:                                              ; preds = %494, %496
  %507 = phi i32 [ %533, %494 ], [ %505, %496 ]
  %508 = zext nneg i32 %507 to i64
  %509 = getelementptr inbounds nuw [8 x i8], ptr @run.lw, i64 %508
  %510 = load double, ptr %509, align 8, !tbaa !24
  br label %513

511:                                              ; preds = %486
  %512 = load double, ptr @run.lw, align 16, !tbaa !24
  br i1 %77, label %513, label %538

513:                                              ; preds = %506, %511
  %514 = phi double [ %510, %506 ], [ %512, %511 ]
  %515 = phi i64 [ %508, %506 ], [ 0, %511 ]
  %516 = zext nneg i32 %73 to i64
  br label %544

517:                                              ; preds = %517, %492
  %518 = phi double [ %489, %492 ], [ %535, %517 ]
  %519 = phi i64 [ 1, %492 ], [ %534, %517 ]
  %520 = phi i32 [ 0, %492 ], [ %533, %517 ]
  %521 = phi i64 [ 0, %492 ], [ %536, %517 ]
  %522 = getelementptr inbounds nuw [8 x i8], ptr @run.lw, i64 %519
  %523 = load double, ptr %522, align 8, !tbaa !24
  %524 = fcmp ogt double %523, %518
  %525 = trunc nuw nsw i64 %519 to i32
  %526 = select i1 %524, i32 %525, i32 %520
  %527 = add nuw nsw i64 %519, 1
  %528 = select i1 %524, double %523, double %518
  %529 = getelementptr inbounds nuw [8 x i8], ptr @run.lw, i64 %527
  %530 = load double, ptr %529, align 8, !tbaa !24
  %531 = fcmp ogt double %530, %528
  %532 = trunc nuw nsw i64 %527 to i32
  %533 = select i1 %531, i32 %532, i32 %526
  %534 = add nuw nsw i64 %519, 2
  %535 = select i1 %531, double %530, double %528
  %536 = add nuw i64 %521, 2
  %537 = icmp eq i64 %536, %493
  br i1 %537, label %494, label %517, !llvm.loop !44

538:                                              ; preds = %544, %511
  %539 = phi double [ %512, %511 ], [ %514, %544 ]
  %540 = phi i64 [ 0, %511 ], [ %515, %544 ]
  %541 = phi double [ 0.000000e+00, %511 ], [ %551, %544 ]
  %542 = fdiv double 1.000000e+00, %541
  %543 = fcmp ult double %542, f0x3FEE666666666666
  br i1 %543, label %563, label %554

544:                                              ; preds = %513, %544
  %545 = phi i64 [ 0, %513 ], [ %552, %544 ]
  %546 = phi double [ 0.000000e+00, %513 ], [ %551, %544 ]
  %547 = getelementptr inbounds nuw [8 x i8], ptr @run.lw, i64 %545
  %548 = load double, ptr %547, align 8, !tbaa !24
  %549 = fsub double %548, %514
  %550 = tail call double @exp(double noundef %549) #15
  %551 = fadd double %546, %550
  %552 = add nuw nsw i64 %545, 1
  %553 = icmp eq i64 %552, %516
  br i1 %553, label %538, label %544, !llvm.loop !45

554:                                              ; preds = %538
  %555 = load i32, ptr %3, align 4, !tbaa !20
  %556 = add nsw i32 %555, 1
  store i32 %556, ptr %3, align 4, !tbaa !20
  %557 = getelementptr inbounds nuw [8 x i8], ptr @run.C, i64 %540
  %558 = load i64, ptr %557, align 8, !tbaa !13
  %559 = icmp eq i64 %558, 2098176
  br i1 %559, label %563, label %560

560:                                              ; preds = %554
  %561 = load i32, ptr %4, align 4, !tbaa !20
  %562 = add nsw i32 %561, 1
  store i32 %562, ptr %4, align 4, !tbaa !20
  br label %563

563:                                              ; preds = %554, %560, %538
  %564 = uitofp nneg i32 %487 to double
  %565 = load double, ptr %5, align 8, !tbaa !24
  %566 = fadd double %565, %564
  store double %566, ptr %5, align 8, !tbaa !24
  br i1 %77, label %567, label %569

567:                                              ; preds = %563
  %568 = zext nneg i32 %73 to i64
  br label %574

569:                                              ; preds = %586, %563
  %570 = phi double [ 0.000000e+00, %563 ], [ %587, %586 ]
  %571 = fsub double 1.000000e+00, %570
  %572 = load double, ptr %6, align 8, !tbaa !24
  %573 = tail call double @llvm.fmuladd.f64(double %571, double %571, double %572)
  store double %573, ptr %6, align 8, !tbaa !24
  call void @llvm.lifetime.end.p0(ptr nonnull %8) #15
  ret void

574:                                              ; preds = %567, %586
  %575 = phi i64 [ 0, %567 ], [ %588, %586 ]
  %576 = phi double [ 0.000000e+00, %567 ], [ %587, %586 ]
  %577 = getelementptr inbounds nuw [8 x i8], ptr @run.C, i64 %575
  %578 = load i64, ptr %577, align 8, !tbaa !13
  %579 = icmp eq i64 %578, 2098176
  br i1 %579, label %580, label %586

580:                                              ; preds = %574
  %581 = getelementptr inbounds nuw [8 x i8], ptr @run.lw, i64 %575
  %582 = load double, ptr %581, align 8, !tbaa !24
  %583 = fsub double %582, %539
  %584 = tail call double @exp(double noundef %583) #15
  %585 = fdiv double %584, %541
  br label %586

586:                                              ; preds = %574, %580
  %587 = phi double [ %585, %580 ], [ %576, %574 ]
  %588 = add nuw nsw i64 %575, 1
  %589 = icmp eq i64 %588, %568
  br i1 %589, label %569, label %574, !llvm.loop !46
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #2

; Function Attrs: nofree nounwind
declare noundef i32 @printf(ptr noundef readonly captures(none), ...) local_unnamed_addr #4

; Function Attrs: nofree norecurse nosync nounwind sspstrong memory(readwrite, argmem: none, inaccessiblemem: none, target_mem: none) uwtable
define internal fastcc void @build(i32 noundef %0) unnamed_addr #5 {
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(256) @adj, i8 0, i64 256, i1 false)
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(4096) @mult, i8 0, i64 4096, i1 false)
  br label %4

2:                                                ; preds = %4
  %3 = load i64, ptr @rs, align 8
  br label %22

4:                                                ; preds = %14, %1
  %5 = phi i64 [ 0, %1 ], [ %15, %14 ]
  %6 = or disjoint i64 %5, 1
  %7 = shl nuw nsw i64 2, %5
  %8 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %5
  %9 = load i64, ptr %8, align 16, !tbaa !13
  %10 = or i64 %9, %7
  store i64 %10, ptr %8, align 16, !tbaa !13
  %11 = getelementptr inbounds nuw [128 x i8], ptr @mult, i64 %5
  %12 = getelementptr inbounds nuw [4 x i8], ptr %11, i64 %6
  store i32 %0, ptr %12, align 4, !tbaa !20
  %13 = icmp eq i64 %5, 30
  br i1 %13, label %2, label %14

14:                                               ; preds = %4
  %15 = add nuw nsw i64 %5, 2
  %16 = shl nuw nsw i64 4, %5
  %17 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %6
  %18 = load i64, ptr %17, align 8, !tbaa !13
  %19 = or i64 %18, %16
  store i64 %19, ptr %17, align 8, !tbaa !13
  %20 = getelementptr inbounds nuw [128 x i8], ptr @mult, i64 %6
  %21 = getelementptr inbounds nuw [4 x i8], ptr %20, i64 %15
  store i32 %0, ptr %21, align 8, !tbaa !20
  br label %4

22:                                               ; preds = %2, %45
  %23 = phi i64 [ 0, %2 ], [ %47, %45 ]
  %24 = phi i64 [ %3, %2 ], [ %46, %45 ]
  %25 = icmp samesign ult i64 %23, 29
  br i1 %25, label %26, label %45

26:                                               ; preds = %22
  %27 = shl i64 %24, 13
  %28 = xor i64 %27, %24
  %29 = lshr i64 %28, 7
  %30 = xor i64 %29, %28
  %31 = shl i64 %30, 17
  %32 = xor i64 %31, %30
  store i64 %32, ptr @rs, align 8, !tbaa !13
  %33 = lshr i64 %32, 11
  %34 = uitofp nneg i64 %33 to double
  %35 = fmul nnan double %34, f0x3CA0000000000000
  %36 = fcmp olt double %35, 5.000000e-01
  br i1 %36, label %37, label %45

37:                                               ; preds = %26
  %38 = shl nuw nsw i64 8, %23
  %39 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %23
  %40 = load i64, ptr %39, align 8, !tbaa !13
  %41 = or i64 %40, %38
  store i64 %41, ptr %39, align 8, !tbaa !13
  %42 = getelementptr inbounds nuw [128 x i8], ptr @mult, i64 %23
  %43 = getelementptr inbounds nuw [4 x i8], ptr %42, i64 %23
  %44 = getelementptr inbounds nuw i8, ptr %43, i64 12
  store i32 %0, ptr %44, align 4, !tbaa !20
  br label %45

45:                                               ; preds = %22, %26, %37
  %46 = phi i64 [ %24, %22 ], [ %32, %26 ], [ %32, %37 ]
  %47 = add nuw nsw i64 %23, 1
  %48 = icmp eq i64 %47, 32
  br i1 %48, label %50, label %22, !llvm.loop !47

49:                                               ; preds = %73
  ret void

50:                                               ; preds = %45, %73
  %51 = phi i64 [ %75, %73 ], [ 0, %45 ]
  %52 = phi i64 [ %74, %73 ], [ %46, %45 ]
  %53 = icmp samesign ult i64 %51, 27
  br i1 %53, label %54, label %73

54:                                               ; preds = %50
  %55 = shl i64 %52, 13
  %56 = xor i64 %55, %52
  %57 = lshr i64 %56, 7
  %58 = xor i64 %57, %56
  %59 = shl i64 %58, 17
  %60 = xor i64 %59, %58
  store i64 %60, ptr @rs, align 8, !tbaa !13
  %61 = lshr i64 %60, 11
  %62 = uitofp nneg i64 %61 to double
  %63 = fmul nnan double %62, f0x3CA0000000000000
  %64 = fcmp olt double %63, 5.000000e-01
  br i1 %64, label %65, label %73

65:                                               ; preds = %54
  %66 = shl nuw nsw i64 32, %51
  %67 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %51
  %68 = load i64, ptr %67, align 8, !tbaa !13
  %69 = or i64 %68, %66
  store i64 %69, ptr %67, align 8, !tbaa !13
  %70 = getelementptr inbounds nuw [128 x i8], ptr @mult, i64 %51
  %71 = getelementptr inbounds nuw [4 x i8], ptr %70, i64 %51
  %72 = getelementptr inbounds nuw i8, ptr %71, i64 20
  store i32 %0, ptr %72, align 4, !tbaa !20
  br label %73

73:                                               ; preds = %50, %54, %65
  %74 = phi i64 [ %52, %50 ], [ %60, %54 ], [ %60, %65 ]
  %75 = add nuw nsw i64 %51, 1
  %76 = icmp eq i64 %75, 32
  br i1 %76, label %49, label %50, !llvm.loop !48
}

; Function Attrs: nofree nounwind
declare noalias noundef ptr @fopen(ptr noundef readonly captures(none), ptr noundef readonly captures(none)) local_unnamed_addr #4

; Function Attrs: nofree nounwind
declare noundef i32 @fprintf(ptr noundef captures(none), ptr noundef readonly captures(none), ...) local_unnamed_addr #4

; Function Attrs: nofree nounwind
declare noundef i32 @fclose(ptr noundef captures(none)) local_unnamed_addr #4

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #6

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.cttz.i64(i64, i1 immarg) #7

; Function Attrs: mustprogress nocallback nofree nounwind willreturn
declare i64 @strtol(ptr noundef readonly, ptr noundef captures(none), i32 noundef) local_unnamed_addr #8

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(errnomem: write)
declare double @exp(double noundef) local_unnamed_addr #9

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(errnomem: write)
declare double @log(double noundef) local_unnamed_addr #9

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #10

; Function Attrs: nofree nounwind
declare noundef i32 @puts(ptr noundef readonly captures(none)) local_unnamed_addr #11

; Function Attrs: nofree nounwind
declare noundef i64 @fwrite(ptr noundef readonly captures(none), i64 noundef, i64 noundef, ptr noundef captures(none)) local_unnamed_addr #11

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.log.f64(double) #12

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write)
declare void @llvm.assume(i1 noundef) #13

attributes #0 = { nofree nounwind sspstrong uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #3 = { nofree norecurse nosync nounwind sspstrong memory(readwrite, inaccessiblemem: none, target_mem: none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nofree nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nofree norecurse nosync nounwind sspstrong memory(readwrite, argmem: none, inaccessiblemem: none, target_mem: none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #6 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #7 = { mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #8 = { mustprogress nocallback nofree nounwind willreturn "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #9 = { mustprogress nocallback nofree nosync nounwind willreturn memory(errnomem: write) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #10 = { mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #11 = { nofree nounwind }
attributes #12 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #13 = { nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write) }
attributes #14 = { nounwind willreturn memory(read) }
attributes #15 = { nounwind }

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
!9 = !{!10, !10, i64 0}
!10 = !{!"p1 omnipotent char", !11, i64 0}
!11 = !{!"any pointer", !7, i64 0}
!12 = distinct !{null}
!13 = !{!14, !14, i64 0}
!14 = !{!"long", !7, i64 0}
!15 = distinct !{!15, !16}
!16 = !{!"llvm.loop.mustprogress"}
!17 = distinct !{!17, !16}
!18 = distinct !{!18, !16}
!19 = distinct !{!19, !16}
!20 = !{!6, !6, i64 0}
!21 = distinct !{!21, !16}
!22 = distinct !{!22, !16}
!23 = distinct !{!23, !16}
!24 = !{!25, !25, i64 0}
!25 = !{!"double", !7, i64 0}
!26 = distinct !{!26, !16}
!27 = distinct !{!27, !16}
!28 = distinct !{!28, !16}
!29 = distinct !{!29, !16, !30, !31}
!30 = !{!"llvm.loop.isvectorized", i32 1}
!31 = !{!"llvm.loop.unroll.runtime.disable"}
!32 = distinct !{!32, !16}
!33 = distinct !{!33, !16, !31, !30}
!34 = distinct !{!34, !16}
!35 = distinct !{!35, !16}
!36 = distinct !{!36, !16}
!37 = distinct !{!37, !16}
!38 = distinct !{!38, !16}
!39 = distinct !{!39, !16}
!40 = distinct !{!40, !16, !30, !31}
!41 = distinct !{!41, !16}
!42 = distinct !{!42, !16}
!43 = distinct !{!43, !16}
!44 = distinct !{!44, !16}
!45 = distinct !{!45, !16}
!46 = distinct !{!46, !16}
!47 = distinct !{!47, !16}
!48 = distinct !{!48, !16}
