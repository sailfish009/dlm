; ModuleID = 'src/curve.c'
source_filename = "src/curve.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@cost1 = internal unnamed_addr global [50 x double] zeroinitializer, align 16
@cost2 = internal unnamed_addr global [50 x double] zeroinitializer, align 16
@.str = private unnamed_addr constant [118 x i8] c"CURVE D1 warm_slope_all=%.2f warm_slope_tail=%.2f cold_slope=%.2f first=%.0f last=%.0f warm_mean=%.0f cold_mean=%.0f\0A\00", align 1
@.str.1 = private unnamed_addr constant [118 x i8] c"CURVE D2 warm_slope_all=%.2f warm_slope_tail=%.2f cold_slope=%.2f first=%.0f last=%.0f warm_mean=%.0f cold_mean=%.0f\0A\00", align 1
@.str.3 = private unnamed_addr constant [13 x i8] c"CURVE-C-PASS\00", align 1
@.str.4 = private unnamed_addr constant [12 x i8] c"CURVE-C-NEG\00", align 1
@.str.5 = private unnamed_addr constant [7 x i8] c"--emit\00", align 1
@rs = internal unnamed_addr global i64 88172645463325252, align 8
@.str.6 = private unnamed_addr constant [2 x i8] c"w\00", align 1
@.str.7 = private unnamed_addr constant [86 x i8] c";; \EC\9E\90\EB\8F\99 \EC\83\9D\EC\84\B1: curve.c --emit\0A(define sc-n %d)\0A(define sc-L %d)\0A(define sc-eps 0)\0A\00", align 1
@.str.8 = private unnamed_addr constant [23 x i8] c"(define sc-edges (list\00", align 1
@adj = internal unnamed_addr global [32 x i64] zeroinitializer, align 16
@.str.9 = private unnamed_addr constant [14 x i8] c" (list %d %d)\00", align 1
@.str.10 = private unnamed_addr constant [45 x i8] c"))\0A(define sc-S (list))\0A(define sc-obs (list\00", align 1
@.str.11 = private unnamed_addr constant [17 x i8] c" (list %d %d %d)\00", align 1
@.str.12 = private unnamed_addr constant [4 x i8] c"))\0A\00", align 1
@str = private unnamed_addr constant [11 x i8] c"CURVE-EMIT\00", align 1

; Function Attrs: nofree nounwind sspstrong uwtable
define dso_local noundef i32 @main(i32 noundef %0, ptr nofree noundef readonly captures(none) %1) local_unnamed_addr #0 {
  br label %99

3:                                                ; preds = %102, %3
  %4 = phi i64 [ %33, %3 ], [ 0, %102 ]
  %5 = phi double [ %32, %3 ], [ 0.000000e+00, %102 ]
  %6 = phi double [ %28, %3 ], [ 0.000000e+00, %102 ]
  %7 = phi <2 x double> [ %27, %3 ], [ zeroinitializer, %102 ]
  %8 = trunc nuw nsw i64 %4 to i32
  %9 = uitofp nneg i32 %8 to double
  %10 = getelementptr inbounds nuw [8 x i8], ptr @cost1, i64 %4
  %11 = load double, ptr %10, align 16, !tbaa !9
  %12 = insertelement <2 x double> poison, double %11, i64 0
  %13 = insertelement <2 x double> %12, double %9, i64 1
  %14 = fadd <2 x double> %7, %13
  %15 = tail call double @llvm.fmuladd.f64(double %9, double %11, double %6)
  %16 = mul nuw nsw i64 %4, %4
  %17 = trunc nuw i64 %16 to i32
  %18 = uitofp nneg i32 %17 to double
  %19 = fadd double %5, %18
  %20 = or disjoint i64 %4, 1
  %21 = trunc nuw nsw i64 %20 to i32
  %22 = uitofp nneg i32 %21 to double
  %23 = getelementptr inbounds nuw [8 x i8], ptr @cost1, i64 %20
  %24 = load double, ptr %23, align 8, !tbaa !9
  %25 = insertelement <2 x double> poison, double %24, i64 0
  %26 = insertelement <2 x double> %25, double %22, i64 1
  %27 = fadd <2 x double> %14, %26
  %28 = tail call double @llvm.fmuladd.f64(double %22, double %24, double %15)
  %29 = mul nuw nsw i64 %20, %20
  %30 = trunc nuw i64 %29 to i32
  %31 = uitofp nneg i32 %30 to double
  %32 = fadd double %19, %31
  %33 = add nuw nsw i64 %4, 2
  %34 = icmp eq i64 %33, 50
  br i1 %34, label %35, label %3, !llvm.loop !11

35:                                               ; preds = %3, %35
  %36 = phi i64 [ %65, %35 ], [ 0, %3 ]
  %37 = phi double [ %64, %35 ], [ 0.000000e+00, %3 ]
  %38 = phi double [ %60, %35 ], [ 0.000000e+00, %3 ]
  %39 = phi <2 x double> [ %59, %35 ], [ zeroinitializer, %3 ]
  %40 = trunc nuw nsw i64 %36 to i32
  %41 = uitofp nneg i32 %40 to double
  %42 = getelementptr inbounds nuw [8 x i8], ptr getelementptr inbounds nuw (i8, ptr @cost1, i64 80), i64 %36
  %43 = load double, ptr %42, align 16, !tbaa !9
  %44 = insertelement <2 x double> poison, double %43, i64 0
  %45 = insertelement <2 x double> %44, double %41, i64 1
  %46 = fadd <2 x double> %39, %45
  %47 = tail call double @llvm.fmuladd.f64(double %41, double %43, double %38)
  %48 = mul nuw nsw i64 %36, %36
  %49 = trunc nuw i64 %48 to i32
  %50 = uitofp nneg i32 %49 to double
  %51 = fadd double %37, %50
  %52 = or disjoint i64 %36, 1
  %53 = trunc nuw nsw i64 %52 to i32
  %54 = uitofp nneg i32 %53 to double
  %55 = getelementptr inbounds nuw [8 x i8], ptr getelementptr inbounds nuw (i8, ptr @cost1, i64 80), i64 %52
  %56 = load double, ptr %55, align 8, !tbaa !9
  %57 = insertelement <2 x double> poison, double %56, i64 0
  %58 = insertelement <2 x double> %57, double %54, i64 1
  %59 = fadd <2 x double> %46, %58
  %60 = tail call double @llvm.fmuladd.f64(double %54, double %56, double %47)
  %61 = mul nuw nsw i64 %52, %52
  %62 = trunc nuw i64 %61 to i32
  %63 = uitofp nneg i32 %62 to double
  %64 = fadd double %51, %63
  %65 = add nuw nsw i64 %36, 2
  %66 = icmp eq i64 %65, 40
  br i1 %66, label %67, label %35, !llvm.loop !11

