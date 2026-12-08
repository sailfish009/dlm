; ModuleID = 'src/scissors.c'
source_filename = "src/scissors.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

%struct.Obs = type { i32, i32, i32 }
%struct.BS = type { [4 x i64] }
%struct.timespec = type { i64, i64 }

@__const.main.ns = private unnamed_addr constant [4 x i32] [i32 64, i32 128, i32 200, i32 256], align 16
@n = internal unnamed_addr global i32 0, align 4
@obs = internal unnamed_addr global [60 x %struct.Obs] zeroinitializer, align 16
@main.pn = internal unnamed_addr global [60 x %struct.BS] zeroinitializer, align 16
@.str = private unnamed_addr constant [111 x i8] c"SCISSORS n=%d cold=%.1fms warm=%.1fms speedup=%.2fx cand=%ld kept=%ld np=%d negobs=%d ledger_net=%.0f both=%d\0A\00", align 1
@adj = internal unnamed_addr global [256 x %struct.BS] zeroinitializer, align 16
@str = private unnamed_addr constant [17 x i8] c"SCISSORS-SUMMARY\00", align 1

; Function Attrs: nounwind sspstrong uwtable
define dso_local noundef i32 @main() local_unnamed_addr #0 {
  %1 = alloca %struct.BS, align 8
  %2 = alloca %struct.BS, align 8
  %3 = alloca %struct.timespec, align 8
  %4 = alloca %struct.BS, align 8
  %5 = alloca %struct.BS, align 8
  %6 = alloca %struct.timespec, align 8
  %7 = alloca %struct.BS, align 8
  %8 = alloca %struct.BS, align 8
  %9 = alloca %struct.timespec, align 8
  %10 = alloca %struct.BS, align 8
  %11 = alloca %struct.BS, align 16
  %12 = alloca %struct.BS, align 16
  %13 = alloca %struct.BS, align 8
  %14 = getelementptr inbounds nuw i8, ptr %6, i64 8
  %15 = getelementptr inbounds nuw i8, ptr %9, i64 8
  %16 = getelementptr inbounds nuw i8, ptr %3, i64 8
  %17 = getelementptr inbounds nuw i8, ptr %12, i64 16
  %18 = getelementptr inbounds nuw i8, ptr %11, i64 16
  br label %21

19:                                               ; preds = %399
  %20 = call i32 @puts(ptr nonnull dereferenceable(1) @str)
  ret i32 0

21:                                               ; preds = %0, %399
  %22 = phi i64 [ 0, %0 ], [ %421, %399 ]
  %23 = getelementptr inbounds nuw [4 x i8], ptr @__const.main.ns, i64 %22
  %24 = load i32, ptr %23, align 4, !tbaa !9
  store i32 %24, ptr @n, align 4, !tbaa !9
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(8192) @adj, i8 0, i64 8192, i1 false), !tbaa !10
  %25 = sdiv i32 %24, 3
  %26 = shl nsw i32 %24, 1
  %27 = sdiv i32 %26, 3
  %28 = add nsw i32 %24, -1
  %29 = zext nneg i32 %28 to i64
  %30 = and i64 %29, 1
  %31 = icmp eq i32 %28, 1
  br i1 %31, label %36, label %32

32:                                               ; preds = %21
  %33 = and i64 %29, 2147483646
  br label %52

34:                                               ; preds = %52
  %35 = icmp eq i64 %30, 0
  br i1 %35, label %48, label %36

36:                                               ; preds = %34, %21
  %37 = phi i64 [ 0, %21 ], [ %75, %34 ]
  %38 = phi i64 [ 1, %21 ], [ %74, %34 ]
  %39 = trunc i32 %28 to i1
  call void @llvm.assume(i1 %39)
  %40 = getelementptr inbounds nuw [32 x i8], ptr @adj, i64 %37
  %41 = and i64 %38, 63
  %42 = shl nuw i64 1, %41
  %43 = lshr i64 %38, 6
  %44 = and i64 %43, 67108863
  %45 = getelementptr inbounds nuw [8 x i8], ptr %40, i64 %44
  %46 = load i64, ptr %45, align 8, !tbaa !10
  %47 = or i64 %42, %46
  store i64 %47, ptr %45, align 8, !tbaa !10
  br label %48

48:                                               ; preds = %34, %36
  %49 = zext nneg i32 %27 to i64
  %50 = zext nneg i32 %25 to i64
  %51 = zext nneg i32 %24 to i64
  br label %78

52:                                               ; preds = %52, %32
  %53 = phi i64 [ 0, %32 ], [ %75, %52 ]
  %54 = phi i64 [ 1, %32 ], [ %74, %52 ]
  %55 = phi i64 [ 0, %32 ], [ %76, %52 ]
  %56 = getelementptr inbounds nuw [32 x i8], ptr @adj, i64 %53
  %57 = and i64 %54, 63
  %58 = shl nuw i64 1, %57
  %59 = lshr i64 %54, 6
  %60 = and i64 %59, 67108863
  %61 = getelementptr inbounds nuw [8 x i8], ptr %56, i64 %60
  %62 = load i64, ptr %61, align 8, !tbaa !10
  %63 = or i64 %58, %62
  store i64 %63, ptr %61, align 8, !tbaa !10
  %64 = add nuw nsw i64 %54, 1
  %65 = getelementptr inbounds nuw [32 x i8], ptr @adj, i64 %53
  %66 = getelementptr inbounds nuw i8, ptr %65, i64 32
  %67 = and i64 %64, 63
  %68 = shl nuw i64 1, %67
  %69 = lshr i64 %64, 6
  %70 = and i64 %69, 67108863
  %71 = getelementptr inbounds nuw [8 x i8], ptr %66, i64 %70
  %72 = load i64, ptr %71, align 8, !tbaa !10
  %73 = or i64 %68, %72
  store i64 %73, ptr %71, align 8, !tbaa !10
  %74 = add nuw nsw i64 %54, 2
  %75 = add nuw nsw i64 %53, 2
  %76 = add nuw i64 %55, 2
  %77 = icmp eq i64 %76, %33
  br i1 %77, label %34, label %52, !llvm.loop !12

