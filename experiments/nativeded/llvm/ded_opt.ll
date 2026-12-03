; ModuleID = 'llvm/ded_O0.ll'
source_filename = "src/ded.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

%struct.Node = type { i64 }

@.str = private unnamed_addr constant [12 x i8] c"--emit-maru\00", align 1
@.str.1 = private unnamed_addr constant [32 x i8] c"NATIVEDED-C q=3 ok=%d certs=%d\0A\00", align 1
@.str.2 = private unnamed_addr constant [4 x i8] c"%s\0A\00", align 1
@.str.3 = private unnamed_addr constant [17 x i8] c"NATIVEDED-C-PASS\00", align 1
@.str.4 = private unnamed_addr constant [17 x i8] c"NATIVEDED-C-FAIL\00", align 1
@blocked = internal unnamed_addr global [16 x i32] zeroinitializer, align 16
@nblocked = internal unnamed_addr global i1 false, align 4
@g = internal unnamed_addr global [16 x %struct.Node] zeroinitializer, align 16
@.str.5 = private unnamed_addr constant [2 x i8] c"w\00", align 1
@.str.6 = private unnamed_addr constant [54 x i8] c";; \EC\9E\90\EB\8F\99 \EC\83\9D\EC\84\B1 (ded.c --emit-maru). \EC\88\98\EC\A0\95 \EA\B8\88\EC\A7\80.\0A\00", align 1
@.str.7 = private unnamed_addr constant [19 x i8] c"(define ded-n %d)\0A\00", align 1
@.str.8 = private unnamed_addr constant [24 x i8] c"(define ded-edges (list\00", align 1
@.str.9 = private unnamed_addr constant [14 x i8] c" (list %d %d)\00", align 1
@.str.10 = private unnamed_addr constant [4 x i8] c"))\0A\00", align 1
@.str.11 = private unnamed_addr constant [26 x i8] c"(define ded-blocked (list\00", align 1
@.str.12 = private unnamed_addr constant [4 x i8] c" %d\00", align 1
@__const.emit_maru.qs = private unnamed_addr constant [3 x [3 x i32]] [[3 x i32] [i32 0, i32 3, i32 2], [3 x i32] [i32 0, i32 15, i32 20], [3 x i32] [i32 4, i32 8, i32 20]], align 16
@.str.13 = private unnamed_addr constant [36 x i8] c"(define q%d (list %d %d %d %d (list\00", align 1
@.str.14 = private unnamed_addr constant [5 x i8] c")))\0A\00", align 1
@.str.15 = private unnamed_addr constant [49 x i8] c"NATIVEDED-EMIT path=%s n=%d edges=%d blocked=%d\0A\00", align 1

; Function Attrs: noinline nounwind optnone sspstrong uwtable
define dso_local i32 @main(i32 noundef %0, ptr noundef %1) local_unnamed_addr #0 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca ptr, align 8
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca [3 x [3 x i32]], align 16
  %9 = alloca i32, align 4
  %10 = alloca i32, align 4
  %11 = alloca i32, align 4
  %12 = alloca i32, align 4
  %13 = alloca i64, align 8
  %14 = alloca i32, align 4
  %15 = alloca [64 x i32], align 16
  %16 = alloca i32, align 4
  %17 = alloca i32, align 4
  store i32 0, ptr %3, align 4
  store i32 %0, ptr %4, align 4
  store ptr %1, ptr %5, align 8
  call fastcc void @build_fixture()
  %18 = load i32, ptr %4, align 4
  %19 = icmp sge i32 %18, 3
  br i1 %19, label %20, label %30

20:                                               ; preds = %2
  %21 = load ptr, ptr %5, align 8
  %22 = getelementptr inbounds nuw ptr, ptr %21, i64 1
  %23 = load ptr, ptr %22, align 8
  %24 = call i32 @strcmp(ptr noundef %23, ptr noundef @.str) #4
  %25 = icmp eq i32 %24, 0
  br i1 %25, label %26, label %30

26:                                               ; preds = %20
  %27 = load ptr, ptr %5, align 8
  %28 = getelementptr inbounds nuw ptr, ptr %27, i64 2
  %29 = load ptr, ptr %28, align 8
  call fastcc void @emit_maru(ptr noundef %29)
  store i32 0, ptr %3, align 4
  br label %113

30:                                               ; preds = %20, %2
  store i32 0, ptr %6, align 4
  store i32 0, ptr %7, align 4
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %8, ptr align 16 @__const.emit_maru.qs, i64 36, i1 false)
  store i32 0, ptr %9, align 4
  br label %31

31:                                               ; preds = %97, %30
  %32 = load i32, ptr %9, align 4
  %33 = icmp slt i32 %32, 3
  br i1 %33, label %34, label %100

