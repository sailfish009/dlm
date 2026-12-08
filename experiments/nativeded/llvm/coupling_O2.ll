; ModuleID = 'src/coupling.c'
source_filename = "src/coupling.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@W = internal unnamed_addr global [2 x [12 x i32]] zeroinitializer, align 16
@sig_succ = internal unnamed_addr global [16 x i32] zeroinitializer, align 16
@sig_tot = internal unnamed_addr global [16 x i32] zeroinitializer, align 16
@libsize = internal unnamed_addr global i32 0, align 4
@memo = internal unnamed_addr global [4032 x i8] zeroinitializer, align 16
@expcnt = internal unnamed_addr global i32 0, align 4
@nrec = internal unnamed_addr global i32 0, align 4
@.str = private unnamed_addr constant [37 x i8] c"CPL t=%d arm0=%.2f arm1=%.2f lib=%d\0A\00", align 1
@.str.1 = private unnamed_addr constant [84 x i8] c"CPL tail_ratio arm0=%.3f arm1=%.3f delta=%.1f%% slope0=%.4f slope1=%.4f libsize=%d\0A\00", align 1
@.str.3 = private unnamed_addr constant [16 x i8] c"COUPLING-C-PASS\00", align 1
@.str.4 = private unnamed_addr constant [15 x i8] c"COUPLING-C-NEG\00", align 1
@adj = internal unnamed_addr global [24 x i64] zeroinitializer, align 16
@indeg = internal unnamed_addr global [24 x double] zeroinitializer, align 16
@odeg = internal unnamed_addr global [24 x double] zeroinitializer, align 16
@adj2 = internal unnamed_addr global [24 x i64] zeroinitializer, align 16
@rind = internal unnamed_addr global [24 x double] zeroinitializer, align 16
@rode = internal unnamed_addr global [24 x double] zeroinitializer, align 16
@rec = internal unnamed_addr global [8192 x [4 x i32]] zeroinitializer, align 16
@feat = internal unnamed_addr global [12 x double] zeroinitializer, align 128

; Function Attrs: nofree nounwind sspstrong uwtable
define dso_local noundef i32 @main() local_unnamed_addr #0 {
  %1 = alloca [2 x [50 x double]], align 16
  %2 = alloca [8 x [2 x i32]], align 16
  call void @llvm.lifetime.start.p0(ptr nonnull %1) #11
  %3 = getelementptr inbounds nuw i8, ptr %1, i64 400
  br label %74

4:                                                ; preds = %82
  %5 = getelementptr inbounds nuw i8, ptr %1, i64 80
  br label %6

6:                                                ; preds = %6, %4
  %7 = phi i64 [ 0, %4 ], [ %36, %6 ]
  %8 = phi double [ 0.000000e+00, %4 ], [ %35, %6 ]
  %9 = phi double [ 0.000000e+00, %4 ], [ %31, %6 ]
  %10 = phi <2 x double> [ zeroinitializer, %4 ], [ %30, %6 ]
  %11 = trunc nuw nsw i64 %7 to i32
  %12 = uitofp nneg i32 %11 to double
  %13 = getelementptr inbounds nuw [8 x i8], ptr %5, i64 %7
  %14 = load double, ptr %13, align 16, !tbaa !9
  %15 = insertelement <2 x double> poison, double %14, i64 0
  %16 = insertelement <2 x double> %15, double %12, i64 1
  %17 = fadd <2 x double> %10, %16
  %18 = tail call double @llvm.fmuladd.f64(double %12, double %14, double %9)
  %19 = mul nuw nsw i64 %7, %7
  %20 = trunc nuw i64 %19 to i32
  %21 = uitofp nneg i32 %20 to double
  %22 = fadd double %8, %21
  %23 = or disjoint i64 %7, 1
  %24 = trunc nuw nsw i64 %23 to i32
  %25 = uitofp nneg i32 %24 to double
  %26 = getelementptr inbounds nuw [8 x i8], ptr %5, i64 %23
  %27 = load double, ptr %26, align 8, !tbaa !9
  %28 = insertelement <2 x double> poison, double %27, i64 0
  %29 = insertelement <2 x double> %28, double %25, i64 1
  %30 = fadd <2 x double> %17, %29
  %31 = tail call double @llvm.fmuladd.f64(double %25, double %27, double %18)
  %32 = mul nuw nsw i64 %23, %23
  %33 = trunc nuw i64 %32 to i32
  %34 = uitofp nneg i32 %33 to double
  %35 = fadd double %22, %34
  %36 = add nuw nsw i64 %7, 2
  %37 = icmp eq i64 %36, 40
  br i1 %37, label %38, label %6, !llvm.loop !11

38:                                               ; preds = %6
  %39 = getelementptr inbounds nuw i8, ptr %1, i64 480
  br label %40

40:                                               ; preds = %40, %38
  %41 = phi i64 [ 0, %38 ], [ %70, %40 ]
  %42 = phi double [ 0.000000e+00, %38 ], [ %69, %40 ]
  %43 = phi double [ 0.000000e+00, %38 ], [ %65, %40 ]
  %44 = phi <2 x double> [ zeroinitializer, %38 ], [ %64, %40 ]
  %45 = trunc nuw nsw i64 %41 to i32
  %46 = uitofp nneg i32 %45 to double
  %47 = getelementptr inbounds nuw [8 x i8], ptr %39, i64 %41
  %48 = load double, ptr %47, align 16, !tbaa !9
  %49 = insertelement <2 x double> poison, double %48, i64 0
  %50 = insertelement <2 x double> %49, double %46, i64 1
  %51 = fadd <2 x double> %44, %50
  %52 = tail call double @llvm.fmuladd.f64(double %46, double %48, double %43)
  %53 = mul nuw nsw i64 %41, %41
  %54 = trunc nuw i64 %53 to i32
  %55 = uitofp nneg i32 %54 to double
  %56 = fadd double %42, %55
  %57 = or disjoint i64 %41, 1
  %58 = trunc nuw nsw i64 %57 to i32
  %59 = uitofp nneg i32 %58 to double
  %60 = getelementptr inbounds nuw [8 x i8], ptr %39, i64 %57
  %61 = load double, ptr %60, align 8, !tbaa !9
  %62 = insertelement <2 x double> poison, double %61, i64 0
  %63 = insertelement <2 x double> %62, double %59, i64 1
  %64 = fadd <2 x double> %51, %63
  %65 = tail call double @llvm.fmuladd.f64(double %59, double %61, double %52)
  %66 = mul nuw nsw i64 %57, %57
  %67 = trunc nuw i64 %66 to i32
  %68 = uitofp nneg i32 %67 to double
  %69 = fadd double %56, %68
  %70 = add nuw nsw i64 %41, 2
  %71 = icmp eq i64 %70, 40
  br i1 %71, label %72, label %40, !llvm.loop !11

72:                                               ; preds = %40
  %73 = getelementptr inbounds nuw i8, ptr %1, i64 400
  br label %607

74:                                               ; preds = %0, %82
  %75 = phi i1 [ true, %0 ], [ false, %82 ]
  %76 = phi ptr [ %1, %0 ], [ %3, %82 ]
  %77 = phi i64 [ 0, %0 ], [ 1, %82 ]
  %78 = getelementptr inbounds nuw [48 x i8], ptr @W, i64 %77
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(48) %78, i8 0, i64 48, i1 false)
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(64) @sig_succ, i8 0, i64 64, i1 false)
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(64) @sig_tot, i8 0, i64 64, i1 false)
  store i32 0, ptr @libsize, align 4, !tbaa !13
  %79 = getelementptr inbounds nuw i8, ptr %78, i64 16
  %80 = getelementptr inbounds nuw i8, ptr %78, i64 32
  %81 = trunc nuw nsw i64 %77 to i32
  br label %83

82:                                               ; preds = %376
  br i1 %75, label %74, label %4, !llvm.loop !14

