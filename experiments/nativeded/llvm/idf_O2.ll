; ModuleID = 'src/idf.c'
source_filename = "src/idf.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

%struct.Obs = type { i32, i32, i32 }

@.str = private unnamed_addr constant [7 x i8] c"--emit\00", align 1
@rs = internal unnamed_addr global i64 88172645463325252, align 8
@.str.2 = private unnamed_addr constant [96 x i8] c"IDF k=%d noise=%d%% eps=%d confirmed=%d/%d false_confirm=%d inconsistent=%d ambiguous_avg=%.1f\0A\00", align 1
@main.cache = internal unnamed_addr global [2048 x [64 x i64]] zeroinitializer, align 16
@main.ca = internal unnamed_addr global [2048 x i32] zeroinitializer, align 16
@main.cb = internal unnamed_addr global [2048 x i32] zeroinitializer, align 16
@main.lw = internal unnamed_addr global [2048 x double] zeroinitializer, align 16
@main.ww = internal unnamed_addr global [2048 x double] zeroinitializer, align 16
@.str.3 = private unnamed_addr constant [99 x i8] c"IDF-ACTIVE-BAYES k=2 noise=%d%% confirmed=%d/%d false_confirm=%d undetermined=%d queries_avg=%.0f\0A\00", align 1
@adj = internal unnamed_addr global [64 x i64] zeroinitializer, align 16
@obs = internal unnamed_addr global [128 x %struct.Obs] zeroinitializer, align 16
@.str.5 = private unnamed_addr constant [2 x i8] c"w\00", align 1
@.str.6 = private unnamed_addr constant [102 x i8] c";; \EC\9E\90\EB\8F\99 \EC\83\9D\EC\84\B1: idf.c --emit\0A(define sc-n %d)\0A(define sc-L %d)\0A(define sc-eps %d)\0A(define sc-k %d)\0A\00", align 1
@.str.7 = private unnamed_addr constant [23 x i8] c"(define sc-edges (list\00", align 1
@.str.8 = private unnamed_addr constant [14 x i8] c" (list %d %d)\00", align 1
@.str.9 = private unnamed_addr constant [24 x i8] c"))\0A(define sc-obs (list\00", align 1
@.str.10 = private unnamed_addr constant [17 x i8] c" (list %d %d %d)\00", align 1
@.str.11 = private unnamed_addr constant [22 x i8] c"))\0A(define sc-S (list\00", align 1
@.str.12 = private unnamed_addr constant [4 x i8] c" %d\00", align 1
@.str.13 = private unnamed_addr constant [4 x i8] c"))\0A\00", align 1
@str = private unnamed_addr constant [12 x i8] c"IDF-SUMMARY\00", align 1
@str.14 = private unnamed_addr constant [19 x i8] c"IDF-EMIT k=2 eps=0\00", align 1

; Function Attrs: nofree nounwind sspstrong uwtable
define dso_local noundef i32 @main(i32 noundef %0, ptr nofree noundef readonly captures(none) %1) local_unnamed_addr #0 {
  %3 = alloca i64, align 8
  %4 = alloca i64, align 8
  %5 = alloca i64, align 8
  %6 = alloca i64, align 8
  %7 = alloca [64 x i64], align 16
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(512) @adj, i8 0, i64 512, i1 false)
  br label %8

8:                                                ; preds = %8, %2
  %9 = phi i64 [ 0, %2 ], [ %19, %8 ]
  %10 = phi <2 x i64> [ <i64 0, i64 1>, %2 ], [ %20, %8 ]
  %11 = shl nuw nsw <2 x i64> splat (i64 2), %10
  %12 = shl nuw nsw <2 x i64> splat (i64 8), %10
  %13 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %9
  %14 = getelementptr inbounds nuw i8, ptr %13, i64 16
  %15 = load <2 x i64>, ptr %13, align 16, !tbaa !9
  %16 = load <2 x i64>, ptr %14, align 16, !tbaa !9
  %17 = or <2 x i64> %15, %11
  %18 = or <2 x i64> %16, %12
  store <2 x i64> %17, ptr %13, align 16, !tbaa !9
  store <2 x i64> %18, ptr %14, align 16, !tbaa !9
  %19 = add nuw i64 %9, 4
  %20 = add nuw <2 x i64> %10, splat (i64 4)
  %21 = icmp eq i64 %19, 44
  br i1 %21, label %22, label %8, !llvm.loop !11

22:                                               ; preds = %8
  %23 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 352), align 16, !tbaa !9
  %24 = or i64 %23, 35184372088832
  store i64 %24, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 352), align 16, !tbaa !9
  %25 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 360), align 8, !tbaa !9
  %26 = or i64 %25, 70368744177664
  store i64 %26, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 360), align 8, !tbaa !9
  %27 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 368), align 16, !tbaa !9
  %28 = or i64 %27, 140737488355328
  store i64 %28, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 368), align 16, !tbaa !9
  %29 = load i64, ptr @adj, align 16, !tbaa !9
  %30 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 40), align 8, !tbaa !9
  %31 = or i64 %30, 256
  store i64 %31, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 40), align 8, !tbaa !9
  %32 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 80), align 16, !tbaa !9
  %33 = or i64 %32, 8192
  store i64 %33, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 80), align 16, !tbaa !9
  %34 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 200), align 8, !tbaa !9
  %35 = or i64 %34, 268435456
  store i64 %35, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 200), align 8, !tbaa !9
  %36 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 240), align 16, !tbaa !9
  %37 = or i64 %36, 8589934592
  store i64 %37, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 240), align 16, !tbaa !9
  %38 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 280), align 8, !tbaa !9
  %39 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 320), align 16, !tbaa !9
  %40 = or i64 %39, 8796093022208
  store i64 %40, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 320), align 16, !tbaa !9
  %41 = or i64 %29, 40
  store i64 %41, ptr @adj, align 16, !tbaa !9
  %42 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 56), align 8, !tbaa !9
  %43 = or i64 %42, 4096
  store i64 %43, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 56), align 8, !tbaa !9
  %44 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 112), align 16, !tbaa !9
  %45 = or <2 x i64> %44, <i64 524288, i64 262144>
  store <2 x i64> %45, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 112), align 16, !tbaa !9
  %46 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 160), align 16, !tbaa !9
  %47 = or <2 x i64> %46, <i64 8388608, i64 67108864>
  store <2 x i64> %47, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 160), align 16, !tbaa !9
  %48 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 224), align 16, !tbaa !9
  %49 = or i64 %48, 8589934592
  store i64 %49, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 224), align 16, !tbaa !9
  %50 = or i64 %38, 1374389534720
  store i64 %50, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 280), align 8, !tbaa !9
  %51 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 336), align 16, !tbaa !9
  %52 = or i64 %51, 140737488355328
  store i64 %52, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 336), align 16, !tbaa !9
  %53 = icmp sgt i32 %0, 2
  br i1 %53, label %55, label %54

54:                                               ; preds = %55, %22
  br label %186

55:                                               ; preds = %22
  %56 = getelementptr inbounds nuw i8, ptr %1, i64 8
  %57 = load ptr, ptr %56, align 8, !tbaa !15
  %58 = tail call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %57, ptr noundef nonnull dereferenceable(7) @.str) #13
  %59 = icmp eq i32 %58, 0
  br i1 %59, label %60, label %54

60:                                               ; preds = %55
  store i64 88172645463325252, ptr @rs, align 8, !tbaa !9
  tail call fastcc void @make_obs(i64 noundef 4295032832, i32 noundef 0)
  call void @llvm.lifetime.start.p0(ptr nonnull %3) #14
  call void @llvm.lifetime.start.p0(ptr nonnull %4) #14
  %61 = call fastcc i32 @classify(i32 noundef 2, i32 noundef 0, ptr noundef %3, ptr noundef %4)
  %62 = getelementptr inbounds nuw i8, ptr %1, i64 16
  %63 = load ptr, ptr %62, align 8, !tbaa !15
  %64 = load i64, ptr %3, align 8, !tbaa !9
  %65 = tail call noalias ptr @fopen(ptr noundef readonly %63, ptr noundef nonnull @.str.5)
  %66 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %65, ptr noundef nonnull @.str.6, i32 noundef 48, i32 noundef 48, i32 noundef 0, i32 noundef 2) #14
  %67 = tail call i64 @fwrite(ptr nonnull @.str.7, i64 22, i64 1, ptr %65)
  br label %68

68:                                               ; preds = %74, %60
  %69 = phi i64 [ 0, %60 ], [ %75, %74 ]
  %70 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %69
  %71 = trunc nuw nsw i64 %69 to i32
  br label %77

72:                                               ; preds = %74
  %73 = tail call i64 @fwrite(ptr nonnull @.str.9, i64 23, i64 1, ptr %65)
  br label %91

74:                                               ; preds = %86
  %75 = add nuw nsw i64 %69, 1
  %76 = icmp eq i64 %75, 48
  br i1 %76, label %72, label %68, !llvm.loop !18

77:                                               ; preds = %86, %68
  %78 = phi i64 [ 0, %68 ], [ %87, %86 ]
  %79 = load i64, ptr %70, align 8, !tbaa !9
  %80 = shl nuw nsw i64 1, %78
  %81 = and i64 %79, %80
  %82 = icmp eq i64 %81, 0
  br i1 %82, label %86, label %83

83:                                               ; preds = %77
  %84 = trunc nuw nsw i64 %78 to i32
  %85 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %65, ptr noundef nonnull @.str.8, i32 noundef %71, i32 noundef %84) #14
  br label %86

86:                                               ; preds = %83, %77
  %87 = add nuw nsw i64 %78, 1
  %88 = icmp eq i64 %87, 48
  br i1 %88, label %74, label %77, !llvm.loop !19

89:                                               ; preds = %91
  %90 = tail call i64 @fwrite(ptr nonnull @.str.11, i64 21, i64 1, ptr %65)
  br label %102

