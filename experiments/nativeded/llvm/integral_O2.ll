; ModuleID = 'src/integral.c'
source_filename = "src/integral.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

%struct.Obs = type { i32, i32, i32 }

@.str = private unnamed_addr constant [7 x i8] c"--emit\00", align 1
@.str.1 = private unnamed_addr constant [6 x i8] c"B_lik\00", align 1
@.str.2 = private unnamed_addr constant [9 x i8] c"C_smooth\00", align 1
@.str.3 = private unnamed_addr constant [8 x i8] c"C_sharp\00", align 1
@__const.main.names.rel = private unnamed_addr constant [3 x i32] [i32 trunc (i64 sub (i64 ptrtoint (ptr @.str.1 to i64), i64 ptrtoint (ptr @__const.main.names.rel to i64)) to i32), i32 trunc (i64 sub (i64 ptrtoint (ptr @.str.2 to i64), i64 ptrtoint (ptr @__const.main.names.rel to i64)) to i32), i32 trunc (i64 sub (i64 ptrtoint (ptr @.str.3 to i64), i64 ptrtoint (ptr @__const.main.names.rel to i64)) to i32)], align 4
@.str.4 = private unnamed_addr constant [15 x i8] c"INT noise=%d%%\00", align 1
@.str.5 = private unnamed_addr constant [44 x i8] c" | %s conf=%d/%d false=%d q=%.1f brier=%.3f\00", align 1
@rs = internal unnamed_addr global i64 0, align 8
@obs = internal unnamed_addr global [128 x %struct.Obs] zeroinitializer, align 16
@.str.8 = private unnamed_addr constant [2 x i8] c"w\00", align 1
@.str.9 = private unnamed_addr constant [89 x i8] c";; \EC\9E\90\EB\8F\99 \EC\83\9D\EC\84\B1: integral.c --emit\0A(define sc-n %d)\0A(define sc-L %d)\0A(define sc-eps 0)\0A\00", align 1
@.str.10 = private unnamed_addr constant [23 x i8] c"(define sc-edges (list\00", align 1
@adj = internal unnamed_addr global [48 x i64] zeroinitializer, align 16
@.str.11 = private unnamed_addr constant [14 x i8] c" (list %d %d)\00", align 1
@.str.12 = private unnamed_addr constant [31 x i8] c"))\0A(define sc-S (list %d %d))\0A\00", align 1
@.str.13 = private unnamed_addr constant [21 x i8] c"(define sc-obs (list\00", align 1
@.str.14 = private unnamed_addr constant [17 x i8] c" (list %d %d %d)\00", align 1
@.str.15 = private unnamed_addr constant [4 x i8] c"))\0A\00", align 1
@path_counts.cur = internal unnamed_addr global [48 x double] zeroinitializer, align 16
@path_counts.nxt = internal unnamed_addr global [48 x double] zeroinitializer, align 16
@run_arm.C = internal unnamed_addr global [1200 x i64] zeroinitializer, align 16
@run_arm.RC = internal unnamed_addr global [1200 x [48 x i64]] zeroinitializer, align 16
@run_arm.lw = internal unnamed_addr global [1200 x double] zeroinitializer, align 16
@run_arm.asked = internal unnamed_addr global [48 x [48 x i32]] zeroinitializer, align 16
@str = private unnamed_addr constant [12 x i8] c"INT-SUMMARY\00", align 1
@str.17 = private unnamed_addr constant [9 x i8] c"INT-EMIT\00", align 1

; Function Attrs: nofree nounwind sspstrong uwtable
define dso_local noundef i32 @main(i32 noundef %0, ptr nofree noundef readonly captures(none) %1) local_unnamed_addr #0 {
  %3 = alloca [48 x double], align 16
  %4 = alloca [48 x i64], align 16
  %5 = alloca [48 x double], align 16
  %6 = alloca [48 x double], align 16
  %7 = icmp sgt i32 %0, 2
  br i1 %7, label %9, label %8

8:                                                ; preds = %9, %2
  br label %151

9:                                                ; preds = %2
  %10 = getelementptr inbounds nuw i8, ptr %1, i64 8
  %11 = load ptr, ptr %10, align 8, !tbaa !9
  %12 = tail call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %11, ptr noundef nonnull dereferenceable(7) @.str) #13
  %13 = icmp eq i32 %12, 0
  br i1 %13, label %14, label %8

14:                                               ; preds = %9
  %15 = getelementptr inbounds nuw i8, ptr %1, i64 16
  %16 = load ptr, ptr %15, align 8, !tbaa !9
  store i64 88172645463325252, ptr @rs, align 8, !tbaa !12
  tail call fastcc void @build()
  %17 = load i64, ptr @rs, align 8, !tbaa !12
  br label %22

18:                                               ; preds = %89
  store i64 %96, ptr @rs, align 8, !tbaa !12
  %19 = tail call noalias ptr @fopen(ptr noundef readonly %16, ptr noundef nonnull @.str.8)
  %20 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %19, ptr noundef nonnull @.str.9, i32 noundef 48, i32 noundef 8) #14
  %21 = tail call i64 @fwrite(ptr nonnull @.str.10, i64 22, i64 1, ptr %19)
  br label %115

22:                                               ; preds = %89, %14
  %23 = phi i64 [ 0, %14 ], [ %113, %89 ]
  %24 = phi i64 [ %17, %14 ], [ %96, %89 ]
  %25 = shl i64 %24, 13
  %26 = xor i64 %25, %24
  %27 = lshr i64 %26, 7
  %28 = xor i64 %27, %26
  %29 = shl i64 %28, 17
  %30 = xor i64 %29, %28
  %31 = lshr i64 %30, 11
  %32 = uitofp nneg i64 %31 to double
  %33 = fmul nnan double %32, f0x3CA0000000000000
  %34 = fmul nnan double %33, 4.700000e+01
  %35 = fptosi double %34 to i32
  call void @llvm.lifetime.start.p0(ptr nonnull %6) #14
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(384) @path_counts.cur, i8 0, i64 384, i1 false), !tbaa !14
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(384) %6, i8 0, i64 384, i1 false), !tbaa !14
  %36 = sext i32 %35 to i64
  %37 = getelementptr inbounds [8 x i8], ptr @path_counts.cur, i64 %36
  store double 1.000000e+00, ptr %37, align 8, !tbaa !14
  br label %38

38:                                               ; preds = %86, %22
  %39 = phi i32 [ 0, %22 ], [ %87, %86 ]
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(384) @path_counts.nxt, i8 0, i64 384, i1 false), !tbaa !14
  br label %40

40:                                               ; preds = %64, %38
  %41 = phi i64 [ 0, %38 ], [ %65, %64 ]
  %42 = getelementptr inbounds nuw [8 x i8], ptr @path_counts.cur, i64 %41
  %43 = load double, ptr %42, align 8, !tbaa !14
  %44 = fcmp oeq double %43, 0.000000e+00
  br i1 %44, label %64, label %45

45:                                               ; preds = %40
  %46 = shl nuw i64 1, %41
  %47 = and i64 %46, 4295032832
  %48 = icmp eq i64 %47, 0
  br i1 %48, label %49, label %64

49:                                               ; preds = %45
  %50 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %41
  %51 = load i64, ptr %50, align 8, !tbaa !12
  %52 = icmp eq i64 %51, 0
  br i1 %52, label %64, label %53

53:                                               ; preds = %49, %53
  %54 = phi i64 [ %57, %53 ], [ %51, %49 ]
  %55 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %54, i1 true)
  %56 = add i64 %54, -1
  %57 = and i64 %56, %54
  %58 = getelementptr inbounds nuw [8 x i8], ptr @path_counts.nxt, i64 %55
  %59 = load double, ptr %58, align 8, !tbaa !14
  %60 = fadd double %43, %59
  %61 = fcmp ogt double %60, 1.000000e+06
  %62 = select i1 %61, double 1.000000e+06, double %60
  store double %62, ptr %58, align 8, !tbaa !14
  %63 = icmp eq i64 %57, 0
  br i1 %63, label %64, label %53, !llvm.loop !16

64:                                               ; preds = %53, %49, %45, %40
  %65 = add nuw nsw i64 %41, 1
  %66 = icmp eq i64 %65, 48
  br i1 %66, label %67, label %40, !llvm.loop !18

67:                                               ; preds = %64
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 16 dereferenceable(384) @path_counts.cur, ptr noundef nonnull align 16 dereferenceable(384) @path_counts.nxt, i64 384, i1 false), !tbaa !14
  br label %68