34:                                               ; preds = %31
  %35 = load i32, ptr %9, align 4
  %36 = sext i32 %35 to i64
  %37 = getelementptr inbounds [3 x [3 x i32]], ptr %8, i64 0, i64 %36
  %38 = getelementptr inbounds nuw [3 x i32], ptr %37, i64 0, i64 0
  %39 = load i32, ptr %38, align 4
  store i32 %39, ptr %10, align 4
  %40 = load i32, ptr %9, align 4
  %41 = sext i32 %40 to i64
  %42 = getelementptr inbounds [3 x [3 x i32]], ptr %8, i64 0, i64 %41
  %43 = getelementptr inbounds nuw [3 x i32], ptr %42, i64 0, i64 1
  %44 = load i32, ptr %43, align 4
  store i32 %44, ptr %11, align 4
  %45 = load i32, ptr %9, align 4
  %46 = sext i32 %45 to i64
  %47 = getelementptr inbounds [3 x [3 x i32]], ptr %8, i64 0, i64 %46
  %48 = getelementptr inbounds nuw [3 x i32], ptr %47, i64 0, i64 2
  %49 = load i32, ptr %48, align 4
  store i32 %49, ptr %12, align 4
  %50 = load i32, ptr %10, align 4
  %51 = load i32, ptr %12, align 4
  %52 = call fastcc i64 @reach_from(i32 noundef %50, i32 noundef %51)
  store i64 %52, ptr %13, align 8
  %53 = load i64, ptr %13, align 8
  %54 = load i32, ptr %11, align 4
  %55 = zext i32 %54 to i64
  %56 = lshr i64 %53, %55
  %57 = and i64 %56, 1
  %58 = trunc nuw nsw i64 %57 to i32
  store i32 %58, ptr %14, align 4
  store i32 0, ptr %16, align 4
  %59 = load i32, ptr %14, align 4
  %60 = icmp ne i32 %59, 0
  br i1 %60, label %61, label %67

61:                                               ; preds = %34
  %62 = load i32, ptr %10, align 4
  %63 = load i32, ptr %11, align 4
  %64 = load i32, ptr %12, align 4
  %65 = getelementptr inbounds nuw [64 x i32], ptr %15, i64 0, i64 0
  %66 = call fastcc i32 @make_cert(i32 noundef %62, i32 noundef %63, i32 noundef %64, ptr noundef %65, ptr noundef %16)
  br label %68

67:                                               ; preds = %34
  br label %68

68:                                               ; preds = %67, %61
  %69 = phi i32 [ %66, %61 ], [ 0, %67 ]
  store i32 %69, ptr %17, align 4
  %70 = load i32, ptr %14, align 4
  %71 = icmp ne i32 %70, 0
  br i1 %71, label %72, label %75

72:                                               ; preds = %68
  %73 = load i32, ptr %7, align 4
  %74 = add nsw i32 %73, 1
  store i32 %74, ptr %7, align 4
  br label %75

75:                                               ; preds = %72, %68
  %76 = load i32, ptr %17, align 4
  %77 = load i32, ptr %14, align 4
  %78 = icmp eq i32 %76, %77
  br i1 %78, label %79, label %92

79:                                               ; preds = %75
  %80 = load i32, ptr %17, align 4
  %81 = icmp ne i32 %80, 0
  br i1 %81, label %82, label %90

82:                                               ; preds = %79
  %83 = load i32, ptr %10, align 4
  %84 = load i32, ptr %11, align 4
  %85 = load i32, ptr %12, align 4
  %86 = getelementptr inbounds nuw [64 x i32], ptr %15, i64 0, i64 0
  %87 = load i32, ptr %16, align 4
  %88 = call fastcc i32 @check_cert(i32 noundef %83, i32 noundef %84, i32 noundef %85, ptr noundef %86, i32 noundef %87)
  %89 = icmp ne i32 %88, 0
  br label %90

90:                                               ; preds = %82, %79
  %91 = phi i1 [ true, %79 ], [ %89, %82 ]
  br label %92

92:                                               ; preds = %90, %75
  %93 = phi i1 [ false, %75 ], [ %91, %90 ]
  %94 = zext i1 %93 to i32
  %95 = load i32, ptr %6, align 4
  %96 = add nsw i32 %95, %94
  store i32 %96, ptr %6, align 4
  br label %97

97:                                               ; preds = %92
  %98 = load i32, ptr %9, align 4
  %99 = add nsw i32 %98, 1
  store i32 %99, ptr %9, align 4
  br label %31, !llvm.loop !5

100:                                              ; preds = %31
  %101 = load i32, ptr %6, align 4
  %102 = load i32, ptr %7, align 4
  %103 = call i32 (ptr, ...) @printf(ptr noundef @.str.1, i32 noundef %101, i32 noundef %102)
  %104 = load i32, ptr %6, align 4
  %105 = icmp eq i32 %104, 3
  %106 = zext i1 %105 to i64
  %107 = select i1 %105, ptr @.str.3, ptr @.str.4
  %108 = call i32 (ptr, ...) @printf(ptr noundef @.str.2, ptr noundef %107)
  %109 = load i32, ptr %6, align 4
  %110 = icmp eq i32 %109, 3
  %111 = zext i1 %110 to i64
  %112 = select i1 %110, i32 0, i32 1
  store i32 %112, ptr %3, align 4
  br label %113

113:                                              ; preds = %100, %26
  %114 = load i32, ptr %3, align 4
  ret i32 %114
}

; Function Attrs: noinline nounwind optnone sspstrong uwtable
define internal fastcc void @build_fixture() unnamed_addr #0 {
  %1 = alloca i32, align 4
  store i32 0, ptr %1, align 4
  br label %2

2:                                                ; preds = %10, %0
  %3 = load i32, ptr %1, align 4
  %4 = add nsw i32 %3, 1
  %5 = icmp slt i32 %4, 16
  br i1 %5, label %6, label %13

6:                                                ; preds = %2
  %7 = load i32, ptr %1, align 4
  %8 = load i32, ptr %1, align 4
  %9 = add nsw i32 %8, 1
  call fastcc void @add_edge(i32 noundef %7, i32 noundef %9)
  br label %10

10:                                               ; preds = %6
  %11 = load i32, ptr %1, align 4
  %12 = add nsw i32 %11, 1
  store i32 %12, ptr %1, align 4
  br label %2, !llvm.loop !7