78:                                               ; preds = %98, %48
  %79 = phi i64 [ 0, %48 ], [ %99, %98 ]
  %80 = add nuw nsw i64 %79, 3
  %81 = icmp samesign ult i64 %80, %51
  br i1 %81, label %82, label %98

82:                                               ; preds = %78
  %83 = icmp samesign uge i64 %79, %50
  %84 = icmp samesign ult i64 %80, %50
  %85 = or i1 %83, %84
  br i1 %85, label %86, label %98

86:                                               ; preds = %82
  %87 = icmp samesign uge i64 %79, %49
  %88 = icmp samesign ult i64 %80, %49
  %89 = or i1 %87, %88
  br i1 %89, label %90, label %98

90:                                               ; preds = %86
  %91 = getelementptr inbounds nuw [32 x i8], ptr @adj, i64 %79
  %92 = and i64 %80, 63
  %93 = shl nuw i64 1, %92
  %94 = lshr i64 %80, 6
  %95 = getelementptr inbounds nuw [8 x i8], ptr %91, i64 %94
  %96 = load i64, ptr %95, align 8, !tbaa !10
  %97 = or i64 %96, %93
  store i64 %97, ptr %95, align 8, !tbaa !10
  br label %98

98:                                               ; preds = %90, %86, %82, %78
  %99 = add nuw nsw i64 %79, 5
  %100 = icmp samesign ult i64 %99, %51
  br i1 %100, label %78, label %101, !llvm.loop !14

101:                                              ; preds = %98, %121
  %102 = phi i64 [ %122, %121 ], [ 0, %98 ]
  %103 = add nuw nsw i64 %102, 5
  %104 = icmp samesign ult i64 %103, %51
  br i1 %104, label %105, label %121

105:                                              ; preds = %101
  %106 = icmp samesign uge i64 %102, %50
  %107 = icmp samesign ult i64 %103, %50
  %108 = or i1 %106, %107
  br i1 %108, label %109, label %121

109:                                              ; preds = %105
  %110 = icmp samesign uge i64 %102, %49
  %111 = icmp samesign ult i64 %103, %49
  %112 = or i1 %110, %111
  br i1 %112, label %113, label %121

113:                                              ; preds = %109
  %114 = getelementptr inbounds nuw [32 x i8], ptr @adj, i64 %102
  %115 = and i64 %103, 63
  %116 = shl nuw i64 1, %115
  %117 = lshr i64 %103, 6
  %118 = getelementptr inbounds nuw [8 x i8], ptr %114, i64 %117
  %119 = load i64, ptr %118, align 8, !tbaa !10
  %120 = or i64 %119, %116
  store i64 %120, ptr %118, align 8, !tbaa !10
  br label %121

121:                                              ; preds = %113, %109, %105, %101
  %122 = add nuw nsw i64 %102, 7
  %123 = icmp samesign ult i64 %122, %51
  br i1 %123, label %101, label %124, !llvm.loop !15

124:                                              ; preds = %121
  call void @llvm.lifetime.start.p0(ptr nonnull %8) #10
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(32) %8, i8 0, i64 32, i1 false), !tbaa !10
  %125 = and i32 %25, 63
  %126 = zext nneg i32 %125 to i64
  %127 = shl nuw i64 1, %126
  %128 = ashr i32 %25, 6
  %129 = sext i32 %128 to i64
  %130 = getelementptr inbounds [8 x i8], ptr %8, i64 %129
  %131 = load i64, ptr %130, align 8, !tbaa !10
  %132 = or i64 %131, %127
  store i64 %132, ptr %130, align 8, !tbaa !10
  %133 = and i32 %27, 63
  %134 = zext nneg i32 %133 to i64
  %135 = shl nuw i64 1, %134
  %136 = ashr i32 %27, 6
  %137 = sext i32 %136 to i64
  %138 = getelementptr inbounds [8 x i8], ptr %8, i64 %137
  %139 = load i64, ptr %138, align 8, !tbaa !10
  %140 = or i64 %139, %135
  store i64 %140, ptr %138, align 8, !tbaa !10
  %141 = sitofp i32 %28 to double
  br label %142

