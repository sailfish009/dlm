; ModuleID = 'src/scale.c'
source_filename = "src/scale.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

%struct.BS = type { [2 x i64] }
%struct.Obs = type { i32, i32, i32 }
%struct.timespec = type { i64, i64 }

@N = internal unnamed_addr global i32 0, align 4
@.str = private unnamed_addr constant [93 x i8] c"SCALE n=%d obs=%d A(eps0)=%d %.1fms | B(eps1)=%d %.1fms | C(hitting eps1)=%d %.1fms cand=%d\0A\00", align 1
@nobs = internal unnamed_addr global i1 false, align 4
@.str.2 = private unnamed_addr constant [13 x i8] c"SCALE-C-PASS\00", align 1
@.str.3 = private unnamed_addr constant [16 x i8] c"SCALE-C-PARTIAL\00", align 1
@.str.4 = private unnamed_addr constant [7 x i8] c"--emit\00", align 1
@.str.5 = private unnamed_addr constant [2 x i8] c"w\00", align 1
@.str.6 = private unnamed_addr constant [68 x i8] c";; \EC\9E\90\EB\8F\99 \EC\83\9D\EC\84\B1: scale.c --emit\0A(define sc-n %d)\0A(define sc-L %d)\0A\00", align 1
@.str.7 = private unnamed_addr constant [23 x i8] c"(define sc-edges (list\00", align 1
@adj = internal unnamed_addr global [128 x %struct.BS] zeroinitializer, align 16
@.str.8 = private unnamed_addr constant [14 x i8] c" (list %d %d)\00", align 1
@.str.9 = private unnamed_addr constant [4 x i8] c"))\0A\00", align 1
@.str.10 = private unnamed_addr constant [28 x i8] c"(define sc-S (list %d %d))\0A\00", align 1
@.str.11 = private unnamed_addr constant [19 x i8] c"(define sc-eps 1)\0A\00", align 1
@.str.12 = private unnamed_addr constant [21 x i8] c"(define sc-obs (list\00", align 1
@.str.13 = private unnamed_addr constant [17 x i8] c" (list %d %d %d)\00", align 1
@obs = internal unnamed_addr global [64 x %struct.Obs] zeroinitializer, align 16
@.str.14 = private unnamed_addr constant [24 x i8] c"SCALE-EMIT n=%d obs=%d\0A\00", align 1
@rs = internal unnamed_addr global i64 88172645463325252, align 8
@radj = internal unnamed_addr global [128 x %struct.BS] zeroinitializer, align 16

; Function Attrs: nounwind sspstrong uwtable
define dso_local noundef i32 @main(i32 noundef %0, ptr nofree noundef readonly captures(none) %1) local_unnamed_addr #0 {
  %3 = alloca %struct.BS, align 16
  %4 = alloca %struct.BS, align 16
  %5 = alloca %struct.BS, align 16
  %6 = alloca %struct.BS, align 16
  %7 = alloca %struct.timespec, align 8
  %8 = alloca %struct.timespec, align 8
  %9 = alloca [64 x %struct.BS], align 16
  %10 = alloca %struct.BS, align 8
  %11 = alloca %struct.BS, align 8
  %12 = alloca %struct.BS, align 16
  %13 = alloca %struct.BS, align 16
  %14 = alloca %struct.BS, align 8
  %15 = alloca %struct.BS, align 8
  %16 = alloca double, align 8
  %17 = alloca double, align 8
  %18 = icmp sgt i32 %0, 1
  br i1 %18, label %20, label %19

19:                                               ; preds = %2
  store i32 64, ptr @N, align 4, !tbaa !9
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(2048) @adj, i8 0, i64 2048, i1 false)
  br label %26

20:                                               ; preds = %2
  %21 = getelementptr inbounds nuw i8, ptr %1, i64 8
  %22 = load ptr, ptr %21, align 8, !tbaa !10
  %23 = tail call i64 @strtol(ptr noundef nonnull captures(none) %22, ptr noundef null, i32 noundef 10) #12, !inline_history !13
  %24 = trunc i64 %23 to i32
  store i32 %24, ptr @N, align 4, !tbaa !9
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(2048) @adj, i8 0, i64 2048, i1 false)
  %25 = icmp sgt i32 %24, 1
  br i1 %25, label %26, label %34

26:                                               ; preds = %19, %20
  %27 = phi i32 [ 64, %19 ], [ %24, %20 ]
  %28 = add nsw i32 %27, -1
  %29 = zext nneg i32 %28 to i64
  %30 = and i64 %29, 1
  %31 = icmp eq i32 %28, 1
  br i1 %31, label %40, label %32

32:                                               ; preds = %26
  %33 = and i64 %29, 2147483646
  br label %55

34:                                               ; preds = %20
  %35 = icmp eq i32 %24, 1
  br i1 %35, label %52, label %36

36:                                               ; preds = %34
  %37 = and i64 %23, 4294967295
  br label %111

38:                                               ; preds = %55
  %39 = icmp eq i64 %30, 0
  br i1 %39, label %52, label %40

40:                                               ; preds = %38, %26
  %41 = phi i64 [ 0, %26 ], [ %78, %38 ]
  %42 = phi i64 [ 1, %26 ], [ %77, %38 ]
  %43 = trunc i32 %28 to i1
  tail call void @llvm.assume(i1 %43)
  %44 = getelementptr inbounds nuw [16 x i8], ptr @adj, i64 %41
  %45 = and i64 %42, 63
  %46 = shl nuw i64 1, %45
  %47 = lshr i64 %42, 6
  %48 = and i64 %47, 67108863
  %49 = getelementptr inbounds nuw [8 x i8], ptr %44, i64 %48
  %50 = load i64, ptr %49, align 8, !tbaa !14
  %51 = or i64 %46, %50
  store i64 %51, ptr %49, align 8, !tbaa !14
  br label %52

52:                                               ; preds = %40, %38, %34
  %53 = phi i32 [ 1, %34 ], [ %27, %38 ], [ %27, %40 ]
  %54 = zext nneg i32 %53 to i64
  br label %81

55:                                               ; preds = %55, %32
  %56 = phi i64 [ 0, %32 ], [ %78, %55 ]
  %57 = phi i64 [ 1, %32 ], [ %77, %55 ]
  %58 = phi i64 [ 0, %32 ], [ %79, %55 ]
  %59 = getelementptr inbounds nuw [16 x i8], ptr @adj, i64 %56
  %60 = and i64 %57, 63
  %61 = shl nuw i64 1, %60
  %62 = lshr i64 %57, 6
  %63 = and i64 %62, 67108863
  %64 = getelementptr inbounds nuw [8 x i8], ptr %59, i64 %63
  %65 = load i64, ptr %64, align 8, !tbaa !14
  %66 = or i64 %61, %65
  store i64 %66, ptr %64, align 8, !tbaa !14
  %67 = add nuw nsw i64 %57, 1
  %68 = getelementptr inbounds nuw [16 x i8], ptr @adj, i64 %56
  %69 = getelementptr inbounds nuw i8, ptr %68, i64 16
  %70 = and i64 %67, 63
  %71 = shl nuw i64 1, %70
  %72 = lshr i64 %67, 6
  %73 = and i64 %72, 67108863
  %74 = getelementptr inbounds nuw [8 x i8], ptr %69, i64 %73
  %75 = load i64, ptr %74, align 8, !tbaa !14
  %76 = or i64 %71, %75
  store i64 %76, ptr %74, align 8, !tbaa !14
  %77 = add nuw nsw i64 %57, 2
  %78 = add nuw nsw i64 %56, 2
  %79 = add nuw i64 %58, 2
  %80 = icmp eq i64 %79, %33
  br i1 %80, label %38, label %55, !llvm.loop !16

81:                                               ; preds = %93, %52
  %82 = phi i64 [ 0, %52 ], [ %94, %93 ]
  %83 = add nuw nsw i64 %82, 3
  %84 = icmp samesign ult i64 %83, %54
  br i1 %84, label %85, label %93

