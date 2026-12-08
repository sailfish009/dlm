; ModuleID = 'src/contract.c'
source_filename = "src/contract.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@dist = internal unnamed_addr global [24 x [24 x i32]] zeroinitializer, align 16
@mdeg = internal unnamed_addr global [24 x i32] zeroinitializer, align 16
@adj = internal unnamed_addr global [24 x i64] zeroinitializer, align 16
@.str = private unnamed_addr constant [136 x i8] c"CONTRACT goals=%d exp0=%.1f exp_macro2hop=%.1f exp_lemma1=%.1f reduction_macro=%.1f%% reduction_lemma=%.1f%% corr=%.3f distinct_sig=%d\0A\00", align 1
@.str.2 = private unnamed_addr constant [16 x i8] c"CONTRACT-C-PASS\00", align 1
@.str.3 = private unnamed_addr constant [16 x i8] c"CONTRACT-C-FLAT\00", align 1
@.str.4 = private unnamed_addr constant [95 x i8] c"CONTRACT-DISTINCT \EC\9E\AC\ED\91\9C\ED\98\84(\EB\B9\84\EC\9A\A9\EB\B3\B4\EC\A1\B4)=%.1f%% vs \EC\83\81\EA\B0\81\EB\B3\B4\EC\A1\B0\EC\A0\95\EB\A6\AC(2\ED\99\89\E2\86\921\EC\8A\A4\ED\85\9D)=%.1f%%\0A\00", align 1
@adj2 = internal unnamed_addr global [24 x i64] zeroinitializer, align 16
@memo = internal unnamed_addr global [24 x [8 x i8]] zeroinitializer, align 16
@expcnt = internal unnamed_addr global i32 0, align 4

; Function Attrs: nofree nounwind sspstrong uwtable
define dso_local noundef i32 @main() local_unnamed_addr #0 {
  %1 = alloca [2048 x double], align 16
  %2 = alloca [2048 x double], align 16
  %3 = alloca [2048 x double], align 16
  %4 = alloca [4096 x double], align 16
  %5 = alloca [4096 x double], align 16
  %6 = alloca [4096 x i32], align 16
  call void @llvm.lifetime.start.p0(ptr nonnull %1) #12
  call void @llvm.lifetime.start.p0(ptr nonnull %2) #12
  call void @llvm.lifetime.start.p0(ptr nonnull %3) #12
  call void @llvm.lifetime.start.p0(ptr nonnull %4) #12
  call void @llvm.lifetime.start.p0(ptr nonnull %5) #12
  br label %15

7:                                                ; preds = %80
  %8 = icmp sgt i32 %155, 0
  br i1 %8, label %9, label %175

9:                                                ; preds = %7
  %10 = zext nneg i32 %155 to i64
  %11 = and i64 %10, 1
  %12 = icmp eq i32 %155, 1
  br i1 %12, label %160, label %13

13:                                               ; preds = %9
  %14 = and i64 %10, 2147483646
  br label %179

15:                                               ; preds = %0, %80
  %16 = phi i64 [ 0, %0 ], [ %81, %80 ]
  %17 = phi i32 [ 0, %0 ], [ %155, %80 ]
  %18 = phi i32 [ 0, %0 ], [ %154, %80 ]
  %19 = mul nuw nsw i64 %16, 37
  %20 = add nuw nsw i64 %19, 88172645463325252
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(192) @adj, i8 0, i64 192, i1 false)
  br label %52

21:                                               ; preds = %77, %52
  %22 = phi i64 [ %55, %52 ], [ %68, %77 ]
  %23 = add nuw nsw i64 %54, 1
  %24 = icmp eq i64 %56, 24
  br i1 %24, label %25, label %52, !llvm.loop !9

25:                                               ; preds = %21
  %26 = load <2 x i64>, ptr @adj, align 16, !tbaa !11
  %27 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 16), align 16, !tbaa !11
  %28 = or <2 x i64> %26, <i64 2, i64 4>
  %29 = or <2 x i64> %27, <i64 8, i64 16>
  store <2 x i64> %28, ptr @adj, align 16, !tbaa !11
  store <2 x i64> %29, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 16), align 16, !tbaa !11
  %30 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 32), align 16, !tbaa !11
  %31 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 48), align 16, !tbaa !11
  %32 = or <2 x i64> %30, <i64 32, i64 64>
  %33 = or <2 x i64> %31, <i64 128, i64 256>
  store <2 x i64> %32, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 32), align 16, !tbaa !11
  store <2 x i64> %33, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 48), align 16, !tbaa !11
  %34 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 64), align 16, !tbaa !11
  %35 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 80), align 16, !tbaa !11
  %36 = or <2 x i64> %34, <i64 512, i64 1024>
  %37 = or <2 x i64> %35, <i64 2048, i64 4096>
  store <2 x i64> %36, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 64), align 16, !tbaa !11
  store <2 x i64> %37, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 80), align 16, !tbaa !11
  %38 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 96), align 16, !tbaa !11
  %39 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 112), align 16, !tbaa !11
  %40 = or <2 x i64> %38, <i64 8192, i64 16384>
  %41 = or <2 x i64> %39, <i64 32768, i64 65536>
  store <2 x i64> %40, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 96), align 16, !tbaa !11
  store <2 x i64> %41, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 112), align 16, !tbaa !11
  %42 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 128), align 16, !tbaa !11
  %43 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 144), align 16, !tbaa !11
  %44 = or <2 x i64> %42, <i64 131072, i64 262144>
  %45 = or <2 x i64> %43, <i64 524288, i64 1048576>
  store <2 x i64> %44, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 128), align 16, !tbaa !11
  store <2 x i64> %45, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 144), align 16, !tbaa !11
  %46 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 160), align 16, !tbaa !11
  %47 = or i64 %46, 2097152
  store i64 %47, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 160), align 16, !tbaa !11
  %48 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 168), align 8, !tbaa !11
  %49 = or i64 %48, 4194304
  store i64 %49, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 168), align 8, !tbaa !11
  %50 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 176), align 16, !tbaa !11
  %51 = or i64 %50, 8388608
  store i64 %51, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 176), align 16, !tbaa !11
  tail call fastcc void @prep()
  br label %83