142:                                              ; preds = %142, %124
  %143 = phi i64 [ 0, %124 ], [ %196, %142 ]
  %144 = phi i64 [ 88172645463325252, %124 ], [ %186, %142 ]
  %145 = shl i64 %144, 13
  %146 = xor i64 %145, %144
  %147 = lshr i64 %146, 7
  %148 = xor i64 %147, %146
  %149 = shl i64 %148, 17
  %150 = xor i64 %149, %148
  %151 = lshr i64 %150, 11
  %152 = uitofp nneg i64 %151 to double
  %153 = fmul nnan double %152, f0x3CA0000000000000
  %154 = fmul double %153, %141
  %155 = fptosi double %154 to i32
  %156 = add nsw i32 %155, 1
  %157 = shl i64 %150, 13
  %158 = xor i64 %157, %150
  %159 = lshr i64 %158, 7
  %160 = xor i64 %159, %158
  %161 = shl i64 %160, 17
  %162 = xor i64 %161, %160
  %163 = lshr i64 %162, 11
  %164 = uitofp nneg i64 %163 to double
  %165 = fmul nnan double %164, f0x3CA0000000000000
  %166 = xor i32 %155, -1
  %167 = add i32 %24, %166
  %168 = sitofp i32 %167 to double
  %169 = fmul double %165, %168
  %170 = fptosi double %169 to i32
  %171 = add nsw i32 %156, %170
  call void @llvm.lifetime.start.p0(ptr nonnull %7) #10
  call fastcc void @reach(ptr noundef nonnull readonly %8, i32 noundef %155, ptr noundef %7)
  %172 = ashr i32 %171, 6
  %173 = sext i32 %172 to i64
  %174 = getelementptr inbounds [8 x i8], ptr %7, i64 %173
  %175 = load i64, ptr %174, align 8, !tbaa !10
  %176 = and i32 %171, 63
  %177 = zext nneg i32 %176 to i64
  %178 = lshr i64 %175, %177
  %179 = trunc i64 %178 to i32
  %180 = and i32 %179, 1
  %181 = shl i64 %162, 13
  %182 = xor i64 %181, %162
  %183 = lshr i64 %182, 7
  %184 = xor i64 %183, %182
  %185 = shl i64 %184, 17
  %186 = xor i64 %185, %184
  %187 = lshr i64 %186, 11
  %188 = uitofp nneg i64 %187 to double
  %189 = fmul nnan double %188, f0x3CA0000000000000
  %190 = fcmp olt double %189, 5.000000e-02
  %191 = zext i1 %190 to i32
  %192 = xor i32 %180, %191
  %193 = getelementptr inbounds nuw [12 x i8], ptr @obs, i64 %143
  store i32 %155, ptr %193, align 4, !tbaa !16
  %194 = getelementptr inbounds nuw i8, ptr %193, i64 4
  store i32 %171, ptr %194, align 4, !tbaa !18
  %195 = getelementptr inbounds nuw i8, ptr %193, i64 8
  store i32 %192, ptr %195, align 4, !tbaa !19
  call void @llvm.lifetime.end.p0(ptr nonnull %7) #10
  %196 = add nuw nsw i64 %143, 1
  %197 = icmp eq i64 %196, 60
  br i1 %197, label %198, label %142, !llvm.loop !20

198:                                              ; preds = %142, %198
  %199 = phi i64 [ %240, %198 ], [ 0, %142 ]
  %200 = phi <4 x i32> [ %238, %198 ], [ zeroinitializer, %142 ]
  %201 = phi <4 x i32> [ %239, %198 ], [ zeroinitializer, %142 ]
  %202 = getelementptr inbounds nuw [12 x i8], ptr @obs, i64 %199
  %203 = getelementptr inbounds nuw [12 x i8], ptr @obs, i64 %199
  %204 = getelementptr inbounds nuw [12 x i8], ptr @obs, i64 %199
  %205 = getelementptr inbounds nuw [12 x i8], ptr @obs, i64 %199
  %206 = getelementptr inbounds nuw [12 x i8], ptr @obs, i64 %199
  %207 = getelementptr inbounds nuw [12 x i8], ptr @obs, i64 %199
  %208 = getelementptr inbounds nuw [12 x i8], ptr @obs, i64 %199
  %209 = getelementptr inbounds nuw [12 x i8], ptr @obs, i64 %199
  %210 = getelementptr inbounds nuw i8, ptr %202, i64 8
  %211 = getelementptr inbounds nuw i8, ptr %203, i64 20
  %212 = getelementptr inbounds nuw i8, ptr %204, i64 32
  %213 = getelementptr inbounds nuw i8, ptr %205, i64 44
  %214 = getelementptr inbounds nuw i8, ptr %206, i64 56
  %215 = getelementptr inbounds nuw i8, ptr %207, i64 68
  %216 = getelementptr inbounds nuw i8, ptr %208, i64 80
  %217 = getelementptr inbounds nuw i8, ptr %209, i64 92
  %218 = load i32, ptr %210, align 8, !tbaa !19
  %219 = load i32, ptr %211, align 4, !tbaa !19
  %220 = load i32, ptr %212, align 16, !tbaa !19
  %221 = load i32, ptr %213, align 4, !tbaa !19
  %222 = insertelement <4 x i32> poison, i32 %218, i64 0
  %223 = insertelement <4 x i32> %222, i32 %219, i64 1
  %224 = insertelement <4 x i32> %223, i32 %220, i64 2
  %225 = insertelement <4 x i32> %224, i32 %221, i64 3
  %226 = load i32, ptr %214, align 8, !tbaa !19
  %227 = load i32, ptr %215, align 4, !tbaa !19
  %228 = load i32, ptr %216, align 16, !tbaa !19
  %229 = load i32, ptr %217, align 4, !tbaa !19
  %230 = insertelement <4 x i32> poison, i32 %226, i64 0
  %231 = insertelement <4 x i32> %230, i32 %227, i64 1
  %232 = insertelement <4 x i32> %231, i32 %228, i64 2
  %233 = insertelement <4 x i32> %232, i32 %229, i64 3
  %234 = icmp eq <4 x i32> %225, zeroinitializer
  %235 = icmp eq <4 x i32> %233, zeroinitializer
  %236 = zext <4 x i1> %234 to <4 x i32>
  %237 = zext <4 x i1> %235 to <4 x i32>
  %238 = add <4 x i32> %200, %236
  %239 = add <4 x i32> %201, %237
  %240 = add nuw i64 %199, 8
  %241 = icmp eq i64 %240, 56
  br i1 %241, label %244, label %198, !llvm.loop !21

242:                                              ; preds = %244
  %243 = add nsw i32 %264, -2
  br label %283