85:                                               ; preds = %81
  %86 = getelementptr inbounds nuw [16 x i8], ptr @adj, i64 %82
  %87 = and i64 %83, 63
  %88 = shl nuw i64 1, %87
  %89 = lshr i64 %83, 6
  %90 = getelementptr inbounds nuw [8 x i8], ptr %86, i64 %89
  %91 = load i64, ptr %90, align 8, !tbaa !14
  %92 = or i64 %91, %88
  store i64 %92, ptr %90, align 8, !tbaa !14
  br label %93

93:                                               ; preds = %85, %81
  %94 = add nuw nsw i64 %82, 5
  %95 = icmp samesign ult i64 %94, %54
  br i1 %95, label %81, label %96, !llvm.loop !18

96:                                               ; preds = %93, %108
  %97 = phi i64 [ %109, %108 ], [ 0, %93 ]
  %98 = add nuw nsw i64 %97, 5
  %99 = icmp samesign ult i64 %98, %54
  br i1 %99, label %100, label %108

100:                                              ; preds = %96
  %101 = getelementptr inbounds nuw [16 x i8], ptr @adj, i64 %97
  %102 = and i64 %98, 63
  %103 = shl nuw i64 1, %102
  %104 = lshr i64 %98, 6
  %105 = getelementptr inbounds nuw [8 x i8], ptr %101, i64 %104
  %106 = load i64, ptr %105, align 8, !tbaa !14
  %107 = or i64 %106, %103
  store i64 %107, ptr %105, align 8, !tbaa !14
  br label %108

108:                                              ; preds = %100, %96
  %109 = add nuw nsw i64 %97, 7
  %110 = icmp samesign ult i64 %109, %54
  br i1 %110, label %96, label %111, !llvm.loop !19

111:                                              ; preds = %108, %36
  %112 = phi i64 [ %37, %36 ], [ %54, %108 ]
  %113 = phi i32 [ %24, %36 ], [ %53, %108 ]
  call void @llvm.lifetime.start.p0(ptr nonnull %15) #12
  %114 = sdiv i32 %113, 3
  %115 = shl nsw i32 %113, 1
  %116 = sdiv i32 %115, 3
  %117 = and i32 %114, 63
  %118 = zext nneg i32 %117 to i64
  %119 = shl nuw i64 1, %118
  %120 = ashr i32 %114, 6
  %121 = sext i32 %120 to i64
  %122 = getelementptr inbounds [8 x i8], ptr %15, i64 %121
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(16) %15, i8 0, i64 16, i1 false)
  %123 = load i64, ptr %122, align 8, !tbaa !14
  %124 = or i64 %119, %123
  store i64 %124, ptr %122, align 8, !tbaa !14
  %125 = and i32 %116, 63
  %126 = zext nneg i32 %125 to i64
  %127 = shl nuw i64 1, %126
  %128 = ashr i32 %116, 6
  %129 = sext i32 %128 to i64
  %130 = getelementptr inbounds [8 x i8], ptr %15, i64 %129
  %131 = load i64, ptr %130, align 8, !tbaa !14
  %132 = or i64 %131, %127
  store i64 %132, ptr %130, align 8, !tbaa !14
  store i1 true, ptr @nobs, align 4
  %133 = add nsw i32 %113, -1
  %134 = sitofp i32 %133 to double
  %135 = getelementptr inbounds nuw i8, ptr %12, i64 8
  %136 = icmp sgt i32 %113, 0
  %137 = load i64, ptr @rs, align 8, !tbaa !14
  br label %138

138:                                              ; preds = %216, %111
  %139 = phi i64 [ 0, %111 ], [ %243, %216 ]
  %140 = phi i64 [ %137, %111 ], [ %233, %216 ]
  %141 = shl i64 %140, 13
  %142 = xor i64 %141, %140
  %143 = lshr i64 %142, 7
  %144 = xor i64 %143, %142
  %145 = shl i64 %144, 17
  %146 = xor i64 %145, %144
  %147 = lshr i64 %146, 11
  %148 = uitofp nneg i64 %147 to double
  %149 = fmul nnan double %148, f0x3CA0000000000000
  %150 = fmul double %149, %134
  %151 = fptosi double %150 to i32
  %152 = add nsw i32 %151, 1
  %153 = shl i64 %146, 13
  %154 = xor i64 %153, %146
  %155 = lshr i64 %154, 7
  %156 = xor i64 %155, %154
  %157 = shl i64 %156, 17
  %158 = xor i64 %157, %156
  %159 = lshr i64 %158, 11
  %160 = uitofp nneg i64 %159 to double
  %161 = fmul nnan double %160, f0x3CA0000000000000
  %162 = xor i32 %151, -1
  %163 = add i32 %113, %162
  %164 = sitofp i32 %163 to double
  %165 = fmul double %161, %164
  %166 = fptosi double %165 to i32
  %167 = add nsw i32 %152, %166
  call void @llvm.lifetime.start.p0(ptr nonnull %14) #12
  call void @llvm.lifetime.start.p0(ptr nonnull %12) #12
  %168 = and i32 %151, 63
  %169 = zext nneg i32 %168 to i64
  %170 = shl nuw i64 1, %169
  %171 = ashr i32 %151, 6
  %172 = sext i32 %171 to i64
  %173 = getelementptr inbounds [8 x i8], ptr %12, i64 %172
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(16) %12, i8 0, i64 16, i1 false)
  %174 = load i64, ptr %173, align 8, !tbaa !14
  %175 = or i64 %170, %174
  store i64 %175, ptr %173, align 8, !tbaa !14
  call void @llvm.lifetime.start.p0(ptr nonnull %13) #12
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 16 dereferenceable(16) %13, ptr noundef nonnull align 16 dereferenceable(16) %12, i64 16, i1 false), !tbaa.struct !20
  %176 = load i64, ptr %135, align 8
  %177 = load i64, ptr %12, align 16
  br i1 %136, label %178, label %216

178:                                              ; preds = %138
  %179 = load <2 x i64>, ptr %12, align 16
  br label %180

180:                                              ; preds = %178, %183
  %181 = phi i32 [ %187, %183 ], [ 0, %178 ]
  %182 = phi <2 x i64> [ %185, %183 ], [ %179, %178 ]
  br label %189

183:                                              ; preds = %209
  %184 = xor <2 x i64> %182, splat (i64 -1)
  %185 = or <2 x i64> %210, %182
  %186 = and <2 x i64> %210, %184
  store <2 x i64> %186, ptr %13, align 16
  %187 = add nuw nsw i32 %181, 1
  %188 = icmp eq i32 %187, %113
  br i1 %188, label %213, label %180, !llvm.loop !22

189:                                              ; preds = %180, %209
  %190 = phi i64 [ %211, %209 ], [ 0, %180 ]
  %191 = phi <2 x i64> [ %210, %209 ], [ zeroinitializer, %180 ]
  %192 = lshr i64 %190, 6
  %193 = and i64 %192, 67108863
  %194 = getelementptr inbounds nuw [8 x i8], ptr %13, i64 %193
  %195 = load i64, ptr %194, align 8, !tbaa !14
  %196 = and i64 %190, 63
  %197 = shl nuw i64 1, %196
  %198 = and i64 %195, %197
  %199 = icmp eq i64 %198, 0
  br i1 %199, label %209, label %200

200:                                              ; preds = %189
  %201 = getelementptr inbounds nuw [8 x i8], ptr %15, i64 %193
  %202 = load i64, ptr %201, align 8, !tbaa !14
  %203 = and i64 %202, %197
  %204 = icmp eq i64 %203, 0
  br i1 %204, label %205, label %209

205:                                              ; preds = %200
  %206 = getelementptr inbounds nuw [16 x i8], ptr @adj, i64 %190
  %207 = load <2 x i64>, ptr %206, align 16, !tbaa !14
  %208 = or <2 x i64> %207, %191
  br label %209