68:                                               ; preds = %68, %67
  %69 = phi i64 [ 0, %67 ], [ %84, %68 ]
  %70 = getelementptr inbounds nuw [8 x i8], ptr @path_counts.nxt, i64 %69
  %71 = getelementptr inbounds nuw i8, ptr %70, i64 16
  %72 = load <2 x double>, ptr %70, align 16, !tbaa !14
  %73 = load <2 x double>, ptr %71, align 16, !tbaa !14
  %74 = getelementptr inbounds nuw [8 x i8], ptr %6, i64 %69
  %75 = getelementptr inbounds nuw i8, ptr %74, i64 16
  %76 = load <2 x double>, ptr %74, align 16, !tbaa !14
  %77 = load <2 x double>, ptr %75, align 16, !tbaa !14
  %78 = fadd <2 x double> %72, %76
  %79 = fadd <2 x double> %73, %77
  %80 = fcmp ogt <2 x double> %78, splat (double 1.000000e+06)
  %81 = fcmp ogt <2 x double> %79, splat (double 1.000000e+06)
  %82 = select <2 x i1> %80, <2 x double> splat (double 1.000000e+06), <2 x double> %78
  %83 = select <2 x i1> %81, <2 x double> splat (double 1.000000e+06), <2 x double> %79
  store <2 x double> %82, ptr %74, align 16, !tbaa !14
  store <2 x double> %83, ptr %75, align 16, !tbaa !14
  %84 = add nuw i64 %69, 4
  %85 = icmp eq i64 %84, 48
  br i1 %85, label %86, label %68, !llvm.loop !19

86:                                               ; preds = %68
  %87 = add nuw nsw i32 %39, 1
  %88 = icmp eq i32 %87, 8
  br i1 %88, label %89, label %38, !llvm.loop !22

89:                                               ; preds = %86
  %90 = add nsw i32 %35, 1
  %91 = shl i64 %30, 13
  %92 = xor i64 %91, %30
  %93 = lshr i64 %92, 7
  %94 = xor i64 %93, %92
  %95 = shl i64 %94, 17
  %96 = xor i64 %95, %94
  %97 = lshr i64 %96, 11
  %98 = uitofp nneg i64 %97 to double
  %99 = fmul nnan double %98, f0x3CA0000000000000
  %100 = sub i32 47, %35
  %101 = sitofp i32 %100 to double
  %102 = fmul double %99, %101
  %103 = fptosi double %102 to i32
  %104 = add nsw i32 %90, %103
  %105 = sext i32 %104 to i64
  %106 = getelementptr inbounds [8 x i8], ptr %6, i64 %105
  %107 = load double, ptr %106, align 8, !tbaa !14
  %108 = fcmp ogt double %107, 0.000000e+00
  %109 = zext i1 %108 to i32
  %110 = getelementptr inbounds nuw [12 x i8], ptr @obs, i64 %23
  store i32 %35, ptr %110, align 4, !tbaa !23
  %111 = getelementptr inbounds nuw i8, ptr %110, i64 4
  store i32 %104, ptr %111, align 4, !tbaa !25
  %112 = getelementptr inbounds nuw i8, ptr %110, i64 8
  store i32 %109, ptr %112, align 4, !tbaa !26
  call void @llvm.lifetime.end.p0(ptr nonnull %6) #14
  %113 = add nuw nsw i64 %23, 1
  %114 = icmp eq i64 %113, 100
  br i1 %114, label %18, label %22, !llvm.loop !27

115:                                              ; preds = %122, %18
  %116 = phi i64 [ 0, %18 ], [ %123, %122 ]
  %117 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %116
  %118 = trunc nuw nsw i64 %116 to i32
  br label %125

119:                                              ; preds = %122
  %120 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %19, ptr noundef nonnull @.str.12, i32 noundef 16, i32 noundef 32) #14
  %121 = tail call i64 @fwrite(ptr nonnull @.str.13, i64 20, i64 1, ptr %19)
  br label %137

122:                                              ; preds = %134
  %123 = add nuw nsw i64 %116, 1
  %124 = icmp eq i64 %123, 48
  br i1 %124, label %119, label %115, !llvm.loop !28

125:                                              ; preds = %134, %115
  %126 = phi i64 [ 0, %115 ], [ %135, %134 ]
  %127 = load i64, ptr %117, align 8, !tbaa !12
  %128 = shl nuw nsw i64 1, %126
  %129 = and i64 %127, %128
  %130 = icmp eq i64 %129, 0
  br i1 %130, label %134, label %131

131:                                              ; preds = %125
  %132 = trunc nuw nsw i64 %126 to i32
  %133 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %19, ptr noundef nonnull @.str.11, i32 noundef %118, i32 noundef %132) #14
  br label %134

134:                                              ; preds = %131, %125
  %135 = add nuw nsw i64 %126, 1
  %136 = icmp eq i64 %135, 48
  br i1 %136, label %122, label %125, !llvm.loop !29

137:                                              ; preds = %137, %119
  %138 = phi i64 [ 0, %119 ], [ %146, %137 ]
  %139 = getelementptr inbounds nuw [12 x i8], ptr @obs, i64 %138
  %140 = load i32, ptr %139, align 4, !tbaa !23
  %141 = getelementptr inbounds nuw i8, ptr %139, i64 4
  %142 = load i32, ptr %141, align 4, !tbaa !25
  %143 = getelementptr inbounds nuw i8, ptr %139, i64 8
  %144 = load i32, ptr %143, align 4, !tbaa !26
  %145 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %19, ptr noundef nonnull @.str.14, i32 noundef %140, i32 noundef %142, i32 noundef %144) #14
  %146 = add nuw nsw i64 %138, 1
  %147 = icmp eq i64 %146, 100
  br i1 %147, label %148, label %137, !llvm.loop !30

148:                                              ; preds = %137
  %149 = tail call i64 @fwrite(ptr nonnull @.str.15, i64 3, i64 1, ptr %19)
  %150 = tail call i32 @fclose(ptr noundef %19)
  br label %851

151:                                              ; preds = %8, %159
  %152 = phi i32 [ %161, %159 ], [ 0, %8 ]
  %153 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.4, i32 noundef %152)
  %154 = icmp eq i32 %152, 0
  br label %155

155:                                              ; preds = %151, %163
  %156 = phi i64 [ 0, %151 ], [ %172, %163 ]
  %157 = icmp eq i64 %156, 0
  %158 = icmp eq i64 %156, 1
  br label %174

159:                                              ; preds = %163
  %160 = tail call i32 @putchar(i32 10)
  %161 = add nuw nsw i32 %152, 5
  %162 = icmp samesign ult i32 %152, 6
  br i1 %162, label %151, label %851, !llvm.loop !31

163:                                              ; preds = %845
  %164 = shl i64 %156, 2
  %165 = call ptr @llvm.load.relative.i64(ptr @__const.main.names.rel, i64 %164)
  %166 = insertelement <2 x double> poison, double %828, i64 0
  %167 = insertelement <2 x double> %166, double %848, i64 1
  %168 = fdiv <2 x double> %167, splat (double 5.000000e+00)
  %169 = extractelement <2 x double> %168, i64 0
  %170 = extractelement <2 x double> %168, i64 1
  %171 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, ptr noundef %165, i32 noundef %825, i32 noundef 5, i32 noundef %826, double noundef %169, double noundef %170)
  %172 = add nuw nsw i64 %156, 1
  %173 = icmp eq i64 %172, 3
  br i1 %173, label %159, label %155, !llvm.loop !32

174:                                              ; preds = %155, %845
  %175 = phi i64 [ 0, %155 ], [ %849, %845 ]
  %176 = phi double [ 0.000000e+00, %155 ], [ %848, %845 ]
  %177 = phi double [ 0.000000e+00, %155 ], [ %828, %845 ]
  %178 = phi i32 [ 0, %155 ], [ %826, %845 ]
  %179 = phi i32 [ 0, %155 ], [ %825, %845 ]
  %180 = mul nuw nsw i64 %175, 1000
  %181 = add nuw nsw i64 %180, 88172645463325252
  store i64 %181, ptr @rs, align 8, !tbaa !12
  tail call fastcc void @build()
  %182 = load i64, ptr @rs, align 8, !tbaa !12
  br label %184

183:                                              ; preds = %285
  store i64 %286, ptr @rs, align 8, !tbaa !12
  br label %317

184:                                              ; preds = %285, %174
  %185 = phi i64 [ 0, %174 ], [ %292, %285 ]
  %186 = phi i64 [ %182, %174 ], [ %286, %285 ]
  %187 = shl i64 %186, 13
  %188 = xor i64 %187, %186
  %189 = lshr i64 %188, 7
  %190 = xor i64 %189, %188
  %191 = shl i64 %190, 17
  %192 = xor i64 %191, %190
  %193 = lshr i64 %192, 11
  %194 = uitofp nneg i64 %193 to double
  %195 = fmul nnan double %194, f0x3CA0000000000000
  %196 = fmul nnan double %195, 4.700000e+01
  %197 = fptosi double %196 to i32
  call void @llvm.lifetime.start.p0(ptr nonnull %3) #14
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(384) @path_counts.cur, i8 0, i64 384, i1 false), !tbaa !14
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(384) %3, i8 0, i64 384, i1 false), !tbaa !14
  %198 = sext i32 %197 to i64
  %199 = getelementptr inbounds [8 x i8], ptr @path_counts.cur, i64 %198
  store double 1.000000e+00, ptr %199, align 8, !tbaa !14
  br label %200