67:                                               ; preds = %35, %67
  %68 = phi i64 [ %97, %67 ], [ 0, %35 ]
  %69 = phi double [ %96, %67 ], [ 0.000000e+00, %35 ]
  %70 = phi double [ %92, %67 ], [ 0.000000e+00, %35 ]
  %71 = phi <2 x double> [ %91, %67 ], [ zeroinitializer, %35 ]
  %72 = trunc nuw nsw i64 %68 to i32
  %73 = uitofp nneg i32 %72 to double
  %74 = getelementptr inbounds nuw [8 x i8], ptr @cost2, i64 %68
  %75 = load double, ptr %74, align 16, !tbaa !9
  %76 = insertelement <2 x double> poison, double %75, i64 0
  %77 = insertelement <2 x double> %76, double %73, i64 1
  %78 = fadd <2 x double> %71, %77
  %79 = tail call double @llvm.fmuladd.f64(double %73, double %75, double %70)
  %80 = mul nuw nsw i64 %68, %68
  %81 = trunc nuw i64 %80 to i32
  %82 = uitofp nneg i32 %81 to double
  %83 = fadd double %69, %82
  %84 = or disjoint i64 %68, 1
  %85 = trunc nuw nsw i64 %84 to i32
  %86 = uitofp nneg i32 %85 to double
  %87 = getelementptr inbounds nuw [8 x i8], ptr @cost2, i64 %84
  %88 = load double, ptr %87, align 8, !tbaa !9
  %89 = insertelement <2 x double> poison, double %88, i64 0
  %90 = insertelement <2 x double> %89, double %86, i64 1
  %91 = fadd <2 x double> %78, %90
  %92 = tail call double @llvm.fmuladd.f64(double %86, double %88, double %79)
  %93 = mul nuw nsw i64 %84, %84
  %94 = trunc nuw i64 %93 to i32
  %95 = uitofp nneg i32 %94 to double
  %96 = fadd double %83, %95
  %97 = add nuw nsw i64 %68, 2
  %98 = icmp eq i64 %97, 50
  br i1 %98, label %169, label %67, !llvm.loop !11

99:                                               ; preds = %2, %102
  %100 = phi i64 [ 0, %2 ], [ %110, %102 ]
  tail call fastcc void @build()
  %101 = load i64, ptr @rs, align 8, !tbaa !13
  br label %112

102:                                              ; preds = %164
  store i64 %121, ptr @rs, align 8, !tbaa !13
  %103 = icmp eq i64 %100, 0
  %104 = add nsw i64 %166, 120
  %105 = sitofp i64 %104 to double
  %106 = select i1 %103, double %105, double 5.040000e+02
  %107 = getelementptr inbounds nuw [8 x i8], ptr @cost1, i64 %100
  store double %106, ptr %107, align 8, !tbaa !9
  %108 = sitofp i64 %166 to double
  %109 = getelementptr inbounds nuw [8 x i8], ptr @cost2, i64 %100
  store double %108, ptr %109, align 8, !tbaa !9
  %110 = add nuw nsw i64 %100, 1
  %111 = icmp eq i64 %110, 50
  br i1 %111, label %3, label %99, !llvm.loop !15

112:                                              ; preds = %99, %164
  %113 = phi i64 [ 0, %99 ], [ %166, %164 ]
  %114 = phi i32 [ 0, %99 ], [ %167, %164 ]
  %115 = phi i64 [ %101, %99 ], [ %121, %164 ]
  %116 = shl i64 %115, 13
  %117 = xor i64 %116, %115
  %118 = lshr i64 %117, 7
  %119 = xor i64 %118, %117
  %120 = shl i64 %119, 17
  %121 = xor i64 %120, %119
  %122 = lshr i64 %121, 11
  %123 = uitofp nneg i64 %122 to double
  %124 = fmul nnan double %123, f0x3CA0000000000000
  %125 = fmul nnan double %124, 3.000000e+01
  %126 = fptosi double %125 to i32
  %127 = zext nneg i32 %126 to i64
  %128 = shl nuw i64 1, %127
  br label %129

129:                                              ; preds = %156, %112
  %130 = phi i64 [ %128, %112 ], [ %159, %156 ]
  %131 = phi i32 [ 0, %112 ], [ %160, %156 ]
  %132 = phi i32 [ 0, %112 ], [ %153, %156 ]
  %133 = phi i64 [ %128, %112 ], [ %158, %156 ]
  br label %134

134:                                              ; preds = %151, %129
  %135 = phi i64 [ %133, %129 ], [ %140, %151 ]
  %136 = phi i64 [ 0, %129 ], [ %154, %151 ]
  %137 = phi i32 [ %132, %129 ], [ %153, %151 ]
  %138 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %135, i1 true)
  %139 = add i64 %135, -1
  %140 = and i64 %139, %135
  %141 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %138
  %142 = load i64, ptr %141, align 8, !tbaa !13
  %143 = icmp eq i64 %142, 0
  br i1 %143, label %151, label %144

144:                                              ; preds = %134, %144
  %145 = phi i32 [ %149, %144 ], [ 0, %134 ]
  %146 = phi i64 [ %148, %144 ], [ %142, %134 ]
  %147 = add i64 %146, -1
  %148 = and i64 %147, %146
  %149 = add nuw nsw i32 %145, 1
  %150 = icmp eq i64 %148, 0
  br i1 %150, label %151, label %144, !llvm.loop !16

151:                                              ; preds = %144, %134
  %152 = phi i32 [ 0, %134 ], [ %149, %144 ]
  %153 = add nsw i32 %152, %137
  %154 = or i64 %142, %136
  %155 = icmp eq i64 %140, 0
  br i1 %155, label %156, label %134, !llvm.loop !17

156:                                              ; preds = %151
  %157 = xor i64 %130, -1
  %158 = and i64 %154, %157
  %159 = or i64 %154, %130
  %160 = add nuw nsw i32 %131, 1
  %161 = icmp samesign ult i32 %131, 7
  %162 = icmp ne i64 %158, 0
  %163 = select i1 %161, i1 %162, i1 false
  br i1 %163, label %129, label %164, !llvm.loop !18

164:                                              ; preds = %156
  %165 = sext i32 %153 to i64
  %166 = add nsw i64 %113, %165
  %167 = add nuw nsw i32 %114, 1
  %168 = icmp eq i32 %167, 40
  br i1 %168, label %102, label %112, !llvm.loop !19