83:                                               ; preds = %74, %376
  %84 = phi i64 [ 0, %74 ], [ %379, %376 ]
  %85 = phi i32 [ 0, %74 ], [ %516, %376 ]
  %86 = phi <12 x i32> [ zeroinitializer, %74 ], [ %518, %376 ]
  %87 = mul nuw nsw i64 %84, 7
  %88 = add nuw nsw i64 %87, 88172645463325252
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(192) @adj, i8 0, i64 192, i1 false)
  %89 = load <2 x i64>, ptr @adj, align 16, !tbaa !15
  %90 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 16), align 16, !tbaa !15
  %91 = or <2 x i64> %89, <i64 2, i64 4>
  %92 = or <2 x i64> %90, <i64 8, i64 16>
  store <2 x i64> %91, ptr @adj, align 16, !tbaa !15
  store <2 x i64> %92, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 16), align 16, !tbaa !15
  %93 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 32), align 16, !tbaa !15
  %94 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 48), align 16, !tbaa !15
  %95 = or <2 x i64> %93, <i64 32, i64 64>
  %96 = or <2 x i64> %94, <i64 128, i64 256>
  store <2 x i64> %95, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 32), align 16, !tbaa !15
  store <2 x i64> %96, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 48), align 16, !tbaa !15
  %97 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 64), align 16, !tbaa !15
  %98 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 80), align 16, !tbaa !15
  %99 = or <2 x i64> %97, <i64 512, i64 1024>
  %100 = or <2 x i64> %98, <i64 2048, i64 4096>
  store <2 x i64> %99, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 64), align 16, !tbaa !15
  store <2 x i64> %100, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 80), align 16, !tbaa !15
  %101 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 96), align 16, !tbaa !15
  %102 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 112), align 16, !tbaa !15
  %103 = or <2 x i64> %101, <i64 8192, i64 16384>
  %104 = or <2 x i64> %102, <i64 32768, i64 65536>
  store <2 x i64> %103, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 96), align 16, !tbaa !15
  store <2 x i64> %104, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 112), align 16, !tbaa !15
  %105 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 128), align 16, !tbaa !15
  %106 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 144), align 16, !tbaa !15
  %107 = or <2 x i64> %105, <i64 131072, i64 262144>
  %108 = or <2 x i64> %106, <i64 524288, i64 1048576>
  store <2 x i64> %107, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 128), align 16, !tbaa !15
  store <2 x i64> %108, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 144), align 16, !tbaa !15
  %109 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 160), align 16, !tbaa !15
  %110 = or i64 %109, 2097152
  store i64 %110, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 160), align 16, !tbaa !15
  %111 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 168), align 8, !tbaa !15
  %112 = or i64 %111, 4194304
  store i64 %112, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 168), align 8, !tbaa !15
  %113 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 176), align 16, !tbaa !15
  %114 = or i64 %113, 8388608
  store i64 %114, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 176), align 16, !tbaa !15
  br label %115

115:                                              ; preds = %83, %135
  %116 = phi i64 [ %137, %135 ], [ 0, %83 ]
  %117 = phi i64 [ %136, %135 ], [ %88, %83 ]
  %118 = icmp samesign ult i64 %116, 21
  br i1 %118, label %119, label %135

119:                                              ; preds = %115
  %120 = shl i64 %117, 13
  %121 = xor i64 %120, %117
  %122 = lshr i64 %121, 7
  %123 = xor i64 %122, %121
  %124 = shl i64 %123, 17
  %125 = xor i64 %124, %123
  %126 = lshr i64 %125, 11
  %127 = uitofp nneg i64 %126 to double
  %128 = fmul nnan double %127, f0x3CA0000000000000
  %129 = fcmp olt double %128, 5.000000e-01
  br i1 %129, label %130, label %135

130:                                              ; preds = %119
  %131 = shl nuw nsw i64 8, %116
  %132 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %116
  %133 = load i64, ptr %132, align 8, !tbaa !15
  %134 = or i64 %133, %131
  store i64 %134, ptr %132, align 8, !tbaa !15
  br label %135

135:                                              ; preds = %130, %119, %115
  %136 = phi i64 [ %117, %115 ], [ %125, %119 ], [ %125, %130 ]
  %137 = add nuw nsw i64 %116, 1
  %138 = icmp eq i64 %137, 24
  br i1 %138, label %139, label %115, !llvm.loop !17

139:                                              ; preds = %135, %160
  %140 = phi i64 [ %161, %160 ], [ %136, %135 ]
  %141 = phi i64 [ %163, %160 ], [ 0, %135 ]
  %142 = phi i64 [ %162, %160 ], [ %136, %135 ]
  %143 = icmp samesign ult i64 %141, 19
  br i1 %143, label %144, label %160

144:                                              ; preds = %139
  %145 = shl i64 %142, 13
  %146 = xor i64 %145, %142
  %147 = lshr i64 %146, 7
  %148 = xor i64 %147, %146
  %149 = shl i64 %148, 17
  %150 = xor i64 %149, %148
  %151 = lshr i64 %150, 11
  %152 = uitofp nneg i64 %151 to double
  %153 = fmul nnan double %152, f0x3CA0000000000000
  %154 = fcmp olt double %153, 5.000000e-01
  br i1 %154, label %155, label %160

155:                                              ; preds = %144
  %156 = shl nuw nsw i64 32, %141
  %157 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %141
  %158 = load i64, ptr %157, align 8, !tbaa !15
  %159 = or i64 %158, %156
  store i64 %159, ptr %157, align 8, !tbaa !15
  br label %160

160:                                              ; preds = %155, %144, %139
  %161 = phi i64 [ %140, %139 ], [ %150, %144 ], [ %150, %155 ]
  %162 = phi i64 [ %142, %139 ], [ %150, %144 ], [ %150, %155 ]
  %163 = add nuw nsw i64 %141, 1
  %164 = icmp eq i64 %163, 24
  br i1 %164, label %165, label %139, !llvm.loop !18

165:                                              ; preds = %160
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(192) @indeg, i8 0, i64 192, i1 false), !tbaa !9
  br label %166

166:                                              ; preds = %166, %165
  %167 = phi i64 [ 0, %165 ], [ %174, %166 ]
  %168 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %167
  %169 = load <2 x i64>, ptr %168, align 16, !tbaa !15
  %170 = tail call range(i64 0, 65) <2 x i64> @llvm.ctpop.v2i64(<2 x i64> %169)
  %171 = trunc nuw nsw <2 x i64> %170 to <2 x i32>
  %172 = uitofp nneg <2 x i32> %171 to <2 x double>
  %173 = getelementptr inbounds nuw [8 x i8], ptr @odeg, i64 %167
  store <2 x double> %172, ptr %173, align 16, !tbaa !9
  %174 = add nuw i64 %167, 2
  %175 = icmp eq i64 %174, 24
  br i1 %175, label %176, label %166, !llvm.loop !19

176:                                              ; preds = %166, %180
  %177 = phi i64 [ %181, %180 ], [ 0, %166 ]
  %178 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %177
  %179 = load i64, ptr %178, align 8, !tbaa !15
  br label %183

180:                                              ; preds = %201
  %181 = add nuw nsw i64 %177, 1
  %182 = icmp eq i64 %181, 24
  br i1 %182, label %204, label %176, !llvm.loop !22

183:                                              ; preds = %201, %176
  %184 = phi i64 [ 0, %176 ], [ %202, %201 ]
  %185 = shl nuw nsw i64 1, %184
  %186 = and i64 %185, %179
  %187 = icmp eq i64 %186, 0
  br i1 %187, label %192, label %188

188:                                              ; preds = %183
  %189 = getelementptr inbounds nuw [8 x i8], ptr @indeg, i64 %184
  %190 = load double, ptr %189, align 16, !tbaa !9
  %191 = fadd double %190, 1.000000e+00
  store double %191, ptr %189, align 16, !tbaa !9
  br label %192

192:                                              ; preds = %188, %183
  %193 = shl nuw nsw i64 2, %184
  %194 = and i64 %193, %179
  %195 = icmp eq i64 %194, 0
  br i1 %195, label %201, label %196

196:                                              ; preds = %192
  %197 = getelementptr inbounds nuw [8 x i8], ptr @indeg, i64 %184
  %198 = getelementptr inbounds nuw i8, ptr %197, i64 8
  %199 = load double, ptr %198, align 8, !tbaa !9
  %200 = fadd double %199, 1.000000e+00
  store double %200, ptr %198, align 8, !tbaa !9
  br label %201

201:                                              ; preds = %196, %192
  %202 = add nuw nsw i64 %184, 2
  %203 = icmp eq i64 %202, 24
  br i1 %203, label %180, label %183, !llvm.loop !23

204:                                              ; preds = %180, %219
  %205 = phi i64 [ %222, %219 ], [ 0, %180 ]
  %206 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %205
  %207 = load i64, ptr %206, align 8, !tbaa !15
  %208 = icmp eq i64 %207, 0
  br i1 %208, label %219, label %209

209:                                              ; preds = %204, %209
  %210 = phi i64 [ %214, %209 ], [ %207, %204 ]
  %211 = phi i64 [ %217, %209 ], [ 0, %204 ]
  %212 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %210, i1 true)
  %213 = add i64 %210, -1
  %214 = and i64 %213, %210
  %215 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %212
  %216 = load i64, ptr %215, align 8, !tbaa !15
  %217 = or i64 %216, %211
  %218 = icmp eq i64 %214, 0
  br i1 %218, label %219, label %209, !llvm.loop !24

219:                                              ; preds = %209, %204
  %220 = phi i64 [ 0, %204 ], [ %217, %209 ]
  %221 = getelementptr inbounds nuw [8 x i8], ptr @adj2, i64 %205
  store i64 %220, ptr %221, align 8, !tbaa !15
  %222 = add nuw nsw i64 %205, 1
  %223 = icmp eq i64 %222, 24
  br i1 %223, label %224, label %204, !llvm.loop !25