200:                                              ; preds = %248, %184
  %201 = phi i32 [ 0, %184 ], [ %249, %248 ]
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(384) @path_counts.nxt, i8 0, i64 384, i1 false), !tbaa !14
  br label %202

202:                                              ; preds = %226, %200
  %203 = phi i64 [ 0, %200 ], [ %227, %226 ]
  %204 = getelementptr inbounds nuw [8 x i8], ptr @path_counts.cur, i64 %203
  %205 = load double, ptr %204, align 8, !tbaa !14
  %206 = fcmp oeq double %205, 0.000000e+00
  br i1 %206, label %226, label %207

207:                                              ; preds = %202
  %208 = shl nuw i64 1, %203
  %209 = and i64 %208, 4295032832
  %210 = icmp eq i64 %209, 0
  br i1 %210, label %211, label %226

211:                                              ; preds = %207
  %212 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %203
  %213 = load i64, ptr %212, align 8, !tbaa !12
  %214 = icmp eq i64 %213, 0
  br i1 %214, label %226, label %215

215:                                              ; preds = %211, %215
  %216 = phi i64 [ %219, %215 ], [ %213, %211 ]
  %217 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %216, i1 true)
  %218 = add i64 %216, -1
  %219 = and i64 %218, %216
  %220 = getelementptr inbounds nuw [8 x i8], ptr @path_counts.nxt, i64 %217
  %221 = load double, ptr %220, align 8, !tbaa !14
  %222 = fadd double %205, %221
  %223 = fcmp ogt double %222, 1.000000e+06
  %224 = select i1 %223, double 1.000000e+06, double %222
  store double %224, ptr %220, align 8, !tbaa !14
  %225 = icmp eq i64 %219, 0
  br i1 %225, label %226, label %215, !llvm.loop !16

226:                                              ; preds = %215, %211, %207, %202
  %227 = add nuw nsw i64 %203, 1
  %228 = icmp eq i64 %227, 48
  br i1 %228, label %229, label %202, !llvm.loop !18

229:                                              ; preds = %226
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 16 dereferenceable(384) @path_counts.cur, ptr noundef nonnull align 16 dereferenceable(384) @path_counts.nxt, i64 384, i1 false), !tbaa !14
  br label %230

230:                                              ; preds = %230, %229
  %231 = phi i64 [ 0, %229 ], [ %246, %230 ]
  %232 = getelementptr inbounds nuw [8 x i8], ptr @path_counts.nxt, i64 %231
  %233 = getelementptr inbounds nuw i8, ptr %232, i64 16
  %234 = load <2 x double>, ptr %232, align 16, !tbaa !14
  %235 = load <2 x double>, ptr %233, align 16, !tbaa !14
  %236 = getelementptr inbounds nuw [8 x i8], ptr %3, i64 %231
  %237 = getelementptr inbounds nuw i8, ptr %236, i64 16
  %238 = load <2 x double>, ptr %236, align 16, !tbaa !14
  %239 = load <2 x double>, ptr %237, align 16, !tbaa !14
  %240 = fadd <2 x double> %234, %238
  %241 = fadd <2 x double> %235, %239
  %242 = fcmp ogt <2 x double> %240, splat (double 1.000000e+06)
  %243 = fcmp ogt <2 x double> %241, splat (double 1.000000e+06)
  %244 = select <2 x i1> %242, <2 x double> splat (double 1.000000e+06), <2 x double> %240
  %245 = select <2 x i1> %243, <2 x double> splat (double 1.000000e+06), <2 x double> %241
  store <2 x double> %244, ptr %236, align 16, !tbaa !14
  store <2 x double> %245, ptr %237, align 16, !tbaa !14
  %246 = add nuw i64 %231, 4
  %247 = icmp eq i64 %246, 48
  br i1 %247, label %248, label %230, !llvm.loop !33

248:                                              ; preds = %230
  %249 = add nuw nsw i32 %201, 1
  %250 = icmp eq i32 %249, 8
  br i1 %250, label %251, label %200, !llvm.loop !22

251:                                              ; preds = %248
  %252 = add nsw i32 %197, 1
  %253 = shl i64 %192, 13
  %254 = xor i64 %253, %192
  %255 = lshr i64 %254, 7
  %256 = xor i64 %255, %254
  %257 = shl i64 %256, 17
  %258 = xor i64 %257, %256
  %259 = lshr i64 %258, 11
  %260 = uitofp nneg i64 %259 to double
  %261 = fmul nnan double %260, f0x3CA0000000000000
  %262 = sub i32 47, %197
  %263 = sitofp i32 %262 to double
  %264 = fmul double %261, %263
  %265 = fptosi double %264 to i32
  %266 = add nsw i32 %252, %265
  %267 = sext i32 %266 to i64
  %268 = getelementptr inbounds [8 x i8], ptr %3, i64 %267
  %269 = load double, ptr %268, align 8, !tbaa !14
  %270 = fcmp ogt double %269, 0.000000e+00
  br i1 %154, label %285, label %271

271:                                              ; preds = %251
  %272 = shl i64 %258, 13
  %273 = xor i64 %272, %258
  %274 = lshr i64 %273, 7
  %275 = xor i64 %274, %273
  %276 = shl i64 %275, 17
  %277 = xor i64 %276, %275
  %278 = lshr i64 %277, 11
  %279 = uitofp nneg i64 %278 to double
  %280 = fmul nnan double %279, f0x3CA0000000000000
  %281 = fmul nnan double %280, 1.000000e+02
  %282 = fptosi double %281 to i32
  %283 = icmp sgt i32 %152, %282
  %284 = xor i1 %283, %270
  br label %285

285:                                              ; preds = %271, %251
  %286 = phi i64 [ %258, %251 ], [ %277, %271 ]
  %287 = phi i1 [ %270, %251 ], [ %284, %271 ]
  %288 = zext i1 %287 to i32
  %289 = getelementptr inbounds nuw [12 x i8], ptr @obs, i64 %185
  store i32 %197, ptr %289, align 4, !tbaa !23
  %290 = getelementptr inbounds nuw i8, ptr %289, i64 4
  store i32 %266, ptr %290, align 4, !tbaa !25
  %291 = getelementptr inbounds nuw i8, ptr %289, i64 8
  store i32 %288, ptr %291, align 4, !tbaa !26
  call void @llvm.lifetime.end.p0(ptr nonnull %3) #14
  %292 = add nuw nsw i64 %185, 1
  %293 = icmp eq i64 %292, 100
  br i1 %293, label %183, label %184, !llvm.loop !34

294:                                              ; preds = %364
  %295 = trunc nsw i64 %365 to i32
  br label %296

296:                                              ; preds = %317, %294
  %297 = phi i32 [ %320, %317 ], [ %295, %294 ]
  %298 = add nuw nsw i64 %319, 1
  %299 = icmp eq i64 %321, 48
  br i1 %299, label %300, label %317, !llvm.loop !35

300:                                              ; preds = %296
  %301 = icmp sgt i32 %297, 0
  br i1 %301, label %302, label %368

302:                                              ; preds = %300
  %303 = zext nneg i32 %297 to i64
  %304 = icmp ult i32 %297, 4
  br i1 %304, label %315, label %305

305:                                              ; preds = %302
  %306 = and i64 %303, 2147483644
  br label %307

307:                                              ; preds = %307, %305
  %308 = phi i64 [ 0, %305 ], [ %311, %307 ]
  %309 = getelementptr inbounds nuw [8 x i8], ptr @run_arm.lw, i64 %308
  %310 = getelementptr inbounds nuw i8, ptr %309, i64 16
  store <2 x double> splat (double -1.000000e+00), ptr %309, align 16, !tbaa !14
  store <2 x double> splat (double -1.000000e+00), ptr %310, align 16, !tbaa !14
  %311 = add nuw i64 %308, 4
  %312 = icmp eq i64 %311, %306
  br i1 %312, label %313, label %307, !llvm.loop !36

313:                                              ; preds = %307
  %314 = icmp eq i64 %306, %303
  br i1 %314, label %368, label %315

315:                                              ; preds = %302, %313
  %316 = phi i64 [ 0, %302 ], [ %306, %313 ]
  br label %409

317:                                              ; preds = %296, %183
  %318 = phi i64 [ 0, %183 ], [ %321, %296 ]
  %319 = phi i64 [ 1, %183 ], [ %298, %296 ]
  %320 = phi i32 [ 0, %183 ], [ %297, %296 ]
  %321 = add nuw nsw i64 %318, 1
  %322 = icmp samesign ult i64 %318, 47
  br i1 %322, label %323, label %296

