; ModuleID = 'src/policy.c'
source_filename = "src/policy.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@.str = private unnamed_addr constant [7 x i8] c"--emit\00", align 1
@.str.1 = private unnamed_addr constant [87 x i8] c"POLICY held-in LIFO exp=%.1f ok=%d/160 | policy exp=%.1f ok=%d/160 | reduction=%.1f%%\0A\00", align 1
@.str.2 = private unnamed_addr constant [87 x i8] c"POLICY OOD     LIFO exp=%.1f ok=%d/160 | policy exp=%.1f ok=%d/160 | reduction=%.1f%%\0A\00", align 1
@.str.3 = private unnamed_addr constant [31 x i8] c"POLICY weights=%d,%d,%d,%d,%d\0A\00", align 1
@W.0 = internal unnamed_addr global i32 0, align 16
@W.1 = internal unnamed_addr global i32 0, align 4
@W.2 = internal unnamed_addr global i32 0, align 8
@W.3 = internal unnamed_addr global i32 0, align 4
@W.4 = internal unnamed_addr global i32 0, align 16
@.str.5 = private unnamed_addr constant [14 x i8] c"POLICY-C-PASS\00", align 1
@.str.6 = private unnamed_addr constant [13 x i8] c"POLICY-C-NEG\00", align 1
@rs = internal unnamed_addr global i64 0, align 8
@.str.7 = private unnamed_addr constant [2 x i8] c"w\00", align 1
@.str.8 = private unnamed_addr constant [87 x i8] c";; \EC\9E\90\EB\8F\99 \EC\83\9D\EC\84\B1: policy.c --emit\0A(define sc-n %d)\0A(define sc-L %d)\0A(define sc-eps 0)\0A\00", align 1
@.str.9 = private unnamed_addr constant [23 x i8] c"(define sc-edges (list\00", align 1
@adj = internal unnamed_addr global [24 x i64] zeroinitializer, align 16
@.str.10 = private unnamed_addr constant [14 x i8] c" (list %d %d)\00", align 1
@.str.11 = private unnamed_addr constant [45 x i8] c"))\0A(define sc-S (list))\0A(define sc-obs (list\00", align 1
@.str.12 = private unnamed_addr constant [17 x i8] c" (list %d %d %d)\00", align 1
@.str.13 = private unnamed_addr constant [4 x i8] c"))\0A\00", align 1
@indeg = internal unnamed_addr global [24 x i32] zeroinitializer, align 16
@odeg = internal unnamed_addr global [24 x i32] zeroinitializer, align 16
@memo = internal unnamed_addr global [4032 x i8] zeroinitializer, align 16
@expcnt = internal unnamed_addr global i32 0, align 4
@str = private unnamed_addr constant [12 x i8] c"POLICY-EMIT\00", align 1

; Function Attrs: nofree nounwind sspstrong uwtable
define dso_local noundef i32 @main(i32 noundef %0, ptr nofree noundef readonly captures(none) %1) local_unnamed_addr #0 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = icmp sgt i32 %0, 2
  br i1 %7, label %8, label %109

8:                                                ; preds = %2
  %9 = getelementptr inbounds nuw i8, ptr %1, i64 8
  %10 = load ptr, ptr %9, align 8, !tbaa !9
  %11 = tail call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %10, ptr noundef nonnull dereferenceable(7) @.str) #13
  %12 = icmp eq i32 %11, 0
  br i1 %12, label %13, label %109

13:                                               ; preds = %8
  %14 = getelementptr inbounds nuw i8, ptr %1, i64 16
  %15 = load ptr, ptr %14, align 8, !tbaa !9
  store i64 88172645463325252, ptr @rs, align 8, !tbaa !12
  tail call fastcc void @build_chain()
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(96) @indeg, i8 0, i64 96, i1 false)
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(96) @odeg, i8 0, i64 96, i1 false)
  br label %16

16:                                               ; preds = %23, %13
  %17 = phi i64 [ 0, %13 ], [ %24, %23 ]
  %18 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %17
  %19 = load i64, ptr %18, align 8, !tbaa !12
  %20 = tail call range(i64 0, 65) i64 @llvm.ctpop.i64(i64 %19)
  %21 = trunc nuw nsw i64 %20 to i32
  %22 = getelementptr inbounds nuw [4 x i8], ptr @odeg, i64 %17
  store i32 %21, ptr %22, align 4, !tbaa !14
  br label %26

23:                                               ; preds = %44
  %24 = add nuw nsw i64 %17, 1
  %25 = icmp eq i64 %24, 24
  br i1 %25, label %47, label %16, !llvm.loop !15

26:                                               ; preds = %44, %16
  %27 = phi i64 [ 0, %16 ], [ %45, %44 ]
  %28 = shl nuw nsw i64 1, %27
  %29 = and i64 %28, %19
  %30 = icmp eq i64 %29, 0
  br i1 %30, label %35, label %31

31:                                               ; preds = %26
  %32 = getelementptr inbounds nuw [4 x i8], ptr @indeg, i64 %27
  %33 = load i32, ptr %32, align 8, !tbaa !14
  %34 = add nsw i32 %33, 1
  store i32 %34, ptr %32, align 8, !tbaa !14
  br label %35

35:                                               ; preds = %31, %26
  %36 = shl nuw nsw i64 2, %27
  %37 = and i64 %36, %19
  %38 = icmp eq i64 %37, 0
  br i1 %38, label %44, label %39

39:                                               ; preds = %35
  %40 = getelementptr inbounds nuw [4 x i8], ptr @indeg, i64 %27
  %41 = getelementptr inbounds nuw i8, ptr %40, i64 4
  %42 = load i32, ptr %41, align 4, !tbaa !14
  %43 = add nsw i32 %42, 1
  store i32 %43, ptr %41, align 4, !tbaa !14
  br label %44

44:                                               ; preds = %39, %35
  %45 = add nuw nsw i64 %27, 2
  %46 = icmp eq i64 %45, 24
  br i1 %46, label %23, label %26, !llvm.loop !17

47:                                               ; preds = %23
  %48 = tail call noalias ptr @fopen(ptr noundef readonly %15, ptr noundef nonnull @.str.7)
  %49 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %48, ptr noundef nonnull @.str.8, i32 noundef 24, i32 noundef 6) #14
  %50 = tail call i64 @fwrite(ptr nonnull @.str.9, i64 22, i64 1, ptr %48)
  br label %51

51:                                               ; preds = %57, %47
  %52 = phi i64 [ 0, %47 ], [ %58, %57 ]
  %53 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %52
  %54 = trunc nuw nsw i64 %52 to i32
  br label %60

55:                                               ; preds = %57
  %56 = tail call i64 @fwrite(ptr nonnull @.str.11, i64 44, i64 1, ptr %48)
  br label %72

57:                                               ; preds = %69
  %58 = add nuw nsw i64 %52, 1
  %59 = icmp eq i64 %58, 24
  br i1 %59, label %55, label %51, !llvm.loop !18

60:                                               ; preds = %69, %51
  %61 = phi i64 [ 0, %51 ], [ %70, %69 ]
  %62 = load i64, ptr %53, align 8, !tbaa !12
  %63 = shl nuw nsw i64 1, %61
  %64 = and i64 %62, %63
  %65 = icmp eq i64 %64, 0
  br i1 %65, label %69, label %66

66:                                               ; preds = %60
  %67 = trunc nuw nsw i64 %61 to i32
  %68 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %48, ptr noundef nonnull @.str.10, i32 noundef %54, i32 noundef %67) #14
  br label %69

69:                                               ; preds = %66, %60
  %70 = add nuw nsw i64 %61, 1
  %71 = icmp eq i64 %70, 24
  br i1 %71, label %57, label %60, !llvm.loop !19

