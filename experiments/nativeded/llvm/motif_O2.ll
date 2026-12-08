; ModuleID = 'src/motif.c'
source_filename = "src/motif.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@.str = private unnamed_addr constant [7 x i8] c"--emit\00", align 1
@.str.1 = private unnamed_addr constant [6 x i8] c"chain\00", align 1
@.str.2 = private unnamed_addr constant [5 x i8] c"tree\00", align 1
@.str.3 = private unnamed_addr constant [5 x i8] c"grid\00", align 1
@.str.4 = private unnamed_addr constant [8 x i8] c"randdag\00", align 1
@__const.main.dn.rel = private unnamed_addr constant [4 x i32] [i32 trunc (i64 sub (i64 ptrtoint (ptr @.str.1 to i64), i64 ptrtoint (ptr @__const.main.dn.rel to i64)) to i32), i32 trunc (i64 sub (i64 ptrtoint (ptr @.str.2 to i64), i64 ptrtoint (ptr @__const.main.dn.rel to i64)) to i32), i32 trunc (i64 sub (i64 ptrtoint (ptr @.str.3 to i64), i64 ptrtoint (ptr @__const.main.dn.rel to i64)) to i32), i32 trunc (i64 sub (i64 ptrtoint (ptr @.str.4 to i64), i64 ptrtoint (ptr @__const.main.dn.rel to i64)) to i32)], align 4
@rs = internal unnamed_addr global i64 0, align 8
@adj2 = internal unnamed_addr global [24 x i64] zeroinitializer, align 16
@adj = internal unnamed_addr global [24 x i64] zeroinitializer, align 16
@dist = internal unnamed_addr global [24 x [24 x i32]] zeroinitializer, align 16
@.str.5 = private unnamed_addr constant [53 x i8] c"MOTIF %s samples=%d distinct=%d k95=%d entropy=%.2f\0A\00", align 1
@.str.7 = private unnamed_addr constant [2 x i8] c"w\00", align 1
@.str.8 = private unnamed_addr constant [55 x i8] c";; \EC\9E\90\EB\8F\99 \EC\83\9D\EC\84\B1: motif.c --emit\0A(define ms-keys (list\00", align 1
@.str.9 = private unnamed_addr constant [4 x i8] c" %d\00", align 1
@.str.10 = private unnamed_addr constant [4 x i8] c"))\0A\00", align 1
@.str.11 = private unnamed_addr constant [20 x i8] c"MOTIF-EMIT keys=%d\0A\00", align 1
@indeg = internal unnamed_addr global [24 x double] zeroinitializer, align 16
@odeg = internal unnamed_addr global [24 x double] zeroinitializer, align 16
@rind = internal unnamed_addr global [24 x double] zeroinitializer, align 16
@rode = internal unnamed_addr global [24 x double] zeroinitializer, align 16
@str = private unnamed_addr constant [14 x i8] c"MOTIF-SUMMARY\00", align 1

; Function Attrs: nounwind sspstrong uwtable
define dso_local noundef i32 @main(i32 noundef %0, ptr nofree noundef readonly captures(none) %1) local_unnamed_addr #0 {
  %3 = alloca [24 x i32], align 16
  %4 = alloca [8192 x i32], align 16
  %5 = alloca [24 x i32], align 16
  %6 = icmp sgt i32 %0, 2
  br i1 %6, label %8, label %7

7:                                                ; preds = %8, %2
  br label %189

8:                                                ; preds = %2
  %9 = getelementptr inbounds nuw i8, ptr %1, i64 8
  %10 = load ptr, ptr %9, align 8, !tbaa !9
  %11 = tail call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %10, ptr noundef nonnull dereferenceable(7) @.str) #17
  %12 = icmp eq i32 %11, 0
  br i1 %12, label %13, label %7

13:                                               ; preds = %8
  %14 = getelementptr inbounds nuw i8, ptr %1, i64 16
  %15 = load ptr, ptr %14, align 8, !tbaa !9
  store i64 88172645463325252, ptr @rs, align 8, !tbaa !12
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(192) @adj, i8 0, i64 192, i1 false)
  br label %51

16:                                               ; preds = %76
  store i64 %67, ptr @rs, align 8, !tbaa !12
  br label %17

17:                                               ; preds = %51, %16
  %18 = phi i64 [ %67, %16 ], [ %54, %51 ]
  %19 = add nuw nsw i64 %53, 1
  %20 = icmp eq i64 %55, 24
  br i1 %20, label %21, label %51, !llvm.loop !14

21:                                               ; preds = %17
  %22 = load <2 x i64>, ptr @adj, align 16, !tbaa !12
  %23 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 16), align 16, !tbaa !12
  %24 = or <2 x i64> %22, <i64 2, i64 4>
  %25 = or <2 x i64> %23, <i64 8, i64 16>
  store <2 x i64> %24, ptr @adj, align 16, !tbaa !12
  store <2 x i64> %25, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 16), align 16, !tbaa !12
  %26 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 32), align 16, !tbaa !12
  %27 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 48), align 16, !tbaa !12
  %28 = or <2 x i64> %26, <i64 32, i64 64>
  %29 = or <2 x i64> %27, <i64 128, i64 256>
  store <2 x i64> %28, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 32), align 16, !tbaa !12
  store <2 x i64> %29, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 48), align 16, !tbaa !12
  %30 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 64), align 16, !tbaa !12
  %31 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 80), align 16, !tbaa !12
  %32 = or <2 x i64> %30, <i64 512, i64 1024>
  %33 = or <2 x i64> %31, <i64 2048, i64 4096>
  store <2 x i64> %32, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 64), align 16, !tbaa !12
  store <2 x i64> %33, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 80), align 16, !tbaa !12
  %34 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 96), align 16, !tbaa !12
  %35 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 112), align 16, !tbaa !12
  %36 = or <2 x i64> %34, <i64 8192, i64 16384>
  %37 = or <2 x i64> %35, <i64 32768, i64 65536>
  store <2 x i64> %36, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 96), align 16, !tbaa !12
  store <2 x i64> %37, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 112), align 16, !tbaa !12
  %38 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 128), align 16, !tbaa !12
  %39 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 144), align 16, !tbaa !12
  %40 = or <2 x i64> %38, <i64 131072, i64 262144>
  %41 = or <2 x i64> %39, <i64 524288, i64 1048576>
  store <2 x i64> %40, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 128), align 16, !tbaa !12
  store <2 x i64> %41, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 144), align 16, !tbaa !12
  %42 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 160), align 16, !tbaa !12
  %43 = or i64 %42, 2097152
  store i64 %43, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 160), align 16, !tbaa !12
  %44 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 168), align 8, !tbaa !12
  %45 = or i64 %44, 4194304
  store i64 %45, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 168), align 8, !tbaa !12
  %46 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 176), align 16, !tbaa !12
  %47 = or i64 %46, 8388608
  store i64 %47, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 176), align 16, !tbaa !12
  tail call fastcc void @prep()
  %48 = tail call noalias ptr @fopen(ptr noundef readonly %15, ptr noundef nonnull @.str.7)
  %49 = tail call i64 @fwrite(ptr nonnull @.str.8, i64 54, i64 1, ptr %48)
  %50 = load i64, ptr @rs, align 8, !tbaa !12
  br label %79

51:                                               ; preds = %17, %13
  %52 = phi i64 [ 0, %13 ], [ %55, %17 ]
  %53 = phi i64 [ 1, %13 ], [ %19, %17 ]
  %54 = phi i64 [ 88172645463325252, %13 ], [ %18, %17 ]
  %55 = add nuw nsw i64 %52, 1
  %56 = icmp samesign ult i64 %52, 23
  br i1 %56, label %57, label %17

57:                                               ; preds = %51
  %58 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %52
  br label %59

59:                                               ; preds = %76, %57
  %60 = phi i64 [ %53, %57 ], [ %77, %76 ]
  %61 = phi i64 [ %54, %57 ], [ %67, %76 ]
  %62 = shl i64 %61, 13
  %63 = xor i64 %62, %61
  %64 = lshr i64 %63, 7
  %65 = xor i64 %64, %63
  %66 = shl i64 %65, 17
  %67 = xor i64 %66, %65
  %68 = lshr i64 %67, 11
  %69 = uitofp nneg i64 %68 to double
  %70 = fmul nnan double %69, f0x3CA0000000000000
  %71 = fcmp olt double %70, 1.800000e-01
  br i1 %71, label %72, label %76

