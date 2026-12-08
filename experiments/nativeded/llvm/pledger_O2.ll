; ModuleID = 'src/policy_ledger.c'
source_filename = "src/policy_ledger.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

%struct.timespec = type { i64, i64 }

@rs = internal unnamed_addr global i64 0, align 8
@memo = internal unnamed_addr global [4032 x i8] zeroinitializer, align 16
@expcnt = internal unnamed_addr global i32 0, align 4
@W.0 = internal unnamed_addr global i32 0, align 16
@W.1 = internal unnamed_addr global i32 0, align 4
@W.2 = internal unnamed_addr global i32 0, align 8
@W.3 = internal unnamed_addr global i32 0, align 4
@W.4 = internal unnamed_addr global i32 0, align 16
@W.5 = internal unnamed_addr global i32 0, align 4
@W.6 = internal unnamed_addr global i32 0, align 16
@adj = internal unnamed_addr global [24 x i64] zeroinitializer, align 16
@indeg = internal unnamed_addr global [24 x double] zeroinitializer, align 16
@odeg = internal unnamed_addr global [24 x double] zeroinitializer, align 16
@adj2 = internal unnamed_addr global [24 x i64] zeroinitializer, align 16
@rind = internal unnamed_addr global [24 x double] zeroinitializer, align 16
@rode = internal unnamed_addr global [24 x double] zeroinitializer, align 16
@scorecalls = internal unnamed_addr global i32 0, align 4
@.str.1 = private unnamed_addr constant [6 x i8] c"chain\00", align 1
@.str.2 = private unnamed_addr constant [5 x i8] c"tree\00", align 1
@.str.3 = private unnamed_addr constant [5 x i8] c"grid\00", align 1
@.str.4 = private unnamed_addr constant [8 x i8] c"randdag\00", align 1
@__const.run_domain.dn.rel = private unnamed_addr constant [4 x i32] [i32 trunc (i64 sub (i64 ptrtoint (ptr @.str.1 to i64), i64 ptrtoint (ptr @__const.run_domain.dn.rel to i64)) to i32), i32 trunc (i64 sub (i64 ptrtoint (ptr @.str.2 to i64), i64 ptrtoint (ptr @__const.run_domain.dn.rel to i64)) to i32), i32 trunc (i64 sub (i64 ptrtoint (ptr @.str.3 to i64), i64 ptrtoint (ptr @__const.run_domain.dn.rel to i64)) to i32), i32 trunc (i64 sub (i64 ptrtoint (ptr @.str.4 to i64), i64 ptrtoint (ptr @__const.run_domain.dn.rel to i64)) to i32)], align 4
@.str.5 = private unnamed_addr constant [161 x i8] c"PLEDGER labels=measured-median5 unit=ms tasks=%d %s exp_lifo=%d exp_pol=%d red=%.1f%% t_prep=%.3f t_lifo=%.3f t_pol=%.3f net_med=%.3f net_min=%.3f net_max=%.3f\0A\00", align 1
@str = private unnamed_addr constant [16 x i8] c"PLEDGER-SUMMARY\00", align 1

; Function Attrs: nounwind sspstrong uwtable
define dso_local noundef i32 @main() local_unnamed_addr #0 {
  %1 = alloca %struct.timespec, align 8
  %2 = alloca %struct.timespec, align 8
  %3 = alloca %struct.timespec, align 8
  %4 = alloca [5 x double], align 16
  %5 = alloca [5 x double], align 16
  %6 = alloca [5 x double], align 16
  %7 = alloca [5 x double], align 16
  %8 = alloca %struct.timespec, align 8
  %9 = load i32, ptr @W.0, align 16
  %10 = load i32, ptr @W.1, align 4
  %11 = load i32, ptr @W.2, align 8
  %12 = load i32, ptr @W.3, align 4
  %13 = load i32, ptr @W.4, align 16
  %14 = load i32, ptr @W.5, align 4
  %15 = load i32, ptr @W.6, align 16
  %16 = insertelement <4 x i32> poison, i32 %15, i64 0
  %17 = insertelement <4 x i32> %16, i32 %14, i64 1
  %18 = insertelement <4 x i32> %17, i32 %13, i64 2
  %19 = insertelement <4 x i32> %18, i32 %12, i64 3
  %20 = insertelement <2 x i32> poison, i32 %10, i64 0
  %21 = insertelement <2 x i32> %20, i32 %9, i64 1
  br label %22

22:                                               ; preds = %30, %0
  %23 = phi i32 [ %11, %0 ], [ %215, %30 ]
  %24 = phi i64 [ 0, %0 ], [ %31, %30 ]
  %25 = phi <4 x i32> [ %19, %0 ], [ %218, %30 ]
  %26 = phi <2 x i32> [ %21, %0 ], [ %222, %30 ]
  %27 = mul nuw nsw i64 %24, 7
  %28 = add nuw nsw i64 %27, 88172645463325252
  store i64 %28, ptr @rs, align 8, !tbaa !9
  tail call fastcc void @build_chain()
  tail call fastcc void @prep()
  %29 = load i64, ptr @rs, align 8, !tbaa !9
  br label %54

30:                                               ; preds = %90
  %31 = add nuw nsw i64 %24, 1
  %32 = icmp eq i64 %31, 10
  br i1 %32, label %33, label %22, !llvm.loop !11

33:                                               ; preds = %30
  %34 = getelementptr inbounds nuw i8, ptr %7, i64 8
  %35 = getelementptr inbounds nuw i8, ptr %7, i64 16
  %36 = getelementptr inbounds nuw i8, ptr %7, i64 24
  %37 = getelementptr inbounds nuw i8, ptr %7, i64 32
  %38 = getelementptr inbounds nuw i8, ptr %6, i64 8
  %39 = getelementptr inbounds nuw i8, ptr %6, i64 16
  %40 = getelementptr inbounds nuw i8, ptr %6, i64 24
  %41 = getelementptr inbounds nuw i8, ptr %6, i64 32
  %42 = getelementptr inbounds nuw i8, ptr %5, i64 8
  %43 = getelementptr inbounds nuw i8, ptr %5, i64 16
  %44 = getelementptr inbounds nuw i8, ptr %5, i64 24
  %45 = getelementptr inbounds nuw i8, ptr %5, i64 32
  %46 = getelementptr inbounds nuw i8, ptr %4, i64 8
  %47 = getelementptr inbounds nuw i8, ptr %4, i64 16
  %48 = getelementptr inbounds nuw i8, ptr %4, i64 24
  %49 = getelementptr inbounds nuw i8, ptr %4, i64 32
  %50 = getelementptr inbounds nuw i8, ptr %3, i64 8
  %51 = getelementptr inbounds nuw i8, ptr %8, i64 8
  %52 = getelementptr inbounds nuw i8, ptr %2, i64 8
  %53 = getelementptr inbounds nuw i8, ptr %1, i64 8
  br label %226

54:                                               ; preds = %90, %22
  %55 = phi i32 [ %23, %22 ], [ %215, %90 ]
  %56 = phi i32 [ %23, %22 ], [ %216, %90 ]
  %57 = phi i32 [ 0, %22 ], [ %91, %90 ]
  %58 = phi i64 [ %29, %22 ], [ %74, %90 ]
  %59 = phi <4 x i32> [ %25, %22 ], [ %219, %90 ]
  %60 = phi <4 x i32> [ %25, %22 ], [ %218, %90 ]
  %61 = phi <2 x i32> [ %26, %22 ], [ %221, %90 ]
  %62 = phi <2 x i32> [ %26, %22 ], [ %222, %90 ]
  %63 = shl i64 %58, 13
  %64 = xor i64 %63, %58
  %65 = lshr i64 %64, 7
  %66 = xor i64 %65, %64
  %67 = shl i64 %66, 17
  %68 = xor i64 %67, %66
  %69 = shl i64 %68, 13
  %70 = xor i64 %69, %68
  %71 = lshr i64 %70, 7
  %72 = xor i64 %71, %70
  %73 = shl i64 %72, 17
  %74 = xor i64 %73, %72
  store i64 %74, ptr @rs, align 8, !tbaa !9
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(4032) @memo, i8 -1, i64 4032, i1 false), !tbaa !13
  %75 = lshr i64 %68, 11
  %76 = uitofp nneg i64 %75 to double
  %77 = fmul nnan double %76, f0x3CA0000000000000
  %78 = fmul nnan double %77, 2.200000e+01
  %79 = fptosi double %78 to i32
  %80 = add nsw i32 %79, 1
  %81 = lshr i64 %74, 11
  %82 = uitofp nneg i64 %81 to double
  %83 = fmul nnan double %82, f0x3CA0000000000000
  %84 = sub i32 23, %79
  %85 = sitofp i32 %84 to double
  %86 = fmul double %83, %85
  %87 = fptosi double %86 to i32
  %88 = add nsw i32 %80, %87
  store i32 0, ptr @expcnt, align 4, !tbaa !14
  %89 = tail call fastcc i32 @dfs(i32 noundef %79, i32 noundef %88, i32 noundef 6, i32 noundef 0)
  br label %93

90:                                               ; preds = %214
  %91 = add nuw nsw i32 %57, 1
  %92 = icmp eq i32 %91, 8
  br i1 %92, label %30, label %54, !llvm.loop !15

93:                                               ; preds = %214, %54
  %94 = phi i32 [ %55, %54 ], [ %215, %214 ]
  %95 = phi i32 [ %56, %54 ], [ %216, %214 ]
  %96 = phi i32 [ %56, %54 ], [ %217, %214 ]
  %97 = phi i64 [ 0, %54 ], [ %224, %214 ]
  %98 = phi <4 x i32> [ %59, %54 ], [ %220, %214 ]
  %99 = phi <4 x i32> [ %59, %54 ], [ %219, %214 ]
  %100 = phi <4 x i32> [ %60, %54 ], [ %218, %214 ]
  %101 = phi <2 x i32> [ %61, %54 ], [ %223, %214 ]
  %102 = phi <2 x i32> [ %62, %54 ], [ %222, %214 ]
  %103 = phi <2 x i32> [ %61, %54 ], [ %221, %214 ]
  %104 = getelementptr inbounds nuw i8, ptr @memo, i64 %97
  %105 = load i8, ptr %104, align 1, !tbaa !13
  %106 = icmp eq i8 %105, -1
  br i1 %106, label %214, label %107