244:                                              ; preds = %198
  %245 = add <4 x i32> %239, %238
  %246 = call i32 @llvm.vector.reduce.add.v4i32(<4 x i32> %245)
  %247 = load i32, ptr getelementptr inbounds nuw (i8, ptr @obs, i64 680), align 8, !tbaa !19
  %248 = icmp eq i32 %247, 0
  %249 = zext i1 %248 to i32
  %250 = add nuw nsw i32 %246, %249
  %251 = load i32, ptr getelementptr inbounds nuw (i8, ptr @obs, i64 692), align 4, !tbaa !19
  %252 = icmp eq i32 %251, 0
  %253 = zext i1 %252 to i32
  %254 = add nuw nsw i32 %250, %253
  %255 = load i32, ptr getelementptr inbounds nuw (i8, ptr @obs, i64 704), align 16, !tbaa !19
  %256 = icmp eq i32 %255, 0
  %257 = zext i1 %256 to i32
  %258 = add nuw nsw i32 %254, %257
  %259 = load i32, ptr getelementptr inbounds nuw (i8, ptr @obs, i64 716), align 4, !tbaa !19
  %260 = icmp eq i32 %259, 0
  %261 = zext i1 %260 to i32
  %262 = add nuw nsw i32 %258, %261
  call void @llvm.lifetime.start.p0(ptr nonnull %9) #10
  %263 = call i32 @clock_gettime(i32 noundef 1, ptr noundef nonnull %9) #10
  %264 = load i32, ptr @n, align 4, !tbaa !9
  %265 = icmp sgt i32 %264, 0
  br i1 %265, label %242, label %273

266:                                              ; preds = %315
  %267 = add i64 %286, 1
  %268 = add i64 %267, %287
  br label %269

269:                                              ; preds = %266, %283
  %270 = phi i64 [ %286, %283 ], [ %268, %266 ]
  %271 = add i32 %284, -1
  %272 = icmp eq i32 %288, %264
  br i1 %272, label %273, label %283, !llvm.loop !24

273:                                              ; preds = %269, %244
  %274 = phi i64 [ 0, %244 ], [ %270, %269 ]
  call void @llvm.lifetime.start.p0(ptr nonnull %6) #10
  %275 = call i32 @clock_gettime(i32 noundef 1, ptr noundef nonnull %6) #10
  %276 = load i64, ptr %6, align 8, !tbaa !25
  %277 = load i64, ptr %9, align 8, !tbaa !25
  %278 = load i64, ptr %14, align 8, !tbaa !27
  %279 = load i64, ptr %15, align 8, !tbaa !27
  call void @llvm.lifetime.end.p0(ptr nonnull %6) #10
  %280 = call i32 @clock_gettime(i32 noundef 1, ptr noundef nonnull %9) #10
  call void @llvm.lifetime.start.p0(ptr nonnull %10) #10
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(32) %10, i8 0, i64 32, i1 false), !tbaa !10
  %281 = load i32, ptr @n, align 4
  %282 = icmp sgt i32 %281, 0
  br label %334

283:                                              ; preds = %242, %269
  %284 = phi i32 [ %243, %242 ], [ %271, %269 ]
  %285 = phi i32 [ 0, %242 ], [ %288, %269 ]
  %286 = phi i64 [ 0, %242 ], [ %270, %269 ]
  %287 = zext i32 %284 to i64
  %288 = add nuw nsw i32 %285, 1
  %289 = icmp slt i32 %288, %264
  br i1 %289, label %290, label %269

290:                                              ; preds = %283
  %291 = and i32 %285, 63
  %292 = zext nneg i32 %291 to i64
  %293 = shl nuw i64 1, %292
  %294 = lshr i32 %285, 6
  %295 = zext nneg i32 %294 to i64
  %296 = getelementptr inbounds nuw [8 x i8], ptr %4, i64 %295
  br label %297

297:                                              ; preds = %290, %315
  %298 = phi i32 [ %288, %290 ], [ %316, %315 ]
  call void @llvm.lifetime.start.p0(ptr nonnull %4) #10
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(32) %4, i8 0, i64 32, i1 false), !tbaa !10
  %299 = load i64, ptr %296, align 8, !tbaa !10
  %300 = or i64 %299, %293
  store i64 %300, ptr %296, align 8, !tbaa !10
  %301 = and i32 %298, 63
  %302 = zext nneg i32 %301 to i64
  %303 = shl nuw i64 1, %302
  %304 = lshr i32 %298, 6
  %305 = zext nneg i32 %304 to i64
  %306 = getelementptr inbounds nuw [8 x i8], ptr %4, i64 %305
  %307 = load i64, ptr %306, align 8, !tbaa !10
  %308 = or i64 %307, %303
  store i64 %308, ptr %306, align 8, !tbaa !10
  br label %309

309:                                              ; preds = %309, %297
  %310 = phi i64 [ 0, %297 ], [ %313, %309 ]
  call void @llvm.lifetime.start.p0(ptr nonnull %5) #10
  %311 = getelementptr inbounds nuw [12 x i8], ptr @obs, i64 %310
  %312 = load i32, ptr %311, align 4, !tbaa !16
  call fastcc void @reach(ptr noundef %4, i32 noundef %312, ptr noundef %5)
  call void @llvm.lifetime.end.p0(ptr nonnull %5) #10
  %313 = add nuw nsw i64 %310, 1
  %314 = icmp eq i64 %313, 60
  br i1 %314, label %315, label %309, !llvm.loop !28

315:                                              ; preds = %309
  call void @llvm.lifetime.end.p0(ptr nonnull %4) #10
  %316 = add nuw i32 %298, 1
  %317 = icmp eq i32 %316, %264
  br i1 %317, label %266, label %297, !llvm.loop !29

318:                                              ; preds = %392
  %319 = sub nsw i64 %276, %277
  %320 = sitofp i64 %319 to double
  %321 = sub nsw i64 %278, %279
  %322 = sitofp i64 %321 to double
  %323 = fdiv double %322, 1.000000e+06
  %324 = call double @llvm.fmuladd.f64(double %320, double 1.000000e+03, double %323)
  br i1 %282, label %325, label %399