91:                                               ; preds = %91, %72
  %92 = phi i64 [ 0, %72 ], [ %100, %91 ]
  %93 = getelementptr inbounds nuw [12 x i8], ptr @obs, i64 %92
  %94 = load i32, ptr %93, align 4, !tbaa !20
  %95 = getelementptr inbounds nuw i8, ptr %93, i64 4
  %96 = load i32, ptr %95, align 4, !tbaa !22
  %97 = getelementptr inbounds nuw i8, ptr %93, i64 8
  %98 = load i32, ptr %97, align 4, !tbaa !23
  %99 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %65, ptr noundef nonnull @.str.10, i32 noundef %94, i32 noundef %96, i32 noundef %98) #14
  %100 = add nuw nsw i64 %92, 1
  %101 = icmp eq i64 %100, 100
  br i1 %101, label %89, label %91, !llvm.loop !24

102:                                              ; preds = %110, %89
  %103 = phi i64 [ 0, %89 ], [ %111, %110 ]
  %104 = shl nuw nsw i64 1, %103
  %105 = and i64 %104, %64
  %106 = icmp eq i64 %105, 0
  br i1 %106, label %110, label %107

107:                                              ; preds = %102
  %108 = trunc nuw nsw i64 %103 to i32
  %109 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %65, ptr noundef nonnull @.str.12, i32 noundef %108) #14
  br label %110

110:                                              ; preds = %107, %102
  %111 = add nuw nsw i64 %103, 1
  %112 = icmp eq i64 %111, 48
  br i1 %112, label %113, label %102, !llvm.loop !25

113:                                              ; preds = %110
  %114 = tail call i64 @fwrite(ptr nonnull @.str.13, i64 3, i64 1, ptr %65)
  %115 = tail call i32 @fclose(ptr noundef %65)
  %116 = tail call i32 @puts(ptr nonnull dereferenceable(1) @str.14)
  call void @llvm.lifetime.end.p0(ptr nonnull %4) #14
  call void @llvm.lifetime.end.p0(ptr nonnull %3) #14
  br label %712

117:                                              ; preds = %192, %175
  %118 = phi i32 [ %184, %175 ], [ 0, %192 ]
  %119 = icmp eq i32 %118, 0
  %120 = icmp eq i32 %118, 5
  %121 = select i1 %120, i32 6, i32 12
  %122 = select i1 %119, i32 0, i32 %121
  br label %123

123:                                              ; preds = %168, %117
  %124 = phi i64 [ 0, %117 ], [ %173, %168 ]
  %125 = phi i32 [ 0, %117 ], [ %172, %168 ]
  %126 = phi i32 [ 0, %117 ], [ %171, %168 ]
  %127 = phi i32 [ 0, %117 ], [ %170, %168 ]
  %128 = phi i64 [ 0, %117 ], [ %169, %168 ]
  %129 = mul nuw nsw i64 %124, 1000
  %130 = add nuw nsw i64 %129, 88172645463325252
  br label %131

131:                                              ; preds = %131, %123
  %132 = phi i64 [ 0, %123 ], [ %153, %131 ]
  %133 = phi i32 [ 0, %123 ], [ %151, %131 ]
  %134 = phi i64 [ %130, %123 ], [ %140, %131 ]
  %135 = shl i64 %134, 13
  %136 = xor i64 %135, %134
  %137 = lshr i64 %136, 7
  %138 = xor i64 %137, %136
  %139 = shl i64 %138, 17
  %140 = xor i64 %139, %138
  %141 = lshr i64 %140, 11
  %142 = uitofp nneg i64 %141 to double
  %143 = fmul nnan double %142, f0x3CA0000000000000
  %144 = fmul nnan double %143, 4.800000e+01
  %145 = fptosi double %144 to i32
  %146 = zext nneg i32 %145 to i64
  %147 = shl nuw i64 1, %146
  %148 = and i64 %147, %132
  %149 = icmp eq i64 %148, 0
  %150 = zext i1 %149 to i32
  %151 = add nuw nsw i32 %133, %150
  %152 = select i1 %149, i64 %147, i64 0
  %153 = or i64 %152, %132
  %154 = icmp samesign ult i32 %151, 3
  br i1 %154, label %131, label %155, !llvm.loop !26

155:                                              ; preds = %131
  store i64 %140, ptr @rs, align 8, !tbaa !9
  tail call fastcc void @make_obs(i64 noundef %153, i32 noundef %118)
  call void @llvm.lifetime.start.p0(ptr nonnull %5) #14
  call void @llvm.lifetime.start.p0(ptr nonnull %6) #14
  %156 = call fastcc i32 @classify(i32 noundef 3, i32 noundef %122, ptr noundef %5, ptr noundef %6)
  switch i32 %156, label %165 [
    i32 1, label %159
    i32 0, label %157
  ]

157:                                              ; preds = %155
  %158 = add nsw i32 %127, 1
  br label %168

159:                                              ; preds = %155
  %160 = add nsw i32 %125, 1
  %161 = load i64, ptr %5, align 8, !tbaa !9
  %162 = icmp ne i64 %161, %153
  %163 = zext i1 %162 to i32
  %164 = add nsw i32 %126, %163
  br label %168

165:                                              ; preds = %155
  %166 = load i64, ptr %6, align 8, !tbaa !9
  %167 = add nsw i64 %166, %128
  br label %168

168:                                              ; preds = %165, %159, %157
  %169 = phi i64 [ %167, %165 ], [ %128, %159 ], [ %128, %157 ]
  %170 = phi i32 [ %127, %165 ], [ %127, %159 ], [ %158, %157 ]
  %171 = phi i32 [ %126, %165 ], [ %164, %159 ], [ %126, %157 ]
  %172 = phi i32 [ %125, %165 ], [ %160, %159 ], [ %125, %157 ]
  call void @llvm.lifetime.end.p0(ptr nonnull %6) #14
  call void @llvm.lifetime.end.p0(ptr nonnull %5) #14
  %173 = add nuw nsw i64 %124, 1
  %174 = icmp eq i64 %173, 5
  br i1 %174, label %175, label %123, !llvm.loop !27

175:                                              ; preds = %168
  %176 = sitofp i64 %169 to double
  %177 = add i32 %170, %172
  %178 = sub i32 5, %177
  %179 = icmp sgt i32 %178, 0
  %180 = uitofp nneg i32 %178 to double
  %181 = select i1 %179, double %180, double 1.000000e+00
  %182 = fdiv double %176, %181
  %183 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.2, i32 noundef 3, i32 noundef %118, i32 noundef %122, i32 noundef %172, i32 noundef 5, i32 noundef %171, i32 noundef %170, double noundef %182)
  %184 = add nuw nsw i32 %118, 5
  %185 = icmp samesign ult i32 %118, 6
  br i1 %185, label %117, label %257, !llvm.loop !28

186:                                              ; preds = %54, %192
  %187 = phi i32 [ %201, %192 ], [ 0, %54 ]
  %188 = icmp eq i32 %187, 0
  %189 = icmp eq i32 %187, 5
  %190 = select i1 %189, i32 6, i32 12
  %191 = select i1 %188, i32 0, i32 %190
  br label %203

192:                                              ; preds = %248
  %193 = sitofp i64 %249 to double
  %194 = add i32 %250, %252
  %195 = sub i32 5, %194
  %196 = icmp sgt i32 %195, 0
  %197 = uitofp nneg i32 %195 to double
  %198 = select i1 %196, double %197, double 1.000000e+00
  %199 = fdiv double %193, %198
  %200 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.2, i32 noundef 2, i32 noundef %187, i32 noundef %191, i32 noundef %252, i32 noundef 5, i32 noundef %251, i32 noundef %250, double noundef %199)
  %201 = add nuw nsw i32 %187, 5
  %202 = icmp samesign ult i32 %187, 6
  br i1 %202, label %186, label %117, !llvm.loop !28

203:                                              ; preds = %186, %248
  %204 = phi i64 [ 0, %186 ], [ %253, %248 ]
  %205 = phi i32 [ 0, %186 ], [ %252, %248 ]
  %206 = phi i32 [ 0, %186 ], [ %251, %248 ]
  %207 = phi i32 [ 0, %186 ], [ %250, %248 ]
  %208 = phi i64 [ 0, %186 ], [ %249, %248 ]
  %209 = mul nuw nsw i64 %204, 1000
  %210 = add nuw nsw i64 %209, 88172645463325252
  br label %211

211:                                              ; preds = %203, %211
  %212 = phi i64 [ 0, %203 ], [ %233, %211 ]
  %213 = phi i32 [ 0, %203 ], [ %231, %211 ]
  %214 = phi i64 [ %210, %203 ], [ %220, %211 ]
  %215 = shl i64 %214, 13
  %216 = xor i64 %215, %214
  %217 = lshr i64 %216, 7
  %218 = xor i64 %217, %216
  %219 = shl i64 %218, 17
  %220 = xor i64 %219, %218
  %221 = lshr i64 %220, 11
  %222 = uitofp nneg i64 %221 to double
  %223 = fmul nnan double %222, f0x3CA0000000000000
  %224 = fmul nnan double %223, 4.800000e+01
  %225 = fptosi double %224 to i32
  %226 = zext nneg i32 %225 to i64
  %227 = shl nuw i64 1, %226
  %228 = and i64 %227, %212
  %229 = icmp eq i64 %228, 0
  %230 = zext i1 %229 to i32
  %231 = add nuw nsw i32 %213, %230
  %232 = select i1 %229, i64 %227, i64 0
  %233 = or i64 %232, %212
  %234 = icmp samesign ult i32 %231, 2
  br i1 %234, label %211, label %235, !llvm.loop !26