107:                                              ; preds = %93
  %108 = trunc i64 %97 to i16
  %109 = urem i16 %108, 7
  %110 = udiv i16 %108, 7
  %111 = udiv i16 %108, 168
  %112 = urem i16 %110, 24
  %113 = uitofp nneg i16 %109 to double
  %114 = zext nneg i16 %111 to i64
  %115 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %114
  %116 = load i64, ptr %115, align 8, !tbaa !9
  %117 = lshr i64 %116, %114
  %118 = trunc i64 %117 to i32
  %119 = and i32 %118, 1
  %120 = uitofp nneg i32 %119 to double
  %121 = zext nneg i16 %112 to i64
  %122 = lshr i64 %116, %121
  %123 = trunc i64 %122 to i32
  %124 = and i32 %123, 1
  %125 = uitofp nneg i32 %124 to double
  %126 = getelementptr inbounds nuw [8 x i8], ptr @adj2, i64 %114
  %127 = load i64, ptr %126, align 8, !tbaa !9
  %128 = lshr i64 %127, %114
  %129 = trunc i64 %128 to i32
  %130 = and i32 %129, 1
  %131 = uitofp nneg i32 %130 to double
  %132 = lshr i64 %127, %121
  %133 = trunc i64 %132 to i32
  %134 = and i32 %133, 1
  %135 = uitofp nneg i32 %134 to double
  %136 = getelementptr inbounds nuw [8 x i8], ptr @rind, i64 %114
  %137 = load double, ptr %136, align 8, !tbaa !16
  %138 = getelementptr inbounds nuw [8 x i8], ptr @rode, i64 %114
  %139 = load double, ptr %138, align 8, !tbaa !16
  %140 = shufflevector <2 x i32> %101, <2 x i32> poison, <4 x i32> <i32 0, i32 1, i32 poison, i32 poison>
  %141 = shufflevector <4 x i32> %140, <4 x i32> %98, <4 x i32> <i32 1, i32 0, i32 poison, i32 7>
  %142 = insertelement <4 x i32> %141, i32 %96, i64 2
  %143 = sitofp <4 x i32> %142 to <4 x double>
  %144 = extractelement <4 x i32> %98, i64 2
  %145 = sitofp i32 %144 to double
  %146 = fmul nnan double %145, %135
  %147 = insertelement <2 x double> poison, double %113, i64 0
  %148 = insertelement <2 x double> %147, double %146, i64 1
  %149 = fdiv <2 x double> %148, <double 6.000000e+00, double 1.000000e+03>
  %150 = shufflevector <2 x double> %149, <2 x double> poison, <4 x i32> <i32 0, i32 poison, i32 poison, i32 poison>
  %151 = insertelement <4 x double> %150, double %120, i64 1
  %152 = insertelement <4 x double> %151, double %125, i64 2
  %153 = insertelement <4 x double> %152, double %131, i64 3
  %154 = fmul <4 x double> %153, %143
  %155 = fdiv <4 x double> %154, splat (double 1.000000e+03)
  %156 = extractelement <4 x double> %155, i64 0
  %157 = fadd double %156, 0.000000e+00
  %158 = extractelement <4 x double> %155, i64 1
  %159 = fadd double %157, %158
  %160 = extractelement <4 x double> %155, i64 2
  %161 = fadd double %160, %159
  %162 = extractelement <4 x double> %155, i64 3
  %163 = fadd double %161, %162
  %164 = extractelement <2 x double> %149, i64 1
  %165 = fadd double %164, %163
  %166 = shufflevector <4 x i32> %98, <4 x i32> poison, <2 x i32> <i32 0, i32 1>
  %167 = sitofp <2 x i32> %166 to <2 x double>
  %168 = insertelement <2 x double> poison, double %139, i64 0
  %169 = insertelement <2 x double> %168, double %137, i64 1
  %170 = fmul <2 x double> %169, %167
  %171 = fdiv <2 x double> %170, splat (double 1.000000e+03)
  %172 = extractelement <2 x double> %171, i64 1
  %173 = fadd double %165, %172
  %174 = extractelement <2 x double> %171, i64 0
  %175 = fadd double %173, %174
  %176 = fneg double %175
  %177 = tail call double @exp(double noundef %176) #13
  %178 = fadd double %177, 1.000000e+00
  %179 = fdiv double 1.000000e+00, %178
  %180 = icmp eq i8 %105, 1
  %181 = uitofp i1 %180 to double
  %182 = fsub double %181, %179
  %183 = insertelement <2 x double> poison, double %182, i64 0
  %184 = shufflevector <2 x double> %183, <2 x double> poison, <2 x i32> zeroinitializer
  %185 = insertelement <2 x double> poison, double %120, i64 0
  %186 = shufflevector <2 x double> %185, <2 x double> %149, <2 x i32> <i32 0, i32 2>
  %187 = fmul <2 x double> %184, %186
  %188 = fmul <2 x double> %187, splat (double 5.000000e-02)
  %189 = fmul <2 x double> %188, splat (double 1.000000e+03)
  %190 = fptosi <2 x double> %189 to <2 x i32>
  %191 = add nsw <2 x i32> %101, %190
  %192 = extractelement <2 x i32> %191, i64 1
  store i32 %192, ptr @W.0, align 16, !tbaa !14
  %193 = extractelement <2 x i32> %191, i64 0
  store i32 %193, ptr @W.1, align 4, !tbaa !14
  %194 = fmul double %182, %125
  %195 = fmul double %194, 5.000000e-02
  %196 = fmul double %195, 1.000000e+03
  %197 = fptosi double %196 to i32
  %198 = add nsw i32 %96, %197
  store i32 %198, ptr @W.2, align 8, !tbaa !14
  %199 = insertelement <4 x double> poison, double %139, i64 0
  %200 = insertelement <4 x double> %199, double %137, i64 1
  %201 = insertelement <4 x double> %200, double %135, i64 2
  %202 = insertelement <4 x double> %201, double %131, i64 3
  %203 = insertelement <4 x double> poison, double %182, i64 0
  %204 = shufflevector <4 x double> %203, <4 x double> poison, <4 x i32> zeroinitializer
  %205 = fmul <4 x double> %202, %204
  %206 = fmul <4 x double> %205, splat (double 5.000000e-02)
  %207 = fmul <4 x double> %206, splat (double 1.000000e+03)
  %208 = fptosi <4 x double> %207 to <4 x i32>
  %209 = add nsw <4 x i32> %98, %208
  %210 = extractelement <4 x i32> %209, i64 3
  store i32 %210, ptr @W.3, align 4, !tbaa !14
  %211 = extractelement <4 x i32> %209, i64 2
  store i32 %211, ptr @W.4, align 16, !tbaa !14
  %212 = extractelement <4 x i32> %209, i64 1
  store i32 %212, ptr @W.5, align 4, !tbaa !14
  %213 = extractelement <4 x i32> %209, i64 0
  store i32 %213, ptr @W.6, align 16, !tbaa !14
  br label %214

214:                                              ; preds = %107, %93
  %215 = phi i32 [ %198, %107 ], [ %94, %93 ]
  %216 = phi i32 [ %198, %107 ], [ %95, %93 ]
  %217 = phi i32 [ %198, %107 ], [ %96, %93 ]
  %218 = phi <4 x i32> [ %209, %107 ], [ %100, %93 ]
  %219 = phi <4 x i32> [ %209, %107 ], [ %99, %93 ]
  %220 = phi <4 x i32> [ %209, %107 ], [ %98, %93 ]
  %221 = phi <2 x i32> [ %191, %107 ], [ %103, %93 ]
  %222 = phi <2 x i32> [ %191, %107 ], [ %102, %93 ]
  %223 = phi <2 x i32> [ %191, %107 ], [ %101, %93 ]
  %224 = add nuw nsw i64 %97, 1
  %225 = icmp eq i64 %224, 4032
  br i1 %225, label %90, label %93, !llvm.loop !18

226:                                              ; preds = %33, %230
  %227 = phi i32 [ 40, %33 ], [ %231, %230 ]
  br label %233

228:                                              ; preds = %230
  %229 = call i32 @puts(ptr nonnull dereferenceable(1) @str)
  ret i32 0

230:                                              ; preds = %612
  %231 = mul nuw nsw i32 %227, 10
  %232 = icmp samesign ult i32 %227, 41
  br i1 %232, label %226, label %228, !llvm.loop !19

233:                                              ; preds = %226, %612
  %234 = phi i64 [ 0, %226 ], [ %628, %612 ]
  call void @llvm.lifetime.start.p0(ptr nonnull %4) #13
  call void @llvm.lifetime.start.p0(ptr nonnull %5) #13
  call void @llvm.lifetime.start.p0(ptr nonnull %6) #13
  call void @llvm.lifetime.start.p0(ptr nonnull %7) #13
  %235 = trunc nuw nsw i64 %234 to i32
  br label %240

236:                                              ; preds = %396
  %237 = load double, ptr %46, align 8, !tbaa !16
  %238 = load double, ptr %4, align 16, !tbaa !16
  %239 = fcmp ogt double %238, %237
  br i1 %239, label %449, label %450

240:                                              ; preds = %396, %233
  %241 = phi i64 [ 0, %233 ], [ %412, %396 ]
  call void @llvm.lifetime.start.p0(ptr nonnull %8) #13
  store i64 88172645463325352, ptr @rs, align 8, !tbaa !9
  switch i32 %235, label %269 [
    i32 0, label %242
    i32 1, label %243
    i32 2, label %268
  ]

242:                                              ; preds = %240
  call fastcc void @build_chain()
  br label %330

243:                                              ; preds = %240
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(192) @adj, i8 0, i64 192, i1 false)
  br label %244

244:                                              ; preds = %244, %243
  %245 = phi i64 [ 1, %243 ], [ %265, %244 ]
  %246 = phi i64 [ 88172645463325352, %243 ], [ %252, %244 ]
  %247 = shl i64 %246, 13
  %248 = xor i64 %247, %246
  %249 = lshr i64 %248, 7
  %250 = xor i64 %249, %248
  %251 = shl i64 %250, 17
  %252 = xor i64 %251, %250
  %253 = lshr i64 %252, 11
  %254 = uitofp nneg i64 %253 to double
  %255 = fmul nnan double %254, f0x3CA0000000000000
  %256 = trunc nuw nsw i64 %245 to i32
  %257 = uitofp nneg i32 %256 to double
  %258 = fmul double %255, %257
  %259 = fptosi double %258 to i32
  %260 = shl nuw nsw i64 1, %245
  %261 = sext i32 %259 to i64
  %262 = getelementptr inbounds [8 x i8], ptr @adj, i64 %261
  %263 = load i64, ptr %262, align 8, !tbaa !9
  %264 = or i64 %263, %260
  store i64 %264, ptr %262, align 8, !tbaa !9
  %265 = add nuw nsw i64 %245, 1
  %266 = icmp eq i64 %265, 24
  br i1 %266, label %267, label %244, !llvm.loop !20

267:                                              ; preds = %244
  store i64 5113355480196267268, ptr @rs, align 8, !tbaa !9
  br label %330