209:                                              ; preds = %205, %200, %189
  %210 = phi <2 x i64> [ %191, %189 ], [ %208, %205 ], [ %191, %200 ]
  %211 = add nuw nsw i64 %190, 1
  %212 = icmp eq i64 %211, %112
  br i1 %212, label %183, label %189, !llvm.loop !23

213:                                              ; preds = %183
  %214 = extractelement <2 x i64> %185, i64 1
  %215 = extractelement <2 x i64> %185, i64 0
  br label %216

216:                                              ; preds = %213, %138
  %217 = phi i64 [ %176, %138 ], [ %214, %213 ]
  %218 = phi i64 [ %177, %138 ], [ %215, %213 ]
  store i64 %218, ptr %12, align 16
  store i64 %217, ptr %135, align 8
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 8 dereferenceable(16) %14, ptr noundef nonnull align 16 dereferenceable(16) %12, i64 16, i1 false), !tbaa.struct !20
  call void @llvm.lifetime.end.p0(ptr nonnull %13) #12
  call void @llvm.lifetime.end.p0(ptr nonnull %12) #12
  %219 = ashr i32 %167, 6
  %220 = sext i32 %219 to i64
  %221 = getelementptr inbounds [8 x i8], ptr %14, i64 %220
  %222 = load i64, ptr %221, align 8, !tbaa !14
  %223 = and i32 %167, 63
  %224 = zext nneg i32 %223 to i64
  %225 = lshr i64 %222, %224
  %226 = trunc i64 %225 to i32
  %227 = and i32 %226, 1
  %228 = shl i64 %158, 13
  %229 = xor i64 %228, %158
  %230 = lshr i64 %229, 7
  %231 = xor i64 %230, %229
  %232 = shl i64 %231, 17
  %233 = xor i64 %232, %231
  %234 = lshr i64 %233, 11
  %235 = uitofp nneg i64 %234 to double
  %236 = fmul nnan double %235, f0x3CA0000000000000
  %237 = fcmp olt double %236, 5.000000e-02
  %238 = zext i1 %237 to i32
  %239 = xor i32 %227, %238
  %240 = getelementptr inbounds nuw [12 x i8], ptr @obs, i64 %139
  store i32 %151, ptr %240, align 4, !tbaa !24
  %241 = getelementptr inbounds nuw i8, ptr %240, i64 4
  store i32 %167, ptr %241, align 4, !tbaa !26
  %242 = getelementptr inbounds nuw i8, ptr %240, i64 8
  store i32 %239, ptr %242, align 4, !tbaa !27
  call void @llvm.lifetime.end.p0(ptr nonnull %14) #12
  %243 = add nuw nsw i64 %139, 1
  %244 = icmp eq i64 %243, 60
  br i1 %244, label %245, label %138, !llvm.loop !28

245:                                              ; preds = %216
  store i64 %233, ptr @rs, align 8, !tbaa !14
  call void @llvm.lifetime.start.p0(ptr nonnull %16) #12
  call void @llvm.lifetime.start.p0(ptr nonnull %17) #12
  %246 = call fastcc i32 @arm_exhaustive(i32 noundef %113, i32 noundef 0, ptr noundef %16)
  %247 = call fastcc i32 @arm_exhaustive(i32 noundef %113, i32 noundef 1, ptr noundef %17)
  call void @llvm.lifetime.start.p0(ptr nonnull %10)
  call void @llvm.lifetime.start.p0(ptr nonnull %7) #12
  call void @llvm.lifetime.start.p0(ptr nonnull %8) #12
  %248 = call i32 @clock_gettime(i32 noundef 1, ptr noundef nonnull %7) #12
  %249 = load i32, ptr @N, align 4, !tbaa !9
  %250 = icmp sgt i32 %249, 0
  br i1 %250, label %251, label %262

251:                                              ; preds = %245
  %252 = zext nneg i32 %249 to i64
  %253 = shl nuw nsw i64 %252, 4
  call void @llvm.memset.p0.i64(ptr nonnull align 16 @radj, i8 0, i64 %253, i1 false), !tbaa !14
  br label %254

254:                                              ; preds = %271, %251
  %255 = phi i64 [ 0, %251 ], [ %272, %271 ]
  %256 = getelementptr inbounds nuw [16 x i8], ptr @adj, i64 %255
  %257 = and i64 %255, 63
  %258 = shl nuw i64 1, %257
  %259 = lshr i64 %255, 6
  %260 = and i64 %259, 67108863
  %261 = getelementptr inbounds nuw [8 x i8], ptr @radj, i64 %260
  br label %274

262:                                              ; preds = %271, %245
  call void @llvm.lifetime.start.p0(ptr nonnull %9) #12
  %263 = getelementptr inbounds nuw i8, ptr %5, i64 8
  %264 = zext i32 %249 to i64
  %265 = getelementptr inbounds nuw i8, ptr %3, i64 8
  %266 = and i64 %264, 1
  %267 = icmp eq i32 %249, 1
  %268 = and i64 %264, 2147483646
  %269 = icmp eq i64 %266, 0
  %270 = trunc i32 %249 to i1
  br label %301

271:                                              ; preds = %288
  %272 = add nuw nsw i64 %255, 1
  %273 = icmp eq i64 %272, %252
  br i1 %273, label %262, label %254, !llvm.loop !29

274:                                              ; preds = %288, %254
  %275 = phi i64 [ 0, %254 ], [ %289, %288 ]
  %276 = lshr i64 %275, 6
  %277 = and i64 %276, 67108863
  %278 = getelementptr inbounds nuw [8 x i8], ptr %256, i64 %277
  %279 = load i64, ptr %278, align 8, !tbaa !14
  %280 = and i64 %275, 63
  %281 = shl nuw i64 1, %280
  %282 = and i64 %281, %279
  %283 = icmp eq i64 %282, 0
  br i1 %283, label %288, label %284

284:                                              ; preds = %274
  %285 = getelementptr inbounds nuw [16 x i8], ptr %261, i64 %275
  %286 = load i64, ptr %285, align 8, !tbaa !14
  %287 = or i64 %286, %258
  store i64 %287, ptr %285, align 8, !tbaa !14
  br label %288

288:                                              ; preds = %284, %274
  %289 = add nuw nsw i64 %275, 1
  %290 = icmp eq i64 %289, %252
  br i1 %290, label %271, label %274, !llvm.loop !30

291:                                              ; preds = %451
  br i1 %250, label %292, label %560

292:                                              ; preds = %291
  %293 = icmp sgt i32 %452, 0
  %294 = add nsw i32 %452, -1
  %295 = zext i32 %452 to i64
  %296 = and i64 %295, 1
  %297 = icmp eq i32 %452, 1
  %298 = and i64 %295, 2147483646
  %299 = icmp eq i64 %296, 0
  %300 = trunc i32 %452 to i1
  br label %458

301:                                              ; preds = %451, %262
  %302 = phi i64 [ 0, %262 ], [ %453, %451 ]
  %303 = phi i32 [ 0, %262 ], [ %452, %451 ]
  %304 = getelementptr inbounds nuw [12 x i8], ptr @obs, i64 %302
  %305 = getelementptr inbounds nuw i8, ptr %304, i64 8
  %306 = load i32, ptr %305, align 4, !tbaa !27
  %307 = icmp eq i32 %306, 0
  br i1 %307, label %308, label %451

308:                                              ; preds = %301
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(16) %10, i8 0, i64 16, i1 false)
  %309 = load i32, ptr %304, align 4, !tbaa !24
  call void @llvm.lifetime.start.p0(ptr nonnull %5) #12
  %310 = and i32 %309, 63
  %311 = zext nneg i32 %310 to i64
  %312 = shl nuw i64 1, %311
  %313 = ashr i32 %309, 6
  %314 = sext i32 %313 to i64
  %315 = getelementptr inbounds [8 x i8], ptr %5, i64 %314
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(16) %5, i8 0, i64 16, i1 false)
  %316 = load i64, ptr %315, align 8, !tbaa !14
  %317 = or i64 %316, %312
  store i64 %317, ptr %315, align 8, !tbaa !14
  call void @llvm.lifetime.start.p0(ptr nonnull %6) #12
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 16 dereferenceable(16) %6, ptr noundef nonnull align 16 dereferenceable(16) %5, i64 16, i1 false), !tbaa.struct !20
  %318 = load i64, ptr %263, align 8
  %319 = load i64, ptr %5, align 16
  br i1 %136, label %320, label %359