323:                                              ; preds = %317
  %324 = shl nuw nsw i64 1, %318
  %325 = sext i32 %320 to i64
  br label %326

326:                                              ; preds = %364, %323
  %327 = phi i64 [ %319, %323 ], [ %366, %364 ]
  %328 = phi i64 [ %325, %323 ], [ %365, %364 ]
  %329 = shl nuw nsw i64 1, %327
  %330 = or i64 %329, %324
  %331 = getelementptr inbounds [8 x i8], ptr @run_arm.C, i64 %328
  store i64 %330, ptr %331, align 8, !tbaa !12
  %332 = getelementptr inbounds [384 x i8], ptr @run_arm.RC, i64 %328
  br label %333

333:                                              ; preds = %360, %326
  %334 = phi i64 [ 0, %326 ], [ %362, %360 ]
  %335 = shl nuw nsw i64 1, %334
  br label %336

336:                                              ; preds = %355, %333
  %337 = phi i64 [ %335, %333 ], [ %357, %355 ]
  %338 = phi i64 [ %335, %333 ], [ %358, %355 ]
  br label %339

339:                                              ; preds = %352, %336
  %340 = phi i64 [ %337, %336 ], [ %344, %352 ]
  %341 = phi i64 [ 0, %336 ], [ %353, %352 ]
  %342 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %340, i1 true)
  %343 = add i64 %340, -1
  %344 = and i64 %343, %340
  %345 = shl nuw i64 1, %342
  %346 = and i64 %345, %330
  %347 = icmp eq i64 %346, 0
  br i1 %347, label %348, label %352, !llvm.loop !37

348:                                              ; preds = %339
  %349 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %342
  %350 = load i64, ptr %349, align 8, !tbaa !12
  %351 = or i64 %350, %341
  br label %352

352:                                              ; preds = %348, %339
  %353 = phi i64 [ %351, %348 ], [ %341, %339 ]
  %354 = icmp eq i64 %344, 0
  br i1 %354, label %355, label %339

355:                                              ; preds = %352
  %356 = xor i64 %338, -1
  %357 = and i64 %353, %356
  %358 = or i64 %353, %338
  %359 = icmp eq i64 %357, 0
  br i1 %359, label %360, label %336, !llvm.loop !38

360:                                              ; preds = %355
  %361 = getelementptr inbounds nuw [8 x i8], ptr %332, i64 %334
  store i64 %358, ptr %361, align 8, !tbaa !12
  %362 = add nuw nsw i64 %334, 1
  %363 = icmp eq i64 %362, 48
  br i1 %363, label %364, label %333, !llvm.loop !39

364:                                              ; preds = %360
  %365 = add nsw i64 %328, 1
  %366 = add nuw nsw i64 %327, 1
  %367 = icmp eq i64 %366, 48
  br i1 %367, label %294, label %326, !llvm.loop !40

368:                                              ; preds = %409, %313, %300
  call void @llvm.lifetime.start.p0(ptr nonnull %4) #14
  br label %369

369:                                              ; preds = %396, %368
  %370 = phi i64 [ 0, %368 ], [ %398, %396 ]
  %371 = shl nuw nsw i64 1, %370
  br label %372

372:                                              ; preds = %391, %369
  %373 = phi i64 [ %371, %369 ], [ %393, %391 ]
  %374 = phi i64 [ %371, %369 ], [ %394, %391 ]
  br label %375

375:                                              ; preds = %388, %372
  %376 = phi i64 [ %373, %372 ], [ %380, %388 ]
  %377 = phi i64 [ 0, %372 ], [ %389, %388 ]
  %378 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %376, i1 true)
  %379 = add i64 %376, -1
  %380 = and i64 %379, %376
  %381 = shl nuw i64 1, %378
  %382 = and i64 %381, 4295032832
  %383 = icmp eq i64 %382, 0
  br i1 %383, label %384, label %388, !llvm.loop !37

384:                                              ; preds = %375
  %385 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %378
  %386 = load i64, ptr %385, align 8, !tbaa !12
  %387 = or i64 %386, %377
  br label %388

388:                                              ; preds = %384, %375
  %389 = phi i64 [ %387, %384 ], [ %377, %375 ]
  %390 = icmp eq i64 %380, 0
  br i1 %390, label %391, label %375

391:                                              ; preds = %388
  %392 = xor i64 %374, -1
  %393 = and i64 %389, %392
  %394 = or i64 %389, %374
  %395 = icmp eq i64 %393, 0
  br i1 %395, label %396, label %372, !llvm.loop !38

396:                                              ; preds = %391
  %397 = getelementptr inbounds nuw [8 x i8], ptr %4, i64 %370
  store i64 %394, ptr %397, align 8, !tbaa !12
  %398 = add nuw nsw i64 %370, 1
  %399 = icmp eq i64 %398, 48
  br i1 %399, label %400, label %369, !llvm.loop !39

400:                                              ; preds = %396
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(9216) @run_arm.asked, i8 0, i64 9216, i1 false)
  %401 = icmp sgt i32 %297, 1
  %402 = zext i32 %297 to i64
  %403 = add nsw i64 %402, -1
  %404 = and i64 %403, 1
  %405 = icmp eq i32 %297, 2
  %406 = and i64 %403, -2
  %407 = icmp eq i64 %404, 0
  %408 = trunc i64 %403 to i1
  br label %414

409:                                              ; preds = %315, %409
  %410 = phi i64 [ %412, %409 ], [ %316, %315 ]
  %411 = getelementptr inbounds nuw [8 x i8], ptr @run_arm.lw, i64 %410
  store double -1.000000e+00, ptr %411, align 8, !tbaa !14
  %412 = add nuw nsw i64 %410, 1
  %413 = icmp eq i64 %412, %303
  br i1 %413, label %368, label %409, !llvm.loop !41

414:                                              ; preds = %747, %400
  %415 = phi i32 [ 0, %400 ], [ %748, %747 ]
  %416 = phi i64 [ %286, %400 ], [ %579, %747 ]
  %417 = load double, ptr @run_arm.lw, align 16, !tbaa !14
  br i1 %401, label %418, label %419

418:                                              ; preds = %414
  br i1 %405, label %421, label %430

419:                                              ; preds = %414
  br i1 %301, label %428, label %446

420:                                              ; preds = %430
  br i1 %407, label %428, label %421

421:                                              ; preds = %420, %418
  %422 = phi i64 [ 1, %418 ], [ %443, %420 ]
  %423 = phi double [ %417, %418 ], [ %442, %420 ]
  tail call void @llvm.assume(i1 %408)
  %424 = getelementptr inbounds nuw [8 x i8], ptr @run_arm.lw, i64 %422
  %425 = load double, ptr %424, align 8, !tbaa !14
  %426 = fcmp ogt double %425, %423
  %427 = select i1 %426, double %425, double %423
  br label %428

428:                                              ; preds = %421, %420, %419
  %429 = phi double [ %417, %419 ], [ %442, %420 ], [ %427, %421 ]
  br label %451

430:                                              ; preds = %418, %430
  %431 = phi i64 [ %443, %430 ], [ 1, %418 ]
  %432 = phi double [ %442, %430 ], [ %417, %418 ]
  %433 = phi i64 [ %444, %430 ], [ 0, %418 ]
  %434 = getelementptr inbounds nuw [8 x i8], ptr @run_arm.lw, i64 %431
  %435 = load double, ptr %434, align 8, !tbaa !14
  %436 = fcmp ogt double %435, %432
  %437 = select i1 %436, double %435, double %432
  %438 = getelementptr inbounds nuw [8 x i8], ptr @run_arm.lw, i64 %431
  %439 = getelementptr inbounds nuw i8, ptr %438, i64 8
  %440 = load double, ptr %439, align 8, !tbaa !14
  %441 = fcmp ogt double %440, %437
  %442 = select i1 %441, double %440, double %437
  %443 = add nuw nsw i64 %431, 2
  %444 = add nuw i64 %433, 2
  %445 = icmp eq i64 %444, %406
  br i1 %445, label %420, label %430, !llvm.loop !42

446:                                              ; preds = %451, %419
  %447 = phi double [ %417, %419 ], [ %429, %451 ]
  %448 = phi double [ 0.000000e+00, %419 ], [ %458, %451 ]
  %449 = fdiv double 1.000000e+00, %448
  %450 = fcmp ult double %449, f0x3FEE666666666666
  br i1 %450, label %465, label %750

451:                                              ; preds = %451, %428
  %452 = phi i64 [ 0, %428 ], [ %459, %451 ]
  %453 = phi double [ 0.000000e+00, %428 ], [ %458, %451 ]
  %454 = getelementptr inbounds nuw [8 x i8], ptr @run_arm.lw, i64 %452
  %455 = load double, ptr %454, align 8, !tbaa !14
  %456 = fsub double %455, %429
  %457 = tail call double @exp(double noundef %456) #14
  %458 = fadd double %453, %457
  %459 = add nuw nsw i64 %452, 1
  %460 = icmp eq i64 %459, %402
  br i1 %460, label %446, label %451, !llvm.loop !43