169:                                              ; preds = %67, %169
  %170 = phi i64 [ %196, %169 ], [ 5, %67 ]
  %171 = phi double [ %195, %169 ], [ 0.000000e+00, %67 ]
  %172 = getelementptr inbounds nuw [8 x i8], ptr @cost1, i64 %170
  %173 = load double, ptr %172, align 8, !tbaa !9
  %174 = fdiv double %173, 4.500000e+01
  %175 = fadd double %171, %174
  %176 = getelementptr inbounds nuw [8 x i8], ptr @cost1, i64 %170
  %177 = getelementptr inbounds nuw i8, ptr %176, i64 8
  %178 = load double, ptr %177, align 8, !tbaa !9
  %179 = fdiv double %178, 4.500000e+01
  %180 = fadd double %175, %179
  %181 = getelementptr inbounds nuw [8 x i8], ptr @cost1, i64 %170
  %182 = getelementptr inbounds nuw i8, ptr %181, i64 16
  %183 = load double, ptr %182, align 8, !tbaa !9
  %184 = fdiv double %183, 4.500000e+01
  %185 = fadd double %180, %184
  %186 = getelementptr inbounds nuw [8 x i8], ptr @cost1, i64 %170
  %187 = getelementptr inbounds nuw i8, ptr %186, i64 24
  %188 = load double, ptr %187, align 8, !tbaa !9
  %189 = fdiv double %188, 4.500000e+01
  %190 = fadd double %185, %189
  %191 = getelementptr inbounds nuw [8 x i8], ptr @cost1, i64 %170
  %192 = getelementptr inbounds nuw i8, ptr %191, i64 32
  %193 = load double, ptr %192, align 8, !tbaa !9
  %194 = fdiv double %193, 4.500000e+01
  %195 = fadd double %190, %194
  %196 = add nuw nsw i64 %170, 5
  %197 = icmp eq i64 %196, 50
  br i1 %197, label %247, label %169, !llvm.loop !20

198:                                              ; preds = %247
  %199 = fneg <2 x double> %27
  %200 = shufflevector <2 x double> %27, <2 x double> poison, <2 x i32> <i32 1, i32 1>
  %201 = fmul <2 x double> %200, %199
  %202 = insertelement <2 x double> poison, double %28, i64 0
  %203 = insertelement <2 x double> %202, double %32, i64 1
  %204 = tail call <2 x double> @llvm.fmuladd.v2f64(<2 x double> %203, <2 x double> splat (double 5.000000e+01), <2 x double> %201)
  %205 = fneg <2 x double> %59
  %206 = shufflevector <2 x double> %59, <2 x double> poison, <2 x i32> <i32 1, i32 1>
  %207 = fmul <2 x double> %206, %205
  %208 = insertelement <2 x double> poison, double %60, i64 0
  %209 = insertelement <2 x double> %208, double %64, i64 1
  %210 = tail call <2 x double> @llvm.fmuladd.v2f64(<2 x double> %209, <2 x double> splat (double 4.000000e+01), <2 x double> %207)
  %211 = shufflevector <2 x double> %204, <2 x double> %210, <2 x i32> <i32 0, i32 2>
  %212 = shufflevector <2 x double> %204, <2 x double> %210, <2 x i32> <i32 1, i32 3>
  %213 = fdiv <2 x double> %211, %212
  %214 = fneg <2 x double> %91
  %215 = shufflevector <2 x double> %91, <2 x double> poison, <2 x i32> <i32 1, i32 1>
  %216 = fmul <2 x double> %215, %214
  %217 = insertelement <2 x double> poison, double %92, i64 0
  %218 = insertelement <2 x double> %217, double %96, i64 1
  %219 = tail call <2 x double> @llvm.fmuladd.v2f64(<2 x double> %218, <2 x double> splat (double 5.000000e+01), <2 x double> %216)
  %220 = extractelement <2 x double> %219, i64 0
  %221 = extractelement <2 x double> %219, i64 1
  %222 = fdiv double %220, %221
  %223 = load double, ptr @cost1, align 16, !tbaa !9
  %224 = load double, ptr getelementptr inbounds nuw (i8, ptr @cost1, i64 392), align 8, !tbaa !9
  %225 = extractelement <2 x double> %213, i64 0
  %226 = extractelement <2 x double> %213, i64 1
  %227 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str, double noundef %225, double noundef %226, double noundef %222, double noundef %223, double noundef %224, double noundef %195, double noundef %273)
  %228 = load i64, ptr @rs, align 8, !tbaa !13
  %229 = shl i64 %228, 13
  %230 = xor i64 %229, %228
  %231 = lshr i64 %230, 7
  %232 = xor i64 %231, %230
  %233 = shl i64 %232, 17
  %234 = xor i64 %233, %232
  %235 = lshr i64 %234, 11
  %236 = uitofp nneg i64 %235 to double
  %237 = fmul nnan double %236, f0x3CA0000000000000
  %238 = fmul nnan double %237, 4.000000e+01
  %239 = fptosi double %238 to i32
  %240 = add nsw i32 %239, 40
  %241 = sext i32 %240 to i64
  %242 = mul nsw i64 %241, %241
  %243 = lshr i64 %242, 2
  %244 = add nuw nsw i64 %243, 120
  %245 = uitofp nneg i64 %244 to double
  store double %245, ptr @cost2, align 16, !tbaa !9
  %246 = uitofp nneg i64 %243 to double
  store double %246, ptr @cost1, align 16, !tbaa !9
  br label %341

247:                                              ; preds = %169, %247
  %248 = phi i64 [ %274, %247 ], [ 5, %169 ]
  %249 = phi double [ %273, %247 ], [ 0.000000e+00, %169 ]
  %250 = getelementptr inbounds nuw [8 x i8], ptr @cost2, i64 %248
  %251 = load double, ptr %250, align 8, !tbaa !9
  %252 = fdiv double %251, 4.500000e+01
  %253 = fadd double %249, %252
  %254 = getelementptr inbounds nuw [8 x i8], ptr @cost2, i64 %248
  %255 = getelementptr inbounds nuw i8, ptr %254, i64 8
  %256 = load double, ptr %255, align 8, !tbaa !9
  %257 = fdiv double %256, 4.500000e+01
  %258 = fadd double %253, %257
  %259 = getelementptr inbounds nuw [8 x i8], ptr @cost2, i64 %248
  %260 = getelementptr inbounds nuw i8, ptr %259, i64 16
  %261 = load double, ptr %260, align 8, !tbaa !9
  %262 = fdiv double %261, 4.500000e+01
  %263 = fadd double %258, %262
  %264 = getelementptr inbounds nuw [8 x i8], ptr @cost2, i64 %248
  %265 = getelementptr inbounds nuw i8, ptr %264, i64 24
  %266 = load double, ptr %265, align 8, !tbaa !9
  %267 = fdiv double %266, 4.500000e+01
  %268 = fadd double %263, %267
  %269 = getelementptr inbounds nuw [8 x i8], ptr @cost2, i64 %248
  %270 = getelementptr inbounds nuw i8, ptr %269, i64 32
  %271 = load double, ptr %270, align 8, !tbaa !9
  %272 = fdiv double %271, 4.500000e+01
  %273 = fadd double %268, %272
  %274 = add nuw nsw i64 %248, 5
  %275 = icmp eq i64 %274, 50
  br i1 %275, label %198, label %247, !llvm.loop !21