72:                                               ; preds = %59
  %73 = shl nuw nsw i64 1, %60
  %74 = load i64, ptr %58, align 8, !tbaa !12
  %75 = or i64 %74, %73
  store i64 %75, ptr %58, align 8, !tbaa !12
  br label %76

76:                                               ; preds = %72, %59
  %77 = add nuw nsw i64 %60, 1
  %78 = icmp eq i64 %77, 24
  br i1 %78, label %16, label %59, !llvm.loop !16

79:                                               ; preds = %176, %21
  %80 = phi i64 [ %50, %21 ], [ %177, %176 ]
  %81 = phi i32 [ 0, %21 ], [ %178, %176 ]
  %82 = phi i32 [ 0, %21 ], [ %179, %176 ]
  %83 = shl i64 %80, 13
  %84 = xor i64 %83, %80
  %85 = lshr i64 %84, 7
  %86 = xor i64 %85, %84
  %87 = shl i64 %86, 17
  %88 = xor i64 %87, %86
  store i64 %88, ptr @rs, align 8, !tbaa !12
  %89 = lshr i64 %88, 11
  %90 = uitofp nneg i64 %89 to double
  %91 = fmul nnan double %90, f0x3CA0000000000000
  %92 = fmul nnan double %91, 2.400000e+01
  %93 = fptosi double %92 to i32
  call void @llvm.lifetime.start.p0(ptr nonnull %3) #18
  %94 = sext i32 %93 to i64
  %95 = getelementptr inbounds [8 x i8], ptr @adj, i64 %94
  %96 = load i64, ptr %95, align 8, !tbaa !12
  %97 = getelementptr inbounds [8 x i8], ptr @adj2, i64 %94
  br label %100

98:                                               ; preds = %115
  %99 = icmp slt i32 %116, 2
  br i1 %99, label %176, label %119

100:                                              ; preds = %115, %79
  %101 = phi i64 [ 0, %79 ], [ %117, %115 ]
  %102 = phi i32 [ 0, %79 ], [ %116, %115 ]
  %103 = shl nuw nsw i64 1, %101
  %104 = and i64 %103, %96
  %105 = icmp eq i64 %104, 0
  br i1 %105, label %106, label %110

106:                                              ; preds = %100
  %107 = load i64, ptr %97, align 8, !tbaa !12
  %108 = and i64 %107, %103
  %109 = icmp eq i64 %108, 0
  br i1 %109, label %115, label %110

110:                                              ; preds = %106, %100
  %111 = add nsw i32 %102, 1
  %112 = sext i32 %102 to i64
  %113 = getelementptr inbounds [4 x i8], ptr %3, i64 %112
  %114 = trunc nuw nsw i64 %101 to i32
  store i32 %114, ptr %113, align 4, !tbaa !17
  br label %115

115:                                              ; preds = %110, %106
  %116 = phi i32 [ %111, %110 ], [ %102, %106 ]
  %117 = add nuw nsw i64 %101, 1
  %118 = icmp eq i64 %117, 24
  br i1 %118, label %98, label %100, !llvm.loop !18

119:                                              ; preds = %98
  %120 = shl i64 %88, 13
  %121 = xor i64 %120, %88
  %122 = lshr i64 %121, 7
  %123 = xor i64 %122, %121
  %124 = shl i64 %123, 17
  %125 = xor i64 %124, %123
  store i64 %125, ptr @rs, align 8, !tbaa !12
  %126 = lshr i64 %125, 11
  %127 = uitofp nneg i64 %126 to double
  %128 = fmul nnan double %127, f0x3CA0000000000000
  %129 = uitofp nneg i32 %116 to double
  %130 = fmul double %128, %129
  %131 = fptosi double %130 to i32
  %132 = sext i32 %131 to i64
  %133 = getelementptr inbounds [4 x i8], ptr %3, i64 %132
  %134 = load i32, ptr %133, align 4, !tbaa !17
  %135 = getelementptr inbounds [96 x i8], ptr @dist, i64 %94
  %136 = sext i32 %134 to i64
  %137 = getelementptr inbounds [4 x i8], ptr %135, i64 %136
  %138 = load i32, ptr %137, align 4, !tbaa !17
  %139 = icmp sgt i32 %138, 999
  br i1 %139, label %176, label %140

140:                                              ; preds = %119
  %141 = shl i64 %125, 13
  %142 = xor i64 %141, %125
  %143 = lshr i64 %142, 7
  %144 = xor i64 %143, %142
  %145 = shl i64 %144, 17
  %146 = xor i64 %145, %144
  store i64 %146, ptr @rs, align 8, !tbaa !12
  %147 = lshr i64 %146, 11
  %148 = uitofp nneg i64 %147 to double
  %149 = fmul nnan double %148, f0x3CA0000000000000
  %150 = fmul double %149, %129
  %151 = fptosi double %150 to i32
  %152 = sext i32 %151 to i64
  %153 = getelementptr inbounds [4 x i8], ptr %3, i64 %152
  %154 = load i32, ptr %153, align 4, !tbaa !17
  %155 = icmp eq i32 %154, %93
  %156 = icmp eq i32 %154, %134
  %157 = or i1 %155, %156
  br i1 %157, label %176, label %158

158:                                              ; preds = %140
  %159 = sext i32 %154 to i64
  %160 = getelementptr inbounds [4 x i8], ptr %135, i64 %159
  %161 = load i32, ptr %160, align 4, !tbaa !17
  %162 = getelementptr inbounds [96 x i8], ptr @dist, i64 %159
  %163 = getelementptr inbounds [4 x i8], ptr %162, i64 %136
  %164 = load i32, ptr %163, align 4, !tbaa !17
  %165 = icmp slt i32 %161, 1000
  %166 = icmp slt i32 %164, 1000
  %167 = select i1 %165, i1 %166, i1 false
  %168 = add nsw i32 %164, %161
  %169 = icmp eq i32 %168, %138
  %170 = select i1 %167, i1 %169, i1 false
  br i1 %170, label %171, label %176

171:                                              ; preds = %158
  %172 = tail call fastcc i32 @sig_key(i32 noundef %93, i32 noundef %154, i32 noundef %134)
  %173 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %48, ptr noundef nonnull @.str.9, i32 noundef %172) #18
  %174 = add nsw i32 %81, 1
  %175 = load i64, ptr @rs, align 8, !tbaa !12
  br label %176

176:                                              ; preds = %171, %158, %140, %119, %98
  %177 = phi i64 [ %88, %98 ], [ %125, %119 ], [ %146, %140 ], [ %175, %171 ], [ %146, %158 ]
  %178 = phi i32 [ %81, %98 ], [ %81, %119 ], [ %81, %140 ], [ %174, %171 ], [ %81, %158 ]
  call void @llvm.lifetime.end.p0(ptr nonnull %3) #18
  %179 = add nuw nsw i32 %82, 1
  %180 = icmp samesign ult i32 %82, 399
  %181 = icmp slt i32 %178, 200
  %182 = select i1 %180, i1 %181, i1 false
  br i1 %182, label %79, label %183, !llvm.loop !19

183:                                              ; preds = %176
  %184 = tail call i64 @fwrite(ptr nonnull @.str.10, i64 3, i64 1, ptr %48)
  %185 = tail call i32 @fclose(ptr noundef %48)
  %186 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.11, i32 noundef %178)
  br label %564

187:                                              ; preds = %544
  %188 = tail call i32 @puts(ptr nonnull dereferenceable(1) @str)
  br label %564

189:                                              ; preds = %7, %544
  %190 = phi i64 [ %550, %544 ], [ 0, %7 ]
  call void @llvm.lifetime.start.p0(ptr nonnull %4) #18
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(32768) %4, i8 0, i64 32768, i1 false)
  %191 = trunc nuw nsw i64 %190 to i32
  br label %225