235:                                              ; preds = %211
  store i64 %220, ptr @rs, align 8, !tbaa !9
  tail call fastcc void @make_obs(i64 noundef %233, i32 noundef %187)
  call void @llvm.lifetime.start.p0(ptr nonnull %5) #14
  call void @llvm.lifetime.start.p0(ptr nonnull %6) #14
  %236 = call fastcc i32 @classify(i32 noundef 2, i32 noundef %191, ptr noundef %5, ptr noundef %6)
  switch i32 %236, label %245 [
    i32 1, label %237
    i32 0, label %243
  ]

237:                                              ; preds = %235
  %238 = add nsw i32 %205, 1
  %239 = load i64, ptr %5, align 8, !tbaa !9
  %240 = icmp ne i64 %239, %233
  %241 = zext i1 %240 to i32
  %242 = add nsw i32 %206, %241
  br label %248

243:                                              ; preds = %235
  %244 = add nsw i32 %207, 1
  br label %248

245:                                              ; preds = %235
  %246 = load i64, ptr %6, align 8, !tbaa !9
  %247 = add nsw i64 %246, %208
  br label %248

248:                                              ; preds = %237, %243, %245
  %249 = phi i64 [ %247, %245 ], [ %208, %237 ], [ %208, %243 ]
  %250 = phi i32 [ %207, %245 ], [ %207, %237 ], [ %244, %243 ]
  %251 = phi i32 [ %206, %245 ], [ %242, %237 ], [ %206, %243 ]
  %252 = phi i32 [ %205, %245 ], [ %238, %237 ], [ %205, %243 ]
  call void @llvm.lifetime.end.p0(ptr nonnull %6) #14
  call void @llvm.lifetime.end.p0(ptr nonnull %5) #14
  %253 = add nuw nsw i64 %204, 1
  %254 = icmp eq i64 %253, 5
  br i1 %254, label %192, label %203, !llvm.loop !27

255:                                              ; preds = %262
  %256 = tail call i32 @puts(ptr nonnull dereferenceable(1) @str)
  br label %712

257:                                              ; preds = %175, %262
  %258 = phi i1 [ false, %262 ], [ true, %175 ]
  %259 = phi i32 [ 5, %262 ], [ 0, %175 ]
  %260 = select i1 %258, double 1.000000e-09, double 5.000000e-02
  %261 = select i1 %258, double 1.000000e+00, double f0x3FEE666666666666
  br label %266

262:                                              ; preds = %705
  store i64 %623, ptr @rs, align 8
  %263 = uitofp nneg i32 %709 to double
  %264 = fdiv double %263, 5.000000e+00
  %265 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.3, i32 noundef %259, i32 noundef %708, i32 noundef 5, i32 noundef %706, i32 noundef %707, double noundef %264)
  br i1 %258, label %257, label %255, !llvm.loop !29

266:                                              ; preds = %257, %705
  %267 = phi i64 [ 0, %257 ], [ %710, %705 ]
  %268 = phi i32 [ 0, %257 ], [ %708, %705 ]
  %269 = phi i32 [ 0, %257 ], [ %709, %705 ]
  %270 = phi i32 [ 0, %257 ], [ %707, %705 ]
  %271 = phi i32 [ 0, %257 ], [ %706, %705 ]
  br label %317

272:                                              ; preds = %364
  %273 = trunc nsw i64 %368 to i32
  br label %274

274:                                              ; preds = %272, %317
  %275 = phi i32 [ %320, %317 ], [ %273, %272 ]
  %276 = add nuw nsw i64 %319, 1
  %277 = icmp eq i64 %321, 48
  br i1 %277, label %278, label %317, !llvm.loop !30

278:                                              ; preds = %274
  call void @llvm.lifetime.start.p0(ptr nonnull %7) #14
  br label %279

279:                                              ; preds = %306, %278
  %280 = phi i64 [ 0, %278 ], [ %308, %306 ]
  %281 = shl nuw nsw i64 1, %280
  br label %282

282:                                              ; preds = %301, %279
  %283 = phi i64 [ %281, %279 ], [ %303, %301 ]
  %284 = phi i64 [ %281, %279 ], [ %304, %301 ]
  br label %285

285:                                              ; preds = %298, %282
  %286 = phi i64 [ %283, %282 ], [ %290, %298 ]
  %287 = phi i64 [ 0, %282 ], [ %299, %298 ]
  %288 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %286, i1 true)
  %289 = add i64 %286, -1
  %290 = and i64 %289, %286
  %291 = shl nuw i64 1, %288
  %292 = and i64 %291, 4295032832
  %293 = icmp eq i64 %292, 0
  br i1 %293, label %294, label %298, !llvm.loop !31

294:                                              ; preds = %285
  %295 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %288
  %296 = load i64, ptr %295, align 8, !tbaa !9
  %297 = or i64 %296, %287
  br label %298

298:                                              ; preds = %294, %285
  %299 = phi i64 [ %297, %294 ], [ %287, %285 ]
  %300 = icmp eq i64 %290, 0
  br i1 %300, label %301, label %285

301:                                              ; preds = %298
  %302 = xor i64 %284, -1
  %303 = and i64 %299, %302
  %304 = or i64 %299, %284
  %305 = icmp eq i64 %303, 0
  br i1 %305, label %306, label %282, !llvm.loop !32

306:                                              ; preds = %301
  %307 = getelementptr inbounds nuw [8 x i8], ptr %7, i64 %280
  store i64 %304, ptr %307, align 8, !tbaa !9
  %308 = add nuw nsw i64 %280, 1
  %309 = icmp eq i64 %308, 48
  br i1 %309, label %310, label %279, !llvm.loop !33

310:                                              ; preds = %306
  %311 = mul nuw nsw i64 %267, 1000
  %312 = add nuw nsw i64 %311, 88172645463325252
  %313 = icmp sgt i32 %275, 0
  br i1 %313, label %314, label %371

314:                                              ; preds = %310
  %315 = zext nneg i32 %275 to i64
  %316 = shl nuw nsw i64 %315, 3
  tail call void @llvm.memset.p0.i64(ptr nonnull align 16 @main.lw, i8 0, i64 %316, i1 false), !tbaa !34
  br label %371

317:                                              ; preds = %266, %274
  %318 = phi i64 [ 0, %266 ], [ %321, %274 ]
  %319 = phi i64 [ 1, %266 ], [ %276, %274 ]
  %320 = phi i32 [ 0, %266 ], [ %275, %274 ]
  %321 = add nuw nsw i64 %318, 1
  %322 = icmp samesign ult i64 %318, 47
  br i1 %322, label %323, label %274

323:                                              ; preds = %317
  %324 = shl nuw nsw i64 1, %318
  %325 = sext i32 %320 to i64
  %326 = trunc nuw nsw i64 %318 to i32
  br label %327

327:                                              ; preds = %323, %364
  %328 = phi i64 [ %325, %323 ], [ %368, %364 ]
  %329 = phi i64 [ %319, %323 ], [ %369, %364 ]
  %330 = getelementptr inbounds [512 x i8], ptr @main.cache, i64 %328
  store i64 0, ptr %330, align 16, !tbaa !9
  %331 = shl nuw nsw i64 1, %329
  %332 = or i64 %331, %324
  br label %333

333:                                              ; preds = %360, %327
  %334 = phi i64 [ 0, %327 ], [ %362, %360 ]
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
  %346 = and i64 %345, %332
  %347 = icmp eq i64 %346, 0
  br i1 %347, label %348, label %352, !llvm.loop !31

348:                                              ; preds = %339
  %349 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %342
  %350 = load i64, ptr %349, align 8, !tbaa !9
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
  br i1 %359, label %360, label %336, !llvm.loop !32

360:                                              ; preds = %355
  %361 = getelementptr inbounds nuw [8 x i8], ptr %330, i64 %334
  store i64 %358, ptr %361, align 8, !tbaa !9
  %362 = add nuw nsw i64 %334, 1
  %363 = icmp eq i64 %362, 48
  br i1 %363, label %364, label %333, !llvm.loop !33

364:                                              ; preds = %360
  %365 = getelementptr inbounds [4 x i8], ptr @main.ca, i64 %328
  store i32 %326, ptr %365, align 4, !tbaa !36
  %366 = getelementptr inbounds [4 x i8], ptr @main.cb, i64 %328
  %367 = trunc nuw nsw i64 %329 to i32
  store i32 %367, ptr %366, align 4, !tbaa !36
  %368 = add nsw i64 %328, 1
  %369 = add nuw nsw i64 %329, 1
  %370 = icmp eq i64 %369, 48
  br i1 %370, label %272, label %327, !llvm.loop !37

371:                                              ; preds = %314, %310
  %372 = icmp sgt i32 %275, 1
  %373 = zext i32 %275 to i64
  %374 = zext nneg i32 %275 to i64
  %375 = zext nneg i32 %275 to i64
  %376 = zext nneg i32 %275 to i64
  %377 = zext nneg i32 %275 to i64
  %378 = add nsw i64 %373, -1
  %379 = and i64 %378, 1
  %380 = icmp eq i32 %275, 2
  %381 = and i64 %378, -2
  %382 = icmp eq i64 %379, 0
  %383 = trunc i64 %378 to i1
  %384 = icmp ult i32 %275, 2
  %385 = and i64 %373, 4294967294
  %386 = icmp eq i64 %385, %373
  %387 = and i64 %373, 1
  %388 = icmp eq i64 %378, 0
  %389 = and i64 %373, 2147483646
  %390 = icmp eq i64 %387, 0
  %391 = trunc i32 %275 to i1
  br label %392

392:                                              ; preds = %371, %615
  %393 = phi i32 [ 0, %371 ], [ %619, %615 ]
  %394 = phi i64 [ %312, %371 ], [ %584, %615 ]
  %395 = load double, ptr @main.lw, align 16, !tbaa !34
  br i1 %372, label %396, label %397

396:                                              ; preds = %392
  br i1 %380, label %400, label %409

397:                                              ; preds = %392
  br i1 %313, label %407, label %398

398:                                              ; preds = %450, %436, %397
  br label %461