276:                                              ; preds = %341
  store i64 %349, ptr @rs, align 8, !tbaa !13
  br label %277

277:                                              ; preds = %277, %276
  %278 = phi i64 [ 0, %276 ], [ %307, %277 ]
  %279 = phi double [ 0.000000e+00, %276 ], [ %306, %277 ]
  %280 = phi double [ 0.000000e+00, %276 ], [ %302, %277 ]
  %281 = phi <2 x double> [ zeroinitializer, %276 ], [ %301, %277 ]
  %282 = trunc nuw nsw i64 %278 to i32
  %283 = uitofp nneg i32 %282 to double
  %284 = getelementptr inbounds nuw [8 x i8], ptr @cost2, i64 %278
  %285 = load double, ptr %284, align 16, !tbaa !9
  %286 = insertelement <2 x double> poison, double %285, i64 0
  %287 = insertelement <2 x double> %286, double %283, i64 1
  %288 = fadd <2 x double> %281, %287
  %289 = tail call double @llvm.fmuladd.f64(double %283, double %285, double %280)
  %290 = mul nuw nsw i64 %278, %278
  %291 = trunc nuw i64 %290 to i32
  %292 = uitofp nneg i32 %291 to double
  %293 = fadd double %279, %292
  %294 = or disjoint i64 %278, 1
  %295 = trunc nuw nsw i64 %294 to i32
  %296 = uitofp nneg i32 %295 to double
  %297 = getelementptr inbounds nuw [8 x i8], ptr @cost2, i64 %294
  %298 = load double, ptr %297, align 8, !tbaa !9
  %299 = insertelement <2 x double> poison, double %298, i64 0
  %300 = insertelement <2 x double> %299, double %296, i64 1
  %301 = fadd <2 x double> %288, %300
  %302 = tail call double @llvm.fmuladd.f64(double %296, double %298, double %289)
  %303 = mul nuw nsw i64 %294, %294
  %304 = trunc nuw i64 %303 to i32
  %305 = uitofp nneg i32 %304 to double
  %306 = fadd double %293, %305
  %307 = add nuw nsw i64 %278, 2
  %308 = icmp eq i64 %307, 50
  br i1 %308, label %309, label %277, !llvm.loop !11

309:                                              ; preds = %277, %309
  %310 = phi i64 [ %339, %309 ], [ 0, %277 ]
  %311 = phi double [ %338, %309 ], [ 0.000000e+00, %277 ]
  %312 = phi double [ %334, %309 ], [ 0.000000e+00, %277 ]
  %313 = phi <2 x double> [ %333, %309 ], [ zeroinitializer, %277 ]
  %314 = trunc nuw nsw i64 %310 to i32
  %315 = uitofp nneg i32 %314 to double
  %316 = getelementptr inbounds nuw [8 x i8], ptr getelementptr inbounds nuw (i8, ptr @cost2, i64 80), i64 %310
  %317 = load double, ptr %316, align 16, !tbaa !9
  %318 = insertelement <2 x double> poison, double %317, i64 0
  %319 = insertelement <2 x double> %318, double %315, i64 1
  %320 = fadd <2 x double> %313, %319
  %321 = tail call double @llvm.fmuladd.f64(double %315, double %317, double %312)
  %322 = mul nuw nsw i64 %310, %310
  %323 = trunc nuw i64 %322 to i32
  %324 = uitofp nneg i32 %323 to double
  %325 = fadd double %311, %324
  %326 = or disjoint i64 %310, 1
  %327 = trunc nuw nsw i64 %326 to i32
  %328 = uitofp nneg i32 %327 to double
  %329 = getelementptr inbounds nuw [8 x i8], ptr getelementptr inbounds nuw (i8, ptr @cost2, i64 80), i64 %326
  %330 = load double, ptr %329, align 8, !tbaa !9
  %331 = insertelement <2 x double> poison, double %330, i64 0
  %332 = insertelement <2 x double> %331, double %328, i64 1
  %333 = fadd <2 x double> %320, %332
  %334 = tail call double @llvm.fmuladd.f64(double %328, double %330, double %321)
  %335 = mul nuw nsw i64 %326, %326
  %336 = trunc nuw i64 %335 to i32
  %337 = uitofp nneg i32 %336 to double
  %338 = fadd double %325, %337
  %339 = add nuw nsw i64 %310, 2
  %340 = icmp eq i64 %339, 40
  br i1 %340, label %435, label %309, !llvm.loop !11

341:                                              ; preds = %198, %341
  %342 = phi i64 [ 1, %198 ], [ %364, %341 ]
  %343 = phi i64 [ %234, %198 ], [ %349, %341 ]
  %344 = shl i64 %343, 13
  %345 = xor i64 %344, %343
  %346 = lshr i64 %345, 7
  %347 = xor i64 %346, %345
  %348 = shl i64 %347, 17
  %349 = xor i64 %348, %347
  %350 = lshr i64 %349, 11
  %351 = uitofp nneg i64 %350 to double
  %352 = fmul nnan double %351, f0x3CA0000000000000
  %353 = fmul nnan double %352, 4.000000e+01
  %354 = fptosi double %353 to i32
  %355 = add nsw i32 %354, 40
  %356 = sext i32 %355 to i64
  %357 = mul nsw i64 %356, %356
  %358 = lshr i64 %357, 2
  %359 = sitofp i32 %355 to double
  %360 = fmul nnan double %359, 2.000000e+00
  %361 = getelementptr inbounds nuw [8 x i8], ptr @cost2, i64 %342
  store double %360, ptr %361, align 8, !tbaa !9
  %362 = uitofp nneg i64 %358 to double
  %363 = getelementptr inbounds nuw [8 x i8], ptr @cost1, i64 %342
  store double %362, ptr %363, align 8, !tbaa !9
  %364 = add nuw nsw i64 %342, 1
  %365 = icmp eq i64 %364, 50
  br i1 %365, label %276, label %341, !llvm.loop !22