72:                                               ; preds = %72, %55
  %73 = phi i32 [ 0, %55 ], [ %103, %72 ]
  %74 = load i64, ptr @rs, align 8, !tbaa !12
  %75 = shl i64 %74, 13
  %76 = xor i64 %75, %74
  %77 = lshr i64 %76, 7
  %78 = xor i64 %77, %76
  %79 = shl i64 %78, 17
  %80 = xor i64 %79, %78
  %81 = lshr i64 %80, 11
  %82 = uitofp nneg i64 %81 to double
  %83 = fmul nnan double %82, f0x3CA0000000000000
  %84 = fmul nnan double %83, 2.200000e+01
  %85 = fptosi double %84 to i32
  %86 = add nsw i32 %85, 1
  %87 = shl i64 %80, 13
  %88 = xor i64 %87, %80
  %89 = lshr i64 %88, 7
  %90 = xor i64 %89, %88
  %91 = shl i64 %90, 17
  %92 = xor i64 %91, %90
  store i64 %92, ptr @rs, align 8, !tbaa !12
  %93 = lshr i64 %92, 11
  %94 = uitofp nneg i64 %93 to double
  %95 = fmul nnan double %94, f0x3CA0000000000000
  %96 = sub i32 23, %85
  %97 = sitofp i32 %96 to double
  %98 = fmul double %95, %97
  %99 = fptosi double %98 to i32
  %100 = add nsw i32 %86, %99
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(4032) @memo, i8 -1, i64 4032, i1 false), !tbaa !20
  store i32 0, ptr @expcnt, align 4, !tbaa !14
  %101 = tail call fastcc range(i32 -128, 128) i32 @dfs(i32 noundef %85, i32 noundef %100, i32 noundef 6, i32 noundef 0)
  %102 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %48, ptr noundef nonnull @.str.12, i32 noundef %85, i32 noundef %100, i32 noundef %101) #14
  %103 = add nuw nsw i32 %73, 1
  %104 = icmp eq i32 %103, 20
  br i1 %104, label %105, label %72, !llvm.loop !21

105:                                              ; preds = %72
  %106 = tail call i64 @fwrite(ptr nonnull @.str.13, i64 3, i64 1, ptr %48)
  %107 = tail call i32 @fclose(ptr noundef %48)
  %108 = tail call i32 @puts(ptr nonnull dereferenceable(1) @str)
  br label %347

109:                                              ; preds = %8, %2
  %110 = load i32, ptr @W.0, align 16
  %111 = load i32, ptr @W.1, align 4
  %112 = load i32, ptr @W.2, align 8
  %113 = load i32, ptr @W.3, align 4
  %114 = load i32, ptr @W.4, align 16
  %115 = insertelement <2 x i32> poison, i32 %112, i64 0
  %116 = insertelement <2 x i32> %115, i32 %111, i64 1
  %117 = insertelement <2 x i32> poison, i32 %114, i64 0
  %118 = insertelement <2 x i32> %117, i32 %113, i64 1
  br label %119

119:                                              ; preds = %160, %109
  %120 = phi i32 [ %110, %109 ], [ %301, %160 ]
  %121 = phi i64 [ 0, %109 ], [ %161, %160 ]
  %122 = phi <2 x i32> [ %116, %109 ], [ %163, %160 ]
  %123 = phi <2 x i32> [ %118, %109 ], [ %164, %160 ]
  %124 = mul nuw nsw i64 %121, 7
  %125 = add nuw nsw i64 %124, 88172645463325252
  store i64 %125, ptr @rs, align 8, !tbaa !12
  tail call fastcc void @build_chain()
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(96) @indeg, i8 0, i64 96, i1 false)
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(96) @odeg, i8 0, i64 96, i1 false)
  br label %126

126:                                              ; preds = %133, %119
  %127 = phi i64 [ 0, %119 ], [ %134, %133 ]
  %128 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %127
  %129 = load i64, ptr %128, align 8, !tbaa !12
  %130 = tail call range(i64 0, 65) i64 @llvm.ctpop.i64(i64 %129)
  %131 = trunc nuw nsw i64 %130 to i32
  %132 = getelementptr inbounds nuw [4 x i8], ptr @odeg, i64 %127
  store i32 %131, ptr %132, align 4, !tbaa !14
  br label %139

133:                                              ; preds = %157
  %134 = add nuw nsw i64 %127, 1
  %135 = icmp eq i64 %134, 24
  br i1 %135, label %136, label %126, !llvm.loop !15

136:                                              ; preds = %133
  %137 = load i64, ptr @rs, align 8, !tbaa !12
  %138 = shufflevector <2 x i32> %123, <2 x i32> %122, <4 x i32> <i32 0, i32 1, i32 2, i32 3>
  br label %165

139:                                              ; preds = %157, %126
  %140 = phi i64 [ 0, %126 ], [ %158, %157 ]
  %141 = shl nuw nsw i64 1, %140
  %142 = and i64 %141, %129
  %143 = icmp eq i64 %142, 0
  br i1 %143, label %148, label %144

144:                                              ; preds = %139
  %145 = getelementptr inbounds nuw [4 x i8], ptr @indeg, i64 %140
  %146 = load i32, ptr %145, align 8, !tbaa !14
  %147 = add nsw i32 %146, 1
  store i32 %147, ptr %145, align 8, !tbaa !14
  br label %148

148:                                              ; preds = %144, %139
  %149 = shl nuw nsw i64 2, %140
  %150 = and i64 %149, %129
  %151 = icmp eq i64 %150, 0
  br i1 %151, label %157, label %152

152:                                              ; preds = %148
  %153 = getelementptr inbounds nuw [4 x i8], ptr @indeg, i64 %140
  %154 = getelementptr inbounds nuw i8, ptr %153, i64 4
  %155 = load i32, ptr %154, align 4, !tbaa !14
  %156 = add nsw i32 %155, 1
  store i32 %156, ptr %154, align 4, !tbaa !14
  br label %157

157:                                              ; preds = %152, %148
  %158 = add nuw nsw i64 %140, 2
  %159 = icmp eq i64 %158, 24
  br i1 %159, label %133, label %139, !llvm.loop !17

160:                                              ; preds = %200
  %161 = add nuw nsw i64 %121, 1
  %162 = icmp eq i64 %161, 10
  %163 = shufflevector <4 x i32> %304, <4 x i32> poison, <2 x i32> <i32 2, i32 3>
  %164 = shufflevector <4 x i32> %304, <4 x i32> poison, <2 x i32> <i32 0, i32 1>
  br i1 %162, label %311, label %119, !llvm.loop !22

165:                                              ; preds = %200, %136
  %166 = phi i32 [ %120, %136 ], [ %301, %200 ]
  %167 = phi i32 [ %120, %136 ], [ %302, %200 ]
  %168 = phi i32 [ 0, %136 ], [ %201, %200 ]
  %169 = phi i64 [ %137, %136 ], [ %190, %200 ]
  %170 = phi <4 x i32> [ %138, %136 ], [ %304, %200 ]
  %171 = phi <2 x i32> [ %122, %136 ], [ %305, %200 ]
  %172 = phi <2 x i32> [ %123, %136 ], [ %307, %200 ]
  %173 = shl i64 %169, 13
  %174 = xor i64 %173, %169
  %175 = lshr i64 %174, 7
  %176 = xor i64 %175, %174
  %177 = shl i64 %176, 17
  %178 = xor i64 %177, %176
  %179 = lshr i64 %178, 11
  %180 = uitofp nneg i64 %179 to double
  %181 = fmul nnan double %180, f0x3CA0000000000000
  %182 = fmul nnan double %181, 2.200000e+01
  %183 = fptosi double %182 to i32
  %184 = add nsw i32 %183, 1
  %185 = shl i64 %178, 13
  %186 = xor i64 %185, %178
  %187 = lshr i64 %186, 7
  %188 = xor i64 %187, %186
  %189 = shl i64 %188, 17
  %190 = xor i64 %189, %188
  store i64 %190, ptr @rs, align 8, !tbaa !12
  %191 = lshr i64 %190, 11
  %192 = uitofp nneg i64 %191 to double
  %193 = fmul nnan double %192, f0x3CA0000000000000
  %194 = sub i32 23, %183
  %195 = sitofp i32 %194 to double
  %196 = fmul double %193, %195
  %197 = fptosi double %196 to i32
  %198 = add nsw i32 %184, %197
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(4032) @memo, i8 -1, i64 4032, i1 false), !tbaa !20
  store i32 0, ptr @expcnt, align 4, !tbaa !14
  %199 = tail call fastcc range(i32 -128, 128) i32 @dfs(i32 noundef %183, i32 noundef %198, i32 noundef 6, i32 noundef 0)
  br label %203

