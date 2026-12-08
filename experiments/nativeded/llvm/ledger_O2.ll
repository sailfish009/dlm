; ModuleID = 'src/ledger.c'
source_filename = "src/ledger.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@.str = private unnamed_addr constant [11 x i8] c"--measured\00", align 1
@.str.1 = private unnamed_addr constant [7 x i8] c"--emit\00", align 1
@.str.3 = private unnamed_addr constant [131 x i8] c"LEDGER labels=assumed unit=%s facts=%d micro=%.1f macro=%.1f match=%.1f extract=%.1f saved=%.2f net=%.1f net_fact_eq=%.1f gate=%d\0A\00", align 1
@.str.4 = private unnamed_addr constant [5 x i8] c"join\00", align 1
@.str.5 = private unnamed_addr constant [4 x i8] c"hop\00", align 1
@.str.6 = private unnamed_addr constant [6 x i8] c"bitop\00", align 1
@.str.7 = private unnamed_addr constant [98 x i8] c"LEDGER labels=assumed breakeven_facts=%.0f (\EB\8B\A8\EC\9C\84 \EB\B6\88\EB\B3\80: \EA\B0\99\EC\9D\80 conv \EA\B3\B1\EC\85\88 \EA\B5\AC\EC\A1\B0) promote=%d\0A\00", align 1
@.str.8 = private unnamed_addr constant [79 x i8] c"LEDGER-NEG-CONTROL promote_saved0=%d promote_savedneg=%d (\EB\91\98 \EB\8B\A4 0\EC\9D\B4\EC\96\B4\EC\95\BC)\0A\00", align 1
@.str.9 = private unnamed_addr constant [77 x i8] c"LEDGER naive breakeven join=%.0f hop=%.0f (\ED\99\98\EC\82\B0 \EB\88\84\EB\9D\BD \E2\86\92 \EB\8B\A8\EC\9C\84 \EC\9D\98\EC\A1\B4)\0A\00", align 1
@.str.10 = private unnamed_addr constant [142 x i8] c"LEDGER-MEASURED labels=measured(match=assumed) unit=optest facts=%d micro=%.2f macro=%.2f match=%.2f extract=%ld saved=%.2f net=%.1f gate=%d\0A\00", align 1
@.str.11 = private unnamed_addr constant [92 x i8] c"LEDGER-MEASURED breakeven_facts=%.1f extract_ops=%ld deriveA_ops=%ld countR_ops=%ld nr=%ld\0A\00", align 1
@.str.12 = private unnamed_addr constant [2 x i8] c"w\00", align 1
@.str.13 = private unnamed_addr constant [79 x i8] c";; \EC\9E\90\EB\8F\99 \EC\83\9D\EC\84\B1: ledger.c --emit\0A(define lg-promote %d)\0A(define lg-rows (list\00", align 1
@.str.14 = private unnamed_addr constant [20 x i8] c" (list %d %d %d %d)\00", align 1
@.str.15 = private unnamed_addr constant [4 x i8] c"))\0A\00", align 1
@.str.16 = private unnamed_addr constant [23 x i8] c"(define lg-mrows (list\00", align 1
@.str.17 = private unnamed_addr constant [21 x i8] c" (list %d %d %ld %d)\00", align 1
@.str.18 = private unnamed_addr constant [26 x i8] c"(define lg-mrows (list))\0A\00", align 1
@.str.19 = private unnamed_addr constant [25 x i8] c"LEDGER-EMIT measured=%d\0A\00", align 1
@.str.21 = private unnamed_addr constant [14 x i8] c"LEDGER-C-PASS\00", align 1
@.str.22 = private unnamed_addr constant [13 x i8] c"LEDGER-C-NEG\00", align 1
@str = private unnamed_addr constant [71 x i8] c"LEDGER unit facts micro macro match extract saved net net_fact_eq gate\00", align 1

; Function Attrs: nofree nounwind sspstrong uwtable
define dso_local range(i32 0, 2) i32 @main(i32 noundef %0, ptr nofree noundef readonly captures(none) %1) local_unnamed_addr #0 {
  %3 = icmp sgt i32 %0, 1
  br i1 %3, label %27, label %4