13:                                               ; preds = %2
  call fastcc void @add_edge(i32 noundef 0, i32 noundef 3)
  call fastcc void @add_edge(i32 noundef 2, i32 noundef 7)
  call fastcc void @add_edge(i32 noundef 7, i32 noundef 9)
  store i32 1, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 20), align 4
  store i32 1, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 44), align 4
  store i1 true, ptr @nblocked, align 1
  ret void
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read)
declare i32 @strcmp(ptr noundef captures(none), ptr noundef captures(none)) local_unnamed_addr #1

; Function Attrs: noinline nounwind optnone sspstrong uwtable
define internal fastcc void @emit_maru(ptr noundef %0) unnamed_addr #0 {
  %2 = alloca ptr, align 8
  %3 = alloca ptr, align 8
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca [3 x [3 x i32]], align 16
  %8 = alloca i32, align 4
  %9 = alloca i32, align 4
  %10 = alloca i32, align 4
  %11 = alloca i32, align 4
  %12 = alloca i64, align 8
  %13 = alloca i32, align 4
  %14 = alloca [64 x i32], align 16
  %15 = alloca i32, align 4
  %16 = alloca i32, align 4
  %17 = alloca i32, align 4
  store ptr %0, ptr %2, align 8
  %18 = load ptr, ptr %2, align 8
  %19 = call noalias ptr @fopen(ptr noundef %18, ptr noundef @.str.5)
  store ptr %19, ptr %3, align 8
  %20 = load ptr, ptr %3, align 8
  %21 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %20, ptr noundef @.str.6) #5
  %22 = load ptr, ptr %3, align 8
  %23 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %22, ptr noundef @.str.7, i32 noundef 16) #5
  %24 = load ptr, ptr %3, align 8
  %25 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %24, ptr noundef @.str.8) #5
  store i32 0, ptr %4, align 4
  br label %26

26:                                               ; preds = %48, %1
  %27 = load i32, ptr %4, align 4
  %28 = icmp slt i32 %27, 16
  br i1 %28, label %29, label %51

29:                                               ; preds = %26
  store i32 0, ptr %5, align 4
  br label %30

30:                                               ; preds = %44, %29
  %31 = load i32, ptr %5, align 4
  %32 = icmp slt i32 %31, 16
  br i1 %32, label %33, label %47

33:                                               ; preds = %30
  %34 = load i32, ptr %4, align 4
  %35 = load i32, ptr %5, align 4
  %36 = call fastcc i32 @has_edge(i32 noundef %34, i32 noundef %35)
  %37 = icmp ne i32 %36, 0
  br i1 %37, label %38, label %43

38:                                               ; preds = %33
  %39 = load ptr, ptr %3, align 8
  %40 = load i32, ptr %4, align 4
  %41 = load i32, ptr %5, align 4
  %42 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %39, ptr noundef @.str.9, i32 noundef %40, i32 noundef %41) #5
  br label %43

43:                                               ; preds = %38, %33
  br label %44

44:                                               ; preds = %43
  %45 = load i32, ptr %5, align 4
  %46 = add nsw i32 %45, 1
  store i32 %46, ptr %5, align 4
  br label %30, !llvm.loop !8

47:                                               ; preds = %30
  br label %48

48:                                               ; preds = %47
  %49 = load i32, ptr %4, align 4
  %50 = add nsw i32 %49, 1
  store i32 %50, ptr %4, align 4
  br label %26, !llvm.loop !9

51:                                               ; preds = %26
  %52 = load ptr, ptr %3, align 8
  %53 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %52, ptr noundef @.str.10) #5
  %54 = load ptr, ptr %3, align 8
  %55 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %54, ptr noundef @.str.11) #5
  store i32 0, ptr %6, align 4
  br label %56

56:                                               ; preds = %68, %51
  %57 = load i32, ptr %6, align 4
  %58 = icmp slt i32 %57, 16
  br i1 %58, label %59, label %71

59:                                               ; preds = %56
  %60 = load i32, ptr %6, align 4
  %61 = call fastcc i32 @is_blocked(i32 noundef %60)
  %62 = icmp ne i32 %61, 0
  br i1 %62, label %63, label %67

63:                                               ; preds = %59
  %64 = load ptr, ptr %3, align 8
  %65 = load i32, ptr %6, align 4
  %66 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %64, ptr noundef @.str.12, i32 noundef %65) #5
  br label %67

67:                                               ; preds = %63, %59
  br label %68

68:                                               ; preds = %67
  %69 = load i32, ptr %6, align 4
  %70 = add nsw i32 %69, 1
  store i32 %70, ptr %6, align 4
  br label %56, !llvm.loop !10

71:                                               ; preds = %56
  %72 = load ptr, ptr %3, align 8
  %73 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %72, ptr noundef @.str.10) #5
  call void @llvm.memcpy.p0.p0.i64(ptr align 16 %7, ptr align 16 @__const.emit_maru.qs, i64 36, i1 false)
  store i32 0, ptr %8, align 4
  br label %74

74:                                               ; preds = %141, %71
  %75 = load i32, ptr %8, align 4
  %76 = icmp slt i32 %75, 3
  br i1 %76, label %77, label %144