268:                                              ; preds = %240
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(16) getelementptr inbounds nuw (i8, ptr @adj, i64 176), i8 0, i64 16, i1 false)
  store i64 66, ptr @adj, align 16, !tbaa !9
  store i64 132, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 8), align 8, !tbaa !9
  store i64 264, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 16), align 16, !tbaa !9
  store i64 528, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 24), align 8, !tbaa !9
  store i64 1056, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 32), align 16, !tbaa !9
  store i64 2048, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 40), align 8, !tbaa !9
  store i64 4224, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 48), align 16, !tbaa !9
  store i64 8448, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 56), align 8, !tbaa !9
  store i64 16896, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 64), align 16, !tbaa !9
  store i64 33792, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 72), align 8, !tbaa !9
  store i64 67584, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 80), align 16, !tbaa !9
  store i64 131072, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 88), align 8, !tbaa !9
  store i64 270336, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 96), align 16, !tbaa !9
  store i64 540672, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 104), align 8, !tbaa !9
  store i64 1081344, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 112), align 16, !tbaa !9
  store i64 2162688, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 120), align 8, !tbaa !9
  store i64 4325376, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 128), align 16, !tbaa !9
  store i64 8388608, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 136), align 8, !tbaa !9
  store i64 524288, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 144), align 16, !tbaa !9
  store i64 1048576, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 152), align 8, !tbaa !9
  store i64 2097152, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 160), align 16, !tbaa !9
  store i64 4194304, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 168), align 8, !tbaa !9
  store i64 8388608, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 176), align 16, !tbaa !9
  br label %330

269:                                              ; preds = %240
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(192) @adj, i8 0, i64 192, i1 false)
  br label %302

270:                                              ; preds = %327
  store i64 %318, ptr @rs, align 8, !tbaa !9
  br label %271

271:                                              ; preds = %302, %270
  %272 = phi i64 [ %318, %270 ], [ %305, %302 ]
  %273 = add nuw nsw i64 %304, 1
  %274 = icmp eq i64 %306, 24
  br i1 %274, label %275, label %302, !llvm.loop !21

275:                                              ; preds = %271
  %276 = load <2 x i64>, ptr @adj, align 16, !tbaa !9
  %277 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 16), align 16, !tbaa !9
  %278 = or <2 x i64> %276, <i64 2, i64 4>
  %279 = or <2 x i64> %277, <i64 8, i64 16>
  store <2 x i64> %278, ptr @adj, align 16, !tbaa !9
  store <2 x i64> %279, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 16), align 16, !tbaa !9
  %280 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 32), align 16, !tbaa !9
  %281 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 48), align 16, !tbaa !9
  %282 = or <2 x i64> %280, <i64 32, i64 64>
  %283 = or <2 x i64> %281, <i64 128, i64 256>
  store <2 x i64> %282, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 32), align 16, !tbaa !9
  store <2 x i64> %283, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 48), align 16, !tbaa !9
  %284 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 64), align 16, !tbaa !9
  %285 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 80), align 16, !tbaa !9
  %286 = or <2 x i64> %284, <i64 512, i64 1024>
  %287 = or <2 x i64> %285, <i64 2048, i64 4096>
  store <2 x i64> %286, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 64), align 16, !tbaa !9
  store <2 x i64> %287, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 80), align 16, !tbaa !9
  %288 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 96), align 16, !tbaa !9
  %289 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 112), align 16, !tbaa !9
  %290 = or <2 x i64> %288, <i64 8192, i64 16384>
  %291 = or <2 x i64> %289, <i64 32768, i64 65536>
  store <2 x i64> %290, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 96), align 16, !tbaa !9
  store <2 x i64> %291, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 112), align 16, !tbaa !9
  %292 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 128), align 16, !tbaa !9
  %293 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 144), align 16, !tbaa !9
  %294 = or <2 x i64> %292, <i64 131072, i64 262144>
  %295 = or <2 x i64> %293, <i64 524288, i64 1048576>
  store <2 x i64> %294, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 128), align 16, !tbaa !9
  store <2 x i64> %295, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 144), align 16, !tbaa !9
  %296 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 160), align 16, !tbaa !9
  %297 = or i64 %296, 2097152
  store i64 %297, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 160), align 16, !tbaa !9
  %298 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 168), align 8, !tbaa !9
  %299 = or i64 %298, 4194304
  store i64 %299, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 168), align 8, !tbaa !9
  %300 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 176), align 16, !tbaa !9
  %301 = or i64 %300, 8388608
  store i64 %301, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 176), align 16, !tbaa !9
  br label %330

302:                                              ; preds = %271, %269
  %303 = phi i64 [ 0, %269 ], [ %306, %271 ]
  %304 = phi i64 [ 1, %269 ], [ %273, %271 ]
  %305 = phi i64 [ 88172645463325352, %269 ], [ %272, %271 ]
  %306 = add nuw nsw i64 %303, 1
  %307 = icmp samesign ult i64 %303, 23
  br i1 %307, label %308, label %271

308:                                              ; preds = %302
  %309 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %303
  br label %310

310:                                              ; preds = %327, %308
  %311 = phi i64 [ %304, %308 ], [ %328, %327 ]
  %312 = phi i64 [ %305, %308 ], [ %318, %327 ]
  %313 = shl i64 %312, 13
  %314 = xor i64 %313, %312
  %315 = lshr i64 %314, 7
  %316 = xor i64 %315, %314
  %317 = shl i64 %316, 17
  %318 = xor i64 %317, %316
  %319 = lshr i64 %318, 11
  %320 = uitofp nneg i64 %319 to double
  %321 = fmul nnan double %320, f0x3CA0000000000000
  %322 = fcmp olt double %321, 1.800000e-01
  br i1 %322, label %323, label %327

323:                                              ; preds = %310
  %324 = shl nuw nsw i64 1, %311
  %325 = load i64, ptr %309, align 8, !tbaa !9
  %326 = or i64 %325, %324
  store i64 %326, ptr %309, align 8, !tbaa !9
  br label %327

327:                                              ; preds = %323, %310
  %328 = add nuw nsw i64 %311, 1
  %329 = icmp eq i64 %328, 24
  br i1 %329, label %270, label %310, !llvm.loop !22

330:                                              ; preds = %275, %268, %267, %242
  %331 = call i32 @clock_gettime(i32 noundef 1, ptr noundef nonnull %8) #13
  call fastcc void @prep()
  call void @llvm.lifetime.start.p0(ptr nonnull %3) #13
  %332 = call i32 @clock_gettime(i32 noundef 1, ptr noundef nonnull %3) #13
  %333 = load i64, ptr %3, align 8, !tbaa !23
  %334 = load i64, ptr %8, align 8, !tbaa !23
  %335 = sub nsw i64 %333, %334
  %336 = sitofp i64 %335 to double
  %337 = load i64, ptr %50, align 8, !tbaa !25
  %338 = load i64, ptr %51, align 8, !tbaa !25
  %339 = sub nsw i64 %337, %338
  %340 = sitofp i64 %339 to double
  %341 = fdiv double %340, 1.000000e+06
  %342 = call double @llvm.fmuladd.f64(double %336, double 1.000000e+03, double %341)
  call void @llvm.lifetime.end.p0(ptr nonnull %3) #13
  %343 = getelementptr inbounds nuw [8 x i8], ptr %7, i64 %241
  store double %342, ptr %343, align 8, !tbaa !16
  %344 = call i32 @clock_gettime(i32 noundef 1, ptr noundef nonnull %8) #13
  %345 = load i64, ptr @rs, align 8, !tbaa !9
  br label %361

346:                                              ; preds = %361
  call void @llvm.lifetime.start.p0(ptr nonnull %2) #13
  %347 = call i32 @clock_gettime(i32 noundef 1, ptr noundef nonnull %2) #13
  %348 = load i64, ptr %2, align 8, !tbaa !23
  %349 = load i64, ptr %8, align 8, !tbaa !23
  %350 = sub nsw i64 %348, %349
  %351 = sitofp i64 %350 to double
  %352 = load i64, ptr %52, align 8, !tbaa !25
  %353 = load i64, ptr %51, align 8, !tbaa !25
  %354 = sub nsw i64 %352, %353
  %355 = sitofp i64 %354 to double
  %356 = fdiv double %355, 1.000000e+06
  %357 = call double @llvm.fmuladd.f64(double %351, double 1.000000e+03, double %356)
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #13
  %358 = getelementptr inbounds nuw [8 x i8], ptr %5, i64 %241
  store double %357, ptr %358, align 8, !tbaa !16
  store i32 0, ptr @scorecalls, align 4, !tbaa !14
  %359 = call i32 @clock_gettime(i32 noundef 1, ptr noundef nonnull %8) #13
  %360 = load i64, ptr @rs, align 8, !tbaa !9
  br label %414

361:                                              ; preds = %361, %330
  %362 = phi i32 [ 0, %330 ], [ %393, %361 ]
  %363 = phi i32 [ 0, %330 ], [ %394, %361 ]
  %364 = phi i64 [ %345, %330 ], [ %376, %361 ]
  %365 = shl i64 %364, 13
  %366 = xor i64 %365, %364
  %367 = lshr i64 %366, 7
  %368 = xor i64 %367, %366
  %369 = shl i64 %368, 17
  %370 = xor i64 %369, %368
  %371 = shl i64 %370, 13
  %372 = xor i64 %371, %370
  %373 = lshr i64 %372, 7
  %374 = xor i64 %373, %372
  %375 = shl i64 %374, 17
  %376 = xor i64 %375, %374
  store i64 %376, ptr @rs, align 8, !tbaa !9
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(4032) @memo, i8 -1, i64 4032, i1 false), !tbaa !13
  %377 = lshr i64 %370, 11
  %378 = uitofp nneg i64 %377 to double
  %379 = fmul nnan double %378, f0x3CA0000000000000
  %380 = fmul nnan double %379, 2.200000e+01
  %381 = fptosi double %380 to i32
  %382 = add nsw i32 %381, 1
  %383 = lshr i64 %376, 11
  %384 = uitofp nneg i64 %383 to double
  %385 = fmul nnan double %384, f0x3CA0000000000000
  %386 = sub i32 23, %381
  %387 = sitofp i32 %386 to double
  %388 = fmul double %385, %387
  %389 = fptosi double %388 to i32
  %390 = add nsw i32 %382, %389
  store i32 0, ptr @expcnt, align 4, !tbaa !14
  %391 = call fastcc i32 @dfs(i32 noundef %381, i32 noundef %390, i32 noundef 6, i32 noundef 0)
  %392 = load i32, ptr @expcnt, align 4, !tbaa !14
  %393 = add nsw i32 %392, %362
  %394 = add nuw nsw i32 %363, 1
  %395 = icmp eq i32 %394, %227
  br i1 %395, label %346, label %361, !llvm.loop !26