399:                                              ; preds = %409
  br i1 %382, label %407, label %400

400:                                              ; preds = %399, %396
  %401 = phi i64 [ 1, %396 ], [ %422, %399 ]
  %402 = phi double [ %395, %396 ], [ %421, %399 ]
  tail call void @llvm.assume(i1 %383)
  %403 = getelementptr inbounds nuw [8 x i8], ptr @main.lw, i64 %401
  %404 = load double, ptr %403, align 8, !tbaa !34
  %405 = fcmp ogt double %404, %402
  %406 = select i1 %405, double %404, double %402
  br label %407

407:                                              ; preds = %400, %399, %397
  %408 = phi double [ %395, %397 ], [ %421, %399 ], [ %406, %400 ]
  br label %439

409:                                              ; preds = %396, %409
  %410 = phi i64 [ %422, %409 ], [ 1, %396 ]
  %411 = phi double [ %421, %409 ], [ %395, %396 ]
  %412 = phi i64 [ %423, %409 ], [ 0, %396 ]
  %413 = getelementptr inbounds nuw [8 x i8], ptr @main.lw, i64 %410
  %414 = load double, ptr %413, align 8, !tbaa !34
  %415 = fcmp ogt double %414, %411
  %416 = select i1 %415, double %414, double %411
  %417 = getelementptr inbounds nuw [8 x i8], ptr @main.lw, i64 %410
  %418 = getelementptr inbounds nuw i8, ptr %417, i64 8
  %419 = load double, ptr %418, align 8, !tbaa !34
  %420 = fcmp ogt double %419, %416
  %421 = select i1 %420, double %419, double %416
  %422 = add nuw nsw i64 %410, 2
  %423 = add nuw i64 %412, 2
  %424 = icmp eq i64 %423, %381
  br i1 %424, label %399, label %409, !llvm.loop !38

425:                                              ; preds = %439
  br i1 %384, label %437, label %426

426:                                              ; preds = %425
  %427 = insertelement <2 x double> poison, double %447, i64 0
  %428 = shufflevector <2 x double> %427, <2 x double> poison, <2 x i32> zeroinitializer
  br label %429

429:                                              ; preds = %429, %426
  %430 = phi i64 [ 0, %426 ], [ %434, %429 ]
  %431 = getelementptr inbounds nuw [8 x i8], ptr @main.ww, i64 %430
  %432 = load <2 x double>, ptr %431, align 16, !tbaa !34
  %433 = fdiv <2 x double> %432, %428
  store <2 x double> %433, ptr %431, align 16, !tbaa !34
  %434 = add nuw i64 %430, 2
  %435 = icmp eq i64 %434, %385
  br i1 %435, label %436, label %429, !llvm.loop !39

436:                                              ; preds = %429
  br i1 %386, label %398, label %437

437:                                              ; preds = %425, %436
  %438 = phi i64 [ 0, %425 ], [ %385, %436 ]
  br label %450

439:                                              ; preds = %407, %439
  %440 = phi i64 [ 0, %407 ], [ %448, %439 ]
  %441 = phi double [ 0.000000e+00, %407 ], [ %447, %439 ]
  %442 = getelementptr inbounds nuw [8 x i8], ptr @main.lw, i64 %440
  %443 = load double, ptr %442, align 8, !tbaa !34
  %444 = fsub double %443, %408
  %445 = tail call double @exp(double noundef %444) #14
  %446 = getelementptr inbounds nuw [8 x i8], ptr @main.ww, i64 %440
  store double %445, ptr %446, align 8, !tbaa !34
  %447 = fadd double %441, %445
  %448 = add nuw nsw i64 %440, 1
  %449 = icmp eq i64 %448, %374
  br i1 %449, label %425, label %439, !llvm.loop !40

450:                                              ; preds = %437, %450
  %451 = phi i64 [ %455, %450 ], [ %438, %437 ]
  %452 = getelementptr inbounds nuw [8 x i8], ptr @main.ww, i64 %451
  %453 = load double, ptr %452, align 8, !tbaa !34
  %454 = fdiv double %453, %447
  store double %454, ptr %452, align 8, !tbaa !34
  %455 = add nuw nsw i64 %451, 1
  %456 = icmp eq i64 %455, %375
  br i1 %456, label %398, label %450, !llvm.loop !41

457:                                              ; preds = %549
  %458 = icmp slt i32 %554, 0
  %459 = fcmp ole double %555, 0.000000e+00
  %460 = select i1 %458, i1 true, i1 %459
  br i1 %460, label %622, label %558

461:                                              ; preds = %398, %549
  %462 = phi i32 [ %556, %549 ], [ 0, %398 ]
  %463 = phi double [ %555, %549 ], [ -1.000000e+00, %398 ]
  %464 = phi i32 [ %554, %549 ], [ -1, %398 ]
  %465 = phi i64 [ %483, %549 ], [ %394, %398 ]
  %466 = shl i64 %465, 13
  %467 = xor i64 %466, %465
  %468 = lshr i64 %467, 7
  %469 = xor i64 %468, %467
  %470 = shl i64 %469, 17
  %471 = xor i64 %470, %469
  %472 = lshr i64 %471, 11
  %473 = uitofp nneg i64 %472 to double
  %474 = fmul nnan double %473, f0x3CA0000000000000
  %475 = fmul nnan double %474, 4.700000e+01
  %476 = fptosi double %475 to i32
  %477 = add nsw i32 %476, 1
  %478 = shl i64 %471, 13
  %479 = xor i64 %478, %471
  %480 = lshr i64 %479, 7
  %481 = xor i64 %480, %479
  %482 = shl i64 %481, 17
  %483 = xor i64 %482, %481
  %484 = lshr i64 %483, 11
  %485 = uitofp nneg i64 %484 to double
  %486 = fmul nnan double %485, f0x3CA0000000000000
  %487 = sub i32 47, %476
  %488 = sitofp i32 %487 to double
  %489 = fmul double %486, %488
  %490 = fptosi double %489 to i32
  %491 = add nsw i32 %477, %490
  br i1 %313, label %492, label %549

492:                                              ; preds = %461
  %493 = sext i32 %476 to i64
  %494 = getelementptr [8 x i8], ptr @main.cache, i64 %493
  %495 = zext nneg i32 %491 to i64
  %496 = shl nuw i64 1, %495
  br i1 %388, label %498, label %514

497:                                              ; preds = %537
  br i1 %390, label %509, label %498

498:                                              ; preds = %497, %492
  %499 = phi i64 [ 0, %492 ], [ %539, %497 ]
  %500 = phi double [ 0.000000e+00, %492 ], [ %538, %497 ]
  tail call void @llvm.assume(i1 %391)
  %501 = getelementptr [512 x i8], ptr %494, i64 %499
  %502 = load i64, ptr %501, align 8, !tbaa !9
  %503 = and i64 %502, %496
  %504 = icmp eq i64 %503, 0
  br i1 %504, label %509, label %505

505:                                              ; preds = %498
  %506 = getelementptr inbounds nuw [8 x i8], ptr @main.ww, i64 %499
  %507 = load double, ptr %506, align 8, !tbaa !34
  %508 = fadd double %500, %507
  br label %509

509:                                              ; preds = %498, %505, %497
  %510 = phi double [ %538, %497 ], [ %508, %505 ], [ %500, %498 ]
  %511 = fcmp ole double %510, f0x3D719799812DEA11
  %512 = fcmp oge double %510, f0x3FEFFFFFFFFFDCD1
  %513 = or i1 %511, %512
  br i1 %513, label %549, label %542

514:                                              ; preds = %492, %537
  %515 = phi i64 [ %539, %537 ], [ 0, %492 ]
  %516 = phi double [ %538, %537 ], [ 0.000000e+00, %492 ]
  %517 = phi i64 [ %540, %537 ], [ 0, %492 ]
  %518 = getelementptr [512 x i8], ptr %494, i64 %515
  %519 = load i64, ptr %518, align 8, !tbaa !9
  %520 = and i64 %519, %496
  %521 = icmp eq i64 %520, 0
  br i1 %521, label %526, label %522

522:                                              ; preds = %514
  %523 = getelementptr inbounds nuw [8 x i8], ptr @main.ww, i64 %515
  %524 = load double, ptr %523, align 16, !tbaa !34
  %525 = fadd double %516, %524
  br label %526

526:                                              ; preds = %514, %522
  %527 = phi double [ %525, %522 ], [ %516, %514 ]
  %528 = or disjoint i64 %515, 1
  %529 = getelementptr [512 x i8], ptr %494, i64 %528
  %530 = load i64, ptr %529, align 8, !tbaa !9
  %531 = and i64 %530, %496
  %532 = icmp eq i64 %531, 0
  br i1 %532, label %537, label %533

533:                                              ; preds = %526
  %534 = getelementptr inbounds nuw [8 x i8], ptr @main.ww, i64 %528
  %535 = load double, ptr %534, align 8, !tbaa !34
  %536 = fadd double %527, %535
  br label %537

537:                                              ; preds = %533, %526
  %538 = phi double [ %536, %533 ], [ %527, %526 ]
  %539 = add nuw nsw i64 %515, 2
  %540 = add i64 %517, 2
  %541 = icmp eq i64 %540, %389
  br i1 %541, label %497, label %514, !llvm.loop !42

542:                                              ; preds = %509
  %543 = tail call double @llvm.log.f64(double %510)
  %544 = fsub double 1.000000e+00, %510
  %545 = tail call double @log(double noundef %544) #14
  %546 = fmul double %544, %545
  %547 = tail call double @llvm.fmuladd.f64(double %510, double %543, double %546)
  %548 = fneg double %547
  br label %549