4:                                                ; preds = %67, %2
  %5 = phi ptr [ null, %2 ], [ %69, %67 ]
  %6 = phi i64 [ 0, %2 ], [ %70, %67 ]
  %7 = phi i64 [ 0, %2 ], [ %71, %67 ]
  %8 = phi i64 [ 0, %2 ], [ %72, %67 ]
  %9 = phi i64 [ 0, %2 ], [ %73, %67 ]
  %10 = phi i32 [ 0, %2 ], [ %74, %67 ]
  %11 = tail call i32 @puts(ptr nonnull dereferenceable(1) @str)
  %12 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.3, ptr noundef nonnull @.str.4, i32 noundef 100, double noundef 4.000000e+00, double noundef 2.000000e+00, double noundef 1.000000e+00, double noundef 1.200000e+02, double noundef 1.000000e+00, double noundef -2.000000e+01, double noundef -2.000000e+01, i32 noundef 0)
  %13 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.3, ptr noundef nonnull @.str.4, i32 noundef 200, double noundef 4.000000e+00, double noundef 2.000000e+00, double noundef 1.000000e+00, double noundef 1.200000e+02, double noundef 1.000000e+00, double noundef 8.000000e+01, double noundef 8.000000e+01, i32 noundef 1)
  %14 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.3, ptr noundef nonnull @.str.4, i32 noundef 400, double noundef 4.000000e+00, double noundef 2.000000e+00, double noundef 1.000000e+00, double noundef 1.200000e+02, double noundef 1.000000e+00, double noundef 2.800000e+02, double noundef 2.800000e+02, i32 noundef 1)
  %15 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.3, ptr noundef nonnull @.str.5, i32 noundef 100, double noundef 2.000000e+00, double noundef 1.000000e+00, double noundef 5.000000e-01, double noundef 6.000000e+01, double noundef 5.000000e-01, double noundef -1.000000e+01, double noundef -2.000000e+01, i32 noundef 0)
  %16 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.3, ptr noundef nonnull @.str.5, i32 noundef 200, double noundef 2.000000e+00, double noundef 1.000000e+00, double noundef 5.000000e-01, double noundef 6.000000e+01, double noundef 5.000000e-01, double noundef 4.000000e+01, double noundef 8.000000e+01, i32 noundef 1)
  %17 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.3, ptr noundef nonnull @.str.5, i32 noundef 400, double noundef 2.000000e+00, double noundef 1.000000e+00, double noundef 5.000000e-01, double noundef 6.000000e+01, double noundef 5.000000e-01, double noundef 1.400000e+02, double noundef 2.800000e+02, i32 noundef 1)
  %18 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.3, ptr noundef nonnull @.str.6, i32 noundef 100, double noundef 5.120000e+02, double noundef 2.560000e+02, double noundef 1.280000e+02, double noundef 1.536000e+04, double noundef 1.280000e+02, double noundef -2.560000e+03, double noundef -2.000000e+01, i32 noundef 0)
  %19 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.3, ptr noundef nonnull @.str.6, i32 noundef 200, double noundef 5.120000e+02, double noundef 2.560000e+02, double noundef 1.280000e+02, double noundef 1.536000e+04, double noundef 1.280000e+02, double noundef 1.024000e+04, double noundef 8.000000e+01, i32 noundef 1)
  %20 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.3, ptr noundef nonnull @.str.6, i32 noundef 400, double noundef 5.120000e+02, double noundef 2.560000e+02, double noundef 1.280000e+02, double noundef 1.536000e+04, double noundef 1.280000e+02, double noundef 3.584000e+04, double noundef 2.800000e+02, i32 noundef 1)
  %21 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.7, double noundef 1.200000e+02, i32 noundef 1)
  %22 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.8, i32 noundef 0, i32 noundef 0)
  %23 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.9, double noundef 6.000000e+01, double noundef 1.200000e+02)
  %24 = icmp ne i32 %10, 0
  %25 = icmp sgt i64 %6, 0
  %26 = select i1 %24, i1 %25, i1 false
  br i1 %26, label %77, label %109

