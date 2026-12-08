; ModuleID = 'src/depth3.c'
source_filename = "src/depth3.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@.str = private unnamed_addr constant [7 x i8] c"--emit\00", align 1
@P = internal unnamed_addr global [20 x i64] zeroinitializer, align 16
@Q = internal unnamed_addr global [20 x i64] zeroinitializer, align 16
@L = internal unnamed_addr global [7 x [20 x i64]] zeroinitializer, align 16
@B = internal unnamed_addr global [7 x [20 x i64]] zeroinitializer, align 16
@.str.2 = private unnamed_addr constant [131 x i8] c"DEPTH labels=model d=%d f1=%ld top=%ld lib_size=%d work_flat=%ld work_lib=%ld speedup=%.2fx src=formula lib_size_src=construction\0A\00", align 1
@.str.4 = private unnamed_addr constant [2 x i8] c"w\00", align 1
@.str.5 = private unnamed_addr constant [56 x i8] c";; \EC\9E\90\EB\8F\99 \EC\83\9D\EC\84\B1: depth3.c --emit\0A(define dp-rows (list\00", align 1
@.str.6 = private unnamed_addr constant [22 x i8] c" (list %d %d %ld %ld)\00", align 1
@.str.7 = private unnamed_addr constant [4 x i8] c"))\0A\00", align 1
@str = private unnamed_addr constant [69 x i8] c"DEPTH labels=model d layer_facts lib_size work_flat work_lib speedup\00", align 1
@str.9 = private unnamed_addr constant [14 x i8] c"DEPTH-SUMMARY\00", align 1
@str.10 = private unnamed_addr constant [11 x i8] c"DEPTH-EMIT\00", align 1

; Function Attrs: nofree nounwind sspstrong uwtable
define dso_local noundef i32 @main(i32 noundef %0, ptr nofree noundef readonly captures(none) %1) local_unnamed_addr #0 {
  %3 = icmp sgt i32 %0, 2
  br i1 %3, label %4, label %22

4:                                                ; preds = %2
  %5 = getelementptr inbounds nuw i8, ptr %1, i64 8
  %6 = load ptr, ptr %5, align 8, !tbaa !9
  %7 = tail call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %6, ptr noundef nonnull dereferenceable(7) @.str) #8
  %8 = icmp eq i32 %7, 0
  br i1 %8, label %9, label %22

9:                                                ; preds = %4
  %10 = getelementptr inbounds nuw i8, ptr %1, i64 16
  %11 = load ptr, ptr %10, align 8, !tbaa !9
  %12 = tail call noalias ptr @fopen(ptr noundef readonly %11, ptr noundef nonnull @.str.4)
  %13 = tail call i64 @fwrite(ptr nonnull @.str.5, i64 55, i64 1, ptr %12)
  %14 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %12, ptr noundef nonnull @.str.6, i32 noundef 1, i32 noundef 1, i64 noundef 200, i64 noundef 201) #9
  %15 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %12, ptr noundef nonnull @.str.6, i32 noundef 2, i32 noundef 2, i64 noundef 200, i64 noundef 201) #9
  %16 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %12, ptr noundef nonnull @.str.6, i32 noundef 3, i32 noundef 3, i64 noundef 400, i64 noundef 202) #9
  %17 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %12, ptr noundef nonnull @.str.6, i32 noundef 4, i32 noundef 4, i64 noundef 600, i64 noundef 203) #9
  %18 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %12, ptr noundef nonnull @.str.6, i32 noundef 5, i32 noundef 5, i64 noundef 800, i64 noundef 204) #9
  %19 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %12, ptr noundef nonnull @.str.6, i32 noundef 6, i32 noundef 6, i64 noundef 1000, i64 noundef 205) #9
  %20 = tail call i64 @fwrite(ptr nonnull @.str.7, i64 3, i64 1, ptr %12)
  %21 = tail call i32 @fclose(ptr noundef %12)
  br label %249

22:                                               ; preds = %4, %2
  %23 = tail call i32 @puts(ptr nonnull dereferenceable(1) @str)
  br label %24