200:                                              ; preds = %300
  %201 = add nuw nsw i32 %168, 1
  %202 = icmp eq i32 %201, 8
  br i1 %202, label %160, label %165, !llvm.loop !23

203:                                              ; preds = %300, %165
  %204 = phi i32 [ %166, %165 ], [ %301, %300 ]
  %205 = phi i32 [ %167, %165 ], [ %302, %300 ]
  %206 = phi i32 [ %167, %165 ], [ %303, %300 ]
  %207 = phi i64 [ 0, %165 ], [ %309, %300 ]
  %208 = phi <4 x i32> [ %170, %165 ], [ %304, %300 ]
  %209 = phi <2 x i32> [ %171, %165 ], [ %306, %300 ]
  %210 = phi <2 x i32> [ %171, %165 ], [ %305, %300 ]
  %211 = phi <2 x i32> [ %172, %165 ], [ %308, %300 ]
  %212 = phi <2 x i32> [ %172, %165 ], [ %307, %300 ]
  %213 = getelementptr inbounds nuw i8, ptr @memo, i64 %207
  %214 = load i8, ptr %213, align 1, !tbaa !20
  %215 = icmp eq i8 %214, -1
  br i1 %215, label %300, label %216

216:                                              ; preds = %203
  %217 = trunc i64 %207 to i16
  %218 = urem i16 %217, 7
  %219 = udiv i16 %217, 7
  %220 = udiv i16 %217, 168
  %221 = zext nneg i16 %220 to i32
  %222 = urem i16 %219, 24
  %223 = zext nneg i16 %222 to i32
  %224 = uitofp nneg i16 %218 to double
  %225 = zext nneg i16 %220 to i64
  %226 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %225
  %227 = load i64, ptr %226, align 8, !tbaa !12
  %228 = zext nneg i16 %222 to i64
  %229 = shl nuw nsw i64 1, %228
  %230 = and i64 %227, %229
  %231 = icmp eq i64 %230, 0
  %232 = getelementptr inbounds nuw [4 x i8], ptr @indeg, i64 %228
  %233 = load i32, ptr %232, align 4, !tbaa !14
  %234 = sitofp i32 %233 to double
  %235 = getelementptr inbounds nuw [4 x i8], ptr @odeg, i64 %225
  %236 = load i32, ptr %235, align 4, !tbaa !14
  %237 = sitofp i32 %236 to double
  %238 = sub nsw i32 %221, %223
  %239 = sitofp i32 %238 to double
  %240 = tail call double @llvm.fabs.f64(double %239)
  %241 = shufflevector <2 x i32> %211, <2 x i32> poison, <4 x i32> <i32 poison, i32 1, i32 poison, i32 poison>
  %242 = insertelement <4 x i32> %241, i32 %206, i64 0
  %243 = shufflevector <2 x i32> %209, <2 x i32> poison, <4 x i32> <i32 0, i32 1, i32 poison, i32 poison>
  %244 = shufflevector <4 x i32> %242, <4 x i32> %243, <4 x i32> <i32 0, i32 1, i32 4, i32 5>
  %245 = sitofp <4 x i32> %244 to <4 x double>
  %246 = extractelement <2 x i32> %211, i64 0
  %247 = sitofp i32 %246 to double
  %248 = icmp eq i8 %214, 1
  %249 = uitofp i1 %248 to double
  %250 = select i1 %231, double 0.000000e+00, double 1.000000e+00
  %251 = insertelement <2 x double> poison, double %240, i64 0
  %252 = insertelement <2 x double> %251, double %234, i64 1
  %253 = fdiv <2 x double> %252, splat (double 2.400000e+01)
  %254 = insertelement <2 x double> poison, double %224, i64 0
  %255 = insertelement <2 x double> %254, double %237, i64 1
  %256 = fdiv <2 x double> %255, <double 6.000000e+00, double 2.400000e+01>
  %257 = shufflevector <2 x double> %256, <2 x double> %253, <4 x i32> <i32 0, i32 1, i32 3, i32 poison>
  %258 = insertelement <4 x double> %257, double %250, i64 3
  %259 = fmul <4 x double> %258, %245
  %260 = fdiv <4 x double> %259, splat (double 1.000000e+03)
  %261 = extractelement <4 x double> %260, i64 0
  %262 = fadd double %261, 0.000000e+00
  %263 = extractelement <4 x double> %260, i64 3
  %264 = fadd double %262, %263
  %265 = extractelement <4 x double> %260, i64 2
  %266 = fadd double %264, %265
  %267 = extractelement <4 x double> %260, i64 1
  %268 = fadd double %266, %267
  %269 = extractelement <2 x double> %253, i64 0
  %270 = fmul double %269, %247
  %271 = fdiv double %270, 1.000000e+03
  %272 = fadd double %271, %268
  %273 = fneg double %272
  %274 = tail call double @exp(double noundef %273) #14
  %275 = fadd double %274, 1.000000e+00
  %276 = fdiv double 1.000000e+00, %275
  %277 = fsub double %249, %276
  %278 = extractelement <2 x double> %256, i64 0
  %279 = fmul double %278, %277
  %280 = fmul double %279, 5.000000e-02
  %281 = fmul double %280, 1.000000e+03
  %282 = fptosi double %281 to i32
  %283 = add nsw i32 %206, %282
  store i32 %283, ptr @W.0, align 16, !tbaa !14
  %284 = shufflevector <2 x double> %253, <2 x double> %256, <4 x i32> <i32 0, i32 3, i32 1, i32 poison>
  %285 = insertelement <4 x double> %284, double %250, i64 3
  %286 = insertelement <4 x double> poison, double %277, i64 0
  %287 = shufflevector <4 x double> %286, <4 x double> poison, <4 x i32> zeroinitializer
  %288 = fmul <4 x double> %285, %287
  %289 = fmul <4 x double> %288, splat (double 5.000000e-02)
  %290 = fmul <4 x double> %289, splat (double 1.000000e+03)
  %291 = fptosi <4 x double> %290 to <4 x i32>
  %292 = shufflevector <2 x i32> %211, <2 x i32> %209, <4 x i32> <i32 0, i32 1, i32 2, i32 3>
  %293 = add nsw <4 x i32> %292, %291
  %294 = extractelement <4 x i32> %293, i64 3
  store i32 %294, ptr @W.1, align 4, !tbaa !14
  %295 = extractelement <4 x i32> %293, i64 2
  store i32 %295, ptr @W.2, align 8, !tbaa !14
  %296 = extractelement <4 x i32> %293, i64 1
  store i32 %296, ptr @W.3, align 4, !tbaa !14
  %297 = extractelement <4 x i32> %293, i64 0
  store i32 %297, ptr @W.4, align 16, !tbaa !14
  %298 = shufflevector <4 x i32> %293, <4 x i32> poison, <2 x i32> <i32 2, i32 3>
  %299 = shufflevector <4 x i32> %293, <4 x i32> poison, <2 x i32> <i32 0, i32 1>
  br label %300