396:                                              ; preds = %414
  call void @llvm.lifetime.start.p0(ptr nonnull %1) #13
  %397 = call i32 @clock_gettime(i32 noundef 1, ptr noundef nonnull %1) #13
  %398 = load i64, ptr %1, align 8, !tbaa !23
  %399 = load i64, ptr %8, align 8, !tbaa !23
  %400 = sub nsw i64 %398, %399
  %401 = sitofp i64 %400 to double
  %402 = load i64, ptr %53, align 8, !tbaa !25
  %403 = load i64, ptr %51, align 8, !tbaa !25
  %404 = sub nsw i64 %402, %403
  %405 = sitofp i64 %404 to double
  %406 = fdiv double %405, 1.000000e+06
  %407 = call double @llvm.fmuladd.f64(double %401, double 1.000000e+03, double %406)
  call void @llvm.lifetime.end.p0(ptr nonnull %1) #13
  %408 = getelementptr inbounds nuw [8 x i8], ptr %6, i64 %241
  store double %407, ptr %408, align 8, !tbaa !16
  %409 = fadd double %342, %407
  %410 = fsub double %357, %409
  %411 = getelementptr inbounds nuw [8 x i8], ptr %4, i64 %241
  store double %410, ptr %411, align 8, !tbaa !16
  call void @llvm.lifetime.end.p0(ptr nonnull %8) #13
  %412 = add nuw nsw i64 %241, 1
  %413 = icmp eq i64 %412, 5
  br i1 %413, label %236, label %240, !llvm.loop !27

414:                                              ; preds = %414, %346
  %415 = phi i32 [ 0, %346 ], [ %446, %414 ]
  %416 = phi i32 [ 0, %346 ], [ %447, %414 ]
  %417 = phi i64 [ %360, %346 ], [ %429, %414 ]
  %418 = shl i64 %417, 13
  %419 = xor i64 %418, %417
  %420 = lshr i64 %419, 7
  %421 = xor i64 %420, %419
  %422 = shl i64 %421, 17
  %423 = xor i64 %422, %421
  %424 = shl i64 %423, 13
  %425 = xor i64 %424, %423
  %426 = lshr i64 %425, 7
  %427 = xor i64 %426, %425
  %428 = shl i64 %427, 17
  %429 = xor i64 %428, %427
  store i64 %429, ptr @rs, align 8, !tbaa !9
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(4032) @memo, i8 -1, i64 4032, i1 false), !tbaa !13
  %430 = lshr i64 %423, 11
  %431 = uitofp nneg i64 %430 to double
  %432 = fmul nnan double %431, f0x3CA0000000000000
  %433 = fmul nnan double %432, 2.200000e+01
  %434 = fptosi double %433 to i32
  %435 = add nsw i32 %434, 1
  %436 = lshr i64 %429, 11
  %437 = uitofp nneg i64 %436 to double
  %438 = fmul nnan double %437, f0x3CA0000000000000
  %439 = sub i32 23, %434
  %440 = sitofp i32 %439 to double
  %441 = fmul double %438, %440
  %442 = fptosi double %441 to i32
  %443 = add nsw i32 %435, %442
  store i32 0, ptr @expcnt, align 4, !tbaa !14
  %444 = call fastcc i32 @dfs(i32 noundef %434, i32 noundef %443, i32 noundef 6, i32 noundef 1)
  %445 = load i32, ptr @expcnt, align 4, !tbaa !14
  %446 = add nsw i32 %445, %415
  %447 = add nuw nsw i32 %416, 1
  %448 = icmp eq i32 %447, %227
  br i1 %448, label %396, label %414, !llvm.loop !28

449:                                              ; preds = %236
  store double %238, ptr %46, align 8, !tbaa !16
  br label %450

450:                                              ; preds = %449, %236
  %451 = phi ptr [ %4, %449 ], [ %46, %236 ]
  store double %237, ptr %451, align 8, !tbaa !16
  %452 = load double, ptr %47, align 16, !tbaa !16
  %453 = load double, ptr %46, align 8, !tbaa !16
  %454 = fcmp ogt double %453, %452
  br i1 %454, label %455, label %459

455:                                              ; preds = %450
  store double %453, ptr %47, align 16, !tbaa !16
  %456 = load double, ptr %4, align 16, !tbaa !16
  %457 = fcmp ogt double %456, %452
  br i1 %457, label %458, label %459

458:                                              ; preds = %455
  store double %456, ptr %46, align 8, !tbaa !16
  br label %459

459:                                              ; preds = %458, %455, %450
  %460 = phi ptr [ %4, %458 ], [ %47, %450 ], [ %46, %455 ]
  store double %452, ptr %460, align 8, !tbaa !16
  %461 = load double, ptr %48, align 8, !tbaa !16
  %462 = load double, ptr %47, align 16, !tbaa !16
  %463 = fcmp ogt double %462, %461
  br i1 %463, label %464, label %471

464:                                              ; preds = %459
  store double %462, ptr %48, align 8, !tbaa !16
  %465 = load double, ptr %46, align 8, !tbaa !16
  %466 = fcmp ogt double %465, %461
  br i1 %466, label %467, label %471

467:                                              ; preds = %464
  store double %465, ptr %47, align 16, !tbaa !16
  %468 = load double, ptr %4, align 16, !tbaa !16
  %469 = fcmp ogt double %468, %461
  br i1 %469, label %470, label %471

470:                                              ; preds = %467
  store double %468, ptr %46, align 8, !tbaa !16
  br label %471

471:                                              ; preds = %470, %467, %464, %459
  %472 = phi ptr [ %4, %470 ], [ %48, %459 ], [ %47, %464 ], [ %46, %467 ]
  store double %461, ptr %472, align 8, !tbaa !16
  %473 = load double, ptr %49, align 16, !tbaa !16
  %474 = load double, ptr %48, align 8, !tbaa !16
  %475 = fcmp ogt double %474, %473
  br i1 %475, label %476, label %486

476:                                              ; preds = %471
  store double %474, ptr %49, align 16, !tbaa !16
  %477 = load double, ptr %47, align 16, !tbaa !16
  %478 = fcmp ogt double %477, %473
  br i1 %478, label %479, label %486

479:                                              ; preds = %476
  %480 = load double, ptr %46, align 8, !tbaa !16
  %481 = fcmp ogt double %480, %473
  br i1 %481, label %482, label %486

482:                                              ; preds = %479
  store double %480, ptr %47, align 16, !tbaa !16
  %483 = load double, ptr %4, align 16, !tbaa !16
  %484 = fcmp ogt double %483, %473
  br i1 %484, label %485, label %486

485:                                              ; preds = %482
  br label %486

486:                                              ; preds = %485, %482, %479, %476, %471
  %487 = phi ptr [ %4, %485 ], [ %49, %471 ], [ %48, %476 ], [ %46, %482 ], [ %47, %479 ]
  store double %473, ptr %487, align 8, !tbaa !16
  %488 = load double, ptr %42, align 8, !tbaa !16
  %489 = load double, ptr %5, align 16, !tbaa !16
  %490 = fcmp ogt double %489, %488
  br i1 %490, label %491, label %492

491:                                              ; preds = %486
  store double %489, ptr %42, align 8, !tbaa !16
  br label %492

492:                                              ; preds = %491, %486
  %493 = phi ptr [ %5, %491 ], [ %42, %486 ]
  store double %488, ptr %493, align 8, !tbaa !16
  %494 = load double, ptr %43, align 16, !tbaa !16
  %495 = load double, ptr %42, align 8, !tbaa !16
  %496 = fcmp ogt double %495, %494
  br i1 %496, label %497, label %501

497:                                              ; preds = %492
  store double %495, ptr %43, align 16, !tbaa !16
  %498 = load double, ptr %5, align 16, !tbaa !16
  %499 = fcmp ogt double %498, %494
  br i1 %499, label %500, label %501

500:                                              ; preds = %497
  store double %498, ptr %42, align 8, !tbaa !16
  br label %501

501:                                              ; preds = %500, %497, %492
  %502 = phi ptr [ %5, %500 ], [ %43, %492 ], [ %42, %497 ]
  store double %494, ptr %502, align 8, !tbaa !16
  %503 = load double, ptr %44, align 8, !tbaa !16
  %504 = load double, ptr %43, align 16, !tbaa !16
  %505 = fcmp ogt double %504, %503
  br i1 %505, label %506, label %513

506:                                              ; preds = %501
  store double %504, ptr %44, align 8, !tbaa !16
  %507 = load double, ptr %42, align 8, !tbaa !16
  %508 = fcmp ogt double %507, %503
  br i1 %508, label %509, label %513

509:                                              ; preds = %506
  store double %507, ptr %43, align 16, !tbaa !16
  %510 = load double, ptr %5, align 16, !tbaa !16
  %511 = fcmp ogt double %510, %503
  br i1 %511, label %512, label %513

512:                                              ; preds = %509
  store double %510, ptr %42, align 8, !tbaa !16
  br label %513

513:                                              ; preds = %512, %509, %506, %501
  %514 = phi ptr [ %5, %512 ], [ %44, %501 ], [ %43, %506 ], [ %42, %509 ]
  store double %503, ptr %514, align 8, !tbaa !16
  %515 = load double, ptr %45, align 16, !tbaa !16
  %516 = load double, ptr %44, align 8, !tbaa !16
  %517 = fcmp ogt double %516, %515
  br i1 %517, label %518, label %528

518:                                              ; preds = %513
  %519 = load double, ptr %43, align 16, !tbaa !16
  %520 = fcmp ogt double %519, %515
  br i1 %520, label %521, label %528

521:                                              ; preds = %518
  %522 = load double, ptr %42, align 8, !tbaa !16
  %523 = fcmp ogt double %522, %515
  br i1 %523, label %524, label %528

524:                                              ; preds = %521
  store double %522, ptr %43, align 16, !tbaa !16
  %525 = load double, ptr %5, align 16, !tbaa !16
  %526 = fcmp ogt double %525, %515
  br i1 %526, label %527, label %528

527:                                              ; preds = %524
  br label %528

528:                                              ; preds = %527, %524, %521, %518, %513
  %529 = phi ptr [ %5, %527 ], [ %45, %513 ], [ %44, %518 ], [ %42, %524 ], [ %43, %521 ]
  store double %515, ptr %529, align 8, !tbaa !16
  %530 = load double, ptr %38, align 8, !tbaa !16
  %531 = load double, ptr %6, align 16, !tbaa !16
  %532 = fcmp ogt double %531, %530
  br i1 %532, label %533, label %534

533:                                              ; preds = %528
  store double %531, ptr %38, align 8, !tbaa !16
  br label %534