77:                                               ; preds = %74
  %78 = load i32, ptr %8, align 4
  %79 = sext i32 %78 to i64
  %80 = getelementptr inbounds [3 x [3 x i32]], ptr %7, i64 0, i64 %79
  %81 = getelementptr inbounds nuw [3 x i32], ptr %80, i64 0, i64 0
  %82 = load i32, ptr %81, align 4
  store i32 %82, ptr %9, align 4
  %83 = load i32, ptr %8, align 4
  %84 = sext i32 %83 to i64
  %85 = getelementptr inbounds [3 x [3 x i32]], ptr %7, i64 0, i64 %84
  %86 = getelementptr inbounds nuw [3 x i32], ptr %85, i64 0, i64 1
  %87 = load i32, ptr %86, align 4
  store i32 %87, ptr %10, align 4
  %88 = load i32, ptr %8, align 4
  %89 = sext i32 %88 to i64
  %90 = getelementptr inbounds [3 x [3 x i32]], ptr %7, i64 0, i64 %89
  %91 = getelementptr inbounds nuw [3 x i32], ptr %90, i64 0, i64 2
  %92 = load i32, ptr %91, align 4
  store i32 %92, ptr %11, align 4
  %93 = load i32, ptr %9, align 4
  %94 = load i32, ptr %11, align 4
  %95 = call fastcc i64 @reach_from(i32 noundef %93, i32 noundef %94)
  store i64 %95, ptr %12, align 8
  %96 = load i64, ptr %12, align 8
  %97 = load i32, ptr %10, align 4
  %98 = zext i32 %97 to i64
  %99 = lshr i64 %96, %98
  %100 = and i64 %99, 1
  %101 = trunc nuw nsw i64 %100 to i32
  store i32 %101, ptr %13, align 4
  store i32 0, ptr %15, align 4
  %102 = load i32, ptr %13, align 4
  %103 = icmp ne i32 %102, 0
  br i1 %103, label %104, label %110

104:                                              ; preds = %77
  %105 = load i32, ptr %9, align 4
  %106 = load i32, ptr %10, align 4
  %107 = load i32, ptr %11, align 4
  %108 = getelementptr inbounds nuw [64 x i32], ptr %14, i64 0, i64 0
  %109 = call fastcc i32 @make_cert(i32 noundef %105, i32 noundef %106, i32 noundef %107, ptr noundef %108, ptr noundef %15)
  br label %111

110:                                              ; preds = %77
  br label %111

111:                                              ; preds = %110, %104
  %112 = phi i32 [ %109, %104 ], [ 0, %110 ]
  store i32 %112, ptr %16, align 4
  %113 = load ptr, ptr %3, align 8
  %114 = load i32, ptr %8, align 4
  %115 = load i32, ptr %9, align 4
  %116 = load i32, ptr %10, align 4
  %117 = load i32, ptr %11, align 4
  %118 = load i32, ptr %13, align 4
  %119 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %113, ptr noundef @.str.13, i32 noundef %114, i32 noundef %115, i32 noundef %116, i32 noundef %117, i32 noundef %118) #5
  %120 = load i32, ptr %16, align 4
  %121 = icmp ne i32 %120, 0
  br i1 %121, label %122, label %138

122:                                              ; preds = %111
  store i32 0, ptr %17, align 4
  br label %123

123:                                              ; preds = %134, %122
  %124 = load i32, ptr %17, align 4
  %125 = load i32, ptr %15, align 4
  %126 = icmp slt i32 %124, %125
  br i1 %126, label %127, label %137

127:                                              ; preds = %123
  %128 = load ptr, ptr %3, align 8
  %129 = load i32, ptr %17, align 4
  %130 = sext i32 %129 to i64
  %131 = getelementptr inbounds [64 x i32], ptr %14, i64 0, i64 %130
  %132 = load i32, ptr %131, align 4
  %133 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %128, ptr noundef @.str.12, i32 noundef %132) #5
  br label %134

134:                                              ; preds = %127
  %135 = load i32, ptr %17, align 4
  %136 = add nsw i32 %135, 1
  store i32 %136, ptr %17, align 4
  br label %123, !llvm.loop !11

137:                                              ; preds = %123
  br label %138

138:                                              ; preds = %137, %111
  %139 = load ptr, ptr %3, align 8
  %140 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %139, ptr noundef @.str.14) #5
  br label %141

141:                                              ; preds = %138
  %142 = load i32, ptr %8, align 4
  %143 = add nsw i32 %142, 1
  store i32 %143, ptr %8, align 4
  br label %74, !llvm.loop !12

144:                                              ; preds = %74
  %145 = load ptr, ptr %3, align 8
  %146 = call i32 @fclose(ptr noundef %145)
  %147 = load ptr, ptr %2, align 8
  %.b = load i1, ptr @nblocked, align 1
  %148 = select i1 %.b, i32 2, i32 0
  %149 = call i32 (ptr, ...) @printf(ptr noundef @.str.15, ptr noundef %147, i32 noundef 16, i32 noundef 0, i32 noundef %148)
  ret void
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #2

; Function Attrs: noinline nounwind optnone sspstrong uwtable
define internal fastcc i64 @reach_from(i32 noundef %0, i32 noundef %1) unnamed_addr #0 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i64, align 8
  %6 = alloca i64, align 8
  %7 = alloca i32, align 4
  %8 = alloca i64, align 8
  %9 = alloca i32, align 4
  store i32 %0, ptr %3, align 4
  store i32 %1, ptr %4, align 4
  %10 = load i32, ptr %3, align 4
  %11 = zext i32 %10 to i64
  %12 = shl nuw i64 1, %11
  store i64 %12, ptr %5, align 8
  %13 = load i64, ptr %5, align 8
  store i64 %13, ptr %6, align 8
  store i32 0, ptr %7, align 4
  br label %14

14:                                               ; preds = %60, %2
  %15 = load i32, ptr %7, align 4
  %16 = load i32, ptr %4, align 4
  %17 = icmp slt i32 %15, %16
  br i1 %17, label %18, label %21