300:                                              ; preds = %216, %203
  %301 = phi i32 [ %283, %216 ], [ %204, %203 ]
  %302 = phi i32 [ %283, %216 ], [ %205, %203 ]
  %303 = phi i32 [ %283, %216 ], [ %206, %203 ]
  %304 = phi <4 x i32> [ %293, %216 ], [ %208, %203 ]
  %305 = phi <2 x i32> [ %298, %216 ], [ %210, %203 ]
  %306 = phi <2 x i32> [ %298, %216 ], [ %209, %203 ]
  %307 = phi <2 x i32> [ %299, %216 ], [ %212, %203 ]
  %308 = phi <2 x i32> [ %299, %216 ], [ %211, %203 ]
  %309 = add nuw nsw i64 %207, 1
  %310 = icmp eq i64 %309, 4032
  br i1 %310, label %200, label %203, !llvm.loop !24

311:                                              ; preds = %160
  call void @llvm.lifetime.start.p0(ptr nonnull %3) #14
  call void @llvm.lifetime.start.p0(ptr nonnull %4) #14
  call void @llvm.lifetime.start.p0(ptr nonnull %5) #14
  call void @llvm.lifetime.start.p0(ptr nonnull %6) #14
  %312 = call fastcc double @eval(i32 noundef 0, i32 noundef 0, ptr noundef %3)
  %313 = call fastcc double @eval(i32 noundef 0, i32 noundef 1, ptr noundef %4)
  %314 = call fastcc double @eval(i32 noundef 1, i32 noundef 0, ptr noundef %5)
  %315 = call fastcc double @eval(i32 noundef 1, i32 noundef 1, ptr noundef %6)
  %316 = load i32, ptr %3, align 4, !tbaa !14
  %317 = load i32, ptr %4, align 4, !tbaa !14
  %318 = insertelement <2 x double> poison, double %314, i64 0
  %319 = insertelement <2 x double> %318, double %312, i64 1
  %320 = insertelement <2 x double> poison, double %315, i64 0
  %321 = insertelement <2 x double> %320, double %313, i64 1
  %322 = fsub <2 x double> %319, %321
  %323 = fdiv <2 x double> %322, %319
  %324 = fmul <2 x double> %323, splat (double 1.000000e+02)
  %325 = extractelement <2 x double> %324, i64 1
  %326 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.1, double noundef %312, i32 noundef %316, double noundef %313, i32 noundef %317, double noundef %325)
  %327 = load i32, ptr %5, align 4, !tbaa !14
  %328 = load i32, ptr %6, align 4, !tbaa !14
  %329 = extractelement <2 x double> %324, i64 0
  %330 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.2, double noundef %314, i32 noundef %327, double noundef %315, i32 noundef %328, double noundef %329)
  %331 = load i32, ptr @W.0, align 16, !tbaa !14
  %332 = load i32, ptr @W.1, align 4, !tbaa !14
  %333 = load i32, ptr @W.2, align 8, !tbaa !14
  %334 = load i32, ptr @W.3, align 4, !tbaa !14
  %335 = load i32, ptr @W.4, align 16, !tbaa !14
  %336 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.3, i32 noundef %331, i32 noundef %332, i32 noundef %333, i32 noundef %334, i32 noundef %335)
  %337 = fcmp oge <2 x double> %324, splat (double 2.000000e+01)
  %338 = extractelement <2 x i1> %337, i64 0
  %339 = extractelement <2 x i1> %337, i64 1
  %340 = select i1 %339, i1 %338, i1 false
  %341 = icmp eq i32 %317, 160
  %342 = and i1 %341, %340
  %343 = icmp eq i32 %328, 160
  %344 = and i1 %342, %343
  %345 = select i1 %344, ptr @.str.5, ptr @.str.6
  %346 = tail call i32 @puts(ptr nonnull dereferenceable(1) %345)
  call void @llvm.lifetime.end.p0(ptr nonnull %6) #14
  call void @llvm.lifetime.end.p0(ptr nonnull %5) #14
  call void @llvm.lifetime.end.p0(ptr nonnull %4) #14
  call void @llvm.lifetime.end.p0(ptr nonnull %3) #14
  br label %347

347:                                              ; preds = %311, %105
  ret i32 0
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read)
declare i32 @strcmp(ptr noundef captures(none), ptr noundef captures(none)) local_unnamed_addr #1

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #2

; Function Attrs: nofree nosync nounwind sspstrong memory(readwrite, inaccessiblemem: none, target_mem: none) uwtable
define internal fastcc double @eval(i32 noundef range(i32 0, 2) %0, i32 noundef range(i32 0, 2) %1, ptr nofree noundef nonnull writeonly captures(none) %2) unnamed_addr #3 {
  %4 = icmp eq i32 %0, 0
  br label %7

5:                                                ; preds = %72
  store i32 %207, ptr %2, align 4, !tbaa !14
  %6 = fdiv double %200, 1.600000e+02
  ret double %6

7:                                                ; preds = %3, %72
  %8 = phi i64 [ 0, %3 ], [ %73, %72 ]
  %9 = phi double [ 0.000000e+00, %3 ], [ %200, %72 ]
  %10 = phi i32 [ 0, %3 ], [ %207, %72 ]
  %11 = add nuw nsw i64 %8, 88172645463325352
  store i64 %11, ptr @rs, align 8, !tbaa !12
  br i1 %4, label %37, label %12

12:                                               ; preds = %7
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(192) @adj, i8 0, i64 192, i1 false)
  br label %13

13:                                               ; preds = %13, %12
  %14 = phi i64 [ 1, %12 ], [ %34, %13 ]
  %15 = phi i64 [ %11, %12 ], [ %21, %13 ]
  %16 = shl i64 %15, 13
  %17 = xor i64 %16, %15
  %18 = lshr i64 %17, 7
  %19 = xor i64 %18, %17
  %20 = shl i64 %19, 17
  %21 = xor i64 %20, %19
  %22 = lshr i64 %21, 11
  %23 = uitofp nneg i64 %22 to double
  %24 = fmul nnan double %23, f0x3CA0000000000000
  %25 = trunc nuw nsw i64 %14 to i32
  %26 = uitofp nneg i32 %25 to double
  %27 = fmul double %24, %26
  %28 = fptosi double %27 to i32
  %29 = shl nuw nsw i64 1, %14
  %30 = sext i32 %28 to i64
  %31 = getelementptr inbounds [8 x i8], ptr @adj, i64 %30
  %32 = load i64, ptr %31, align 8, !tbaa !12
  %33 = or i64 %32, %29
  store i64 %33, ptr %31, align 8, !tbaa !12
  %34 = add nuw nsw i64 %14, 1
  %35 = icmp eq i64 %34, 24
  br i1 %35, label %36, label %13, !llvm.loop !25

36:                                               ; preds = %13
  store i64 %21, ptr @rs, align 8, !tbaa !12
  br label %38

37:                                               ; preds = %7
  tail call fastcc void @build_chain()
  br label %38

38:                                               ; preds = %37, %36
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(96) @indeg, i8 0, i64 96, i1 false)
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(96) @odeg, i8 0, i64 96, i1 false)
  br label %39

39:                                               ; preds = %46, %38
  %40 = phi i64 [ 0, %38 ], [ %47, %46 ]
  %41 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %40
  %42 = load i64, ptr %41, align 8, !tbaa !12
  %43 = tail call range(i64 0, 65) i64 @llvm.ctpop.i64(i64 %42)
  %44 = trunc nuw nsw i64 %43 to i32
  %45 = getelementptr inbounds nuw [4 x i8], ptr @odeg, i64 %40
  store i32 %44, ptr %45, align 4, !tbaa !14
  br label %51

46:                                               ; preds = %69
  %47 = add nuw nsw i64 %40, 1
  %48 = icmp eq i64 %47, 24
  br i1 %48, label %49, label %39, !llvm.loop !15

49:                                               ; preds = %46
  %50 = load i64, ptr @rs, align 8, !tbaa !12
  br label %75

