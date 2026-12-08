; ModuleID = 'src/integral2.c'
source_filename = "src/integral2.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@.str = private unnamed_addr constant [6 x i8] c"B_lik\00", align 1
@.str.1 = private unnamed_addr constant [8 x i8] c"C_exact\00", align 1
@.str.2 = private unnamed_addr constant [8 x i8] c"C_sharp\00", align 1
@__const.main.names.rel = private unnamed_addr constant [3 x i32] [i32 trunc (i64 sub (i64 ptrtoint (ptr @.str to i64), i64 ptrtoint (ptr @__const.main.names.rel to i64)) to i32), i32 trunc (i64 sub (i64 ptrtoint (ptr @.str.1 to i64), i64 ptrtoint (ptr @__const.main.names.rel to i64)) to i32), i32 trunc (i64 sub (i64 ptrtoint (ptr @.str.2 to i64), i64 ptrtoint (ptr @__const.main.names.rel to i64)) to i32)], align 4
@.str.3 = private unnamed_addr constant [16 x i8] c"INT2 noise=%d%%\00", align 1
@.str.4 = private unnamed_addr constant [44 x i8] c" | %s conf=%d/%d false=%d q=%.1f brier=%.3f\00", align 1
@.str.5 = private unnamed_addr constant [25 x i8] c" | log10_max_path=%.1f\\n\00", align 1
@.str.6 = private unnamed_addr constant [15 x i8] c"INT2-SUMMARY\\n\00", align 1
@run_arm.C = internal unnamed_addr global [600 x i64] zeroinitializer, align 16
@run_arm.RC = internal unnamed_addr global [600 x [32 x i64]] zeroinitializer, align 16
@run_arm.lw = internal unnamed_addr global [600 x double] zeroinitializer, align 16
@run_arm.asked = internal unnamed_addr global [32 x [32 x i32]] zeroinitializer, align 16
@adj = internal unnamed_addr global [32 x i64] zeroinitializer, align 16
@path_log.cur = internal unnamed_addr global [32 x double] zeroinitializer, align 16
@path_log.nxt = internal unnamed_addr global [32 x double] zeroinitializer, align 16

; Function Attrs: nofree nounwind sspstrong uwtable
define dso_local noundef i32 @main() local_unnamed_addr #0 {
  %1 = alloca [32 x double], align 16
  %2 = alloca [32 x i64], align 16
  %3 = alloca [32 x double], align 16
  br label %6

4:                                                ; preds = %15
  %5 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.6)
  ret i32 0

6:                                                ; preds = %0, %15
  %7 = phi i1 [ true, %0 ], [ false, %15 ]
  %8 = phi i32 [ 0, %0 ], [ 5, %15 ]
  %9 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.3, i32 noundef %8)
  br label %10

10:                                               ; preds = %6, %18
  %11 = phi i64 [ 0, %6 ], [ %29, %18 ]
  %12 = phi double [ 0.000000e+00, %6 ], [ %20, %18 ]
  %13 = icmp eq i64 %11, 0
  %14 = icmp eq i64 %11, 1
  br label %31

15:                                               ; preds = %18
  %16 = fdiv double %20, f0x40026BB1BBB55516
  %17 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, double noundef %16)
  br i1 %7, label %6, label %4, !llvm.loop !9

18:                                               ; preds = %615
  %19 = fcmp ogt double %521, %12
  %20 = select i1 %19, double %521, double %12
  %21 = shl i64 %11, 2
  %22 = call ptr @llvm.load.relative.i64(ptr @__const.main.names.rel, i64 %21)
  %23 = insertelement <2 x double> poison, double %598, i64 0
  %24 = insertelement <2 x double> %23, double %618, i64 1
  %25 = fdiv <2 x double> %24, splat (double 5.000000e+00)
  %26 = extractelement <2 x double> %25, i64 0
  %27 = extractelement <2 x double> %25, i64 1
  %28 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.4, ptr noundef %22, i32 noundef %595, i32 noundef 5, i32 noundef %596, double noundef %26, double noundef %27)
  %29 = add nuw nsw i64 %11, 1
  %30 = icmp eq i64 %29, 3
  br i1 %30, label %15, label %10, !llvm.loop !11

31:                                               ; preds = %10, %615
  %32 = phi i64 [ 0, %10 ], [ %619, %615 ]
  %33 = phi double [ 0.000000e+00, %10 ], [ %521, %615 ]
  %34 = phi double [ 0.000000e+00, %10 ], [ %618, %615 ]
  %35 = phi double [ 0.000000e+00, %10 ], [ %598, %615 ]
  %36 = phi i32 [ 0, %10 ], [ %596, %615 ]
  %37 = phi i32 [ 0, %10 ], [ %595, %615 ]
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(256) @adj, i8 0, i64 256, i1 false)
  %38 = load <2 x i64>, ptr @adj, align 16, !tbaa !12
  %39 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 16), align 16, !tbaa !12
  %40 = or <2 x i64> %38, <i64 2, i64 4>
  %41 = or <2 x i64> %39, <i64 8, i64 16>
  store <2 x i64> %40, ptr @adj, align 16, !tbaa !12
  store <2 x i64> %41, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 16), align 16, !tbaa !12
  %42 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 32), align 16, !tbaa !12
  %43 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 48), align 16, !tbaa !12
  %44 = or <2 x i64> %42, <i64 32, i64 64>
  %45 = or <2 x i64> %43, <i64 128, i64 256>
  store <2 x i64> %44, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 32), align 16, !tbaa !12
  store <2 x i64> %45, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 48), align 16, !tbaa !12
  %46 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 64), align 16, !tbaa !12
  %47 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 80), align 16, !tbaa !12
  %48 = or <2 x i64> %46, <i64 512, i64 1024>
  %49 = or <2 x i64> %47, <i64 2048, i64 4096>
  store <2 x i64> %48, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 64), align 16, !tbaa !12
  store <2 x i64> %49, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 80), align 16, !tbaa !12
  %50 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 96), align 16, !tbaa !12
  %51 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 112), align 16, !tbaa !12
  %52 = or <2 x i64> %50, <i64 8192, i64 16384>
  %53 = or <2 x i64> %51, <i64 32768, i64 65536>
  store <2 x i64> %52, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 96), align 16, !tbaa !12
  store <2 x i64> %53, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 112), align 16, !tbaa !12
  %54 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 128), align 16, !tbaa !12
  %55 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 144), align 16, !tbaa !12
  %56 = or <2 x i64> %54, <i64 131072, i64 262144>
  %57 = or <2 x i64> %55, <i64 524288, i64 1048576>
  store <2 x i64> %56, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 128), align 16, !tbaa !12
  store <2 x i64> %57, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 144), align 16, !tbaa !12
  %58 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 160), align 16, !tbaa !12
  %59 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 176), align 16, !tbaa !12
  %60 = or <2 x i64> %58, <i64 2097152, i64 4194304>
  %61 = or <2 x i64> %59, <i64 8388608, i64 16777216>
  store <2 x i64> %60, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 160), align 16, !tbaa !12
  store <2 x i64> %61, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 176), align 16, !tbaa !12
  %62 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 192), align 16, !tbaa !12
  %63 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 208), align 16, !tbaa !12
  %64 = or <2 x i64> %62, <i64 33554432, i64 67108864>
  %65 = or <2 x i64> %63, <i64 134217728, i64 268435456>
  store <2 x i64> %64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 192), align 16, !tbaa !12
  store <2 x i64> %65, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 208), align 16, !tbaa !12
  %66 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 224), align 16, !tbaa !12
  %67 = or i64 %66, 536870912
  store i64 %67, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 224), align 16, !tbaa !12
  %68 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 232), align 8, !tbaa !12
  %69 = or i64 %68, 1073741824
  store i64 %69, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 232), align 8, !tbaa !12
  %70 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 240), align 16, !tbaa !12
  %71 = or i64 %70, 2147483648
  store i64 %71, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 240), align 16, !tbaa !12
  %72 = mul nuw nsw i64 %32, 1000
  %73 = add nuw nsw i64 %72, 88172645463325252
  br label %74