325:                                              ; preds = %318
  %326 = icmp sgt i32 %393, 0
  %327 = add nsw i32 %393, -1
  %328 = zext i32 %393 to i64
  %329 = and i64 %328, 1
  %330 = icmp eq i32 %393, 1
  %331 = and i64 %328, 2147483646
  %332 = icmp eq i64 %329, 0
  %333 = trunc i32 %393 to i1
  br label %423

334:                                              ; preds = %273, %392
  %335 = phi i64 [ 0, %273 ], [ %394, %392 ]
  %336 = phi i32 [ 0, %273 ], [ %393, %392 ]
  %337 = getelementptr inbounds nuw [12 x i8], ptr @obs, i64 %335
  %338 = getelementptr inbounds nuw i8, ptr %337, i64 8
  %339 = load i32, ptr %338, align 4, !tbaa !19
  %340 = icmp eq i32 %339, 0
  br i1 %340, label %341, label %392

341:                                              ; preds = %334
  call void @llvm.lifetime.start.p0(ptr nonnull %11) #10
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(32) %11, i8 0, i64 32, i1 false), !tbaa !10
  %342 = load i32, ptr %337, align 4, !tbaa !16
  call fastcc void @reach(ptr noundef %10, i32 noundef %342, ptr noundef %11)
  call void @llvm.lifetime.start.p0(ptr nonnull %12) #10
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(32) %12, i8 0, i64 32, i1 false), !tbaa !10
  br i1 %282, label %343, label %348

343:                                              ; preds = %341
  %344 = getelementptr inbounds nuw i8, ptr %337, i64 4
  br label %361

345:                                              ; preds = %382
  %346 = load <2 x i64>, ptr %12, align 16, !tbaa !10
  %347 = load <2 x i64>, ptr %17, align 16, !tbaa !10
  br label %348

348:                                              ; preds = %345, %341
  %349 = phi <2 x i64> [ %346, %345 ], [ zeroinitializer, %341 ]
  %350 = phi <2 x i64> [ %347, %345 ], [ zeroinitializer, %341 ]
  %351 = load <2 x i64>, ptr %11, align 16, !tbaa !10
  %352 = and <2 x i64> %349, %351
  %353 = load <2 x i64>, ptr %18, align 16, !tbaa !10
  %354 = and <2 x i64> %350, %353
  %355 = or <2 x i64> %352, %354
  %356 = shufflevector <2 x i64> %355, <2 x i64> poison, <2 x i32> <i32 1, i32 poison>
  %357 = or <2 x i64> %356, %352
  %358 = or <2 x i64> %357, %354
  %359 = extractelement <2 x i64> %358, i64 0
  %360 = icmp eq i64 %359, 0
  br i1 %360, label %390, label %385

361:                                              ; preds = %343, %382
  %362 = phi i32 [ 0, %343 ], [ %383, %382 ]
  call void @llvm.lifetime.start.p0(ptr nonnull %13) #10
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(32) %13, i8 0, i64 32, i1 false), !tbaa !10
  call fastcc void @reach(ptr noundef %10, i32 noundef %362, ptr noundef %13)
  %363 = load i32, ptr %344, align 4, !tbaa !18
  %364 = ashr i32 %363, 6
  %365 = sext i32 %364 to i64
  %366 = getelementptr inbounds [8 x i8], ptr %13, i64 %365
  %367 = load i64, ptr %366, align 8, !tbaa !10
  %368 = and i32 %363, 63
  %369 = zext nneg i32 %368 to i64
  %370 = shl nuw i64 1, %369
  %371 = and i64 %370, %367
  %372 = icmp eq i64 %371, 0
  br i1 %372, label %382, label %373

373:                                              ; preds = %361
  %374 = and i32 %362, 63
  %375 = zext nneg i32 %374 to i64
  %376 = shl nuw i64 1, %375
  %377 = lshr i32 %362, 6
  %378 = zext nneg i32 %377 to i64
  %379 = getelementptr inbounds nuw [8 x i8], ptr %12, i64 %378
  %380 = load i64, ptr %379, align 8, !tbaa !10
  %381 = or i64 %380, %376
  store i64 %381, ptr %379, align 8, !tbaa !10
  br label %382

382:                                              ; preds = %373, %361
  call void @llvm.lifetime.end.p0(ptr nonnull %13) #10
  %383 = add nuw nsw i32 %362, 1
  %384 = icmp eq i32 %383, %281
  br i1 %384, label %345, label %361, !llvm.loop !30

385:                                              ; preds = %348
  %386 = add nsw i32 %336, 1
  %387 = sext i32 %336 to i64
  %388 = getelementptr inbounds [32 x i8], ptr @main.pn, i64 %387
  store <2 x i64> %352, ptr %388, align 16
  %389 = getelementptr inbounds nuw i8, ptr %388, i64 16
  store <2 x i64> %354, ptr %389, align 16
  br label %390

390:                                              ; preds = %385, %348
  %391 = phi i32 [ %386, %385 ], [ %336, %348 ]
  call void @llvm.lifetime.end.p0(ptr nonnull %12) #10
  call void @llvm.lifetime.end.p0(ptr nonnull %11) #10
  br label %392

392:                                              ; preds = %334, %390
  %393 = phi i32 [ %336, %334 ], [ %391, %390 ]
  %394 = add nuw nsw i64 %335, 1
  %395 = icmp eq i64 %394, 60
  br i1 %395, label %318, label %334, !llvm.loop !31

396:                                              ; preds = %518, %423
  %397 = phi i64 [ %425, %423 ], [ %519, %518 ]
  %398 = icmp eq i32 %426, %281
  br i1 %398, label %399, label %423, !llvm.loop !32