320:                                              ; preds = %308
  %321 = load <2 x i64>, ptr %5, align 16
  br label %322

322:                                              ; preds = %320, %325
  %323 = phi i32 [ %330, %325 ], [ 0, %320 ]
  %324 = phi <2 x i64> [ %328, %325 ], [ %321, %320 ]
  br i1 %250, label %332, label %325

325:                                              ; preds = %352, %322
  %326 = phi <2 x i64> [ zeroinitializer, %322 ], [ %353, %352 ]
  %327 = xor <2 x i64> %324, splat (i64 -1)
  %328 = or <2 x i64> %326, %324
  %329 = and <2 x i64> %326, %327
  store <2 x i64> %329, ptr %6, align 16
  %330 = add nuw nsw i32 %323, 1
  %331 = icmp eq i32 %330, %113
  br i1 %331, label %356, label %322, !llvm.loop !22

332:                                              ; preds = %322, %352
  %333 = phi i64 [ %354, %352 ], [ 0, %322 ]
  %334 = phi <2 x i64> [ %353, %352 ], [ zeroinitializer, %322 ]
  %335 = lshr i64 %333, 6
  %336 = and i64 %335, 67108863
  %337 = getelementptr inbounds nuw [8 x i8], ptr %6, i64 %336
  %338 = load i64, ptr %337, align 8, !tbaa !14
  %339 = and i64 %333, 63
  %340 = shl nuw i64 1, %339
  %341 = and i64 %338, %340
  %342 = icmp eq i64 %341, 0
  br i1 %342, label %352, label %343

343:                                              ; preds = %332
  %344 = getelementptr inbounds nuw [8 x i8], ptr %10, i64 %336
  %345 = load i64, ptr %344, align 8, !tbaa !14
  %346 = and i64 %345, %340
  %347 = icmp eq i64 %346, 0
  br i1 %347, label %348, label %352

348:                                              ; preds = %343
  %349 = getelementptr inbounds nuw [16 x i8], ptr @adj, i64 %333
  %350 = load <2 x i64>, ptr %349, align 16, !tbaa !14
  %351 = or <2 x i64> %350, %334
  br label %352

352:                                              ; preds = %348, %343, %332
  %353 = phi <2 x i64> [ %334, %332 ], [ %351, %348 ], [ %334, %343 ]
  %354 = add nuw nsw i64 %333, 1
  %355 = icmp eq i64 %354, %264
  br i1 %355, label %325, label %332, !llvm.loop !23

356:                                              ; preds = %325
  %357 = extractelement <2 x i64> %328, i64 1
  %358 = extractelement <2 x i64> %328, i64 0
  br label %359

359:                                              ; preds = %356, %308
  %360 = phi i64 [ %318, %308 ], [ %357, %356 ]
  %361 = phi i64 [ %319, %308 ], [ %358, %356 ]
  call void @llvm.lifetime.end.p0(ptr nonnull %6) #12
  call void @llvm.lifetime.end.p0(ptr nonnull %5) #12
  %362 = getelementptr inbounds nuw i8, ptr %304, i64 4
  %363 = load i32, ptr %362, align 4, !tbaa !26
  call void @llvm.lifetime.start.p0(ptr nonnull %3) #12
  %364 = and i32 %363, 63
  %365 = zext nneg i32 %364 to i64
  %366 = shl nuw i64 1, %365
  %367 = ashr i32 %363, 6
  %368 = sext i32 %367 to i64
  %369 = getelementptr inbounds [8 x i8], ptr %3, i64 %368
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(16) %3, i8 0, i64 16, i1 false)
  %370 = load i64, ptr %369, align 8, !tbaa !14
  %371 = or i64 %370, %366
  store i64 %371, ptr %369, align 8, !tbaa !14
  call void @llvm.lifetime.start.p0(ptr nonnull %4) #12
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 16 dereferenceable(16) %4, ptr noundef nonnull align 16 dereferenceable(16) %3, i64 16, i1 false), !tbaa.struct !20
  %372 = load i64, ptr %265, align 8
  %373 = load i64, ptr %3, align 16
  br i1 %136, label %374, label %438

374:                                              ; preds = %359
  %375 = load <2 x i64>, ptr %3, align 16
  br label %376

376:                                              ; preds = %374, %396
  %377 = phi i32 [ %401, %396 ], [ 0, %374 ]
  %378 = phi <2 x i64> [ %399, %396 ], [ %375, %374 ]
  br i1 %250, label %379, label %396

379:                                              ; preds = %376
  br i1 %267, label %381, label %403

380:                                              ; preds = %430
  br i1 %269, label %396, label %381

381:                                              ; preds = %380, %379
  %382 = phi i64 [ 0, %379 ], [ %432, %380 ]
  %383 = phi <2 x i64> [ zeroinitializer, %379 ], [ %431, %380 ]
  call void @llvm.assume(i1 %270)
  %384 = lshr i64 %382, 6
  %385 = and i64 %384, 67108863
  %386 = getelementptr inbounds nuw [8 x i8], ptr %4, i64 %385
  %387 = load i64, ptr %386, align 8, !tbaa !14
  %388 = and i64 %382, 63
  %389 = shl nuw i64 1, %388
  %390 = and i64 %387, %389
  %391 = icmp eq i64 %390, 0
  br i1 %391, label %396, label %392

392:                                              ; preds = %381
  %393 = getelementptr inbounds nuw [16 x i8], ptr @radj, i64 %382
  %394 = load <2 x i64>, ptr %393, align 16, !tbaa !14
  %395 = or <2 x i64> %394, %383
  br label %396

396:                                              ; preds = %380, %392, %381, %376
  %397 = phi <2 x i64> [ zeroinitializer, %376 ], [ %431, %380 ], [ %383, %381 ], [ %395, %392 ]
  %398 = xor <2 x i64> %378, splat (i64 -1)
  %399 = or <2 x i64> %397, %378
  %400 = and <2 x i64> %397, %398
  store <2 x i64> %400, ptr %4, align 16
  %401 = add nuw nsw i32 %377, 1
  %402 = icmp eq i32 %401, %113
  br i1 %402, label %435, label %376, !llvm.loop !31

403:                                              ; preds = %379, %430
  %404 = phi i64 [ %432, %430 ], [ 0, %379 ]
  %405 = phi <2 x i64> [ %431, %430 ], [ zeroinitializer, %379 ]
  %406 = phi i64 [ %433, %430 ], [ 0, %379 ]
  %407 = lshr i64 %404, 6
  %408 = and i64 %407, 67108863
  %409 = getelementptr inbounds nuw [8 x i8], ptr %4, i64 %408
  %410 = load i64, ptr %409, align 8, !tbaa !14
  %411 = and i64 %404, 62
  %412 = shl nuw nsw i64 1, %411
  %413 = and i64 %410, %412
  %414 = icmp eq i64 %413, 0
  br i1 %414, label %419, label %415

415:                                              ; preds = %403
  %416 = getelementptr inbounds nuw [16 x i8], ptr @radj, i64 %404
  %417 = load <2 x i64>, ptr %416, align 16, !tbaa !14
  %418 = or <2 x i64> %417, %405
  br label %419

419:                                              ; preds = %415, %403
  %420 = phi <2 x i64> [ %405, %403 ], [ %418, %415 ]
  %421 = or disjoint i64 %404, 1
  %422 = and i64 %421, 63
  %423 = shl nuw i64 1, %422
  %424 = and i64 %410, %423
  %425 = icmp eq i64 %424, 0
  br i1 %425, label %430, label %426

