; ModuleID = 'src/amort.c'
source_filename = "src/amort.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@.str = private unnamed_addr constant [7 x i8] c"--emit\00", align 1
@.str.1 = private unnamed_addr constant [2 x i8] c"w\00", align 1
@.str.2 = private unnamed_addr constant [67 x i8] c";; \EC\9E\90\EB\8F\99 \EC\83\9D\EC\84\B1: amort.c --emit\0A(define am-n %d)\0A(define am-L 6)\0A\00", align 1
@.str.3 = private unnamed_addr constant [23 x i8] c"(define am-edges (list\00", align 1
@adj = internal unnamed_addr global [16 x i64] zeroinitializer, align 16
@.str.4 = private unnamed_addr constant [14 x i8] c" (list %d %d)\00", align 1
@.str.5 = private unnamed_addr constant [28 x i8] c"))\0A(define am-blocked (list\00", align 1
@blocked = internal unnamed_addr global [16 x i32] zeroinitializer, align 16
@.str.6 = private unnamed_addr constant [4 x i8] c" %d\00", align 1
@.str.7 = private unnamed_addr constant [23 x i8] c"))\0A(define am-qs (list\00", align 1
@.str.8 = private unnamed_addr constant [17 x i8] c" (list %d %d %d)\00", align 1
@.str.9 = private unnamed_addr constant [4 x i8] c"))\0A\00", align 1
@.str.10 = private unnamed_addr constant [17 x i8] c"AMORT-EMIT q=%d\0A\00", align 1
@.str.11 = private unnamed_addr constant [30 x i8] c"AMORT-C q=%d kernel_calls=%d\0A\00", align 1
@.str.13 = private unnamed_addr constant [13 x i8] c"AMORT-C-PASS\00", align 1

; Function Attrs: nofree nounwind sspstrong uwtable
define dso_local noundef i32 @main(i32 noundef %0, ptr nofree noundef readonly captures(none) %1) local_unnamed_addr #0 {
  %3 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 32), align 16, !tbaa !9
  %4 = or <2 x i64> %3, <i64 32, i64 64>
  store <2 x i64> %4, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 32), align 16, !tbaa !9
  %5 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 64), align 16, !tbaa !9
  %6 = or <2 x i64> %5, <i64 512, i64 1024>
  store <2 x i64> %6, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 64), align 16, !tbaa !9
  %7 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 80), align 16, !tbaa !9
  %8 = or <2 x i64> %7, <i64 2048, i64 4096>
  store <2 x i64> %8, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 80), align 16, !tbaa !9
  %9 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 96), align 16, !tbaa !9
  %10 = or <2 x i64> %9, <i64 8192, i64 16384>
  store <2 x i64> %10, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 96), align 16, !tbaa !9
  %11 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 112), align 16, !tbaa !9
  %12 = or i64 %11, 32768
  store i64 %12, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 112), align 16, !tbaa !9
  %13 = load <2 x i64>, ptr @adj, align 16, !tbaa !9
  %14 = or <2 x i64> %13, <i64 10, i64 4>
  store <2 x i64> %14, ptr @adj, align 16, !tbaa !9
  %15 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 16), align 16, !tbaa !9
  %16 = or <2 x i64> %15, <i64 136, i64 16>
  store <2 x i64> %16, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 16), align 16, !tbaa !9
  %17 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 48), align 16, !tbaa !9
  %18 = or <2 x i64> %17, <i64 128, i64 768>
  store <2 x i64> %18, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 48), align 16, !tbaa !9
  store i32 1, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 20), align 4, !tbaa !11
  store i32 1, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 44), align 4, !tbaa !11
  %19 = icmp sgt i32 %0, 2
  br i1 %19, label %20, label %198

20:                                               ; preds = %2
  %21 = getelementptr inbounds nuw i8, ptr %1, i64 8
  %22 = load ptr, ptr %21, align 8, !tbaa !12
  %23 = tail call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %22, ptr noundef nonnull dereferenceable(7) @.str) #4
  %24 = icmp eq i32 %23, 0
  br i1 %24, label %25, label %198

25:                                               ; preds = %20
  %26 = getelementptr inbounds nuw i8, ptr %1, i64 16
  %27 = load ptr, ptr %26, align 8, !tbaa !12
  %28 = tail call noalias ptr @fopen(ptr noundef %27, ptr noundef nonnull @.str.1)
  %29 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %28, ptr noundef nonnull @.str.2, i32 noundef 16) #5
  %30 = tail call i64 @fwrite(ptr nonnull @.str.3, i64 22, i64 1, ptr %28)
  br label %31