399:                                              ; preds = %396, %318
  %400 = phi i64 [ 0, %318 ], [ %397, %396 ]
  call void @llvm.lifetime.start.p0(ptr nonnull %3) #10
  %401 = call i32 @clock_gettime(i32 noundef 1, ptr noundef nonnull %3) #10
  %402 = load i64, ptr %3, align 8, !tbaa !25
  %403 = load i64, ptr %9, align 8, !tbaa !25
  %404 = sub nsw i64 %402, %403
  %405 = sitofp i64 %404 to double
  %406 = load i64, ptr %16, align 8, !tbaa !27
  %407 = load i64, ptr %15, align 8, !tbaa !27
  %408 = sub nsw i64 %406, %407
  %409 = sitofp i64 %408 to double
  %410 = fdiv double %409, 1.000000e+06
  %411 = call double @llvm.fmuladd.f64(double %405, double 1.000000e+03, double %410)
  call void @llvm.lifetime.end.p0(ptr nonnull %3) #10
  %412 = fdiv double %324, %411
  %413 = load i32, ptr @n, align 4, !tbaa !9
  %414 = sitofp i32 %413 to double
  %415 = fadd double %414, -1.200000e+02
  %416 = fcmp ogt double %412, 1.200000e+00
  %417 = fcmp ogt double %415, 0.000000e+00
  %418 = and i1 %417, %416
  %419 = zext i1 %418 to i32
  %420 = call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str, i32 noundef %413, double noundef %324, double noundef %411, double noundef %412, i64 noundef %274, i64 noundef %400, i32 noundef %393, i32 noundef %262, double noundef %415, i32 noundef %419)
  call void @llvm.lifetime.end.p0(ptr nonnull %10) #10
  call void @llvm.lifetime.end.p0(ptr nonnull %9) #10
  call void @llvm.lifetime.end.p0(ptr nonnull %8) #10
  %421 = add nuw nsw i64 %22, 1
  %422 = icmp eq i64 %421, 4
  br i1 %422, label %19, label %21, !llvm.loop !33

423:                                              ; preds = %325, %396
  %424 = phi i32 [ 0, %325 ], [ %426, %396 ]
  %425 = phi i64 [ 0, %325 ], [ %397, %396 ]
  %426 = add nuw nsw i32 %424, 1
  %427 = icmp slt i32 %426, %281
  br i1 %427, label %428, label %396

428:                                              ; preds = %423
  %429 = lshr i32 %424, 6
  %430 = zext nneg i32 %429 to i64
  %431 = and i32 %424, 63
  %432 = zext nneg i32 %431 to i64
  %433 = shl nuw i64 1, %432
  %434 = getelementptr inbounds nuw [8 x i8], ptr %1, i64 %430
  br label %435

435:                                              ; preds = %428, %518
  %436 = phi i32 [ %426, %428 ], [ %520, %518 ]
  %437 = phi i64 [ %425, %428 ], [ %519, %518 ]
  br i1 %326, label %438, label %460

438:                                              ; preds = %435
  %439 = lshr i32 %436, 6
  %440 = zext nneg i32 %439 to i64
  %441 = and i32 %436, 63
  %442 = zext nneg i32 %441 to i64
  %443 = shl nuw i64 1, %442
  br i1 %330, label %445, label %463

444:                                              ; preds = %494
  br i1 %332, label %460, label %445

445:                                              ; preds = %444, %438
  %446 = phi i64 [ 0, %438 ], [ %496, %444 ]
  %447 = phi i32 [ 0, %438 ], [ %495, %444 ]
  call void @llvm.assume(i1 %333)
  %448 = getelementptr inbounds nuw [32 x i8], ptr @main.pn, i64 %446
  %449 = getelementptr inbounds nuw [8 x i8], ptr %448, i64 %430
  %450 = load i64, ptr %449, align 8, !tbaa !10
  %451 = and i64 %450, %433
  %452 = icmp eq i64 %451, 0
  br i1 %452, label %453, label %458

453:                                              ; preds = %445
  %454 = getelementptr inbounds nuw [8 x i8], ptr %448, i64 %440
  %455 = load i64, ptr %454, align 8, !tbaa !10
  %456 = and i64 %455, %443
  %457 = icmp eq i64 %456, 0
  br i1 %457, label %460, label %458

458:                                              ; preds = %453, %445
  %459 = add nsw i32 %447, 1
  br label %460

460:                                              ; preds = %444, %458, %453, %435
  %461 = phi i32 [ 0, %435 ], [ %495, %444 ], [ %459, %458 ], [ %447, %453 ]
  %462 = icmp slt i32 %461, %327
  br i1 %462, label %518, label %499

463:                                              ; preds = %438, %494
  %464 = phi i64 [ %496, %494 ], [ 0, %438 ]
  %465 = phi i32 [ %495, %494 ], [ 0, %438 ]
  %466 = phi i64 [ %497, %494 ], [ 0, %438 ]
  %467 = getelementptr inbounds nuw [32 x i8], ptr @main.pn, i64 %464
  %468 = getelementptr inbounds nuw [8 x i8], ptr %467, i64 %430
  %469 = load i64, ptr %468, align 8, !tbaa !10
  %470 = and i64 %469, %433
  %471 = icmp eq i64 %470, 0
  br i1 %471, label %472, label %477

472:                                              ; preds = %463
  %473 = getelementptr inbounds nuw [8 x i8], ptr %467, i64 %440
  %474 = load i64, ptr %473, align 8, !tbaa !10
  %475 = and i64 %474, %443
  %476 = icmp eq i64 %475, 0
  br i1 %476, label %479, label %477

477:                                              ; preds = %472, %463
  %478 = add nsw i32 %465, 1
  br label %479

479:                                              ; preds = %472, %477
  %480 = phi i32 [ %478, %477 ], [ %465, %472 ]
  %481 = getelementptr inbounds nuw [32 x i8], ptr @main.pn, i64 %464
  %482 = getelementptr inbounds nuw i8, ptr %481, i64 32
  %483 = getelementptr inbounds nuw [8 x i8], ptr %482, i64 %430
  %484 = load i64, ptr %483, align 8, !tbaa !10
  %485 = and i64 %484, %433
  %486 = icmp eq i64 %485, 0
  br i1 %486, label %487, label %492