224:                                              ; preds = %219
  %225 = load <2 x double>, ptr @indeg, align 16, !tbaa !9
  %226 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 16), align 16, !tbaa !9
  %227 = load <2 x double>, ptr @odeg, align 16, !tbaa !9
  %228 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 16), align 16, !tbaa !9
  %229 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 32), align 16, !tbaa !9
  %230 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 48), align 16, !tbaa !9
  %231 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 32), align 16, !tbaa !9
  %232 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 48), align 16, !tbaa !9
  %233 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 64), align 16, !tbaa !9
  %234 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 80), align 16, !tbaa !9
  %235 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 64), align 16, !tbaa !9
  %236 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 80), align 16, !tbaa !9
  %237 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 96), align 16, !tbaa !9
  %238 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 112), align 16, !tbaa !9
  %239 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 96), align 16, !tbaa !9
  %240 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 112), align 16, !tbaa !9
  %241 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 128), align 16, !tbaa !9
  %242 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 144), align 16, !tbaa !9
  %243 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 128), align 16, !tbaa !9
  %244 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 144), align 16, !tbaa !9
  %245 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 160), align 16, !tbaa !9
  %246 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 176), align 16, !tbaa !9
  %247 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 160), align 16, !tbaa !9
  %248 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 176), align 16, !tbaa !9
  br label %249

249:                                              ; preds = %224, %249
  %250 = phi i64 [ %340, %249 ], [ 0, %224 ]
  %251 = getelementptr inbounds nuw [8 x i8], ptr @odeg, i64 %250
  %252 = load double, ptr %251, align 8, !tbaa !9
  %253 = insertelement <2 x double> poison, double %252, i64 0
  %254 = shufflevector <2 x double> %253, <2 x double> poison, <2 x i32> zeroinitializer
  %255 = getelementptr inbounds nuw [8 x i8], ptr @indeg, i64 %250
  %256 = load double, ptr %255, align 8, !tbaa !9
  %257 = insertelement <2 x double> poison, double %256, i64 0
  %258 = shufflevector <2 x double> %257, <2 x double> poison, <2 x i32> zeroinitializer
  %259 = fcmp olt <2 x double> %225, %258
  %260 = fcmp olt <2 x double> %226, %258
  %261 = zext <2 x i1> %259 to <2 x i32>
  %262 = zext <2 x i1> %260 to <2 x i32>
  %263 = fcmp olt <2 x double> %227, %254
  %264 = fcmp olt <2 x double> %228, %254
  %265 = zext <2 x i1> %263 to <2 x i32>
  %266 = zext <2 x i1> %264 to <2 x i32>
  %267 = fcmp olt <2 x double> %229, %258
  %268 = fcmp olt <2 x double> %230, %258
  %269 = zext <2 x i1> %267 to <2 x i32>
  %270 = zext <2 x i1> %268 to <2 x i32>
  %271 = add nuw nsw <2 x i32> %261, %269
  %272 = add nuw nsw <2 x i32> %262, %270
  %273 = fcmp olt <2 x double> %231, %254
  %274 = fcmp olt <2 x double> %232, %254
  %275 = zext <2 x i1> %273 to <2 x i32>
  %276 = zext <2 x i1> %274 to <2 x i32>
  %277 = add nuw nsw <2 x i32> %265, %275
  %278 = add nuw nsw <2 x i32> %266, %276
  %279 = fcmp olt <2 x double> %233, %258
  %280 = fcmp olt <2 x double> %234, %258
  %281 = zext <2 x i1> %279 to <2 x i32>
  %282 = zext <2 x i1> %280 to <2 x i32>
  %283 = add nuw nsw <2 x i32> %271, %281
  %284 = add nuw nsw <2 x i32> %272, %282
  %285 = fcmp olt <2 x double> %235, %254
  %286 = fcmp olt <2 x double> %236, %254
  %287 = zext <2 x i1> %285 to <2 x i32>
  %288 = zext <2 x i1> %286 to <2 x i32>
  %289 = add nuw nsw <2 x i32> %277, %287
  %290 = add nuw nsw <2 x i32> %278, %288
  %291 = fcmp olt <2 x double> %237, %258
  %292 = fcmp olt <2 x double> %238, %258
  %293 = zext <2 x i1> %291 to <2 x i32>
  %294 = zext <2 x i1> %292 to <2 x i32>
  %295 = add nuw nsw <2 x i32> %283, %293
  %296 = add nuw nsw <2 x i32> %284, %294
  %297 = fcmp olt <2 x double> %239, %254
  %298 = fcmp olt <2 x double> %240, %254
  %299 = zext <2 x i1> %297 to <2 x i32>
  %300 = zext <2 x i1> %298 to <2 x i32>
  %301 = add nuw nsw <2 x i32> %289, %299
  %302 = add nuw nsw <2 x i32> %290, %300
  %303 = fcmp olt <2 x double> %241, %258
  %304 = fcmp olt <2 x double> %242, %258
  %305 = zext <2 x i1> %303 to <2 x i32>
  %306 = zext <2 x i1> %304 to <2 x i32>
  %307 = add nuw nsw <2 x i32> %295, %305
  %308 = add nuw nsw <2 x i32> %296, %306
  %309 = fcmp olt <2 x double> %243, %254
  %310 = fcmp olt <2 x double> %244, %254
  %311 = zext <2 x i1> %309 to <2 x i32>
  %312 = zext <2 x i1> %310 to <2 x i32>
  %313 = add nuw nsw <2 x i32> %301, %311
  %314 = add nuw nsw <2 x i32> %302, %312
  %315 = fcmp olt <2 x double> %245, %258
  %316 = fcmp olt <2 x double> %246, %258
  %317 = zext <2 x i1> %315 to <2 x i32>
  %318 = zext <2 x i1> %316 to <2 x i32>
  %319 = add nuw nsw <2 x i32> %307, %317
  %320 = add nuw nsw <2 x i32> %308, %318
  %321 = fcmp olt <2 x double> %247, %254
  %322 = fcmp olt <2 x double> %248, %254
  %323 = zext <2 x i1> %321 to <2 x i32>
  %324 = zext <2 x i1> %322 to <2 x i32>
  %325 = add nuw nsw <2 x i32> %313, %323
  %326 = add nuw nsw <2 x i32> %314, %324
  %327 = add nuw nsw <2 x i32> %320, %319
  %328 = tail call i32 @llvm.vector.reduce.add.v2i32(<2 x i32> %327)
  %329 = add nuw nsw <2 x i32> %326, %325
  %330 = tail call i32 @llvm.vector.reduce.add.v2i32(<2 x i32> %329)
  %331 = getelementptr inbounds nuw [8 x i8], ptr @rind, i64 %250
  %332 = uitofp nneg i32 %330 to double
  %333 = uitofp nneg i32 %328 to double
  %334 = insertelement <2 x double> poison, double %333, i64 0
  %335 = insertelement <2 x double> %334, double %332, i64 1
  %336 = fdiv <2 x double> %335, splat (double 2.300000e+01)
  %337 = extractelement <2 x double> %336, i64 0
  store double %337, ptr %331, align 8, !tbaa !9
  %338 = getelementptr inbounds nuw [8 x i8], ptr @rode, i64 %250
  %339 = extractelement <2 x double> %336, i64 1
  store double %339, ptr %338, align 8, !tbaa !9
  %340 = add nuw nsw i64 %250, 1
  %341 = icmp eq i64 %340, 24
  br i1 %341, label %342, label %249, !llvm.loop !26

342:                                              ; preds = %249
  call void @llvm.lifetime.start.p0(ptr nonnull %2) #11
  br label %343

343:                                              ; preds = %342, %343
  %344 = phi i64 [ 0, %342 ], [ %374, %343 ]
  %345 = phi i64 [ %161, %342 ], [ %364, %343 ]
  %346 = shl i64 %345, 13
  %347 = xor i64 %346, %345
  %348 = lshr i64 %347, 7
  %349 = xor i64 %348, %347
  %350 = shl i64 %349, 17
  %351 = xor i64 %350, %349
  %352 = lshr i64 %351, 11
  %353 = uitofp nneg i64 %352 to double
  %354 = fmul nnan double %353, f0x3CA0000000000000
  %355 = fmul nnan double %354, 2.200000e+01
  %356 = fptosi double %355 to i32
  %357 = getelementptr inbounds nuw [8 x i8], ptr %2, i64 %344
  store i32 %356, ptr %357, align 8, !tbaa !13
  %358 = add nsw i32 %356, 1
  %359 = shl i64 %351, 13
  %360 = xor i64 %359, %351
  %361 = lshr i64 %360, 7
  %362 = xor i64 %361, %360
  %363 = shl i64 %362, 17
  %364 = xor i64 %363, %362
  %365 = lshr i64 %364, 11
  %366 = uitofp nneg i64 %365 to double
  %367 = fmul nnan double %366, f0x3CA0000000000000
  %368 = sub i32 23, %356
  %369 = sitofp i32 %368 to double
  %370 = fmul double %367, %369
  %371 = fptosi double %370 to i32
  %372 = add nsw i32 %358, %371
  %373 = getelementptr inbounds nuw i8, ptr %357, i64 4
  store i32 %372, ptr %373, align 4, !tbaa !13
  %374 = add nuw nsw i64 %344, 1
  %375 = icmp eq i64 %374, 8
  br i1 %375, label %381, label %343, !llvm.loop !27