534:                                              ; preds = %533, %528
  %535 = phi ptr [ %6, %533 ], [ %38, %528 ]
  store double %530, ptr %535, align 8, !tbaa !16
  %536 = load double, ptr %39, align 16, !tbaa !16
  %537 = load double, ptr %38, align 8, !tbaa !16
  %538 = fcmp ogt double %537, %536
  br i1 %538, label %539, label %543

539:                                              ; preds = %534
  store double %537, ptr %39, align 16, !tbaa !16
  %540 = load double, ptr %6, align 16, !tbaa !16
  %541 = fcmp ogt double %540, %536
  br i1 %541, label %542, label %543

542:                                              ; preds = %539
  store double %540, ptr %38, align 8, !tbaa !16
  br label %543

543:                                              ; preds = %542, %539, %534
  %544 = phi ptr [ %6, %542 ], [ %39, %534 ], [ %38, %539 ]
  store double %536, ptr %544, align 8, !tbaa !16
  %545 = load double, ptr %40, align 8, !tbaa !16
  %546 = load double, ptr %39, align 16, !tbaa !16
  %547 = fcmp ogt double %546, %545
  br i1 %547, label %548, label %555

548:                                              ; preds = %543
  store double %546, ptr %40, align 8, !tbaa !16
  %549 = load double, ptr %38, align 8, !tbaa !16
  %550 = fcmp ogt double %549, %545
  br i1 %550, label %551, label %555

551:                                              ; preds = %548
  store double %549, ptr %39, align 16, !tbaa !16
  %552 = load double, ptr %6, align 16, !tbaa !16
  %553 = fcmp ogt double %552, %545
  br i1 %553, label %554, label %555

554:                                              ; preds = %551
  store double %552, ptr %38, align 8, !tbaa !16
  br label %555

555:                                              ; preds = %554, %551, %548, %543
  %556 = phi ptr [ %6, %554 ], [ %40, %543 ], [ %39, %548 ], [ %38, %551 ]
  store double %545, ptr %556, align 8, !tbaa !16
  %557 = load double, ptr %41, align 16, !tbaa !16
  %558 = load double, ptr %40, align 8, !tbaa !16
  %559 = fcmp ogt double %558, %557
  br i1 %559, label %560, label %570

560:                                              ; preds = %555
  %561 = load double, ptr %39, align 16, !tbaa !16
  %562 = fcmp ogt double %561, %557
  br i1 %562, label %563, label %570

563:                                              ; preds = %560
  %564 = load double, ptr %38, align 8, !tbaa !16
  %565 = fcmp ogt double %564, %557
  br i1 %565, label %566, label %570

566:                                              ; preds = %563
  store double %564, ptr %39, align 16, !tbaa !16
  %567 = load double, ptr %6, align 16, !tbaa !16
  %568 = fcmp ogt double %567, %557
  br i1 %568, label %569, label %570

569:                                              ; preds = %566
  br label %570

570:                                              ; preds = %569, %566, %563, %560, %555
  %571 = phi ptr [ %6, %569 ], [ %41, %555 ], [ %40, %560 ], [ %38, %566 ], [ %39, %563 ]
  store double %557, ptr %571, align 8, !tbaa !16
  %572 = load double, ptr %34, align 8, !tbaa !16
  %573 = load double, ptr %7, align 16, !tbaa !16
  %574 = fcmp ogt double %573, %572
  br i1 %574, label %575, label %576

575:                                              ; preds = %570
  store double %573, ptr %34, align 8, !tbaa !16
  br label %576

576:                                              ; preds = %575, %570
  %577 = phi ptr [ %7, %575 ], [ %34, %570 ]
  store double %572, ptr %577, align 8, !tbaa !16
  %578 = load double, ptr %35, align 16, !tbaa !16
  %579 = load double, ptr %34, align 8, !tbaa !16
  %580 = fcmp ogt double %579, %578
  br i1 %580, label %581, label %585

581:                                              ; preds = %576
  store double %579, ptr %35, align 16, !tbaa !16
  %582 = load double, ptr %7, align 16, !tbaa !16
  %583 = fcmp ogt double %582, %578
  br i1 %583, label %584, label %585

584:                                              ; preds = %581
  store double %582, ptr %34, align 8, !tbaa !16
  br label %585

585:                                              ; preds = %584, %581, %576
  %586 = phi ptr [ %7, %584 ], [ %35, %576 ], [ %34, %581 ]
  store double %578, ptr %586, align 8, !tbaa !16
  %587 = load double, ptr %36, align 8, !tbaa !16
  %588 = load double, ptr %35, align 16, !tbaa !16
  %589 = fcmp ogt double %588, %587
  br i1 %589, label %590, label %597

590:                                              ; preds = %585
  store double %588, ptr %36, align 8, !tbaa !16
  %591 = load double, ptr %34, align 8, !tbaa !16
  %592 = fcmp ogt double %591, %587
  br i1 %592, label %593, label %597

593:                                              ; preds = %590
  store double %591, ptr %35, align 16, !tbaa !16
  %594 = load double, ptr %7, align 16, !tbaa !16
  %595 = fcmp ogt double %594, %587
  br i1 %595, label %596, label %597

596:                                              ; preds = %593
  store double %594, ptr %34, align 8, !tbaa !16
  br label %597

597:                                              ; preds = %596, %593, %590, %585
  %598 = phi ptr [ %7, %596 ], [ %36, %585 ], [ %35, %590 ], [ %34, %593 ]
  store double %587, ptr %598, align 8, !tbaa !16
  %599 = load double, ptr %37, align 16, !tbaa !16
  %600 = load double, ptr %36, align 8, !tbaa !16
  %601 = fcmp ogt double %600, %599
  br i1 %601, label %602, label %612

602:                                              ; preds = %597
  %603 = load double, ptr %35, align 16, !tbaa !16
  %604 = fcmp ogt double %603, %599
  br i1 %604, label %605, label %612

605:                                              ; preds = %602
  %606 = load double, ptr %34, align 8, !tbaa !16
  %607 = fcmp ogt double %606, %599
  br i1 %607, label %608, label %612

608:                                              ; preds = %605
  store double %606, ptr %35, align 16, !tbaa !16
  %609 = load double, ptr %7, align 16, !tbaa !16
  %610 = fcmp ogt double %609, %599
  br i1 %610, label %611, label %612

611:                                              ; preds = %608
  br label %612

612:                                              ; preds = %597, %602, %605, %608, %611
  %613 = phi ptr [ %7, %611 ], [ %37, %597 ], [ %36, %602 ], [ %34, %608 ], [ %35, %605 ]
  store double %599, ptr %613, align 8, !tbaa !16
  %614 = shl i64 %234, 2
  %615 = call ptr @llvm.load.relative.i64(ptr @__const.run_domain.dn.rel, i64 %614)
  %616 = sub nsw i32 %393, %446
  %617 = sitofp i32 %616 to double
  %618 = fmul nnan double %617, 1.000000e+02
  %619 = sitofp i32 %393 to double
  %620 = fdiv double %618, %619
  %621 = load double, ptr %35, align 16, !tbaa !16
  %622 = load double, ptr %43, align 16, !tbaa !16
  %623 = load double, ptr %39, align 16, !tbaa !16
  %624 = load double, ptr %47, align 16, !tbaa !16
  %625 = load double, ptr %4, align 16, !tbaa !16
  %626 = load double, ptr %49, align 16, !tbaa !16
  %627 = call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, i32 noundef range(i32 40, 401) %227, ptr noundef %615, i32 noundef %393, i32 noundef %446, double noundef %620, double noundef %621, double noundef %622, double noundef %623, double noundef %624, double noundef %625, double noundef %626)
  call void @llvm.lifetime.end.p0(ptr nonnull %7) #13
  call void @llvm.lifetime.end.p0(ptr nonnull %6) #13
  call void @llvm.lifetime.end.p0(ptr nonnull %5) #13
  call void @llvm.lifetime.end.p0(ptr nonnull %4) #13
  %628 = add nuw nsw i64 %234, 1
  %629 = icmp eq i64 %628, 4
  br i1 %629, label %230, label %233, !llvm.loop !29
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nofree nounwind
declare noundef i32 @printf(ptr noundef readonly captures(none), ...) local_unnamed_addr #2

; Function Attrs: nofree norecurse nosync nounwind sspstrong memory(readwrite, argmem: none, inaccessiblemem: none, target_mem: none) uwtable
define internal fastcc void @build_chain() unnamed_addr #3 {
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(192) @adj, i8 0, i64 192, i1 false)
  %1 = load <2 x i64>, ptr @adj, align 16, !tbaa !9
  %2 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 16), align 16, !tbaa !9
  %3 = or <2 x i64> %1, <i64 2, i64 4>
  %4 = or <2 x i64> %2, <i64 8, i64 16>
  store <2 x i64> %3, ptr @adj, align 16, !tbaa !9
  store <2 x i64> %4, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 16), align 16, !tbaa !9
  %5 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 32), align 16, !tbaa !9
  %6 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 48), align 16, !tbaa !9
  %7 = or <2 x i64> %5, <i64 32, i64 64>
  %8 = or <2 x i64> %6, <i64 128, i64 256>
  store <2 x i64> %7, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 32), align 16, !tbaa !9
  store <2 x i64> %8, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 48), align 16, !tbaa !9
  %9 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 64), align 16, !tbaa !9
  %10 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 80), align 16, !tbaa !9
  %11 = or <2 x i64> %9, <i64 512, i64 1024>
  %12 = or <2 x i64> %10, <i64 2048, i64 4096>
  store <2 x i64> %11, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 64), align 16, !tbaa !9
  store <2 x i64> %12, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 80), align 16, !tbaa !9
  %13 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 96), align 16, !tbaa !9
  %14 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 112), align 16, !tbaa !9
  %15 = or <2 x i64> %13, <i64 8192, i64 16384>
  %16 = or <2 x i64> %14, <i64 32768, i64 65536>
  store <2 x i64> %15, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 96), align 16, !tbaa !9
  store <2 x i64> %16, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 112), align 16, !tbaa !9
  %17 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 128), align 16, !tbaa !9
  %18 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 144), align 16, !tbaa !9
  %19 = or <2 x i64> %17, <i64 131072, i64 262144>
  %20 = or <2 x i64> %18, <i64 524288, i64 1048576>
  store <2 x i64> %19, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 128), align 16, !tbaa !9
  store <2 x i64> %20, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 144), align 16, !tbaa !9
  %21 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 160), align 16, !tbaa !9
  %22 = or i64 %21, 2097152
  store i64 %22, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 160), align 16, !tbaa !9
  %23 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 168), align 8, !tbaa !9
  %24 = or i64 %23, 4194304
  store i64 %24, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 168), align 8, !tbaa !9
  %25 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 176), align 16, !tbaa !9
  %26 = or i64 %25, 8388608
  store i64 %26, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 176), align 16, !tbaa !9
  %27 = load i64, ptr @rs, align 8
  br label %28