52:                                               ; preds = %21, %15
  %53 = phi i64 [ 0, %15 ], [ %56, %21 ]
  %54 = phi i64 [ 1, %15 ], [ %23, %21 ]
  %55 = phi i64 [ %20, %15 ], [ %22, %21 ]
  %56 = add nuw nsw i64 %53, 1
  %57 = icmp samesign ult i64 %53, 23
  br i1 %57, label %58, label %21

58:                                               ; preds = %52
  %59 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %53
  br label %60

60:                                               ; preds = %77, %58
  %61 = phi i64 [ %54, %58 ], [ %78, %77 ]
  %62 = phi i64 [ %55, %58 ], [ %68, %77 ]
  %63 = shl i64 %62, 13
  %64 = xor i64 %63, %62
  %65 = lshr i64 %64, 7
  %66 = xor i64 %65, %64
  %67 = shl i64 %66, 17
  %68 = xor i64 %67, %66
  %69 = lshr i64 %68, 11
  %70 = uitofp nneg i64 %69 to double
  %71 = fmul nnan double %70, f0x3CA0000000000000
  %72 = fcmp olt double %71, 1.800000e-01
  br i1 %72, label %73, label %77

73:                                               ; preds = %60
  %74 = shl nuw nsw i64 1, %61
  %75 = load i64, ptr %59, align 8, !tbaa !11
  %76 = or i64 %75, %74
  store i64 %76, ptr %59, align 8, !tbaa !11
  br label %77

77:                                               ; preds = %73, %60
  %78 = add nuw nsw i64 %61, 1
  %79 = icmp eq i64 %78, 24
  br i1 %79, label %21, label %60, !llvm.loop !13

80:                                               ; preds = %153
  %81 = add nuw nsw i64 %16, 1
  %82 = icmp eq i64 %81, 10
  br i1 %82, label %7, label %15, !llvm.loop !14

83:                                               ; preds = %25, %153
  %84 = phi i32 [ %17, %25 ], [ %155, %153 ]
  %85 = phi i32 [ %18, %25 ], [ %154, %153 ]
  %86 = phi i32 [ 0, %25 ], [ %156, %153 ]
  %87 = phi i64 [ %22, %25 ], [ %99, %153 ]
  %88 = shl i64 %87, 13
  %89 = xor i64 %88, %87
  %90 = lshr i64 %89, 7
  %91 = xor i64 %90, %89
  %92 = shl i64 %91, 17
  %93 = xor i64 %92, %91
  %94 = shl i64 %93, 13
  %95 = xor i64 %94, %93
  %96 = lshr i64 %95, 7
  %97 = xor i64 %96, %95
  %98 = shl i64 %97, 17
  %99 = xor i64 %98, %97
  %100 = insertelement <2 x i64> poison, i64 %93, i64 0
  %101 = insertelement <2 x i64> %100, i64 %99, i64 1
  %102 = lshr <2 x i64> %101, splat (i64 11)
  %103 = uitofp nneg <2 x i64> %102 to <2 x double>
  %104 = fmul nnan <2 x double> %103, splat (double f0x3CA0000000000000)
  %105 = fmul nnan <2 x double> %104, splat (double 2.400000e+01)
  %106 = fptosi <2 x double> %105 to <2 x i32>
  %107 = extractelement <2 x i32> %106, i64 0
  %108 = extractelement <2 x i32> %106, i64 1
  %109 = icmp eq i32 %107, %108
  br i1 %109, label %153, label %110

110:                                              ; preds = %83
  %111 = sext i32 %107 to i64
  %112 = getelementptr inbounds [96 x i8], ptr @dist, i64 %111
  %113 = sext i32 %108 to i64
  %114 = getelementptr inbounds [4 x i8], ptr %112, i64 %113
  %115 = load i32, ptr %114, align 4, !tbaa !15
  %116 = icmp sgt i32 %115, 7
  br i1 %116, label %153, label %117

117:                                              ; preds = %110
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(192) @memo, i8 -1, i64 192, i1 false), !tbaa !16
  store i32 0, ptr @expcnt, align 4, !tbaa !15
  %118 = tail call fastcc range(i32 -128, 128) i32 @fdfs(i32 noundef %107, i32 noundef %108, i32 noundef 0)
  %119 = load i32, ptr @expcnt, align 4, !tbaa !15
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(192) @memo, i8 -1, i64 192, i1 false), !tbaa !16
  store i32 0, ptr @expcnt, align 4, !tbaa !15
  %120 = tail call fastcc range(i32 -128, 128) i32 @fdfs(i32 noundef %107, i32 noundef %108, i32 noundef 1)
  %121 = load i32, ptr @expcnt, align 4, !tbaa !15
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(192) @memo, i8 -1, i64 192, i1 false), !tbaa !16
  store i32 0, ptr @expcnt, align 4, !tbaa !15
  %122 = tail call fastcc range(i32 -128, 128) i32 @fdfs(i32 noundef %107, i32 noundef %108, i32 noundef 2)
  %123 = load i32, ptr @expcnt, align 4, !tbaa !15
  %124 = icmp ne i32 %118, 0
  %125 = icmp ne i32 %120, 0
  %126 = select i1 %124, i1 %125, i1 false
  %127 = icmp ne i32 %122, 0
  %128 = select i1 %126, i1 %127, i1 false
  br i1 %128, label %129, label %153

129:                                              ; preds = %117
  %130 = icmp slt i32 %84, 2048
  br i1 %130, label %131, label %140

131:                                              ; preds = %129
  %132 = sitofp i32 %119 to double
  %133 = sext i32 %84 to i64
  %134 = getelementptr inbounds [8 x i8], ptr %1, i64 %133
  store double %132, ptr %134, align 8, !tbaa !17
  %135 = sitofp i32 %121 to double
  %136 = getelementptr inbounds [8 x i8], ptr %2, i64 %133
  store double %135, ptr %136, align 8, !tbaa !17
  %137 = sitofp i32 %123 to double
  %138 = getelementptr inbounds [8 x i8], ptr %3, i64 %133
  store double %137, ptr %138, align 8, !tbaa !17
  %139 = add nsw i32 %84, 1
  br label %140

140:                                              ; preds = %131, %129
  %141 = phi i32 [ %139, %131 ], [ %84, %129 ]
  %142 = icmp slt i32 %85, 4090
  br i1 %142, label %143, label %153