74:                                               ; preds = %31, %94
  %75 = phi i64 [ %96, %94 ], [ 0, %31 ]
  %76 = phi i64 [ %95, %94 ], [ %73, %31 ]
  %77 = icmp samesign ult i64 %75, 29
  br i1 %77, label %78, label %94

78:                                               ; preds = %74
  %79 = shl i64 %76, 13
  %80 = xor i64 %79, %76
  %81 = lshr i64 %80, 7
  %82 = xor i64 %81, %80
  %83 = shl i64 %82, 17
  %84 = xor i64 %83, %82
  %85 = lshr i64 %84, 11
  %86 = uitofp nneg i64 %85 to double
  %87 = fmul nnan double %86, f0x3CA0000000000000
  %88 = fcmp olt double %87, 5.000000e-01
  br i1 %88, label %89, label %94

89:                                               ; preds = %78
  %90 = shl nuw nsw i64 8, %75
  %91 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %75
  %92 = load i64, ptr %91, align 8, !tbaa !12
  %93 = or i64 %92, %90
  store i64 %93, ptr %91, align 8, !tbaa !12
  br label %94

94:                                               ; preds = %89, %78, %74
  %95 = phi i64 [ %76, %74 ], [ %84, %78 ], [ %84, %89 ]
  %96 = add nuw nsw i64 %75, 1
  %97 = icmp eq i64 %96, 32
  br i1 %97, label %98, label %74, !llvm.loop !14

98:                                               ; preds = %94, %118
  %99 = phi i64 [ %120, %118 ], [ 0, %94 ]
  %100 = phi i64 [ %119, %118 ], [ %95, %94 ]
  %101 = icmp samesign ult i64 %99, 27
  br i1 %101, label %102, label %118

102:                                              ; preds = %98
  %103 = shl i64 %100, 13
  %104 = xor i64 %103, %100
  %105 = lshr i64 %104, 7
  %106 = xor i64 %105, %104
  %107 = shl i64 %106, 17
  %108 = xor i64 %107, %106
  %109 = lshr i64 %108, 11
  %110 = uitofp nneg i64 %109 to double
  %111 = fmul nnan double %110, f0x3CA0000000000000
  %112 = fcmp olt double %111, 5.000000e-01
  br i1 %112, label %113, label %118

113:                                              ; preds = %102
  %114 = shl nuw nsw i64 32, %99
  %115 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %99
  %116 = load i64, ptr %115, align 8, !tbaa !12
  %117 = or i64 %116, %114
  store i64 %117, ptr %115, align 8, !tbaa !12
  br label %118

118:                                              ; preds = %113, %102, %98
  %119 = phi i64 [ %100, %98 ], [ %108, %102 ], [ %108, %113 ]
  %120 = add nuw nsw i64 %99, 1
  %121 = icmp eq i64 %120, 32
  br i1 %121, label %122, label %98, !llvm.loop !15

122:                                              ; preds = %118, %149
  %123 = phi i32 [ %151, %149 ], [ 0, %118 ]
  %124 = phi i64 [ %150, %149 ], [ %119, %118 ]
  %125 = shl i64 %124, 13
  %126 = xor i64 %125, %124
  %127 = lshr i64 %126, 7
  %128 = xor i64 %127, %126
  %129 = shl i64 %128, 17
  %130 = xor i64 %129, %128
  %131 = lshr i64 %130, 11
  %132 = uitofp nneg i64 %131 to double
  %133 = fmul nnan double %132, f0x3CA0000000000000
  %134 = fmul nnan double %133, 3.100000e+01
  %135 = fptosi double %134 to i32
  %136 = shl i64 %130, 13
  %137 = xor i64 %136, %130
  %138 = lshr i64 %137, 7
  %139 = xor i64 %138, %137
  %140 = shl i64 %139, 17
  %141 = xor i64 %140, %139
  call void @llvm.lifetime.start.p0(ptr nonnull %1) #11
  call fastcc void @path_log(i64 noundef 2098176, i32 noundef %135, ptr noundef %1)
  br i1 %7, label %149, label %142

142:                                              ; preds = %122
  %143 = shl i64 %141, 13
  %144 = xor i64 %143, %141
  %145 = lshr i64 %144, 7
  %146 = xor i64 %145, %144
  %147 = shl i64 %146, 17
  %148 = xor i64 %147, %146
  br label %149

149:                                              ; preds = %142, %122
  %150 = phi i64 [ %148, %142 ], [ %141, %122 ]
  call void @llvm.lifetime.end.p0(ptr nonnull %1) #11
  %151 = add nuw nsw i32 %123, 1
  %152 = icmp eq i32 %151, 60
  br i1 %152, label %176, label %122, !llvm.loop !16

153:                                              ; preds = %223
  %154 = trunc nsw i64 %224 to i32
  br label %155

155:                                              ; preds = %176, %153
  %156 = phi i32 [ %179, %176 ], [ %154, %153 ]
  %157 = add nuw nsw i64 %178, 1
  %158 = icmp eq i64 %180, 32
  br i1 %158, label %159, label %176, !llvm.loop !17

159:                                              ; preds = %155
  %160 = icmp sgt i32 %156, 0
  br i1 %160, label %161, label %227

161:                                              ; preds = %159
  %162 = zext nneg i32 %156 to i64
  %163 = icmp ult i32 %156, 4
  br i1 %163, label %174, label %164

164:                                              ; preds = %161
  %165 = and i64 %162, 2147483644
  br label %166