366:                                              ; preds = %435, %366
  %367 = phi i64 [ %396, %366 ], [ 0, %435 ]
  %368 = phi double [ %395, %366 ], [ 0.000000e+00, %435 ]
  %369 = phi double [ %391, %366 ], [ 0.000000e+00, %435 ]
  %370 = phi <2 x double> [ %390, %366 ], [ zeroinitializer, %435 ]
  %371 = trunc nuw nsw i64 %367 to i32
  %372 = uitofp nneg i32 %371 to double
  %373 = getelementptr inbounds nuw [8 x i8], ptr @cost1, i64 %367
  %374 = load double, ptr %373, align 16, !tbaa !9
  %375 = insertelement <2 x double> poison, double %374, i64 0
  %376 = insertelement <2 x double> %375, double %372, i64 1
  %377 = fadd <2 x double> %370, %376
  %378 = tail call double @llvm.fmuladd.f64(double %372, double %374, double %369)
  %379 = mul nuw nsw i64 %367, %367
  %380 = trunc nuw i64 %379 to i32
  %381 = uitofp nneg i32 %380 to double
  %382 = fadd double %368, %381
  %383 = or disjoint i64 %367, 1
  %384 = trunc nuw nsw i64 %383 to i32
  %385 = uitofp nneg i32 %384 to double
  %386 = getelementptr inbounds nuw [8 x i8], ptr @cost1, i64 %383
  %387 = load double, ptr %386, align 8, !tbaa !9
  %388 = insertelement <2 x double> poison, double %387, i64 0
  %389 = insertelement <2 x double> %388, double %385, i64 1
  %390 = fadd <2 x double> %377, %389
  %391 = tail call double @llvm.fmuladd.f64(double %385, double %387, double %378)
  %392 = mul nuw nsw i64 %383, %383
  %393 = trunc nuw i64 %392 to i32
  %394 = uitofp nneg i32 %393 to double
  %395 = fadd double %382, %394
  %396 = add nuw nsw i64 %367, 2
  %397 = icmp eq i64 %396, 50
  br i1 %397, label %398, label %366, !llvm.loop !11

398:                                              ; preds = %366
  %399 = fneg <2 x double> %301
  %400 = shufflevector <2 x double> %301, <2 x double> poison, <2 x i32> <i32 1, i32 1>
  %401 = fmul <2 x double> %400, %399
  %402 = insertelement <2 x double> poison, double %302, i64 0
  %403 = insertelement <2 x double> %402, double %306, i64 1
  %404 = tail call <2 x double> @llvm.fmuladd.v2f64(<2 x double> %403, <2 x double> splat (double 5.000000e+01), <2 x double> %401)
  %405 = fneg <2 x double> %333
  %406 = shufflevector <2 x double> %333, <2 x double> poison, <2 x i32> <i32 1, i32 1>
  %407 = fmul <2 x double> %406, %405
  %408 = insertelement <2 x double> poison, double %334, i64 0
  %409 = insertelement <2 x double> %408, double %338, i64 1
  %410 = tail call <2 x double> @llvm.fmuladd.v2f64(<2 x double> %409, <2 x double> splat (double 4.000000e+01), <2 x double> %407)
  %411 = shufflevector <2 x double> %404, <2 x double> %410, <2 x i32> <i32 0, i32 2>
  %412 = shufflevector <2 x double> %404, <2 x double> %410, <2 x i32> <i32 1, i32 3>
  %413 = fdiv <2 x double> %411, %412
  %414 = fneg <2 x double> %390
  %415 = shufflevector <2 x double> %390, <2 x double> poison, <2 x i32> <i32 1, i32 1>
  %416 = fmul <2 x double> %415, %414
  %417 = insertelement <2 x double> poison, double %391, i64 0
  %418 = insertelement <2 x double> %417, double %395, i64 1
  %419 = tail call <2 x double> @llvm.fmuladd.v2f64(<2 x double> %418, <2 x double> splat (double 5.000000e+01), <2 x double> %416)
  %420 = extractelement <2 x double> %419, i64 0
  %421 = extractelement <2 x double> %419, i64 1
  %422 = fdiv double %420, %421
  %423 = load double, ptr getelementptr inbounds nuw (i8, ptr @cost2, i64 392), align 8, !tbaa !9
  %424 = extractelement <2 x double> %413, i64 0
  %425 = extractelement <2 x double> %413, i64 1
  %426 = extractelement <2 x double> %463, i64 0
  %427 = extractelement <2 x double> %463, i64 1
  %428 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.1, double noundef %424, double noundef %425, double noundef %422, double noundef %245, double noundef %423, double noundef %427, double noundef %426)
  %429 = fcmp olt double %225, 0.000000e+00
  %430 = fcmp olt double %424, 0.000000e+00
  %431 = and i1 %429, %430
  %432 = select i1 %431, ptr @.str.3, ptr @.str.4
  %433 = tail call i32 @puts(ptr nonnull dereferenceable(1) %432)
  %434 = icmp sgt i32 %0, 2
  br i1 %434, label %466, label %665

435:                                              ; preds = %309, %435
  %436 = phi i64 [ %464, %435 ], [ 5, %309 ]
  %437 = phi <2 x double> [ %463, %435 ], [ zeroinitializer, %309 ]
  %438 = getelementptr inbounds nuw [8 x i8], ptr @cost2, i64 %436
  %439 = load double, ptr %438, align 8, !tbaa !9
  %440 = getelementptr inbounds nuw [8 x i8], ptr @cost1, i64 %436
  %441 = load double, ptr %440, align 8, !tbaa !9
  %442 = insertelement <2 x double> poison, double %441, i64 0
  %443 = insertelement <2 x double> %442, double %439, i64 1
  %444 = fdiv <2 x double> %443, splat (double 4.500000e+01)
  %445 = fadd <2 x double> %437, %444
  %446 = add nuw nsw i64 %436, 1
  %447 = getelementptr inbounds nuw [8 x i8], ptr @cost2, i64 %446
  %448 = load double, ptr %447, align 8, !tbaa !9
  %449 = getelementptr inbounds nuw [8 x i8], ptr @cost1, i64 %446
  %450 = load double, ptr %449, align 8, !tbaa !9
  %451 = insertelement <2 x double> poison, double %450, i64 0
  %452 = insertelement <2 x double> %451, double %448, i64 1
  %453 = fdiv <2 x double> %452, splat (double 4.500000e+01)
  %454 = fadd <2 x double> %445, %453
  %455 = add nuw nsw i64 %436, 2
  %456 = getelementptr inbounds nuw [8 x i8], ptr @cost2, i64 %455
  %457 = load double, ptr %456, align 8, !tbaa !9
  %458 = getelementptr inbounds nuw [8 x i8], ptr @cost1, i64 %455
  %459 = load double, ptr %458, align 8, !tbaa !9
  %460 = insertelement <2 x double> poison, double %459, i64 0
  %461 = insertelement <2 x double> %460, double %457, i64 1
  %462 = fdiv <2 x double> %461, splat (double 4.500000e+01)
  %463 = fadd <2 x double> %454, %462
  %464 = add nuw nsw i64 %436, 3
  %465 = icmp eq i64 %464, 50
  br i1 %465, label %366, label %435, !llvm.loop !24

466:                                              ; preds = %398
  %467 = getelementptr inbounds nuw i8, ptr %1, i64 8
  %468 = load ptr, ptr %467, align 8, !tbaa !25
  %469 = tail call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %468, ptr noundef nonnull dereferenceable(7) @.str.5) #9
  %470 = icmp eq i32 %469, 0
  br i1 %470, label %471, label %665