31:                                               ; preds = %25, %39
  %32 = phi i64 [ 0, %25 ], [ %40, %39 ]
  %33 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %32
  %34 = trunc nuw nsw i64 %32 to i32
  br label %42

35:                                               ; preds = %39
  %36 = tail call i64 @fwrite(ptr nonnull @.str.5, i64 27, i64 1, ptr %28)
  %37 = load i32, ptr @blocked, align 16, !tbaa !11
  %38 = icmp eq i32 %37, 0
  br i1 %38, label %56, label %54

39:                                               ; preds = %51
  %40 = add nuw nsw i64 %32, 1
  %41 = icmp eq i64 %40, 16
  br i1 %41, label %35, label %31, !llvm.loop !15

42:                                               ; preds = %31, %51
  %43 = phi i64 [ 0, %31 ], [ %52, %51 ]
  %44 = load i64, ptr %33, align 8, !tbaa !9
  %45 = shl nuw nsw i64 1, %43
  %46 = and i64 %44, %45
  %47 = icmp eq i64 %46, 0
  br i1 %47, label %51, label %48

48:                                               ; preds = %42
  %49 = trunc nuw nsw i64 %43 to i32
  %50 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %28, ptr noundef nonnull @.str.4, i32 noundef %34, i32 noundef %49) #5
  br label %51

51:                                               ; preds = %42, %48
  %52 = add nuw nsw i64 %43, 1
  %53 = icmp eq i64 %52, 16
  br i1 %53, label %39, label %42, !llvm.loop !17

54:                                               ; preds = %35
  %55 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %28, ptr noundef nonnull @.str.6, i32 noundef 0) #5
  br label %56

56:                                               ; preds = %35, %54
  %57 = load i32, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 4), align 4, !tbaa !11
  %58 = icmp eq i32 %57, 0
  br i1 %58, label %61, label %59

59:                                               ; preds = %56
  %60 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %28, ptr noundef nonnull @.str.6, i32 noundef 1) #5
  br label %61

61:                                               ; preds = %59, %56
  %62 = load i32, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 8), align 8, !tbaa !11
  %63 = icmp eq i32 %62, 0
  br i1 %63, label %66, label %64

64:                                               ; preds = %61
  %65 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %28, ptr noundef nonnull @.str.6, i32 noundef 2) #5
  br label %66

66:                                               ; preds = %64, %61
  %67 = load i32, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 12), align 4, !tbaa !11
  %68 = icmp eq i32 %67, 0
  br i1 %68, label %71, label %69

69:                                               ; preds = %66
  %70 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %28, ptr noundef nonnull @.str.6, i32 noundef 3) #5
  br label %71

71:                                               ; preds = %69, %66
  %72 = load i32, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 16), align 16, !tbaa !11
  %73 = icmp eq i32 %72, 0
  br i1 %73, label %76, label %74

74:                                               ; preds = %71
  %75 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %28, ptr noundef nonnull @.str.6, i32 noundef 4) #5
  br label %76

76:                                               ; preds = %74, %71
  %77 = load i32, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 20), align 4, !tbaa !11
  %78 = icmp eq i32 %77, 0
  br i1 %78, label %81, label %79

79:                                               ; preds = %76
  %80 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %28, ptr noundef nonnull @.str.6, i32 noundef 5) #5
  br label %81

81:                                               ; preds = %79, %76
  %82 = load i32, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 24), align 8, !tbaa !11
  %83 = icmp eq i32 %82, 0
  br i1 %83, label %86, label %84

84:                                               ; preds = %81
  %85 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %28, ptr noundef nonnull @.str.6, i32 noundef 6) #5
  br label %86

86:                                               ; preds = %84, %81
  %87 = load i32, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 28), align 4, !tbaa !11
  %88 = icmp eq i32 %87, 0
  br i1 %88, label %91, label %89

89:                                               ; preds = %86
  %90 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %28, ptr noundef nonnull @.str.6, i32 noundef 7) #5
  br label %91

91:                                               ; preds = %89, %86
  %92 = load i32, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 32), align 16, !tbaa !11
  %93 = icmp eq i32 %92, 0
  br i1 %93, label %96, label %94