166:                                              ; preds = %166, %164
  %167 = phi i64 [ 0, %164 ], [ %170, %166 ]
  %168 = getelementptr inbounds nuw [8 x i8], ptr @run_arm.lw, i64 %167
  %169 = getelementptr inbounds nuw i8, ptr %168, i64 16
  store <2 x double> splat (double -1.000000e+00), ptr %168, align 16, !tbaa !18
  store <2 x double> splat (double -1.000000e+00), ptr %169, align 16, !tbaa !18
  %170 = add nuw i64 %167, 4
  %171 = icmp eq i64 %170, %165
  br i1 %171, label %172, label %166, !llvm.loop !20

172:                                              ; preds = %166
  %173 = icmp eq i64 %165, %162
  br i1 %173, label %227, label %174

174:                                              ; preds = %161, %172
  %175 = phi i64 [ 0, %161 ], [ %165, %172 ]
  br label %269

176:                                              ; preds = %149, %155
  %177 = phi i64 [ %180, %155 ], [ 0, %149 ]
  %178 = phi i64 [ %157, %155 ], [ 1, %149 ]
  %179 = phi i32 [ %156, %155 ], [ 0, %149 ]
  %180 = add nuw nsw i64 %177, 1
  %181 = icmp samesign ult i64 %177, 31
  br i1 %181, label %182, label %155

182:                                              ; preds = %176
  %183 = shl nuw nsw i64 1, %177
  %184 = sext i32 %179 to i64
  br label %185

185:                                              ; preds = %223, %182
  %186 = phi i64 [ %178, %182 ], [ %225, %223 ]
  %187 = phi i64 [ %184, %182 ], [ %224, %223 ]
  %188 = shl nuw nsw i64 1, %186
  %189 = or i64 %188, %183
  %190 = getelementptr inbounds [8 x i8], ptr @run_arm.C, i64 %187
  store i64 %189, ptr %190, align 8, !tbaa !12
  %191 = getelementptr inbounds [256 x i8], ptr @run_arm.RC, i64 %187
  br label %192

192:                                              ; preds = %219, %185
  %193 = phi i64 [ 0, %185 ], [ %221, %219 ]
  %194 = shl nuw nsw i64 1, %193
  br label %195

195:                                              ; preds = %214, %192
  %196 = phi i64 [ %194, %192 ], [ %216, %214 ]
  %197 = phi i64 [ %194, %192 ], [ %217, %214 ]
  br label %198

198:                                              ; preds = %211, %195
  %199 = phi i64 [ %196, %195 ], [ %203, %211 ]
  %200 = phi i64 [ 0, %195 ], [ %212, %211 ]
  %201 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %199, i1 true)
  %202 = add i64 %199, -1
  %203 = and i64 %202, %199
  %204 = shl nuw i64 1, %201
  %205 = and i64 %204, %189
  %206 = icmp eq i64 %205, 0
  br i1 %206, label %207, label %211, !llvm.loop !23

207:                                              ; preds = %198
  %208 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %201
  %209 = load i64, ptr %208, align 8, !tbaa !12
  %210 = or i64 %209, %200
  br label %211

211:                                              ; preds = %207, %198
  %212 = phi i64 [ %210, %207 ], [ %200, %198 ]
  %213 = icmp eq i64 %203, 0
  br i1 %213, label %214, label %198

214:                                              ; preds = %211
  %215 = xor i64 %197, -1
  %216 = and i64 %212, %215
  %217 = or i64 %212, %197
  %218 = icmp eq i64 %216, 0
  br i1 %218, label %219, label %195, !llvm.loop !24

219:                                              ; preds = %214
  %220 = getelementptr inbounds nuw [8 x i8], ptr %191, i64 %193
  store i64 %217, ptr %220, align 8, !tbaa !12
  %221 = add nuw nsw i64 %193, 1
  %222 = icmp eq i64 %221, 32
  br i1 %222, label %223, label %192, !llvm.loop !25

223:                                              ; preds = %219
  %224 = add nsw i64 %187, 1
  %225 = add nuw nsw i64 %186, 1
  %226 = icmp eq i64 %225, 32
  br i1 %226, label %153, label %185, !llvm.loop !26

227:                                              ; preds = %269, %172, %159
  call void @llvm.lifetime.start.p0(ptr nonnull %2) #11
  br label %228

228:                                              ; preds = %255, %227
  %229 = phi i64 [ 0, %227 ], [ %257, %255 ]
  %230 = shl nuw nsw i64 1, %229
  br label %231

231:                                              ; preds = %250, %228
  %232 = phi i64 [ %230, %228 ], [ %252, %250 ]
  %233 = phi i64 [ %230, %228 ], [ %253, %250 ]
  br label %234

234:                                              ; preds = %247, %231
  %235 = phi i64 [ %232, %231 ], [ %239, %247 ]
  %236 = phi i64 [ 0, %231 ], [ %248, %247 ]
  %237 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %235, i1 true)
  %238 = add i64 %235, -1
  %239 = and i64 %238, %235
  %240 = shl nuw i64 1, %237
  %241 = and i64 %240, 2098176
  %242 = icmp eq i64 %241, 0
  br i1 %242, label %243, label %247, !llvm.loop !23

243:                                              ; preds = %234
  %244 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %237
  %245 = load i64, ptr %244, align 8, !tbaa !12
  %246 = or i64 %245, %236
  br label %247

247:                                              ; preds = %243, %234
  %248 = phi i64 [ %246, %243 ], [ %236, %234 ]
  %249 = icmp eq i64 %239, 0
  br i1 %249, label %250, label %234

250:                                              ; preds = %247
  %251 = xor i64 %233, -1
  %252 = and i64 %248, %251
  %253 = or i64 %248, %233
  %254 = icmp eq i64 %252, 0
  br i1 %254, label %255, label %231, !llvm.loop !24

255:                                              ; preds = %250
  %256 = getelementptr inbounds nuw [8 x i8], ptr %2, i64 %229
  store i64 %253, ptr %256, align 8, !tbaa !12
  %257 = add nuw nsw i64 %229, 1
  %258 = icmp eq i64 %257, 32
  br i1 %258, label %259, label %228, !llvm.loop !25

259:                                              ; preds = %255
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(4096) @run_arm.asked, i8 0, i64 4096, i1 false)
  %260 = icmp sgt i32 %156, 1
  %261 = zext i32 %156 to i64
  %262 = add nsw i64 %261, -1
  %263 = add nsw i64 %261, -2
  %264 = and i64 %262, 1
  %265 = icmp eq i64 %263, 0
  %266 = and i64 %262, -2
  %267 = icmp eq i64 %264, 0
  %268 = trunc i64 %262 to i1
  br label %274