549:                                              ; preds = %461, %509, %542
  %550 = phi double [ %548, %542 ], [ 0.000000e+00, %509 ], [ 0.000000e+00, %461 ]
  %551 = fcmp ogt double %550, %463
  %552 = mul nsw i32 %476, 1000
  %553 = add nsw i32 %491, %552
  %554 = select i1 %551, i32 %553, i32 %464
  %555 = select i1 %551, double %550, double %463
  %556 = add nuw nsw i32 %462, 1
  %557 = icmp eq i32 %556, 200
  br i1 %557, label %457, label %461, !llvm.loop !43

558:                                              ; preds = %457
  %559 = udiv i32 %554, 1000
  %560 = urem i32 %554, 1000
  %561 = zext nneg i32 %559 to i64
  %562 = getelementptr inbounds nuw [8 x i8], ptr %7, i64 %561
  %563 = load i64, ptr %562, align 8, !tbaa !9
  %564 = zext nneg i32 %560 to i64
  %565 = lshr i64 %563, %564
  %566 = trunc i64 %565 to i32
  %567 = and i32 %566, 1
  br i1 %258, label %583, label %568

568:                                              ; preds = %558
  %569 = shl i64 %483, 13
  %570 = xor i64 %569, %483
  %571 = lshr i64 %570, 7
  %572 = xor i64 %571, %570
  %573 = shl i64 %572, 17
  %574 = xor i64 %573, %572
  %575 = lshr i64 %574, 11
  %576 = uitofp nneg i64 %575 to double
  %577 = fmul nnan double %576, f0x3CA0000000000000
  %578 = fmul nnan double %577, 1.000000e+02
  %579 = fptosi double %578 to i32
  %580 = icmp sgt i32 %259, %579
  %581 = zext i1 %580 to i32
  %582 = xor i32 %567, %581
  br label %583

583:                                              ; preds = %568, %558
  %584 = phi i64 [ %483, %558 ], [ %574, %568 ]
  %585 = phi i32 [ %567, %558 ], [ %582, %568 ]
  %586 = getelementptr inbounds nuw [8 x i8], ptr @main.cache, i64 %561
  br i1 %313, label %587, label %615

587:                                              ; preds = %583, %587
  %588 = phi i64 [ %603, %587 ], [ 0, %583 ]
  %589 = phi double [ %602, %587 ], [ -1.000000e+18, %583 ]
  %590 = getelementptr inbounds nuw [512 x i8], ptr %586, i64 %588
  %591 = load i64, ptr %590, align 8, !tbaa !9
  %592 = lshr i64 %591, %564
  %593 = trunc i64 %592 to i32
  %594 = and i32 %593, 1
  %595 = icmp eq i32 %594, %585
  %596 = select i1 %595, double %261, double %260
  %597 = tail call double @llvm.log.f64(double %596)
  %598 = getelementptr inbounds nuw [8 x i8], ptr @main.lw, i64 %588
  %599 = load double, ptr %598, align 8, !tbaa !34
  %600 = fadd double %599, %597
  store double %600, ptr %598, align 8, !tbaa !34
  %601 = fcmp ogt double %600, %589
  %602 = select i1 %601, double %600, double %589
  %603 = add nuw nsw i64 %588, 1
  %604 = icmp eq i64 %603, %376
  br i1 %604, label %605, label %587, !llvm.loop !44

605:                                              ; preds = %587, %605
  %606 = phi i64 [ %613, %605 ], [ 0, %587 ]
  %607 = phi double [ %612, %605 ], [ 0.000000e+00, %587 ]
  %608 = getelementptr inbounds nuw [8 x i8], ptr @main.lw, i64 %606
  %609 = load double, ptr %608, align 8, !tbaa !34
  %610 = fsub double %609, %602
  %611 = tail call double @exp(double noundef %610) #14
  %612 = fadd double %607, %611
  %613 = add nuw nsw i64 %606, 1
  %614 = icmp eq i64 %613, %377
  br i1 %614, label %615, label %605, !llvm.loop !45

615:                                              ; preds = %605, %583
  %616 = phi double [ 0.000000e+00, %583 ], [ %612, %605 ]
  %617 = fdiv double 1.000000e+00, %616
  %618 = fcmp ult double %617, f0x3FEE666666666666
  %619 = add nuw nsw i32 %393, 1
  %620 = icmp samesign ult i32 %393, 99
  %621 = select i1 %618, i1 %620, i1 false
  br i1 %621, label %392, label %622

622:                                              ; preds = %457, %615
  %623 = phi i64 [ %483, %457 ], [ %584, %615 ]
  %624 = phi i32 [ %393, %457 ], [ %619, %615 ]
  br i1 %372, label %625, label %647

625:                                              ; preds = %622
  %626 = load double, ptr @main.lw, align 16, !tbaa !34
  %627 = and i64 %378, 1
  %628 = icmp eq i32 %275, 2
  br i1 %628, label %633, label %629

629:                                              ; preds = %625
  %630 = and i64 %378, -2
  br label %653

631:                                              ; preds = %653
  %632 = icmp eq i64 %627, 0
  br i1 %632, label %643, label %633

633:                                              ; preds = %631, %625
  %634 = phi double [ %626, %625 ], [ %671, %631 ]
  %635 = phi i64 [ 1, %625 ], [ %670, %631 ]
  %636 = phi i32 [ 0, %625 ], [ %669, %631 ]
  %637 = trunc i64 %378 to i1
  tail call void @llvm.assume(i1 %637)
  %638 = getelementptr inbounds nuw [8 x i8], ptr @main.lw, i64 %635
  %639 = load double, ptr %638, align 8, !tbaa !34
  %640 = fcmp ogt double %639, %634
  %641 = trunc nuw nsw i64 %635 to i32
  %642 = select i1 %640, i32 %641, i32 %636
  br label %643

643:                                              ; preds = %631, %633
  %644 = phi i32 [ %669, %631 ], [ %642, %633 ]
  %645 = zext nneg i32 %644 to i64
  %646 = getelementptr inbounds nuw [8 x i8], ptr @main.lw, i64 %645
  br label %648

647:                                              ; preds = %622
  br i1 %313, label %648, label %674

648:                                              ; preds = %643, %647
  %649 = phi ptr [ %646, %643 ], [ @main.lw, %647 ]
  %650 = phi i64 [ %645, %643 ], [ 0, %647 ]
  %651 = load double, ptr %649, align 8, !tbaa !34
  %652 = zext nneg i32 %275 to i64
  br label %679

653:                                              ; preds = %653, %629
  %654 = phi double [ %626, %629 ], [ %671, %653 ]
  %655 = phi i64 [ 1, %629 ], [ %670, %653 ]
  %656 = phi i32 [ 0, %629 ], [ %669, %653 ]
  %657 = phi i64 [ 0, %629 ], [ %672, %653 ]
  %658 = getelementptr inbounds nuw [8 x i8], ptr @main.lw, i64 %655
  %659 = load double, ptr %658, align 8, !tbaa !34
  %660 = fcmp ogt double %659, %654
  %661 = trunc nuw nsw i64 %655 to i32
  %662 = select i1 %660, i32 %661, i32 %656
  %663 = add nuw nsw i64 %655, 1
  %664 = select i1 %660, double %659, double %654
  %665 = getelementptr inbounds nuw [8 x i8], ptr @main.lw, i64 %663
  %666 = load double, ptr %665, align 8, !tbaa !34
  %667 = fcmp ogt double %666, %664
  %668 = trunc nuw nsw i64 %663 to i32
  %669 = select i1 %667, i32 %668, i32 %662
  %670 = add nuw nsw i64 %655, 2
  %671 = select i1 %667, double %666, double %664
  %672 = add nuw i64 %657, 2
  %673 = icmp eq i64 %672, %630
  br i1 %673, label %631, label %653, !llvm.loop !46

674:                                              ; preds = %679, %647
  %675 = phi i64 [ 0, %647 ], [ %650, %679 ]
  %676 = phi double [ 0.000000e+00, %647 ], [ %686, %679 ]
  %677 = fdiv double 1.000000e+00, %676
  %678 = fcmp ult double %677, f0x3FEE666666666666
  br i1 %678, label %703, label %689

679:                                              ; preds = %648, %679
  %680 = phi i64 [ 0, %648 ], [ %687, %679 ]
  %681 = phi double [ 0.000000e+00, %648 ], [ %686, %679 ]
  %682 = getelementptr inbounds nuw [8 x i8], ptr @main.lw, i64 %680
  %683 = load double, ptr %682, align 8, !tbaa !34
  %684 = fsub double %683, %651
  %685 = tail call double @exp(double noundef %684) #14
  %686 = fadd double %681, %685
  %687 = add nuw nsw i64 %680, 1
  %688 = icmp eq i64 %687, %652
  br i1 %688, label %674, label %679, !llvm.loop !47

689:                                              ; preds = %674
  %690 = getelementptr inbounds nuw [4 x i8], ptr @main.ca, i64 %675
  %691 = load i32, ptr %690, align 4, !tbaa !36
  %692 = zext nneg i32 %691 to i64
  %693 = shl nuw i64 1, %692
  %694 = getelementptr inbounds nuw [4 x i8], ptr @main.cb, i64 %675
  %695 = load i32, ptr %694, align 4, !tbaa !36
  %696 = zext nneg i32 %695 to i64
  %697 = shl nuw i64 1, %696
  %698 = or i64 %697, %693
  %699 = add nsw i32 %268, 1
  %700 = icmp ne i64 %698, 4295032832
  %701 = zext i1 %700 to i32
  %702 = add nsw i32 %271, %701
  br label %705

703:                                              ; preds = %674
  %704 = add nsw i32 %270, 1
  br label %705

705:                                              ; preds = %689, %703
  %706 = phi i32 [ %271, %703 ], [ %702, %689 ]
  %707 = phi i32 [ %704, %703 ], [ %270, %689 ]
  %708 = phi i32 [ %268, %703 ], [ %699, %689 ]
  %709 = add nuw nsw i32 %624, %269
  call void @llvm.lifetime.end.p0(ptr nonnull %7) #14
  %710 = add nuw nsw i64 %267, 1
  %711 = icmp eq i64 %710, 5
  br i1 %711, label %262, label %266, !llvm.loop !48