27:                                               ; preds = %2, %67
  %28 = phi i32 [ %74, %67 ], [ 0, %2 ]
  %29 = phi i64 [ %73, %67 ], [ 0, %2 ]
  %30 = phi i64 [ %72, %67 ], [ 0, %2 ]
  %31 = phi i64 [ %71, %67 ], [ 0, %2 ]
  %32 = phi i64 [ %70, %67 ], [ 0, %2 ]
  %33 = phi ptr [ %69, %67 ], [ null, %2 ]
  %34 = phi i32 [ %75, %67 ], [ 1, %2 ]
  %35 = sext i32 %34 to i64
  %36 = getelementptr inbounds [8 x i8], ptr %1, i64 %35
  %37 = load ptr, ptr %36, align 8, !tbaa !9
  %38 = tail call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %37, ptr noundef nonnull dereferenceable(11) @.str) #7
  %39 = icmp eq i32 %38, 0
  br i1 %39, label %40, label %57

40:                                               ; preds = %27
  %41 = add nsw i32 %34, 4
  %42 = icmp slt i32 %41, %0
  br i1 %42, label %43, label %57

43:                                               ; preds = %40
  %44 = getelementptr i8, ptr %36, i64 8
  %45 = load ptr, ptr %44, align 8, !tbaa !9
  %46 = tail call i64 @strtol(ptr noundef nonnull captures(none) %45, ptr noundef null, i32 noundef 10) #8, !inline_history !12
  %47 = getelementptr i8, ptr %36, i64 16
  %48 = load ptr, ptr %47, align 8, !tbaa !9
  %49 = tail call i64 @strtol(ptr noundef nonnull captures(none) %48, ptr noundef null, i32 noundef 10) #8, !inline_history !12
  %50 = getelementptr i8, ptr %36, i64 24
  %51 = load ptr, ptr %50, align 8, !tbaa !9
  %52 = tail call i64 @strtol(ptr noundef nonnull captures(none) %51, ptr noundef null, i32 noundef 10) #8, !inline_history !12
  %53 = sext i32 %41 to i64
  %54 = getelementptr inbounds [8 x i8], ptr %1, i64 %53
  %55 = load ptr, ptr %54, align 8, !tbaa !9
  %56 = tail call i64 @strtol(ptr noundef nonnull captures(none) %55, ptr noundef null, i32 noundef 10) #8, !inline_history !12
  br label %67

57:                                               ; preds = %40, %27
  %58 = tail call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %37, ptr noundef nonnull dereferenceable(7) @.str.1) #7
  %59 = icmp eq i32 %58, 0
  br i1 %59, label %60, label %67

60:                                               ; preds = %57
  %61 = add nsw i32 %34, 1
  %62 = icmp slt i32 %61, %0
  br i1 %62, label %63, label %67

63:                                               ; preds = %60
  %64 = sext i32 %61 to i64
  %65 = getelementptr inbounds [8 x i8], ptr %1, i64 %64
  %66 = load ptr, ptr %65, align 8, !tbaa !9
  br label %67

67:                                               ; preds = %43, %63, %60, %57
  %68 = phi i32 [ %41, %43 ], [ %61, %63 ], [ %34, %60 ], [ %34, %57 ]
  %69 = phi ptr [ %33, %43 ], [ %66, %63 ], [ %33, %60 ], [ %33, %57 ]
  %70 = phi i64 [ %56, %43 ], [ %32, %63 ], [ %32, %60 ], [ %32, %57 ]
  %71 = phi i64 [ %52, %43 ], [ %31, %63 ], [ %31, %60 ], [ %31, %57 ]
  %72 = phi i64 [ %49, %43 ], [ %30, %63 ], [ %30, %60 ], [ %30, %57 ]
  %73 = phi i64 [ %46, %43 ], [ %29, %63 ], [ %29, %60 ], [ %29, %57 ]
  %74 = phi i32 [ 1, %43 ], [ %28, %63 ], [ %28, %60 ], [ %28, %57 ]
  %75 = add nsw i32 %68, 1
  %76 = icmp slt i32 %75, %0
  br i1 %76, label %27, label %4, !llvm.loop !13