18:                                               ; preds = %14
  %19 = load i64, ptr %6, align 8
  %20 = icmp ne i64 %19, 0
  br label %21

21:                                               ; preds = %18, %14
  %22 = phi i1 [ false, %14 ], [ %20, %18 ]
  br i1 %22, label %23, label %63

23:                                               ; preds = %21
  store i64 0, ptr %8, align 8
  store i32 0, ptr %9, align 4
  br label %24

24:                                               ; preds = %48, %23
  %25 = load i32, ptr %9, align 4
  %26 = icmp slt i32 %25, 16
  br i1 %26, label %27, label %51

27:                                               ; preds = %24
  %28 = load i64, ptr %6, align 8
  %29 = load i32, ptr %9, align 4
  %30 = zext i32 %29 to i64
  %31 = lshr i64 %28, %30
  %32 = and i64 %31, 1
  %33 = icmp ne i64 %32, 0
  br i1 %33, label %34, label %47

34:                                               ; preds = %27
  %35 = load i32, ptr %9, align 4
  %36 = call fastcc i32 @is_blocked(i32 noundef %35)
  %37 = icmp ne i32 %36, 0
  br i1 %37, label %38, label %39

38:                                               ; preds = %34
  br label %48

39:                                               ; preds = %34
  %40 = load i32, ptr %9, align 4
  %41 = sext i32 %40 to i64
  %42 = getelementptr inbounds [16 x %struct.Node], ptr @g, i64 0, i64 %41
  %43 = getelementptr inbounds nuw %struct.Node, ptr %42, i32 0, i32 0
  %44 = load i64, ptr %43, align 8
  %45 = load i64, ptr %8, align 8
  %46 = or i64 %45, %44
  store i64 %46, ptr %8, align 8
  br label %47

47:                                               ; preds = %39, %27
  br label %48

48:                                               ; preds = %47, %38
  %49 = load i32, ptr %9, align 4
  %50 = add nsw i32 %49, 1
  store i32 %50, ptr %9, align 4
  br label %24, !llvm.loop !13

51:                                               ; preds = %24
  %52 = load i64, ptr %5, align 8
  %53 = xor i64 %52, -1
  %54 = load i64, ptr %8, align 8
  %55 = and i64 %54, %53
  store i64 %55, ptr %8, align 8
  %56 = load i64, ptr %8, align 8
  %57 = load i64, ptr %5, align 8
  %58 = or i64 %57, %56
  store i64 %58, ptr %5, align 8
  %59 = load i64, ptr %8, align 8
  store i64 %59, ptr %6, align 8
  br label %60

60:                                               ; preds = %51
  %61 = load i32, ptr %7, align 4
  %62 = add nsw i32 %61, 1
  store i32 %62, ptr %7, align 4
  br label %14, !llvm.loop !14

63:                                               ; preds = %21
  %64 = load i64, ptr %5, align 8
  ret i64 %64
}

; Function Attrs: noinline nounwind optnone sspstrong uwtable
define internal fastcc i32 @make_cert(i32 noundef %0, i32 noundef %1, i32 noundef %2, ptr noundef nonnull %3, ptr noundef nonnull %4) unnamed_addr #0 {
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  %9 = alloca i32, align 4
  %10 = alloca ptr, align 8
  %11 = alloca ptr, align 8
  %12 = alloca [16 x i32], align 16
  %13 = alloca i32, align 4
  %14 = alloca [16 x i32], align 16
  %15 = alloca i32, align 4
  %16 = alloca i32, align 4
  %17 = alloca i32, align 4
  %18 = alloca [16 x i32], align 16
  %19 = alloca i32, align 4
  %20 = alloca i32, align 4
  %21 = alloca i32, align 4
  %22 = alloca i32, align 4
  %23 = alloca [16 x i32], align 16
  %24 = alloca i32, align 4
  %25 = alloca i32, align 4
  %26 = alloca i32, align 4
  store i32 %0, ptr %7, align 4
  store i32 %1, ptr %8, align 4
  store i32 %2, ptr %9, align 4
  store ptr %3, ptr %10, align 8
  store ptr %4, ptr %11, align 8
  store i32 0, ptr %13, align 4
  br label %27

27:                                               ; preds = %34, %5
  %28 = load i32, ptr %13, align 4
  %29 = icmp slt i32 %28, 16
  br i1 %29, label %30, label %37

30:                                               ; preds = %27
  %31 = load i32, ptr %13, align 4
  %32 = sext i32 %31 to i64
  %33 = getelementptr inbounds [16 x i32], ptr %12, i64 0, i64 %32
  store i32 -2, ptr %33, align 4
  br label %34

34:                                               ; preds = %30
  %35 = load i32, ptr %13, align 4
  %36 = add nsw i32 %35, 1
  store i32 %36, ptr %13, align 4
  br label %27, !llvm.loop !15

37:                                               ; preds = %27
  %38 = load i32, ptr %7, align 4
  %39 = sext i32 %38 to i64
  %40 = getelementptr inbounds [16 x i32], ptr %12, i64 0, i64 %39
  store i32 -1, ptr %40, align 4
  store i32 1, ptr %15, align 4
  %41 = load i32, ptr %7, align 4
  %42 = getelementptr inbounds nuw [16 x i32], ptr %14, i64 0, i64 0
  store i32 %41, ptr %42, align 16
  store i32 0, ptr %16, align 4
  br label %43