94:                                               ; preds = %91
  %95 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %28, ptr noundef nonnull @.str.6, i32 noundef 8) #5
  br label %96

96:                                               ; preds = %94, %91
  %97 = load i32, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 36), align 4, !tbaa !11
  %98 = icmp eq i32 %97, 0
  br i1 %98, label %101, label %99

99:                                               ; preds = %96
  %100 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %28, ptr noundef nonnull @.str.6, i32 noundef 9) #5
  br label %101

101:                                              ; preds = %99, %96
  %102 = load i32, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 40), align 8, !tbaa !11
  %103 = icmp eq i32 %102, 0
  br i1 %103, label %106, label %104

104:                                              ; preds = %101
  %105 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %28, ptr noundef nonnull @.str.6, i32 noundef 10) #5
  br label %106

106:                                              ; preds = %104, %101
  %107 = load i32, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 44), align 4, !tbaa !11
  %108 = icmp eq i32 %107, 0
  br i1 %108, label %111, label %109

109:                                              ; preds = %106
  %110 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %28, ptr noundef nonnull @.str.6, i32 noundef 11) #5
  br label %111

111:                                              ; preds = %109, %106
  %112 = load i32, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 48), align 16, !tbaa !11
  %113 = icmp eq i32 %112, 0
  br i1 %113, label %116, label %114

114:                                              ; preds = %111
  %115 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %28, ptr noundef nonnull @.str.6, i32 noundef 12) #5
  br label %116

116:                                              ; preds = %114, %111
  %117 = load i32, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 52), align 4, !tbaa !11
  %118 = icmp eq i32 %117, 0
  br i1 %118, label %121, label %119

119:                                              ; preds = %116
  %120 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %28, ptr noundef nonnull @.str.6, i32 noundef 13) #5
  br label %121

121:                                              ; preds = %119, %116
  %122 = load i32, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 56), align 8, !tbaa !11
  %123 = icmp eq i32 %122, 0
  br i1 %123, label %126, label %124

124:                                              ; preds = %121
  %125 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %28, ptr noundef nonnull @.str.6, i32 noundef 14) #5
  br label %126

126:                                              ; preds = %124, %121
  %127 = load i32, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 60), align 4, !tbaa !11
  %128 = icmp eq i32 %127, 0
  br i1 %128, label %131, label %129

129:                                              ; preds = %126
  %130 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %28, ptr noundef nonnull @.str.6, i32 noundef 15) #5
  br label %131

131:                                              ; preds = %129, %126
  %132 = tail call i64 @fwrite(ptr nonnull @.str.7, i64 22, i64 1, ptr %28)
  br label %137

133:                                              ; preds = %187
  %134 = tail call i64 @fwrite(ptr nonnull @.str.9, i64 3, i64 1, ptr %28)
  %135 = tail call i32 @fclose(ptr noundef %28)
  %136 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.10, i32 noundef 300)
  br label %201

137:                                              ; preds = %131, %187
  %138 = phi i32 [ 0, %131 ], [ %196, %187 ]
  %139 = mul nuw nsw i32 %138, 7
  %140 = and i32 %139, 15
  %141 = zext nneg i32 %140 to i64
  %142 = shl nuw nsw i64 1, %141
  br label %143

143:                                              ; preds = %147, %137
  %144 = phi i32 [ 0, %137 ], [ %151, %147 ]
  %145 = phi i64 [ %142, %137 ], [ %149, %147 ]
  %146 = phi i64 [ %142, %137 ], [ %150, %147 ]
  br label %155

147:                                              ; preds = %183
  %148 = xor i64 %146, -1
  %149 = and i64 %184, %148
  %150 = or i64 %184, %146
  %151 = add nuw nsw i32 %144, 1
  %152 = icmp samesign ult i32 %144, 5
  %153 = icmp ne i64 %149, 0
  %154 = select i1 %152, i1 %153, i1 false
  br i1 %154, label %143, label %187, !llvm.loop !18

155:                                              ; preds = %183, %143
  %156 = phi i64 [ 0, %143 ], [ %185, %183 ]
  %157 = phi i64 [ 0, %143 ], [ %184, %183 ]
  %158 = shl nuw nsw i64 1, %156
  %159 = and i64 %158, %145
  %160 = icmp eq i64 %159, 0
  br i1 %160, label %169, label %161