24:                                               ; preds = %22, %204
  %25 = phi i64 [ 1, %22 ], [ %29, %204 ]
  %26 = phi i64 [ 2, %22 ], [ %216, %204 ]
  %27 = mul nuw nsw i64 %25, 11
  %28 = add nuw nsw i64 %27, 88172645463325252
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(160) @P, i8 0, i64 160, i1 false)
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(160) @Q, i8 0, i64 160, i1 false)
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(1120) @B, i8 0, i64 1120, i1 false)
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(1120) @L, i8 0, i64 1120, i1 false)
  %29 = add nuw nsw i64 %25, 1
  %30 = icmp eq i64 %25, 1
  %31 = icmp eq i64 %25, 2
  %32 = icmp eq i64 %25, 3
  %33 = icmp eq i64 %25, 4
  %34 = icmp eq i64 %25, 5
  br label %35

35:                                               ; preds = %47, %24
  %36 = phi i64 [ 0, %24 ], [ %48, %47 ]
  %37 = phi i64 [ %28, %24 ], [ %86, %47 ]
  %38 = getelementptr inbounds nuw [8 x i8], ptr @P, i64 %36
  %39 = getelementptr inbounds nuw [8 x i8], ptr @Q, i64 %36
  %40 = getelementptr inbounds nuw [8 x i8], ptr @B, i64 %36
  %41 = getelementptr inbounds nuw i8, ptr %40, i64 160
  %42 = getelementptr inbounds nuw i8, ptr %40, i64 320
  %43 = getelementptr inbounds nuw i8, ptr %40, i64 480
  %44 = getelementptr inbounds nuw i8, ptr %40, i64 640
  %45 = getelementptr inbounds nuw i8, ptr %40, i64 800
  %46 = getelementptr inbounds nuw i8, ptr %40, i64 960
  br label %50

47:                                               ; preds = %85
  %48 = add nuw nsw i64 %36, 1
  %49 = icmp eq i64 %48, 20
  br i1 %49, label %179, label %35, !llvm.loop !12

50:                                               ; preds = %85, %35
  %51 = phi i64 [ 0, %35 ], [ %88, %85 ]
  %52 = phi i64 [ %37, %35 ], [ %86, %85 ]
  %53 = phi i64 [ %37, %35 ], [ %87, %85 ]
  %54 = icmp eq i64 %36, %51
  br i1 %54, label %85, label %55

55:                                               ; preds = %50
  %56 = shl i64 %53, 13
  %57 = xor i64 %56, %53
  %58 = lshr i64 %57, 7
  %59 = xor i64 %58, %57
  %60 = shl i64 %59, 17
  %61 = xor i64 %60, %59
  %62 = lshr i64 %61, 11
  %63 = uitofp nneg i64 %62 to double
  %64 = fmul nnan double %63, f0x3CA0000000000000
  %65 = fcmp olt double %64, 3.000000e-01
  br i1 %65, label %66, label %70

66:                                               ; preds = %55
  %67 = shl nuw nsw i64 1, %51
  %68 = load i64, ptr %38, align 8, !tbaa !14
  %69 = or i64 %68, %67
  store i64 %69, ptr %38, align 8, !tbaa !14
  br label %70

70:                                               ; preds = %66, %55
  %71 = shl i64 %61, 13
  %72 = xor i64 %71, %61
  %73 = lshr i64 %72, 7
  %74 = xor i64 %73, %72
  %75 = shl i64 %74, 17
  %76 = xor i64 %75, %74
  %77 = lshr i64 %76, 11
  %78 = uitofp nneg i64 %77 to double
  %79 = fmul nnan double %78, f0x3CA0000000000000
  %80 = fcmp olt double %79, 3.000000e-01
  %81 = shl nuw nsw i64 1, %51
  br i1 %80, label %82, label %90

82:                                               ; preds = %70
  %83 = load i64, ptr %39, align 8, !tbaa !14
  %84 = or i64 %83, %81
  store i64 %84, ptr %39, align 8, !tbaa !14
  br label %90