77:                                               ; preds = %4
  %78 = add nsw i64 %9, %8
  %79 = uitofp nneg i64 %6 to double
  %80 = sitofp i64 %8 to double
  %81 = sitofp i64 %78 to double
  %82 = insertelement <2 x double> poison, double %81, i64 0
  %83 = insertelement <2 x double> %82, double %80, i64 1
  %84 = insertelement <2 x double> poison, double %79, i64 0
  %85 = shufflevector <2 x double> %84, <2 x double> poison, <2 x i32> zeroinitializer
  %86 = fdiv <2 x double> %83, %85
  %87 = extractelement <2 x double> %86, i64 1
  %88 = fadd double %87, 1.000000e+00
  %89 = extractelement <2 x double> %86, i64 0
  %90 = fsub double %89, %88
  %91 = sitofp i64 %7 to double
  %92 = fneg double %91
  %93 = tail call double @llvm.fmuladd.f64(double %90, double 1.000000e+02, double %92)
  %94 = fcmp ogt double %93, 0.000000e+00
  %95 = zext i1 %94 to i32
  %96 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.10, i32 noundef 100, double noundef %89, double noundef %87, double noundef 1.000000e+00, i64 noundef %7, double noundef %90, double noundef %93, i32 noundef %95)
  %97 = tail call double @llvm.fmuladd.f64(double %90, double 2.000000e+02, double %92)
  %98 = fcmp ogt double %97, 0.000000e+00
  %99 = zext i1 %98 to i32
  %100 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.10, i32 noundef 200, double noundef %89, double noundef %87, double noundef 1.000000e+00, i64 noundef %7, double noundef %90, double noundef %97, i32 noundef %99)
  %101 = tail call double @llvm.fmuladd.f64(double %90, double 4.000000e+02, double %92)
  %102 = fcmp ogt double %101, 0.000000e+00
  %103 = zext i1 %102 to i32
  %104 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.10, i32 noundef 400, double noundef %89, double noundef %87, double noundef 1.000000e+00, i64 noundef %7, double noundef %90, double noundef %101, i32 noundef %103)
  %105 = fcmp ogt double %90, 0.000000e+00
  %106 = fdiv double %91, %90
  %107 = select i1 %105, double %106, double -1.000000e+00
  %108 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.11, double noundef %107, i64 noundef %7, i64 noundef %9, i64 noundef %8, i64 noundef %6)
  br label %109

109:                                              ; preds = %77, %4
  %110 = phi double [ %90, %77 ], [ 0.000000e+00, %4 ]
  %111 = icmp eq ptr %5, null
  br i1 %111, label %155, label %112

112:                                              ; preds = %109
  %113 = tail call noalias ptr @fopen(ptr noundef nonnull %5, ptr noundef nonnull @.str.12)
  %114 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %113, ptr noundef nonnull @.str.13, i32 noundef 1) #8
  %115 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %113, ptr noundef nonnull @.str.14, i32 noundef 100, i32 noundef 10, i32 noundef 1200, i32 noundef -200) #8
  %116 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %113, ptr noundef nonnull @.str.14, i32 noundef 200, i32 noundef 10, i32 noundef 1200, i32 noundef 800) #8
  %117 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %113, ptr noundef nonnull @.str.14, i32 noundef 400, i32 noundef 10, i32 noundef 1200, i32 noundef 2800) #8
  %118 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %113, ptr noundef nonnull @.str.14, i32 noundef 100, i32 noundef 5, i32 noundef 600, i32 noundef -100) #8
  %119 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %113, ptr noundef nonnull @.str.14, i32 noundef 200, i32 noundef 5, i32 noundef 600, i32 noundef 400) #8
  %120 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %113, ptr noundef nonnull @.str.14, i32 noundef 400, i32 noundef 5, i32 noundef 600, i32 noundef 1400) #8
  %121 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %113, ptr noundef nonnull @.str.14, i32 noundef 100, i32 noundef 1280, i32 noundef 153600, i32 noundef -25600) #8
  %122 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %113, ptr noundef nonnull @.str.14, i32 noundef 200, i32 noundef 1280, i32 noundef 153600, i32 noundef 102400) #8
  %123 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %113, ptr noundef nonnull @.str.14, i32 noundef 400, i32 noundef 1280, i32 noundef 153600, i32 noundef 358400) #8
  %124 = tail call i64 @fwrite(ptr nonnull @.str.15, i64 3, i64 1, ptr %113)
  br i1 %26, label %125, label %150