143:                                              ; preds = %140
  %144 = getelementptr inbounds [4 x i8], ptr @mdeg, i64 %111
  %145 = load i32, ptr %144, align 4, !tbaa !15
  %146 = sitofp i32 %145 to double
  %147 = sext i32 %85 to i64
  %148 = getelementptr inbounds [8 x i8], ptr %4, i64 %147
  store double %146, ptr %148, align 8, !tbaa !17
  %149 = sitofp i32 %121 to double
  %150 = fneg double %149
  %151 = getelementptr inbounds [8 x i8], ptr %5, i64 %147
  store double %150, ptr %151, align 8, !tbaa !17
  %152 = add nsw i32 %85, 1
  br label %153

153:                                              ; preds = %117, %143, %140, %83, %110
  %154 = phi i32 [ %85, %83 ], [ %85, %110 ], [ %85, %117 ], [ %152, %143 ], [ %85, %140 ]
  %155 = phi i32 [ %84, %83 ], [ %84, %110 ], [ %84, %117 ], [ %141, %143 ], [ %141, %140 ]
  %156 = add nuw nsw i32 %86, 1
  %157 = icmp eq i32 %156, 40
  br i1 %157, label %80, label %83, !llvm.loop !19

158:                                              ; preds = %179
  %159 = icmp eq i64 %11, 0
  br i1 %159, label %175, label %160

160:                                              ; preds = %158, %9
  %161 = phi i64 [ 0, %9 ], [ %205, %158 ]
  %162 = phi double [ 0.000000e+00, %9 ], [ %204, %158 ]
  %163 = phi <2 x double> [ zeroinitializer, %9 ], [ %201, %158 ]
  %164 = trunc i32 %155 to i1
  tail call void @llvm.assume(i1 %164)
  %165 = getelementptr inbounds nuw [8 x i8], ptr %1, i64 %161
  %166 = load double, ptr %165, align 8, !tbaa !17
  %167 = getelementptr inbounds nuw [8 x i8], ptr %2, i64 %161
  %168 = load double, ptr %167, align 8, !tbaa !17
  %169 = insertelement <2 x double> poison, double %166, i64 0
  %170 = insertelement <2 x double> %169, double %168, i64 1
  %171 = fadd <2 x double> %163, %170
  %172 = getelementptr inbounds nuw [8 x i8], ptr %3, i64 %161
  %173 = load double, ptr %172, align 8, !tbaa !17
  %174 = fadd double %162, %173
  br label %175

175:                                              ; preds = %160, %158, %7
  %176 = phi double [ 0.000000e+00, %7 ], [ %204, %158 ], [ %174, %160 ]
  %177 = phi <2 x double> [ zeroinitializer, %7 ], [ %201, %158 ], [ %171, %160 ]
  %178 = icmp sgt i32 %154, 2
  br i1 %178, label %208, label %339

179:                                              ; preds = %179, %13
  %180 = phi i64 [ 0, %13 ], [ %205, %179 ]
  %181 = phi double [ 0.000000e+00, %13 ], [ %204, %179 ]
  %182 = phi <2 x double> [ zeroinitializer, %13 ], [ %201, %179 ]
  %183 = phi i64 [ 0, %13 ], [ %206, %179 ]
  %184 = getelementptr inbounds nuw [8 x i8], ptr %1, i64 %180
  %185 = load double, ptr %184, align 16, !tbaa !17
  %186 = getelementptr inbounds nuw [8 x i8], ptr %2, i64 %180
  %187 = load double, ptr %186, align 16, !tbaa !17
  %188 = insertelement <2 x double> poison, double %185, i64 0
  %189 = insertelement <2 x double> %188, double %187, i64 1
  %190 = fadd <2 x double> %182, %189
  %191 = getelementptr inbounds nuw [8 x i8], ptr %3, i64 %180
  %192 = load double, ptr %191, align 16, !tbaa !17
  %193 = fadd double %181, %192
  %194 = or disjoint i64 %180, 1
  %195 = getelementptr inbounds nuw [8 x i8], ptr %1, i64 %194
  %196 = load double, ptr %195, align 8, !tbaa !17
  %197 = getelementptr inbounds nuw [8 x i8], ptr %2, i64 %194
  %198 = load double, ptr %197, align 8, !tbaa !17
  %199 = insertelement <2 x double> poison, double %196, i64 0
  %200 = insertelement <2 x double> %199, double %198, i64 1
  %201 = fadd <2 x double> %190, %200
  %202 = getelementptr inbounds nuw [8 x i8], ptr %3, i64 %194
  %203 = load double, ptr %202, align 8, !tbaa !17
  %204 = fadd double %193, %203
  %205 = add nuw nsw i64 %180, 2
  %206 = add i64 %183, 2
  %207 = icmp eq i64 %206, %14
  br i1 %207, label %158, label %179, !llvm.loop !20

208:                                              ; preds = %175
  %209 = zext nneg i32 %154 to i64
  %210 = and i64 %209, 3
  %211 = icmp eq i32 %154, 3
  br i1 %211, label %216, label %212

212:                                              ; preds = %208
  %213 = and i64 %209, 2147483644
  br label %242

214:                                              ; preds = %242
  %215 = icmp eq i64 %210, 0
  br i1 %215, label %234, label %216

216:                                              ; preds = %214, %208
  %217 = phi i64 [ 0, %208 ], [ %277, %214 ]
  %218 = phi <2 x double> [ zeroinitializer, %208 ], [ %276, %214 ]
  %219 = icmp ne i64 %210, 0
  tail call void @llvm.assume(i1 %219)
  br label %220

220:                                              ; preds = %220, %216
  %221 = phi i64 [ %217, %216 ], [ %231, %220 ]
  %222 = phi <2 x double> [ %218, %216 ], [ %230, %220 ]
  %223 = phi i64 [ 0, %216 ], [ %232, %220 ]
  %224 = getelementptr inbounds nuw [8 x i8], ptr %4, i64 %221
  %225 = load double, ptr %224, align 8, !tbaa !17
  %226 = getelementptr inbounds nuw [8 x i8], ptr %5, i64 %221
  %227 = load double, ptr %226, align 8, !tbaa !17
  %228 = insertelement <2 x double> poison, double %227, i64 0
  %229 = insertelement <2 x double> %228, double %225, i64 1
  %230 = fadd <2 x double> %222, %229
  %231 = add nuw nsw i64 %221, 1
  %232 = add i64 %223, 1
  %233 = icmp eq i64 %232, %210
  br i1 %233, label %234, label %220, !llvm.loop !21