471:                                              ; preds = %466
  store i64 88172645463325252, ptr @rs, align 8, !tbaa !13
  tail call fastcc void @build()
  %472 = getelementptr inbounds nuw i8, ptr %1, i64 16
  %473 = load ptr, ptr %472, align 8, !tbaa !25
  %474 = tail call noalias ptr @fopen(ptr noundef %473, ptr noundef nonnull @.str.6)
  %475 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %474, ptr noundef nonnull @.str.7, i32 noundef 32, i32 noundef 8) #10
  %476 = tail call i64 @fwrite(ptr nonnull @.str.8, i64 22, i64 1, ptr %474)
  br label %477

477:                                              ; preds = %471, %483
  %478 = phi i64 [ 0, %471 ], [ %484, %483 ]
  %479 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %478
  %480 = trunc nuw nsw i64 %478 to i32
  br label %486

481:                                              ; preds = %483
  %482 = tail call i64 @fwrite(ptr nonnull @.str.10, i64 44, i64 1, ptr %474)
  br label %502

483:                                              ; preds = %495
  %484 = add nuw nsw i64 %478, 1
  %485 = icmp eq i64 %484, 32
  br i1 %485, label %481, label %477, !llvm.loop !28

486:                                              ; preds = %477, %495
  %487 = phi i64 [ 0, %477 ], [ %496, %495 ]
  %488 = load i64, ptr %479, align 8, !tbaa !13
  %489 = shl nuw nsw i64 1, %487
  %490 = and i64 %488, %489
  %491 = icmp eq i64 %490, 0
  br i1 %491, label %495, label %492

492:                                              ; preds = %486
  %493 = trunc nuw nsw i64 %487 to i32
  %494 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %474, ptr noundef nonnull @.str.9, i32 noundef %480, i32 noundef %493) #10
  br label %495

495:                                              ; preds = %486, %492
  %496 = add nuw nsw i64 %487, 1
  %497 = icmp eq i64 %496, 32
  br i1 %497, label %483, label %486, !llvm.loop !29

498:                                              ; preds = %662
  %499 = tail call i64 @fwrite(ptr nonnull @.str.12, i64 3, i64 1, ptr %474)
  %500 = tail call i32 @fclose(ptr noundef %474)
  %501 = tail call i32 @puts(ptr nonnull dereferenceable(1) @str)
  br label %665

502:                                              ; preds = %481, %662
  %503 = phi i32 [ 0, %481 ], [ %663, %662 ]
  %504 = load i64, ptr @rs, align 8, !tbaa !13
  %505 = shl i64 %504, 13
  %506 = xor i64 %505, %504
  %507 = lshr i64 %506, 7
  %508 = xor i64 %507, %506
  %509 = shl i64 %508, 17
  %510 = xor i64 %509, %508
  store i64 %510, ptr @rs, align 8, !tbaa !13
  %511 = lshr i64 %510, 11
  %512 = uitofp nneg i64 %511 to double
  %513 = fmul nnan double %512, f0x3CA0000000000000
  %514 = fmul nnan double %513, 3.000000e+01
  %515 = fptosi double %514 to i32
  %516 = zext nneg i32 %515 to i64
  %517 = shl nuw i64 1, %516
  br label %522

518:                                              ; preds = %637, %622, %607, %592, %577, %562, %547, %532
  %519 = phi i64 [ %535, %532 ], [ %550, %547 ], [ %565, %562 ], [ %580, %577 ], [ %595, %592 ], [ %610, %607 ], [ %625, %622 ], [ %638, %637 ]
  %520 = sext i32 %515 to i64
  %521 = icmp slt i32 %515, 31
  br i1 %521, label %639, label %662

522:                                              ; preds = %502, %522
  %523 = phi i64 [ %517, %502 ], [ %527, %522 ]
  %524 = phi i64 [ 0, %502 ], [ %530, %522 ]
  %525 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %523, i1 true)
  %526 = add i64 %523, -1
  %527 = and i64 %526, %523
  %528 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %525
  %529 = load i64, ptr %528, align 8, !tbaa !13
  %530 = or i64 %529, %524
  %531 = icmp eq i64 %527, 0
  br i1 %531, label %532, label %522, !llvm.loop !30

532:                                              ; preds = %522
  %533 = xor i64 %517, -1
  %534 = and i64 %530, %533
  %535 = or i64 %530, %517
  %536 = icmp eq i64 %534, 0
  br i1 %536, label %518, label %537

537:                                              ; preds = %532, %537
  %538 = phi i64 [ %542, %537 ], [ %534, %532 ]
  %539 = phi i64 [ %545, %537 ], [ 0, %532 ]
  %540 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %538, i1 true)
  %541 = add i64 %538, -1
  %542 = and i64 %541, %538
  %543 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %540
  %544 = load i64, ptr %543, align 8, !tbaa !13
  %545 = or i64 %544, %539
  %546 = icmp eq i64 %542, 0
  br i1 %546, label %547, label %537, !llvm.loop !30

547:                                              ; preds = %537
  %548 = xor i64 %535, -1
  %549 = and i64 %545, %548
  %550 = or i64 %545, %535
  %551 = icmp eq i64 %549, 0
  br i1 %551, label %518, label %552

552:                                              ; preds = %547, %552
  %553 = phi i64 [ %557, %552 ], [ %549, %547 ]
  %554 = phi i64 [ %560, %552 ], [ 0, %547 ]
  %555 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %553, i1 true)
  %556 = add i64 %553, -1
  %557 = and i64 %556, %553
  %558 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %555
  %559 = load i64, ptr %558, align 8, !tbaa !13
  %560 = or i64 %559, %554
  %561 = icmp eq i64 %557, 0
  br i1 %561, label %562, label %552, !llvm.loop !30

562:                                              ; preds = %552
  %563 = xor i64 %550, -1
  %564 = and i64 %560, %563
  %565 = or i64 %560, %550
  %566 = icmp eq i64 %564, 0
  br i1 %566, label %518, label %567

567:                                              ; preds = %562, %567
  %568 = phi i64 [ %572, %567 ], [ %564, %562 ]
  %569 = phi i64 [ %575, %567 ], [ 0, %562 ]
  %570 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %568, i1 true)
  %571 = add i64 %568, -1
  %572 = and i64 %571, %568
  %573 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %570
  %574 = load i64, ptr %573, align 8, !tbaa !13
  %575 = or i64 %574, %569
  %576 = icmp eq i64 %572, 0
  br i1 %576, label %577, label %567, !llvm.loop !30

577:                                              ; preds = %567
  %578 = xor i64 %565, -1
  %579 = and i64 %575, %578
  %580 = or i64 %575, %565
  %581 = icmp eq i64 %579, 0
  br i1 %581, label %518, label %582