426:                                              ; preds = %419
  %427 = getelementptr inbounds nuw [16 x i8], ptr @radj, i64 %421
  %428 = load <2 x i64>, ptr %427, align 16, !tbaa !14
  %429 = or <2 x i64> %428, %420
  br label %430

430:                                              ; preds = %426, %419
  %431 = phi <2 x i64> [ %420, %419 ], [ %429, %426 ]
  %432 = add nuw nsw i64 %404, 2
  %433 = add i64 %406, 2
  %434 = icmp eq i64 %433, %268
  br i1 %434, label %380, label %403, !llvm.loop !32

435:                                              ; preds = %396
  %436 = extractelement <2 x i64> %399, i64 1
  %437 = extractelement <2 x i64> %399, i64 0
  br label %438

438:                                              ; preds = %435, %359
  %439 = phi i64 [ %372, %359 ], [ %436, %435 ]
  %440 = phi i64 [ %373, %359 ], [ %437, %435 ]
  call void @llvm.lifetime.end.p0(ptr nonnull %4) #12
  call void @llvm.lifetime.end.p0(ptr nonnull %3) #12
  %441 = and i64 %440, %361
  %442 = and i64 %439, %360
  %443 = icmp ne i64 %441, 0
  %444 = icmp ne i64 %442, 0
  %445 = select i1 %443, i1 true, i1 %444
  br i1 %445, label %446, label %451

446:                                              ; preds = %438
  %447 = add nsw i32 %303, 1
  %448 = sext i32 %303 to i64
  %449 = getelementptr inbounds [16 x i8], ptr %9, i64 %448
  store i64 %441, ptr %449, align 16
  %450 = getelementptr inbounds nuw i8, ptr %449, i64 8
  store i64 %442, ptr %450, align 8, !tbaa !21
  br label %451

451:                                              ; preds = %446, %438, %301
  %452 = phi i32 [ %303, %301 ], [ %447, %446 ], [ %303, %438 ]
  %453 = add nuw nsw i64 %302, 1
  %454 = icmp eq i64 %453, 60
  br i1 %454, label %291, label %301, !llvm.loop !33

455:                                              ; preds = %556
  %456 = icmp slt i32 %558, 2
  %457 = zext i1 %456 to i32
  br label %560

458:                                              ; preds = %556, %292
  %459 = phi i32 [ 0, %292 ], [ %462, %556 ]
  %460 = phi i32 [ 1073741824, %292 ], [ %558, %556 ]
  %461 = phi i32 [ 0, %292 ], [ %557, %556 ]
  %462 = add nuw nsw i32 %459, 1
  %463 = icmp slt i32 %462, %249
  br i1 %463, label %464, label %556

464:                                              ; preds = %458
  %465 = lshr i32 %459, 6
  %466 = zext nneg i32 %465 to i64
  %467 = and i32 %459, 63
  %468 = zext nneg i32 %467 to i64
  %469 = shl nuw i64 1, %468
  %470 = getelementptr inbounds nuw [8 x i8], ptr %11, i64 %466
  br label %471

471:                                              ; preds = %551, %464
  %472 = phi i32 [ %462, %464 ], [ %554, %551 ]
  %473 = phi i32 [ %460, %464 ], [ %553, %551 ]
  %474 = phi i32 [ %461, %464 ], [ %552, %551 ]
  br i1 %293, label %475, label %497

475:                                              ; preds = %471
  %476 = lshr i32 %472, 6
  %477 = zext nneg i32 %476 to i64
  %478 = and i32 %472, 63
  %479 = zext nneg i32 %478 to i64
  %480 = shl nuw i64 1, %479
  br i1 %297, label %482, label %500

481:                                              ; preds = %531
  br i1 %299, label %497, label %482

482:                                              ; preds = %481, %475
  %483 = phi i64 [ 0, %475 ], [ %533, %481 ]
  %484 = phi i32 [ 0, %475 ], [ %532, %481 ]
  call void @llvm.assume(i1 %300)
  %485 = getelementptr inbounds nuw [16 x i8], ptr %9, i64 %483
  %486 = getelementptr inbounds nuw [8 x i8], ptr %485, i64 %466
  %487 = load i64, ptr %486, align 8, !tbaa !14
  %488 = and i64 %487, %469
  %489 = icmp eq i64 %488, 0
  br i1 %489, label %490, label %495

490:                                              ; preds = %482
  %491 = getelementptr inbounds nuw [8 x i8], ptr %485, i64 %477
  %492 = load i64, ptr %491, align 8, !tbaa !14
  %493 = and i64 %492, %480
  %494 = icmp eq i64 %493, 0
  br i1 %494, label %497, label %495

495:                                              ; preds = %490, %482
  %496 = add nsw i32 %484, 1
  br label %497

497:                                              ; preds = %481, %495, %490, %471
  %498 = phi i32 [ 0, %471 ], [ %532, %481 ], [ %496, %495 ], [ %484, %490 ]
  %499 = icmp slt i32 %498, %294
  br i1 %499, label %551, label %536

500:                                              ; preds = %475, %531
  %501 = phi i64 [ %533, %531 ], [ 0, %475 ]
  %502 = phi i32 [ %532, %531 ], [ 0, %475 ]
  %503 = phi i64 [ %534, %531 ], [ 0, %475 ]
  %504 = getelementptr inbounds nuw [16 x i8], ptr %9, i64 %501
  %505 = getelementptr inbounds nuw [8 x i8], ptr %504, i64 %466
  %506 = load i64, ptr %505, align 8, !tbaa !14
  %507 = and i64 %506, %469
  %508 = icmp eq i64 %507, 0
  br i1 %508, label %509, label %514

509:                                              ; preds = %500
  %510 = getelementptr inbounds nuw [8 x i8], ptr %504, i64 %477
  %511 = load i64, ptr %510, align 8, !tbaa !14
  %512 = and i64 %511, %480
  %513 = icmp eq i64 %512, 0
  br i1 %513, label %516, label %514

514:                                              ; preds = %509, %500
  %515 = add nsw i32 %502, 1
  br label %516

516:                                              ; preds = %514, %509
  %517 = phi i32 [ %515, %514 ], [ %502, %509 ]
  %518 = getelementptr inbounds nuw [16 x i8], ptr %9, i64 %501
  %519 = getelementptr inbounds nuw i8, ptr %518, i64 16
  %520 = getelementptr inbounds nuw [8 x i8], ptr %519, i64 %466
  %521 = load i64, ptr %520, align 8, !tbaa !14
  %522 = and i64 %521, %469
  %523 = icmp eq i64 %522, 0
  br i1 %523, label %524, label %529

524:                                              ; preds = %516
  %525 = getelementptr inbounds nuw [8 x i8], ptr %519, i64 %477
  %526 = load i64, ptr %525, align 8, !tbaa !14
  %527 = and i64 %526, %480
  %528 = icmp eq i64 %527, 0
  br i1 %528, label %531, label %529

529:                                              ; preds = %524, %516
  %530 = add nsw i32 %517, 1
  br label %531

531:                                              ; preds = %529, %524
  %532 = phi i32 [ %530, %529 ], [ %517, %524 ]
  %533 = add nuw nsw i64 %501, 2
  %534 = add i64 %503, 2
  %535 = icmp eq i64 %534, %298
  br i1 %535, label %481, label %500, !llvm.loop !34