376:                                              ; preds = %515
  %377 = fmul double %524, 1.250000e-01
  %378 = getelementptr inbounds nuw [8 x i8], ptr %76, i64 %84
  store double %377, ptr %378, align 8, !tbaa !9
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #11
  %379 = add nuw nsw i64 %84, 1
  %380 = icmp eq i64 %379, 50
  br i1 %380, label %82, label %83, !llvm.loop !28

381:                                              ; preds = %343, %515
  %382 = phi i64 [ %525, %515 ], [ 0, %343 ]
  %383 = phi i32 [ %516, %515 ], [ %85, %343 ]
  %384 = phi double [ %524, %515 ], [ 0.000000e+00, %343 ]
  %385 = phi i32 [ %517, %515 ], [ %85, %343 ]
  %386 = phi <12 x i32> [ %518, %515 ], [ %86, %343 ]
  %387 = getelementptr inbounds nuw [8 x i8], ptr %2, i64 %382
  %388 = load i32, ptr %387, align 8, !tbaa !13
  %389 = getelementptr inbounds nuw i8, ptr %387, i64 4
  %390 = load i32, ptr %389, align 4, !tbaa !13
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(4032) @memo, i8 -1, i64 4032, i1 false), !tbaa !29
  store i32 0, ptr @expcnt, align 4, !tbaa !13
  %391 = tail call fastcc i32 @dfs(i32 noundef %388, i32 noundef %390, i32 noundef 6, i32 noundef -1)
  %392 = load i32, ptr @expcnt, align 4, !tbaa !13
  store i32 0, ptr @nrec, align 4, !tbaa !13
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(4032) @memo, i8 -1, i64 4032, i1 false), !tbaa !29
  store i32 0, ptr @expcnt, align 4, !tbaa !13
  %393 = tail call fastcc i32 @dfs(i32 noundef %388, i32 noundef %390, i32 noundef 6, i32 noundef %81)
  %394 = load i32, ptr @expcnt, align 4, !tbaa !13
  %395 = load i32, ptr @nrec, align 4, !tbaa !13
  %396 = icmp sgt i32 %395, 0
  br i1 %396, label %397, label %515

397:                                              ; preds = %381
  %398 = zext nneg i32 %395 to i64
  br label %403

399:                                              ; preds = %509
  %400 = shufflevector <12 x i32> %466, <12 x i32> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 3>
  store <4 x i32> %400, ptr %78, align 16, !tbaa !13
  %401 = shufflevector <12 x i32> %466, <12 x i32> poison, <4 x i32> <i32 4, i32 5, i32 6, i32 7>
  store <4 x i32> %401, ptr %79, align 16, !tbaa !13
  %402 = shufflevector <12 x i32> %466, <12 x i32> poison, <4 x i32> <i32 8, i32 9, i32 10, i32 11>
  store <4 x i32> %402, ptr %80, align 16, !tbaa !13
  br label %515

403:                                              ; preds = %509, %397
  %404 = phi i32 [ %383, %397 ], [ %510, %509 ]
  %405 = phi i32 [ %385, %397 ], [ %511, %509 ]
  %406 = phi i64 [ 0, %397 ], [ %513, %509 ]
  %407 = phi i32 [ %385, %397 ], [ %512, %509 ]
  %408 = phi <12 x i32> [ %386, %397 ], [ %466, %509 ]
  %409 = getelementptr inbounds nuw [16 x i8], ptr @rec, i64 %406
  %410 = load i32, ptr %409, align 16, !tbaa !13
  %411 = getelementptr inbounds nuw i8, ptr %409, i64 4
  %412 = load i32, ptr %411, align 4, !tbaa !13
  %413 = getelementptr inbounds nuw i8, ptr %409, i64 8
  %414 = load i32, ptr %413, align 8, !tbaa !13
  %415 = getelementptr inbounds nuw i8, ptr %409, i64 12
  %416 = load i32, ptr %415, align 4, !tbaa !13
  %417 = mul nsw i32 %410, 24
  %418 = add nsw i32 %417, %412
  %419 = mul nsw i32 %418, 7
  %420 = add nsw i32 %419, %416
  %421 = sext i32 %420 to i64
  %422 = getelementptr inbounds i8, ptr @memo, i64 %421
  %423 = load i8, ptr %422, align 1, !tbaa !29
  %424 = icmp eq i8 %423, 1
  tail call fastcc void @phi(i32 noundef %410, i32 noundef %412, i32 noundef %414, i32 noundef %416, i32 noundef range(i32 0, 2) %81)
  %425 = uitofp i1 %424 to double
  %426 = load double, ptr getelementptr inbounds nuw (i8, ptr @feat, i64 8), align 8, !tbaa !9
  %427 = load <12 x double>, ptr @feat, align 128, !tbaa !9
  %428 = load double, ptr getelementptr inbounds nuw (i8, ptr @feat, i64 24), align 8, !tbaa !9
  %429 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @feat, i64 40), align 8
  %430 = load double, ptr getelementptr inbounds nuw (i8, ptr @feat, i64 56), align 8, !tbaa !9
  %431 = shufflevector <12 x i32> %408, <12 x i32> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 3>
  %432 = sitofp <4 x i32> %431 to <4 x double>
  %433 = shufflevector <12 x double> %427, <12 x double> poison, <4 x i32> <i32 0, i32 poison, i32 2, i32 poison>
  %434 = insertelement <4 x double> %433, double %426, i64 1
  %435 = insertelement <4 x double> %434, double %428, i64 3
  %436 = fmul <4 x double> %435, %432
  %437 = fdiv <4 x double> %436, splat (double 1.000000e+03)
  %438 = shufflevector <12 x double> %427, <12 x double> poison, <6 x i32> <i32 4, i32 6, i32 8, i32 9, i32 10, i32 11>
  %439 = insertelement <2 x double> %429, double %430, i64 1
  %440 = shufflevector <2 x double> %439, <2 x double> poison, <6 x i32> <i32 0, i32 1, i32 poison, i32 poison, i32 poison, i32 poison>
  %441 = shufflevector <6 x double> %438, <6 x double> %440, <8 x i32> <i32 0, i32 6, i32 1, i32 7, i32 2, i32 3, i32 4, i32 5>
  %442 = shufflevector <12 x i32> %408, <12 x i32> poison, <8 x i32> <i32 4, i32 5, i32 6, i32 7, i32 8, i32 9, i32 10, i32 11>
  %443 = sitofp <8 x i32> %442 to <8 x double>
  %444 = fmul <8 x double> %441, %443
  %445 = fdiv <8 x double> %444, splat (double 1.000000e+03)
  %446 = extractelement <4 x double> %437, i64 0
  %447 = fadd double %446, 0.000000e+00
  %448 = extractelement <4 x double> %437, i64 1
  %449 = fadd double %447, %448
  %450 = extractelement <4 x double> %437, i64 2
  %451 = fadd double %449, %450
  %452 = extractelement <4 x double> %437, i64 3
  %453 = fadd double %451, %452
  %454 = tail call double @llvm.vector.reduce.fadd.v8f64(double %453, <8 x double> %445)
  %455 = fneg double %454
  %456 = tail call double @exp(double noundef %455) #11
  %457 = fadd double %456, 1.000000e+00
  %458 = fdiv double 1.000000e+00, %457
  %459 = fsub double %425, %458
  %460 = insertelement <12 x double> poison, double %459, i64 0
  %461 = shufflevector <12 x double> %460, <12 x double> poison, <12 x i32> zeroinitializer
  %462 = fmul <12 x double> %427, %461
  %463 = fmul <12 x double> %462, splat (double 5.000000e-02)
  %464 = fmul <12 x double> %463, splat (double 1.000000e+03)
  %465 = fptosi <12 x double> %464 to <12 x i32>
  %466 = add nsw <12 x i32> %408, %465
  br i1 %75, label %509, label %467