461:                                              ; preds = %543
  store i64 %487, ptr @rs, align 8, !tbaa !12
  %462 = icmp slt i32 %544, 0
  %463 = fcmp ole double %545, 0.000000e+00
  %464 = select i1 %462, i1 true, i1 %463
  br i1 %464, label %750, label %548

465:                                              ; preds = %446, %543
  %466 = phi i32 [ %546, %543 ], [ 0, %446 ]
  %467 = phi double [ %545, %543 ], [ -1.000000e+00, %446 ]
  %468 = phi i32 [ %544, %543 ], [ -1, %446 ]
  %469 = phi i64 [ %487, %543 ], [ %416, %446 ]
  %470 = shl i64 %469, 13
  %471 = xor i64 %470, %469
  %472 = lshr i64 %471, 7
  %473 = xor i64 %472, %471
  %474 = shl i64 %473, 17
  %475 = xor i64 %474, %473
  %476 = lshr i64 %475, 11
  %477 = uitofp nneg i64 %476 to double
  %478 = fmul nnan double %477, f0x3CA0000000000000
  %479 = fmul nnan double %478, 4.700000e+01
  %480 = fptosi double %479 to i32
  %481 = add nsw i32 %480, 1
  %482 = shl i64 %475, 13
  %483 = xor i64 %482, %475
  %484 = lshr i64 %483, 7
  %485 = xor i64 %484, %483
  %486 = shl i64 %485, 17
  %487 = xor i64 %486, %485
  %488 = lshr i64 %487, 11
  %489 = uitofp nneg i64 %488 to double
  %490 = fmul nnan double %489, f0x3CA0000000000000
  %491 = sub i32 47, %480
  %492 = sitofp i32 %491 to double
  %493 = fmul double %490, %492
  %494 = fptosi double %493 to i32
  %495 = add nsw i32 %481, %494
  %496 = sext i32 %480 to i64
  %497 = getelementptr inbounds [192 x i8], ptr @run_arm.asked, i64 %496
  %498 = sext i32 %495 to i64
  %499 = getelementptr inbounds [4 x i8], ptr %497, i64 %498
  %500 = load i32, ptr %499, align 4, !tbaa !44
  %501 = icmp eq i32 %500, 0
  br i1 %501, label %502, label %543

502:                                              ; preds = %465
  %503 = getelementptr [8 x i8], ptr @run_arm.RC, i64 %496
  br i1 %301, label %504, label %536

504:                                              ; preds = %502
  %505 = zext nneg i32 %495 to i64
  %506 = shl nuw i64 1, %505
  br label %511

507:                                              ; preds = %525
  %508 = fcmp ole double %526, f0x3D719799812DEA11
  %509 = fcmp oge double %526, f0x3FEFFFFFFFFFDCD1
  %510 = or i1 %508, %509
  br i1 %510, label %536, label %529

511:                                              ; preds = %525, %504
  %512 = phi i64 [ 0, %504 ], [ %527, %525 ]
  %513 = phi double [ 0.000000e+00, %504 ], [ %526, %525 ]
  %514 = getelementptr [384 x i8], ptr %503, i64 %512
  %515 = load i64, ptr %514, align 8, !tbaa !12
  %516 = and i64 %515, %506
  %517 = icmp eq i64 %516, 0
  br i1 %517, label %525, label %518

518:                                              ; preds = %511
  %519 = getelementptr inbounds nuw [8 x i8], ptr @run_arm.lw, i64 %512
  %520 = load double, ptr %519, align 8, !tbaa !14
  %521 = fsub double %520, %447
  %522 = tail call double @exp(double noundef %521) #14
  %523 = fdiv double %522, %448
  %524 = fadd double %513, %523
  br label %525

525:                                              ; preds = %518, %511
  %526 = phi double [ %524, %518 ], [ %513, %511 ]
  %527 = add nuw nsw i64 %512, 1
  %528 = icmp eq i64 %527, %402
  br i1 %528, label %507, label %511, !llvm.loop !45

529:                                              ; preds = %507
  %530 = tail call double @llvm.log.f64(double %526)
  %531 = fsub double 1.000000e+00, %526
  %532 = tail call double @log(double noundef %531) #14
  %533 = fmul double %531, %532
  %534 = tail call double @llvm.fmuladd.f64(double %526, double %530, double %533)
  %535 = fneg double %534
  br label %536

536:                                              ; preds = %529, %507, %502
  %537 = phi double [ %535, %529 ], [ 0.000000e+00, %507 ], [ 0.000000e+00, %502 ]
  %538 = fcmp ogt double %537, %467
  %539 = mul nsw i32 %480, 1000
  %540 = add nsw i32 %495, %539
  %541 = select i1 %538, i32 %540, i32 %468
  %542 = select i1 %538, double %537, double %467
  br label %543

543:                                              ; preds = %536, %465
  %544 = phi i32 [ %541, %536 ], [ %468, %465 ]
  %545 = phi double [ %542, %536 ], [ %467, %465 ]
  %546 = add nuw nsw i32 %466, 1
  %547 = icmp eq i32 %546, 200
  br i1 %547, label %461, label %465, !llvm.loop !46

548:                                              ; preds = %461
  %549 = udiv i32 %544, 1000
  %550 = urem i32 %544, 1000
  %551 = zext nneg i32 %549 to i64
  %552 = getelementptr inbounds nuw [192 x i8], ptr @run_arm.asked, i64 %551
  %553 = zext nneg i32 %550 to i64
  %554 = getelementptr inbounds nuw [4 x i8], ptr %552, i64 %553
  %555 = load i32, ptr %554, align 4, !tbaa !44
  %556 = icmp eq i32 %555, 0
  br i1 %556, label %557, label %750

557:                                              ; preds = %548
  store i32 1, ptr %554, align 4, !tbaa !44
  %558 = getelementptr inbounds nuw [8 x i8], ptr %4, i64 %551
  %559 = load i64, ptr %558, align 8, !tbaa !12
  %560 = lshr i64 %559, %553
  %561 = trunc i64 %560 to i32
  %562 = and i32 %561, 1
  br i1 %154, label %578, label %563

563:                                              ; preds = %557
  %564 = shl i64 %487, 13
  %565 = xor i64 %564, %487
  %566 = lshr i64 %565, 7
  %567 = xor i64 %566, %565
  %568 = shl i64 %567, 17
  %569 = xor i64 %568, %567
  store i64 %569, ptr @rs, align 8, !tbaa !12
  %570 = lshr i64 %569, 11
  %571 = uitofp nneg i64 %570 to double
  %572 = fmul nnan double %571, f0x3CA0000000000000
  %573 = fmul nnan double %572, 1.000000e+02
  %574 = fptosi double %573 to i32
  %575 = icmp sgt i32 %152, %574
  %576 = zext i1 %575 to i32
  %577 = xor i32 %562, %576
  br label %578

578:                                              ; preds = %563, %557
  %579 = phi i64 [ %487, %557 ], [ %569, %563 ]
  %580 = phi i32 [ %562, %557 ], [ %577, %563 ]
  %581 = getelementptr inbounds nuw [8 x i8], ptr @run_arm.RC, i64 %551
  br i1 %301, label %582, label %747

582:                                              ; preds = %578
  %583 = getelementptr inbounds nuw [8 x i8], ptr @path_counts.cur, i64 %551
  %584 = getelementptr inbounds nuw [8 x i8], ptr %5, i64 %553
  %585 = icmp eq i32 %580, 0
  br label %586

586:                                              ; preds = %740, %582
  %587 = phi i64 [ 0, %582 ], [ %745, %740 ]
  br i1 %157, label %588, label %596

588:                                              ; preds = %586
  %589 = getelementptr inbounds nuw [384 x i8], ptr %581, i64 %587
  %590 = load i64, ptr %589, align 8, !tbaa !12
  %591 = lshr i64 %590, %553
  %592 = trunc i64 %591 to i32
  %593 = and i32 %592, 1
  %594 = icmp eq i32 %593, %580
  %595 = select i1 %594, double f0xBFAA431D5BCC193E, double f0xC007F7427B73E391
  br label %740

596:                                              ; preds = %586
  call void @llvm.lifetime.start.p0(ptr nonnull %5) #14
  %597 = getelementptr inbounds nuw [8 x i8], ptr @run_arm.C, i64 %587
  %598 = load i64, ptr %597, align 8, !tbaa !12
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(384) @path_counts.cur, i8 0, i64 384, i1 false), !tbaa !14
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(384) %5, i8 0, i64 384, i1 false), !tbaa !14
  store double 1.000000e+00, ptr %583, align 8, !tbaa !14
  br label %599