192:                                              ; preds = %395, %192
  %193 = phi i64 [ %217, %192 ], [ 0, %395 ]
  %194 = phi <4 x i32> [ %215, %192 ], [ zeroinitializer, %395 ]
  %195 = phi <4 x i32> [ %216, %192 ], [ zeroinitializer, %395 ]
  %196 = getelementptr inbounds nuw [4 x i8], ptr %4, i64 %193
  %197 = getelementptr inbounds nuw i8, ptr %196, i64 16
  %198 = load <4 x i32>, ptr %196, align 16, !tbaa !17
  %199 = load <4 x i32>, ptr %197, align 16, !tbaa !17
  %200 = icmp ne <4 x i32> %198, zeroinitializer
  %201 = icmp ne <4 x i32> %199, zeroinitializer
  %202 = zext <4 x i1> %200 to <4 x i32>
  %203 = zext <4 x i1> %201 to <4 x i32>
  %204 = add <4 x i32> %194, %202
  %205 = add <4 x i32> %195, %203
  %206 = getelementptr inbounds nuw [4 x i8], ptr %4, i64 %193
  %207 = getelementptr inbounds nuw i8, ptr %206, i64 32
  %208 = getelementptr inbounds nuw i8, ptr %206, i64 48
  %209 = load <4 x i32>, ptr %207, align 16, !tbaa !17
  %210 = load <4 x i32>, ptr %208, align 16, !tbaa !17
  %211 = icmp ne <4 x i32> %209, zeroinitializer
  %212 = icmp ne <4 x i32> %210, zeroinitializer
  %213 = zext <4 x i1> %211 to <4 x i32>
  %214 = zext <4 x i1> %212 to <4 x i32>
  %215 = add <4 x i32> %204, %213
  %216 = add <4 x i32> %205, %214
  %217 = add nuw nsw i64 %193, 16
  %218 = icmp eq i64 %217, 8192
  br i1 %218, label %219, label %192, !llvm.loop !20

219:                                              ; preds = %192
  %220 = add <4 x i32> %216, %215
  %221 = tail call i32 @llvm.vector.reduce.add.v4i32(<4 x i32> %220)
  %222 = zext nneg i32 %221 to i64
  %223 = shl nuw nsw i64 %222, 2
  %224 = tail call noalias ptr @malloc(i64 noundef %223) #19
  br label %506

225:                                              ; preds = %189, %395
  %226 = phi i64 [ 0, %189 ], [ %396, %395 ]
  %227 = phi i32 [ 0, %189 ], [ %499, %395 ]
  %228 = mul nuw nsw i64 %226, 37
  %229 = add nuw nsw i64 %228, 88172645463325252
  switch i32 %191, label %332 [
    i32 0, label %230
    i32 1, label %307
    i32 2, label %331
  ]

230:                                              ; preds = %225
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(192) @adj, i8 0, i64 192, i1 false)
  %231 = load <2 x i64>, ptr @adj, align 16, !tbaa !12
  %232 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 16), align 16, !tbaa !12
  %233 = or <2 x i64> %231, <i64 2, i64 4>
  %234 = or <2 x i64> %232, <i64 8, i64 16>
  store <2 x i64> %233, ptr @adj, align 16, !tbaa !12
  store <2 x i64> %234, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 16), align 16, !tbaa !12
  %235 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 32), align 16, !tbaa !12
  %236 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 48), align 16, !tbaa !12
  %237 = or <2 x i64> %235, <i64 32, i64 64>
  %238 = or <2 x i64> %236, <i64 128, i64 256>
  store <2 x i64> %237, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 32), align 16, !tbaa !12
  store <2 x i64> %238, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 48), align 16, !tbaa !12
  %239 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 64), align 16, !tbaa !12
  %240 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 80), align 16, !tbaa !12
  %241 = or <2 x i64> %239, <i64 512, i64 1024>
  %242 = or <2 x i64> %240, <i64 2048, i64 4096>
  store <2 x i64> %241, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 64), align 16, !tbaa !12
  store <2 x i64> %242, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 80), align 16, !tbaa !12
  %243 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 96), align 16, !tbaa !12
  %244 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 112), align 16, !tbaa !12
  %245 = or <2 x i64> %243, <i64 8192, i64 16384>
  %246 = or <2 x i64> %244, <i64 32768, i64 65536>
  store <2 x i64> %245, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 96), align 16, !tbaa !12
  store <2 x i64> %246, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 112), align 16, !tbaa !12
  %247 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 128), align 16, !tbaa !12
  %248 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 144), align 16, !tbaa !12
  %249 = or <2 x i64> %247, <i64 131072, i64 262144>
  %250 = or <2 x i64> %248, <i64 524288, i64 1048576>
  store <2 x i64> %249, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 128), align 16, !tbaa !12
  store <2 x i64> %250, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 144), align 16, !tbaa !12
  %251 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 160), align 16, !tbaa !12
  %252 = or i64 %251, 2097152
  store i64 %252, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 160), align 16, !tbaa !12
  %253 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 168), align 8, !tbaa !12
  %254 = or i64 %253, 4194304
  store i64 %254, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 168), align 8, !tbaa !12
  %255 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 176), align 16, !tbaa !12
  %256 = or i64 %255, 8388608
  store i64 %256, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 176), align 16, !tbaa !12
  br label %257

257:                                              ; preds = %230, %277
  %258 = phi i64 [ %279, %277 ], [ 0, %230 ]
  %259 = phi i64 [ %278, %277 ], [ %229, %230 ]
  %260 = icmp samesign ult i64 %258, 21
  br i1 %260, label %261, label %277

261:                                              ; preds = %257
  %262 = shl i64 %259, 13
  %263 = xor i64 %262, %259
  %264 = lshr i64 %263, 7
  %265 = xor i64 %264, %263
  %266 = shl i64 %265, 17
  %267 = xor i64 %266, %265
  %268 = lshr i64 %267, 11
  %269 = uitofp nneg i64 %268 to double
  %270 = fmul nnan double %269, f0x3CA0000000000000
  %271 = fcmp olt double %270, 5.000000e-01
  br i1 %271, label %272, label %277

272:                                              ; preds = %261
  %273 = shl nuw nsw i64 8, %258
  %274 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %258
  %275 = load i64, ptr %274, align 8, !tbaa !12
  %276 = or i64 %275, %273
  store i64 %276, ptr %274, align 8, !tbaa !12
  br label %277

277:                                              ; preds = %272, %261, %257
  %278 = phi i64 [ %259, %257 ], [ %267, %261 ], [ %267, %272 ]
  %279 = add nuw nsw i64 %258, 1
  %280 = icmp eq i64 %279, 24
  br i1 %280, label %281, label %257, !llvm.loop !23

281:                                              ; preds = %277, %302
  %282 = phi i64 [ %303, %302 ], [ %278, %277 ]
  %283 = phi i64 [ %305, %302 ], [ 0, %277 ]
  %284 = phi i64 [ %304, %302 ], [ %278, %277 ]
  %285 = icmp samesign ult i64 %283, 19
  br i1 %285, label %286, label %302

286:                                              ; preds = %281
  %287 = shl i64 %284, 13
  %288 = xor i64 %287, %284
  %289 = lshr i64 %288, 7
  %290 = xor i64 %289, %288
  %291 = shl i64 %290, 17
  %292 = xor i64 %291, %290
  store i64 %292, ptr @rs, align 8, !tbaa !12
  %293 = lshr i64 %292, 11
  %294 = uitofp nneg i64 %293 to double
  %295 = fmul nnan double %294, f0x3CA0000000000000
  %296 = fcmp olt double %295, 5.000000e-01
  br i1 %296, label %297, label %302

297:                                              ; preds = %286
  %298 = shl nuw nsw i64 32, %283
  %299 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %283
  %300 = load i64, ptr %299, align 8, !tbaa !12
  %301 = or i64 %300, %298
  store i64 %301, ptr %299, align 8, !tbaa !12
  br label %302