467:                                              ; preds = %403
  %468 = sext i32 %410 to i64
  %469 = getelementptr inbounds [8 x i8], ptr @adj, i64 %468
  %470 = load i64, ptr %469, align 8, !tbaa !15
  %471 = zext nneg i32 %412 to i64
  %472 = lshr i64 %470, %471
  %473 = trunc i64 %472 to i32
  %474 = and i32 %473, 1
  %475 = sext i32 %412 to i64
  %476 = getelementptr inbounds [8 x i8], ptr @adj, i64 %475
  %477 = load i64, ptr %476, align 8, !tbaa !15
  %478 = zext nneg i32 %414 to i64
  %479 = shl nuw i64 1, %478
  %480 = and i64 %477, %479
  %481 = icmp eq i64 %480, 0
  %482 = or disjoint i32 %474, 2
  %483 = select i1 %481, i32 %474, i32 %482
  %484 = getelementptr inbounds [8 x i8], ptr @adj2, i64 %468
  %485 = load i64, ptr %484, align 8, !tbaa !15
  %486 = shl nuw i64 1, %471
  %487 = and i64 %485, %486
  %488 = icmp eq i64 %487, 0
  %489 = or disjoint i32 %483, 4
  %490 = select i1 %488, i32 %483, i32 %489
  %491 = getelementptr inbounds [8 x i8], ptr @adj2, i64 %475
  %492 = load i64, ptr %491, align 8, !tbaa !15
  %493 = and i64 %492, %479
  %494 = icmp eq i64 %493, 0
  %495 = or disjoint i32 %490, 8
  %496 = select i1 %494, i32 %490, i32 %495
  %497 = zext nneg i32 %496 to i64
  %498 = getelementptr inbounds nuw [4 x i8], ptr @sig_tot, i64 %497
  %499 = load i32, ptr %498, align 4, !tbaa !13
  %500 = add nsw i32 %499, 1
  store i32 %500, ptr %498, align 4, !tbaa !13
  br i1 %424, label %501, label %505

501:                                              ; preds = %467
  %502 = getelementptr inbounds nuw [4 x i8], ptr @sig_succ, i64 %497
  %503 = load i32, ptr %502, align 4, !tbaa !13
  %504 = add nsw i32 %503, 1
  store i32 %504, ptr %502, align 4, !tbaa !13
  br label %505

505:                                              ; preds = %501, %467
  %506 = icmp eq i32 %499, 0
  br i1 %506, label %507, label %509

507:                                              ; preds = %505
  %508 = add nsw i32 %407, 1
  store i32 %508, ptr @libsize, align 4, !tbaa !13
  br label %509

509:                                              ; preds = %507, %505, %403
  %510 = phi i32 [ %404, %505 ], [ %508, %507 ], [ %404, %403 ]
  %511 = phi i32 [ %405, %505 ], [ %508, %507 ], [ %405, %403 ]
  %512 = phi i32 [ %407, %505 ], [ %508, %507 ], [ %407, %403 ]
  %513 = add nuw nsw i64 %406, 1
  %514 = icmp eq i64 %513, %398
  br i1 %514, label %399, label %403, !llvm.loop !30

515:                                              ; preds = %381, %399
  %516 = phi i32 [ %383, %381 ], [ %510, %399 ]
  %517 = phi i32 [ %385, %381 ], [ %511, %399 ]
  %518 = phi <12 x i32> [ %386, %381 ], [ %466, %399 ]
  %519 = icmp sgt i32 %392, 0
  %520 = sitofp i32 %394 to double
  %521 = uitofp nneg i32 %392 to double
  %522 = fdiv double %520, %521
  %523 = select i1 %519, double %522, double 1.000000e+00
  %524 = fadd double %384, %523
  %525 = add nuw nsw i64 %382, 1
  %526 = icmp eq i64 %525, 8
  br i1 %526, label %376, label %381, !llvm.loop !31

527:                                              ; preds = %607
  %528 = load double, ptr %1, align 16, !tbaa !9
  %529 = load double, ptr %73, align 16, !tbaa !9
  %530 = load i32, ptr @libsize, align 4, !tbaa !13
  %531 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str, i32 noundef 0, double noundef %528, double noundef %529, i32 noundef %530)
  %532 = getelementptr inbounds nuw i8, ptr %1, i64 56
  %533 = load double, ptr %532, align 8, !tbaa !9
  %534 = getelementptr inbounds nuw i8, ptr %1, i64 456
  %535 = load double, ptr %534, align 8, !tbaa !9
  %536 = load i32, ptr @libsize, align 4, !tbaa !13
  %537 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str, i32 noundef 7, double noundef %533, double noundef %535, i32 noundef %536)
  %538 = getelementptr inbounds nuw i8, ptr %1, i64 112
  %539 = load double, ptr %538, align 16, !tbaa !9
  %540 = getelementptr inbounds nuw i8, ptr %1, i64 512
  %541 = load double, ptr %540, align 16, !tbaa !9
  %542 = load i32, ptr @libsize, align 4, !tbaa !13
  %543 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str, i32 noundef 14, double noundef %539, double noundef %541, i32 noundef %542)
  %544 = getelementptr inbounds nuw i8, ptr %1, i64 168
  %545 = load double, ptr %544, align 8, !tbaa !9
  %546 = getelementptr inbounds nuw i8, ptr %1, i64 568
  %547 = load double, ptr %546, align 8, !tbaa !9
  %548 = load i32, ptr @libsize, align 4, !tbaa !13
  %549 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str, i32 noundef 21, double noundef %545, double noundef %547, i32 noundef %548)
  %550 = getelementptr inbounds nuw i8, ptr %1, i64 224
  %551 = load double, ptr %550, align 16, !tbaa !9
  %552 = getelementptr inbounds nuw i8, ptr %1, i64 624
  %553 = load double, ptr %552, align 16, !tbaa !9
  %554 = load i32, ptr @libsize, align 4, !tbaa !13
  %555 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str, i32 noundef 28, double noundef %551, double noundef %553, i32 noundef %554)
  %556 = getelementptr inbounds nuw i8, ptr %1, i64 280
  %557 = load double, ptr %556, align 8, !tbaa !9
  %558 = getelementptr inbounds nuw i8, ptr %1, i64 680
  %559 = load double, ptr %558, align 8, !tbaa !9
  %560 = load i32, ptr @libsize, align 4, !tbaa !13
  %561 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str, i32 noundef 35, double noundef %557, double noundef %559, i32 noundef %560)
  %562 = getelementptr inbounds nuw i8, ptr %1, i64 336
  %563 = load double, ptr %562, align 16, !tbaa !9
  %564 = getelementptr inbounds nuw i8, ptr %1, i64 736
  %565 = load double, ptr %564, align 16, !tbaa !9
  %566 = load i32, ptr @libsize, align 4, !tbaa !13
  %567 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str, i32 noundef 42, double noundef %563, double noundef %565, i32 noundef %566)
  %568 = getelementptr inbounds nuw i8, ptr %1, i64 392
  %569 = load double, ptr %568, align 8, !tbaa !9
  %570 = getelementptr inbounds nuw i8, ptr %1, i64 792
  %571 = load double, ptr %570, align 8, !tbaa !9
  %572 = load i32, ptr @libsize, align 4, !tbaa !13
  %573 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str, i32 noundef 49, double noundef %569, double noundef %571, i32 noundef %572)
  %574 = fneg <2 x double> %64
  %575 = shufflevector <2 x double> %64, <2 x double> poison, <2 x i32> <i32 1, i32 1>
  %576 = fmul <2 x double> %575, %574
  %577 = insertelement <2 x double> poison, double %65, i64 0
  %578 = insertelement <2 x double> %577, double %69, i64 1
  %579 = tail call <2 x double> @llvm.fmuladd.v2f64(<2 x double> %578, <2 x double> splat (double 4.000000e+01), <2 x double> %576)
  %580 = extractelement <2 x double> %579, i64 0
  %581 = extractelement <2 x double> %579, i64 1
  %582 = fdiv double %580, %581
  %583 = fneg <2 x double> %30
  %584 = shufflevector <2 x double> %30, <2 x double> poison, <2 x i32> <i32 1, i32 1>
  %585 = fmul <2 x double> %584, %583
  %586 = insertelement <2 x double> poison, double %31, i64 0
  %587 = insertelement <2 x double> %586, double %35, i64 1
  %588 = tail call <2 x double> @llvm.fmuladd.v2f64(<2 x double> %587, <2 x double> splat (double 4.000000e+01), <2 x double> %585)
  %589 = fdiv <2 x double> %648, splat (double 4.000000e+01)
  %590 = extractelement <2 x double> %589, i64 0
  %591 = extractelement <2 x double> %589, i64 1
  %592 = fsub double %591, %590
  %593 = insertelement <2 x double> %588, double %592, i64 1
  %594 = shufflevector <2 x double> %588, <2 x double> %589, <2 x i32> <i32 1, i32 3>
  %595 = fdiv <2 x double> %593, %594
  %596 = extractelement <2 x double> %595, i64 1
  %597 = fmul double %596, 1.000000e+02
  %598 = load i32, ptr @libsize, align 4, !tbaa !13
  %599 = extractelement <2 x double> %595, i64 0
  %600 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.1, double noundef %591, double noundef %590, double noundef %597, double noundef %599, double noundef %582, i32 noundef %598)
  %601 = fcmp olt double %582, 0.000000e+00
  %602 = fmul double %591, f0x3FEE666666666666
  %603 = fcmp olt double %590, %602
  %604 = and i1 %601, %603
  %605 = select i1 %604, ptr @.str.3, ptr @.str.4
  %606 = tail call i32 @puts(ptr nonnull dereferenceable(1) %605)
  call void @llvm.lifetime.end.p0(ptr nonnull %1) #11
  ret i32 0