51:                                               ; preds = %69, %39
  %52 = phi i64 [ 0, %39 ], [ %70, %69 ]
  %53 = shl nuw nsw i64 1, %52
  %54 = and i64 %53, %42
  %55 = icmp eq i64 %54, 0
  br i1 %55, label %60, label %56

56:                                               ; preds = %51
  %57 = getelementptr inbounds nuw [4 x i8], ptr @indeg, i64 %52
  %58 = load i32, ptr %57, align 8, !tbaa !14
  %59 = add nsw i32 %58, 1
  store i32 %59, ptr %57, align 8, !tbaa !14
  br label %60

60:                                               ; preds = %56, %51
  %61 = shl nuw nsw i64 2, %52
  %62 = and i64 %61, %42
  %63 = icmp eq i64 %62, 0
  br i1 %63, label %69, label %64

64:                                               ; preds = %60
  %65 = getelementptr inbounds nuw [4 x i8], ptr @indeg, i64 %52
  %66 = getelementptr inbounds nuw i8, ptr %65, i64 4
  %67 = load i32, ptr %66, align 4, !tbaa !14
  %68 = add nsw i32 %67, 1
  store i32 %68, ptr %66, align 4, !tbaa !14
  br label %69

69:                                               ; preds = %64, %60
  %70 = add nuw nsw i64 %52, 2
  %71 = icmp eq i64 %70, 24
  br i1 %71, label %46, label %51, !llvm.loop !17

72:                                               ; preds = %197
  %73 = add nuw nsw i64 %8, 1
  %74 = icmp eq i64 %73, 20
  br i1 %74, label %5, label %7, !llvm.loop !26

75:                                               ; preds = %49, %197
  %76 = phi double [ %9, %49 ], [ %200, %197 ]
  %77 = phi i32 [ %10, %49 ], [ %207, %197 ]
  %78 = phi i32 [ 0, %49 ], [ %208, %197 ]
  %79 = phi i64 [ %50, %49 ], [ %97, %197 ]
  %80 = shl i64 %79, 13
  %81 = xor i64 %80, %79
  %82 = lshr i64 %81, 7
  %83 = xor i64 %82, %81
  %84 = shl i64 %83, 17
  %85 = xor i64 %84, %83
  %86 = lshr i64 %85, 11
  %87 = uitofp nneg i64 %86 to double
  %88 = fmul nnan double %87, f0x3CA0000000000000
  %89 = fmul nnan double %88, 2.200000e+01
  %90 = fptosi double %89 to i32
  %91 = add nsw i32 %90, 1
  %92 = shl i64 %85, 13
  %93 = xor i64 %92, %85
  %94 = lshr i64 %93, 7
  %95 = xor i64 %94, %93
  %96 = shl i64 %95, 17
  %97 = xor i64 %96, %95
  store i64 %97, ptr @rs, align 8, !tbaa !12
  %98 = lshr i64 %97, 11
  %99 = uitofp nneg i64 %98 to double
  %100 = fmul nnan double %99, f0x3CA0000000000000
  %101 = sub i32 23, %90
  %102 = sitofp i32 %101 to double
  %103 = fmul double %100, %102
  %104 = fptosi double %103 to i32
  %105 = add nsw i32 %91, %104
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(4032) @memo, i8 -1, i64 4032, i1 false), !tbaa !20
  store i32 0, ptr @expcnt, align 4, !tbaa !14
  %106 = tail call fastcc range(i32 -128, 128) i32 @dfs(i32 noundef %90, i32 noundef %105, i32 noundef 6, i32 noundef range(i32 0, 2) %1)
  %107 = load i32, ptr @expcnt, align 4, !tbaa !14
  %108 = zext nneg i32 %90 to i64
  %109 = shl nuw i64 1, %108
  br label %110

110:                                              ; preds = %110, %75
  %111 = phi i64 [ %109, %75 ], [ %115, %110 ]
  %112 = phi i64 [ 0, %75 ], [ %118, %110 ]
  %113 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %111, i1 true)
  %114 = add i64 %111, -1
  %115 = and i64 %114, %111
  %116 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %113
  %117 = load i64, ptr %116, align 8, !tbaa !12
  %118 = or i64 %117, %112
  %119 = icmp eq i64 %115, 0
  br i1 %119, label %120, label %110, !llvm.loop !27

120:                                              ; preds = %110
  %121 = xor i64 %109, -1
  %122 = and i64 %118, %121
  %123 = or i64 %118, %109
  %124 = icmp eq i64 %122, 0
  br i1 %124, label %197, label %125

125:                                              ; preds = %120, %125
  %126 = phi i64 [ %130, %125 ], [ %122, %120 ]
  %127 = phi i64 [ %133, %125 ], [ 0, %120 ]
  %128 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %126, i1 true)
  %129 = add i64 %126, -1
  %130 = and i64 %129, %126
  %131 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %128
  %132 = load i64, ptr %131, align 8, !tbaa !12
  %133 = or i64 %132, %127
  %134 = icmp eq i64 %130, 0
  br i1 %134, label %135, label %125, !llvm.loop !27

135:                                              ; preds = %125
  %136 = xor i64 %123, -1
  %137 = and i64 %133, %136
  %138 = or i64 %133, %123
  %139 = icmp eq i64 %137, 0
  br i1 %139, label %197, label %140

140:                                              ; preds = %135, %140
  %141 = phi i64 [ %145, %140 ], [ %137, %135 ]
  %142 = phi i64 [ %148, %140 ], [ 0, %135 ]
  %143 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %141, i1 true)
  %144 = add i64 %141, -1
  %145 = and i64 %144, %141
  %146 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %143
  %147 = load i64, ptr %146, align 8, !tbaa !12
  %148 = or i64 %147, %142
  %149 = icmp eq i64 %145, 0
  br i1 %149, label %150, label %140, !llvm.loop !27

150:                                              ; preds = %140
  %151 = xor i64 %138, -1
  %152 = and i64 %148, %151
  %153 = or i64 %148, %138
  %154 = icmp eq i64 %152, 0
  br i1 %154, label %197, label %155

155:                                              ; preds = %150, %155
  %156 = phi i64 [ %160, %155 ], [ %152, %150 ]
  %157 = phi i64 [ %163, %155 ], [ 0, %150 ]
  %158 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %156, i1 true)
  %159 = add i64 %156, -1
  %160 = and i64 %159, %156
  %161 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %158
  %162 = load i64, ptr %161, align 8, !tbaa !12
  %163 = or i64 %162, %157
  %164 = icmp eq i64 %160, 0
  br i1 %164, label %165, label %155, !llvm.loop !27

165:                                              ; preds = %155
  %166 = xor i64 %153, -1
  %167 = and i64 %163, %166
  %168 = or i64 %163, %153
  %169 = icmp eq i64 %167, 0
  br i1 %169, label %197, label %170

170:                                              ; preds = %165, %170
  %171 = phi i64 [ %175, %170 ], [ %167, %165 ]
  %172 = phi i64 [ %178, %170 ], [ 0, %165 ]
  %173 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %171, i1 true)
  %174 = add i64 %171, -1
  %175 = and i64 %174, %171
  %176 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %173
  %177 = load i64, ptr %176, align 8, !tbaa !12
  %178 = or i64 %177, %172
  %179 = icmp eq i64 %175, 0
  br i1 %179, label %180, label %170, !llvm.loop !27

180:                                              ; preds = %170
  %181 = xor i64 %168, -1
  %182 = and i64 %178, %181
  %183 = or i64 %178, %168
  %184 = icmp eq i64 %182, 0
  br i1 %184, label %197, label %185