302:                                              ; preds = %297, %286, %281
  %303 = phi i64 [ %282, %281 ], [ %292, %286 ], [ %292, %297 ]
  %304 = phi i64 [ %284, %281 ], [ %292, %286 ], [ %292, %297 ]
  %305 = add nuw nsw i64 %283, 1
  %306 = icmp eq i64 %305, 24
  br i1 %306, label %393, label %281, !llvm.loop !24

307:                                              ; preds = %225
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(192) @adj, i8 0, i64 192, i1 false)
  br label %308

308:                                              ; preds = %308, %307
  %309 = phi i64 [ 1, %307 ], [ %329, %308 ]
  %310 = phi i64 [ %229, %307 ], [ %316, %308 ]
  %311 = shl i64 %310, 13
  %312 = xor i64 %311, %310
  %313 = lshr i64 %312, 7
  %314 = xor i64 %313, %312
  %315 = shl i64 %314, 17
  %316 = xor i64 %315, %314
  %317 = lshr i64 %316, 11
  %318 = uitofp nneg i64 %317 to double
  %319 = fmul nnan double %318, f0x3CA0000000000000
  %320 = trunc nuw nsw i64 %309 to i32
  %321 = uitofp nneg i32 %320 to double
  %322 = fmul double %319, %321
  %323 = fptosi double %322 to i32
  %324 = shl nuw nsw i64 1, %309
  %325 = sext i32 %323 to i64
  %326 = getelementptr inbounds [8 x i8], ptr @adj, i64 %325
  %327 = load i64, ptr %326, align 8, !tbaa !12
  %328 = or i64 %327, %324
  store i64 %328, ptr %326, align 8, !tbaa !12
  %329 = add nuw nsw i64 %309, 1
  %330 = icmp eq i64 %329, 24
  br i1 %330, label %393, label %308, !llvm.loop !25

331:                                              ; preds = %225
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(16) getelementptr inbounds nuw (i8, ptr @adj, i64 176), i8 0, i64 16, i1 false)
  store i64 66, ptr @adj, align 16, !tbaa !12
  store i64 132, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 8), align 8, !tbaa !12
  store i64 264, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 16), align 16, !tbaa !12
  store i64 528, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 24), align 8, !tbaa !12
  store i64 1056, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 32), align 16, !tbaa !12
  store i64 2048, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 40), align 8, !tbaa !12
  store i64 4224, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 48), align 16, !tbaa !12
  store i64 8448, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 56), align 8, !tbaa !12
  store i64 16896, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 64), align 16, !tbaa !12
  store i64 33792, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 72), align 8, !tbaa !12
  store i64 67584, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 80), align 16, !tbaa !12
  store i64 131072, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 88), align 8, !tbaa !12
  store i64 270336, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 96), align 16, !tbaa !12
  store i64 540672, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 104), align 8, !tbaa !12
  store i64 1081344, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 112), align 16, !tbaa !12
  store i64 2162688, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 120), align 8, !tbaa !12
  store i64 4325376, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 128), align 16, !tbaa !12
  store i64 8388608, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 136), align 8, !tbaa !12
  store i64 524288, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 144), align 16, !tbaa !12
  store i64 1048576, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 152), align 8, !tbaa !12
  store i64 2097152, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 160), align 16, !tbaa !12
  store i64 4194304, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 168), align 8, !tbaa !12
  store i64 8388608, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 176), align 16, !tbaa !12
  br label %393

332:                                              ; preds = %225
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(192) @adj, i8 0, i64 192, i1 false)
  br label %365

333:                                              ; preds = %390
  store i64 %381, ptr @rs, align 8, !tbaa !12
  br label %334

334:                                              ; preds = %365, %333
  %335 = phi i64 [ %381, %333 ], [ %368, %365 ]
  %336 = add nuw nsw i64 %367, 1
  %337 = icmp eq i64 %369, 24
  br i1 %337, label %338, label %365, !llvm.loop !14

338:                                              ; preds = %334
  %339 = load <2 x i64>, ptr @adj, align 16, !tbaa !12
  %340 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 16), align 16, !tbaa !12
  %341 = or <2 x i64> %339, <i64 2, i64 4>
  %342 = or <2 x i64> %340, <i64 8, i64 16>
  store <2 x i64> %341, ptr @adj, align 16, !tbaa !12
  store <2 x i64> %342, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 16), align 16, !tbaa !12
  %343 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 32), align 16, !tbaa !12
  %344 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 48), align 16, !tbaa !12
  %345 = or <2 x i64> %343, <i64 32, i64 64>
  %346 = or <2 x i64> %344, <i64 128, i64 256>
  store <2 x i64> %345, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 32), align 16, !tbaa !12
  store <2 x i64> %346, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 48), align 16, !tbaa !12
  %347 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 64), align 16, !tbaa !12
  %348 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 80), align 16, !tbaa !12
  %349 = or <2 x i64> %347, <i64 512, i64 1024>
  %350 = or <2 x i64> %348, <i64 2048, i64 4096>
  store <2 x i64> %349, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 64), align 16, !tbaa !12
  store <2 x i64> %350, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 80), align 16, !tbaa !12
  %351 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 96), align 16, !tbaa !12
  %352 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 112), align 16, !tbaa !12
  %353 = or <2 x i64> %351, <i64 8192, i64 16384>
  %354 = or <2 x i64> %352, <i64 32768, i64 65536>
  store <2 x i64> %353, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 96), align 16, !tbaa !12
  store <2 x i64> %354, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 112), align 16, !tbaa !12
  %355 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 128), align 16, !tbaa !12
  %356 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 144), align 16, !tbaa !12
  %357 = or <2 x i64> %355, <i64 131072, i64 262144>
  %358 = or <2 x i64> %356, <i64 524288, i64 1048576>
  store <2 x i64> %357, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 128), align 16, !tbaa !12
  store <2 x i64> %358, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 144), align 16, !tbaa !12
  %359 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 160), align 16, !tbaa !12
  %360 = or i64 %359, 2097152
  store i64 %360, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 160), align 16, !tbaa !12
  %361 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 168), align 8, !tbaa !12
  %362 = or i64 %361, 4194304
  store i64 %362, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 168), align 8, !tbaa !12
  %363 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 176), align 16, !tbaa !12
  %364 = or i64 %363, 8388608
  store i64 %364, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 176), align 16, !tbaa !12
  br label %393

365:                                              ; preds = %334, %332
  %366 = phi i64 [ 0, %332 ], [ %369, %334 ]
  %367 = phi i64 [ 1, %332 ], [ %336, %334 ]
  %368 = phi i64 [ %229, %332 ], [ %335, %334 ]
  %369 = add nuw nsw i64 %366, 1
  %370 = icmp samesign ult i64 %366, 23
  br i1 %370, label %371, label %334

371:                                              ; preds = %365
  %372 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %366
  br label %373

373:                                              ; preds = %390, %371
  %374 = phi i64 [ %367, %371 ], [ %391, %390 ]
  %375 = phi i64 [ %368, %371 ], [ %381, %390 ]
  %376 = shl i64 %375, 13
  %377 = xor i64 %376, %375
  %378 = lshr i64 %377, 7
  %379 = xor i64 %378, %377
  %380 = shl i64 %379, 17
  %381 = xor i64 %380, %379
  %382 = lshr i64 %381, 11
  %383 = uitofp nneg i64 %382 to double
  %384 = fmul nnan double %383, f0x3CA0000000000000
  %385 = fcmp olt double %384, 1.800000e-01
  br i1 %385, label %386, label %390

386:                                              ; preds = %373
  %387 = shl nuw nsw i64 1, %374
  %388 = load i64, ptr %372, align 8, !tbaa !12
  %389 = or i64 %388, %387
  store i64 %389, ptr %372, align 8, !tbaa !12
  br label %390

390:                                              ; preds = %386, %373
  %391 = add nuw nsw i64 %374, 1
  %392 = icmp eq i64 %391, 24
  br i1 %392, label %333, label %373, !llvm.loop !16

393:                                              ; preds = %308, %302, %338, %331
  %394 = phi i64 [ %303, %302 ], [ %229, %331 ], [ %335, %338 ], [ %316, %308 ]
  tail call fastcc void @prep()
  br label %398