234:                                              ; preds = %220, %214
  %235 = phi <2 x double> [ %276, %214 ], [ %230, %220 ]
  %236 = uitofp nneg i32 %154 to double
  %237 = insertelement <2 x double> poison, double %236, i64 0
  %238 = shufflevector <2 x double> %237, <2 x double> poison, <2 x i32> zeroinitializer
  %239 = fdiv <2 x double> %235, %238
  %240 = and i64 %209, 1
  %241 = and i64 %209, 2147483646
  br label %302

242:                                              ; preds = %242, %212
  %243 = phi i64 [ 0, %212 ], [ %277, %242 ]
  %244 = phi <2 x double> [ zeroinitializer, %212 ], [ %276, %242 ]
  %245 = phi i64 [ 0, %212 ], [ %278, %242 ]
  %246 = getelementptr inbounds nuw [8 x i8], ptr %4, i64 %243
  %247 = load double, ptr %246, align 16, !tbaa !17
  %248 = getelementptr inbounds nuw [8 x i8], ptr %5, i64 %243
  %249 = load double, ptr %248, align 16, !tbaa !17
  %250 = insertelement <2 x double> poison, double %249, i64 0
  %251 = insertelement <2 x double> %250, double %247, i64 1
  %252 = fadd <2 x double> %244, %251
  %253 = or disjoint i64 %243, 1
  %254 = getelementptr inbounds nuw [8 x i8], ptr %4, i64 %253
  %255 = load double, ptr %254, align 8, !tbaa !17
  %256 = getelementptr inbounds nuw [8 x i8], ptr %5, i64 %253
  %257 = load double, ptr %256, align 8, !tbaa !17
  %258 = insertelement <2 x double> poison, double %257, i64 0
  %259 = insertelement <2 x double> %258, double %255, i64 1
  %260 = fadd <2 x double> %252, %259
  %261 = or disjoint i64 %243, 2
  %262 = getelementptr inbounds nuw [8 x i8], ptr %4, i64 %261
  %263 = load double, ptr %262, align 16, !tbaa !17
  %264 = getelementptr inbounds nuw [8 x i8], ptr %5, i64 %261
  %265 = load double, ptr %264, align 16, !tbaa !17
  %266 = insertelement <2 x double> poison, double %265, i64 0
  %267 = insertelement <2 x double> %266, double %263, i64 1
  %268 = fadd <2 x double> %260, %267
  %269 = or disjoint i64 %243, 3
  %270 = getelementptr inbounds nuw [8 x i8], ptr %4, i64 %269
  %271 = load double, ptr %270, align 8, !tbaa !17
  %272 = getelementptr inbounds nuw [8 x i8], ptr %5, i64 %269
  %273 = load double, ptr %272, align 8, !tbaa !17
  %274 = insertelement <2 x double> poison, double %273, i64 0
  %275 = insertelement <2 x double> %274, double %271, i64 1
  %276 = fadd <2 x double> %268, %275
  %277 = add nuw nsw i64 %243, 4
  %278 = add i64 %245, 4
  %279 = icmp eq i64 %278, %213
  br i1 %279, label %214, label %242, !llvm.loop !23

280:                                              ; preds = %302
  %281 = icmp eq i64 %240, 0
  br i1 %281, label %295, label %282

282:                                              ; preds = %280
  %283 = trunc i32 %154 to i1
  tail call void @llvm.assume(i1 %283)
  %284 = getelementptr inbounds nuw [8 x i8], ptr %4, i64 %330
  %285 = load double, ptr %284, align 8, !tbaa !17
  %286 = getelementptr inbounds nuw [8 x i8], ptr %5, i64 %330
  %287 = load double, ptr %286, align 8, !tbaa !17
  %288 = insertelement <2 x double> poison, double %287, i64 0
  %289 = insertelement <2 x double> %288, double %285, i64 1
  %290 = fsub <2 x double> %289, %239
  %291 = extractelement <2 x double> %290, i64 0
  %292 = extractelement <2 x double> %290, i64 1
  %293 = tail call double @llvm.fmuladd.f64(double %292, double %291, double %328)
  %294 = tail call <2 x double> @llvm.fmuladd.v2f64(<2 x double> %290, <2 x double> %290, <2 x double> %329)
  br label %295

295:                                              ; preds = %280, %282
  %296 = phi double [ %328, %280 ], [ %293, %282 ]
  %297 = phi <2 x double> [ %329, %280 ], [ %294, %282 ]
  %298 = fcmp ole <2 x double> %297, zeroinitializer
  %299 = extractelement <2 x i1> %298, i64 0
  %300 = extractelement <2 x i1> %298, i64 1
  %301 = select i1 %300, i1 true, i1 %299
  br i1 %301, label %339, label %333