269:                                              ; preds = %174, %269
  %270 = phi i64 [ %272, %269 ], [ %175, %174 ]
  %271 = getelementptr inbounds nuw [8 x i8], ptr @run_arm.lw, i64 %270
  store double -1.000000e+00, ptr %271, align 8, !tbaa !18
  %272 = add nuw nsw i64 %270, 1
  %273 = icmp eq i64 %272, %162
  br i1 %273, label %227, label %269, !llvm.loop !27

274:                                              ; preds = %516, %259
  %275 = phi double [ %33, %259 ], [ %517, %516 ]
  %276 = phi i32 [ 0, %259 ], [ %518, %516 ]
  %277 = phi i64 [ %150, %259 ], [ %437, %516 ]
  %278 = load double, ptr @run_arm.lw, align 16, !tbaa !18
  br i1 %260, label %279, label %280

279:                                              ; preds = %274
  br i1 %265, label %282, label %291

280:                                              ; preds = %274
  br i1 %160, label %289, label %307

281:                                              ; preds = %291
  br i1 %267, label %289, label %282

282:                                              ; preds = %281, %279
  %283 = phi i64 [ 1, %279 ], [ %304, %281 ]
  %284 = phi double [ %278, %279 ], [ %303, %281 ]
  tail call void @llvm.assume(i1 %268)
  %285 = getelementptr inbounds nuw [8 x i8], ptr @run_arm.lw, i64 %283
  %286 = load double, ptr %285, align 8, !tbaa !18
  %287 = fcmp ogt double %286, %284
  %288 = select i1 %287, double %286, double %284
  br label %289

289:                                              ; preds = %282, %281, %280
  %290 = phi double [ %278, %280 ], [ %303, %281 ], [ %288, %282 ]
  br label %312

291:                                              ; preds = %279, %291
  %292 = phi i64 [ %304, %291 ], [ 1, %279 ]
  %293 = phi double [ %303, %291 ], [ %278, %279 ]
  %294 = phi i64 [ %305, %291 ], [ 0, %279 ]
  %295 = getelementptr inbounds nuw [8 x i8], ptr @run_arm.lw, i64 %292
  %296 = load double, ptr %295, align 8, !tbaa !18
  %297 = fcmp ogt double %296, %293
  %298 = select i1 %297, double %296, double %293
  %299 = getelementptr inbounds nuw [8 x i8], ptr @run_arm.lw, i64 %292
  %300 = getelementptr inbounds nuw i8, ptr %299, i64 8
  %301 = load double, ptr %300, align 8, !tbaa !18
  %302 = fcmp ogt double %301, %298
  %303 = select i1 %302, double %301, double %298
  %304 = add nuw nsw i64 %292, 2
  %305 = add nuw i64 %294, 2
  %306 = icmp eq i64 %305, %266
  br i1 %306, label %281, label %291, !llvm.loop !28

307:                                              ; preds = %312, %280
  %308 = phi double [ %278, %280 ], [ %290, %312 ]
  %309 = phi double [ 0.000000e+00, %280 ], [ %319, %312 ]
  %310 = fdiv double 1.000000e+00, %309
  %311 = fcmp ult double %310, f0x3FEE666666666666
  br i1 %311, label %326, label %520

312:                                              ; preds = %312, %289
  %313 = phi i64 [ 0, %289 ], [ %320, %312 ]
  %314 = phi double [ 0.000000e+00, %289 ], [ %319, %312 ]
  %315 = getelementptr inbounds nuw [8 x i8], ptr @run_arm.lw, i64 %313
  %316 = load double, ptr %315, align 8, !tbaa !18
  %317 = fsub double %316, %290
  %318 = tail call double @exp(double noundef %317) #11
  %319 = fadd double %314, %318
  %320 = add nuw nsw i64 %313, 1
  %321 = icmp eq i64 %320, %261
  br i1 %321, label %307, label %312, !llvm.loop !29

322:                                              ; preds = %404
  %323 = icmp slt i32 %405, 0
  %324 = fcmp ole double %406, 0.000000e+00
  %325 = select i1 %323, i1 true, i1 %324
  br i1 %325, label %520, label %409

326:                                              ; preds = %307, %404
  %327 = phi i32 [ %407, %404 ], [ 0, %307 ]
  %328 = phi double [ %406, %404 ], [ -1.000000e+00, %307 ]
  %329 = phi i32 [ %405, %404 ], [ -1, %307 ]
  %330 = phi i64 [ %348, %404 ], [ %277, %307 ]
  %331 = shl i64 %330, 13
  %332 = xor i64 %331, %330
  %333 = lshr i64 %332, 7
  %334 = xor i64 %333, %332
  %335 = shl i64 %334, 17
  %336 = xor i64 %335, %334
  %337 = lshr i64 %336, 11
  %338 = uitofp nneg i64 %337 to double
  %339 = fmul nnan double %338, f0x3CA0000000000000
  %340 = fmul nnan double %339, 3.100000e+01
  %341 = fptosi double %340 to i32
  %342 = add nsw i32 %341, 1
  %343 = shl i64 %336, 13
  %344 = xor i64 %343, %336
  %345 = lshr i64 %344, 7
  %346 = xor i64 %345, %344
  %347 = shl i64 %346, 17
  %348 = xor i64 %347, %346
  %349 = lshr i64 %348, 11
  %350 = uitofp nneg i64 %349 to double
  %351 = fmul nnan double %350, f0x3CA0000000000000
  %352 = sub i32 31, %341
  %353 = sitofp i32 %352 to double
  %354 = fmul double %351, %353
  %355 = fptosi double %354 to i32
  %356 = add nsw i32 %342, %355
  %357 = sext i32 %341 to i64
  %358 = getelementptr inbounds [128 x i8], ptr @run_arm.asked, i64 %357
  %359 = sext i32 %356 to i64
  %360 = getelementptr inbounds [4 x i8], ptr %358, i64 %359
  %361 = load i32, ptr %360, align 4, !tbaa !30
  %362 = icmp eq i32 %361, 0
  br i1 %362, label %363, label %404

363:                                              ; preds = %326
  %364 = getelementptr [8 x i8], ptr @run_arm.RC, i64 %357
  br i1 %160, label %365, label %397

365:                                              ; preds = %363
  %366 = zext nneg i32 %356 to i64
  %367 = shl nuw i64 1, %366
  br label %372

368:                                              ; preds = %386
  %369 = fcmp ole double %387, f0x3D719799812DEA11
  %370 = fcmp oge double %387, f0x3FEFFFFFFFFFDCD1
  %371 = or i1 %369, %370
  br i1 %371, label %397, label %390

372:                                              ; preds = %386, %365
  %373 = phi i64 [ 0, %365 ], [ %388, %386 ]
  %374 = phi double [ 0.000000e+00, %365 ], [ %387, %386 ]
  %375 = getelementptr [256 x i8], ptr %364, i64 %373
  %376 = load i64, ptr %375, align 8, !tbaa !12
  %377 = and i64 %376, %367
  %378 = icmp eq i64 %377, 0
  br i1 %378, label %386, label %379