125:                                              ; preds = %112
  %126 = tail call i64 @fwrite(ptr nonnull @.str.16, i64 22, i64 1, ptr %113)
  %127 = fmul double %110, 1.000000e+01
  %128 = fptosi double %127 to i32
  %129 = mul nsw i64 %7, 10
  %130 = sitofp i64 %7 to double
  %131 = fneg double %130
  %132 = insertelement <2 x double> poison, double %110, i64 0
  %133 = shufflevector <2 x double> %132, <2 x double> poison, <2 x i32> zeroinitializer
  %134 = insertelement <2 x double> poison, double %131, i64 0
  %135 = shufflevector <2 x double> %134, <2 x double> poison, <2 x i32> zeroinitializer
  %136 = tail call <2 x double> @llvm.fmuladd.v2f64(<2 x double> %133, <2 x double> <double 1.000000e+02, double 2.000000e+02>, <2 x double> %135)
  %137 = extractelement <2 x double> %136, i64 0
  %138 = fmul double %137, 1.000000e+01
  %139 = fptosi double %138 to i32
  %140 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %113, ptr noundef nonnull @.str.17, i32 noundef 100, i32 noundef %128, i64 noundef %129, i32 noundef %139) #8
  %141 = extractelement <2 x double> %136, i64 1
  %142 = fmul double %141, 1.000000e+01
  %143 = fptosi double %142 to i32
  %144 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %113, ptr noundef nonnull @.str.17, i32 noundef 200, i32 noundef %128, i64 noundef %129, i32 noundef %143) #8
  %145 = tail call double @llvm.fmuladd.f64(double %110, double 4.000000e+02, double %131)
  %146 = fmul double %145, 1.000000e+01
  %147 = fptosi double %146 to i32
  %148 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %113, ptr noundef nonnull @.str.17, i32 noundef 400, i32 noundef %128, i64 noundef %129, i32 noundef %147) #8
  %149 = tail call i64 @fwrite(ptr nonnull @.str.15, i64 3, i64 1, ptr %113)
  br label %152

150:                                              ; preds = %112
  %151 = tail call i64 @fwrite(ptr nonnull @.str.18, i64 25, i64 1, ptr %113)
  br label %152

152:                                              ; preds = %150, %125
  %153 = tail call i32 @fclose(ptr noundef %113)
  %154 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.19, i32 noundef %10)
  br label %155

155:                                              ; preds = %152, %109
  %156 = fcmp ule double %110, 0.000000e+00
  %157 = and i1 %24, %156
  %158 = select i1 %157, ptr @.str.22, ptr @.str.21
  %159 = tail call i32 @puts(ptr nonnull dereferenceable(1) %158)
  %160 = zext i1 %157 to i32
  ret i32 %160
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read)
declare i32 @strcmp(ptr noundef captures(none), ptr noundef captures(none)) local_unnamed_addr #1

; Function Attrs: nofree nounwind
declare noundef i32 @printf(ptr noundef readonly captures(none), ...) local_unnamed_addr #2

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #3

; Function Attrs: nofree nounwind
declare noalias noundef ptr @fopen(ptr noundef readonly captures(none), ptr noundef readonly captures(none)) local_unnamed_addr #2

; Function Attrs: nofree nounwind
declare noundef i32 @fprintf(ptr noundef captures(none), ptr noundef readonly captures(none), ...) local_unnamed_addr #2

; Function Attrs: nofree nounwind
declare noundef i32 @fclose(ptr noundef captures(none)) local_unnamed_addr #2

; Function Attrs: mustprogress nocallback nofree nounwind willreturn
declare i64 @strtol(ptr noundef readonly, ptr noundef captures(none), i32 noundef) local_unnamed_addr #4

; Function Attrs: nofree nounwind
declare noundef i32 @puts(ptr noundef readonly captures(none)) local_unnamed_addr #5

; Function Attrs: nofree nounwind
declare noundef i64 @fwrite(ptr noundef readonly captures(none), i64 noundef, i64 noundef, ptr noundef captures(none)) local_unnamed_addr #5

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <2 x double> @llvm.fmuladd.v2f64(<2 x double>, <2 x double>, <2 x double>) #6

attributes #0 = { nofree nounwind sspstrong uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nofree nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #4 = { mustprogress nocallback nofree nounwind willreturn "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nofree nounwind }
attributes #6 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #7 = { nounwind willreturn memory(read) }
attributes #8 = { nounwind }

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
!13 = distinct !{!13, !14}
!14 = !{!"llvm.loop.mustprogress"}