185:                                              ; preds = %180, %185
  %186 = phi i64 [ %190, %185 ], [ %182, %180 ]
  %187 = phi i64 [ %193, %185 ], [ 0, %180 ]
  %188 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %186, i1 true)
  %189 = add i64 %186, -1
  %190 = and i64 %189, %186
  %191 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %188
  %192 = load i64, ptr %191, align 8, !tbaa !12
  %193 = or i64 %192, %187
  %194 = icmp eq i64 %190, 0
  br i1 %194, label %195, label %185, !llvm.loop !27

195:                                              ; preds = %185
  %196 = or i64 %193, %183
  br label %197

197:                                              ; preds = %195, %180, %165, %150, %135, %120
  %198 = phi i64 [ %123, %120 ], [ %138, %135 ], [ %153, %150 ], [ %168, %165 ], [ %183, %180 ], [ %196, %195 ]
  %199 = sitofp i32 %107 to double
  %200 = fadd double %76, %199
  %201 = zext nneg i32 %105 to i64
  %202 = lshr i64 %198, %201
  %203 = trunc i64 %202 to i32
  %204 = and i32 %203, 1
  %205 = icmp eq i32 %106, %204
  %206 = zext i1 %205 to i32
  %207 = add nsw i32 %77, %206
  %208 = add nuw nsw i32 %78, 1
  %209 = icmp eq i32 %208, 8
  br i1 %209, label %72, label %75, !llvm.loop !28
}

; Function Attrs: nofree nounwind
declare noundef i32 @printf(ptr noundef readonly captures(none), ...) local_unnamed_addr #4

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #2

; Function Attrs: nofree norecurse nosync nounwind sspstrong memory(readwrite, argmem: none, inaccessiblemem: none, target_mem: none) uwtable
define internal fastcc void @build_chain() unnamed_addr #5 {
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(192) @adj, i8 0, i64 192, i1 false)
  %1 = load <2 x i64>, ptr @adj, align 16, !tbaa !12
  %2 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 16), align 16, !tbaa !12
  %3 = or <2 x i64> %1, <i64 2, i64 4>
  %4 = or <2 x i64> %2, <i64 8, i64 16>
  store <2 x i64> %3, ptr @adj, align 16, !tbaa !12
  store <2 x i64> %4, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 16), align 16, !tbaa !12
  %5 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 32), align 16, !tbaa !12
  %6 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 48), align 16, !tbaa !12
  %7 = or <2 x i64> %5, <i64 32, i64 64>
  %8 = or <2 x i64> %6, <i64 128, i64 256>
  store <2 x i64> %7, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 32), align 16, !tbaa !12
  store <2 x i64> %8, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 48), align 16, !tbaa !12
  %9 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 64), align 16, !tbaa !12
  %10 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 80), align 16, !tbaa !12
  %11 = or <2 x i64> %9, <i64 512, i64 1024>
  %12 = or <2 x i64> %10, <i64 2048, i64 4096>
  store <2 x i64> %11, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 64), align 16, !tbaa !12
  store <2 x i64> %12, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 80), align 16, !tbaa !12
  %13 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 96), align 16, !tbaa !12
  %14 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 112), align 16, !tbaa !12
  %15 = or <2 x i64> %13, <i64 8192, i64 16384>
  %16 = or <2 x i64> %14, <i64 32768, i64 65536>
  store <2 x i64> %15, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 96), align 16, !tbaa !12
  store <2 x i64> %16, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 112), align 16, !tbaa !12
  %17 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 128), align 16, !tbaa !12
  %18 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 144), align 16, !tbaa !12
  %19 = or <2 x i64> %17, <i64 131072, i64 262144>
  %20 = or <2 x i64> %18, <i64 524288, i64 1048576>
  store <2 x i64> %19, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 128), align 16, !tbaa !12
  store <2 x i64> %20, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 144), align 16, !tbaa !12
  %21 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 160), align 16, !tbaa !12
  %22 = or i64 %21, 2097152
  store i64 %22, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 160), align 16, !tbaa !12
  %23 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 168), align 8, !tbaa !12
  %24 = or i64 %23, 4194304
  store i64 %24, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 168), align 8, !tbaa !12
  %25 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 176), align 16, !tbaa !12
  %26 = or i64 %25, 8388608
  store i64 %26, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 176), align 16, !tbaa !12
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
  store i64 %38, ptr @rs, align 8, !tbaa !12
  %39 = lshr i64 %38, 11
  %40 = uitofp nneg i64 %39 to double
  %41 = fmul nnan double %40, f0x3CA0000000000000
  %42 = fcmp olt double %41, 5.000000e-01
  br i1 %42, label %43, label %48

43:                                               ; preds = %32
  %44 = shl nuw nsw i64 8, %29
  %45 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %29
  %46 = load i64, ptr %45, align 8, !tbaa !12
  %47 = or i64 %46, %44
  store i64 %47, ptr %45, align 8, !tbaa !12
  br label %48

48:                                               ; preds = %28, %32, %43
  %49 = phi i64 [ %30, %28 ], [ %38, %32 ], [ %38, %43 ]
  %50 = add nuw nsw i64 %29, 1
  %51 = icmp eq i64 %50, 24
  br i1 %51, label %53, label %28, !llvm.loop !29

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
  store i64 %63, ptr @rs, align 8, !tbaa !12
  %64 = lshr i64 %63, 11
  %65 = uitofp nneg i64 %64 to double
  %66 = fmul nnan double %65, f0x3CA0000000000000
  %67 = fcmp olt double %66, 5.000000e-01
  br i1 %67, label %68, label %73

68:                                               ; preds = %57
  %69 = shl nuw nsw i64 32, %54
  %70 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %54
  %71 = load i64, ptr %70, align 8, !tbaa !12
  %72 = or i64 %71, %69
  store i64 %72, ptr %70, align 8, !tbaa !12
  br label %73

73:                                               ; preds = %53, %57, %68
  %74 = phi i64 [ %55, %53 ], [ %63, %57 ], [ %63, %68 ]
  %75 = add nuw nsw i64 %54, 1
  %76 = icmp eq i64 %75, 24
  br i1 %76, label %52, label %53, !llvm.loop !30
}

; Function Attrs: nofree nounwind
declare noalias noundef ptr @fopen(ptr noundef readonly captures(none), ptr noundef readonly captures(none)) local_unnamed_addr #4

; Function Attrs: nofree nounwind
declare noundef i32 @fprintf(ptr noundef captures(none), ptr noundef readonly captures(none), ...) local_unnamed_addr #4

; Function Attrs: nofree nounwind
declare noundef i32 @fclose(ptr noundef captures(none)) local_unnamed_addr #4

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #6

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.ctpop.i64(i64) #7

; Function Attrs: nofree nosync nounwind sspstrong memory(readwrite, argmem: none, inaccessiblemem: none, target_mem: none) uwtable
define internal fastcc range(i32 -128, 128) i32 @dfs(i32 noundef %0, i32 noundef %1, i32 noundef range(i32 -1, 7) %2, i32 noundef range(i32 0, 2) %3) unnamed_addr #8 {
  %5 = alloca [24 x i32], align 16
  %6 = alloca [24 x i32], align 16
  %7 = mul nsw i32 %0, 24
  %8 = add nsw i32 %7, %1
  %9 = mul nsw i32 %8, 7
  %10 = add nsw i32 %9, %2
  %11 = sext i32 %10 to i64
  %12 = getelementptr inbounds i8, ptr @memo, i64 %11
  %13 = load i8, ptr %12, align 1, !tbaa !20
  %14 = icmp eq i8 %13, -1
  br i1 %14, label %17, label %15

15:                                               ; preds = %4
  %16 = sext i8 %13 to i32
  br label %205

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
  store i8 %24, ptr %12, align 1, !tbaa !20
  br label %205

25:                                               ; preds = %17
  %26 = sext i32 %0 to i64
  %27 = getelementptr inbounds [8 x i8], ptr @adj, i64 %26
  %28 = load i64, ptr %27, align 8, !tbaa !12
  %29 = zext nneg i32 %1 to i64
  %30 = shl nuw i64 1, %29
  %31 = and i64 %28, %30
  %32 = icmp eq i64 %31, 0
  br i1 %32, label %34, label %33