379:                                              ; preds = %372
  %380 = getelementptr inbounds nuw [8 x i8], ptr @run_arm.lw, i64 %373
  %381 = load double, ptr %380, align 8, !tbaa !18
  %382 = fsub double %381, %308
  %383 = tail call double @exp(double noundef %382) #11
  %384 = fdiv double %383, %309
  %385 = fadd double %374, %384
  br label %386

386:                                              ; preds = %379, %372
  %387 = phi double [ %385, %379 ], [ %374, %372 ]
  %388 = add nuw nsw i64 %373, 1
  %389 = icmp eq i64 %388, %261
  br i1 %389, label %368, label %372, !llvm.loop !31

390:                                              ; preds = %368
  %391 = tail call double @llvm.log.f64(double %387)
  %392 = fsub double 1.000000e+00, %387
  %393 = tail call double @log(double noundef %392) #11
  %394 = fmul double %392, %393
  %395 = tail call double @llvm.fmuladd.f64(double %387, double %391, double %394)
  %396 = fneg double %395
  br label %397

397:                                              ; preds = %390, %368, %363
  %398 = phi double [ %396, %390 ], [ 0.000000e+00, %368 ], [ 0.000000e+00, %363 ]
  %399 = fcmp ogt double %398, %328
  %400 = mul nsw i32 %341, 1000
  %401 = add nsw i32 %356, %400
  %402 = select i1 %399, i32 %401, i32 %329
  %403 = select i1 %399, double %398, double %328
  br label %404

404:                                              ; preds = %397, %326
  %405 = phi i32 [ %402, %397 ], [ %329, %326 ]
  %406 = phi double [ %403, %397 ], [ %328, %326 ]
  %407 = add nuw nsw i32 %327, 1
  %408 = icmp eq i32 %407, 200
  br i1 %408, label %322, label %326, !llvm.loop !32

409:                                              ; preds = %322
  %410 = udiv i32 %405, 1000
  %411 = urem i32 %405, 1000
  %412 = zext nneg i32 %410 to i64
  %413 = getelementptr inbounds nuw [128 x i8], ptr @run_arm.asked, i64 %412
  %414 = zext nneg i32 %411 to i64
  %415 = getelementptr inbounds nuw [4 x i8], ptr %413, i64 %414
  store i32 1, ptr %415, align 4, !tbaa !30
  %416 = getelementptr inbounds nuw [8 x i8], ptr %2, i64 %412
  %417 = load i64, ptr %416, align 8, !tbaa !12
  %418 = lshr i64 %417, %414
  %419 = trunc i64 %418 to i32
  %420 = and i32 %419, 1
  br i1 %7, label %436, label %421

421:                                              ; preds = %409
  %422 = shl i64 %348, 13
  %423 = xor i64 %422, %348
  %424 = lshr i64 %423, 7
  %425 = xor i64 %424, %423
  %426 = shl i64 %425, 17
  %427 = xor i64 %426, %425
  %428 = lshr i64 %427, 11
  %429 = uitofp nneg i64 %428 to double
  %430 = fmul nnan double %429, f0x3CA0000000000000
  %431 = fmul nnan double %430, 1.000000e+02
  %432 = fptosi double %431 to i32
  %433 = icmp sgt i32 %8, %432
  %434 = zext i1 %433 to i32
  %435 = xor i32 %420, %434
  br label %436

436:                                              ; preds = %421, %409
  %437 = phi i64 [ %348, %409 ], [ %427, %421 ]
  %438 = phi i32 [ %420, %409 ], [ %435, %421 ]
  %439 = getelementptr inbounds nuw [8 x i8], ptr @run_arm.RC, i64 %412
  br i1 %160, label %440, label %516

440:                                              ; preds = %436
  %441 = getelementptr inbounds nuw [8 x i8], ptr %3, i64 %414
  %442 = icmp eq i32 %438, 0
  br label %443

443:                                              ; preds = %508, %440
  %444 = phi double [ %275, %440 ], [ %509, %508 ]
  %445 = phi i64 [ 0, %440 ], [ %514, %508 ]
  br i1 %13, label %446, label %454

446:                                              ; preds = %443
  %447 = getelementptr inbounds nuw [256 x i8], ptr %439, i64 %445
  %448 = load i64, ptr %447, align 8, !tbaa !12
  %449 = lshr i64 %448, %414
  %450 = trunc i64 %449 to i32
  %451 = and i32 %450, 1
  %452 = icmp eq i32 %451, %438
  %453 = select i1 %452, double f0xBFAA431D5BCC193E, double f0xC007F7427B73E391
  br label %508

454:                                              ; preds = %443
  call void @llvm.lifetime.start.p0(ptr nonnull %3) #11
  %455 = getelementptr inbounds nuw [8 x i8], ptr @run_arm.C, i64 %445
  %456 = load i64, ptr %455, align 8, !tbaa !12
  call fastcc void @path_log(i64 noundef %456, i32 noundef %410, ptr noundef %3)
  %457 = load double, ptr %441, align 8, !tbaa !18
  br label %458

458:                                              ; preds = %478, %454
  %459 = phi i64 [ 0, %454 ], [ %480, %478 ]
  %460 = phi double [ -1.000000e+308, %454 ], [ %479, %478 ]
  %461 = shl nuw nsw i64 1, %459
  %462 = and i64 %461, %456
  %463 = icmp eq i64 %462, 0
  br i1 %463, label %478, label %464

464:                                              ; preds = %458
  %465 = getelementptr inbounds nuw [8 x i8], ptr %3, i64 %459
  %466 = load double, ptr %465, align 8, !tbaa !18
  %467 = fcmp olt double %460, -1.000000e+300
  br i1 %467, label %478, label %468

468:                                              ; preds = %464
  %469 = fcmp olt double %466, -1.000000e+300
  br i1 %469, label %478, label %470

470:                                              ; preds = %468
  %471 = fcmp ogt double %460, %466
  %472 = select i1 %471, double %460, double %466
  %473 = select i1 %471, double %466, double %460
  %474 = fsub double %473, %472
  %475 = tail call double @exp(double noundef %474) #11
  %476 = tail call double @log1p(double noundef %475) #11
  %477 = fadd double %472, %476
  br label %478

478:                                              ; preds = %470, %468, %464, %458
  %479 = phi double [ %460, %458 ], [ %477, %470 ], [ %466, %464 ], [ %460, %468 ]
  %480 = add nuw nsw i64 %459, 1
  %481 = icmp eq i64 %480, 32
  br i1 %481, label %482, label %458, !llvm.loop !33

482:                                              ; preds = %478
  %483 = fcmp ogt double %457, -1.000000e+300
  %484 = fcmp ogt double %457, %444
  %485 = select i1 %483, i1 %484, i1 false
  %486 = select i1 %485, double %457, double %444
  br i1 %14, label %487, label %494