582:                                              ; preds = %577, %582
  %583 = phi i64 [ %587, %582 ], [ %579, %577 ]
  %584 = phi i64 [ %590, %582 ], [ 0, %577 ]
  %585 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %583, i1 true)
  %586 = add i64 %583, -1
  %587 = and i64 %586, %583
  %588 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %585
  %589 = load i64, ptr %588, align 8, !tbaa !13
  %590 = or i64 %589, %584
  %591 = icmp eq i64 %587, 0
  br i1 %591, label %592, label %582, !llvm.loop !30

592:                                              ; preds = %582
  %593 = xor i64 %580, -1
  %594 = and i64 %590, %593
  %595 = or i64 %590, %580
  %596 = icmp eq i64 %594, 0
  br i1 %596, label %518, label %597

597:                                              ; preds = %592, %597
  %598 = phi i64 [ %602, %597 ], [ %594, %592 ]
  %599 = phi i64 [ %605, %597 ], [ 0, %592 ]
  %600 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %598, i1 true)
  %601 = add i64 %598, -1
  %602 = and i64 %601, %598
  %603 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %600
  %604 = load i64, ptr %603, align 8, !tbaa !13
  %605 = or i64 %604, %599
  %606 = icmp eq i64 %602, 0
  br i1 %606, label %607, label %597, !llvm.loop !30

607:                                              ; preds = %597
  %608 = xor i64 %595, -1
  %609 = and i64 %605, %608
  %610 = or i64 %605, %595
  %611 = icmp eq i64 %609, 0
  br i1 %611, label %518, label %612

612:                                              ; preds = %607, %612
  %613 = phi i64 [ %617, %612 ], [ %609, %607 ]
  %614 = phi i64 [ %620, %612 ], [ 0, %607 ]
  %615 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %613, i1 true)
  %616 = add i64 %613, -1
  %617 = and i64 %616, %613
  %618 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %615
  %619 = load i64, ptr %618, align 8, !tbaa !13
  %620 = or i64 %619, %614
  %621 = icmp eq i64 %617, 0
  br i1 %621, label %622, label %612, !llvm.loop !30

622:                                              ; preds = %612
  %623 = xor i64 %610, -1
  %624 = and i64 %620, %623
  %625 = or i64 %620, %610
  %626 = icmp eq i64 %624, 0
  br i1 %626, label %518, label %627

627:                                              ; preds = %622, %627
  %628 = phi i64 [ %632, %627 ], [ %624, %622 ]
  %629 = phi i64 [ %635, %627 ], [ 0, %622 ]
  %630 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %628, i1 true)
  %631 = add i64 %628, -1
  %632 = and i64 %631, %628
  %633 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %630
  %634 = load i64, ptr %633, align 8, !tbaa !13
  %635 = or i64 %634, %629
  %636 = icmp eq i64 %632, 0
  br i1 %636, label %637, label %627, !llvm.loop !30

637:                                              ; preds = %627
  %638 = or i64 %635, %625
  br label %518

639:                                              ; preds = %518
  %640 = add nsw i64 %520, 1
  %641 = lshr i64 %519, %640
  %642 = trunc i64 %641 to i32
  %643 = and i32 %642, 1
  %644 = trunc nsw i64 %640 to i32
  %645 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %474, ptr noundef nonnull @.str.11, i32 noundef %515, i32 noundef %644, i32 noundef %643) #10
  %646 = icmp eq i32 %515, 30
  br i1 %646, label %662, label %647

647:                                              ; preds = %639
  %648 = add nsw i64 %520, 2
  %649 = lshr i64 %519, %648
  %650 = trunc i64 %649 to i32
  %651 = and i32 %650, 1
  %652 = trunc nsw i64 %648 to i32
  %653 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %474, ptr noundef nonnull @.str.11, i32 noundef %515, i32 noundef %652, i32 noundef %651) #10
  %654 = icmp slt i32 %515, 29
  br i1 %654, label %655, label %662

655:                                              ; preds = %647
  %656 = add nsw i64 %520, 3
  %657 = lshr i64 %519, %656
  %658 = trunc i64 %657 to i32
  %659 = and i32 %658, 1
  %660 = trunc nsw i64 %656 to i32
  %661 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %474, ptr noundef nonnull @.str.11, i32 noundef %515, i32 noundef %660, i32 noundef %659) #10
  br label %662

662:                                              ; preds = %518, %639, %655, %647
  %663 = add nuw nsw i32 %503, 1
  %664 = icmp eq i32 %663, 40
  br i1 %664, label %498, label %502, !llvm.loop !31

665:                                              ; preds = %498, %466, %398
  ret i32 0
}

; Function Attrs: nofree norecurse nosync nounwind sspstrong memory(readwrite, argmem: none, inaccessiblemem: none, target_mem: none) uwtable
define internal fastcc void @build() unnamed_addr #1 {
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(256) @adj, i8 0, i64 256, i1 false)
  %1 = load <2 x i64>, ptr @adj, align 16, !tbaa !13
  %2 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 16), align 16, !tbaa !13
  %3 = or <2 x i64> %1, <i64 2, i64 4>
  %4 = or <2 x i64> %2, <i64 8, i64 16>
  store <2 x i64> %3, ptr @adj, align 16, !tbaa !13
  store <2 x i64> %4, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 16), align 16, !tbaa !13
  %5 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 32), align 16, !tbaa !13
  %6 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 48), align 16, !tbaa !13
  %7 = or <2 x i64> %5, <i64 32, i64 64>
  %8 = or <2 x i64> %6, <i64 128, i64 256>
  store <2 x i64> %7, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 32), align 16, !tbaa !13
  store <2 x i64> %8, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 48), align 16, !tbaa !13
  %9 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 64), align 16, !tbaa !13
  %10 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 80), align 16, !tbaa !13
  %11 = or <2 x i64> %9, <i64 512, i64 1024>
  %12 = or <2 x i64> %10, <i64 2048, i64 4096>
  store <2 x i64> %11, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 64), align 16, !tbaa !13
  store <2 x i64> %12, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 80), align 16, !tbaa !13
  %13 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 96), align 16, !tbaa !13
  %14 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 112), align 16, !tbaa !13
  %15 = or <2 x i64> %13, <i64 8192, i64 16384>
  %16 = or <2 x i64> %14, <i64 32768, i64 65536>
  store <2 x i64> %15, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 96), align 16, !tbaa !13
  store <2 x i64> %16, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 112), align 16, !tbaa !13
  %17 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 128), align 16, !tbaa !13
  %18 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 144), align 16, !tbaa !13
  %19 = or <2 x i64> %17, <i64 131072, i64 262144>
  %20 = or <2 x i64> %18, <i64 524288, i64 1048576>
  store <2 x i64> %19, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 128), align 16, !tbaa !13
  store <2 x i64> %20, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 144), align 16, !tbaa !13
  %21 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 160), align 16, !tbaa !13
  %22 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 176), align 16, !tbaa !13
  %23 = or <2 x i64> %21, <i64 2097152, i64 4194304>
  %24 = or <2 x i64> %22, <i64 8388608, i64 16777216>
  store <2 x i64> %23, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 160), align 16, !tbaa !13
  store <2 x i64> %24, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 176), align 16, !tbaa !13
  %25 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 192), align 16, !tbaa !13
  %26 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 208), align 16, !tbaa !13
  %27 = or <2 x i64> %25, <i64 33554432, i64 67108864>
  %28 = or <2 x i64> %26, <i64 134217728, i64 268435456>
  store <2 x i64> %27, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 192), align 16, !tbaa !13
  store <2 x i64> %28, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 208), align 16, !tbaa !13
  %29 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 224), align 16, !tbaa !13
  %30 = or i64 %29, 536870912
  store i64 %30, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 224), align 16, !tbaa !13
  %31 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 232), align 8, !tbaa !13
  %32 = or i64 %31, 1073741824
  store i64 %32, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 232), align 8, !tbaa !13
  %33 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 240), align 16, !tbaa !13
  %34 = or i64 %33, 2147483648
  store i64 %34, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 240), align 16, !tbaa !13
  %35 = load i64, ptr @rs, align 8
  br label %36