33:                                               ; preds = %25
  store i8 1, ptr %12, align 1, !tbaa !20
  br label %205

34:                                               ; preds = %25
  %35 = icmp slt i32 %2, 2
  br i1 %35, label %36, label %37

36:                                               ; preds = %34
  store i8 0, ptr %12, align 1, !tbaa !20
  br label %205

37:                                               ; preds = %34
  %38 = lshr i32 %2, 1
  %39 = sub nsw i32 %2, %38
  call void @llvm.lifetime.start.p0(ptr nonnull %5) #14
  call void @llvm.lifetime.start.p0(ptr nonnull %6) #14
  %40 = sext i32 %1 to i64
  %41 = getelementptr inbounds [4 x i8], ptr @indeg, i64 %40
  %42 = load i32, ptr %41, align 4, !tbaa !14
  %43 = sitofp i32 %42 to double
  %44 = fdiv nnan double %43, 2.400000e+01
  %45 = load i32, ptr @W.2, align 8, !tbaa !14
  %46 = sitofp i32 %45 to double
  %47 = fmul double %44, %46
  %48 = fdiv double %47, 1.000000e+03
  %49 = sitofp i32 %39 to double
  %50 = fdiv nnan double %49, 6.000000e+00
  %51 = load i32, ptr @W.0, align 16, !tbaa !14
  %52 = sitofp i32 %51 to double
  %53 = fmul double %50, %52
  %54 = fdiv double %53, 1.000000e+03
  %55 = fadd double %54, 0.000000e+00
  %56 = load i32, ptr @W.4, align 16, !tbaa !14
  %57 = sitofp i32 %56 to double
  %58 = getelementptr inbounds [4 x i8], ptr @odeg, i64 %26
  %59 = load i32, ptr %58, align 4, !tbaa !14
  %60 = sitofp i32 %59 to double
  %61 = fdiv nnan double %60, 2.400000e+01
  %62 = load i32, ptr @W.3, align 4, !tbaa !14
  %63 = sitofp i32 %62 to double
  %64 = fmul double %61, %63
  %65 = fdiv double %64, 1.000000e+03
  %66 = load i32, ptr @W.1, align 4, !tbaa !14
  %67 = sitofp i32 %66 to double
  %68 = uitofp nneg i32 %38 to double
  %69 = fdiv nnan double %68, 6.000000e+00
  %70 = fmul double %69, %52
  %71 = fdiv double %70, 1.000000e+03
  %72 = fadd double %71, 0.000000e+00
  %73 = insertelement <2 x double> poison, double %72, i64 0
  %74 = shufflevector <2 x double> %73, <2 x double> poison, <2 x i32> zeroinitializer
  %75 = insertelement <2 x double> poison, double %67, i64 0
  %76 = shufflevector <2 x double> %75, <2 x double> poison, <2 x i32> zeroinitializer
  %77 = insertelement <2 x double> poison, double %46, i64 0
  %78 = shufflevector <2 x double> %77, <2 x double> poison, <2 x i32> zeroinitializer
  %79 = insertelement <2 x double> poison, double %63, i64 0
  %80 = shufflevector <2 x double> %79, <2 x double> poison, <2 x i32> zeroinitializer
  %81 = insertelement <2 x double> poison, double %65, i64 0
  %82 = shufflevector <2 x double> %81, <2 x double> poison, <2 x i32> zeroinitializer
  %83 = insertelement <2 x double> poison, double %57, i64 0
  %84 = shufflevector <2 x double> %83, <2 x double> poison, <2 x i32> zeroinitializer
  %85 = insertelement <2 x double> poison, double %55, i64 0
  %86 = shufflevector <2 x double> %85, <2 x double> poison, <2 x i32> zeroinitializer
  %87 = insertelement <2 x double> poison, double %48, i64 0
  %88 = shufflevector <2 x double> %87, <2 x double> poison, <2 x i32> zeroinitializer
  %89 = insertelement <2 x i64> poison, i64 %28, i64 0
  %90 = shufflevector <2 x i64> %89, <2 x i64> poison, <2 x i32> zeroinitializer
  %91 = insertelement <2 x i32> poison, i32 %0, i64 0
  %92 = shufflevector <2 x i32> %91, <2 x i32> poison, <2 x i32> zeroinitializer
  %93 = insertelement <2 x i64> poison, i64 %30, i64 0
  %94 = shufflevector <2 x i64> %93, <2 x i64> poison, <2 x i32> zeroinitializer
  %95 = insertelement <2 x i32> poison, i32 %1, i64 0
  %96 = shufflevector <2 x i32> %95, <2 x i32> poison, <2 x i32> zeroinitializer
  br label %97

97:                                               ; preds = %97, %37
  %98 = phi i64 [ 0, %37 ], [ %153, %97 ]
  %99 = phi <2 x i64> [ <i64 0, i64 1>, %37 ], [ %154, %97 ]
  %100 = phi <2 x i32> [ <i32 0, i32 1>, %37 ], [ %155, %97 ]
  %101 = phi <2 x i32> [ <i32 0, i32 1>, %37 ], [ %156, %97 ]
  %102 = phi <2 x i32> [ <i32 0, i32 1>, %37 ], [ %157, %97 ]
  %103 = getelementptr inbounds nuw [4 x i8], ptr %5, i64 %98
  store <2 x i32> %100, ptr %103, align 8, !tbaa !14
  %104 = shl nuw nsw <2 x i64> splat (i64 1), %99
  %105 = and <2 x i64> %104, %90
  %106 = icmp eq <2 x i64> %105, zeroinitializer
  %107 = select <2 x i1> %106, <2 x double> zeroinitializer, <2 x double> splat (double 1.000000e+00)
  %108 = getelementptr inbounds nuw [4 x i8], ptr @indeg, i64 %98
  %109 = load <2 x i32>, ptr %108, align 8, !tbaa !14
  %110 = sitofp <2 x i32> %109 to <2 x double>
  %111 = fdiv nnan <2 x double> %110, splat (double 2.400000e+01)
  %112 = sub <2 x i32> %92, %101
  %113 = sitofp <2 x i32> %112 to <2 x double>
  %114 = tail call <2 x double> @llvm.fabs.v2f64(<2 x double> %113)
  %115 = fdiv nnan <2 x double> %114, splat (double 2.400000e+01)
  %116 = fmul nnan <2 x double> %107, %76
  %117 = fdiv <2 x double> %116, splat (double 1.000000e+03)
  %118 = fadd <2 x double> %74, %117
  %119 = fmul <2 x double> %111, %78
  %120 = fdiv <2 x double> %119, splat (double 1.000000e+03)
  %121 = fadd <2 x double> %118, %120
  %122 = fadd <2 x double> %121, %82
  %123 = fmul <2 x double> %115, %84
  %124 = fdiv <2 x double> %123, splat (double 1.000000e+03)
  %125 = fadd <2 x double> %122, %124
  %126 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %98
  %127 = load <2 x i64>, ptr %126, align 16, !tbaa !12
  %128 = and <2 x i64> %127, %94
  %129 = icmp eq <2 x i64> %128, zeroinitializer
  %130 = select <2 x i1> %129, <2 x double> zeroinitializer, <2 x double> splat (double 1.000000e+00)
  %131 = getelementptr inbounds nuw [4 x i8], ptr @odeg, i64 %98
  %132 = load <2 x i32>, ptr %131, align 8, !tbaa !14
  %133 = sitofp <2 x i32> %132 to <2 x double>
  %134 = fdiv nnan <2 x double> %133, splat (double 2.400000e+01)
  %135 = sub <2 x i32> %102, %96
  %136 = sitofp <2 x i32> %135 to <2 x double>
  %137 = tail call <2 x double> @llvm.fabs.v2f64(<2 x double> %136)
  %138 = fdiv nnan <2 x double> %137, splat (double 2.400000e+01)
  %139 = fmul nnan <2 x double> %130, %76
  %140 = fdiv <2 x double> %139, splat (double 1.000000e+03)
  %141 = fadd <2 x double> %86, %140
  %142 = fadd <2 x double> %141, %88
  %143 = fmul <2 x double> %134, %80
  %144 = fdiv <2 x double> %143, splat (double 1.000000e+03)
  %145 = fadd <2 x double> %142, %144
  %146 = fmul <2 x double> %138, %84
  %147 = fdiv <2 x double> %146, splat (double 1.000000e+03)
  %148 = fadd <2 x double> %147, %145
  %149 = fadd <2 x double> %125, %148
  %150 = fmul <2 x double> %149, splat (double 1.000000e+03)
  %151 = fptosi <2 x double> %150 to <2 x i32>
  %152 = getelementptr inbounds nuw [4 x i8], ptr %6, i64 %98
  store <2 x i32> %151, ptr %152, align 8, !tbaa !14
  %153 = add nuw i64 %98, 2
  %154 = add nuw nsw <2 x i64> %99, splat (i64 2)
  %155 = add <2 x i32> %100, splat (i32 2)
  %156 = add <2 x i32> %101, splat (i32 2)
  %157 = add <2 x i32> %102, splat (i32 2)
  %158 = icmp eq i64 %153, 24
  br i1 %158, label %159, label %97, !llvm.loop !31