28:                                               ; preds = %0, %48
  %29 = phi i64 [ 0, %0 ], [ %50, %48 ]
  %30 = phi i64 [ %27, %0 ], [ %49, %48 ]
  %31 = icmp samesign ult i64 %29, 21
  br i1 %31, label %32, label %48

32:                                               ; preds = %28
  %33 = shl i64 %30, 13
  %34 = xor i64 %33, %30
  %35 = lshr i64 %34, 7
  %36 = xor i64 %35, %34
  %37 = shl i64 %36, 17
  %38 = xor i64 %37, %36
  store i64 %38, ptr @rs, align 8, !tbaa !9
  %39 = lshr i64 %38, 11
  %40 = uitofp nneg i64 %39 to double
  %41 = fmul nnan double %40, f0x3CA0000000000000
  %42 = fcmp olt double %41, 5.000000e-01
  br i1 %42, label %43, label %48

43:                                               ; preds = %32
  %44 = shl nuw nsw i64 8, %29
  %45 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %29
  %46 = load i64, ptr %45, align 8, !tbaa !9
  %47 = or i64 %46, %44
  store i64 %47, ptr %45, align 8, !tbaa !9
  br label %48

48:                                               ; preds = %28, %32, %43
  %49 = phi i64 [ %30, %28 ], [ %38, %32 ], [ %38, %43 ]
  %50 = add nuw nsw i64 %29, 1
  %51 = icmp eq i64 %50, 24
  br i1 %51, label %53, label %28, !llvm.loop !30

52:                                               ; preds = %73
  ret void

53:                                               ; preds = %48, %73
  %54 = phi i64 [ %75, %73 ], [ 0, %48 ]
  %55 = phi i64 [ %74, %73 ], [ %49, %48 ]
  %56 = icmp samesign ult i64 %54, 19
  br i1 %56, label %57, label %73

57:                                               ; preds = %53
  %58 = shl i64 %55, 13
  %59 = xor i64 %58, %55
  %60 = lshr i64 %59, 7
  %61 = xor i64 %60, %59
  %62 = shl i64 %61, 17
  %63 = xor i64 %62, %61
  store i64 %63, ptr @rs, align 8, !tbaa !9
  %64 = lshr i64 %63, 11
  %65 = uitofp nneg i64 %64 to double
  %66 = fmul nnan double %65, f0x3CA0000000000000
  %67 = fcmp olt double %66, 5.000000e-01
  br i1 %67, label %68, label %73

68:                                               ; preds = %57
  %69 = shl nuw nsw i64 32, %54
  %70 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %54
  %71 = load i64, ptr %70, align 8, !tbaa !9
  %72 = or i64 %71, %69
  store i64 %72, ptr %70, align 8, !tbaa !9
  br label %73

73:                                               ; preds = %53, %57, %68
  %74 = phi i64 [ %55, %53 ], [ %63, %57 ], [ %63, %68 ]
  %75 = add nuw nsw i64 %54, 1
  %76 = icmp eq i64 %75, 24
  br i1 %76, label %52, label %53, !llvm.loop !31
}

; Function Attrs: nofree norecurse nosync nounwind sspstrong memory(readwrite, argmem: none, inaccessiblemem: none, target_mem: none) uwtable
define internal fastcc void @prep() unnamed_addr #3 {
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(192) @indeg, i8 0, i64 192, i1 false), !tbaa !16
  br label %1

1:                                                ; preds = %1, %0
  %2 = phi i64 [ 0, %0 ], [ %9, %1 ]
  %3 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %2
  %4 = load <2 x i64>, ptr %3, align 16, !tbaa !9
  %5 = tail call range(i64 0, 65) <2 x i64> @llvm.ctpop.v2i64(<2 x i64> %4)
  %6 = trunc nuw nsw <2 x i64> %5 to <2 x i32>
  %7 = uitofp nneg <2 x i32> %6 to <2 x double>
  %8 = getelementptr inbounds nuw [8 x i8], ptr @odeg, i64 %2
  store <2 x double> %7, ptr %8, align 16, !tbaa !16
  %9 = add nuw i64 %2, 2
  %10 = icmp eq i64 %9, 24
  br i1 %10, label %11, label %1, !llvm.loop !32

11:                                               ; preds = %1, %15
  %12 = phi i64 [ %16, %15 ], [ 0, %1 ]
  %13 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %12
  %14 = load i64, ptr %13, align 8, !tbaa !9
  br label %18

15:                                               ; preds = %36
  %16 = add nuw nsw i64 %12, 1
  %17 = icmp eq i64 %16, 24
  br i1 %17, label %39, label %11, !llvm.loop !35

18:                                               ; preds = %36, %11
  %19 = phi i64 [ 0, %11 ], [ %37, %36 ]
  %20 = shl nuw nsw i64 1, %19
  %21 = and i64 %14, %20
  %22 = icmp eq i64 %21, 0
  br i1 %22, label %27, label %23

23:                                               ; preds = %18
  %24 = getelementptr inbounds nuw [8 x i8], ptr @indeg, i64 %19
  %25 = load double, ptr %24, align 16, !tbaa !16
  %26 = fadd double %25, 1.000000e+00
  store double %26, ptr %24, align 16, !tbaa !16
  br label %27

27:                                               ; preds = %18, %23
  %28 = shl nuw nsw i64 2, %19
  %29 = and i64 %14, %28
  %30 = icmp eq i64 %29, 0
  br i1 %30, label %36, label %31

31:                                               ; preds = %27
  %32 = getelementptr inbounds nuw [8 x i8], ptr @indeg, i64 %19
  %33 = getelementptr inbounds nuw i8, ptr %32, i64 8
  %34 = load double, ptr %33, align 8, !tbaa !16
  %35 = fadd double %34, 1.000000e+00
  store double %35, ptr %33, align 8, !tbaa !16
  br label %36

36:                                               ; preds = %31, %27
  %37 = add nuw nsw i64 %19, 2
  %38 = icmp eq i64 %37, 24
  br i1 %38, label %15, label %18, !llvm.loop !36

39:                                               ; preds = %15, %54
  %40 = phi i64 [ %57, %54 ], [ 0, %15 ]
  %41 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %40
  %42 = load i64, ptr %41, align 8, !tbaa !9
  %43 = icmp eq i64 %42, 0
  br i1 %43, label %54, label %44

44:                                               ; preds = %39, %44
  %45 = phi i64 [ %49, %44 ], [ %42, %39 ]
  %46 = phi i64 [ %52, %44 ], [ 0, %39 ]
  %47 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %45, i1 true)
  %48 = add i64 %45, -1
  %49 = and i64 %48, %45
  %50 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %47
  %51 = load i64, ptr %50, align 8, !tbaa !9
  %52 = or i64 %51, %46
  %53 = icmp eq i64 %49, 0
  br i1 %53, label %54, label %44, !llvm.loop !37

54:                                               ; preds = %44, %39
  %55 = phi i64 [ 0, %39 ], [ %52, %44 ]
  %56 = getelementptr inbounds nuw [8 x i8], ptr @adj2, i64 %40
  store i64 %55, ptr %56, align 8, !tbaa !9
  %57 = add nuw nsw i64 %40, 1
  %58 = icmp eq i64 %57, 24
  br i1 %58, label %59, label %39, !llvm.loop !38

59:                                               ; preds = %54
  %60 = load <2 x double>, ptr @indeg, align 16, !tbaa !16
  %61 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 16), align 16, !tbaa !16
  %62 = load <2 x double>, ptr @odeg, align 16, !tbaa !16
  %63 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 16), align 16, !tbaa !16
  %64 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 32), align 16, !tbaa !16
  %65 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 48), align 16, !tbaa !16
  %66 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 32), align 16, !tbaa !16
  %67 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 48), align 16, !tbaa !16
  %68 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 64), align 16, !tbaa !16
  %69 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 80), align 16, !tbaa !16
  %70 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 64), align 16, !tbaa !16
  %71 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 80), align 16, !tbaa !16
  %72 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 96), align 16, !tbaa !16
  %73 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 112), align 16, !tbaa !16
  %74 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 96), align 16, !tbaa !16
  %75 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 112), align 16, !tbaa !16
  %76 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 128), align 16, !tbaa !16
  %77 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 144), align 16, !tbaa !16
  %78 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 128), align 16, !tbaa !16
  %79 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 144), align 16, !tbaa !16
  %80 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 160), align 16, !tbaa !16
  %81 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 176), align 16, !tbaa !16
  %82 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 160), align 16, !tbaa !16
  %83 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 176), align 16, !tbaa !16
  br label %84