607:                                              ; preds = %607, %72
  %608 = phi i64 [ 10, %72 ], [ %649, %607 ]
  %609 = phi <2 x double> [ zeroinitializer, %72 ], [ %648, %607 ]
  %610 = getelementptr inbounds nuw [8 x i8], ptr %1, i64 %608
  %611 = load double, ptr %610, align 8, !tbaa !9
  %612 = getelementptr inbounds nuw [8 x i8], ptr %73, i64 %608
  %613 = load double, ptr %612, align 8, !tbaa !9
  %614 = insertelement <2 x double> poison, double %613, i64 0
  %615 = insertelement <2 x double> %614, double %611, i64 1
  %616 = fadd <2 x double> %609, %615
  %617 = add nuw nsw i64 %608, 1
  %618 = getelementptr inbounds nuw [8 x i8], ptr %1, i64 %617
  %619 = load double, ptr %618, align 8, !tbaa !9
  %620 = getelementptr inbounds nuw [8 x i8], ptr %73, i64 %617
  %621 = load double, ptr %620, align 8, !tbaa !9
  %622 = insertelement <2 x double> poison, double %621, i64 0
  %623 = insertelement <2 x double> %622, double %619, i64 1
  %624 = fadd <2 x double> %616, %623
  %625 = add nuw nsw i64 %608, 2
  %626 = getelementptr inbounds nuw [8 x i8], ptr %1, i64 %625
  %627 = load double, ptr %626, align 8, !tbaa !9
  %628 = getelementptr inbounds nuw [8 x i8], ptr %73, i64 %625
  %629 = load double, ptr %628, align 8, !tbaa !9
  %630 = insertelement <2 x double> poison, double %629, i64 0
  %631 = insertelement <2 x double> %630, double %627, i64 1
  %632 = fadd <2 x double> %624, %631
  %633 = add nuw nsw i64 %608, 3
  %634 = getelementptr inbounds nuw [8 x i8], ptr %1, i64 %633
  %635 = load double, ptr %634, align 8, !tbaa !9
  %636 = getelementptr inbounds nuw [8 x i8], ptr %73, i64 %633
  %637 = load double, ptr %636, align 8, !tbaa !9
  %638 = insertelement <2 x double> poison, double %637, i64 0
  %639 = insertelement <2 x double> %638, double %635, i64 1
  %640 = fadd <2 x double> %632, %639
  %641 = add nuw nsw i64 %608, 4
  %642 = getelementptr inbounds nuw [8 x i8], ptr %1, i64 %641
  %643 = load double, ptr %642, align 8, !tbaa !9
  %644 = getelementptr inbounds nuw [8 x i8], ptr %73, i64 %641
  %645 = load double, ptr %644, align 8, !tbaa !9
  %646 = insertelement <2 x double> poison, double %645, i64 0
  %647 = insertelement <2 x double> %646, double %643, i64 1
  %648 = fadd <2 x double> %640, %647
  %649 = add nuw nsw i64 %608, 5
  %650 = icmp eq i64 %649, 50
  br i1 %650, label %527, label %607, !llvm.loop !32
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #2

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nofree nosync nounwind sspstrong memory(readwrite, inaccessiblemem: none, target_mem: none) uwtable
define internal fastcc range(i32 -128, 128) i32 @dfs(i32 noundef %0, i32 noundef %1, i32 noundef range(i32 -1, 7) %2, i32 noundef range(i32 -1, 2) %3) unnamed_addr #3 {
  %5 = alloca [24 x i32], align 16
  %6 = alloca [24 x double], align 16
  %7 = mul nsw i32 %0, 24
  %8 = add nsw i32 %7, %1
  %9 = mul nsw i32 %8, 7
  %10 = add nsw i32 %9, %2
  %11 = sext i32 %10 to i64
  %12 = getelementptr inbounds i8, ptr @memo, i64 %11
  %13 = load i8, ptr %12, align 1, !tbaa !29
  %14 = icmp eq i8 %13, -1
  br i1 %14, label %17, label %15

15:                                               ; preds = %4
  %16 = sext i8 %13 to i32
  br label %158

17:                                               ; preds = %4
  %18 = load i32, ptr @expcnt, align 4, !tbaa !13
  %19 = add nsw i32 %18, 1
  store i32 %19, ptr @expcnt, align 4, !tbaa !13
  %20 = icmp eq i32 %2, 0
  br i1 %20, label %21, label %25

21:                                               ; preds = %17
  %22 = icmp eq i32 %0, %1
  %23 = zext i1 %22 to i32
  %24 = zext i1 %22 to i8
  store i8 %24, ptr %12, align 1, !tbaa !29
  br label %158

25:                                               ; preds = %17
  %26 = sext i32 %0 to i64
  %27 = getelementptr inbounds [8 x i8], ptr @adj, i64 %26
  %28 = load i64, ptr %27, align 8, !tbaa !15
  %29 = zext nneg i32 %1 to i64
  %30 = shl nuw i64 1, %29
  %31 = and i64 %28, %30
  %32 = icmp eq i64 %31, 0
  br i1 %32, label %34, label %33

33:                                               ; preds = %25
  store i8 1, ptr %12, align 1, !tbaa !29
  br label %158

34:                                               ; preds = %25
  %35 = icmp slt i32 %2, 2
  br i1 %35, label %36, label %37

36:                                               ; preds = %34
  store i8 0, ptr %12, align 1, !tbaa !29
  br label %158

37:                                               ; preds = %34
  %38 = lshr i32 %2, 1
  call void @llvm.lifetime.start.p0(ptr nonnull %5) #11
  call void @llvm.lifetime.start.p0(ptr nonnull %6) #11
  %39 = icmp eq i32 %3, 1
  %40 = zext i1 %39 to i32
  %41 = icmp slt i32 %3, 0
  %42 = zext nneg i32 %3 to i64
  %43 = getelementptr inbounds nuw [48 x i8], ptr @W, i64 %42
  %44 = getelementptr inbounds nuw i8, ptr %43, i64 4
  %45 = getelementptr inbounds nuw i8, ptr %43, i64 12
  %46 = getelementptr inbounds nuw i8, ptr %43, i64 20
  %47 = getelementptr inbounds nuw i8, ptr %43, i64 28
  %48 = getelementptr inbounds nuw i8, ptr %43, i64 32
  br label %52

49:                                               ; preds = %98
  %50 = sub nsw i32 %2, %38
  %51 = icmp sgt i32 %3, -1
  br i1 %51, label %103, label %127

52:                                               ; preds = %37, %98
  %53 = phi i64 [ 0, %37 ], [ %101, %98 ]
  %54 = getelementptr inbounds nuw [4 x i8], ptr %5, i64 %53
  %55 = trunc nuw nsw i64 %53 to i32
  store i32 %55, ptr %54, align 4, !tbaa !13
  tail call fastcc void @phi(i32 noundef %0, i32 noundef %55, i32 noundef %1, i32 noundef %38, i32 noundef %40)
  br i1 %41, label %98, label %56