159:                                              ; preds = %97
  %160 = icmp eq i32 %3, 0
  br i1 %160, label %185, label %161

161:                                              ; preds = %159, %179
  %162 = phi i64 [ %183, %179 ], [ 1, %159 ]
  %163 = getelementptr inbounds nuw [4 x i8], ptr %5, i64 %162
  %164 = load i32, ptr %163, align 4, !tbaa !14
  %165 = getelementptr inbounds nuw [4 x i8], ptr %6, i64 %162
  %166 = load i32, ptr %165, align 4, !tbaa !14
  br label %167

167:                                              ; preds = %161, %173
  %168 = phi i64 [ %162, %161 ], [ %169, %173 ]
  %169 = add nsw i64 %168, -1
  %170 = getelementptr inbounds nuw [4 x i8], ptr %6, i64 %169
  %171 = load i32, ptr %170, align 4, !tbaa !14
  %172 = icmp slt i32 %171, %166
  br i1 %172, label %173, label %179

173:                                              ; preds = %167
  %174 = getelementptr inbounds nuw [4 x i8], ptr %5, i64 %169
  %175 = load i32, ptr %174, align 4, !tbaa !14
  %176 = getelementptr inbounds nuw [4 x i8], ptr %5, i64 %168
  store i32 %175, ptr %176, align 4, !tbaa !14
  %177 = getelementptr inbounds nuw [4 x i8], ptr %6, i64 %168
  store i32 %171, ptr %177, align 4, !tbaa !14
  %178 = icmp sgt i64 %168, 1
  br i1 %178, label %167, label %179, !llvm.loop !34

179:                                              ; preds = %173, %167
  %180 = phi i64 [ 0, %173 ], [ %168, %167 ]
  %181 = getelementptr inbounds [4 x i8], ptr %5, i64 %180
  store i32 %164, ptr %181, align 4, !tbaa !14
  %182 = getelementptr inbounds [4 x i8], ptr %6, i64 %180
  store i32 %166, ptr %182, align 4, !tbaa !14
  %183 = add nuw nsw i64 %162, 1
  %184 = icmp eq i64 %183, 24
  br i1 %184, label %185, label %161, !llvm.loop !35

185:                                              ; preds = %179, %159
  br label %186

186:                                              ; preds = %185, %199
  %187 = phi i64 [ %200, %199 ], [ 0, %185 ]
  %188 = getelementptr inbounds nuw [4 x i8], ptr %5, i64 %187
  %189 = load i32, ptr %188, align 4, !tbaa !14
  %190 = icmp eq i32 %189, %0
  %191 = icmp eq i32 %189, %1
  %192 = or i1 %190, %191
  br i1 %192, label %199, label %193

193:                                              ; preds = %186
  %194 = tail call fastcc i32 @dfs(i32 noundef %0, i32 noundef %189, i32 noundef %38, i32 noundef %3)
  %195 = icmp eq i32 %194, 0
  br i1 %195, label %199, label %196

196:                                              ; preds = %193
  %197 = tail call fastcc i32 @dfs(i32 noundef %189, i32 noundef %1, i32 noundef %39, i32 noundef %3)
  %198 = icmp eq i32 %197, 0
  br i1 %198, label %199, label %202

199:                                              ; preds = %186, %196, %193
  %200 = add nuw nsw i64 %187, 1
  %201 = icmp eq i64 %200, 24
  br i1 %201, label %202, label %186, !llvm.loop !36

202:                                              ; preds = %199, %196
  %203 = phi i8 [ 1, %196 ], [ 0, %199 ]
  %204 = phi i32 [ 1, %196 ], [ 0, %199 ]
  store i8 %203, ptr %12, align 1, !tbaa !20
  call void @llvm.lifetime.end.p0(ptr nonnull %6) #14
  call void @llvm.lifetime.end.p0(ptr nonnull %5) #14
  br label %205

205:                                              ; preds = %202, %36, %33, %21, %15
  %206 = phi i32 [ %16, %15 ], [ %23, %21 ], [ 1, %33 ], [ 0, %36 ], [ %204, %202 ]
  ret i32 %206
}

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fabs.f64(double) #7

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(errnomem: write)
declare double @exp(double noundef) local_unnamed_addr #9

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.cttz.i64(i64, i1 immarg) #10

; Function Attrs: nofree nounwind
declare noundef i32 @puts(ptr noundef readonly captures(none)) local_unnamed_addr #11

; Function Attrs: nofree nounwind
declare noundef i64 @fwrite(ptr noundef readonly captures(none), i64 noundef, i64 noundef, ptr noundef captures(none)) local_unnamed_addr #11

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <2 x double> @llvm.fabs.v2f64(<2 x double>) #12

attributes #0 = { nofree nounwind sspstrong uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #3 = { nofree nosync nounwind sspstrong memory(readwrite, inaccessiblemem: none, target_mem: none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nofree nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nofree norecurse nosync nounwind sspstrong memory(readwrite, argmem: none, inaccessiblemem: none, target_mem: none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #6 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #7 = { mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #8 = { nofree nosync nounwind sspstrong memory(readwrite, argmem: none, inaccessiblemem: none, target_mem: none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #9 = { mustprogress nocallback nofree nosync nounwind willreturn memory(errnomem: write) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #10 = { mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #11 = { nofree nounwind }
attributes #12 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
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
!14 = !{!6, !6, i64 0}
!15 = distinct !{!15, !16}
!16 = !{!"llvm.loop.mustprogress"}
!17 = distinct !{!17, !16}
!18 = distinct !{!18, !16}
!19 = distinct !{!19, !16}
!20 = !{!7, !7, i64 0}
!21 = distinct !{!21, !16}
!22 = distinct !{!22, !16}
!23 = distinct !{!23, !16}
!24 = distinct !{!24, !16}
!25 = distinct !{!25, !16}
!26 = distinct !{!26, !16}
!27 = distinct !{!27, !16}
!28 = distinct !{!28, !16}
!29 = distinct !{!29, !16}
!30 = distinct !{!30, !16}
!31 = distinct !{!31, !16, !32, !33}
!32 = !{!"llvm.loop.isvectorized", i32 1}
!33 = !{!"llvm.loop.unroll.runtime.disable"}
!34 = distinct !{!34, !16}
!35 = distinct !{!35, !16}
!36 = distinct !{!36, !16}