84:                                               ; preds = %59, %84
  %85 = phi i64 [ %175, %84 ], [ 0, %59 ]
  %86 = getelementptr inbounds nuw [8 x i8], ptr @odeg, i64 %85
  %87 = load double, ptr %86, align 8, !tbaa !16
  %88 = insertelement <2 x double> poison, double %87, i64 0
  %89 = shufflevector <2 x double> %88, <2 x double> poison, <2 x i32> zeroinitializer
  %90 = getelementptr inbounds nuw [8 x i8], ptr @indeg, i64 %85
  %91 = load double, ptr %90, align 8, !tbaa !16
  %92 = insertelement <2 x double> poison, double %91, i64 0
  %93 = shufflevector <2 x double> %92, <2 x double> poison, <2 x i32> zeroinitializer
  %94 = fcmp olt <2 x double> %60, %93
  %95 = fcmp olt <2 x double> %61, %93
  %96 = zext <2 x i1> %94 to <2 x i32>
  %97 = zext <2 x i1> %95 to <2 x i32>
  %98 = fcmp olt <2 x double> %62, %89
  %99 = fcmp olt <2 x double> %63, %89
  %100 = zext <2 x i1> %98 to <2 x i32>
  %101 = zext <2 x i1> %99 to <2 x i32>
  %102 = fcmp olt <2 x double> %64, %93
  %103 = fcmp olt <2 x double> %65, %93
  %104 = zext <2 x i1> %102 to <2 x i32>
  %105 = zext <2 x i1> %103 to <2 x i32>
  %106 = add nuw nsw <2 x i32> %96, %104
  %107 = add nuw nsw <2 x i32> %97, %105
  %108 = fcmp olt <2 x double> %66, %89
  %109 = fcmp olt <2 x double> %67, %89
  %110 = zext <2 x i1> %108 to <2 x i32>
  %111 = zext <2 x i1> %109 to <2 x i32>
  %112 = add nuw nsw <2 x i32> %100, %110
  %113 = add nuw nsw <2 x i32> %101, %111
  %114 = fcmp olt <2 x double> %68, %93
  %115 = fcmp olt <2 x double> %69, %93
  %116 = zext <2 x i1> %114 to <2 x i32>
  %117 = zext <2 x i1> %115 to <2 x i32>
  %118 = add nuw nsw <2 x i32> %106, %116
  %119 = add nuw nsw <2 x i32> %107, %117
  %120 = fcmp olt <2 x double> %70, %89
  %121 = fcmp olt <2 x double> %71, %89
  %122 = zext <2 x i1> %120 to <2 x i32>
  %123 = zext <2 x i1> %121 to <2 x i32>
  %124 = add nuw nsw <2 x i32> %112, %122
  %125 = add nuw nsw <2 x i32> %113, %123
  %126 = fcmp olt <2 x double> %72, %93
  %127 = fcmp olt <2 x double> %73, %93
  %128 = zext <2 x i1> %126 to <2 x i32>
  %129 = zext <2 x i1> %127 to <2 x i32>
  %130 = add nuw nsw <2 x i32> %118, %128
  %131 = add nuw nsw <2 x i32> %119, %129
  %132 = fcmp olt <2 x double> %74, %89
  %133 = fcmp olt <2 x double> %75, %89
  %134 = zext <2 x i1> %132 to <2 x i32>
  %135 = zext <2 x i1> %133 to <2 x i32>
  %136 = add nuw nsw <2 x i32> %124, %134
  %137 = add nuw nsw <2 x i32> %125, %135
  %138 = fcmp olt <2 x double> %76, %93
  %139 = fcmp olt <2 x double> %77, %93
  %140 = zext <2 x i1> %138 to <2 x i32>
  %141 = zext <2 x i1> %139 to <2 x i32>
  %142 = add nuw nsw <2 x i32> %130, %140
  %143 = add nuw nsw <2 x i32> %131, %141
  %144 = fcmp olt <2 x double> %78, %89
  %145 = fcmp olt <2 x double> %79, %89
  %146 = zext <2 x i1> %144 to <2 x i32>
  %147 = zext <2 x i1> %145 to <2 x i32>
  %148 = add nuw nsw <2 x i32> %136, %146
  %149 = add nuw nsw <2 x i32> %137, %147
  %150 = fcmp olt <2 x double> %80, %93
  %151 = fcmp olt <2 x double> %81, %93
  %152 = zext <2 x i1> %150 to <2 x i32>
  %153 = zext <2 x i1> %151 to <2 x i32>
  %154 = add nuw nsw <2 x i32> %142, %152
  %155 = add nuw nsw <2 x i32> %143, %153
  %156 = fcmp olt <2 x double> %82, %89
  %157 = fcmp olt <2 x double> %83, %89
  %158 = zext <2 x i1> %156 to <2 x i32>
  %159 = zext <2 x i1> %157 to <2 x i32>
  %160 = add nuw nsw <2 x i32> %148, %158
  %161 = add nuw nsw <2 x i32> %149, %159
  %162 = add nuw nsw <2 x i32> %155, %154
  %163 = tail call i32 @llvm.vector.reduce.add.v2i32(<2 x i32> %162)
  %164 = add nuw nsw <2 x i32> %161, %160
  %165 = tail call i32 @llvm.vector.reduce.add.v2i32(<2 x i32> %164)
  %166 = getelementptr inbounds nuw [8 x i8], ptr @rind, i64 %85
  %167 = uitofp nneg i32 %165 to double
  %168 = uitofp nneg i32 %163 to double
  %169 = insertelement <2 x double> poison, double %168, i64 0
  %170 = insertelement <2 x double> %169, double %167, i64 1
  %171 = fdiv <2 x double> %170, splat (double 2.300000e+01)
  %172 = extractelement <2 x double> %171, i64 0
  store double %172, ptr %166, align 8, !tbaa !16
  %173 = getelementptr inbounds nuw [8 x i8], ptr @rode, i64 %85
  %174 = extractelement <2 x double> %171, i64 1
  store double %174, ptr %173, align 8, !tbaa !16
  %175 = add nuw nsw i64 %85, 1
  %176 = icmp eq i64 %175, 24
  br i1 %176, label %177, label %84, !llvm.loop !39

177:                                              ; preds = %84
  ret void
}

; Function Attrs: nofree nosync nounwind sspstrong memory(readwrite, argmem: none, inaccessiblemem: none, target_mem: none) uwtable
define internal fastcc range(i32 -128, 128) i32 @dfs(i32 noundef %0, i32 noundef %1, i32 noundef range(i32 -1, 7) %2, i32 noundef range(i32 0, 2) %3) unnamed_addr #4 {
  %5 = alloca [24 x i32], align 16
  %6 = alloca [24 x double], align 16
  %7 = mul nsw i32 %0, 24
  %8 = add nsw i32 %7, %1
  %9 = mul nsw i32 %8, 7
  %10 = add nsw i32 %9, %2
  %11 = sext i32 %10 to i64
  %12 = getelementptr inbounds i8, ptr @memo, i64 %11
  %13 = load i8, ptr %12, align 1, !tbaa !13
  %14 = icmp eq i8 %13, -1
  br i1 %14, label %17, label %15

15:                                               ; preds = %4
  %16 = sext i8 %13 to i32
  br label %184

17:                                               ; preds = %4
  %18 = load i32, ptr @expcnt, align 4, !tbaa !14
  %19 = add nsw i32 %18, 1
  store i32 %19, ptr @expcnt, align 4, !tbaa !14
  %20 = icmp eq i32 %2, 0
  br i1 %20, label %21, label %25

21:                                               ; preds = %17
  %22 = icmp eq i32 %0, %1
  %23 = zext i1 %22 to i32
  %24 = zext i1 %22 to i8
  store i8 %24, ptr %12, align 1, !tbaa !13
  br label %184

25:                                               ; preds = %17
  %26 = sext i32 %0 to i64
  %27 = getelementptr inbounds [8 x i8], ptr @adj, i64 %26
  %28 = load i64, ptr %27, align 8, !tbaa !9
  %29 = zext nneg i32 %1 to i64
  %30 = shl nuw i64 1, %29
  %31 = and i64 %28, %30
  %32 = icmp eq i64 %31, 0
  br i1 %32, label %34, label %33

33:                                               ; preds = %25
  store i8 1, ptr %12, align 1, !tbaa !13
  br label %184

34:                                               ; preds = %25
  %35 = icmp slt i32 %2, 2
  br i1 %35, label %36, label %37

36:                                               ; preds = %34
  store i8 0, ptr %12, align 1, !tbaa !13
  br label %184

37:                                               ; preds = %34
  call void @llvm.lifetime.start.p0(ptr nonnull %5) #13
  call void @llvm.lifetime.start.p0(ptr nonnull %6) #13
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(192) %6, i8 0, i64 192, i1 false), !tbaa !16
  store <4 x i32> <i32 0, i32 1, i32 2, i32 3>, ptr %5, align 16, !tbaa !14
  %38 = getelementptr inbounds nuw i8, ptr %5, i64 16
  store <4 x i32> <i32 4, i32 5, i32 6, i32 7>, ptr %38, align 16, !tbaa !14
  %39 = getelementptr inbounds nuw i8, ptr %5, i64 32
  store <4 x i32> <i32 8, i32 9, i32 10, i32 11>, ptr %39, align 16, !tbaa !14
  %40 = getelementptr inbounds nuw i8, ptr %5, i64 48
  store <4 x i32> <i32 12, i32 13, i32 14, i32 15>, ptr %40, align 16, !tbaa !14
  %41 = getelementptr inbounds nuw i8, ptr %5, i64 64
  store <4 x i32> <i32 16, i32 17, i32 18, i32 19>, ptr %41, align 16, !tbaa !14
  %42 = getelementptr inbounds nuw i8, ptr %5, i64 80
  store <4 x i32> <i32 20, i32 21, i32 22, i32 23>, ptr %42, align 16, !tbaa !14
  %43 = lshr i32 %2, 1
  %44 = sub nsw i32 %2, %43
  %45 = icmp eq i32 %3, 0
  br i1 %45, label %164, label %46

46:                                               ; preds = %37
  %47 = load i32, ptr @scorecalls, align 4, !tbaa !14
  %48 = load i32, ptr @W.6, align 16, !tbaa !14
  %49 = sitofp i32 %48 to double
  %50 = load i32, ptr @W.5, align 4, !tbaa !14
  %51 = sitofp i32 %50 to double
  %52 = load i32, ptr @W.4, align 16, !tbaa !14
  %53 = sitofp i32 %52 to double
  %54 = load i32, ptr @W.3, align 4, !tbaa !14
  %55 = sitofp i32 %54 to double
  %56 = load i32, ptr @W.2, align 8, !tbaa !14
  %57 = sitofp i32 %56 to double
  %58 = load i32, ptr @W.1, align 4, !tbaa !14
  %59 = sitofp i32 %58 to double
  %60 = uitofp nneg i32 %43 to double
  %61 = fdiv nnan double %60, 6.000000e+00
  %62 = load i32, ptr @W.0, align 16, !tbaa !14
  %63 = sitofp i32 %62 to double
  %64 = fmul double %61, %63
  %65 = fdiv double %64, 1.000000e+03
  %66 = fadd double %65, 0.000000e+00
  %67 = getelementptr inbounds [8 x i8], ptr @adj2, i64 %26
  %68 = load i64, ptr %67, align 8, !tbaa !9
  %69 = insertelement <2 x i64> poison, i64 %68, i64 0
  %70 = shufflevector <2 x i64> %69, <2 x i64> poison, <2 x i32> zeroinitializer
  %71 = insertelement <2 x double> poison, double %66, i64 0
  %72 = shufflevector <2 x double> %71, <2 x double> poison, <2 x i32> zeroinitializer
  %73 = insertelement <2 x double> poison, double %59, i64 0
  %74 = shufflevector <2 x double> %73, <2 x double> poison, <2 x i32> zeroinitializer
  %75 = insertelement <2 x double> poison, double %57, i64 0
  %76 = shufflevector <2 x double> %75, <2 x double> poison, <2 x i32> zeroinitializer
  %77 = insertelement <2 x double> poison, double %55, i64 0
  %78 = shufflevector <2 x double> %77, <2 x double> poison, <2 x i32> zeroinitializer
  %79 = insertelement <2 x double> poison, double %53, i64 0
  %80 = shufflevector <2 x double> %79, <2 x double> poison, <2 x i32> zeroinitializer
  %81 = insertelement <2 x double> poison, double %51, i64 0
  %82 = shufflevector <2 x double> %81, <2 x double> poison, <2 x i32> zeroinitializer
  %83 = insertelement <2 x double> poison, double %49, i64 0
  %84 = shufflevector <2 x double> %83, <2 x double> poison, <2 x i32> zeroinitializer
  %85 = insertelement <2 x i64> poison, i64 %28, i64 0
  %86 = shufflevector <2 x i64> %85, <2 x i64> poison, <2 x i32> zeroinitializer
  %87 = insertelement <2 x i64> poison, i64 %29, i64 0
  %88 = shufflevector <2 x i64> %87, <2 x i64> poison, <2 x i32> zeroinitializer
  br label %89