85:                                               ; preds = %165, %176, %104, %119, %134, %149, %164, %50
  %86 = phi i64 [ %52, %50 ], [ %96, %104 ], [ %111, %119 ], [ %126, %134 ], [ %141, %149 ], [ %156, %164 ], [ %171, %176 ], [ %171, %165 ]
  %87 = phi i64 [ %53, %50 ], [ %96, %104 ], [ %111, %119 ], [ %126, %134 ], [ %141, %149 ], [ %156, %164 ], [ %171, %176 ], [ %171, %165 ]
  %88 = add nuw nsw i64 %51, 1
  %89 = icmp eq i64 %88, 20
  br i1 %89, label %47, label %50, !llvm.loop !16

90:                                               ; preds = %82, %70
  %91 = shl i64 %76, 13
  %92 = xor i64 %91, %76
  %93 = lshr i64 %92, 7
  %94 = xor i64 %93, %92
  %95 = shl i64 %94, 17
  %96 = xor i64 %95, %94
  %97 = lshr i64 %96, 11
  %98 = uitofp nneg i64 %97 to double
  %99 = fmul nnan double %98, f0x3CA0000000000000
  %100 = fcmp olt double %99, 3.000000e-01
  br i1 %100, label %101, label %104

101:                                              ; preds = %90
  %102 = load i64, ptr %41, align 8, !tbaa !14
  %103 = or i64 %102, %81
  store i64 %103, ptr %41, align 8, !tbaa !14
  br label %104

104:                                              ; preds = %101, %90
  br i1 %30, label %85, label %105

105:                                              ; preds = %104
  %106 = shl i64 %96, 13
  %107 = xor i64 %106, %96
  %108 = lshr i64 %107, 7
  %109 = xor i64 %108, %107
  %110 = shl i64 %109, 17
  %111 = xor i64 %110, %109
  %112 = lshr i64 %111, 11
  %113 = uitofp nneg i64 %112 to double
  %114 = fmul nnan double %113, f0x3CA0000000000000
  %115 = fcmp olt double %114, 3.000000e-01
  br i1 %115, label %116, label %119

116:                                              ; preds = %105
  %117 = load i64, ptr %42, align 8, !tbaa !14
  %118 = or i64 %117, %81
  store i64 %118, ptr %42, align 8, !tbaa !14
  br label %119

119:                                              ; preds = %116, %105
  br i1 %31, label %85, label %120

120:                                              ; preds = %119
  %121 = shl i64 %111, 13
  %122 = xor i64 %121, %111
  %123 = lshr i64 %122, 7
  %124 = xor i64 %123, %122
  %125 = shl i64 %124, 17
  %126 = xor i64 %125, %124
  %127 = lshr i64 %126, 11
  %128 = uitofp nneg i64 %127 to double
  %129 = fmul nnan double %128, f0x3CA0000000000000
  %130 = fcmp olt double %129, 3.000000e-01
  br i1 %130, label %131, label %134

131:                                              ; preds = %120
  %132 = load i64, ptr %43, align 8, !tbaa !14
  %133 = or i64 %132, %81
  store i64 %133, ptr %43, align 8, !tbaa !14
  br label %134

134:                                              ; preds = %131, %120
  br i1 %32, label %85, label %135

135:                                              ; preds = %134
  %136 = shl i64 %126, 13
  %137 = xor i64 %136, %126
  %138 = lshr i64 %137, 7
  %139 = xor i64 %138, %137
  %140 = shl i64 %139, 17
  %141 = xor i64 %140, %139
  %142 = lshr i64 %141, 11
  %143 = uitofp nneg i64 %142 to double
  %144 = fmul nnan double %143, f0x3CA0000000000000
  %145 = fcmp olt double %144, 3.000000e-01
  br i1 %145, label %146, label %149

146:                                              ; preds = %135
  %147 = load i64, ptr %44, align 8, !tbaa !14
  %148 = or i64 %147, %81
  store i64 %148, ptr %44, align 8, !tbaa !14
  br label %149

149:                                              ; preds = %146, %135
  br i1 %33, label %85, label %150

150:                                              ; preds = %149
  %151 = shl i64 %141, 13
  %152 = xor i64 %151, %141
  %153 = lshr i64 %152, 7
  %154 = xor i64 %153, %152
  %155 = shl i64 %154, 17
  %156 = xor i64 %155, %154
  %157 = lshr i64 %156, 11
  %158 = uitofp nneg i64 %157 to double
  %159 = fmul nnan double %158, f0x3CA0000000000000
  %160 = fcmp olt double %159, 3.000000e-01
  br i1 %160, label %161, label %164