487:                                              ; preds = %482
  %488 = fcmp ogt double %457, 7.000000e+02
  %489 = select i1 %488, double 7.000000e+02, double %457
  %490 = tail call double @exp(double noundef %489) #11
  %491 = fcmp ogt double %479, 7.000000e+02
  %492 = select i1 %491, double 7.000000e+02, double %479
  %493 = tail call double @exp(double noundef %492) #11
  br label %498

494:                                              ; preds = %482
  %495 = uitofp i1 %483 to double
  %496 = fcmp ogt double %479, -1.000000e+300
  %497 = uitofp i1 %496 to double
  br label %498

498:                                              ; preds = %494, %487
  %499 = phi double [ %490, %487 ], [ %495, %494 ]
  %500 = phi double [ %493, %487 ], [ %497, %494 ]
  %501 = fadd double %500, 1.000000e+00
  %502 = fadd double %499, 1.000000e+00
  %503 = select i1 %442, double %501, double %502
  %504 = fadd double %502, %501
  %505 = fdiv double %503, %504
  %506 = fadd double %505, f0x3D719799812DEA11
  %507 = tail call double @log(double noundef %506) #11
  call void @llvm.lifetime.end.p0(ptr nonnull %3) #11
  br label %508

508:                                              ; preds = %498, %446
  %509 = phi double [ %444, %446 ], [ %486, %498 ]
  %510 = phi double [ %453, %446 ], [ %507, %498 ]
  %511 = getelementptr inbounds nuw [8 x i8], ptr @run_arm.lw, i64 %445
  %512 = load double, ptr %511, align 8, !tbaa !18
  %513 = fadd double %510, %512
  store double %513, ptr %511, align 8, !tbaa !18
  %514 = add nuw nsw i64 %445, 1
  %515 = icmp eq i64 %514, %261
  br i1 %515, label %516, label %443, !llvm.loop !34

516:                                              ; preds = %508, %436
  %517 = phi double [ %275, %436 ], [ %509, %508 ]
  %518 = add nuw nsw i32 %276, 1
  %519 = icmp eq i32 %518, 60
  br i1 %519, label %520, label %274

520:                                              ; preds = %516, %322, %307
  %521 = phi double [ %275, %322 ], [ %517, %516 ], [ %275, %307 ]
  %522 = phi i32 [ %276, %322 ], [ 60, %516 ], [ %276, %307 ]
  %523 = load double, ptr @run_arm.lw, align 16, !tbaa !18
  br i1 %260, label %524, label %546

524:                                              ; preds = %520
  %525 = and i64 %262, 1
  %526 = icmp eq i64 %263, 0
  br i1 %526, label %531, label %527

527:                                              ; preds = %524
  %528 = and i64 %262, -2
  br label %550

529:                                              ; preds = %550
  %530 = icmp eq i64 %525, 0
  br i1 %530, label %541, label %531

531:                                              ; preds = %529, %524
  %532 = phi double [ %523, %524 ], [ %568, %529 ]
  %533 = phi i64 [ 1, %524 ], [ %567, %529 ]
  %534 = phi i32 [ 0, %524 ], [ %566, %529 ]
  %535 = trunc i64 %262 to i1
  tail call void @llvm.assume(i1 %535)
  %536 = getelementptr inbounds nuw [8 x i8], ptr @run_arm.lw, i64 %533
  %537 = load double, ptr %536, align 8, !tbaa !18
  %538 = fcmp ogt double %537, %532
  %539 = trunc nuw nsw i64 %533 to i32
  %540 = select i1 %538, i32 %539, i32 %534
  br label %541

541:                                              ; preds = %529, %531
  %542 = phi i32 [ %566, %529 ], [ %540, %531 ]
  %543 = zext nneg i32 %542 to i64
  %544 = getelementptr inbounds nuw [8 x i8], ptr @run_arm.lw, i64 %543
  %545 = load double, ptr %544, align 8, !tbaa !18
  br label %547

546:                                              ; preds = %520
  br i1 %160, label %547, label %571

547:                                              ; preds = %546, %541
  %548 = phi double [ %545, %541 ], [ %523, %546 ]
  %549 = phi i64 [ %543, %541 ], [ 0, %546 ]
  br label %577

550:                                              ; preds = %550, %527
  %551 = phi double [ %523, %527 ], [ %568, %550 ]
  %552 = phi i64 [ 1, %527 ], [ %567, %550 ]
  %553 = phi i32 [ 0, %527 ], [ %566, %550 ]
  %554 = phi i64 [ 0, %527 ], [ %569, %550 ]
  %555 = getelementptr inbounds nuw [8 x i8], ptr @run_arm.lw, i64 %552
  %556 = load double, ptr %555, align 8, !tbaa !18
  %557 = fcmp ogt double %556, %551
  %558 = trunc nuw nsw i64 %552 to i32
  %559 = select i1 %557, i32 %558, i32 %553
  %560 = add nuw nsw i64 %552, 1
  %561 = select i1 %557, double %556, double %551
  %562 = getelementptr inbounds nuw [8 x i8], ptr @run_arm.lw, i64 %560
  %563 = load double, ptr %562, align 8, !tbaa !18
  %564 = fcmp ogt double %563, %561
  %565 = trunc nuw nsw i64 %560 to i32
  %566 = select i1 %564, i32 %565, i32 %559
  %567 = add nuw nsw i64 %552, 2
  %568 = select i1 %564, double %563, double %561
  %569 = add nuw i64 %554, 2
  %570 = icmp eq i64 %569, %528
  br i1 %570, label %529, label %550, !llvm.loop !35

571:                                              ; preds = %577, %546
  %572 = phi double [ %523, %546 ], [ %548, %577 ]
  %573 = phi i64 [ 0, %546 ], [ %549, %577 ]
  %574 = phi double [ 0.000000e+00, %546 ], [ %584, %577 ]
  %575 = fdiv double 1.000000e+00, %574
  %576 = fcmp ult double %575, f0x3FEE666666666666
  br i1 %576, label %594, label %587

577:                                              ; preds = %577, %547
  %578 = phi i64 [ 0, %547 ], [ %585, %577 ]
  %579 = phi double [ 0.000000e+00, %547 ], [ %584, %577 ]
  %580 = getelementptr inbounds nuw [8 x i8], ptr @run_arm.lw, i64 %578
  %581 = load double, ptr %580, align 8, !tbaa !18
  %582 = fsub double %581, %548
  %583 = tail call double @exp(double noundef %582) #11
  %584 = fadd double %579, %583
  %585 = add nuw nsw i64 %578, 1
  %586 = icmp eq i64 %585, %261
  br i1 %586, label %571, label %577, !llvm.loop !36