712:                                              ; preds = %255, %113
  ret i32 0
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read)
declare i32 @strcmp(ptr noundef captures(none), ptr noundef captures(none)) local_unnamed_addr #1

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #2

; Function Attrs: nofree norecurse nosync nounwind sspstrong memory(readwrite, argmem: none, inaccessiblemem: none, target_mem: none) uwtable
define internal fastcc void @make_obs(i64 noundef %0, i32 noundef range(i32 -2147483648, 11) %1) unnamed_addr #3 {
  %3 = alloca [64 x i64], align 16
  call void @llvm.lifetime.start.p0(ptr nonnull %3) #14
  br label %4

4:                                                ; preds = %31, %2
  %5 = phi i64 [ 0, %2 ], [ %33, %31 ]
  %6 = shl nuw nsw i64 1, %5
  br label %7

7:                                                ; preds = %26, %4
  %8 = phi i64 [ %6, %4 ], [ %28, %26 ]
  %9 = phi i64 [ %6, %4 ], [ %29, %26 ]
  br label %10

10:                                               ; preds = %23, %7
  %11 = phi i64 [ %8, %7 ], [ %15, %23 ]
  %12 = phi i64 [ 0, %7 ], [ %24, %23 ]
  %13 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %11, i1 true)
  %14 = add i64 %11, -1
  %15 = and i64 %14, %11
  %16 = shl nuw i64 1, %13
  %17 = and i64 %16, %0
  %18 = icmp eq i64 %17, 0
  br i1 %18, label %19, label %23, !llvm.loop !31

19:                                               ; preds = %10
  %20 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %13
  %21 = load i64, ptr %20, align 8, !tbaa !9
  %22 = or i64 %21, %12
  br label %23

23:                                               ; preds = %19, %10
  %24 = phi i64 [ %22, %19 ], [ %12, %10 ]
  %25 = icmp eq i64 %15, 0
  br i1 %25, label %26, label %10

26:                                               ; preds = %23
  %27 = xor i64 %9, -1
  %28 = and i64 %24, %27
  %29 = or i64 %24, %9
  %30 = icmp eq i64 %28, 0
  br i1 %30, label %31, label %7, !llvm.loop !32

31:                                               ; preds = %26
  %32 = getelementptr inbounds nuw [8 x i8], ptr %3, i64 %5
  store i64 %29, ptr %32, align 8, !tbaa !9
  %33 = add nuw nsw i64 %5, 1
  %34 = icmp eq i64 %33, 48
  br i1 %34, label %35, label %4, !llvm.loop !33

35:                                               ; preds = %31
  %36 = icmp eq i32 %1, 0
  %37 = load i64, ptr @rs, align 8, !tbaa !9
  br label %39

38:                                               ; preds = %90
  store i64 %91, ptr @rs, align 8, !tbaa !9
  call void @llvm.lifetime.end.p0(ptr nonnull %3) #14
  ret void

39:                                               ; preds = %35, %90
  %40 = phi i64 [ 0, %35 ], [ %96, %90 ]
  %41 = phi i64 [ %37, %35 ], [ %91, %90 ]
  %42 = shl i64 %41, 13
  %43 = xor i64 %42, %41
  %44 = lshr i64 %43, 7
  %45 = xor i64 %44, %43
  %46 = shl i64 %45, 17
  %47 = xor i64 %46, %45
  %48 = lshr i64 %47, 11
  %49 = uitofp nneg i64 %48 to double
  %50 = fmul nnan double %49, f0x3CA0000000000000
  %51 = fmul nnan double %50, 4.700000e+01
  %52 = fptosi double %51 to i32
  %53 = add nsw i32 %52, 1
  %54 = shl i64 %47, 13
  %55 = xor i64 %54, %47
  %56 = lshr i64 %55, 7
  %57 = xor i64 %56, %55
  %58 = shl i64 %57, 17
  %59 = xor i64 %58, %57
  %60 = lshr i64 %59, 11
  %61 = uitofp nneg i64 %60 to double
  %62 = fmul nnan double %61, f0x3CA0000000000000
  %63 = sub i32 47, %52
  %64 = sitofp i32 %63 to double
  %65 = fmul double %62, %64
  %66 = fptosi double %65 to i32
  %67 = add nsw i32 %53, %66
  %68 = sext i32 %52 to i64
  %69 = getelementptr inbounds [8 x i8], ptr %3, i64 %68
  %70 = load i64, ptr %69, align 8, !tbaa !9
  %71 = zext nneg i32 %67 to i64
  %72 = lshr i64 %70, %71
  %73 = trunc i64 %72 to i32
  %74 = and i32 %73, 1
  br i1 %36, label %90, label %75

75:                                               ; preds = %39
  %76 = shl i64 %59, 13
  %77 = xor i64 %76, %59
  %78 = lshr i64 %77, 7
  %79 = xor i64 %78, %77
  %80 = shl i64 %79, 17
  %81 = xor i64 %80, %79
  %82 = lshr i64 %81, 11
  %83 = uitofp nneg i64 %82 to double
  %84 = fmul nnan double %83, f0x3CA0000000000000
  %85 = fmul nnan double %84, 1.000000e+02
  %86 = fptosi double %85 to i32
  %87 = icmp sgt i32 %1, %86
  %88 = zext i1 %87 to i32
  %89 = xor i32 %74, %88
  br label %90

90:                                               ; preds = %75, %39
  %91 = phi i64 [ %59, %39 ], [ %81, %75 ]
  %92 = phi i32 [ %74, %39 ], [ %89, %75 ]
  %93 = getelementptr inbounds nuw [12 x i8], ptr @obs, i64 %40
  store i32 %52, ptr %93, align 4, !tbaa !20
  %94 = getelementptr inbounds nuw i8, ptr %93, i64 4
  store i32 %67, ptr %94, align 4, !tbaa !22
  %95 = getelementptr inbounds nuw i8, ptr %93, i64 8
  store i32 %92, ptr %95, align 4, !tbaa !23
  %96 = add nuw nsw i64 %40, 1
  %97 = icmp eq i64 %96, 100
  br i1 %97, label %38, label %39, !llvm.loop !49
}

; Function Attrs: nofree norecurse nosync nounwind sspstrong memory(read, argmem: write, inaccessiblemem: none, target_mem: none) uwtable
define internal fastcc range(i32 0, 3) i32 @classify(i32 noundef range(i32 2, 4) %0, i32 noundef range(i32 0, 13) %1, ptr nofree noundef nonnull writeonly captures(none) %2, ptr nofree noundef nonnull writeonly captures(none) %3) unnamed_addr #4 {
  %5 = alloca [64 x i64], align 16
  %6 = alloca [64 x i64], align 16
  %7 = icmp eq i32 %0, 2
  br i1 %7, label %16, label %136

8:                                                ; preds = %119, %16
  %9 = phi i32 [ %23, %16 ], [ %120, %119 ]
  %10 = phi i32 [ %22, %16 ], [ %121, %119 ]
  %11 = phi i32 [ %21, %16 ], [ %122, %119 ]
  %12 = phi i64 [ %20, %16 ], [ %123, %119 ]
  %13 = phi i64 [ %19, %16 ], [ %124, %119 ]
  %14 = add nuw nsw i64 %18, 1
  %15 = icmp eq i64 %24, 48
  br i1 %15, label %269, label %16, !llvm.loop !50

16:                                               ; preds = %4, %8
  %17 = phi i64 [ %24, %8 ], [ 0, %4 ]
  %18 = phi i64 [ %14, %8 ], [ 1, %4 ]
  %19 = phi i64 [ %13, %8 ], [ 0, %4 ]
  %20 = phi i64 [ %12, %8 ], [ 0, %4 ]
  %21 = phi i32 [ %11, %8 ], [ 1073741824, %4 ]
  %22 = phi i32 [ %10, %8 ], [ 0, %4 ]
  %23 = phi i32 [ %9, %8 ], [ 1073741824, %4 ]
  %24 = add nuw nsw i64 %17, 1
  %25 = icmp samesign ult i64 %17, 47
  br i1 %25, label %26, label %8

26:                                               ; preds = %16
  %27 = shl nuw nsw i64 1, %17
  br label %28

28:                                               ; preds = %26, %119
  %29 = phi i64 [ %18, %26 ], [ %125, %119 ]
  %30 = phi i64 [ %19, %26 ], [ %124, %119 ]
  %31 = phi i64 [ %20, %26 ], [ %123, %119 ]
  %32 = phi i32 [ %21, %26 ], [ %122, %119 ]
  %33 = phi i32 [ %22, %26 ], [ %121, %119 ]
  %34 = phi i32 [ %23, %26 ], [ %120, %119 ]
  %35 = shl nuw nsw i64 1, %29
  %36 = or i64 %35, %27
  call void @llvm.lifetime.start.p0(ptr nonnull %6) #14
  br label %37

37:                                               ; preds = %64, %28
  %38 = phi i64 [ 0, %28 ], [ %66, %64 ]
  %39 = shl nuw nsw i64 1, %38
  br label %40

40:                                               ; preds = %59, %37
  %41 = phi i64 [ %39, %37 ], [ %61, %59 ]
  %42 = phi i64 [ %39, %37 ], [ %62, %59 ]
  br label %43

43:                                               ; preds = %56, %40
  %44 = phi i64 [ %41, %40 ], [ %48, %56 ]
  %45 = phi i64 [ 0, %40 ], [ %57, %56 ]
  %46 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %44, i1 true)
  %47 = add i64 %44, -1
  %48 = and i64 %47, %44
  %49 = shl nuw i64 1, %46
  %50 = and i64 %49, %36
  %51 = icmp eq i64 %50, 0
  br i1 %51, label %52, label %56, !llvm.loop !31