36:                                               ; preds = %0, %56
  %37 = phi i64 [ 0, %0 ], [ %58, %56 ]
  %38 = phi i64 [ %35, %0 ], [ %57, %56 ]
  %39 = icmp samesign ult i64 %37, 29
  br i1 %39, label %40, label %56

40:                                               ; preds = %36
  %41 = shl i64 %38, 13
  %42 = xor i64 %41, %38
  %43 = lshr i64 %42, 7
  %44 = xor i64 %43, %42
  %45 = shl i64 %44, 17
  %46 = xor i64 %45, %44
  store i64 %46, ptr @rs, align 8, !tbaa !13
  %47 = lshr i64 %46, 11
  %48 = uitofp nneg i64 %47 to double
  %49 = fmul nnan double %48, f0x3CA0000000000000
  %50 = fcmp olt double %49, 5.000000e-01
  br i1 %50, label %51, label %56

51:                                               ; preds = %40
  %52 = shl nuw nsw i64 8, %37
  %53 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %37
  %54 = load i64, ptr %53, align 8, !tbaa !13
  %55 = or i64 %54, %52
  store i64 %55, ptr %53, align 8, !tbaa !13
  br label %56

56:                                               ; preds = %36, %40, %51
  %57 = phi i64 [ %38, %36 ], [ %46, %40 ], [ %46, %51 ]
  %58 = add nuw nsw i64 %37, 1
  %59 = icmp eq i64 %58, 32
  br i1 %59, label %61, label %36, !llvm.loop !32

60:                                               ; preds = %81
  ret void

61:                                               ; preds = %56, %81
  %62 = phi i64 [ %83, %81 ], [ 0, %56 ]
  %63 = phi i64 [ %82, %81 ], [ %57, %56 ]
  %64 = icmp samesign ult i64 %62, 27
  br i1 %64, label %65, label %81

65:                                               ; preds = %61
  %66 = shl i64 %63, 13
  %67 = xor i64 %66, %63
  %68 = lshr i64 %67, 7
  %69 = xor i64 %68, %67
  %70 = shl i64 %69, 17
  %71 = xor i64 %70, %69
  store i64 %71, ptr @rs, align 8, !tbaa !13
  %72 = lshr i64 %71, 11
  %73 = uitofp nneg i64 %72 to double
  %74 = fmul nnan double %73, f0x3CA0000000000000
  %75 = fcmp olt double %74, 5.000000e-01
  br i1 %75, label %76, label %81

76:                                               ; preds = %65
  %77 = shl nuw nsw i64 32, %62
  %78 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %62
  %79 = load i64, ptr %78, align 8, !tbaa !13
  %80 = or i64 %79, %77
  store i64 %80, ptr %78, align 8, !tbaa !13
  br label %81

81:                                               ; preds = %61, %65, %76
  %82 = phi i64 [ %63, %61 ], [ %71, %65 ], [ %71, %76 ]
  %83 = add nuw nsw i64 %62, 1
  %84 = icmp eq i64 %83, 32
  br i1 %84, label %60, label %61, !llvm.loop !33
}

; Function Attrs: nofree nounwind
declare noundef i32 @printf(ptr noundef readonly captures(none), ...) local_unnamed_addr #2

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read)
declare i32 @strcmp(ptr noundef captures(none), ptr noundef captures(none)) local_unnamed_addr #3

; Function Attrs: nofree nounwind
declare noalias noundef ptr @fopen(ptr noundef readonly captures(none), ptr noundef readonly captures(none)) local_unnamed_addr #2

; Function Attrs: nofree nounwind
declare noundef i32 @fprintf(ptr noundef captures(none), ptr noundef readonly captures(none), ...) local_unnamed_addr #2

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.cttz.i64(i64, i1 immarg) #4

; Function Attrs: nofree nounwind
declare noundef i32 @fclose(ptr noundef captures(none)) local_unnamed_addr #2

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #5

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #6

; Function Attrs: nofree nounwind
declare noundef i32 @puts(ptr noundef readonly captures(none)) local_unnamed_addr #7

; Function Attrs: nofree nounwind
declare noundef i64 @fwrite(ptr noundef readonly captures(none), i64 noundef, i64 noundef, ptr noundef captures(none)) local_unnamed_addr #7

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <2 x double> @llvm.fmuladd.v2f64(<2 x double>, <2 x double>, <2 x double>) #8

attributes #0 = { nofree nounwind sspstrong uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nofree norecurse nosync nounwind sspstrong memory(readwrite, argmem: none, inaccessiblemem: none, target_mem: none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nofree nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #5 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #6 = { mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #7 = { nofree nounwind }
attributes #8 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #9 = { nounwind willreturn memory(read) }
attributes #10 = { nounwind }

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
!10 = !{!"double", !7, i64 0}
!11 = distinct !{!11, !12}
!12 = !{!"llvm.loop.mustprogress"}
!13 = !{!14, !14, i64 0}
!14 = !{!"long", !7, i64 0}
!15 = distinct !{!15, !12}
!16 = distinct !{!16, !12}
!17 = distinct !{!17, !12}
!18 = distinct !{!18, !12}
!19 = distinct !{!19, !12}
!20 = distinct !{!20, !12}
!21 = distinct !{!21, !12}
!22 = distinct !{!22, !12, !23}
!23 = !{!"llvm.loop.peeled.count", i32 1}
!24 = distinct !{!24, !12}
!25 = !{!26, !26, i64 0}
!26 = !{!"p1 omnipotent char", !27, i64 0}
!27 = !{!"any pointer", !7, i64 0}
!28 = distinct !{!28, !12}
!29 = distinct !{!29, !12}
!30 = distinct !{!30, !12}
!31 = distinct !{!31, !12}
!32 = distinct !{!32, !12}
!33 = distinct !{!33, !12}