587:                                              ; preds = %571
  %588 = add nsw i32 %37, 1
  %589 = getelementptr inbounds nuw [8 x i8], ptr @run_arm.C, i64 %573
  %590 = load i64, ptr %589, align 8, !tbaa !12
  %591 = icmp ne i64 %590, 2098176
  %592 = zext i1 %591 to i32
  %593 = add nsw i32 %36, %592
  br label %594

594:                                              ; preds = %587, %571
  %595 = phi i32 [ %37, %571 ], [ %588, %587 ]
  %596 = phi i32 [ %36, %571 ], [ %593, %587 ]
  %597 = uitofp nneg i32 %522 to double
  %598 = fadd double %35, %597
  br i1 %160, label %599, label %615

599:                                              ; preds = %594, %611
  %600 = phi i64 [ %613, %611 ], [ 0, %594 ]
  %601 = phi double [ %612, %611 ], [ 0.000000e+00, %594 ]
  %602 = getelementptr inbounds nuw [8 x i8], ptr @run_arm.C, i64 %600
  %603 = load i64, ptr %602, align 8, !tbaa !12
  %604 = icmp eq i64 %603, 2098176
  br i1 %604, label %605, label %611

605:                                              ; preds = %599
  %606 = getelementptr inbounds nuw [8 x i8], ptr @run_arm.lw, i64 %600
  %607 = load double, ptr %606, align 8, !tbaa !18
  %608 = fsub double %607, %572
  %609 = tail call double @exp(double noundef %608) #11
  %610 = fdiv double %609, %574
  br label %611

611:                                              ; preds = %605, %599
  %612 = phi double [ %610, %605 ], [ %601, %599 ]
  %613 = add nuw nsw i64 %600, 1
  %614 = icmp eq i64 %613, %261
  br i1 %614, label %615, label %599, !llvm.loop !37

615:                                              ; preds = %611, %594
  %616 = phi double [ 0.000000e+00, %594 ], [ %612, %611 ]
  %617 = fsub double 1.000000e+00, %616
  %618 = tail call double @llvm.fmuladd.f64(double %617, double %617, double %34)
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #11
  %619 = add nuw nsw i64 %32, 1
  %620 = icmp eq i64 %619, 5
  br i1 %620, label %18, label %31, !llvm.loop !38
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #1

; Function Attrs: nofree nounwind
declare noundef i32 @printf(ptr noundef readonly captures(none), ...) local_unnamed_addr #2

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(errnomem: write)
declare double @log(double noundef) local_unnamed_addr #3

; Function Attrs: nofree norecurse nosync nounwind sspstrong memory(readwrite, inaccessiblemem: none, target_mem: none) uwtable
define internal fastcc void @path_log(i64 noundef %0, i32 noundef %1, ptr nofree noundef nonnull captures(none) %2) unnamed_addr #4 {
  store <2 x double> splat (double -1.000000e+308), ptr @path_log.cur, align 16, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.cur, i64 16), align 16, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr @path_log.nxt, align 16, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.nxt, i64 16), align 16, !tbaa !18
  %4 = getelementptr inbounds nuw i8, ptr %2, i64 16
  store <2 x double> splat (double -1.000000e+308), ptr %2, align 8, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr %4, align 8, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.cur, i64 32), align 16, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.cur, i64 48), align 16, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.nxt, i64 32), align 16, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.nxt, i64 48), align 16, !tbaa !18
  %5 = getelementptr inbounds nuw i8, ptr %2, i64 32
  %6 = getelementptr inbounds nuw i8, ptr %2, i64 48
  store <2 x double> splat (double -1.000000e+308), ptr %5, align 8, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr %6, align 8, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.cur, i64 64), align 16, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.cur, i64 80), align 16, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.nxt, i64 64), align 16, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.nxt, i64 80), align 16, !tbaa !18
  %7 = getelementptr inbounds nuw i8, ptr %2, i64 64
  %8 = getelementptr inbounds nuw i8, ptr %2, i64 80
  store <2 x double> splat (double -1.000000e+308), ptr %7, align 8, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr %8, align 8, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.cur, i64 96), align 16, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.cur, i64 112), align 16, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.nxt, i64 96), align 16, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.nxt, i64 112), align 16, !tbaa !18
  %9 = getelementptr inbounds nuw i8, ptr %2, i64 96
  %10 = getelementptr inbounds nuw i8, ptr %2, i64 112
  store <2 x double> splat (double -1.000000e+308), ptr %9, align 8, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr %10, align 8, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.cur, i64 128), align 16, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.cur, i64 144), align 16, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.nxt, i64 128), align 16, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.nxt, i64 144), align 16, !tbaa !18
  %11 = getelementptr inbounds nuw i8, ptr %2, i64 128
  %12 = getelementptr inbounds nuw i8, ptr %2, i64 144
  store <2 x double> splat (double -1.000000e+308), ptr %11, align 8, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr %12, align 8, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.cur, i64 160), align 16, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.cur, i64 176), align 16, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.nxt, i64 160), align 16, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.nxt, i64 176), align 16, !tbaa !18
  %13 = getelementptr inbounds nuw i8, ptr %2, i64 160
  %14 = getelementptr inbounds nuw i8, ptr %2, i64 176
  store <2 x double> splat (double -1.000000e+308), ptr %13, align 8, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr %14, align 8, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.cur, i64 192), align 16, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.cur, i64 208), align 16, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.nxt, i64 192), align 16, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.nxt, i64 208), align 16, !tbaa !18
  %15 = getelementptr inbounds nuw i8, ptr %2, i64 192
  %16 = getelementptr inbounds nuw i8, ptr %2, i64 208
  store <2 x double> splat (double -1.000000e+308), ptr %15, align 8, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr %16, align 8, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.cur, i64 224), align 16, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.cur, i64 240), align 16, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.nxt, i64 224), align 16, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.nxt, i64 240), align 16, !tbaa !18
  %17 = getelementptr inbounds nuw i8, ptr %2, i64 224
  %18 = getelementptr inbounds nuw i8, ptr %2, i64 240
  store <2 x double> splat (double -1.000000e+308), ptr %17, align 8, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr %18, align 8, !tbaa !18
  %19 = sext i32 %1 to i64
  %20 = getelementptr inbounds [8 x i8], ptr @path_log.cur, i64 %19
  store double 0.000000e+00, ptr %20, align 8, !tbaa !18
  br label %21

21:                                               ; preds = %3, %60
  %22 = phi i32 [ 0, %3 ], [ %61, %60 ]
  store <2 x double> splat (double -1.000000e+308), ptr @path_log.nxt, align 16, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.nxt, i64 16), align 16, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.nxt, i64 32), align 16, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.nxt, i64 48), align 16, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.nxt, i64 64), align 16, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.nxt, i64 80), align 16, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.nxt, i64 96), align 16, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.nxt, i64 112), align 16, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.nxt, i64 128), align 16, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.nxt, i64 144), align 16, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.nxt, i64 160), align 16, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.nxt, i64 176), align 16, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.nxt, i64 192), align 16, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.nxt, i64 208), align 16, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.nxt, i64 224), align 16, !tbaa !18
  store <2 x double> splat (double -1.000000e+308), ptr getelementptr inbounds nuw (i8, ptr @path_log.nxt, i64 240), align 16, !tbaa !18
  br label %24