536:                                              ; preds = %497
  %537 = add nsw i32 %474, 1
  call void @llvm.lifetime.start.p0(ptr nonnull %11) #12
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(16) %11, i8 0, i64 16, i1 false)
  %538 = load i64, ptr %470, align 8, !tbaa !14
  %539 = or i64 %538, %469
  store i64 %539, ptr %470, align 8, !tbaa !14
  %540 = and i32 %472, 63
  %541 = zext nneg i32 %540 to i64
  %542 = shl nuw i64 1, %541
  %543 = lshr i32 %472, 6
  %544 = zext nneg i32 %543 to i64
  %545 = getelementptr inbounds nuw [8 x i8], ptr %11, i64 %544
  %546 = load i64, ptr %545, align 8, !tbaa !14
  %547 = or i64 %546, %542
  store i64 %547, ptr %545, align 8, !tbaa !14
  %548 = call fastcc i32 @bad_count(ptr noundef %11, i32 noundef %113)
  %549 = call i32 @llvm.smin.i32(i32 %548, i32 %473)
  %550 = icmp eq i32 %549, 0
  call void @llvm.lifetime.end.p0(ptr nonnull %11) #12
  br i1 %550, label %556, label %551

551:                                              ; preds = %536, %497
  %552 = phi i32 [ %474, %497 ], [ %537, %536 ]
  %553 = phi i32 [ %473, %497 ], [ %549, %536 ]
  %554 = add nuw i32 %472, 1
  %555 = icmp eq i32 %554, %249
  br i1 %555, label %556, label %471, !llvm.loop !35

556:                                              ; preds = %551, %536, %458
  %557 = phi i32 [ %461, %458 ], [ %552, %551 ], [ %537, %536 ]
  %558 = phi i32 [ %460, %458 ], [ %553, %551 ], [ 0, %536 ]
  %559 = icmp eq i32 %462, %249
  br i1 %559, label %455, label %458, !llvm.loop !36

560:                                              ; preds = %291, %455
  %561 = phi i32 [ 0, %291 ], [ %557, %455 ]
  %562 = phi i32 [ 0, %291 ], [ %457, %455 ]
  %563 = call i32 @clock_gettime(i32 noundef 1, ptr noundef nonnull %8) #12
  %564 = load i64, ptr %8, align 8, !tbaa !37
  %565 = load i64, ptr %7, align 8, !tbaa !37
  %566 = sub nsw i64 %564, %565
  %567 = sitofp i64 %566 to double
  %568 = getelementptr inbounds nuw i8, ptr %8, i64 8
  %569 = load i64, ptr %568, align 8, !tbaa !39
  %570 = getelementptr inbounds nuw i8, ptr %7, i64 8
  %571 = load i64, ptr %570, align 8, !tbaa !39
  %572 = sub nsw i64 %569, %571
  %573 = sitofp i64 %572 to double
  %574 = fdiv double %573, 1.000000e+06
  %575 = call double @llvm.fmuladd.f64(double %567, double 1.000000e+03, double %574)
  call void @llvm.lifetime.end.p0(ptr nonnull %9) #12
  call void @llvm.lifetime.end.p0(ptr nonnull %8) #12
  call void @llvm.lifetime.end.p0(ptr nonnull %7) #12
  call void @llvm.lifetime.end.p0(ptr nonnull %10)
  %576 = load double, ptr %16, align 8, !tbaa !40
  %577 = load double, ptr %17, align 8, !tbaa !40
  %578 = call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str, i32 noundef %113, i32 noundef 60, i32 noundef %246, double noundef %576, i32 noundef %247, double noundef %577, i32 noundef %562, double noundef %575, i32 noundef %561)
  %579 = icmp ne i32 %247, 0
  %580 = icmp ne i32 %562, 0
  %581 = and i1 %579, %580
  %582 = select i1 %581, ptr @.str.2, ptr @.str.3
  %583 = call i32 @puts(ptr nonnull dereferenceable(1) %582)
  %584 = icmp sgt i32 %0, 3
  br i1 %584, label %585, label %653

585:                                              ; preds = %560
  %586 = getelementptr inbounds nuw i8, ptr %1, i64 16
  %587 = load ptr, ptr %586, align 8, !tbaa !10
  %588 = call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %587, ptr noundef nonnull dereferenceable(7) @.str.4) #13
  %589 = icmp eq i32 %588, 0
  br i1 %589, label %590, label %653

590:                                              ; preds = %585
  %591 = getelementptr inbounds nuw i8, ptr %1, i64 24
  %592 = load ptr, ptr %591, align 8, !tbaa !10
  %593 = call noalias ptr @fopen(ptr noundef %592, ptr noundef nonnull @.str.5)
  %594 = load i32, ptr @N, align 4, !tbaa !9
  %595 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %593, ptr noundef nonnull @.str.6, i32 noundef %594, i32 noundef %113) #12
  %596 = call i64 @fwrite(ptr nonnull @.str.7, i64 22, i64 1, ptr %593)
  %597 = load i32, ptr @N, align 4, !tbaa !9
  %598 = icmp sgt i32 %597, 0
  br i1 %598, label %599, label %606

599:                                              ; preds = %590, %611
  %600 = phi i32 [ %612, %611 ], [ %597, %590 ]
  %601 = phi i64 [ %613, %611 ], [ 0, %590 ]
  %602 = icmp sgt i32 %600, 0
  br i1 %602, label %603, label %611

603:                                              ; preds = %599
  %604 = getelementptr inbounds nuw [16 x i8], ptr @adj, i64 %601
  %605 = trunc nuw nsw i64 %601 to i32
  br label %616

606:                                              ; preds = %611, %590
  %607 = call i64 @fwrite(ptr nonnull @.str.9, i64 3, i64 1, ptr %593)
  %608 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %593, ptr noundef nonnull @.str.10, i32 noundef %114, i32 noundef %116) #12
  %609 = call i64 @fwrite(ptr nonnull @.str.11, i64 18, i64 1, ptr %593)
  %610 = call i64 @fwrite(ptr nonnull @.str.12, i64 20, i64 1, ptr %593)
  br label %642

611:                                              ; preds = %632, %599
  %612 = phi i32 [ %600, %599 ], [ %633, %632 ]
  %613 = add nuw nsw i64 %601, 1
  %614 = sext i32 %612 to i64
  %615 = icmp slt i64 %613, %614
  br i1 %615, label %599, label %606, !llvm.loop !42

616:                                              ; preds = %603, %632
  %617 = phi i32 [ %600, %603 ], [ %633, %632 ]
  %618 = phi i32 [ %600, %603 ], [ %634, %632 ]
  %619 = phi i32 [ 0, %603 ], [ %635, %632 ]
  %620 = lshr i32 %619, 6
  %621 = zext nneg i32 %620 to i64
  %622 = getelementptr inbounds nuw [8 x i8], ptr %604, i64 %621
  %623 = load i64, ptr %622, align 8, !tbaa !14
  %624 = and i32 %619, 63
  %625 = zext nneg i32 %624 to i64
  %626 = shl nuw i64 1, %625
  %627 = and i64 %623, %626
  %628 = icmp eq i64 %627, 0
  br i1 %628, label %632, label %629

629:                                              ; preds = %616
  %630 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %593, ptr noundef nonnull @.str.8, i32 noundef %605, i32 noundef %619) #12
  %631 = load i32, ptr @N, align 4, !tbaa !9
  br label %632

632:                                              ; preds = %616, %629
  %633 = phi i32 [ %617, %616 ], [ %631, %629 ]
  %634 = phi i32 [ %618, %616 ], [ %631, %629 ]
  %635 = add nuw nsw i32 %619, 1
  %636 = icmp slt i32 %635, %634
  br i1 %636, label %616, label %611, !llvm.loop !43

637:                                              ; preds = %642
  %638 = call i64 @fwrite(ptr nonnull @.str.9, i64 3, i64 1, ptr %593)
  %639 = call i32 @fclose(ptr noundef %593)
  %640 = load i32, ptr @N, align 4, !tbaa !9
  %641 = call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.14, i32 noundef %640, i32 noundef 60)
  br label %653