395:                                              ; preds = %497
  store i64 %498, ptr @rs, align 8, !tbaa !12
  %396 = add nuw nsw i64 %226, 1
  %397 = icmp eq i64 %396, 20
  br i1 %397, label %192, label %225, !llvm.loop !26

398:                                              ; preds = %393, %497
  %399 = phi i32 [ %227, %393 ], [ %499, %497 ]
  %400 = phi i32 [ 0, %393 ], [ %500, %497 ]
  %401 = phi i64 [ %394, %393 ], [ %498, %497 ]
  %402 = shl i64 %401, 13
  %403 = xor i64 %402, %401
  %404 = lshr i64 %403, 7
  %405 = xor i64 %404, %403
  %406 = shl i64 %405, 17
  %407 = xor i64 %406, %405
  %408 = lshr i64 %407, 11
  %409 = uitofp nneg i64 %408 to double
  %410 = fmul nnan double %409, f0x3CA0000000000000
  %411 = fmul nnan double %410, 2.400000e+01
  %412 = fptosi double %411 to i32
  %413 = sext i32 %412 to i64
  %414 = getelementptr inbounds [8 x i8], ptr @adj2, i64 %413
  call void @llvm.lifetime.start.p0(ptr nonnull %5) #18
  %415 = getelementptr inbounds [8 x i8], ptr @adj, i64 %413
  %416 = load i64, ptr %415, align 8, !tbaa !12
  br label %419

417:                                              ; preds = %434
  %418 = icmp slt i32 %435, 2
  br i1 %418, label %497, label %438

419:                                              ; preds = %398, %434
  %420 = phi i64 [ 0, %398 ], [ %436, %434 ]
  %421 = phi i32 [ 0, %398 ], [ %435, %434 ]
  %422 = shl nuw nsw i64 1, %420
  %423 = and i64 %416, %422
  %424 = icmp eq i64 %423, 0
  br i1 %424, label %425, label %429

425:                                              ; preds = %419
  %426 = load i64, ptr %414, align 8, !tbaa !12
  %427 = and i64 %426, %422
  %428 = icmp eq i64 %427, 0
  br i1 %428, label %434, label %429

429:                                              ; preds = %425, %419
  %430 = add nsw i32 %421, 1
  %431 = sext i32 %421 to i64
  %432 = getelementptr inbounds [4 x i8], ptr %5, i64 %431
  %433 = trunc nuw nsw i64 %420 to i32
  store i32 %433, ptr %432, align 4, !tbaa !17
  br label %434

434:                                              ; preds = %425, %429
  %435 = phi i32 [ %430, %429 ], [ %421, %425 ]
  %436 = add nuw nsw i64 %420, 1
  %437 = icmp eq i64 %436, 24
  br i1 %437, label %417, label %419, !llvm.loop !27

438:                                              ; preds = %417
  %439 = shl i64 %407, 13
  %440 = xor i64 %439, %407
  %441 = lshr i64 %440, 7
  %442 = xor i64 %441, %440
  %443 = shl i64 %442, 17
  %444 = xor i64 %443, %442
  %445 = lshr i64 %444, 11
  %446 = uitofp nneg i64 %445 to double
  %447 = fmul nnan double %446, f0x3CA0000000000000
  %448 = uitofp nneg i32 %435 to double
  %449 = fmul double %447, %448
  %450 = fptosi double %449 to i32
  %451 = sext i32 %450 to i64
  %452 = getelementptr inbounds [4 x i8], ptr %5, i64 %451
  %453 = load i32, ptr %452, align 4, !tbaa !17
  %454 = getelementptr inbounds [96 x i8], ptr @dist, i64 %413
  %455 = sext i32 %453 to i64
  %456 = getelementptr inbounds [4 x i8], ptr %454, i64 %455
  %457 = load i32, ptr %456, align 4, !tbaa !17
  %458 = icmp sgt i32 %457, 999
  br i1 %458, label %497, label %459

459:                                              ; preds = %438
  %460 = shl i64 %444, 13
  %461 = xor i64 %460, %444
  %462 = lshr i64 %461, 7
  %463 = xor i64 %462, %461
  %464 = shl i64 %463, 17
  %465 = xor i64 %464, %463
  %466 = lshr i64 %465, 11
  %467 = uitofp nneg i64 %466 to double
  %468 = fmul nnan double %467, f0x3CA0000000000000
  %469 = fmul double %468, %448
  %470 = fptosi double %469 to i32
  %471 = sext i32 %470 to i64
  %472 = getelementptr inbounds [4 x i8], ptr %5, i64 %471
  %473 = load i32, ptr %472, align 4, !tbaa !17
  %474 = icmp eq i32 %473, %412
  %475 = icmp eq i32 %473, %453
  %476 = or i1 %474, %475
  br i1 %476, label %497, label %477

477:                                              ; preds = %459
  %478 = sext i32 %473 to i64
  %479 = getelementptr inbounds [4 x i8], ptr %454, i64 %478
  %480 = load i32, ptr %479, align 4, !tbaa !17
  %481 = getelementptr inbounds [96 x i8], ptr @dist, i64 %478
  %482 = getelementptr inbounds [4 x i8], ptr %481, i64 %455
  %483 = load i32, ptr %482, align 4, !tbaa !17
  %484 = icmp slt i32 %480, 1000
  %485 = icmp slt i32 %483, 1000
  %486 = select i1 %484, i1 %485, i1 false
  %487 = add nsw i32 %483, %480
  %488 = icmp eq i32 %487, %457
  %489 = select i1 %486, i1 %488, i1 false
  br i1 %489, label %490, label %497

490:                                              ; preds = %477
  %491 = tail call fastcc i32 @sig_key(i32 noundef %412, i32 noundef %473, i32 noundef %453)
  %492 = sext i32 %491 to i64
  %493 = getelementptr inbounds [4 x i8], ptr %4, i64 %492
  %494 = load i32, ptr %493, align 4, !tbaa !17
  %495 = add nsw i32 %494, 1
  store i32 %495, ptr %493, align 4, !tbaa !17
  %496 = add nsw i32 %399, 1
  br label %497

497:                                              ; preds = %438, %490, %477, %459, %417
  %498 = phi i64 [ %407, %417 ], [ %444, %438 ], [ %465, %459 ], [ %465, %490 ], [ %465, %477 ]
  %499 = phi i32 [ %399, %417 ], [ %399, %438 ], [ %399, %459 ], [ %496, %490 ], [ %399, %477 ]
  call void @llvm.lifetime.end.p0(ptr nonnull %5) #18
  %500 = add nuw nsw i32 %400, 1
  %501 = icmp eq i32 %500, 200
  br i1 %501, label %395, label %398, !llvm.loop !28

502:                                              ; preds = %526
  tail call void @qsort(ptr noundef %224, i64 noundef %222, i64 noundef 4, ptr noundef nonnull @cmp) #18
  %503 = icmp eq i32 %221, 0
  br i1 %503, label %544, label %504

504:                                              ; preds = %502
  %505 = mul nsw i32 %499, 95
  br label %530

506:                                              ; preds = %526, %219
  %507 = phi i64 [ 0, %219 ], [ %528, %526 ]
  %508 = phi i32 [ 0, %219 ], [ %527, %526 ]
  %509 = getelementptr inbounds nuw [4 x i8], ptr %4, i64 %507
  %510 = load i32, ptr %509, align 8, !tbaa !17
  %511 = icmp eq i32 %510, 0
  br i1 %511, label %516, label %512

512:                                              ; preds = %506
  %513 = add nsw i32 %508, 1
  %514 = sext i32 %508 to i64
  %515 = getelementptr inbounds [4 x i8], ptr %224, i64 %514
  store i32 %510, ptr %515, align 4, !tbaa !17
  br label %516

516:                                              ; preds = %506, %512
  %517 = phi i32 [ %513, %512 ], [ %508, %506 ]
  %518 = getelementptr inbounds nuw [4 x i8], ptr %4, i64 %507
  %519 = getelementptr inbounds nuw i8, ptr %518, i64 4
  %520 = load i32, ptr %519, align 4, !tbaa !17
  %521 = icmp eq i32 %520, 0
  br i1 %521, label %526, label %522