43:                                               ; preds = %117, %37
  %44 = load i32, ptr %16, align 4
  %45 = load i32, ptr %9, align 4
  %46 = icmp slt i32 %44, %45
  br i1 %46, label %47, label %50

47:                                               ; preds = %43
  %48 = load i32, ptr %15, align 4
  %49 = icmp ne i32 %48, 0
  br label %50

50:                                               ; preds = %47, %43
  %51 = phi i1 [ false, %43 ], [ %49, %47 ]
  br i1 %51, label %52, label %120

52:                                               ; preds = %50
  store i32 0, ptr %17, align 4
  store i32 0, ptr %19, align 4
  br label %53

53:                                               ; preds = %96, %52
  %54 = load i32, ptr %19, align 4
  %55 = load i32, ptr %15, align 4
  %56 = icmp slt i32 %54, %55
  br i1 %56, label %57, label %99

57:                                               ; preds = %53
  %58 = load i32, ptr %19, align 4
  %59 = sext i32 %58 to i64
  %60 = getelementptr inbounds [16 x i32], ptr %14, i64 0, i64 %59
  %61 = load i32, ptr %60, align 4
  store i32 %61, ptr %20, align 4
  %62 = load i32, ptr %20, align 4
  %63 = call fastcc i32 @is_blocked(i32 noundef %62)
  %64 = icmp ne i32 %63, 0
  br i1 %64, label %65, label %66

65:                                               ; preds = %57
  br label %96

66:                                               ; preds = %57
  store i32 0, ptr %21, align 4
  br label %67

67:                                               ; preds = %92, %66
  %68 = load i32, ptr %21, align 4
  %69 = icmp slt i32 %68, 16
  br i1 %69, label %70, label %95

70:                                               ; preds = %67
  %71 = load i32, ptr %20, align 4
  %72 = load i32, ptr %21, align 4
  %73 = call fastcc i32 @has_edge(i32 noundef %71, i32 noundef %72)
  %74 = icmp ne i32 %73, 0
  br i1 %74, label %75, label %91

75:                                               ; preds = %70
  %76 = load i32, ptr %21, align 4
  %77 = sext i32 %76 to i64
  %78 = getelementptr inbounds [16 x i32], ptr %12, i64 0, i64 %77
  %79 = load i32, ptr %78, align 4
  %80 = icmp eq i32 %79, -2
  br i1 %80, label %81, label %91

81:                                               ; preds = %75
  %82 = load i32, ptr %20, align 4
  %83 = load i32, ptr %21, align 4
  %84 = sext i32 %83 to i64
  %85 = getelementptr inbounds [16 x i32], ptr %12, i64 0, i64 %84
  store i32 %82, ptr %85, align 4
  %86 = load i32, ptr %21, align 4
  %87 = load i32, ptr %17, align 4
  %88 = add nsw i32 %87, 1
  store i32 %88, ptr %17, align 4
  %89 = sext i32 %87 to i64
  %90 = getelementptr inbounds [16 x i32], ptr %18, i64 0, i64 %89
  store i32 %86, ptr %90, align 4
  br label %91

91:                                               ; preds = %81, %75, %70
  br label %92

92:                                               ; preds = %91
  %93 = load i32, ptr %21, align 4
  %94 = add nsw i32 %93, 1
  store i32 %94, ptr %21, align 4
  br label %67, !llvm.loop !16

95:                                               ; preds = %67
  br label %96

96:                                               ; preds = %95, %65
  %97 = load i32, ptr %19, align 4
  %98 = add nsw i32 %97, 1
  store i32 %98, ptr %19, align 4
  br label %53, !llvm.loop !17

99:                                               ; preds = %53
  store i32 0, ptr %22, align 4
  br label %100

100:                                              ; preds = %112, %99
  %101 = load i32, ptr %22, align 4
  %102 = load i32, ptr %17, align 4
  %103 = icmp slt i32 %101, %102
  br i1 %103, label %104, label %115

104:                                              ; preds = %100
  %105 = load i32, ptr %22, align 4
  %106 = sext i32 %105 to i64
  %107 = getelementptr inbounds [16 x i32], ptr %18, i64 0, i64 %106
  %108 = load i32, ptr %107, align 4
  %109 = load i32, ptr %22, align 4
  %110 = sext i32 %109 to i64
  %111 = getelementptr inbounds [16 x i32], ptr %14, i64 0, i64 %110
  store i32 %108, ptr %111, align 4
  br label %112

112:                                              ; preds = %104
  %113 = load i32, ptr %22, align 4
  %114 = add nsw i32 %113, 1
  store i32 %114, ptr %22, align 4
  br label %100, !llvm.loop !18

115:                                              ; preds = %100
  %116 = load i32, ptr %17, align 4
  store i32 %116, ptr %15, align 4
  br label %117

117:                                              ; preds = %115
  %118 = load i32, ptr %16, align 4
  %119 = add nsw i32 %118, 1
  store i32 %119, ptr %16, align 4
  br label %43, !llvm.loop !19

120:                                              ; preds = %50
  %121 = load i32, ptr %8, align 4
  %122 = sext i32 %121 to i64
  %123 = getelementptr inbounds [16 x i32], ptr %12, i64 0, i64 %122
  %124 = load i32, ptr %123, align 4
  %125 = icmp eq i32 %124, -2
  br i1 %125, label %126, label %127

126:                                              ; preds = %120
  store i32 0, ptr %6, align 4
  br label %165

127:                                              ; preds = %120
  store i32 0, ptr %24, align 4
  %128 = load i32, ptr %8, align 4
  store i32 %128, ptr %25, align 4
  br label %129