52:                                               ; preds = %43
  %53 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %46
  %54 = load i64, ptr %53, align 8, !tbaa !9
  %55 = or i64 %54, %45
  br label %56

56:                                               ; preds = %52, %43
  %57 = phi i64 [ %55, %52 ], [ %45, %43 ]
  %58 = icmp eq i64 %48, 0
  br i1 %58, label %59, label %43

59:                                               ; preds = %56
  %60 = xor i64 %42, -1
  %61 = and i64 %57, %60
  %62 = or i64 %57, %42
  %63 = icmp eq i64 %61, 0
  br i1 %63, label %64, label %40, !llvm.loop !32

64:                                               ; preds = %59
  %65 = getelementptr inbounds nuw [8 x i8], ptr %6, i64 %38
  store i64 %62, ptr %65, align 8, !tbaa !9
  %66 = add nuw nsw i64 %38, 1
  %67 = icmp eq i64 %66, 48
  br i1 %67, label %68, label %37, !llvm.loop !33

68:                                               ; preds = %64, %68
  %69 = phi i64 [ %104, %68 ], [ 0, %64 ]
  %70 = phi i32 [ %103, %68 ], [ 0, %64 ]
  %71 = getelementptr inbounds nuw [12 x i8], ptr @obs, i64 %69
  %72 = load i32, ptr %71, align 8, !tbaa !20
  %73 = sext i32 %72 to i64
  %74 = getelementptr inbounds [8 x i8], ptr %6, i64 %73
  %75 = load i64, ptr %74, align 8, !tbaa !9
  %76 = getelementptr inbounds nuw i8, ptr %71, i64 4
  %77 = load i32, ptr %76, align 4, !tbaa !22
  %78 = zext nneg i32 %77 to i64
  %79 = lshr i64 %75, %78
  %80 = and i64 %79, 1
  %81 = getelementptr inbounds nuw i8, ptr %71, i64 8
  %82 = load i32, ptr %81, align 8, !tbaa !23
  %83 = sext i32 %82 to i64
  %84 = icmp ne i64 %80, %83
  %85 = zext i1 %84 to i32
  %86 = add nuw nsw i32 %70, %85
  %87 = getelementptr inbounds nuw [12 x i8], ptr @obs, i64 %69
  %88 = getelementptr inbounds nuw i8, ptr %87, i64 12
  %89 = load i32, ptr %88, align 4, !tbaa !20
  %90 = sext i32 %89 to i64
  %91 = getelementptr inbounds [8 x i8], ptr %6, i64 %90
  %92 = load i64, ptr %91, align 8, !tbaa !9
  %93 = getelementptr inbounds nuw i8, ptr %87, i64 16
  %94 = load i32, ptr %93, align 8, !tbaa !22
  %95 = zext nneg i32 %94 to i64
  %96 = lshr i64 %92, %95
  %97 = and i64 %96, 1
  %98 = getelementptr inbounds nuw i8, ptr %87, i64 20
  %99 = load i32, ptr %98, align 4, !tbaa !23
  %100 = sext i32 %99 to i64
  %101 = icmp ne i64 %97, %100
  %102 = zext i1 %101 to i32
  %103 = add nuw nsw i32 %86, %102
  %104 = add nuw nsw i64 %69, 2
  %105 = icmp eq i64 %104, 100
  br i1 %105, label %106, label %68, !llvm.loop !51

106:                                              ; preds = %68
  call void @llvm.lifetime.end.p0(ptr nonnull %6) #14
  %107 = icmp samesign ugt i32 %103, %1
  br i1 %107, label %119, label %108

108:                                              ; preds = %106
  %109 = add nsw i64 %30, 1
  %110 = icmp eq i64 %31, 0
  %111 = select i1 %110, i64 %36, i64 %31
  %112 = icmp slt i32 %103, %32
  br i1 %112, label %119, label %113

113:                                              ; preds = %108
  %114 = icmp eq i32 %103, %32
  br i1 %114, label %115, label %117

115:                                              ; preds = %113
  %116 = add nsw i32 %33, 1
  br label %119

117:                                              ; preds = %113
  %118 = tail call i32 @llvm.smin.i32(i32 %103, i32 %34)
  br label %119

119:                                              ; preds = %117, %108, %115, %106
  %120 = phi i32 [ %34, %106 ], [ %34, %115 ], [ %32, %108 ], [ %118, %117 ]
  %121 = phi i32 [ %33, %106 ], [ %116, %115 ], [ 1, %108 ], [ %33, %117 ]
  %122 = phi i32 [ %32, %106 ], [ %32, %115 ], [ %103, %108 ], [ %32, %117 ]
  %123 = phi i64 [ %31, %106 ], [ %111, %115 ], [ %111, %108 ], [ %111, %117 ]
  %124 = phi i64 [ %30, %106 ], [ %109, %115 ], [ %109, %108 ], [ %109, %117 ]
  %125 = add nuw nsw i64 %29, 1
  %126 = icmp eq i64 %125, 48
  br i1 %126, label %8, label %28, !llvm.loop !52

127:                                              ; preds = %149, %136
  %128 = phi i32 [ %144, %136 ], [ %150, %149 ]
  %129 = phi i32 [ %143, %136 ], [ %151, %149 ]
  %130 = phi i32 [ %142, %136 ], [ %152, %149 ]
  %131 = phi i64 [ %141, %136 ], [ %153, %149 ]
  %132 = phi i64 [ %140, %136 ], [ %154, %149 ]
  %133 = add nuw nsw i64 %139, 1
  %134 = add nuw nsw i64 %138, 1
  %135 = icmp eq i64 %145, 48
  br i1 %135, label %269, label %136, !llvm.loop !53

136:                                              ; preds = %4, %127
  %137 = phi i64 [ %145, %127 ], [ 0, %4 ]
  %138 = phi i64 [ %134, %127 ], [ 1, %4 ]
  %139 = phi i64 [ %133, %127 ], [ 2, %4 ]
  %140 = phi i64 [ %132, %127 ], [ 0, %4 ]
  %141 = phi i64 [ %131, %127 ], [ 0, %4 ]
  %142 = phi i32 [ %130, %127 ], [ 1073741824, %4 ]
  %143 = phi i32 [ %129, %127 ], [ 0, %4 ]
  %144 = phi i32 [ %128, %127 ], [ 1073741824, %4 ]
  %145 = add nuw nsw i64 %137, 1
  %146 = icmp samesign ult i64 %137, 47
  br i1 %146, label %147, label %127

147:                                              ; preds = %136
  %148 = shl nuw nsw i64 1, %137
  br label %157

149:                                              ; preds = %261, %157
  %150 = phi i32 [ %164, %157 ], [ %262, %261 ]
  %151 = phi i32 [ %163, %157 ], [ %263, %261 ]
  %152 = phi i32 [ %162, %157 ], [ %264, %261 ]
  %153 = phi i64 [ %161, %157 ], [ %265, %261 ]
  %154 = phi i64 [ %160, %157 ], [ %266, %261 ]
  %155 = add nuw nsw i64 %159, 1
  %156 = icmp eq i64 %165, 48
  br i1 %156, label %127, label %157, !llvm.loop !54

157:                                              ; preds = %147, %149
  %158 = phi i64 [ %138, %147 ], [ %165, %149 ]
  %159 = phi i64 [ %139, %147 ], [ %155, %149 ]
  %160 = phi i64 [ %140, %147 ], [ %154, %149 ]
  %161 = phi i64 [ %141, %147 ], [ %153, %149 ]
  %162 = phi i32 [ %142, %147 ], [ %152, %149 ]
  %163 = phi i32 [ %143, %147 ], [ %151, %149 ]
  %164 = phi i32 [ %144, %147 ], [ %150, %149 ]
  %165 = add nuw nsw i64 %158, 1
  %166 = icmp samesign ult i64 %158, 47
  br i1 %166, label %167, label %149

167:                                              ; preds = %157
  %168 = shl nuw nsw i64 1, %158
  %169 = or i64 %168, %148
  br label %170

170:                                              ; preds = %167, %261
  %171 = phi i64 [ %159, %167 ], [ %267, %261 ]
  %172 = phi i64 [ %160, %167 ], [ %266, %261 ]
  %173 = phi i64 [ %161, %167 ], [ %265, %261 ]
  %174 = phi i32 [ %162, %167 ], [ %264, %261 ]
  %175 = phi i32 [ %163, %167 ], [ %263, %261 ]
  %176 = phi i32 [ %164, %167 ], [ %262, %261 ]
  %177 = shl nuw nsw i64 1, %171
  %178 = or i64 %169, %177
  call void @llvm.lifetime.start.p0(ptr nonnull %5) #14
  br label %179

179:                                              ; preds = %206, %170
  %180 = phi i64 [ 0, %170 ], [ %208, %206 ]
  %181 = shl nuw nsw i64 1, %180
  br label %182

182:                                              ; preds = %201, %179
  %183 = phi i64 [ %181, %179 ], [ %203, %201 ]
  %184 = phi i64 [ %181, %179 ], [ %204, %201 ]
  br label %185

185:                                              ; preds = %198, %182
  %186 = phi i64 [ %183, %182 ], [ %190, %198 ]
  %187 = phi i64 [ 0, %182 ], [ %199, %198 ]
  %188 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %186, i1 true)
  %189 = add i64 %186, -1
  %190 = and i64 %189, %186
  %191 = shl nuw i64 1, %188
  %192 = and i64 %191, %178
  %193 = icmp eq i64 %192, 0
  br i1 %193, label %194, label %198, !llvm.loop !31

194:                                              ; preds = %185
  %195 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %188
  %196 = load i64, ptr %195, align 8, !tbaa !9
  %197 = or i64 %196, %187
  br label %198

198:                                              ; preds = %194, %185
  %199 = phi i64 [ %197, %194 ], [ %187, %185 ]
  %200 = icmp eq i64 %190, 0
  br i1 %200, label %201, label %185