599:                                              ; preds = %647, %596
  %600 = phi i32 [ 0, %596 ], [ %648, %647 ]
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(384) @path_counts.nxt, i8 0, i64 384, i1 false), !tbaa !14
  br label %601

601:                                              ; preds = %625, %599
  %602 = phi i64 [ 0, %599 ], [ %626, %625 ]
  %603 = getelementptr inbounds nuw [8 x i8], ptr @path_counts.cur, i64 %602
  %604 = load double, ptr %603, align 8, !tbaa !14
  %605 = fcmp oeq double %604, 0.000000e+00
  br i1 %605, label %625, label %606

606:                                              ; preds = %601
  %607 = shl nuw i64 1, %602
  %608 = and i64 %607, %598
  %609 = icmp eq i64 %608, 0
  br i1 %609, label %610, label %625

610:                                              ; preds = %606
  %611 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %602
  %612 = load i64, ptr %611, align 8, !tbaa !12
  %613 = icmp eq i64 %612, 0
  br i1 %613, label %625, label %614

614:                                              ; preds = %610, %614
  %615 = phi i64 [ %618, %614 ], [ %612, %610 ]
  %616 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %615, i1 true)
  %617 = add i64 %615, -1
  %618 = and i64 %617, %615
  %619 = getelementptr inbounds nuw [8 x i8], ptr @path_counts.nxt, i64 %616
  %620 = load double, ptr %619, align 8, !tbaa !14
  %621 = fadd double %604, %620
  %622 = fcmp ogt double %621, 1.000000e+06
  %623 = select i1 %622, double 1.000000e+06, double %621
  store double %623, ptr %619, align 8, !tbaa !14
  %624 = icmp eq i64 %618, 0
  br i1 %624, label %625, label %614, !llvm.loop !16

625:                                              ; preds = %614, %610, %606, %601
  %626 = add nuw nsw i64 %602, 1
  %627 = icmp eq i64 %626, 48
  br i1 %627, label %628, label %601, !llvm.loop !18

628:                                              ; preds = %625
  tail call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 16 dereferenceable(384) @path_counts.cur, ptr noundef nonnull align 16 dereferenceable(384) @path_counts.nxt, i64 384, i1 false), !tbaa !14
  br label %629

629:                                              ; preds = %629, %628
  %630 = phi i64 [ 0, %628 ], [ %645, %629 ]
  %631 = getelementptr inbounds nuw [8 x i8], ptr @path_counts.nxt, i64 %630
  %632 = getelementptr inbounds nuw i8, ptr %631, i64 16
  %633 = load <2 x double>, ptr %631, align 16, !tbaa !14
  %634 = load <2 x double>, ptr %632, align 16, !tbaa !14
  %635 = getelementptr inbounds nuw [8 x i8], ptr %5, i64 %630
  %636 = getelementptr inbounds nuw i8, ptr %635, i64 16
  %637 = load <2 x double>, ptr %635, align 16, !tbaa !14
  %638 = load <2 x double>, ptr %636, align 16, !tbaa !14
  %639 = fadd <2 x double> %633, %637
  %640 = fadd <2 x double> %634, %638
  %641 = fcmp ogt <2 x double> %639, splat (double 1.000000e+06)
  %642 = fcmp ogt <2 x double> %640, splat (double 1.000000e+06)
  %643 = select <2 x i1> %641, <2 x double> splat (double 1.000000e+06), <2 x double> %639
  %644 = select <2 x i1> %642, <2 x double> splat (double 1.000000e+06), <2 x double> %640
  store <2 x double> %643, ptr %635, align 16, !tbaa !14
  store <2 x double> %644, ptr %636, align 16, !tbaa !14
  %645 = add nuw i64 %630, 4
  %646 = icmp eq i64 %645, 48
  br i1 %646, label %647, label %629, !llvm.loop !47

647:                                              ; preds = %629
  %648 = add nuw nsw i32 %600, 1
  %649 = icmp eq i32 %648, 8
  br i1 %649, label %650, label %599, !llvm.loop !22

650:                                              ; preds = %647
  %651 = load double, ptr %584, align 8, !tbaa !14
  br i1 %158, label %652, label %689

652:                                              ; preds = %650, %682
  %653 = phi i64 [ %684, %682 ], [ 0, %650 ]
  %654 = phi double [ %683, %682 ], [ 0.000000e+00, %650 ]
  %655 = shl nuw i64 1, %653
  %656 = and i64 %655, %598
  %657 = icmp eq i64 %656, 0
  br i1 %657, label %662, label %658

658:                                              ; preds = %652
  %659 = getelementptr inbounds nuw [8 x i8], ptr %5, i64 %653
  %660 = load double, ptr %659, align 8, !tbaa !14
  %661 = fadd double %654, %660
  br label %662

662:                                              ; preds = %658, %652
  %663 = phi double [ %661, %658 ], [ %654, %652 ]
  %664 = shl nuw i64 2, %653
  %665 = and i64 %664, %598
  %666 = icmp eq i64 %665, 0
  br i1 %666, label %672, label %667

667:                                              ; preds = %662
  %668 = getelementptr inbounds nuw [8 x i8], ptr %5, i64 %653
  %669 = getelementptr inbounds nuw i8, ptr %668, i64 8
  %670 = load double, ptr %669, align 8, !tbaa !14
  %671 = fadd double %663, %670
  br label %672

672:                                              ; preds = %667, %662
  %673 = phi double [ %671, %667 ], [ %663, %662 ]
  %674 = shl nuw i64 4, %653
  %675 = and i64 %674, %598
  %676 = icmp eq i64 %675, 0
  br i1 %676, label %682, label %677

677:                                              ; preds = %672
  %678 = getelementptr inbounds nuw [8 x i8], ptr %5, i64 %653
  %679 = getelementptr inbounds nuw i8, ptr %678, i64 16
  %680 = load double, ptr %679, align 8, !tbaa !14
  %681 = fadd double %673, %680
  br label %682

682:                                              ; preds = %677, %672
  %683 = phi double [ %681, %677 ], [ %673, %672 ]
  %684 = add nuw nsw i64 %653, 3
  %685 = icmp eq i64 %684, 48
  br i1 %685, label %686, label %652, !llvm.loop !48

686:                                              ; preds = %682
  %687 = fcmp ogt double %683, 1.000000e+06
  %688 = select i1 %687, double 1.000000e+06, double %683
  br label %730

689:                                              ; preds = %650, %719
  %690 = phi i64 [ %721, %719 ], [ 0, %650 ]
  %691 = phi double [ %720, %719 ], [ 0.000000e+00, %650 ]
  %692 = shl nuw i64 1, %690
  %693 = and i64 %692, %598
  %694 = icmp eq i64 %693, 0
  br i1 %694, label %699, label %695

695:                                              ; preds = %689
  %696 = getelementptr inbounds nuw [8 x i8], ptr %5, i64 %690
  %697 = load double, ptr %696, align 8, !tbaa !14
  %698 = fadd double %691, %697
  br label %699

699:                                              ; preds = %695, %689
  %700 = phi double [ %698, %695 ], [ %691, %689 ]
  %701 = shl nuw i64 2, %690
  %702 = and i64 %701, %598
  %703 = icmp eq i64 %702, 0
  br i1 %703, label %709, label %704

704:                                              ; preds = %699
  %705 = getelementptr inbounds nuw [8 x i8], ptr %5, i64 %690
  %706 = getelementptr inbounds nuw i8, ptr %705, i64 8
  %707 = load double, ptr %706, align 8, !tbaa !14
  %708 = fadd double %700, %707
  br label %709

709:                                              ; preds = %704, %699
  %710 = phi double [ %708, %704 ], [ %700, %699 ]
  %711 = shl nuw i64 4, %690
  %712 = and i64 %711, %598
  %713 = icmp eq i64 %712, 0
  br i1 %713, label %719, label %714

714:                                              ; preds = %709
  %715 = getelementptr inbounds nuw [8 x i8], ptr %5, i64 %690
  %716 = getelementptr inbounds nuw i8, ptr %715, i64 16
  %717 = load double, ptr %716, align 8, !tbaa !14
  %718 = fadd double %710, %717
  br label %719

719:                                              ; preds = %714, %709
  %720 = phi double [ %718, %714 ], [ %710, %709 ]
  %721 = add nuw nsw i64 %690, 3
  %722 = icmp eq i64 %721, 48
  br i1 %722, label %723, label %689, !llvm.loop !48

723:                                              ; preds = %719
  %724 = fcmp ogt double %651, 0.000000e+00
  %725 = uitofp i1 %724 to double
  %726 = fcmp ogt double %720, 1.000000e+06
  %727 = select i1 %726, double 1.000000e+06, double %720
  %728 = fcmp ogt double %727, 0.000000e+00
  %729 = uitofp i1 %728 to double
  br label %730