302:                                              ; preds = %302, %234
  %303 = phi i64 [ 0, %234 ], [ %330, %302 ]
  %304 = phi double [ 0.000000e+00, %234 ], [ %328, %302 ]
  %305 = phi <2 x double> [ zeroinitializer, %234 ], [ %329, %302 ]
  %306 = phi i64 [ 0, %234 ], [ %331, %302 ]
  %307 = getelementptr inbounds nuw [8 x i8], ptr %4, i64 %303
  %308 = load double, ptr %307, align 16, !tbaa !17
  %309 = getelementptr inbounds nuw [8 x i8], ptr %5, i64 %303
  %310 = load double, ptr %309, align 16, !tbaa !17
  %311 = insertelement <2 x double> poison, double %310, i64 0
  %312 = insertelement <2 x double> %311, double %308, i64 1
  %313 = fsub <2 x double> %312, %239
  %314 = extractelement <2 x double> %313, i64 0
  %315 = extractelement <2 x double> %313, i64 1
  %316 = tail call double @llvm.fmuladd.f64(double %315, double %314, double %304)
  %317 = tail call <2 x double> @llvm.fmuladd.v2f64(<2 x double> %313, <2 x double> %313, <2 x double> %305)
  %318 = or disjoint i64 %303, 1
  %319 = getelementptr inbounds nuw [8 x i8], ptr %4, i64 %318
  %320 = load double, ptr %319, align 8, !tbaa !17
  %321 = getelementptr inbounds nuw [8 x i8], ptr %5, i64 %318
  %322 = load double, ptr %321, align 8, !tbaa !17
  %323 = insertelement <2 x double> poison, double %322, i64 0
  %324 = insertelement <2 x double> %323, double %320, i64 1
  %325 = fsub <2 x double> %324, %239
  %326 = extractelement <2 x double> %325, i64 0
  %327 = extractelement <2 x double> %325, i64 1
  %328 = tail call double @llvm.fmuladd.f64(double %327, double %326, double %316)
  %329 = tail call <2 x double> @llvm.fmuladd.v2f64(<2 x double> %325, <2 x double> %325, <2 x double> %317)
  %330 = add nuw nsw i64 %303, 2
  %331 = add i64 %306, 2
  %332 = icmp eq i64 %331, %241
  br i1 %332, label %280, label %302, !llvm.loop !24

333:                                              ; preds = %295
  %334 = shufflevector <2 x double> %297, <2 x double> poison, <2 x i32> <i32 1, i32 poison>
  %335 = fmul <2 x double> %334, %297
  %336 = extractelement <2 x double> %335, i64 0
  %337 = tail call double @sqrt(double noundef %336) #12
  %338 = fdiv double %296, %337
  br label %339

339:                                              ; preds = %333, %295, %175
  %340 = phi double [ 0.000000e+00, %175 ], [ %338, %333 ], [ 0.000000e+00, %295 ]
  call void @llvm.lifetime.start.p0(ptr nonnull %6) #12
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(16384) %6, i8 0, i64 16384, i1 false)
  br label %366

341:                                              ; preds = %430
  %342 = sitofp i32 %155 to double
  %343 = fdiv double %176, %342
  %344 = insertelement <2 x double> poison, double %342, i64 0
  %345 = shufflevector <2 x double> %344, <2 x double> poison, <2 x i32> zeroinitializer
  %346 = fdiv <2 x double> %177, %345
  %347 = extractelement <2 x double> %346, i64 0
  %348 = extractelement <2 x double> %346, i64 1
  %349 = shufflevector <2 x double> %346, <2 x double> poison, <2 x i32> zeroinitializer
  %350 = insertelement <2 x double> %346, double %343, i64 0
  %351 = fsub <2 x double> %349, %350
  %352 = fmul <2 x double> %351, splat (double 1.000000e+02)
  %353 = fdiv <2 x double> %352, %349
  %354 = extractelement <2 x double> %353, i64 0
  %355 = extractelement <2 x double> %353, i64 1
  %356 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str, i32 noundef %155, double noundef %347, double noundef %348, double noundef %343, double noundef %355, double noundef %354, double noundef %340, i32 noundef %451)
  %357 = fcmp ult double %355, 1.500000e+01
  %358 = tail call double @llvm.fabs.f64(double %340)
  %359 = fcmp ult double %358, 3.000000e-01
  %360 = select i1 %357, i1 true, i1 %359
  %361 = icmp slt i32 %451, 13
  %362 = select i1 %360, i1 true, i1 %361
  %363 = select i1 %362, ptr @.str.3, ptr @.str.2
  %364 = tail call i32 @puts(ptr nonnull dereferenceable(1) %363)
  %365 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.4, double noundef %355, double noundef %354)
  call void @llvm.lifetime.end.p0(ptr nonnull %6) #12
  call void @llvm.lifetime.end.p0(ptr nonnull %5) #12
  call void @llvm.lifetime.end.p0(ptr nonnull %4) #12
  call void @llvm.lifetime.end.p0(ptr nonnull %3) #12
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #12
  call void @llvm.lifetime.end.p0(ptr nonnull %1) #12
  ret i32 0

366:                                              ; preds = %339, %430
  %367 = phi i64 [ 0, %339 ], [ %431, %430 ]
  %368 = phi i32 [ 0, %339 ], [ %451, %430 ]
  %369 = mul nuw nsw i64 %367, 37
  %370 = add nuw nsw i64 %369, 88172645463325252
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(192) @adj, i8 0, i64 192, i1 false)
  br label %402

371:                                              ; preds = %427, %402
  %372 = phi i64 [ %405, %402 ], [ %418, %427 ]
  %373 = add nuw nsw i64 %404, 1
  %374 = icmp eq i64 %406, 24
  br i1 %374, label %375, label %402, !llvm.loop !9

375:                                              ; preds = %371
  %376 = load <2 x i64>, ptr @adj, align 16, !tbaa !11
  %377 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 16), align 16, !tbaa !11
  %378 = or <2 x i64> %376, <i64 2, i64 4>
  %379 = or <2 x i64> %377, <i64 8, i64 16>
  store <2 x i64> %378, ptr @adj, align 16, !tbaa !11
  store <2 x i64> %379, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 16), align 16, !tbaa !11
  %380 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 32), align 16, !tbaa !11
  %381 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 48), align 16, !tbaa !11
  %382 = or <2 x i64> %380, <i64 32, i64 64>
  %383 = or <2 x i64> %381, <i64 128, i64 256>
  store <2 x i64> %382, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 32), align 16, !tbaa !11
  store <2 x i64> %383, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 48), align 16, !tbaa !11
  %384 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 64), align 16, !tbaa !11
  %385 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 80), align 16, !tbaa !11
  %386 = or <2 x i64> %384, <i64 512, i64 1024>
  %387 = or <2 x i64> %385, <i64 2048, i64 4096>
  store <2 x i64> %386, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 64), align 16, !tbaa !11
  store <2 x i64> %387, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 80), align 16, !tbaa !11
  %388 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 96), align 16, !tbaa !11
  %389 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 112), align 16, !tbaa !11
  %390 = or <2 x i64> %388, <i64 8192, i64 16384>
  %391 = or <2 x i64> %389, <i64 32768, i64 65536>
  store <2 x i64> %390, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 96), align 16, !tbaa !11
  store <2 x i64> %391, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 112), align 16, !tbaa !11
  %392 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 128), align 16, !tbaa !11
  %393 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 144), align 16, !tbaa !11
  %394 = or <2 x i64> %392, <i64 131072, i64 262144>
  %395 = or <2 x i64> %393, <i64 524288, i64 1048576>
  store <2 x i64> %394, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 128), align 16, !tbaa !11
  store <2 x i64> %395, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 144), align 16, !tbaa !11
  %396 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 160), align 16, !tbaa !11
  %397 = or i64 %396, 2097152
  store i64 %397, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 160), align 16, !tbaa !11
  %398 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 168), align 8, !tbaa !11
  %399 = or i64 %398, 4194304
  store i64 %399, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 168), align 8, !tbaa !11
  %400 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 176), align 16, !tbaa !11
  %401 = or i64 %400, 8388608
  store i64 %401, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 176), align 16, !tbaa !11
  tail call fastcc void @prep()
  br label %433