487:                                              ; preds = %479
  %488 = getelementptr inbounds nuw [8 x i8], ptr %482, i64 %440
  %489 = load i64, ptr %488, align 8, !tbaa !10
  %490 = and i64 %489, %443
  %491 = icmp eq i64 %490, 0
  br i1 %491, label %494, label %492

492:                                              ; preds = %487, %479
  %493 = add nsw i32 %480, 1
  br label %494

494:                                              ; preds = %492, %487
  %495 = phi i32 [ %493, %492 ], [ %480, %487 ]
  %496 = add nuw nsw i64 %464, 2
  %497 = add i64 %466, 2
  %498 = icmp eq i64 %497, %331
  br i1 %498, label %444, label %463, !llvm.loop !34

499:                                              ; preds = %460
  call void @llvm.lifetime.start.p0(ptr nonnull %1) #10
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(32) %1, i8 0, i64 32, i1 false), !tbaa !10
  %500 = load i64, ptr %434, align 8, !tbaa !10
  %501 = or i64 %500, %433
  store i64 %501, ptr %434, align 8, !tbaa !10
  %502 = and i32 %436, 63
  %503 = zext nneg i32 %502 to i64
  %504 = shl nuw i64 1, %503
  %505 = lshr i32 %436, 6
  %506 = zext nneg i32 %505 to i64
  %507 = getelementptr inbounds nuw [8 x i8], ptr %1, i64 %506
  %508 = load i64, ptr %507, align 8, !tbaa !10
  %509 = or i64 %508, %504
  store i64 %509, ptr %507, align 8, !tbaa !10
  br label %510

510:                                              ; preds = %510, %499
  %511 = phi i64 [ 0, %499 ], [ %514, %510 ]
  call void @llvm.lifetime.start.p0(ptr nonnull %2) #10
  %512 = getelementptr inbounds nuw [12 x i8], ptr @obs, i64 %511
  %513 = load i32, ptr %512, align 4, !tbaa !16
  call fastcc void @reach(ptr noundef %1, i32 noundef %513, ptr noundef %2)
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #10
  %514 = add nuw nsw i64 %511, 1
  %515 = icmp eq i64 %514, 60
  br i1 %515, label %516, label %510, !llvm.loop !28

516:                                              ; preds = %510
  %517 = add nsw i64 %437, 1
  call void @llvm.lifetime.end.p0(ptr nonnull %1) #10
  br label %518

518:                                              ; preds = %460, %516
  %519 = phi i64 [ %517, %516 ], [ %437, %460 ]
  %520 = add nuw i32 %436, 1
  %521 = icmp eq i32 %520, %281
  br i1 %521, label %396, label %435, !llvm.loop !35
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nounwind
declare i32 @clock_gettime(i32 noundef, ptr noundef) local_unnamed_addr #2

; Function Attrs: nofree norecurse nosync nounwind sspstrong memory(read, argmem: readwrite, inaccessiblemem: none, target_mem: none) uwtable
define internal fastcc void @reach(ptr nofree noundef nonnull readonly captures(none) %0, i32 noundef %1, ptr nofree noundef nonnull writeonly captures(none) %2) unnamed_addr #3 {
  %4 = alloca %struct.BS, align 8
  %5 = alloca %struct.BS, align 16
  call void @llvm.lifetime.start.p0(ptr nonnull %4) #10
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(32) %4, i8 0, i64 32, i1 false), !tbaa !10
  %6 = and i32 %1, 63
  %7 = zext nneg i32 %6 to i64
  %8 = shl nuw i64 1, %7
  %9 = ashr i32 %1, 6
  %10 = sext i32 %9 to i64
  %11 = getelementptr inbounds [8 x i8], ptr %4, i64 %10
  %12 = load i64, ptr %11, align 8, !tbaa !10
  %13 = or i64 %12, %8
  store i64 %13, ptr %11, align 8, !tbaa !10
  call void @llvm.lifetime.start.p0(ptr nonnull %5) #10
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 16 dereferenceable(32) %5, ptr noundef nonnull align 8 dereferenceable(32) %4, i64 32, i1 false), !tbaa.struct !36
  %14 = load i32, ptr @n, align 4, !tbaa !9
  %15 = load i64, ptr %4, align 8
  %16 = icmp sgt i32 %14, 0
  br i1 %16, label %17, label %78

17:                                               ; preds = %3
  %18 = getelementptr inbounds nuw i8, ptr %4, i64 8
  %19 = getelementptr inbounds nuw i8, ptr %4, i64 16
  %20 = getelementptr inbounds nuw i8, ptr %4, i64 24
  %21 = load i64, ptr %18, align 8, !tbaa !10
  %22 = load <2 x i64>, ptr %19, align 8, !tbaa !10
  %23 = zext nneg i32 %14 to i64
  %24 = getelementptr inbounds nuw i8, ptr %5, i64 16
  %25 = insertelement <2 x i64> poison, i64 %15, i64 0
  %26 = insertelement <2 x i64> %25, i64 %21, i64 1
  br label %27

27:                                               ; preds = %31, %17
  %28 = phi i32 [ 0, %17 ], [ %41, %31 ]
  %29 = phi <2 x i64> [ %26, %17 ], [ %38, %31 ]
  %30 = phi <2 x i64> [ %22, %17 ], [ %39, %31 ]
  br label %44