730:                                              ; preds = %723, %686
  %731 = phi double [ %651, %686 ], [ %725, %723 ]
  %732 = phi double [ %688, %686 ], [ %729, %723 ]
  %733 = fadd double %732, 1.000000e+00
  %734 = fadd double %731, 1.000000e+00
  %735 = select i1 %585, double %733, double %734
  %736 = fadd double %734, %733
  %737 = fdiv double %735, %736
  %738 = fadd double %737, f0x3D719799812DEA11
  %739 = tail call double @log(double noundef %738) #14
  call void @llvm.lifetime.end.p0(ptr nonnull %5) #14
  br label %740

740:                                              ; preds = %730, %588
  %741 = phi double [ %595, %588 ], [ %739, %730 ]
  %742 = getelementptr inbounds nuw [8 x i8], ptr @run_arm.lw, i64 %587
  %743 = load double, ptr %742, align 8, !tbaa !14
  %744 = fadd double %741, %743
  store double %744, ptr %742, align 8, !tbaa !14
  %745 = add nuw nsw i64 %587, 1
  %746 = icmp eq i64 %745, %402
  br i1 %746, label %747, label %586, !llvm.loop !49

747:                                              ; preds = %740, %578
  %748 = add nuw nsw i32 %415, 1
  %749 = icmp eq i32 %748, 100
  br i1 %749, label %750, label %414

750:                                              ; preds = %747, %548, %461, %446
  %751 = phi i32 [ %415, %548 ], [ %415, %461 ], [ %415, %446 ], [ 100, %747 ]
  %752 = load double, ptr @run_arm.lw, align 16, !tbaa !14
  br i1 %401, label %753, label %776

753:                                              ; preds = %750
  %754 = add nsw i64 %402, -1
  %755 = and i64 %754, 1
  %756 = icmp eq i32 %297, 2
  br i1 %756, label %761, label %757

757:                                              ; preds = %753
  %758 = and i64 %754, -2
  br label %780

759:                                              ; preds = %780
  %760 = icmp eq i64 %755, 0
  br i1 %760, label %771, label %761

761:                                              ; preds = %759, %753
  %762 = phi double [ %752, %753 ], [ %798, %759 ]
  %763 = phi i64 [ 1, %753 ], [ %797, %759 ]
  %764 = phi i32 [ 0, %753 ], [ %796, %759 ]
  %765 = trunc i64 %754 to i1
  tail call void @llvm.assume(i1 %765)
  %766 = getelementptr inbounds nuw [8 x i8], ptr @run_arm.lw, i64 %763
  %767 = load double, ptr %766, align 8, !tbaa !14
  %768 = fcmp ogt double %767, %762
  %769 = trunc nuw nsw i64 %763 to i32
  %770 = select i1 %768, i32 %769, i32 %764
  br label %771

771:                                              ; preds = %759, %761
  %772 = phi i32 [ %796, %759 ], [ %770, %761 ]
  %773 = zext nneg i32 %772 to i64
  %774 = getelementptr inbounds nuw [8 x i8], ptr @run_arm.lw, i64 %773
  %775 = load double, ptr %774, align 8, !tbaa !14
  br label %777

776:                                              ; preds = %750
  br i1 %301, label %777, label %801

777:                                              ; preds = %776, %771
  %778 = phi double [ %775, %771 ], [ %752, %776 ]
  %779 = phi i64 [ %773, %771 ], [ 0, %776 ]
  br label %807

780:                                              ; preds = %780, %757
  %781 = phi double [ %752, %757 ], [ %798, %780 ]
  %782 = phi i64 [ 1, %757 ], [ %797, %780 ]
  %783 = phi i32 [ 0, %757 ], [ %796, %780 ]
  %784 = phi i64 [ 0, %757 ], [ %799, %780 ]
  %785 = getelementptr inbounds nuw [8 x i8], ptr @run_arm.lw, i64 %782
  %786 = load double, ptr %785, align 8, !tbaa !14
  %787 = fcmp ogt double %786, %781
  %788 = trunc nuw nsw i64 %782 to i32
  %789 = select i1 %787, i32 %788, i32 %783
  %790 = add nuw nsw i64 %782, 1
  %791 = select i1 %787, double %786, double %781
  %792 = getelementptr inbounds nuw [8 x i8], ptr @run_arm.lw, i64 %790
  %793 = load double, ptr %792, align 8, !tbaa !14
  %794 = fcmp ogt double %793, %791
  %795 = trunc nuw nsw i64 %790 to i32
  %796 = select i1 %794, i32 %795, i32 %789
  %797 = add nuw nsw i64 %782, 2
  %798 = select i1 %794, double %793, double %791
  %799 = add nuw i64 %784, 2
  %800 = icmp eq i64 %799, %758
  br i1 %800, label %759, label %780, !llvm.loop !50

801:                                              ; preds = %807, %776
  %802 = phi double [ %752, %776 ], [ %778, %807 ]
  %803 = phi i64 [ 0, %776 ], [ %779, %807 ]
  %804 = phi double [ 0.000000e+00, %776 ], [ %814, %807 ]
  %805 = fdiv double 1.000000e+00, %804
  %806 = fcmp ult double %805, f0x3FEE666666666666
  br i1 %806, label %824, label %817

807:                                              ; preds = %807, %777
  %808 = phi i64 [ 0, %777 ], [ %815, %807 ]
  %809 = phi double [ 0.000000e+00, %777 ], [ %814, %807 ]
  %810 = getelementptr inbounds nuw [8 x i8], ptr @run_arm.lw, i64 %808
  %811 = load double, ptr %810, align 8, !tbaa !14
  %812 = fsub double %811, %778
  %813 = tail call double @exp(double noundef %812) #14
  %814 = fadd double %809, %813
  %815 = add nuw nsw i64 %808, 1
  %816 = icmp eq i64 %815, %402
  br i1 %816, label %801, label %807, !llvm.loop !51

817:                                              ; preds = %801
  %818 = add nsw i32 %179, 1
  %819 = getelementptr inbounds nuw [8 x i8], ptr @run_arm.C, i64 %803
  %820 = load i64, ptr %819, align 8, !tbaa !12
  %821 = icmp ne i64 %820, 4295032832
  %822 = zext i1 %821 to i32
  %823 = add nsw i32 %178, %822
  br label %824

824:                                              ; preds = %817, %801
  %825 = phi i32 [ %179, %801 ], [ %818, %817 ]
  %826 = phi i32 [ %178, %801 ], [ %823, %817 ]
  %827 = uitofp nneg i32 %751 to double
  %828 = fadd double %177, %827
  br i1 %301, label %829, label %845

829:                                              ; preds = %824, %841
  %830 = phi i64 [ %843, %841 ], [ 0, %824 ]
  %831 = phi double [ %842, %841 ], [ 0.000000e+00, %824 ]
  %832 = getelementptr inbounds nuw [8 x i8], ptr @run_arm.C, i64 %830
  %833 = load i64, ptr %832, align 8, !tbaa !12
  %834 = icmp eq i64 %833, 4295032832
  br i1 %834, label %835, label %841

835:                                              ; preds = %829
  %836 = getelementptr inbounds nuw [8 x i8], ptr @run_arm.lw, i64 %830
  %837 = load double, ptr %836, align 8, !tbaa !14
  %838 = fsub double %837, %802
  %839 = tail call double @exp(double noundef %838) #14
  %840 = fdiv double %839, %804
  br label %841

841:                                              ; preds = %835, %829
  %842 = phi double [ %840, %835 ], [ %831, %829 ]
  %843 = add nuw nsw i64 %830, 1
  %844 = icmp eq i64 %843, %402
  br i1 %844, label %845, label %829, !llvm.loop !52

845:                                              ; preds = %841, %824
  %846 = phi double [ 0.000000e+00, %824 ], [ %842, %841 ]
  %847 = fsub double 1.000000e+00, %846
  %848 = tail call double @llvm.fmuladd.f64(double %847, double %847, double %176)
  call void @llvm.lifetime.end.p0(ptr nonnull %4) #14
  %849 = add nuw nsw i64 %175, 1
  %850 = icmp eq i64 %849, 5
  br i1 %850, label %163, label %174, !llvm.loop !53

851:                                              ; preds = %159, %148
  %852 = phi ptr [ @str.17, %148 ], [ @str, %159 ]
  %853 = tail call i32 @puts(ptr nonnull dereferenceable(1) %852)
  ret i32 0
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read)
declare i32 @strcmp(ptr noundef captures(none), ptr noundef captures(none)) local_unnamed_addr #1

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #2

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #2

; Function Attrs: nofree nounwind
declare noundef i32 @printf(ptr noundef readonly captures(none), ...) local_unnamed_addr #3

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #2