522:                                              ; preds = %516
  %523 = add nsw i32 %517, 1
  %524 = sext i32 %517 to i64
  %525 = getelementptr inbounds [4 x i8], ptr %224, i64 %524
  store i32 %520, ptr %525, align 4, !tbaa !17
  br label %526

526:                                              ; preds = %522, %516
  %527 = phi i32 [ %523, %522 ], [ %517, %516 ]
  %528 = add nuw nsw i64 %507, 2
  %529 = icmp eq i64 %528, 8192
  br i1 %529, label %502, label %506, !llvm.loop !29

530:                                              ; preds = %530, %504
  %531 = phi i64 [ %536, %530 ], [ 0, %504 ]
  %532 = phi i32 [ %535, %530 ], [ 0, %504 ]
  %533 = getelementptr inbounds nuw [4 x i8], ptr %224, i64 %531
  %534 = load i32, ptr %533, align 4, !tbaa !17
  %535 = add nsw i32 %534, %532
  %536 = add nuw nsw i64 %531, 1
  %537 = mul nsw i32 %535, 100
  %538 = icmp slt i32 %537, %505
  %539 = icmp samesign ult i64 %536, %222
  %540 = select i1 %538, i1 %539, i1 false
  br i1 %540, label %530, label %541, !llvm.loop !30

541:                                              ; preds = %530
  %542 = trunc nuw i64 %536 to i32
  %543 = sitofp i32 %499 to double
  br label %552

544:                                              ; preds = %552, %502
  %545 = phi i32 [ 0, %502 ], [ %542, %552 ]
  %546 = phi double [ 0.000000e+00, %502 ], [ %561, %552 ]
  %547 = shl i64 %190, 2
  %548 = call ptr @llvm.load.relative.i64(ptr @__const.main.dn.rel, i64 %547)
  %549 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, ptr noundef %548, i32 noundef %499, i32 noundef %221, i32 noundef %545, double noundef %546)
  tail call void @free(ptr noundef %224) #18
  call void @llvm.lifetime.end.p0(ptr nonnull %4) #18
  %550 = add nuw nsw i64 %190, 1
  %551 = icmp eq i64 %550, 4
  br i1 %551, label %187, label %189, !llvm.loop !31

552:                                              ; preds = %541, %552
  %553 = phi i64 [ 0, %541 ], [ %562, %552 ]
  %554 = phi double [ 0.000000e+00, %541 ], [ %561, %552 ]
  %555 = getelementptr inbounds nuw [4 x i8], ptr %224, i64 %553
  %556 = load i32, ptr %555, align 4, !tbaa !17
  %557 = sitofp i32 %556 to double
  %558 = fdiv double %557, %543
  %559 = tail call double @log2(double noundef %558) #18
  %560 = fneg double %558
  %561 = tail call double @llvm.fmuladd.f64(double %560, double %559, double %554)
  %562 = add nuw nsw i64 %553, 1
  %563 = icmp eq i64 %562, %222
  br i1 %563, label %544, label %552, !llvm.loop !32

564:                                              ; preds = %187, %183
  ret i32 0
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read)
declare i32 @strcmp(ptr noundef captures(none), ptr noundef captures(none)) local_unnamed_addr #1

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #2

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #3

; Function Attrs: nofree norecurse nosync nounwind sspstrong memory(readwrite, argmem: none, inaccessiblemem: none, target_mem: none) uwtable
define internal fastcc void @prep() unnamed_addr #4 {
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(192) @indeg, i8 0, i64 192, i1 false), !tbaa !33
  br label %1

1:                                                ; preds = %1, %0
  %2 = phi i64 [ 0, %0 ], [ %9, %1 ]
  %3 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %2
  %4 = load <2 x i64>, ptr %3, align 16, !tbaa !12
  %5 = tail call range(i64 0, 65) <2 x i64> @llvm.ctpop.v2i64(<2 x i64> %4)
  %6 = trunc nuw nsw <2 x i64> %5 to <2 x i32>
  %7 = uitofp nneg <2 x i32> %6 to <2 x double>
  %8 = getelementptr inbounds nuw [8 x i8], ptr @odeg, i64 %2
  store <2 x double> %7, ptr %8, align 16, !tbaa !33
  %9 = add nuw i64 %2, 2
  %10 = icmp eq i64 %9, 24
  br i1 %10, label %11, label %1, !llvm.loop !35

11:                                               ; preds = %1, %15
  %12 = phi i64 [ %16, %15 ], [ 0, %1 ]
  %13 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %12
  %14 = load i64, ptr %13, align 8, !tbaa !12
  br label %18

15:                                               ; preds = %36
  %16 = add nuw nsw i64 %12, 1
  %17 = icmp eq i64 %16, 24
  br i1 %17, label %39, label %11, !llvm.loop !36

18:                                               ; preds = %36, %11
  %19 = phi i64 [ 0, %11 ], [ %37, %36 ]
  %20 = shl nuw nsw i64 1, %19
  %21 = and i64 %14, %20
  %22 = icmp eq i64 %21, 0
  br i1 %22, label %27, label %23

23:                                               ; preds = %18
  %24 = getelementptr inbounds nuw [8 x i8], ptr @indeg, i64 %19
  %25 = load double, ptr %24, align 16, !tbaa !33
  %26 = fadd double %25, 1.000000e+00
  store double %26, ptr %24, align 16, !tbaa !33
  br label %27

27:                                               ; preds = %18, %23
  %28 = shl nuw nsw i64 2, %19
  %29 = and i64 %14, %28
  %30 = icmp eq i64 %29, 0
  br i1 %30, label %36, label %31

31:                                               ; preds = %27
  %32 = getelementptr inbounds nuw [8 x i8], ptr @indeg, i64 %19
  %33 = getelementptr inbounds nuw i8, ptr %32, i64 8
  %34 = load double, ptr %33, align 8, !tbaa !33
  %35 = fadd double %34, 1.000000e+00
  store double %35, ptr %33, align 8, !tbaa !33
  br label %36

36:                                               ; preds = %31, %27
  %37 = add nuw nsw i64 %19, 2
  %38 = icmp eq i64 %37, 24
  br i1 %38, label %15, label %18, !llvm.loop !37

39:                                               ; preds = %15, %54
  %40 = phi i64 [ %57, %54 ], [ 0, %15 ]
  %41 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %40
  %42 = load i64, ptr %41, align 8, !tbaa !12
  %43 = icmp eq i64 %42, 0
  br i1 %43, label %54, label %44

44:                                               ; preds = %39, %44
  %45 = phi i64 [ %49, %44 ], [ %42, %39 ]
  %46 = phi i64 [ %52, %44 ], [ 0, %39 ]
  %47 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %45, i1 true)
  %48 = add i64 %45, -1
  %49 = and i64 %48, %45
  %50 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %47
  %51 = load i64, ptr %50, align 8, !tbaa !12
  %52 = or i64 %51, %46
  %53 = icmp eq i64 %49, 0
  br i1 %53, label %54, label %44, !llvm.loop !38

54:                                               ; preds = %44, %39
  %55 = phi i64 [ 0, %39 ], [ %52, %44 ]
  %56 = getelementptr inbounds nuw [8 x i8], ptr @adj2, i64 %40
  store i64 %55, ptr %56, align 8, !tbaa !12
  %57 = add nuw nsw i64 %40, 1
  %58 = icmp eq i64 %57, 24
  br i1 %58, label %59, label %39, !llvm.loop !39