642:                                              ; preds = %606, %642
  %643 = phi i64 [ %651, %642 ], [ 0, %606 ]
  %644 = getelementptr inbounds nuw [12 x i8], ptr @obs, i64 %643
  %645 = load i32, ptr %644, align 4, !tbaa !24
  %646 = getelementptr inbounds nuw i8, ptr %644, i64 4
  %647 = load i32, ptr %646, align 4, !tbaa !26
  %648 = getelementptr inbounds nuw i8, ptr %644, i64 8
  %649 = load i32, ptr %648, align 4, !tbaa !27
  %650 = call i32 (ptr, ptr, ...) @fprintf(ptr noundef %593, ptr noundef nonnull @.str.13, i32 noundef %645, i32 noundef %647, i32 noundef %649) #12
  %651 = add nuw nsw i64 %643, 1
  %652 = icmp samesign ult i64 %643, 59
  br i1 %652, label %642, label %637, !llvm.loop !44

653:                                              ; preds = %637, %585, %560
  call void @llvm.lifetime.end.p0(ptr nonnull %17) #12
  call void @llvm.lifetime.end.p0(ptr nonnull %16) #12
  call void @llvm.lifetime.end.p0(ptr nonnull %15) #12
  ret i32 0
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nounwind sspstrong uwtable
define internal fastcc range(i32 0, 2) i32 @arm_exhaustive(i32 noundef %0, i32 noundef range(i32 0, 2) %1, ptr nofree noundef nonnull writeonly captures(none) %2) unnamed_addr #0 {
  %4 = alloca %struct.timespec, align 8
  %5 = alloca %struct.timespec, align 8
  %6 = alloca %struct.BS, align 8
  call void @llvm.lifetime.start.p0(ptr nonnull %4) #12
  call void @llvm.lifetime.start.p0(ptr nonnull %5) #12
  %7 = call i32 @clock_gettime(i32 noundef 1, ptr noundef nonnull %4) #12
  %8 = load i32, ptr @N, align 4, !tbaa !9
  %9 = icmp sgt i32 %8, 0
  br i1 %9, label %13, label %47

10:                                               ; preds = %25, %13
  %11 = phi i32 [ %15, %13 ], [ %42, %25 ]
  %12 = icmp eq i32 %16, %8
  br i1 %12, label %44, label %13, !llvm.loop !45

13:                                               ; preds = %3, %10
  %14 = phi i32 [ %16, %10 ], [ 0, %3 ]
  %15 = phi i32 [ %11, %10 ], [ 1073741824, %3 ]
  %16 = add nuw nsw i32 %14, 1
  %17 = icmp slt i32 %16, %8
  br i1 %17, label %18, label %10

18:                                               ; preds = %13
  %19 = and i32 %14, 63
  %20 = zext nneg i32 %19 to i64
  %21 = shl nuw i64 1, %20
  %22 = lshr i32 %14, 6
  %23 = zext nneg i32 %22 to i64
  %24 = getelementptr inbounds nuw [8 x i8], ptr %6, i64 %23
  br label %28

25:                                               ; preds = %28
  %26 = add nuw i32 %29, 1
  %27 = icmp eq i32 %26, %8
  br i1 %27, label %10, label %28, !llvm.loop !46

28:                                               ; preds = %18, %25
  %29 = phi i32 [ %16, %18 ], [ %26, %25 ]
  %30 = phi i32 [ %15, %18 ], [ %42, %25 ]
  call void @llvm.lifetime.start.p0(ptr nonnull %6) #12
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(16) %6, i8 0, i64 16, i1 false)
  %31 = load i64, ptr %24, align 8, !tbaa !14
  %32 = or i64 %31, %21
  store i64 %32, ptr %24, align 8, !tbaa !14
  %33 = and i32 %29, 63
  %34 = zext nneg i32 %33 to i64
  %35 = shl nuw i64 1, %34
  %36 = lshr i32 %29, 6
  %37 = zext nneg i32 %36 to i64
  %38 = getelementptr inbounds nuw [8 x i8], ptr %6, i64 %37
  %39 = load i64, ptr %38, align 8, !tbaa !14
  %40 = or i64 %39, %35
  store i64 %40, ptr %38, align 8, !tbaa !14
  %41 = call fastcc i32 @bad_count(ptr noundef %6, i32 noundef %0)
  %42 = call i32 @llvm.smin.i32(i32 %41, i32 %30)
  %43 = icmp eq i32 %42, 0
  call void @llvm.lifetime.end.p0(ptr nonnull %6) #12
  br i1 %43, label %47, label %25

44:                                               ; preds = %10
  %45 = icmp sle i32 %11, %1
  %46 = zext i1 %45 to i32
  br label %47

47:                                               ; preds = %28, %44, %3
  %48 = phi i32 [ %46, %44 ], [ 0, %3 ], [ 1, %28 ]
  %49 = call i32 @clock_gettime(i32 noundef 1, ptr noundef nonnull %5) #12
  %50 = load i64, ptr %5, align 8, !tbaa !37
  %51 = load i64, ptr %4, align 8, !tbaa !37
  %52 = sub nsw i64 %50, %51
  %53 = sitofp i64 %52 to double
  %54 = getelementptr inbounds nuw i8, ptr %5, i64 8
  %55 = load i64, ptr %54, align 8, !tbaa !39
  %56 = getelementptr inbounds nuw i8, ptr %4, i64 8
  %57 = load i64, ptr %56, align 8, !tbaa !39
  %58 = sub nsw i64 %55, %57
  %59 = sitofp i64 %58 to double
  %60 = fdiv double %59, 1.000000e+06
  %61 = call double @llvm.fmuladd.f64(double %53, double 1.000000e+03, double %60)
  store double %61, ptr %2, align 8, !tbaa !40
  call void @llvm.lifetime.end.p0(ptr nonnull %5) #12
  call void @llvm.lifetime.end.p0(ptr nonnull %4) #12
  ret i32 %48
}

; Function Attrs: nofree nounwind
declare noundef i32 @printf(ptr noundef readonly captures(none), ...) local_unnamed_addr #2

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read)
declare i32 @strcmp(ptr noundef captures(none), ptr noundef captures(none)) local_unnamed_addr #3

; Function Attrs: nofree nounwind
declare noalias noundef ptr @fopen(ptr noundef readonly captures(none), ptr noundef readonly captures(none)) local_unnamed_addr #2

; Function Attrs: nofree nounwind
declare noundef i32 @fprintf(ptr noundef captures(none), ptr noundef readonly captures(none), ...) local_unnamed_addr #2

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nofree nounwind
declare noundef i32 @fclose(ptr noundef captures(none)) local_unnamed_addr #2

; Function Attrs: mustprogress nocallback nofree nounwind willreturn
declare i64 @strtol(ptr noundef readonly, ptr noundef captures(none), i32 noundef) local_unnamed_addr #4

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #5

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

; Function Attrs: nounwind
declare i32 @clock_gettime(i32 noundef, ptr noundef) local_unnamed_addr #6

; Function Attrs: nofree norecurse nosync nounwind sspstrong memory(read, inaccessiblemem: none, target_mem: none) uwtable
define internal fastcc i32 @bad_count(ptr nofree noundef nonnull readonly captures(none) %0, i32 noundef %1) unnamed_addr #7 {
  %3 = alloca %struct.BS, align 16
  %4 = alloca %struct.BS, align 16
  %5 = alloca %struct.BS, align 8
  %6 = load i1, ptr @nobs, align 4
  br i1 %6, label %7, label %13

7:                                                ; preds = %2
  %8 = getelementptr inbounds nuw i8, ptr %3, i64 8
  %9 = icmp sgt i32 %1, 0
  %10 = load i32, ptr @N, align 4
  %11 = icmp sgt i32 %10, 0
  %12 = zext nneg i32 %10 to i64
  br label %15

13:                                               ; preds = %69, %2
  %14 = phi i32 [ 0, %2 ], [ %87, %69 ]
  ret i32 %14