56:                                               ; preds = %52
  %57 = load i32, ptr %43, align 16, !tbaa !13
  %58 = sitofp i32 %57 to double
  %59 = load double, ptr @feat, align 128, !tbaa !9
  %60 = load <2 x i32>, ptr %44, align 4, !tbaa !13
  %61 = sitofp <2 x i32> %60 to <2 x double>
  %62 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @feat, i64 8), align 8, !tbaa !9
  %63 = load <2 x i32>, ptr %45, align 4, !tbaa !13
  %64 = sitofp <2 x i32> %63 to <2 x double>
  %65 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @feat, i64 24), align 8, !tbaa !9
  %66 = load <2 x i32>, ptr %46, align 4, !tbaa !13
  %67 = sitofp <2 x i32> %66 to <2 x double>
  %68 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @feat, i64 40), align 8, !tbaa !9
  %69 = insertelement <8 x double> <double poison, double 0.000000e+00, double poison, double poison, double poison, double poison, double poison, double poison>, double %59, i64 0
  %70 = shufflevector <2 x double> %68, <2 x double> poison, <8 x i32> <i32 0, i32 1, i32 poison, i32 poison, i32 poison, i32 poison, i32 poison, i32 poison>
  %71 = shufflevector <8 x double> %69, <8 x double> %70, <8 x i32> <i32 0, i32 1, i32 poison, i32 poison, i32 poison, i32 poison, i32 8, i32 9>
  %72 = shufflevector <2 x double> %65, <2 x double> poison, <8 x i32> <i32 0, i32 1, i32 poison, i32 poison, i32 poison, i32 poison, i32 poison, i32 poison>
  %73 = shufflevector <8 x double> %71, <8 x double> %72, <8 x i32> <i32 0, i32 1, i32 poison, i32 poison, i32 8, i32 9, i32 6, i32 7>
  %74 = shufflevector <2 x double> %62, <2 x double> poison, <8 x i32> <i32 0, i32 1, i32 poison, i32 poison, i32 poison, i32 poison, i32 poison, i32 poison>
  %75 = shufflevector <8 x double> %73, <8 x double> %74, <8 x i32> <i32 0, i32 1, i32 8, i32 9, i32 4, i32 5, i32 6, i32 7>
  %76 = insertelement <8 x double> <double poison, double 1.000000e+00, double poison, double poison, double poison, double poison, double poison, double poison>, double %58, i64 0
  %77 = shufflevector <2 x double> %67, <2 x double> poison, <8 x i32> <i32 0, i32 1, i32 poison, i32 poison, i32 poison, i32 poison, i32 poison, i32 poison>
  %78 = shufflevector <8 x double> %76, <8 x double> %77, <8 x i32> <i32 0, i32 1, i32 poison, i32 poison, i32 poison, i32 poison, i32 8, i32 9>
  %79 = shufflevector <2 x double> %64, <2 x double> poison, <8 x i32> <i32 0, i32 1, i32 poison, i32 poison, i32 poison, i32 poison, i32 poison, i32 poison>
  %80 = shufflevector <8 x double> %78, <8 x double> %79, <8 x i32> <i32 0, i32 1, i32 poison, i32 poison, i32 8, i32 9, i32 6, i32 7>
  %81 = shufflevector <2 x double> %61, <2 x double> poison, <8 x i32> <i32 0, i32 1, i32 poison, i32 poison, i32 poison, i32 poison, i32 poison, i32 poison>
  %82 = shufflevector <8 x double> %80, <8 x double> %81, <8 x i32> <i32 0, i32 1, i32 8, i32 9, i32 4, i32 5, i32 6, i32 7>
  %83 = fmul <8 x double> %75, %82
  %84 = fdiv <8 x double> %83, <double 1.000000e+03, double 1.000000e+00, double 1.000000e+03, double 1.000000e+03, double 1.000000e+03, double 1.000000e+03, double 1.000000e+03, double 1.000000e+03>
  %85 = load i32, ptr %47, align 4, !tbaa !13
  %86 = sitofp i32 %85 to double
  %87 = load double, ptr getelementptr inbounds nuw (i8, ptr @feat, i64 56), align 8, !tbaa !9
  %88 = fmul double %87, %86
  %89 = fdiv double %88, 1.000000e+03
  %90 = load <4 x i32>, ptr %48, align 16, !tbaa !13
  %91 = sitofp <4 x i32> %90 to <4 x double>
  %92 = load <4 x double>, ptr getelementptr inbounds nuw (i8, ptr @feat, i64 64), align 64, !tbaa !9
  %93 = fmul <4 x double> %92, %91
  %94 = fdiv <4 x double> %93, splat (double 1.000000e+03)
  %95 = tail call double @llvm.vector.reduce.fadd.v8f64(double -0.000000e+00, <8 x double> %84)
  %96 = fadd double %95, %89
  %97 = tail call double @llvm.vector.reduce.fadd.v4f64(double %96, <4 x double> %94)
  br label %98

98:                                               ; preds = %52, %56
  %99 = phi double [ %97, %56 ], [ 0.000000e+00, %52 ]
  %100 = getelementptr inbounds nuw [8 x i8], ptr %6, i64 %53
  store double %99, ptr %100, align 8, !tbaa !9
  %101 = add nuw nsw i64 %53, 1
  %102 = icmp eq i64 %101, 24
  br i1 %102, label %49, label %52, !llvm.loop !33

103:                                              ; preds = %49, %121
  %104 = phi i64 [ %125, %121 ], [ 1, %49 ]
  %105 = getelementptr inbounds nuw [4 x i8], ptr %5, i64 %104
  %106 = load i32, ptr %105, align 4, !tbaa !13
  %107 = getelementptr inbounds nuw [8 x i8], ptr %6, i64 %104
  %108 = load double, ptr %107, align 8, !tbaa !9
  br label %109

109:                                              ; preds = %103, %115
  %110 = phi i64 [ %104, %103 ], [ %111, %115 ]
  %111 = add nsw i64 %110, -1
  %112 = getelementptr inbounds nuw [8 x i8], ptr %6, i64 %111
  %113 = load double, ptr %112, align 8, !tbaa !9
  %114 = fcmp olt double %113, %108
  br i1 %114, label %115, label %121

115:                                              ; preds = %109
  %116 = getelementptr inbounds nuw [4 x i8], ptr %5, i64 %111
  %117 = load i32, ptr %116, align 4, !tbaa !13
  %118 = getelementptr inbounds nuw [4 x i8], ptr %5, i64 %110
  store i32 %117, ptr %118, align 4, !tbaa !13
  %119 = getelementptr inbounds nuw [8 x i8], ptr %6, i64 %110
  store double %113, ptr %119, align 8, !tbaa !9
  %120 = icmp sgt i64 %110, 1
  br i1 %120, label %109, label %121, !llvm.loop !34

121:                                              ; preds = %115, %109
  %122 = phi i64 [ 0, %115 ], [ %110, %109 ]
  %123 = getelementptr inbounds [4 x i8], ptr %5, i64 %122
  store i32 %106, ptr %123, align 4, !tbaa !13
  %124 = getelementptr inbounds [8 x i8], ptr %6, i64 %122
  store double %108, ptr %124, align 8, !tbaa !9
  %125 = add nuw nsw i64 %104, 1
  %126 = icmp eq i64 %125, 24
  br i1 %126, label %127, label %103, !llvm.loop !35

127:                                              ; preds = %121, %49
  br label %128

128:                                              ; preds = %127, %152
  %129 = phi i64 [ %153, %152 ], [ 0, %127 ]
  %130 = getelementptr inbounds nuw [4 x i8], ptr %5, i64 %129
  %131 = load i32, ptr %130, align 4, !tbaa !13
  %132 = icmp eq i32 %131, %0
  %133 = icmp eq i32 %131, %1
  %134 = or i1 %132, %133
  br i1 %134, label %152, label %135

135:                                              ; preds = %128
  %136 = load i32, ptr @nrec, align 4
  %137 = icmp slt i32 %136, 8192
  %138 = select i1 %51, i1 %137, i1 false
  br i1 %138, label %139, label %146

139:                                              ; preds = %135
  %140 = sext i32 %136 to i64
  %141 = getelementptr inbounds [16 x i8], ptr @rec, i64 %140
  store i32 %0, ptr %141, align 16, !tbaa !13
  %142 = getelementptr inbounds nuw i8, ptr %141, i64 4
  store i32 %131, ptr %142, align 4, !tbaa !13
  %143 = getelementptr inbounds nuw i8, ptr %141, i64 8
  store i32 %1, ptr %143, align 8, !tbaa !13
  %144 = getelementptr inbounds nuw i8, ptr %141, i64 12
  store i32 %38, ptr %144, align 4, !tbaa !13
  %145 = add nsw i32 %136, 1
  store i32 %145, ptr @nrec, align 4, !tbaa !13
  br label %146

146:                                              ; preds = %139, %135
  %147 = tail call fastcc i32 @dfs(i32 noundef %0, i32 noundef %131, i32 noundef %38, i32 noundef %3)
  %148 = icmp eq i32 %147, 0
  br i1 %148, label %152, label %149

149:                                              ; preds = %146
  %150 = tail call fastcc i32 @dfs(i32 noundef %131, i32 noundef %1, i32 noundef %50, i32 noundef %3)
  %151 = icmp eq i32 %150, 0
  br i1 %151, label %152, label %155

152:                                              ; preds = %128, %149, %146
  %153 = add nuw nsw i64 %129, 1
  %154 = icmp eq i64 %153, 24
  br i1 %154, label %155, label %128, !llvm.loop !36

155:                                              ; preds = %152, %149
  %156 = phi i8 [ 1, %149 ], [ 0, %152 ]
  %157 = phi i32 [ 1, %149 ], [ 0, %152 ]
  store i8 %156, ptr %12, align 1, !tbaa !29
  call void @llvm.lifetime.end.p0(ptr nonnull %6) #11
  call void @llvm.lifetime.end.p0(ptr nonnull %5) #11
  br label %158

158:                                              ; preds = %155, %36, %33, %21, %15
  %159 = phi i32 [ %16, %15 ], [ %23, %21 ], [ 1, %33 ], [ 0, %36 ], [ %157, %155 ]
  ret i32 %159
}