129:                                              ; preds = %132, %127
  %130 = load i32, ptr %25, align 4
  %131 = icmp ne i32 %130, -1
  br i1 %131, label %132, label %142

132:                                              ; preds = %129
  %133 = load i32, ptr %25, align 4
  %134 = load i32, ptr %24, align 4
  %135 = add nsw i32 %134, 1
  store i32 %135, ptr %24, align 4
  %136 = sext i32 %134 to i64
  %137 = getelementptr inbounds [16 x i32], ptr %23, i64 0, i64 %136
  store i32 %133, ptr %137, align 4
  %138 = load i32, ptr %25, align 4
  %139 = sext i32 %138 to i64
  %140 = getelementptr inbounds [16 x i32], ptr %12, i64 0, i64 %139
  %141 = load i32, ptr %140, align 4
  store i32 %141, ptr %25, align 4
  br label %129, !llvm.loop !20

142:                                              ; preds = %129
  store i32 0, ptr %26, align 4
  br label %143

143:                                              ; preds = %159, %142
  %144 = load i32, ptr %26, align 4
  %145 = load i32, ptr %24, align 4
  %146 = icmp slt i32 %144, %145
  br i1 %146, label %147, label %162

147:                                              ; preds = %143
  %148 = load i32, ptr %24, align 4
  %149 = sub nsw i32 %148, 1
  %150 = load i32, ptr %26, align 4
  %151 = sub nsw i32 %149, %150
  %152 = sext i32 %151 to i64
  %153 = getelementptr inbounds [16 x i32], ptr %23, i64 0, i64 %152
  %154 = load i32, ptr %153, align 4
  %155 = load ptr, ptr %10, align 8
  %156 = load i32, ptr %26, align 4
  %157 = sext i32 %156 to i64
  %158 = getelementptr inbounds i32, ptr %155, i64 %157
  store i32 %154, ptr %158, align 4
  br label %159

159:                                              ; preds = %147
  %160 = load i32, ptr %26, align 4
  %161 = add nsw i32 %160, 1
  store i32 %161, ptr %26, align 4
  br label %143, !llvm.loop !21

162:                                              ; preds = %143
  %163 = load i32, ptr %24, align 4
  %164 = load ptr, ptr %11, align 8
  store i32 %163, ptr %164, align 4
  store i32 1, ptr %6, align 4
  br label %165

165:                                              ; preds = %162, %126
  %166 = load i32, ptr %6, align 4
  ret i32 %166
}

; Function Attrs: noinline nounwind optnone sspstrong uwtable
define internal fastcc i32 @check_cert(i32 noundef %0, i32 noundef %1, i32 noundef %2, ptr noundef nonnull %3, i32 noundef %4) unnamed_addr #0 {
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  %9 = alloca i32, align 4
  %10 = alloca ptr, align 8
  %11 = alloca i32, align 4
  %12 = alloca i32, align 4
  %13 = alloca i32, align 4
  %14 = alloca i32, align 4
  store i32 %0, ptr %7, align 4
  store i32 %1, ptr %8, align 4
  store i32 %2, ptr %9, align 4
  store ptr %3, ptr %10, align 8
  store i32 %4, ptr %11, align 4
  %15 = load i32, ptr %11, align 4
  %16 = icmp slt i32 %15, 1
  br i1 %16, label %37, label %17

17:                                               ; preds = %5
  %18 = load ptr, ptr %10, align 8
  %19 = getelementptr inbounds nuw i32, ptr %18, i64 0
  %20 = load i32, ptr %19, align 4
  %21 = load i32, ptr %7, align 4
  %22 = icmp ne i32 %20, %21
  br i1 %22, label %37, label %23

23:                                               ; preds = %17
  %24 = load ptr, ptr %10, align 8
  %25 = load i32, ptr %11, align 4
  %26 = sub nsw i32 %25, 1
  %27 = sext i32 %26 to i64
  %28 = getelementptr inbounds i32, ptr %24, i64 %27
  %29 = load i32, ptr %28, align 4
  %30 = load i32, ptr %8, align 4
  %31 = icmp ne i32 %29, %30
  br i1 %31, label %37, label %32

32:                                               ; preds = %23
  %33 = load i32, ptr %11, align 4
  %34 = sub nsw i32 %33, 1
  %35 = load i32, ptr %9, align 4
  %36 = icmp sgt i32 %34, %35
  br i1 %36, label %37, label %38

37:                                               ; preds = %32, %23, %17, %5
  store i32 0, ptr %6, align 4
  br label %75

38:                                               ; preds = %32
  store i32 0, ptr %12, align 4
  br label %39

39:                                               ; preds = %71, %38
  %40 = load i32, ptr %12, align 4
  %41 = add nsw i32 %40, 1
  %42 = load i32, ptr %11, align 4
  %43 = icmp slt i32 %41, %42
  br i1 %43, label %44, label %74

44:                                               ; preds = %39
  %45 = load ptr, ptr %10, align 8
  %46 = load i32, ptr %12, align 4
  %47 = sext i32 %46 to i64
  %48 = getelementptr inbounds i32, ptr %45, i64 %47
  %49 = load i32, ptr %48, align 4
  store i32 %49, ptr %13, align 4
  %50 = load ptr, ptr %10, align 8
  %51 = load i32, ptr %12, align 4
  %52 = add nsw i32 %51, 1
  %53 = sext i32 %52 to i64
  %54 = getelementptr inbounds i32, ptr %50, i64 %53
  %55 = load i32, ptr %54, align 4
  store i32 %55, ptr %14, align 4
  %56 = load i32, ptr %13, align 4
  %57 = load i32, ptr %14, align 4
  %58 = call fastcc i32 @has_edge(i32 noundef %56, i32 noundef %57)
  %59 = icmp ne i32 %58, 0
  br i1 %59, label %61, label %60