89:                                               ; preds = %89, %46
  %90 = phi i64 [ 0, %46 ], [ %135, %89 ]
  %91 = phi <2 x i64> [ <i64 0, i64 1>, %46 ], [ %136, %89 ]
  %92 = lshr <2 x i64> %86, %91
  %93 = trunc <2 x i64> %92 to <2 x i32>
  %94 = and <2 x i32> %93, splat (i32 1)
  %95 = uitofp nneg <2 x i32> %94 to <2 x double>
  %96 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %90
  %97 = load <2 x i64>, ptr %96, align 16, !tbaa !9
  %98 = lshr <2 x i64> %97, %88
  %99 = trunc <2 x i64> %98 to <2 x i32>
  %100 = and <2 x i32> %99, splat (i32 1)
  %101 = uitofp nneg <2 x i32> %100 to <2 x double>
  %102 = lshr <2 x i64> %70, %91
  %103 = trunc <2 x i64> %102 to <2 x i32>
  %104 = and <2 x i32> %103, splat (i32 1)
  %105 = uitofp nneg <2 x i32> %104 to <2 x double>
  %106 = getelementptr inbounds nuw [8 x i8], ptr @adj2, i64 %90
  %107 = load <2 x i64>, ptr %106, align 16, !tbaa !9
  %108 = lshr <2 x i64> %107, %88
  %109 = trunc <2 x i64> %108 to <2 x i32>
  %110 = and <2 x i32> %109, splat (i32 1)
  %111 = uitofp nneg <2 x i32> %110 to <2 x double>
  %112 = getelementptr inbounds nuw [8 x i8], ptr @rind, i64 %90
  %113 = load <2 x double>, ptr %112, align 16, !tbaa !16
  %114 = getelementptr inbounds nuw [8 x i8], ptr @rode, i64 %90
  %115 = load <2 x double>, ptr %114, align 16, !tbaa !16
  %116 = fmul nnan <2 x double> %74, %95
  %117 = fdiv <2 x double> %116, splat (double 1.000000e+03)
  %118 = fadd <2 x double> %72, %117
  %119 = fmul nnan <2 x double> %76, %101
  %120 = fdiv <2 x double> %119, splat (double 1.000000e+03)
  %121 = fadd <2 x double> %118, %120
  %122 = fmul nnan <2 x double> %78, %105
  %123 = fdiv <2 x double> %122, splat (double 1.000000e+03)
  %124 = fadd <2 x double> %121, %123
  %125 = fmul nnan <2 x double> %80, %111
  %126 = fdiv <2 x double> %125, splat (double 1.000000e+03)
  %127 = fadd <2 x double> %124, %126
  %128 = fmul <2 x double> %113, %82
  %129 = fdiv <2 x double> %128, splat (double 1.000000e+03)
  %130 = fadd <2 x double> %127, %129
  %131 = fmul <2 x double> %115, %84
  %132 = fdiv <2 x double> %131, splat (double 1.000000e+03)
  %133 = fadd <2 x double> %130, %132
  %134 = getelementptr inbounds nuw [8 x i8], ptr %6, i64 %90
  store <2 x double> %133, ptr %134, align 16, !tbaa !16
  %135 = add nuw i64 %90, 2
  %136 = add nuw nsw <2 x i64> %91, splat (i64 2)
  %137 = icmp eq i64 %135, 24
  br i1 %137, label %138, label %89, !llvm.loop !40

138:                                              ; preds = %89
  %139 = add i32 %47, 24
  store i32 %139, ptr @scorecalls, align 4, !tbaa !14
  br label %140

140:                                              ; preds = %138, %158
  %141 = phi i64 [ 1, %138 ], [ %162, %158 ]
  %142 = getelementptr inbounds nuw [4 x i8], ptr %5, i64 %141
  %143 = load i32, ptr %142, align 4, !tbaa !14
  %144 = getelementptr inbounds nuw [8 x i8], ptr %6, i64 %141
  %145 = load double, ptr %144, align 8, !tbaa !16
  br label %146

146:                                              ; preds = %140, %152
  %147 = phi i64 [ %141, %140 ], [ %148, %152 ]
  %148 = add nsw i64 %147, -1
  %149 = getelementptr inbounds nuw [8 x i8], ptr %6, i64 %148
  %150 = load double, ptr %149, align 8, !tbaa !16
  %151 = fcmp olt double %150, %145
  br i1 %151, label %152, label %158

152:                                              ; preds = %146
  %153 = getelementptr inbounds nuw [4 x i8], ptr %5, i64 %148
  %154 = load i32, ptr %153, align 4, !tbaa !14
  %155 = getelementptr inbounds nuw [4 x i8], ptr %5, i64 %147
  store i32 %154, ptr %155, align 4, !tbaa !14
  %156 = getelementptr inbounds nuw [8 x i8], ptr %6, i64 %147
  store double %150, ptr %156, align 8, !tbaa !16
  %157 = icmp sgt i64 %147, 1
  br i1 %157, label %146, label %158, !llvm.loop !41

158:                                              ; preds = %152, %146
  %159 = phi i64 [ 0, %152 ], [ %147, %146 ]
  %160 = getelementptr inbounds [4 x i8], ptr %5, i64 %159
  store i32 %143, ptr %160, align 4, !tbaa !14
  %161 = getelementptr inbounds [8 x i8], ptr %6, i64 %159
  store double %145, ptr %161, align 8, !tbaa !16
  %162 = add nuw nsw i64 %141, 1
  %163 = icmp eq i64 %162, 24
  br i1 %163, label %164, label %140, !llvm.loop !42

164:                                              ; preds = %158, %37
  br label %165

165:                                              ; preds = %164, %178
  %166 = phi i64 [ %179, %178 ], [ 0, %164 ]
  %167 = getelementptr inbounds nuw [4 x i8], ptr %5, i64 %166
  %168 = load i32, ptr %167, align 4, !tbaa !14
  %169 = icmp eq i32 %168, %0
  %170 = icmp eq i32 %168, %1
  %171 = or i1 %169, %170
  br i1 %171, label %178, label %172

172:                                              ; preds = %165
  %173 = tail call fastcc i32 @dfs(i32 noundef %0, i32 noundef %168, i32 noundef %43, i32 noundef %3)
  %174 = icmp eq i32 %173, 0
  br i1 %174, label %178, label %175

175:                                              ; preds = %172
  %176 = tail call fastcc i32 @dfs(i32 noundef %168, i32 noundef %1, i32 noundef %44, i32 noundef %3)
  %177 = icmp eq i32 %176, 0
  br i1 %177, label %178, label %181

178:                                              ; preds = %165, %175, %172
  %179 = add nuw nsw i64 %166, 1
  %180 = icmp eq i64 %179, 24
  br i1 %180, label %181, label %165, !llvm.loop !43

181:                                              ; preds = %178, %175
  %182 = phi i8 [ 1, %175 ], [ 0, %178 ]
  %183 = phi i32 [ 1, %175 ], [ 0, %178 ]
  store i8 %182, ptr %12, align 1, !tbaa !13
  call void @llvm.lifetime.end.p0(ptr nonnull %6) #13
  call void @llvm.lifetime.end.p0(ptr nonnull %5) #13
  br label %184

184:                                              ; preds = %181, %36, %33, %21, %15
  %185 = phi i32 [ %16, %15 ], [ %23, %21 ], [ 1, %33 ], [ 0, %36 ], [ %183, %181 ]
  ret i32 %185
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(errnomem: write)
declare double @exp(double noundef) local_unnamed_addr #5

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #6

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.cttz.i64(i64, i1 immarg) #7

; Function Attrs: nounwind
declare i32 @clock_gettime(i32 noundef, ptr noundef) local_unnamed_addr #8

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #9

; Function Attrs: nofree nounwind
declare noundef i32 @puts(ptr noundef readonly captures(none)) local_unnamed_addr #10

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <2 x i64> @llvm.ctpop.v2i64(<2 x i64>) #11

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.vector.reduce.add.v2i32(<2 x i32>) #11

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: read)
declare ptr @llvm.load.relative.i64(ptr, i64) #12

attributes #0 = { nounwind sspstrong uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nofree nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nofree norecurse nosync nounwind sspstrong memory(readwrite, argmem: none, inaccessiblemem: none, target_mem: none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nofree nosync nounwind sspstrong memory(readwrite, argmem: none, inaccessiblemem: none, target_mem: none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { mustprogress nocallback nofree nosync nounwind willreturn memory(errnomem: write) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #6 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #7 = { mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #8 = { nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #9 = { mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #10 = { nofree nounwind }
attributes #11 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #12 = { nocallback nofree nosync nounwind willreturn memory(argmem: read) }
attributes #13 = { nounwind }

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
!11 = distinct !{!11, !12}
!12 = !{!"llvm.loop.mustprogress"}
!13 = !{!7, !7, i64 0}
!14 = !{!6, !6, i64 0}
!15 = distinct !{!15, !12}
!16 = !{!17, !17, i64 0}
!17 = !{!"double", !7, i64 0}
!18 = distinct !{!18, !12}
!19 = distinct !{!19, !12}
!20 = distinct !{!20, !12}
!21 = distinct !{!21, !12}
!22 = distinct !{!22, !12}
!23 = !{!24, !10, i64 0}
!24 = !{!"timespec", !10, i64 0, !10, i64 8}
!25 = !{!24, !10, i64 8}
!26 = distinct !{!26, !12}
!27 = distinct !{!27, !12}
!28 = distinct !{!28, !12}
!29 = distinct !{!29, !12}
!30 = distinct !{!30, !12}
!31 = distinct !{!31, !12}
!32 = distinct !{!32, !12, !33, !34}
!33 = !{!"llvm.loop.isvectorized", i32 1}
!34 = !{!"llvm.loop.unroll.runtime.disable"}
!35 = distinct !{!35, !12}
!36 = distinct !{!36, !12}
!37 = distinct !{!37, !12}
!38 = distinct !{!38, !12}
!39 = distinct !{!39, !12}
!40 = distinct !{!40, !12, !33, !34}
!41 = distinct !{!41, !12}
!42 = distinct !{!42, !12}
!43 = distinct !{!43, !12}