23:                                               ; preds = %60
  ret void

24:                                               ; preds = %21, %56
  %25 = phi i64 [ 0, %21 ], [ %57, %56 ]
  %26 = getelementptr inbounds nuw [8 x i8], ptr @path_log.cur, i64 %25
  %27 = load double, ptr %26, align 8, !tbaa !18
  %28 = fcmp olt double %27, -1.000000e+300
  br i1 %28, label %56, label %29

29:                                               ; preds = %24
  %30 = shl nuw nsw i64 1, %25
  %31 = and i64 %30, %0
  %32 = icmp eq i64 %31, 0
  br i1 %32, label %33, label %56

33:                                               ; preds = %29
  %34 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %25
  %35 = load i64, ptr %34, align 8, !tbaa !12
  %36 = icmp eq i64 %35, 0
  br i1 %36, label %56, label %37

37:                                               ; preds = %33, %53
  %38 = phi i64 [ %41, %53 ], [ %35, %33 ]
  %39 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %38, i1 true)
  %40 = add i64 %38, -1
  %41 = and i64 %40, %38
  %42 = getelementptr inbounds nuw [8 x i8], ptr @path_log.nxt, i64 %39
  %43 = load double, ptr %42, align 8, !tbaa !18
  %44 = fcmp olt double %43, -1.000000e+300
  br i1 %44, label %53, label %45

45:                                               ; preds = %37
  %46 = fcmp ogt double %43, %27
  %47 = select i1 %46, double %43, double %27
  %48 = select i1 %46, double %27, double %43
  %49 = fsub double %48, %47
  %50 = tail call double @exp(double noundef %49) #11
  %51 = tail call double @log1p(double noundef %50) #11
  %52 = fadd double %47, %51
  br label %53

53:                                               ; preds = %37, %45
  %54 = phi double [ %52, %45 ], [ %27, %37 ]
  store double %54, ptr %42, align 8, !tbaa !18
  %55 = icmp eq i64 %41, 0
  br i1 %55, label %56, label %37, !llvm.loop !39

56:                                               ; preds = %53, %33, %24, %29
  %57 = add nuw nsw i64 %25, 1
  %58 = icmp eq i64 %57, 32
  br i1 %58, label %59, label %24, !llvm.loop !40

59:                                               ; preds = %56
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 16 dereferenceable(256) @path_log.cur, ptr noundef nonnull align 16 dereferenceable(256) @path_log.nxt, i64 256, i1 false), !tbaa !18
  br label %63

60:                                               ; preds = %80
  %61 = add nuw nsw i32 %22, 1
  %62 = icmp eq i32 %61, 10
  br i1 %62, label %23, label %21, !llvm.loop !41

63:                                               ; preds = %59, %80
  %64 = phi i64 [ 0, %59 ], [ %82, %80 ]
  %65 = getelementptr inbounds nuw [8 x i8], ptr %2, i64 %64
  %66 = load double, ptr %65, align 8, !tbaa !18
  %67 = getelementptr inbounds nuw [8 x i8], ptr @path_log.nxt, i64 %64
  %68 = load double, ptr %67, align 8, !tbaa !18
  %69 = fcmp olt double %66, -1.000000e+300
  br i1 %69, label %80, label %70

70:                                               ; preds = %63
  %71 = fcmp olt double %68, -1.000000e+300
  br i1 %71, label %80, label %72

72:                                               ; preds = %70
  %73 = fcmp ogt double %66, %68
  %74 = select i1 %73, double %66, double %68
  %75 = select i1 %73, double %68, double %66
  %76 = fsub double %75, %74
  %77 = tail call double @exp(double noundef %76) #11
  %78 = tail call double @log1p(double noundef %77) #11
  %79 = fadd double %74, %78
  br label %80

80:                                               ; preds = %63, %70, %72
  %81 = phi double [ %79, %72 ], [ %68, %63 ], [ %66, %70 ]
  store double %81, ptr %65, align 8, !tbaa !18
  %82 = add nuw nsw i64 %64, 1
  %83 = icmp eq i64 %82, 32
  br i1 %83, label %60, label %63, !llvm.loop !42
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #5

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(errnomem: write)
declare double @exp(double noundef) local_unnamed_addr #3

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #6

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.cttz.i64(i64, i1 immarg) #7

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(errnomem: write)
declare double @log1p(double noundef) local_unnamed_addr #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.log.f64(double) #8

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write)
declare void @llvm.assume(i1 noundef) #9

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: read)
declare ptr @llvm.load.relative.i64(ptr, i64) #10

attributes #0 = { nofree nounwind sspstrong uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nofree nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { mustprogress nocallback nofree nosync nounwind willreturn memory(errnomem: write) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nofree norecurse nosync nounwind sspstrong memory(readwrite, inaccessiblemem: none, target_mem: none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #6 = { mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #7 = { mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #8 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #9 = { nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write) }
attributes #10 = { nocallback nofree nosync nounwind willreturn memory(argmem: read) }
attributes #11 = { nounwind }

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
!11 = distinct !{!11, !10}
!12 = !{!13, !13, i64 0}
!13 = !{!"long", !7, i64 0}
!14 = distinct !{!14, !10}
!15 = distinct !{!15, !10}
!16 = distinct !{!16, !10}
!17 = distinct !{!17, !10}
!18 = !{!19, !19, i64 0}
!19 = !{!"double", !7, i64 0}
!20 = distinct !{!20, !10, !21, !22}
!21 = !{!"llvm.loop.isvectorized", i32 1}
!22 = !{!"llvm.loop.unroll.runtime.disable"}
!23 = distinct !{!23, !10}
!24 = distinct !{!24, !10}
!25 = distinct !{!25, !10}
!26 = distinct !{!26, !10}
!27 = distinct !{!27, !10, !22, !21}
!28 = distinct !{!28, !10}
!29 = distinct !{!29, !10}
!30 = !{!6, !6, i64 0}
!31 = distinct !{!31, !10}
!32 = distinct !{!32, !10}
!33 = distinct !{!33, !10}
!34 = distinct !{!34, !10}
!35 = distinct !{!35, !10}
!36 = distinct !{!36, !10}
!37 = distinct !{!37, !10}
!38 = distinct !{!38, !10}
!39 = distinct !{!39, !10}
!40 = distinct !{!40, !10}
!41 = distinct !{!41, !10}
!42 = distinct !{!42, !10}