60:                                               ; preds = %44
  store i32 0, ptr %6, align 4
  br label %75

61:                                               ; preds = %44
  %62 = load i32, ptr %14, align 4
  %63 = call fastcc i32 @is_blocked(i32 noundef %62)
  %64 = icmp ne i32 %63, 0
  br i1 %64, label %65, label %70

65:                                               ; preds = %61
  %66 = load i32, ptr %14, align 4
  %67 = load i32, ptr %8, align 4
  %68 = icmp ne i32 %66, %67
  br i1 %68, label %69, label %70

69:                                               ; preds = %65
  store i32 0, ptr %6, align 4
  br label %75

70:                                               ; preds = %65, %61
  br label %71

71:                                               ; preds = %70
  %72 = load i32, ptr %12, align 4
  %73 = add nsw i32 %72, 1
  store i32 %73, ptr %12, align 4
  br label %39, !llvm.loop !22

74:                                               ; preds = %39
  store i32 1, ptr %6, align 4
  br label %75

75:                                               ; preds = %74, %69, %60, %37
  %76 = load i32, ptr %6, align 4
  ret i32 %76
}

; Function Attrs: nofree nounwind
declare noundef i32 @printf(ptr noundef readonly captures(none), ...) local_unnamed_addr #3

; Function Attrs: noinline nounwind optnone sspstrong uwtable
define internal fastcc void @add_edge(i32 noundef %0, i32 noundef range(i32 -2147483647, -2147483648) %1) unnamed_addr #0 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4
  store i32 %1, ptr %4, align 4
  %5 = load i32, ptr %4, align 4
  %6 = zext i32 %5 to i64
  %7 = shl nuw i64 1, %6
  %8 = load i32, ptr %3, align 4
  %9 = sext i32 %8 to i64
  %10 = getelementptr inbounds [16 x %struct.Node], ptr @g, i64 0, i64 %9
  %11 = getelementptr inbounds nuw %struct.Node, ptr %10, i32 0, i32 0
  %12 = load i64, ptr %11, align 8
  %13 = or i64 %12, %7
  store i64 %13, ptr %11, align 8
  ret void
}

; Function Attrs: nofree nounwind
declare noalias noundef ptr @fopen(ptr noundef readonly captures(none), ptr noundef readonly captures(none)) local_unnamed_addr #3

; Function Attrs: nofree nounwind
declare noundef i32 @fprintf(ptr noundef captures(none), ptr noundef readonly captures(none), ...) local_unnamed_addr #3

; Function Attrs: noinline nounwind optnone sspstrong uwtable
define internal fastcc range(i32 0, 2) i32 @has_edge(i32 noundef %0, i32 noundef %1) unnamed_addr #0 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  store i32 %0, ptr %3, align 4
  store i32 %1, ptr %4, align 4
  %5 = load i32, ptr %3, align 4
  %6 = sext i32 %5 to i64
  %7 = getelementptr inbounds [16 x %struct.Node], ptr @g, i64 0, i64 %6
  %8 = getelementptr inbounds nuw %struct.Node, ptr %7, i32 0, i32 0
  %9 = load i64, ptr %8, align 8
  %10 = load i32, ptr %4, align 4
  %11 = zext i32 %10 to i64
  %12 = lshr i64 %9, %11
  %13 = and i64 %12, 1
  %14 = trunc nuw nsw i64 %13 to i32
  ret i32 %14
}

; Function Attrs: noinline nounwind optnone sspstrong uwtable
define internal fastcc i32 @is_blocked(i32 noundef %0) unnamed_addr #0 {
  %2 = alloca i32, align 4
  store i32 %0, ptr %2, align 4
  %3 = load i32, ptr %2, align 4
  %4 = sext i32 %3 to i64
  %5 = getelementptr inbounds [16 x i32], ptr @blocked, i64 0, i64 %4
  %6 = load i32, ptr %5, align 4
  ret i32 %6
}

; Function Attrs: nofree nounwind
declare noundef i32 @fclose(ptr noundef captures(none)) local_unnamed_addr #3

attributes #0 = { noinline nounwind optnone sspstrong uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read) "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #3 = { nofree nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind willreturn memory(read) }
attributes #5 = { nounwind }

!llvm.module.flags = !{!0, !1, !2, !3}
!llvm.ident = !{!4}

!0 = !{i32 8, !"PIC Level", i32 2}
!1 = !{i32 7, !"PIE Level", i32 2}
!2 = !{i32 7, !"uwtable", i32 2}
!3 = !{i32 7, !"frame-pointer", i32 2}
!4 = !{!"clang version 23.1.5"}
!5 = distinct !{!5, !6}
!6 = !{!"llvm.loop.mustprogress"}
!7 = distinct !{!7, !6}
!8 = distinct !{!8, !6}
!9 = distinct !{!9, !6}
!10 = distinct !{!10, !6}
!11 = distinct !{!11, !6}
!12 = distinct !{!12, !6}
!13 = distinct !{!13, !6}
!14 = distinct !{!14, !6}
!15 = distinct !{!15, !6}
!16 = distinct !{!16, !6}
!17 = distinct !{!17, !6}
!18 = distinct !{!18, !6}
!19 = distinct !{!19, !6}
!20 = distinct !{!20, !6}
!21 = distinct !{!21, !6}
!22 = distinct !{!22, !6}