201:                                              ; preds = %198
  %202 = xor i64 %184, -1
  %203 = and i64 %199, %202
  %204 = or i64 %199, %184
  %205 = icmp eq i64 %203, 0
  br i1 %205, label %206, label %182, !llvm.loop !32

206:                                              ; preds = %201
  %207 = getelementptr inbounds nuw [8 x i8], ptr %5, i64 %180
  store i64 %204, ptr %207, align 8, !tbaa !9
  %208 = add nuw nsw i64 %180, 1
  %209 = icmp eq i64 %208, 48
  br i1 %209, label %210, label %179, !llvm.loop !33

210:                                              ; preds = %206, %210
  %211 = phi i64 [ %246, %210 ], [ 0, %206 ]
  %212 = phi i32 [ %245, %210 ], [ 0, %206 ]
  %213 = getelementptr inbounds nuw [12 x i8], ptr @obs, i64 %211
  %214 = load i32, ptr %213, align 8, !tbaa !20
  %215 = sext i32 %214 to i64
  %216 = getelementptr inbounds [8 x i8], ptr %5, i64 %215
  %217 = load i64, ptr %216, align 8, !tbaa !9
  %218 = getelementptr inbounds nuw i8, ptr %213, i64 4
  %219 = load i32, ptr %218, align 4, !tbaa !22
  %220 = zext nneg i32 %219 to i64
  %221 = lshr i64 %217, %220
  %222 = and i64 %221, 1
  %223 = getelementptr inbounds nuw i8, ptr %213, i64 8
  %224 = load i32, ptr %223, align 8, !tbaa !23
  %225 = sext i32 %224 to i64
  %226 = icmp ne i64 %222, %225
  %227 = zext i1 %226 to i32
  %228 = add nuw nsw i32 %212, %227
  %229 = getelementptr inbounds nuw [12 x i8], ptr @obs, i64 %211
  %230 = getelementptr inbounds nuw i8, ptr %229, i64 12
  %231 = load i32, ptr %230, align 4, !tbaa !20
  %232 = sext i32 %231 to i64
  %233 = getelementptr inbounds [8 x i8], ptr %5, i64 %232
  %234 = load i64, ptr %233, align 8, !tbaa !9
  %235 = getelementptr inbounds nuw i8, ptr %229, i64 16
  %236 = load i32, ptr %235, align 8, !tbaa !22
  %237 = zext nneg i32 %236 to i64
  %238 = lshr i64 %234, %237
  %239 = and i64 %238, 1
  %240 = getelementptr inbounds nuw i8, ptr %229, i64 20
  %241 = load i32, ptr %240, align 4, !tbaa !23
  %242 = sext i32 %241 to i64
  %243 = icmp ne i64 %239, %242
  %244 = zext i1 %243 to i32
  %245 = add nuw nsw i32 %228, %244
  %246 = add nuw nsw i64 %211, 2
  %247 = icmp eq i64 %246, 100
  br i1 %247, label %248, label %210, !llvm.loop !51

248:                                              ; preds = %210
  call void @llvm.lifetime.end.p0(ptr nonnull %5) #14
  %249 = icmp samesign ugt i32 %245, %1
  br i1 %249, label %261, label %250

250:                                              ; preds = %248
  %251 = add nsw i64 %172, 1
  %252 = icmp eq i64 %173, 0
  %253 = select i1 %252, i64 %178, i64 %173
  %254 = icmp slt i32 %245, %174
  br i1 %254, label %261, label %255

255:                                              ; preds = %250
  %256 = icmp eq i32 %245, %174
  br i1 %256, label %257, label %259

257:                                              ; preds = %255
  %258 = add nsw i32 %175, 1
  br label %261

259:                                              ; preds = %255
  %260 = tail call i32 @llvm.smin.i32(i32 %245, i32 %176)
  br label %261

261:                                              ; preds = %259, %250, %257, %248
  %262 = phi i32 [ %176, %248 ], [ %176, %257 ], [ %174, %250 ], [ %260, %259 ]
  %263 = phi i32 [ %175, %248 ], [ %258, %257 ], [ 1, %250 ], [ %175, %259 ]
  %264 = phi i32 [ %174, %248 ], [ %174, %257 ], [ %245, %250 ], [ %174, %259 ]
  %265 = phi i64 [ %173, %248 ], [ %253, %257 ], [ %253, %250 ], [ %253, %259 ]
  %266 = phi i64 [ %172, %248 ], [ %251, %257 ], [ %251, %250 ], [ %251, %259 ]
  %267 = add nuw nsw i64 %171, 1
  %268 = icmp eq i64 %267, 48
  br i1 %268, label %149, label %170, !llvm.loop !55

269:                                              ; preds = %127, %8
  %270 = phi i32 [ %9, %8 ], [ %128, %127 ]
  %271 = phi i32 [ %10, %8 ], [ %129, %127 ]
  %272 = phi i32 [ %11, %8 ], [ %130, %127 ]
  %273 = phi i64 [ %12, %8 ], [ %131, %127 ]
  %274 = phi i64 [ %13, %8 ], [ %132, %127 ]
  store i64 %274, ptr %3, align 8, !tbaa !9
  store i64 %273, ptr %2, align 8, !tbaa !9
  %275 = icmp eq i64 %274, 0
  br i1 %275, label %284, label %276

276:                                              ; preds = %269
  %277 = icmp eq i32 %271, 1
  br i1 %277, label %278, label %283

278:                                              ; preds = %276
  %279 = icmp eq i32 %272, 0
  %280 = sub nsw i32 %270, %272
  %281 = icmp sgt i32 %280, 1
  %282 = select i1 %279, i1 true, i1 %281
  br i1 %282, label %284, label %283

283:                                              ; preds = %278, %276
  br label %284

284:                                              ; preds = %278, %269, %283
  %285 = phi i32 [ 2, %283 ], [ 0, %269 ], [ 1, %278 ]
  ret i32 %285
}

; Function Attrs: nofree nounwind
declare noundef i32 @printf(ptr noundef readonly captures(none), ...) local_unnamed_addr #5

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #2

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(errnomem: write)
declare double @exp(double noundef) local_unnamed_addr #6

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(errnomem: write)
declare double @log(double noundef) local_unnamed_addr #6

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #7

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #8

; Function Attrs: nofree nounwind
declare noalias noundef ptr @fopen(ptr noundef readonly captures(none), ptr noundef readonly captures(none)) local_unnamed_addr #5

; Function Attrs: nofree nounwind
declare noundef i32 @fprintf(ptr noundef captures(none), ptr noundef readonly captures(none), ...) local_unnamed_addr #5

; Function Attrs: nofree nounwind
declare noundef i32 @fclose(ptr noundef captures(none)) local_unnamed_addr #5

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.cttz.i64(i64, i1 immarg) #9

; Function Attrs: nofree nounwind
declare noundef i32 @puts(ptr noundef readonly captures(none)) local_unnamed_addr #10

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.log.f64(double) #11

; Function Attrs: nofree nounwind
declare noundef i64 @fwrite(ptr noundef readonly captures(none), i64 noundef, i64 noundef, ptr noundef captures(none)) local_unnamed_addr #10

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.smin.i32(i32, i32) #11

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write)
declare void @llvm.assume(i1 noundef) #12

attributes #0 = { nofree nounwind sspstrong uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #3 = { nofree norecurse nosync nounwind sspstrong memory(readwrite, argmem: none, inaccessiblemem: none, target_mem: none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nofree norecurse nosync nounwind sspstrong memory(read, argmem: write, inaccessiblemem: none, target_mem: none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nofree nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #6 = { mustprogress nocallback nofree nosync nounwind willreturn memory(errnomem: write) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #7 = { mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #8 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #9 = { mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #10 = { nofree nounwind }
attributes #11 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #12 = { nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write) }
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
!10 = !{!"long", !7, i64 0}
!11 = distinct !{!11, !12, !13, !14}
!12 = !{!"llvm.loop.mustprogress"}
!13 = !{!"llvm.loop.isvectorized", i32 1}
!14 = !{!"llvm.loop.unroll.runtime.disable"}
!15 = !{!16, !16, i64 0}
!16 = !{!"p1 omnipotent char", !17, i64 0}
!17 = !{!"any pointer", !7, i64 0}
!18 = distinct !{!18, !12}
!19 = distinct !{!19, !12}
!20 = !{!21, !6, i64 0}
!21 = !{!"", !6, i64 0, !6, i64 4, !6, i64 8}
!22 = !{!21, !6, i64 4}
!23 = !{!21, !6, i64 8}
!24 = distinct !{!24, !12}
!25 = distinct !{!25, !12}
!26 = distinct !{!26, !12}
!27 = distinct !{!27, !12}
!28 = distinct !{!28, !12}
!29 = distinct !{!29, !12}
!30 = distinct !{!30, !12}
!31 = distinct !{!31, !12}
!32 = distinct !{!32, !12}
!33 = distinct !{!33, !12}
!34 = !{!35, !35, i64 0}
!35 = !{!"double", !7, i64 0}
!36 = !{!6, !6, i64 0}
!37 = distinct !{!37, !12}
!38 = distinct !{!38, !12}
!39 = distinct !{!39, !12, !13, !14}
!40 = distinct !{!40, !12}
!41 = distinct !{!41, !12, !14, !13}
!42 = distinct !{!42, !12}
!43 = distinct !{!43, !12}
!44 = distinct !{!44, !12}
!45 = distinct !{!45, !12}
!46 = distinct !{!46, !12}
!47 = distinct !{!47, !12}
!48 = distinct !{!48, !12}
!49 = distinct !{!49, !12}
!50 = distinct !{!50, !12}
!51 = distinct !{!51, !12}
!52 = distinct !{!52, !12}
!53 = distinct !{!53, !12}
!54 = distinct !{!54, !12}
!55 = distinct !{!55, !12}