402:                                              ; preds = %371, %366
  %403 = phi i64 [ 0, %366 ], [ %406, %371 ]
  %404 = phi i64 [ 1, %366 ], [ %373, %371 ]
  %405 = phi i64 [ %370, %366 ], [ %372, %371 ]
  %406 = add nuw nsw i64 %403, 1
  %407 = icmp samesign ult i64 %403, 23
  br i1 %407, label %408, label %371

408:                                              ; preds = %402
  %409 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %403
  br label %410

410:                                              ; preds = %427, %408
  %411 = phi i64 [ %404, %408 ], [ %428, %427 ]
  %412 = phi i64 [ %405, %408 ], [ %418, %427 ]
  %413 = shl i64 %412, 13
  %414 = xor i64 %413, %412
  %415 = lshr i64 %414, 7
  %416 = xor i64 %415, %414
  %417 = shl i64 %416, 17
  %418 = xor i64 %417, %416
  %419 = lshr i64 %418, 11
  %420 = uitofp nneg i64 %419 to double
  %421 = fmul nnan double %420, f0x3CA0000000000000
  %422 = fcmp olt double %421, 1.800000e-01
  br i1 %422, label %423, label %427

423:                                              ; preds = %410
  %424 = shl nuw nsw i64 1, %411
  %425 = load i64, ptr %409, align 8, !tbaa !11
  %426 = or i64 %425, %424
  store i64 %426, ptr %409, align 8, !tbaa !11
  br label %427

427:                                              ; preds = %423, %410
  %428 = add nuw nsw i64 %411, 1
  %429 = icmp eq i64 %428, 24
  br i1 %429, label %371, label %410, !llvm.loop !13

430:                                              ; preds = %433
  %431 = add nuw nsw i64 %367, 1
  %432 = icmp eq i64 %431, 5
  br i1 %432, label %341, label %366, !llvm.loop !25

433:                                              ; preds = %375, %433
  %434 = phi i64 [ 0, %375 ], [ %453, %433 ]
  %435 = phi i32 [ %368, %375 ], [ %451, %433 ]
  %436 = getelementptr inbounds nuw [4 x i8], ptr @mdeg, i64 %434
  %437 = load i32, ptr %436, align 4, !tbaa !15
  %438 = shl i32 %437, 3
  %439 = and i32 %438, 56
  %440 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %434
  %441 = load i64, ptr %440, align 8, !tbaa !11
  %442 = tail call range(i64 0, 65) i64 @llvm.ctpop.i64(i64 %441)
  %443 = trunc nuw nsw i64 %442 to i32
  %444 = and i32 %443, 7
  %445 = or disjoint i32 %444, %439
  %446 = zext nneg i32 %445 to i64
  %447 = getelementptr inbounds nuw [4 x i8], ptr %6, i64 %446
  %448 = load i32, ptr %447, align 4, !tbaa !15
  %449 = icmp eq i32 %448, 0
  %450 = zext i1 %449 to i32
  %451 = add nsw i32 %435, %450
  %452 = add nsw i32 %448, 1
  store i32 %452, ptr %447, align 4, !tbaa !15
  %453 = add nuw nsw i64 %434, 1
  %454 = icmp eq i64 %453, 24
  br i1 %454, label %430, label %433, !llvm.loop !26
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: nofree norecurse nosync nounwind sspstrong memory(readwrite, argmem: none, inaccessiblemem: none, target_mem: none) uwtable
define internal fastcc void @prep() unnamed_addr #2 {
  br label %1

1:                                                ; preds = %0, %18
  %2 = phi i64 [ 0, %0 ], [ %21, %18 ]
  %3 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %2
  %4 = load i64, ptr %3, align 8, !tbaa !11
  %5 = icmp eq i64 %4, 0
  br i1 %5, label %18, label %6

6:                                                ; preds = %1, %6
  %7 = phi i64 [ %14, %6 ], [ 0, %1 ]
  %8 = phi i64 [ %11, %6 ], [ %4, %1 ]
  %9 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %8, i1 true)
  %10 = add i64 %8, -1
  %11 = and i64 %10, %8
  %12 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %9
  %13 = load i64, ptr %12, align 8, !tbaa !11
  %14 = or i64 %13, %7
  %15 = icmp eq i64 %11, 0
  br i1 %15, label %16, label %6, !llvm.loop !27

16:                                               ; preds = %6
  %17 = or i64 %14, %4
  br label %18

18:                                               ; preds = %16, %1
  %19 = phi i64 [ 0, %1 ], [ %17, %16 ]
  %20 = getelementptr inbounds nuw [8 x i8], ptr @adj2, i64 %2
  store i64 %19, ptr %20, align 8, !tbaa !11
  %21 = add nuw nsw i64 %2, 1
  %22 = icmp eq i64 %21, 24
  br i1 %22, label %23, label %1, !llvm.loop !28