59:                                               ; preds = %54
  %60 = load <2 x double>, ptr @indeg, align 16, !tbaa !33
  %61 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 16), align 16, !tbaa !33
  %62 = load <2 x double>, ptr @odeg, align 16, !tbaa !33
  %63 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 16), align 16, !tbaa !33
  %64 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 32), align 16, !tbaa !33
  %65 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 48), align 16, !tbaa !33
  %66 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 32), align 16, !tbaa !33
  %67 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 48), align 16, !tbaa !33
  %68 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 64), align 16, !tbaa !33
  %69 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 80), align 16, !tbaa !33
  %70 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 64), align 16, !tbaa !33
  %71 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 80), align 16, !tbaa !33
  %72 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 96), align 16, !tbaa !33
  %73 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 112), align 16, !tbaa !33
  %74 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 96), align 16, !tbaa !33
  %75 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 112), align 16, !tbaa !33
  %76 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 128), align 16, !tbaa !33
  %77 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 144), align 16, !tbaa !33
  %78 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 128), align 16, !tbaa !33
  %79 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 144), align 16, !tbaa !33
  %80 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 160), align 16, !tbaa !33
  %81 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 176), align 16, !tbaa !33
  %82 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 160), align 16, !tbaa !33
  %83 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 176), align 16, !tbaa !33
  br label %84

84:                                               ; preds = %59, %84
  %85 = phi i64 [ %175, %84 ], [ 0, %59 ]
  %86 = getelementptr inbounds nuw [8 x i8], ptr @odeg, i64 %85
  %87 = load double, ptr %86, align 8, !tbaa !33
  %88 = insertelement <2 x double> poison, double %87, i64 0
  %89 = shufflevector <2 x double> %88, <2 x double> poison, <2 x i32> zeroinitializer
  %90 = getelementptr inbounds nuw [8 x i8], ptr @indeg, i64 %85
  %91 = load double, ptr %90, align 8, !tbaa !33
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
  store double %172, ptr %166, align 8, !tbaa !33
  %173 = getelementptr inbounds nuw [8 x i8], ptr @rode, i64 %85
  %174 = extractelement <2 x double> %171, i64 1
  store double %174, ptr %173, align 8, !tbaa !33
  %175 = add nuw nsw i64 %85, 1
  %176 = icmp eq i64 %175, 24
  br i1 %176, label %177, label %84, !llvm.loop !40

177:                                              ; preds = %84, %181
  %178 = phi i64 [ %182, %181 ], [ 0, %84 ]
  %179 = getelementptr inbounds nuw [96 x i8], ptr @dist, i64 %178
  %180 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %178
  br label %184

181:                                              ; preds = %204
  %182 = add nuw nsw i64 %178, 1
  %183 = icmp eq i64 %182, 24
  br i1 %183, label %209, label %177, !llvm.loop !41

184:                                              ; preds = %204, %177
  %185 = phi i64 [ 0, %177 ], [ %207, %204 ]
  %186 = icmp eq i64 %178, %185
  br i1 %186, label %193, label %187

187:                                              ; preds = %184
  %188 = load i64, ptr %180, align 8, !tbaa !12
  %189 = shl nuw nsw i64 1, %185
  %190 = and i64 %188, %189
  %191 = icmp eq i64 %190, 0
  %192 = select i1 %191, i32 1000, i32 1
  br label %193

193:                                              ; preds = %184, %187
  %194 = phi i32 [ %192, %187 ], [ 0, %184 ]
  %195 = getelementptr inbounds nuw [4 x i8], ptr %179, i64 %185
  store i32 %194, ptr %195, align 8, !tbaa !17
  %196 = or disjoint i64 %185, 1
  %197 = icmp eq i64 %178, %196
  br i1 %197, label %204, label %198

198:                                              ; preds = %193
  %199 = load i64, ptr %180, align 8, !tbaa !12
  %200 = shl nuw nsw i64 2, %185
  %201 = and i64 %199, %200
  %202 = icmp eq i64 %201, 0
  %203 = select i1 %202, i32 1000, i32 1
  br label %204

204:                                              ; preds = %198, %193
  %205 = phi i32 [ %203, %198 ], [ 0, %193 ]
  %206 = getelementptr inbounds nuw [4 x i8], ptr %179, i64 %196
  store i32 %205, ptr %206, align 4, !tbaa !17
  %207 = add nuw nsw i64 %185, 2
  %208 = icmp eq i64 %207, 24
  br i1 %208, label %181, label %184, !llvm.loop !42

209:                                              ; preds = %181, %215
  %210 = phi i32 [ %216, %215 ], [ 0, %181 ]
  br label %212

211:                                              ; preds = %215
  ret void

212:                                              ; preds = %209, %218
  %213 = phi i64 [ 0, %209 ], [ %219, %218 ]
  %214 = getelementptr inbounds nuw [96 x i8], ptr @dist, i64 %213
  br label %221

215:                                              ; preds = %218
  %216 = add nuw nsw i32 %210, 1
  %217 = icmp eq i32 %216, 6
  br i1 %217, label %211, label %209, !llvm.loop !43

218:                                              ; preds = %251
  %219 = add nuw nsw i64 %213, 1
  %220 = icmp eq i64 %219, 24
  br i1 %220, label %215, label %212, !llvm.loop !44

221:                                              ; preds = %212, %251
  %222 = phi i64 [ 0, %212 ], [ %252, %251 ]
  %223 = getelementptr inbounds nuw [4 x i8], ptr %214, i64 %222
  %224 = load i32, ptr %223, align 4, !tbaa !17
  %225 = icmp sgt i32 %224, 999
  br i1 %225, label %251, label %226

226:                                              ; preds = %221
  %227 = getelementptr inbounds nuw [96 x i8], ptr @dist, i64 %222
  br label %228

228:                                              ; preds = %248, %226
  %229 = phi i64 [ 0, %226 ], [ %249, %248 ]
  %230 = load i32, ptr %223, align 4, !tbaa !17
  %231 = getelementptr inbounds nuw [4 x i8], ptr %227, i64 %229
  %232 = load i32, ptr %231, align 8, !tbaa !17
  %233 = add nsw i32 %232, %230
  %234 = getelementptr inbounds nuw [4 x i8], ptr %214, i64 %229
  %235 = load i32, ptr %234, align 8, !tbaa !17
  %236 = icmp slt i32 %233, %235
  br i1 %236, label %237, label %238

237:                                              ; preds = %228
  store i32 %233, ptr %234, align 8, !tbaa !17
  br label %238

238:                                              ; preds = %237, %228
  %239 = or disjoint i64 %229, 1
  %240 = load i32, ptr %223, align 4, !tbaa !17
  %241 = getelementptr inbounds nuw [4 x i8], ptr %227, i64 %239
  %242 = load i32, ptr %241, align 4, !tbaa !17
  %243 = add nsw i32 %242, %240
  %244 = getelementptr inbounds nuw [4 x i8], ptr %214, i64 %239
  %245 = load i32, ptr %244, align 4, !tbaa !17
  %246 = icmp slt i32 %243, %245
  br i1 %246, label %247, label %248

247:                                              ; preds = %238
  store i32 %243, ptr %244, align 4, !tbaa !17
  br label %248

248:                                              ; preds = %247, %238
  %249 = add nuw nsw i64 %229, 2
  %250 = icmp eq i64 %249, 24
  br i1 %250, label %251, label %228, !llvm.loop !45

251:                                              ; preds = %248, %221
  %252 = add nuw nsw i64 %222, 1
  %253 = icmp eq i64 %252, 24
  br i1 %253, label %218, label %221, !llvm.loop !46
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #2

; Function Attrs: mustprogress nofree norecurse nosync nounwind sspstrong willreturn memory(read, argmem: none, inaccessiblemem: none, target_mem: none) uwtable
define internal fastcc i32 @sig_key(i32 noundef %0, i32 noundef %1, i32 noundef %2) unnamed_addr #5 {
  %4 = sext i32 %0 to i64
  %5 = getelementptr inbounds [8 x i8], ptr @adj, i64 %4
  %6 = load i64, ptr %5, align 8, !tbaa !12
  %7 = sext i32 %1 to i64
  %8 = getelementptr inbounds [8 x i8], ptr @adj, i64 %7
  %9 = load i64, ptr %8, align 8, !tbaa !12
  %10 = getelementptr inbounds [8 x i8], ptr @adj2, i64 %4
  %11 = load i64, ptr %10, align 8, !tbaa !12
  %12 = getelementptr inbounds [8 x i8], ptr @adj2, i64 %7
  %13 = load i64, ptr %12, align 8, !tbaa !12
  %14 = getelementptr inbounds [96 x i8], ptr @dist, i64 %4
  %15 = getelementptr inbounds [4 x i8], ptr %14, i64 %7
  %16 = load i32, ptr %15, align 4, !tbaa !17
  %17 = getelementptr inbounds [96 x i8], ptr @dist, i64 %7
  %18 = sext i32 %2 to i64
  %19 = getelementptr inbounds [4 x i8], ptr %17, i64 %18
  %20 = load i32, ptr %19, align 4, !tbaa !17
  %21 = icmp slt i32 %16, 2
  br i1 %21, label %27, label %22