; Function Attrs: nofree nounwind
declare noundef i32 @printf(ptr noundef readonly captures(none), ...) local_unnamed_addr #4

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.cttz.i64(i64, i1 immarg) #5

; Function Attrs: mustprogress nofree norecurse nosync nounwind sspstrong willreturn memory(readwrite, argmem: none, inaccessiblemem: none, target_mem: none) uwtable
define internal fastcc void @phi(i32 noundef %0, i32 noundef %1, i32 noundef %2, i32 noundef %3, i32 noundef range(i32 0, 2) %4) unnamed_addr #6 {
  %6 = sitofp i32 %3 to double
  %7 = sext i32 %0 to i64
  %8 = getelementptr inbounds [8 x i8], ptr @adj, i64 %7
  %9 = load i64, ptr %8, align 8, !tbaa !15
  %10 = zext nneg i32 %1 to i64
  %11 = lshr i64 %9, %10
  %12 = trunc i64 %11 to i32
  %13 = and i32 %12, 1
  %14 = uitofp nneg i32 %13 to double
  store double %14, ptr getelementptr inbounds nuw (i8, ptr @feat, i64 8), align 8, !tbaa !9
  %15 = sext i32 %1 to i64
  %16 = getelementptr inbounds [8 x i8], ptr @adj, i64 %15
  %17 = load i64, ptr %16, align 8, !tbaa !15
  %18 = zext nneg i32 %2 to i64
  %19 = lshr i64 %17, %18
  %20 = trunc i64 %19 to i32
  %21 = and i32 %20, 1
  %22 = uitofp nneg i32 %21 to double
  store double %22, ptr getelementptr inbounds nuw (i8, ptr @feat, i64 16), align 16, !tbaa !9
  %23 = getelementptr inbounds [8 x i8], ptr @adj2, i64 %7
  %24 = load i64, ptr %23, align 8, !tbaa !15
  %25 = lshr i64 %24, %10
  %26 = trunc i64 %25 to i32
  %27 = and i32 %26, 1
  %28 = uitofp nneg i32 %27 to double
  store double %28, ptr getelementptr inbounds nuw (i8, ptr @feat, i64 24), align 8, !tbaa !9
  %29 = getelementptr inbounds [8 x i8], ptr @adj2, i64 %15
  %30 = load i64, ptr %29, align 8, !tbaa !15
  %31 = lshr i64 %30, %18
  %32 = trunc i64 %31 to i32
  %33 = and i32 %32, 1
  %34 = uitofp nneg i32 %33 to double
  store double %34, ptr getelementptr inbounds nuw (i8, ptr @feat, i64 32), align 32, !tbaa !9
  %35 = getelementptr inbounds [8 x i8], ptr @indeg, i64 %15
  %36 = load double, ptr %35, align 8, !tbaa !9
  %37 = getelementptr inbounds [8 x i8], ptr @odeg, i64 %15
  %38 = load double, ptr %37, align 8, !tbaa !9
  %39 = insertelement <2 x double> poison, double %36, i64 0
  %40 = insertelement <2 x double> %39, double %38, i64 1
  %41 = fdiv <2 x double> %40, splat (double 2.400000e+01)
  store <2 x double> %41, ptr getelementptr inbounds nuw (i8, ptr @feat, i64 40), align 8, !tbaa !9
  %42 = getelementptr inbounds [8 x i8], ptr @rind, i64 %15
  %43 = load double, ptr %42, align 8, !tbaa !9
  store double %43, ptr getelementptr inbounds nuw (i8, ptr @feat, i64 56), align 8, !tbaa !9
  %44 = getelementptr inbounds [8 x i8], ptr @rode, i64 %15
  %45 = load double, ptr %44, align 8, !tbaa !9
  store double %45, ptr getelementptr inbounds nuw (i8, ptr @feat, i64 64), align 64, !tbaa !9
  %46 = sub nsw i32 %0, %1
  %47 = sitofp i32 %46 to double
  %48 = tail call double @llvm.fabs.f64(double %47)
  %49 = insertelement <2 x double> poison, double %6, i64 0
  %50 = insertelement <2 x double> %49, double %48, i64 1
  %51 = fdiv <2 x double> %50, <double 6.000000e+00, double 2.400000e+01>
  %52 = extractelement <2 x double> %51, i64 0
  store double %52, ptr @feat, align 128, !tbaa !9
  %53 = extractelement <2 x double> %51, i64 1
  store double %53, ptr getelementptr inbounds nuw (i8, ptr @feat, i64 72), align 8, !tbaa !9
  %54 = icmp eq i32 %4, 0
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(16) getelementptr inbounds nuw (i8, ptr @feat, i64 80), i8 0, i64 16, i1 false)
  br i1 %54, label %82, label %55

55:                                               ; preds = %5
  %56 = shl nuw i64 1, %18
  %57 = and i64 %17, %56
  %58 = icmp eq i64 %57, 0
  %59 = or disjoint i32 %13, 2
  %60 = select i1 %58, i32 %13, i32 %59
  %61 = shl nuw i64 1, %10
  %62 = and i64 %24, %61
  %63 = icmp eq i64 %62, 0
  %64 = or disjoint i32 %60, 4
  %65 = select i1 %63, i32 %60, i32 %64
  %66 = and i64 %30, %56
  %67 = icmp eq i64 %66, 0
  %68 = or disjoint i32 %65, 8
  %69 = select i1 %67, i32 %65, i32 %68
  %70 = zext nneg i32 %69 to i64
  %71 = getelementptr inbounds nuw [4 x i8], ptr @sig_tot, i64 %70
  %72 = load i32, ptr %71, align 4, !tbaa !13
  %73 = icmp sgt i32 %72, 0
  br i1 %73, label %74, label %80

74:                                               ; preds = %55
  %75 = getelementptr inbounds nuw [4 x i8], ptr @sig_succ, i64 %70
  %76 = load i32, ptr %75, align 4, !tbaa !13
  %77 = sitofp i32 %76 to double
  %78 = uitofp nneg i32 %72 to double
  %79 = fdiv double %77, %78
  br label %80

80:                                               ; preds = %55, %74
  %81 = phi double [ %79, %74 ], [ 5.000000e-01, %55 ]
  store double %81, ptr getelementptr inbounds nuw (i8, ptr @feat, i64 80), align 16, !tbaa !9
  br label %82

82:                                               ; preds = %80, %5
  ret void
}

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fabs.f64(double) #7

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(errnomem: write)
declare double @exp(double noundef) local_unnamed_addr #8

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #7

; Function Attrs: nofree nounwind
declare noundef i32 @puts(ptr noundef readonly captures(none)) local_unnamed_addr #9

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.vector.reduce.add.v2i32(<2 x i32>) #10

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <2 x i64> @llvm.ctpop.v2i64(<2 x i64>) #10

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <2 x double> @llvm.fmuladd.v2f64(<2 x double>, <2 x double>, <2 x double>) #10

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.vector.reduce.fadd.v8f64(double, <8 x double>) #10

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.vector.reduce.fadd.v4f64(double, <4 x double>) #10

attributes #0 = { nofree nounwind sspstrong uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #3 = { nofree nosync nounwind sspstrong memory(readwrite, inaccessiblemem: none, target_mem: none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nofree nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #6 = { mustprogress nofree norecurse nosync nounwind sspstrong willreturn memory(readwrite, argmem: none, inaccessiblemem: none, target_mem: none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #7 = { mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #8 = { mustprogress nocallback nofree nosync nounwind willreturn memory(errnomem: write) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #9 = { nofree nounwind }
attributes #10 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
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
!9 = !{!10, !10, i64 0}
!10 = !{!"double", !7, i64 0}
!11 = distinct !{!11, !12}
!12 = !{!"llvm.loop.mustprogress"}
!13 = !{!6, !6, i64 0}
!14 = distinct !{!14, !12}
!15 = !{!16, !16, i64 0}
!16 = !{!"long", !7, i64 0}
!17 = distinct !{!17, !12}
!18 = distinct !{!18, !12}
!19 = distinct !{!19, !12, !20, !21}
!20 = !{!"llvm.loop.isvectorized", i32 1}
!21 = !{!"llvm.loop.unroll.runtime.disable"}
!22 = distinct !{!22, !12}
!23 = distinct !{!23, !12}
!24 = distinct !{!24, !12}
!25 = distinct !{!25, !12}
!26 = distinct !{!26, !12}
!27 = distinct !{!27, !12}
!28 = distinct !{!28, !12}
!29 = !{!7, !7, i64 0}
!30 = distinct !{!30, !12}
!31 = distinct !{!31, !12}
!32 = distinct !{!32, !12}
!33 = distinct !{!33, !12}
!34 = distinct !{!34, !12}
!35 = distinct !{!35, !12}
!36 = distinct !{!36, !12}