23:                                               ; preds = %18, %23
  %24 = phi i64 [ %34, %23 ], [ 0, %18 ]
  %25 = getelementptr inbounds nuw [8 x i8], ptr @adj2, i64 %24
  %26 = load <2 x i64>, ptr %25, align 16, !tbaa !11
  %27 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %24
  %28 = load <2 x i64>, ptr %27, align 16, !tbaa !11
  %29 = xor <2 x i64> %28, splat (i64 -1)
  %30 = and <2 x i64> %26, %29
  %31 = tail call range(i64 0, 65) <2 x i64> @llvm.ctpop.v2i64(<2 x i64> %30)
  %32 = trunc nuw nsw <2 x i64> %31 to <2 x i32>
  %33 = getelementptr inbounds nuw [4 x i8], ptr @mdeg, i64 %24
  store <2 x i32> %32, ptr %33, align 8, !tbaa !15
  %34 = add nuw i64 %24, 2
  %35 = icmp eq i64 %34, 24
  br i1 %35, label %36, label %23, !llvm.loop !29

36:                                               ; preds = %23, %40
  %37 = phi i64 [ %41, %40 ], [ 0, %23 ]
  %38 = getelementptr inbounds nuw [96 x i8], ptr @dist, i64 %37
  %39 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %37
  br label %43

40:                                               ; preds = %63
  %41 = add nuw nsw i64 %37, 1
  %42 = icmp eq i64 %41, 24
  br i1 %42, label %68, label %36, !llvm.loop !32

43:                                               ; preds = %63, %36
  %44 = phi i64 [ 0, %36 ], [ %66, %63 ]
  %45 = icmp eq i64 %37, %44
  br i1 %45, label %52, label %46

46:                                               ; preds = %43
  %47 = load i64, ptr %39, align 8, !tbaa !11
  %48 = shl nuw nsw i64 1, %44
  %49 = and i64 %47, %48
  %50 = icmp eq i64 %49, 0
  %51 = select i1 %50, i32 1000, i32 1
  br label %52

52:                                               ; preds = %43, %46
  %53 = phi i32 [ %51, %46 ], [ 0, %43 ]
  %54 = getelementptr inbounds nuw [4 x i8], ptr %38, i64 %44
  store i32 %53, ptr %54, align 8, !tbaa !15
  %55 = or disjoint i64 %44, 1
  %56 = icmp eq i64 %37, %55
  br i1 %56, label %63, label %57

57:                                               ; preds = %52
  %58 = load i64, ptr %39, align 8, !tbaa !11
  %59 = shl nuw nsw i64 2, %44
  %60 = and i64 %58, %59
  %61 = icmp eq i64 %60, 0
  %62 = select i1 %61, i32 1000, i32 1
  br label %63

63:                                               ; preds = %57, %52
  %64 = phi i32 [ %62, %57 ], [ 0, %52 ]
  %65 = getelementptr inbounds nuw [4 x i8], ptr %38, i64 %55
  store i32 %64, ptr %65, align 4, !tbaa !15
  %66 = add nuw nsw i64 %44, 2
  %67 = icmp eq i64 %66, 24
  br i1 %67, label %40, label %43, !llvm.loop !33

68:                                               ; preds = %40, %74
  %69 = phi i32 [ %75, %74 ], [ 0, %40 ]
  br label %71

70:                                               ; preds = %74
  ret void

71:                                               ; preds = %68, %77
  %72 = phi i64 [ 0, %68 ], [ %78, %77 ]
  %73 = getelementptr inbounds nuw [96 x i8], ptr @dist, i64 %72
  br label %80

74:                                               ; preds = %77
  %75 = add nuw nsw i32 %69, 1
  %76 = icmp eq i32 %75, 6
  br i1 %76, label %70, label %68, !llvm.loop !34

77:                                               ; preds = %110
  %78 = add nuw nsw i64 %72, 1
  %79 = icmp eq i64 %78, 24
  br i1 %79, label %74, label %71, !llvm.loop !35

80:                                               ; preds = %71, %110
  %81 = phi i64 [ 0, %71 ], [ %111, %110 ]
  %82 = getelementptr inbounds nuw [4 x i8], ptr %73, i64 %81
  %83 = load i32, ptr %82, align 4, !tbaa !15
  %84 = icmp sgt i32 %83, 999
  br i1 %84, label %110, label %85

85:                                               ; preds = %80
  %86 = getelementptr inbounds nuw [96 x i8], ptr @dist, i64 %81
  br label %87

87:                                               ; preds = %107, %85
  %88 = phi i64 [ 0, %85 ], [ %108, %107 ]
  %89 = load i32, ptr %82, align 4, !tbaa !15
  %90 = getelementptr inbounds nuw [4 x i8], ptr %86, i64 %88
  %91 = load i32, ptr %90, align 8, !tbaa !15
  %92 = add nsw i32 %91, %89
  %93 = getelementptr inbounds nuw [4 x i8], ptr %73, i64 %88
  %94 = load i32, ptr %93, align 8, !tbaa !15
  %95 = icmp slt i32 %92, %94
  br i1 %95, label %96, label %97

96:                                               ; preds = %87
  store i32 %92, ptr %93, align 8, !tbaa !15
  br label %97

97:                                               ; preds = %96, %87
  %98 = or disjoint i64 %88, 1
  %99 = load i32, ptr %82, align 4, !tbaa !15
  %100 = getelementptr inbounds nuw [4 x i8], ptr %86, i64 %98
  %101 = load i32, ptr %100, align 4, !tbaa !15
  %102 = add nsw i32 %101, %99
  %103 = getelementptr inbounds nuw [4 x i8], ptr %73, i64 %98
  %104 = load i32, ptr %103, align 4, !tbaa !15
  %105 = icmp slt i32 %102, %104
  br i1 %105, label %106, label %107

106:                                              ; preds = %97
  store i32 %102, ptr %103, align 4, !tbaa !15
  br label %107

107:                                              ; preds = %106, %97
  %108 = add nuw nsw i64 %88, 2
  %109 = icmp eq i64 %108, 24
  br i1 %109, label %110, label %87, !llvm.loop !36

110:                                              ; preds = %107, %80
  %111 = add nuw nsw i64 %81, 1
  %112 = icmp eq i64 %111, 24
  br i1 %112, label %77, label %80, !llvm.loop !37
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #3

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.ctpop.i64(i64) #4

; Function Attrs: nofree nounwind
declare noundef i32 @printf(ptr noundef readonly captures(none), ...) local_unnamed_addr #5

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fabs.f64(double) #4

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.cttz.i64(i64, i1 immarg) #6