22:                                               ; preds = %3
  %23 = icmp eq i32 %16, 2
  br i1 %23, label %27, label %24

24:                                               ; preds = %22
  %25 = icmp samesign ult i32 %16, 5
  %26 = select i1 %25, i32 32, i32 48
  br label %27

27:                                               ; preds = %24, %22, %3
  %28 = phi i32 [ 0, %3 ], [ %26, %24 ], [ 16, %22 ]
  %29 = icmp slt i32 %20, 2
  br i1 %29, label %35, label %30

30:                                               ; preds = %27
  %31 = icmp eq i32 %20, 2
  br i1 %31, label %35, label %32

32:                                               ; preds = %30
  %33 = icmp samesign ult i32 %20, 5
  %34 = select i1 %33, i32 128, i32 192
  br label %35

35:                                               ; preds = %32, %30, %27
  %36 = phi i32 [ 0, %27 ], [ %34, %32 ], [ 64, %30 ]
  %37 = zext nneg i32 %2 to i64
  %38 = shl nuw i64 1, %37
  %39 = and i64 %13, %38
  %40 = icmp eq i64 %39, 0
  %41 = zext nneg i32 %1 to i64
  %42 = shl nuw i64 1, %41
  %43 = and i64 %11, %42
  %44 = icmp eq i64 %43, 0
  %45 = and i64 %9, %38
  %46 = icmp eq i64 %45, 0
  %47 = lshr i64 %6, %41
  %48 = trunc i64 %47 to i32
  %49 = and i32 %48, 1
  %50 = or disjoint i32 %49, 2
  %51 = select i1 %46, i32 %49, i32 %50
  %52 = or disjoint i32 %51, 4
  %53 = select i1 %44, i32 %51, i32 %52
  %54 = or disjoint i32 %53, 8
  %55 = select i1 %40, i32 %53, i32 %54
  %56 = or i32 %28, %55
  %57 = or i32 %56, %36
  %58 = getelementptr inbounds [8 x i8], ptr @rind, i64 %7
  %59 = load double, ptr %58, align 8, !tbaa !33
  %60 = fmul double %59, 4.000000e+00
  %61 = fptosi double %60 to i32
  %62 = tail call i32 @llvm.smin.i32(i32 %61, i32 3)
  %63 = getelementptr inbounds [8 x i8], ptr @rode, i64 %7
  %64 = load double, ptr %63, align 8, !tbaa !33
  %65 = fmul double %64, 4.000000e+00
  %66 = fptosi double %65 to i32
  %67 = tail call i32 @llvm.smin.i32(i32 %66, i32 3)
  %68 = shl i32 %62, 8
  %69 = or i32 %57, %68
  %70 = shl i32 %67, 10
  %71 = or i32 %69, %70
  ret i32 %71
}

; Function Attrs: mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite, errnomem: write)
declare noalias noundef ptr @malloc(i64 noundef) local_unnamed_addr #6

; Function Attrs: nofree
declare void @qsort(ptr noundef, i64 noundef, i64 noundef, ptr noundef captures(none)) local_unnamed_addr #7

; Function Attrs: mustprogress nofree norecurse nosync nounwind sspstrong willreturn memory(argmem: read) uwtable
define internal i32 @cmp(ptr nofree noundef readonly captures(none) %0, ptr nofree noundef readonly captures(none) %1) #8 {
  %3 = load i32, ptr %0, align 4, !tbaa !17
  %4 = load i32, ptr %1, align 4, !tbaa !17
  %5 = sub nsw i32 %4, %3
  ret i32 %5
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(errnomem: write)
declare double @log2(double noundef) local_unnamed_addr #9

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #10

; Function Attrs: nofree nounwind
declare noundef i32 @printf(ptr noundef readonly captures(none), ...) local_unnamed_addr #11

; Function Attrs: mustprogress nounwind willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite)
declare void @free(ptr allocptr noundef captures(none)) local_unnamed_addr #12

; Function Attrs: nofree nounwind
declare noalias noundef ptr @fopen(ptr noundef readonly captures(none), ptr noundef readonly captures(none)) local_unnamed_addr #11

; Function Attrs: nofree nounwind
declare noundef i32 @fprintf(ptr noundef captures(none), ptr noundef readonly captures(none), ...) local_unnamed_addr #11

; Function Attrs: nofree nounwind
declare noundef i32 @fclose(ptr noundef captures(none)) local_unnamed_addr #11

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.cttz.i64(i64, i1 immarg) #13

; Function Attrs: nofree nounwind
declare noundef i32 @puts(ptr noundef readonly captures(none)) local_unnamed_addr #14

; Function Attrs: nofree nounwind
declare noundef i64 @fwrite(ptr noundef readonly captures(none), i64 noundef, i64 noundef, ptr noundef captures(none)) local_unnamed_addr #14

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.smin.i32(i32, i32) #15

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.vector.reduce.add.v4i32(<4 x i32>) #15

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <2 x i64> @llvm.ctpop.v2i64(<2 x i64>) #15

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.vector.reduce.add.v2i32(<2 x i32>) #15

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: read)
declare ptr @llvm.load.relative.i64(ptr, i64) #16

attributes #0 = { nounwind sspstrong uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #3 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #4 = { nofree norecurse nosync nounwind sspstrong memory(readwrite, argmem: none, inaccessiblemem: none, target_mem: none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { mustprogress nofree norecurse nosync nounwind sspstrong willreturn memory(read, argmem: none, inaccessiblemem: none, target_mem: none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #6 = { mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite, errnomem: write) "alloc-family"="malloc" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #7 = { nofree "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #8 = { mustprogress nofree norecurse nosync nounwind sspstrong willreturn memory(argmem: read) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #9 = { mustprogress nocallback nofree nosync nounwind willreturn memory(errnomem: write) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #10 = { mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #11 = { nofree nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #12 = { mustprogress nounwind willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite) "alloc-family"="malloc" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #13 = { mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #14 = { nofree nounwind }
attributes #15 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #16 = { nocallback nofree nosync nounwind willreturn memory(argmem: read) }
attributes #17 = { nounwind willreturn memory(read) }
attributes #18 = { nounwind }
attributes #19 = { nounwind allocsize(0) }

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
!14 = distinct !{!14, !15}
!15 = !{!"llvm.loop.mustprogress"}
!16 = distinct !{!16, !15}
!17 = !{!6, !6, i64 0}
!18 = distinct !{!18, !15}
!19 = distinct !{!19, !15}
!20 = distinct !{!20, !15, !21, !22}
!21 = !{!"llvm.loop.isvectorized", i32 1}
!22 = !{!"llvm.loop.unroll.runtime.disable"}
!23 = distinct !{!23, !15}
!24 = distinct !{!24, !15}
!25 = distinct !{!25, !15}
!26 = distinct !{!26, !15}
!27 = distinct !{!27, !15}
!28 = distinct !{!28, !15}
!29 = distinct !{!29, !15}
!30 = distinct !{!30, !15}
!31 = distinct !{!31, !15}
!32 = distinct !{!32, !15}
!33 = !{!34, !34, i64 0}
!34 = !{!"double", !7, i64 0}
!35 = distinct !{!35, !15, !21, !22}
!36 = distinct !{!36, !15}
!37 = distinct !{!37, !15}
!38 = distinct !{!38, !15}
!39 = distinct !{!39, !15}
!40 = distinct !{!40, !15}
!41 = distinct !{!41, !15}
!42 = distinct !{!42, !15}
!43 = distinct !{!43, !15}
!44 = distinct !{!44, !15}
!45 = distinct !{!45, !15, !21}
!46 = distinct !{!46, !15}