161:                                              ; preds = %150
  %162 = load i64, ptr %45, align 8, !tbaa !14
  %163 = or i64 %162, %81
  store i64 %163, ptr %45, align 8, !tbaa !14
  br label %164

164:                                              ; preds = %161, %150
  br i1 %34, label %85, label %165

165:                                              ; preds = %164
  %166 = shl i64 %156, 13
  %167 = xor i64 %166, %156
  %168 = lshr i64 %167, 7
  %169 = xor i64 %168, %167
  %170 = shl i64 %169, 17
  %171 = xor i64 %170, %169
  %172 = lshr i64 %171, 11
  %173 = uitofp nneg i64 %172 to double
  %174 = fmul nnan double %173, f0x3CA0000000000000
  %175 = fcmp olt double %174, 3.000000e-01
  br i1 %175, label %176, label %85

176:                                              ; preds = %165
  %177 = load i64, ptr %46, align 8, !tbaa !14
  %178 = or i64 %177, %81
  store i64 %178, ptr %46, align 8, !tbaa !14
  br label %85

179:                                              ; preds = %47, %195
  %180 = phi i64 [ %200, %195 ], [ 0, %47 ]
  %181 = phi i64 [ %199, %195 ], [ 0, %47 ]
  %182 = getelementptr inbounds nuw [8 x i8], ptr @P, i64 %180
  %183 = load i64, ptr %182, align 8, !tbaa !14
  %184 = icmp eq i64 %183, 0
  br i1 %184, label %195, label %185

185:                                              ; preds = %179, %185
  %186 = phi i64 [ %190, %185 ], [ %183, %179 ]
  %187 = phi i64 [ %193, %185 ], [ 0, %179 ]
  %188 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %186, i1 true)
  %189 = add i64 %186, -1
  %190 = and i64 %189, %186
  %191 = getelementptr inbounds nuw [8 x i8], ptr @Q, i64 %188
  %192 = load i64, ptr %191, align 8, !tbaa !14
  %193 = or i64 %192, %187
  %194 = icmp eq i64 %190, 0
  br i1 %194, label %195, label %185, !llvm.loop !17

195:                                              ; preds = %185, %179
  %196 = phi i64 [ 0, %179 ], [ %193, %185 ]
  %197 = getelementptr inbounds nuw [8 x i8], ptr getelementptr inbounds nuw (i8, ptr @L, i64 160), i64 %180
  store i64 %196, ptr %197, align 8, !tbaa !14
  %198 = tail call range(i64 0, 65) i64 @llvm.ctpop.i64(i64 %196)
  %199 = add nuw nsw i64 %198, %181
  %200 = add nuw nsw i64 %180, 1
  %201 = icmp eq i64 %200, 20
  br i1 %201, label %202, label %179, !llvm.loop !18

202:                                              ; preds = %195
  %203 = icmp samesign ult i64 %25, 2
  br i1 %203, label %204, label %218

204:                                              ; preds = %246, %202
  %205 = phi i64 [ %199, %202 ], [ %243, %246 ]
  %206 = trunc nuw nsw i64 %25 to i32
  %207 = tail call i32 @llvm.umax.i32(i32 %206, i32 2)
  %208 = add nsw i32 %207, -1
  %209 = sext i32 %208 to i64
  %210 = mul nsw i64 %209, 200
  %211 = add nsw i64 %209, 200
  %212 = sitofp i64 %210 to double
  %213 = sitofp i64 %211 to double
  %214 = fdiv double %212, %213
  %215 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.2, i32 noundef %206, i64 noundef %199, i64 noundef %205, i32 noundef %206, i64 noundef %210, i64 noundef %211, double noundef %214)
  %216 = add nuw nsw i64 %26, 1
  %217 = icmp eq i64 %29, 7
  br i1 %217, label %249, label %24, !llvm.loop !19