15:                                               ; preds = %7, %69
  %16 = phi i64 [ 0, %7 ], [ %88, %69 ]
  %17 = phi i32 [ 0, %7 ], [ %87, %69 ]
  call void @llvm.lifetime.start.p0(ptr nonnull %5) #12
  %18 = getelementptr inbounds nuw [12 x i8], ptr @obs, i64 %16
  %19 = load i32, ptr %18, align 4, !tbaa !24
  call void @llvm.lifetime.start.p0(ptr nonnull %3) #12
  %20 = and i32 %19, 63
  %21 = zext nneg i32 %20 to i64
  %22 = shl nuw i64 1, %21
  %23 = ashr i32 %19, 6
  %24 = sext i32 %23 to i64
  %25 = getelementptr inbounds [8 x i8], ptr %3, i64 %24
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(16) %3, i8 0, i64 16, i1 false)
  %26 = load i64, ptr %25, align 8, !tbaa !14
  %27 = or i64 %26, %22
  store i64 %27, ptr %25, align 8, !tbaa !14
  call void @llvm.lifetime.start.p0(ptr nonnull %4) #12
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 16 dereferenceable(16) %4, ptr noundef nonnull align 16 dereferenceable(16) %3, i64 16, i1 false), !tbaa.struct !20
  %28 = load i64, ptr %8, align 8
  %29 = load i64, ptr %3, align 16
  br i1 %9, label %30, label %69

30:                                               ; preds = %15
  %31 = load <2 x i64>, ptr %3, align 16
  br label %32

32:                                               ; preds = %30, %35
  %33 = phi i32 [ %40, %35 ], [ 0, %30 ]
  %34 = phi <2 x i64> [ %38, %35 ], [ %31, %30 ]
  br i1 %11, label %42, label %35

35:                                               ; preds = %62, %32
  %36 = phi <2 x i64> [ zeroinitializer, %32 ], [ %63, %62 ]
  %37 = xor <2 x i64> %34, splat (i64 -1)
  %38 = or <2 x i64> %36, %34
  %39 = and <2 x i64> %36, %37
  store <2 x i64> %39, ptr %4, align 16
  %40 = add nuw nsw i32 %33, 1
  %41 = icmp eq i32 %40, %1
  br i1 %41, label %66, label %32, !llvm.loop !22

42:                                               ; preds = %32, %62
  %43 = phi i64 [ %64, %62 ], [ 0, %32 ]
  %44 = phi <2 x i64> [ %63, %62 ], [ zeroinitializer, %32 ]
  %45 = lshr i64 %43, 6
  %46 = and i64 %45, 67108863
  %47 = getelementptr inbounds nuw [8 x i8], ptr %4, i64 %46
  %48 = load i64, ptr %47, align 8, !tbaa !14
  %49 = and i64 %43, 63
  %50 = shl nuw i64 1, %49
  %51 = and i64 %48, %50
  %52 = icmp eq i64 %51, 0
  br i1 %52, label %62, label %53

53:                                               ; preds = %42
  %54 = getelementptr inbounds nuw [8 x i8], ptr %0, i64 %46
  %55 = load i64, ptr %54, align 8, !tbaa !14
  %56 = and i64 %55, %50
  %57 = icmp eq i64 %56, 0
  br i1 %57, label %58, label %62

58:                                               ; preds = %53
  %59 = getelementptr inbounds nuw [16 x i8], ptr @adj, i64 %43
  %60 = load <2 x i64>, ptr %59, align 16, !tbaa !14
  %61 = or <2 x i64> %60, %44
  br label %62

62:                                               ; preds = %58, %53, %42
  %63 = phi <2 x i64> [ %44, %42 ], [ %61, %58 ], [ %44, %53 ]
  %64 = add nuw nsw i64 %43, 1
  %65 = icmp eq i64 %64, %12
  br i1 %65, label %35, label %42, !llvm.loop !23

66:                                               ; preds = %35
  %67 = extractelement <2 x i64> %38, i64 1
  %68 = extractelement <2 x i64> %38, i64 0
  br label %69

69:                                               ; preds = %66, %15
  %70 = phi i64 [ %28, %15 ], [ %67, %66 ]
  %71 = phi i64 [ %29, %15 ], [ %68, %66 ]
  store i64 %71, ptr %3, align 16
  store i64 %70, ptr %8, align 8
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 8 dereferenceable(16) %5, ptr noundef nonnull align 16 dereferenceable(16) %3, i64 16, i1 false), !tbaa.struct !20
  call void @llvm.lifetime.end.p0(ptr nonnull %4) #12
  call void @llvm.lifetime.end.p0(ptr nonnull %3) #12
  %72 = getelementptr inbounds nuw i8, ptr %18, i64 4
  %73 = load i32, ptr %72, align 4, !tbaa !26
  %74 = ashr i32 %73, 6
  %75 = sext i32 %74 to i64
  %76 = getelementptr inbounds [8 x i8], ptr %5, i64 %75
  %77 = load i64, ptr %76, align 8, !tbaa !14
  %78 = and i32 %73, 63
  %79 = zext nneg i32 %78 to i64
  %80 = lshr i64 %77, %79
  %81 = trunc i64 %80 to i32
  %82 = and i32 %81, 1
  %83 = getelementptr inbounds nuw i8, ptr %18, i64 8
  %84 = load i32, ptr %83, align 4, !tbaa !27
  %85 = icmp ne i32 %82, %84
  %86 = zext i1 %85 to i32
  %87 = add nuw nsw i32 %17, %86
  call void @llvm.lifetime.end.p0(ptr nonnull %5) #12
  %88 = add nuw nsw i64 %16, 1
  %89 = icmp eq i64 %88, 60
  br i1 %89, label %13, label %15, !llvm.loop !47
}

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #8

; Function Attrs: nofree nounwind
declare noundef i32 @puts(ptr noundef readonly captures(none)) local_unnamed_addr #9

; Function Attrs: nofree nounwind
declare noundef i64 @fwrite(ptr noundef readonly captures(none), i64 noundef, i64 noundef, ptr noundef captures(none)) local_unnamed_addr #9

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.smin.i32(i32, i32) #10

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write)
declare void @llvm.assume(i1 noundef) #11

attributes #0 = { nounwind sspstrong uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nofree nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { mustprogress nocallback nofree nounwind willreturn "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #6 = { nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #7 = { nofree norecurse nosync nounwind sspstrong memory(read, inaccessiblemem: none, target_mem: none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #8 = { mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #9 = { nofree nounwind }
attributes #10 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #11 = { nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write) }
attributes #12 = { nounwind }
attributes #13 = { nounwind willreturn memory(read) }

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
!11 = !{!"p1 omnipotent char", !12, i64 0}
!12 = !{!"any pointer", !7, i64 0}
!13 = distinct !{null}
!14 = !{!15, !15, i64 0}
!15 = !{!"long", !7, i64 0}
!16 = distinct !{!16, !17}
!17 = !{!"llvm.loop.mustprogress"}
!18 = distinct !{!18, !17}
!19 = distinct !{!19, !17}
!20 = !{i64 0, i64 16, !21}
!21 = !{!7, !7, i64 0}
!22 = distinct !{!22, !17}
!23 = distinct !{!23, !17}
!24 = !{!25, !6, i64 0}
!25 = !{!"", !6, i64 0, !6, i64 4, !6, i64 8}
!26 = !{!25, !6, i64 4}
!27 = !{!25, !6, i64 8}
!28 = distinct !{!28, !17}
!29 = distinct !{!29, !17}
!30 = distinct !{!30, !17}
!31 = distinct !{!31, !17}
!32 = distinct !{!32, !17}
!33 = distinct !{!33, !17}
!34 = distinct !{!34, !17}
!35 = distinct !{!35, !17}
!36 = distinct !{!36, !17}
!37 = !{!38, !15, i64 0}
!38 = !{!"timespec", !15, i64 0, !15, i64 8}
!39 = !{!38, !15, i64 8}
!40 = !{!41, !41, i64 0}
!41 = !{!"double", !7, i64 0}
!42 = distinct !{!42, !17}
!43 = distinct !{!43, !17}
!44 = distinct !{!44, !17}
!45 = distinct !{!45, !17}
!46 = distinct !{!46, !17}
!47 = distinct !{!47, !17}