; Function Attrs: nofree norecurse nosync nounwind sspstrong memory(readwrite, argmem: none, inaccessiblemem: none, target_mem: none) uwtable
define internal fastcc void @build() unnamed_addr #4 {
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(384) @adj, i8 0, i64 384, i1 false)
  br label %1

1:                                                ; preds = %1, %0
  %2 = phi i64 [ 0, %0 ], [ %12, %1 ]
  %3 = phi <2 x i64> [ <i64 0, i64 1>, %0 ], [ %13, %1 ]
  %4 = shl nuw nsw <2 x i64> splat (i64 2), %3
  %5 = shl nuw nsw <2 x i64> splat (i64 8), %3
  %6 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %2
  %7 = getelementptr inbounds nuw i8, ptr %6, i64 16
  %8 = load <2 x i64>, ptr %6, align 16, !tbaa !12
  %9 = load <2 x i64>, ptr %7, align 16, !tbaa !12
  %10 = or <2 x i64> %8, %4
  %11 = or <2 x i64> %9, %5
  store <2 x i64> %10, ptr %6, align 16, !tbaa !12
  store <2 x i64> %11, ptr %7, align 16, !tbaa !12
  %12 = add nuw i64 %2, 4
  %13 = add nuw <2 x i64> %3, splat (i64 4)
  %14 = icmp eq i64 %12, 44
  br i1 %14, label %15, label %1, !llvm.loop !54

15:                                               ; preds = %1
  %16 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 352), align 16, !tbaa !12
  %17 = or i64 %16, 35184372088832
  store i64 %17, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 352), align 16, !tbaa !12
  %18 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 360), align 8, !tbaa !12
  %19 = or i64 %18, 70368744177664
  store i64 %19, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 360), align 8, !tbaa !12
  %20 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 368), align 16, !tbaa !12
  %21 = or i64 %20, 140737488355328
  store i64 %21, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 368), align 16, !tbaa !12
  %22 = load i64, ptr @rs, align 8
  br label %23

23:                                               ; preds = %15, %43
  %24 = phi i64 [ 0, %15 ], [ %45, %43 ]
  %25 = phi i64 [ %22, %15 ], [ %44, %43 ]
  %26 = icmp samesign ult i64 %24, 45
  br i1 %26, label %27, label %43

27:                                               ; preds = %23
  %28 = shl i64 %25, 13
  %29 = xor i64 %28, %25
  %30 = lshr i64 %29, 7
  %31 = xor i64 %30, %29
  %32 = shl i64 %31, 17
  %33 = xor i64 %32, %31
  store i64 %33, ptr @rs, align 8, !tbaa !12
  %34 = lshr i64 %33, 11
  %35 = uitofp nneg i64 %34 to double
  %36 = fmul nnan double %35, f0x3CA0000000000000
  %37 = fcmp olt double %36, 5.000000e-01
  br i1 %37, label %38, label %43

38:                                               ; preds = %27
  %39 = shl nuw nsw i64 8, %24
  %40 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %24
  %41 = load i64, ptr %40, align 8, !tbaa !12
  %42 = or i64 %41, %39
  store i64 %42, ptr %40, align 8, !tbaa !12
  br label %43

43:                                               ; preds = %23, %27, %38
  %44 = phi i64 [ %25, %23 ], [ %33, %27 ], [ %33, %38 ]
  %45 = add nuw nsw i64 %24, 1
  %46 = icmp eq i64 %45, 48
  br i1 %46, label %48, label %23, !llvm.loop !55

47:                                               ; preds = %68
  ret void

48:                                               ; preds = %43, %68
  %49 = phi i64 [ %70, %68 ], [ 0, %43 ]
  %50 = phi i64 [ %69, %68 ], [ %44, %43 ]
  %51 = icmp samesign ult i64 %49, 43
  br i1 %51, label %52, label %68

52:                                               ; preds = %48
  %53 = shl i64 %50, 13
  %54 = xor i64 %53, %50
  %55 = lshr i64 %54, 7
  %56 = xor i64 %55, %54
  %57 = shl i64 %56, 17
  %58 = xor i64 %57, %56
  store i64 %58, ptr @rs, align 8, !tbaa !12
  %59 = lshr i64 %58, 11
  %60 = uitofp nneg i64 %59 to double
  %61 = fmul nnan double %60, f0x3CA0000000000000
  %62 = fcmp olt double %61, 5.000000e-01
  br i1 %62, label %63, label %68

63:                                               ; preds = %52
  %64 = shl nuw nsw i64 32, %49
  %65 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %49
  %66 = load i64, ptr %65, align 8, !tbaa !12
  %67 = or i64 %66, %64
  store i64 %67, ptr %65, align 8, !tbaa !12
  br label %68

68:                                               ; preds = %48, %52, %63
  %69 = phi i64 [ %50, %48 ], [ %58, %52 ], [ %58, %63 ]
  %70 = add nuw nsw i64 %49, 1
  %71 = icmp eq i64 %70, 48
  br i1 %71, label %47, label %48, !llvm.loop !56
}

; Function Attrs: nofree nounwind
declare noalias noundef ptr @fopen(ptr noundef readonly captures(none), ptr noundef readonly captures(none)) local_unnamed_addr #3

; Function Attrs: nofree nounwind
declare noundef i32 @fprintf(ptr noundef captures(none), ptr noundef readonly captures(none), ...) local_unnamed_addr #3

; Function Attrs: nofree nounwind
declare noundef i32 @fclose(ptr noundef captures(none)) local_unnamed_addr #3

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #5

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.cttz.i64(i64, i1 immarg) #6

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(errnomem: write)
declare double @exp(double noundef) local_unnamed_addr #7

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(errnomem: write)
declare double @log(double noundef) local_unnamed_addr #7

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #8

; Function Attrs: nofree nounwind
declare noundef i32 @puts(ptr noundef readonly captures(none)) local_unnamed_addr #9

; Function Attrs: nofree nounwind
declare noundef i32 @putchar(i32 noundef) local_unnamed_addr #9

; Function Attrs: nofree nounwind
declare noundef i64 @fwrite(ptr noundef readonly captures(none), i64 noundef, i64 noundef, ptr noundef captures(none)) local_unnamed_addr #9

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.log.f64(double) #10

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write)
declare void @llvm.assume(i1 noundef) #11

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: read)
declare ptr @llvm.load.relative.i64(ptr, i64) #12

attributes #0 = { nofree nounwind sspstrong uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #3 = { nofree nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nofree norecurse nosync nounwind sspstrong memory(readwrite, argmem: none, inaccessiblemem: none, target_mem: none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #6 = { mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #7 = { mustprogress nocallback nofree nosync nounwind willreturn memory(errnomem: write) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #8 = { mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #9 = { nofree nounwind }
attributes #10 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #11 = { nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write) }
attributes #12 = { nocallback nofree nosync nounwind willreturn memory(argmem: read) }
attributes #13 = { nounwind willreturn memory(read) }
attributes #14 = { nounwind }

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
!12 = !{!13, !13, i64 0}
!13 = !{!"long", !7, i64 0}
!14 = !{!15, !15, i64 0}
!15 = !{!"double", !7, i64 0}
!16 = distinct !{!16, !17}
!17 = !{!"llvm.loop.mustprogress"}
!18 = distinct !{!18, !17}
!19 = distinct !{!19, !17, !20, !21}
!20 = !{!"llvm.loop.isvectorized", i32 1}
!21 = !{!"llvm.loop.unroll.runtime.disable"}
!22 = distinct !{!22, !17}
!23 = !{!24, !6, i64 0}
!24 = !{!"", !6, i64 0, !6, i64 4, !6, i64 8}
!25 = !{!24, !6, i64 4}
!26 = !{!24, !6, i64 8}
!27 = distinct !{!27, !17}
!28 = distinct !{!28, !17}
!29 = distinct !{!29, !17}
!30 = distinct !{!30, !17}
!31 = distinct !{!31, !17}
!32 = distinct !{!32, !17}
!33 = distinct !{!33, !17, !20, !21}
!34 = distinct !{!34, !17}
!35 = distinct !{!35, !17}
!36 = distinct !{!36, !17, !20, !21}
!37 = distinct !{!37, !17}
!38 = distinct !{!38, !17}
!39 = distinct !{!39, !17}
!40 = distinct !{!40, !17}
!41 = distinct !{!41, !17, !21, !20}
!42 = distinct !{!42, !17}
!43 = distinct !{!43, !17}
!44 = !{!6, !6, i64 0}
!45 = distinct !{!45, !17}
!46 = distinct !{!46, !17}
!47 = distinct !{!47, !17, !20, !21}
!48 = distinct !{!48, !17}
!49 = distinct !{!49, !17}
!50 = distinct !{!50, !17}
!51 = distinct !{!51, !17}
!52 = distinct !{!52, !17}
!53 = distinct !{!53, !17}
!54 = distinct !{!54, !17, !20, !21}
!55 = distinct !{!55, !17}
!56 = distinct !{!56, !17}