218:                                              ; preds = %202, %246
  %219 = phi i64 [ %247, %246 ], [ 2, %202 ]
  %220 = getelementptr [160 x i8], ptr @L, i64 %219
  %221 = getelementptr i8, ptr %220, i64 -160
  %222 = getelementptr inbounds nuw [160 x i8], ptr @B, i64 %219
  br label %223

223:                                              ; preds = %239, %218
  %224 = phi i64 [ 0, %218 ], [ %244, %239 ]
  %225 = phi i64 [ 0, %218 ], [ %243, %239 ]
  %226 = getelementptr inbounds nuw [8 x i8], ptr %221, i64 %224
  %227 = load i64, ptr %226, align 8, !tbaa !14
  %228 = icmp eq i64 %227, 0
  br i1 %228, label %239, label %229

229:                                              ; preds = %223, %229
  %230 = phi i64 [ %234, %229 ], [ %227, %223 ]
  %231 = phi i64 [ %237, %229 ], [ 0, %223 ]
  %232 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %230, i1 true)
  %233 = add i64 %230, -1
  %234 = and i64 %233, %230
  %235 = getelementptr inbounds nuw [8 x i8], ptr %222, i64 %232
  %236 = load i64, ptr %235, align 8, !tbaa !14
  %237 = or i64 %236, %231
  %238 = icmp eq i64 %234, 0
  br i1 %238, label %239, label %229, !llvm.loop !17

239:                                              ; preds = %229, %223
  %240 = phi i64 [ 0, %223 ], [ %237, %229 ]
  %241 = getelementptr inbounds nuw [8 x i8], ptr %220, i64 %224
  store i64 %240, ptr %241, align 8, !tbaa !14
  %242 = tail call range(i64 0, 65) i64 @llvm.ctpop.i64(i64 %240)
  %243 = add nuw nsw i64 %242, %225
  %244 = add nuw nsw i64 %224, 1
  %245 = icmp eq i64 %244, 20
  br i1 %245, label %246, label %223, !llvm.loop !18

246:                                              ; preds = %239
  %247 = add nuw nsw i64 %219, 1
  %248 = icmp eq i64 %247, %26
  br i1 %248, label %204, label %218, !llvm.loop !20

249:                                              ; preds = %204, %9
  %250 = phi ptr [ @str.10, %9 ], [ @str.9, %204 ]
  %251 = tail call i32 @puts(ptr nonnull dereferenceable(1) %250)
  ret i32 0
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read)
declare i32 @strcmp(ptr noundef captures(none), ptr noundef captures(none)) local_unnamed_addr #1

; Function Attrs: nofree nounwind
declare noundef i32 @printf(ptr noundef readonly captures(none), ...) local_unnamed_addr #2

; Function Attrs: nofree nounwind
declare noalias noundef ptr @fopen(ptr noundef readonly captures(none), ptr noundef readonly captures(none)) local_unnamed_addr #2

; Function Attrs: nofree nounwind
declare noundef i32 @fprintf(ptr noundef captures(none), ptr noundef readonly captures(none), ...) local_unnamed_addr #2

; Function Attrs: nofree nounwind
declare noundef i32 @fclose(ptr noundef captures(none)) local_unnamed_addr #2

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #3

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.cttz.i64(i64, i1 immarg) #4

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.ctpop.i64(i64) #5

; Function Attrs: nofree nounwind
declare noundef i32 @puts(ptr noundef readonly captures(none)) local_unnamed_addr #6

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.umax.i32(i32, i32) #7

; Function Attrs: nofree nounwind
declare noundef i64 @fwrite(ptr noundef readonly captures(none), i64 noundef, i64 noundef, ptr noundef captures(none)) local_unnamed_addr #6

attributes #0 = { nofree nounwind sspstrong uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nofree nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #4 = { mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #5 = { mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #6 = { nofree nounwind }
attributes #7 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #8 = { nounwind willreturn memory(read) }
attributes #9 = { nounwind }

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
!12 = distinct !{!12, !13}
!13 = !{!"llvm.loop.mustprogress"}
!14 = !{!15, !15, i64 0}
!15 = !{!"long", !7, i64 0}
!16 = distinct !{!16, !13}
!17 = distinct !{!17, !13}
!18 = distinct !{!18, !13}
!19 = distinct !{!19, !13}
!20 = distinct !{!20, !13}