161:                                              ; preds = %155
  %162 = getelementptr inbounds nuw [4 x i8], ptr @blocked, i64 %156
  %163 = load i32, ptr %162, align 8, !tbaa !11
  %164 = icmp eq i32 %163, 0
  br i1 %164, label %165, label %169

165:                                              ; preds = %161
  %166 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %156
  %167 = load i64, ptr %166, align 16, !tbaa !9
  %168 = or i64 %167, %157
  br label %169

169:                                              ; preds = %165, %161, %155
  %170 = phi i64 [ %157, %161 ], [ %168, %165 ], [ %157, %155 ]
  %171 = or disjoint i64 %156, 1
  %172 = shl nuw nsw i64 2, %156
  %173 = and i64 %172, %145
  %174 = icmp eq i64 %173, 0
  br i1 %174, label %183, label %175

175:                                              ; preds = %169
  %176 = getelementptr inbounds nuw [4 x i8], ptr @blocked, i64 %171
  %177 = load i32, ptr %176, align 4, !tbaa !11
  %178 = icmp eq i32 %177, 0
  br i1 %178, label %179, label %183

179:                                              ; preds = %175
  %180 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %171
  %181 = load i64, ptr %180, align 8, !tbaa !9
  %182 = or i64 %181, %170
  br label %183

183:                                              ; preds = %179, %175, %169
  %184 = phi i64 [ %170, %175 ], [ %182, %179 ], [ %170, %169 ]
  %185 = add nuw nsw i64 %156, 2
  %186 = icmp eq i64 %185, 16
  br i1 %186, label %147, label %155, !llvm.loop !19

187:                                              ; preds = %147
  %188 = mul nuw nsw i32 %138, 11
  %189 = add nuw nsw i32 %188, 3
  %190 = and i32 %189, 15
  %191 = zext nneg i32 %190 to i64
  %192 = lshr i64 %150, %191
  %193 = trunc i64 %192 to i32
  %194 = and i32 %193, 1
  %195 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %28, ptr noundef nonnull @.str.8, i32 noundef %140, i32 noundef %190, i32 noundef %194) #5
  %196 = add nuw nsw i32 %138, 1
  %197 = icmp eq i32 %196, 300
  br i1 %197, label %133, label %137, !llvm.loop !20

198:                                              ; preds = %20, %2
  %199 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.11, i32 noundef 300, i32 noundef 300)
  %200 = tail call i32 @puts(ptr nonnull dereferenceable(1) @.str.13)
  br label %201

201:                                              ; preds = %198, %133
  ret i32 0
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read)
declare i32 @strcmp(ptr noundef captures(none), ptr noundef captures(none)) local_unnamed_addr #1

; Function Attrs: nofree nounwind
declare noalias noundef ptr @fopen(ptr noundef readonly captures(none), ptr noundef readonly captures(none)) local_unnamed_addr #2

; Function Attrs: nofree nounwind
declare noundef i32 @fprintf(ptr noundef captures(none), ptr noundef readonly captures(none), ...) local_unnamed_addr #2

; Function Attrs: nofree nounwind
declare noundef i32 @fclose(ptr noundef captures(none)) local_unnamed_addr #2

; Function Attrs: nofree nounwind
declare noundef i32 @printf(ptr noundef readonly captures(none), ...) local_unnamed_addr #2

; Function Attrs: nofree nounwind
declare noundef i32 @puts(ptr noundef readonly captures(none)) local_unnamed_addr #3

; Function Attrs: nofree nounwind
declare noundef i64 @fwrite(ptr noundef readonly captures(none), i64 noundef, i64 noundef, ptr noundef captures(none)) local_unnamed_addr #3

attributes #0 = { nofree nounwind sspstrong uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nofree nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nofree nounwind }
attributes #4 = { nounwind willreturn memory(read) }
attributes #5 = { nounwind }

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
!10 = !{!"long", !7, i64 0}
!11 = !{!6, !6, i64 0}
!12 = !{!13, !13, i64 0}
!13 = !{!"p1 omnipotent char", !14, i64 0}
!14 = !{!"any pointer", !7, i64 0}
!15 = distinct !{!15, !16}
!16 = !{!"llvm.loop.mustprogress"}
!17 = distinct !{!17, !16}
!18 = distinct !{!18, !16}
!19 = distinct !{!19, !16}
!20 = distinct !{!20, !16}