; Function Attrs: nofree nosync nounwind sspstrong memory(readwrite, argmem: none, inaccessiblemem: none, target_mem: none) uwtable
define internal fastcc range(i32 -128, 128) i32 @fdfs(i32 noundef %0, i32 noundef %1, i32 noundef range(i32 0, 3) %2) unnamed_addr #7 {
  %4 = icmp eq i32 %0, 7
  br i1 %4, label %55, label %5

5:                                                ; preds = %3
  %6 = icmp slt i32 %1, 1
  br i1 %6, label %55, label %7

7:                                                ; preds = %5
  %8 = sext i32 %0 to i64
  %9 = getelementptr inbounds [8 x i8], ptr @memo, i64 %8
  %10 = zext nneg i32 %1 to i64
  %11 = getelementptr inbounds nuw i8, ptr %9, i64 %10
  %12 = load i8, ptr %11, align 1, !tbaa !16
  %13 = icmp eq i8 %12, -1
  br i1 %13, label %16, label %14

14:                                               ; preds = %7
  %15 = sext i8 %12 to i32
  br label %55

16:                                               ; preds = %7
  %17 = load i32, ptr @expcnt, align 4, !tbaa !15
  %18 = add nsw i32 %17, 1
  store i32 %18, ptr @expcnt, align 4, !tbaa !15
  %19 = getelementptr inbounds [8 x i8], ptr @adj, i64 %8
  %20 = load i64, ptr %19, align 8, !tbaa !11
  %21 = add nsw i32 %1, -1
  br label %22

22:                                               ; preds = %25, %16
  %23 = phi i64 [ %20, %16 ], [ %29, %25 ]
  %24 = icmp eq i64 %23, 0
  br i1 %24, label %33, label %25

25:                                               ; preds = %22
  %26 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %23, i1 true)
  %27 = trunc nuw nsw i64 %26 to i32
  %28 = add i64 %23, -1
  %29 = and i64 %28, %23
  %30 = tail call fastcc i32 @fdfs(i32 noundef %27, i32 noundef %21, i32 noundef %2)
  %31 = icmp eq i32 %30, 0
  br i1 %31, label %22, label %32

32:                                               ; preds = %25
  store i8 1, ptr %11, align 1, !tbaa !16
  br label %55, !llvm.loop !38

33:                                               ; preds = %22
  %34 = icmp eq i32 %2, 0
  br i1 %34, label %54, label %35

35:                                               ; preds = %33
  %36 = getelementptr inbounds [8 x i8], ptr @adj2, i64 %8
  %37 = load i64, ptr %36, align 8, !tbaa !11
  %38 = xor i64 %20, -1
  %39 = and i64 %37, %38
  %40 = icmp eq i32 %2, 2
  %41 = select i1 %40, i32 -1, i32 -2
  %42 = add nsw i32 %41, %1
  br label %43

43:                                               ; preds = %46, %35
  %44 = phi i64 [ %39, %35 ], [ %50, %46 ]
  %45 = icmp eq i64 %44, 0
  br i1 %45, label %54, label %46

46:                                               ; preds = %43
  %47 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %44, i1 true)
  %48 = trunc nuw nsw i64 %47 to i32
  %49 = add i64 %44, -1
  %50 = and i64 %49, %44
  %51 = tail call fastcc i32 @fdfs(i32 noundef %48, i32 noundef %42, i32 noundef %2)
  %52 = icmp eq i32 %51, 0
  br i1 %52, label %43, label %53

53:                                               ; preds = %46
  store i8 1, ptr %11, align 1, !tbaa !16
  br label %55

54:                                               ; preds = %43, %33
  store i8 0, ptr %11, align 1, !tbaa !16
  br label %55

55:                                               ; preds = %53, %32, %54, %5, %3, %14
  %56 = phi i32 [ 0, %5 ], [ 1, %3 ], [ %15, %14 ], [ 1, %32 ], [ 0, %54 ], [ 1, %53 ]
  ret i32 %56
}

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #4

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(errnomem: write)
declare double @sqrt(double noundef) local_unnamed_addr #8

; Function Attrs: nofree nounwind
declare noundef i32 @puts(ptr noundef readonly captures(none)) local_unnamed_addr #9

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <2 x double> @llvm.fmuladd.v2f64(<2 x double>, <2 x double>, <2 x double>) #10

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write)
declare void @llvm.assume(i1 noundef) #11

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <2 x i64> @llvm.ctpop.v2i64(<2 x i64>) #10

attributes #0 = { nofree nounwind sspstrong uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nofree norecurse nosync nounwind sspstrong memory(readwrite, argmem: none, inaccessiblemem: none, target_mem: none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #4 = { mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #5 = { nofree nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #6 = { mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #7 = { nofree nosync nounwind sspstrong memory(readwrite, argmem: none, inaccessiblemem: none, target_mem: none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #8 = { mustprogress nocallback nofree nosync nounwind willreturn memory(errnomem: write) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #9 = { nofree nounwind }
attributes #10 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #11 = { nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write) }
attributes #12 = { nounwind }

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
!9 = distinct !{!9, !10}
!10 = !{!"llvm.loop.mustprogress"}
!11 = !{!12, !12, i64 0}
!12 = !{!"long", !7, i64 0}
!13 = distinct !{!13, !10}
!14 = distinct !{!14, !10}
!15 = !{!6, !6, i64 0}
!16 = !{!7, !7, i64 0}
!17 = !{!18, !18, i64 0}
!18 = !{!"double", !7, i64 0}
!19 = distinct !{!19, !10}
!20 = distinct !{!20, !10}
!21 = distinct !{!21, !22}
!22 = !{!"llvm.loop.unroll.disable"}
!23 = distinct !{!23, !10}
!24 = distinct !{!24, !10}
!25 = distinct !{!25, !10}
!26 = distinct !{!26, !10}
!27 = distinct !{!27, !10}
!28 = distinct !{!28, !10}
!29 = distinct !{!29, !10, !30, !31}
!30 = !{!"llvm.loop.isvectorized", i32 1}
!31 = !{!"llvm.loop.unroll.runtime.disable"}
!32 = distinct !{!32, !10}
!33 = distinct !{!33, !10}
!34 = distinct !{!34, !10}
!35 = distinct !{!35, !10}
!36 = distinct !{!36, !10, !30}
!37 = distinct !{!37, !10}
!38 = distinct !{!38, !10}