31:                                               ; preds = %68
  %32 = xor <2 x i64> %29, splat (i64 -1)
  %33 = xor <2 x i64> %30, splat (i64 -1)
  %34 = and <2 x i64> %69, %32
  store <2 x i64> %34, ptr %5, align 16
  %35 = and <2 x i64> %70, %33
  store <2 x i64> %35, ptr %24, align 16
  %36 = shufflevector <2 x i64> %35, <2 x i64> %34, <4 x i32> <i32 0, i32 1, i32 2, i32 3>
  %37 = tail call i64 @llvm.vector.reduce.or.v4i64(<4 x i64> %36)
  %38 = or <2 x i64> %69, %29
  %39 = or <2 x i64> %70, %30
  %40 = icmp eq i64 %37, 0
  %41 = add nuw nsw i32 %28, 1
  %42 = icmp eq i32 %41, %14
  %43 = select i1 %40, i1 true, i1 %42
  br i1 %43, label %73, label %27, !llvm.loop !38

44:                                               ; preds = %27, %68
  %45 = phi i64 [ 0, %27 ], [ %71, %68 ]
  %46 = phi <2 x i64> [ zeroinitializer, %27 ], [ %69, %68 ]
  %47 = phi <2 x i64> [ zeroinitializer, %27 ], [ %70, %68 ]
  %48 = lshr i64 %45, 6
  %49 = and i64 %48, 67108863
  %50 = getelementptr inbounds nuw [8 x i8], ptr %5, i64 %49
  %51 = load i64, ptr %50, align 8, !tbaa !10
  %52 = and i64 %45, 63
  %53 = shl nuw i64 1, %52
  %54 = and i64 %51, %53
  %55 = icmp eq i64 %54, 0
  br i1 %55, label %68, label %56

56:                                               ; preds = %44
  %57 = getelementptr inbounds nuw [8 x i8], ptr %0, i64 %49
  %58 = load i64, ptr %57, align 8, !tbaa !10
  %59 = and i64 %58, %53
  %60 = icmp eq i64 %59, 0
  br i1 %60, label %61, label %68

61:                                               ; preds = %56
  %62 = getelementptr inbounds nuw [32 x i8], ptr @adj, i64 %45
  %63 = load <2 x i64>, ptr %62, align 16, !tbaa !10
  %64 = or <2 x i64> %46, %63
  %65 = getelementptr inbounds nuw i8, ptr %62, i64 16
  %66 = load <2 x i64>, ptr %65, align 16, !tbaa !10
  %67 = or <2 x i64> %47, %66
  br label %68

68:                                               ; preds = %44, %56, %61
  %69 = phi <2 x i64> [ %46, %44 ], [ %46, %56 ], [ %64, %61 ]
  %70 = phi <2 x i64> [ %47, %44 ], [ %47, %56 ], [ %67, %61 ]
  %71 = add nuw nsw i64 %45, 1
  %72 = icmp eq i64 %71, %23
  br i1 %72, label %31, label %44, !llvm.loop !39

73:                                               ; preds = %31
  %74 = extractelement <2 x i64> %38, i64 1
  store i64 %74, ptr %18, align 8, !tbaa !10
  %75 = extractelement <2 x i64> %39, i64 0
  store i64 %75, ptr %19, align 8, !tbaa !10
  %76 = extractelement <2 x i64> %39, i64 1
  store i64 %76, ptr %20, align 8, !tbaa !10
  %77 = extractelement <2 x i64> %38, i64 0
  br label %78

78:                                               ; preds = %73, %3
  %79 = phi i64 [ %15, %3 ], [ %77, %73 ]
  store i64 %79, ptr %4, align 8
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 8 dereferenceable(32) %2, ptr noundef nonnull align 8 dereferenceable(32) %4, i64 32, i1 false), !tbaa.struct !36
  call void @llvm.lifetime.end.p0(ptr nonnull %5) #10
  call void @llvm.lifetime.end.p0(ptr nonnull %4) #10
  ret void
}

; Function Attrs: nofree nounwind
declare noundef i32 @printf(ptr noundef readonly captures(none), ...) local_unnamed_addr #4

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #5

; Function Attrs: nofree nounwind
declare noundef i32 @puts(ptr noundef readonly captures(none)) local_unnamed_addr #6

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #7

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.vector.reduce.add.v4i32(<4 x i32>) #8

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write)
declare void @llvm.assume(i1 noundef) #9

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.vector.reduce.or.v4i64(<4 x i64>) #8

attributes #0 = { nounwind sspstrong uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nofree norecurse nosync nounwind sspstrong memory(read, argmem: readwrite, inaccessiblemem: none, target_mem: none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nofree nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #6 = { nofree nounwind }
attributes #7 = { nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #8 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #9 = { nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write) }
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
!9 = !{!6, !6, i64 0}
!10 = !{!11, !11, i64 0}
!11 = !{!"long", !7, i64 0}
!12 = distinct !{!12, !13}
!13 = !{!"llvm.loop.mustprogress"}
!14 = distinct !{!14, !13}
!15 = distinct !{!15, !13}
!16 = !{!17, !6, i64 0}
!17 = !{!"", !6, i64 0, !6, i64 4, !6, i64 8}
!18 = !{!17, !6, i64 4}
!19 = !{!17, !6, i64 8}
!20 = distinct !{!20, !13}
!21 = distinct !{!21, !13, !22, !23}
!22 = !{!"llvm.loop.isvectorized", i32 1}
!23 = !{!"llvm.loop.unroll.runtime.disable"}
!24 = distinct !{!24, !13}
!25 = !{!26, !11, i64 0}
!26 = !{!"timespec", !11, i64 0, !11, i64 8}
!27 = !{!26, !11, i64 8}
!28 = distinct !{!28, !13}
!29 = distinct !{!29, !13}
!30 = distinct !{!30, !13}
!31 = distinct !{!31, !13}
!32 = distinct !{!32, !13}
!33 = distinct !{!33, !13}
!34 = distinct !{!34, !13}
!35 = distinct !{!35, !13}
!36 = !{i64 0, i64 32, !37}
!37 = !{!7, !7, i64 0}
!38 = distinct !{!38, !13}
!39 = distinct !{!39, !13}
