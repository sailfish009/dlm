; ModuleID = 'src/tree_diag.c'
source_filename = "src/tree_diag.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@.str = private unnamed_addr constant [7 x i8] c"--emit\00", align 1
@.str.1 = private unnamed_addr constant [6 x i8] c"chain\00", align 1
@.str.2 = private unnamed_addr constant [5 x i8] c"tree\00", align 1
@.str.3 = private unnamed_addr constant [5 x i8] c"grid\00", align 1
@.str.4 = private unnamed_addr constant [8 x i8] c"randdag\00", align 1
@__const.main.dn.rel = private unnamed_addr constant [4 x i32] [i32 trunc (i64 sub (i64 ptrtoint (ptr @.str.1 to i64), i64 ptrtoint (ptr @__const.main.dn.rel to i64)) to i32), i32 trunc (i64 sub (i64 ptrtoint (ptr @.str.2 to i64), i64 ptrtoint (ptr @__const.main.dn.rel to i64)) to i32), i32 trunc (i64 sub (i64 ptrtoint (ptr @.str.3 to i64), i64 ptrtoint (ptr @__const.main.dn.rel to i64)) to i32), i32 trunc (i64 sub (i64 ptrtoint (ptr @.str.4 to i64), i64 ptrtoint (ptr @__const.main.dn.rel to i64)) to i32)], align 4
@desc = internal unnamed_addr global [24 x i64] zeroinitializer, align 16
@dist = internal unnamed_addr global [24 x [24 x i32]] zeroinitializer, align 16
@adj2 = internal unnamed_addr global [24 x i64] zeroinitializer, align 16
@adj = internal unnamed_addr global [24 x i64] zeroinitializer, align 16
@rind = internal unnamed_addr global [24 x double] zeroinitializer, align 16
@rode = internal unnamed_addr global [24 x double] zeroinitializer, align 16
@.str.5 = private unnamed_addr constant [86 x i8] c"DIAG %s goals=%d 2hop_hit=%.3f edge_hit=%.3f cv=%.3f splits=%.1f corr_rank_cost=%.3f\0A\00", align 1
@.str.7 = private unnamed_addr constant [2 x i8] c"w\00", align 1
@.str.8 = private unnamed_addr constant [90 x i8] c";; \EC\9E\90\EB\8F\99 \EC\83\9D\EC\84\B1: tree_diag.c --emit\0A(define sc-n %d)\0A(define sc-L %d)\0A(define sc-eps 0)\0A\00", align 1
@.str.9 = private unnamed_addr constant [23 x i8] c"(define sc-edges (list\00", align 1
@.str.10 = private unnamed_addr constant [14 x i8] c" (list %d %d)\00", align 1
@.str.11 = private unnamed_addr constant [44 x i8] c"))\0A(define sc-S (list))\0A(define dg-qs (list\00", align 1
@.str.12 = private unnamed_addr constant [17 x i8] c" (list %d %d %d)\00", align 1
@.str.13 = private unnamed_addr constant [4 x i8] c"))\0A\00", align 1
@anc = internal unnamed_addr global [24 x i64] zeroinitializer, align 16
@indeg = internal unnamed_addr global [24 x double] zeroinitializer, align 16
@odeg = internal unnamed_addr global [24 x double] zeroinitializer, align 16
@memo = internal unnamed_addr global [4032 x i8] zeroinitializer, align 16
@expcnt = internal unnamed_addr global i32 0, align 4
@str = private unnamed_addr constant [13 x i8] c"DIAG-SUMMARY\00", align 1
@str.15 = private unnamed_addr constant [10 x i8] c"DIAG-EMIT\00", align 1

; Function Attrs: nofree nounwind sspstrong uwtable
define dso_local noundef i32 @main(i32 noundef %0, ptr nofree noundef readonly captures(none) %1) local_unnamed_addr #0 {
  %3 = alloca [4096 x double], align 16
  %4 = alloca [4096 x double], align 16
  %5 = alloca [24 x i32], align 16
  %6 = alloca [24 x double], align 16
  %7 = icmp sgt i32 %0, 2
  br i1 %7, label %9, label %8

8:                                                ; preds = %9, %2
  br label %160

9:                                                ; preds = %2
  %10 = getelementptr inbounds nuw i8, ptr %1, i64 8
  %11 = load ptr, ptr %10, align 8, !tbaa !9
  %12 = tail call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %11, ptr noundef nonnull dereferenceable(7) @.str) #14
  %13 = icmp eq i32 %12, 0
  br i1 %13, label %14, label %8

14:                                               ; preds = %9
  %15 = getelementptr inbounds nuw i8, ptr %1, i64 16
  %16 = load ptr, ptr %15, align 8, !tbaa !9
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(192) @adj, i8 0, i64 192, i1 false)
  br label %51

17:                                               ; preds = %76, %51
  %18 = phi i64 [ %54, %51 ], [ %67, %76 ]
  %19 = add nuw nsw i64 %53, 1
  %20 = icmp eq i64 %55, 24
  br i1 %20, label %21, label %51, !llvm.loop !12

21:                                               ; preds = %17
  %22 = load <2 x i64>, ptr @adj, align 16, !tbaa !14
  %23 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 16), align 16, !tbaa !14
  %24 = or <2 x i64> %22, <i64 2, i64 4>
  %25 = or <2 x i64> %23, <i64 8, i64 16>
  store <2 x i64> %24, ptr @adj, align 16, !tbaa !14
  store <2 x i64> %25, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 16), align 16, !tbaa !14
  %26 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 32), align 16, !tbaa !14
  %27 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 48), align 16, !tbaa !14
  %28 = or <2 x i64> %26, <i64 32, i64 64>
  %29 = or <2 x i64> %27, <i64 128, i64 256>
  store <2 x i64> %28, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 32), align 16, !tbaa !14
  store <2 x i64> %29, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 48), align 16, !tbaa !14
  %30 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 64), align 16, !tbaa !14
  %31 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 80), align 16, !tbaa !14
  %32 = or <2 x i64> %30, <i64 512, i64 1024>
  %33 = or <2 x i64> %31, <i64 2048, i64 4096>
  store <2 x i64> %32, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 64), align 16, !tbaa !14
  store <2 x i64> %33, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 80), align 16, !tbaa !14
  %34 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 96), align 16, !tbaa !14
  %35 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 112), align 16, !tbaa !14
  %36 = or <2 x i64> %34, <i64 8192, i64 16384>
  %37 = or <2 x i64> %35, <i64 32768, i64 65536>
  store <2 x i64> %36, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 96), align 16, !tbaa !14
  store <2 x i64> %37, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 112), align 16, !tbaa !14
  %38 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 128), align 16, !tbaa !14
  %39 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 144), align 16, !tbaa !14
  %40 = or <2 x i64> %38, <i64 131072, i64 262144>
  %41 = or <2 x i64> %39, <i64 524288, i64 1048576>
  store <2 x i64> %40, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 128), align 16, !tbaa !14
  store <2 x i64> %41, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 144), align 16, !tbaa !14
  %42 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 160), align 16, !tbaa !14
  %43 = or i64 %42, 2097152
  store i64 %43, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 160), align 16, !tbaa !14
  %44 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 168), align 8, !tbaa !14
  %45 = or i64 %44, 4194304
  store i64 %45, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 168), align 8, !tbaa !14
  %46 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 176), align 16, !tbaa !14
  %47 = or i64 %46, 8388608
  store i64 %47, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 176), align 16, !tbaa !14
  tail call fastcc void @prep()
  %48 = tail call noalias ptr @fopen(ptr noundef readonly %16, ptr noundef nonnull @.str.7)
  %49 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %48, ptr noundef nonnull @.str.8, i32 noundef 24, i32 noundef 24) #15
  %50 = tail call i64 @fwrite(ptr nonnull @.str.9, i64 22, i64 1, ptr %48)
  br label %79

51:                                               ; preds = %17, %14
  %52 = phi i64 [ 0, %14 ], [ %55, %17 ]
  %53 = phi i64 [ 1, %14 ], [ %19, %17 ]
  %54 = phi i64 [ 88172645463325252, %14 ], [ %18, %17 ]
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
  %74 = load i64, ptr %58, align 8, !tbaa !14
  %75 = or i64 %74, %73
  store i64 %75, ptr %58, align 8, !tbaa !14
  br label %76

76:                                               ; preds = %72, %59
  %77 = add nuw nsw i64 %60, 1
  %78 = icmp eq i64 %77, 24
  br i1 %78, label %17, label %59, !llvm.loop !16

79:                                               ; preds = %85, %21
  %80 = phi i64 [ 0, %21 ], [ %86, %85 ]
  %81 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %80
  %82 = trunc nuw nsw i64 %80 to i32
  br label %88

83:                                               ; preds = %85
  %84 = tail call i64 @fwrite(ptr nonnull @.str.11, i64 43, i64 1, ptr %48)
  br label %100

85:                                               ; preds = %97
  %86 = add nuw nsw i64 %80, 1
  %87 = icmp eq i64 %86, 24
  br i1 %87, label %83, label %79, !llvm.loop !17

88:                                               ; preds = %97, %79
  %89 = phi i64 [ 0, %79 ], [ %98, %97 ]
  %90 = load i64, ptr %81, align 8, !tbaa !14
  %91 = shl nuw nsw i64 1, %89
  %92 = and i64 %90, %91
  %93 = icmp eq i64 %92, 0
  br i1 %93, label %97, label %94

94:                                               ; preds = %88
  %95 = trunc nuw nsw i64 %89 to i32
  %96 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %48, ptr noundef nonnull @.str.10, i32 noundef %82, i32 noundef %95) #15
  br label %97

97:                                               ; preds = %94, %88
  %98 = add nuw nsw i64 %89, 1
  %99 = icmp eq i64 %98, 24
  br i1 %99, label %85, label %88, !llvm.loop !18

100:                                              ; preds = %110, %83
  %101 = phi i64 [ 0, %83 ], [ %111, %110 ]
  %102 = phi i32 [ 0, %83 ], [ %152, %110 ]
  %103 = getelementptr inbounds nuw [8 x i8], ptr @desc, i64 %101
  %104 = load i64, ptr %103, align 8, !tbaa !14
  %105 = shl nuw nsw i64 1, %101
  %106 = xor i64 %105, -1
  %107 = and i64 %104, %106
  %108 = getelementptr inbounds nuw [96 x i8], ptr @dist, i64 %101
  %109 = trunc nuw nsw i64 %101 to i32
  br label %114

110:                                              ; preds = %151
  %111 = add nuw nsw i64 %101, 1
  %112 = icmp samesign ult i64 %101, 23
  %113 = select i1 %112, i1 %155, i1 false
  br i1 %113, label %100, label %157, !llvm.loop !19

114:                                              ; preds = %151, %100
  %115 = phi i64 [ 0, %100 ], [ %153, %151 ]
  %116 = phi i32 [ %102, %100 ], [ %152, %151 ]
  %117 = shl nuw nsw i64 1, %115
  %118 = and i64 %107, %117
  %119 = icmp eq i64 %118, 0
  br i1 %119, label %151, label %120

120:                                              ; preds = %114
  %121 = getelementptr inbounds nuw [4 x i8], ptr @dist, i64 %115
  %122 = getelementptr inbounds nuw [4 x i8], ptr %108, i64 %115
  br label %127

123:                                              ; preds = %147
  %124 = trunc nuw nsw i64 %115 to i32
  %125 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %48, ptr noundef nonnull @.str.12, i32 noundef %109, i32 noundef %124, i32 noundef %148) #15
  %126 = add nsw i32 %116, 1
  br label %151

127:                                              ; preds = %147, %120
  %128 = phi i64 [ 0, %120 ], [ %149, %147 ]
  %129 = phi i32 [ 0, %120 ], [ %148, %147 ]
  %130 = icmp eq i64 %128, %101
  %131 = icmp eq i64 %128, %115
  %132 = or i1 %130, %131
  br i1 %132, label %147, label %133

133:                                              ; preds = %127
  %134 = getelementptr inbounds nuw [4 x i8], ptr %108, i64 %128
  %135 = load i32, ptr %134, align 4, !tbaa !20
  %136 = getelementptr inbounds nuw [96 x i8], ptr %121, i64 %128
  %137 = load i32, ptr %136, align 4, !tbaa !20
  %138 = icmp slt i32 %135, 1000
  %139 = icmp slt i32 %137, 1000
  %140 = select i1 %138, i1 %139, i1 false
  br i1 %140, label %141, label %147

141:                                              ; preds = %133
  %142 = add nsw i32 %137, %135
  %143 = load i32, ptr %122, align 4, !tbaa !20
  %144 = icmp eq i32 %142, %143
  %145 = zext i1 %144 to i32
  %146 = add nsw i32 %129, %145
  br label %147

147:                                              ; preds = %141, %133, %127
  %148 = phi i32 [ %129, %127 ], [ %129, %133 ], [ %146, %141 ]
  %149 = add nuw nsw i64 %128, 1
  %150 = icmp eq i64 %149, 24
  br i1 %150, label %123, label %127, !llvm.loop !21

151:                                              ; preds = %123, %114
  %152 = phi i32 [ %126, %123 ], [ %116, %114 ]
  %153 = add nuw nsw i64 %115, 1
  %154 = icmp samesign ult i64 %115, 23
  %155 = icmp slt i32 %152, 20
  %156 = select i1 %154, i1 %155, i1 false
  br i1 %156, label %114, label %110, !llvm.loop !22

157:                                              ; preds = %110
  %158 = tail call i64 @fwrite(ptr nonnull @.str.13, i64 3, i64 1, ptr %48)
  %159 = tail call i32 @fclose(ptr noundef %48)
  br label %811

160:                                              ; preds = %8, %794
  %161 = phi i64 [ %809, %794 ], [ 0, %8 ]
  call void @llvm.lifetime.start.p0(ptr nonnull %3) #15
  call void @llvm.lifetime.start.p0(ptr nonnull %4) #15
  %162 = trunc nuw nsw i64 %161 to i32
  br label %165

163:                                              ; preds = %337
  %164 = icmp sgt i32 %657, 2
  br i1 %164, label %663, label %794

165:                                              ; preds = %160, %337
  %166 = phi i64 [ 0, %160 ], [ %338, %337 ]
  %167 = phi i32 [ 0, %160 ], [ %658, %337 ]
  %168 = phi i32 [ 0, %160 ], [ %657, %337 ]
  %169 = phi <2 x double> [ zeroinitializer, %160 ], [ %659, %337 ]
  %170 = phi <2 x double> [ zeroinitializer, %160 ], [ %660, %337 ]
  %171 = mul nuw nsw i64 %166, 37
  %172 = add nuw nsw i64 %171, 88172645463325352
  switch i32 %162, label %275 [
    i32 0, label %173
    i32 1, label %250
    i32 2, label %274
  ]

173:                                              ; preds = %165
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(192) @adj, i8 0, i64 192, i1 false)
  %174 = load <2 x i64>, ptr @adj, align 16, !tbaa !14
  %175 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 16), align 16, !tbaa !14
  %176 = or <2 x i64> %174, <i64 2, i64 4>
  %177 = or <2 x i64> %175, <i64 8, i64 16>
  store <2 x i64> %176, ptr @adj, align 16, !tbaa !14
  store <2 x i64> %177, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 16), align 16, !tbaa !14
  %178 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 32), align 16, !tbaa !14
  %179 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 48), align 16, !tbaa !14
  %180 = or <2 x i64> %178, <i64 32, i64 64>
  %181 = or <2 x i64> %179, <i64 128, i64 256>
  store <2 x i64> %180, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 32), align 16, !tbaa !14
  store <2 x i64> %181, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 48), align 16, !tbaa !14
  %182 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 64), align 16, !tbaa !14
  %183 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 80), align 16, !tbaa !14
  %184 = or <2 x i64> %182, <i64 512, i64 1024>
  %185 = or <2 x i64> %183, <i64 2048, i64 4096>
  store <2 x i64> %184, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 64), align 16, !tbaa !14
  store <2 x i64> %185, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 80), align 16, !tbaa !14
  %186 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 96), align 16, !tbaa !14
  %187 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 112), align 16, !tbaa !14
  %188 = or <2 x i64> %186, <i64 8192, i64 16384>
  %189 = or <2 x i64> %187, <i64 32768, i64 65536>
  store <2 x i64> %188, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 96), align 16, !tbaa !14
  store <2 x i64> %189, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 112), align 16, !tbaa !14
  %190 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 128), align 16, !tbaa !14
  %191 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 144), align 16, !tbaa !14
  %192 = or <2 x i64> %190, <i64 131072, i64 262144>
  %193 = or <2 x i64> %191, <i64 524288, i64 1048576>
  store <2 x i64> %192, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 128), align 16, !tbaa !14
  store <2 x i64> %193, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 144), align 16, !tbaa !14
  %194 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 160), align 16, !tbaa !14
  %195 = or i64 %194, 2097152
  store i64 %195, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 160), align 16, !tbaa !14
  %196 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 168), align 8, !tbaa !14
  %197 = or i64 %196, 4194304
  store i64 %197, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 168), align 8, !tbaa !14
  %198 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 176), align 16, !tbaa !14
  %199 = or i64 %198, 8388608
  store i64 %199, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 176), align 16, !tbaa !14
  br label %200

200:                                              ; preds = %173, %220
  %201 = phi i64 [ %222, %220 ], [ 0, %173 ]
  %202 = phi i64 [ %221, %220 ], [ %172, %173 ]
  %203 = icmp samesign ult i64 %201, 21
  br i1 %203, label %204, label %220

204:                                              ; preds = %200
  %205 = shl i64 %202, 13
  %206 = xor i64 %205, %202
  %207 = lshr i64 %206, 7
  %208 = xor i64 %207, %206
  %209 = shl i64 %208, 17
  %210 = xor i64 %209, %208
  %211 = lshr i64 %210, 11
  %212 = uitofp nneg i64 %211 to double
  %213 = fmul nnan double %212, f0x3CA0000000000000
  %214 = fcmp olt double %213, 5.000000e-01
  br i1 %214, label %215, label %220

215:                                              ; preds = %204
  %216 = shl nuw nsw i64 8, %201
  %217 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %201
  %218 = load i64, ptr %217, align 8, !tbaa !14
  %219 = or i64 %218, %216
  store i64 %219, ptr %217, align 8, !tbaa !14
  br label %220

220:                                              ; preds = %215, %204, %200
  %221 = phi i64 [ %202, %200 ], [ %210, %204 ], [ %210, %215 ]
  %222 = add nuw nsw i64 %201, 1
  %223 = icmp eq i64 %222, 24
  br i1 %223, label %224, label %200, !llvm.loop !23

224:                                              ; preds = %220, %245
  %225 = phi i64 [ %246, %245 ], [ %221, %220 ]
  %226 = phi i64 [ %248, %245 ], [ 0, %220 ]
  %227 = phi i64 [ %247, %245 ], [ %221, %220 ]
  %228 = icmp samesign ult i64 %226, 19
  br i1 %228, label %229, label %245

229:                                              ; preds = %224
  %230 = shl i64 %227, 13
  %231 = xor i64 %230, %227
  %232 = lshr i64 %231, 7
  %233 = xor i64 %232, %231
  %234 = shl i64 %233, 17
  %235 = xor i64 %234, %233
  %236 = lshr i64 %235, 11
  %237 = uitofp nneg i64 %236 to double
  %238 = fmul nnan double %237, f0x3CA0000000000000
  %239 = fcmp olt double %238, 5.000000e-01
  br i1 %239, label %240, label %245

240:                                              ; preds = %229
  %241 = shl nuw nsw i64 32, %226
  %242 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %226
  %243 = load i64, ptr %242, align 8, !tbaa !14
  %244 = or i64 %243, %241
  store i64 %244, ptr %242, align 8, !tbaa !14
  br label %245

245:                                              ; preds = %240, %229, %224
  %246 = phi i64 [ %225, %224 ], [ %235, %229 ], [ %235, %240 ]
  %247 = phi i64 [ %227, %224 ], [ %235, %229 ], [ %235, %240 ]
  %248 = add nuw nsw i64 %226, 1
  %249 = icmp eq i64 %248, 24
  br i1 %249, label %335, label %224, !llvm.loop !24

250:                                              ; preds = %165
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(192) @adj, i8 0, i64 192, i1 false)
  br label %251

251:                                              ; preds = %251, %250
  %252 = phi i64 [ 1, %250 ], [ %272, %251 ]
  %253 = phi i64 [ %172, %250 ], [ %259, %251 ]
  %254 = shl i64 %253, 13
  %255 = xor i64 %254, %253
  %256 = lshr i64 %255, 7
  %257 = xor i64 %256, %255
  %258 = shl i64 %257, 17
  %259 = xor i64 %258, %257
  %260 = lshr i64 %259, 11
  %261 = uitofp nneg i64 %260 to double
  %262 = fmul nnan double %261, f0x3CA0000000000000
  %263 = trunc nuw nsw i64 %252 to i32
  %264 = uitofp nneg i32 %263 to double
  %265 = fmul double %262, %264
  %266 = fptosi double %265 to i32
  %267 = shl nuw nsw i64 1, %252
  %268 = sext i32 %266 to i64
  %269 = getelementptr inbounds [8 x i8], ptr @adj, i64 %268
  %270 = load i64, ptr %269, align 8, !tbaa !14
  %271 = or i64 %270, %267
  store i64 %271, ptr %269, align 8, !tbaa !14
  %272 = add nuw nsw i64 %252, 1
  %273 = icmp eq i64 %272, 24
  br i1 %273, label %335, label %251, !llvm.loop !25

274:                                              ; preds = %165
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(16) getelementptr inbounds nuw (i8, ptr @adj, i64 176), i8 0, i64 16, i1 false)
  store i64 66, ptr @adj, align 16, !tbaa !14
  store i64 132, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 8), align 8, !tbaa !14
  store i64 264, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 16), align 16, !tbaa !14
  store i64 528, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 24), align 8, !tbaa !14
  store i64 1056, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 32), align 16, !tbaa !14
  store i64 2048, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 40), align 8, !tbaa !14
  store i64 4224, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 48), align 16, !tbaa !14
  store i64 8448, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 56), align 8, !tbaa !14
  store i64 16896, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 64), align 16, !tbaa !14
  store i64 33792, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 72), align 8, !tbaa !14
  store i64 67584, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 80), align 16, !tbaa !14
  store i64 131072, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 88), align 8, !tbaa !14
  store i64 270336, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 96), align 16, !tbaa !14
  store i64 540672, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 104), align 8, !tbaa !14
  store i64 1081344, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 112), align 16, !tbaa !14
  store i64 2162688, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 120), align 8, !tbaa !14
  store i64 4325376, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 128), align 16, !tbaa !14
  store i64 8388608, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 136), align 8, !tbaa !14
  store i64 524288, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 144), align 16, !tbaa !14
  store i64 1048576, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 152), align 8, !tbaa !14
  store i64 2097152, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 160), align 16, !tbaa !14
  store i64 4194304, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 168), align 8, !tbaa !14
  store i64 8388608, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 176), align 16, !tbaa !14
  br label %335

275:                                              ; preds = %165
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(192) @adj, i8 0, i64 192, i1 false)
  br label %307

276:                                              ; preds = %332, %307
  %277 = phi i64 [ %310, %307 ], [ %323, %332 ]
  %278 = add nuw nsw i64 %309, 1
  %279 = icmp eq i64 %311, 24
  br i1 %279, label %280, label %307, !llvm.loop !12

280:                                              ; preds = %276
  %281 = load <2 x i64>, ptr @adj, align 16, !tbaa !14
  %282 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 16), align 16, !tbaa !14
  %283 = or <2 x i64> %281, <i64 2, i64 4>
  %284 = or <2 x i64> %282, <i64 8, i64 16>
  store <2 x i64> %283, ptr @adj, align 16, !tbaa !14
  store <2 x i64> %284, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 16), align 16, !tbaa !14
  %285 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 32), align 16, !tbaa !14
  %286 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 48), align 16, !tbaa !14
  %287 = or <2 x i64> %285, <i64 32, i64 64>
  %288 = or <2 x i64> %286, <i64 128, i64 256>
  store <2 x i64> %287, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 32), align 16, !tbaa !14
  store <2 x i64> %288, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 48), align 16, !tbaa !14
  %289 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 64), align 16, !tbaa !14
  %290 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 80), align 16, !tbaa !14
  %291 = or <2 x i64> %289, <i64 512, i64 1024>
  %292 = or <2 x i64> %290, <i64 2048, i64 4096>
  store <2 x i64> %291, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 64), align 16, !tbaa !14
  store <2 x i64> %292, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 80), align 16, !tbaa !14
  %293 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 96), align 16, !tbaa !14
  %294 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 112), align 16, !tbaa !14
  %295 = or <2 x i64> %293, <i64 8192, i64 16384>
  %296 = or <2 x i64> %294, <i64 32768, i64 65536>
  store <2 x i64> %295, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 96), align 16, !tbaa !14
  store <2 x i64> %296, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 112), align 16, !tbaa !14
  %297 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 128), align 16, !tbaa !14
  %298 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 144), align 16, !tbaa !14
  %299 = or <2 x i64> %297, <i64 131072, i64 262144>
  %300 = or <2 x i64> %298, <i64 524288, i64 1048576>
  store <2 x i64> %299, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 128), align 16, !tbaa !14
  store <2 x i64> %300, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 144), align 16, !tbaa !14
  %301 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 160), align 16, !tbaa !14
  %302 = or i64 %301, 2097152
  store i64 %302, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 160), align 16, !tbaa !14
  %303 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 168), align 8, !tbaa !14
  %304 = or i64 %303, 4194304
  store i64 %304, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 168), align 8, !tbaa !14
  %305 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 176), align 16, !tbaa !14
  %306 = or i64 %305, 8388608
  store i64 %306, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 176), align 16, !tbaa !14
  br label %335

307:                                              ; preds = %276, %275
  %308 = phi i64 [ 0, %275 ], [ %311, %276 ]
  %309 = phi i64 [ 1, %275 ], [ %278, %276 ]
  %310 = phi i64 [ %172, %275 ], [ %277, %276 ]
  %311 = add nuw nsw i64 %308, 1
  %312 = icmp samesign ult i64 %308, 23
  br i1 %312, label %313, label %276

313:                                              ; preds = %307
  %314 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %308
  br label %315

315:                                              ; preds = %332, %313
  %316 = phi i64 [ %309, %313 ], [ %333, %332 ]
  %317 = phi i64 [ %310, %313 ], [ %323, %332 ]
  %318 = shl i64 %317, 13
  %319 = xor i64 %318, %317
  %320 = lshr i64 %319, 7
  %321 = xor i64 %320, %319
  %322 = shl i64 %321, 17
  %323 = xor i64 %322, %321
  %324 = lshr i64 %323, 11
  %325 = uitofp nneg i64 %324 to double
  %326 = fmul nnan double %325, f0x3CA0000000000000
  %327 = fcmp olt double %326, 1.800000e-01
  br i1 %327, label %328, label %332

328:                                              ; preds = %315
  %329 = shl nuw nsw i64 1, %316
  %330 = load i64, ptr %314, align 8, !tbaa !14
  %331 = or i64 %330, %329
  store i64 %331, ptr %314, align 8, !tbaa !14
  br label %332

332:                                              ; preds = %328, %315
  %333 = add nuw nsw i64 %316, 1
  %334 = icmp eq i64 %333, 24
  br i1 %334, label %276, label %315, !llvm.loop !16

335:                                              ; preds = %251, %245, %280, %274
  %336 = phi i64 [ %246, %245 ], [ %172, %274 ], [ %277, %280 ], [ %259, %251 ]
  tail call fastcc void @prep()
  br label %340

337:                                              ; preds = %655
  %338 = add nuw nsw i64 %166, 1
  %339 = icmp eq i64 %338, 5
  br i1 %339, label %163, label %165, !llvm.loop !26

340:                                              ; preds = %335, %655
  %341 = phi i32 [ %167, %335 ], [ %658, %655 ]
  %342 = phi i32 [ %168, %335 ], [ %657, %655 ]
  %343 = phi i32 [ 0, %335 ], [ %661, %655 ]
  %344 = phi i64 [ %336, %335 ], [ %656, %655 ]
  %345 = phi <2 x double> [ %169, %335 ], [ %659, %655 ]
  %346 = phi <2 x double> [ %170, %335 ], [ %660, %655 ]
  %347 = shl i64 %344, 13
  %348 = xor i64 %347, %344
  %349 = lshr i64 %348, 7
  %350 = xor i64 %349, %348
  %351 = shl i64 %350, 17
  %352 = xor i64 %351, %350
  %353 = lshr i64 %352, 11
  %354 = uitofp nneg i64 %353 to double
  %355 = fmul nnan double %354, f0x3CA0000000000000
  %356 = fmul nnan double %355, 2.400000e+01
  %357 = fptosi double %356 to i32
  %358 = sext i32 %357 to i64
  %359 = getelementptr inbounds [8 x i8], ptr @desc, i64 %358
  %360 = load i64, ptr %359, align 8, !tbaa !14
  %361 = zext i32 %357 to i64
  %362 = shl nuw i64 1, %361
  %363 = xor i64 %362, -1
  %364 = and i64 %360, %363
  call void @llvm.lifetime.start.p0(ptr nonnull %5) #15
  br label %367

365:                                              ; preds = %389
  %366 = icmp eq i32 %390, 0
  br i1 %366, label %655, label %393

367:                                              ; preds = %389, %340
  %368 = phi i64 [ 0, %340 ], [ %391, %389 ]
  %369 = phi i32 [ 0, %340 ], [ %390, %389 ]
  %370 = shl nuw nsw i64 1, %368
  %371 = and i64 %364, %370
  %372 = icmp eq i64 %371, 0
  br i1 %372, label %378, label %373

373:                                              ; preds = %367
  %374 = add nsw i32 %369, 1
  %375 = sext i32 %369 to i64
  %376 = getelementptr inbounds [4 x i8], ptr %5, i64 %375
  %377 = trunc nuw nsw i64 %368 to i32
  store i32 %377, ptr %376, align 4, !tbaa !20
  br label %378

378:                                              ; preds = %367, %373
  %379 = phi i32 [ %374, %373 ], [ %369, %367 ]
  %380 = shl nuw nsw i64 2, %368
  %381 = and i64 %364, %380
  %382 = icmp eq i64 %381, 0
  br i1 %382, label %389, label %383

383:                                              ; preds = %378
  %384 = add nsw i32 %379, 1
  %385 = sext i32 %379 to i64
  %386 = getelementptr inbounds [4 x i8], ptr %5, i64 %385
  %387 = trunc i64 %368 to i32
  %388 = or disjoint i32 %387, 1
  store i32 %388, ptr %386, align 4, !tbaa !20
  br label %389

389:                                              ; preds = %383, %378
  %390 = phi i32 [ %384, %383 ], [ %379, %378 ]
  %391 = add nuw nsw i64 %368, 2
  %392 = icmp eq i64 %391, 24
  br i1 %392, label %365, label %367, !llvm.loop !27

393:                                              ; preds = %365
  %394 = shl i64 %352, 13
  %395 = xor i64 %394, %352
  %396 = lshr i64 %395, 7
  %397 = xor i64 %396, %395
  %398 = shl i64 %397, 17
  %399 = xor i64 %398, %397
  %400 = lshr i64 %399, 11
  %401 = uitofp nneg i64 %400 to double
  %402 = fmul nnan double %401, f0x3CA0000000000000
  %403 = sitofp i32 %390 to double
  %404 = fmul double %402, %403
  %405 = fptosi double %404 to i32
  %406 = sext i32 %405 to i64
  %407 = getelementptr inbounds [4 x i8], ptr %5, i64 %406
  %408 = load i32, ptr %407, align 4, !tbaa !20
  %409 = getelementptr inbounds [96 x i8], ptr @dist, i64 %358
  %410 = sext i32 %408 to i64
  %411 = getelementptr inbounds [4 x i8], ptr %409, i64 %410
  %412 = load i32, ptr %411, align 4, !tbaa !20
  %413 = icmp sgt i32 %412, 999
  br i1 %413, label %655, label %414

414:                                              ; preds = %393
  call void @llvm.lifetime.start.p0(ptr nonnull %6) #15
  %415 = getelementptr [4 x i8], ptr @dist, i64 %410
  %416 = getelementptr inbounds [8 x i8], ptr @adj2, i64 %358
  %417 = zext i32 %408 to i64
  %418 = shl nuw i64 1, %417
  %419 = getelementptr inbounds [8 x i8], ptr @adj, i64 %358
  br label %428

420:                                              ; preds = %481
  %421 = icmp slt i32 %482, 2
  br i1 %421, label %650, label %422

422:                                              ; preds = %420
  %423 = zext nneg i32 %482 to i64
  %424 = and i64 %423, 7
  %425 = icmp ult i32 %482, 8
  br i1 %425, label %489, label %426

426:                                              ; preds = %422
  %427 = and i64 %423, 2147483640
  br label %511

428:                                              ; preds = %414, %481
  %429 = phi i64 [ 0, %414 ], [ %485, %481 ]
  %430 = phi i32 [ 0, %414 ], [ %484, %481 ]
  %431 = phi i32 [ 0, %414 ], [ %483, %481 ]
  %432 = phi i32 [ 0, %414 ], [ %482, %481 ]
  %433 = icmp eq i64 %429, %361
  %434 = icmp eq i64 %429, %417
  %435 = or i1 %433, %434
  br i1 %435, label %481, label %436

436:                                              ; preds = %428
  %437 = getelementptr inbounds nuw [4 x i8], ptr %409, i64 %429
  %438 = load i32, ptr %437, align 4, !tbaa !20
  %439 = getelementptr [96 x i8], ptr %415, i64 %429
  %440 = load i32, ptr %439, align 4, !tbaa !20
  %441 = icmp sgt i32 %438, 999
  %442 = icmp sgt i32 %440, 999
  %443 = select i1 %441, i1 true, i1 %442
  br i1 %443, label %481, label %444

444:                                              ; preds = %436
  %445 = load i64, ptr %416, align 8, !tbaa !14
  %446 = shl nuw nsw i64 1, %429
  %447 = and i64 %445, %446
  %448 = icmp eq i64 %447, 0
  br i1 %448, label %449, label %454

449:                                              ; preds = %444
  %450 = getelementptr inbounds nuw [8 x i8], ptr @adj2, i64 %429
  %451 = load i64, ptr %450, align 8, !tbaa !14
  %452 = and i64 %451, %418
  %453 = icmp eq i64 %452, 0
  br i1 %453, label %456, label %454

454:                                              ; preds = %449, %444
  %455 = add nsw i32 %431, 1
  br label %456

456:                                              ; preds = %454, %449
  %457 = phi i32 [ %455, %454 ], [ %431, %449 ]
  %458 = load i64, ptr %419, align 8, !tbaa !14
  %459 = and i64 %458, %446
  %460 = icmp eq i64 %459, 0
  br i1 %460, label %461, label %466

461:                                              ; preds = %456
  %462 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %429
  %463 = load i64, ptr %462, align 8, !tbaa !14
  %464 = and i64 %463, %418
  %465 = icmp eq i64 %464, 0
  br i1 %465, label %468, label %466

466:                                              ; preds = %461, %456
  %467 = add nsw i32 %430, 1
  br label %468

468:                                              ; preds = %466, %461
  %469 = phi i32 [ %467, %466 ], [ %430, %461 ]
  %470 = add nsw i32 %440, %438
  %471 = icmp eq i32 %470, %412
  br i1 %471, label %472, label %481

472:                                              ; preds = %468
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(4032) @memo, i8 -1, i64 4032, i1 false), !tbaa !28
  store i32 0, ptr @expcnt, align 4, !tbaa !20
  %473 = trunc nuw nsw i64 %429 to i32
  %474 = tail call fastcc i32 @dfs(i32 noundef %357, i32 noundef range(i32 -2147483648, 24) %473, i32 noundef 3)
  %475 = tail call fastcc i32 @dfs(i32 noundef range(i32 -2147483648, 24) %473, i32 noundef %408, i32 noundef 3)
  %476 = load i32, ptr @expcnt, align 4, !tbaa !20
  %477 = sitofp i32 %476 to double
  %478 = sext i32 %432 to i64
  %479 = getelementptr inbounds [8 x i8], ptr %6, i64 %478
  store double %477, ptr %479, align 8, !tbaa !29
  %480 = add nsw i32 %432, 1
  br label %481

481:                                              ; preds = %436, %472, %468, %428
  %482 = phi i32 [ %432, %428 ], [ %432, %436 ], [ %480, %472 ], [ %432, %468 ]
  %483 = phi i32 [ %431, %428 ], [ %431, %436 ], [ %457, %472 ], [ %457, %468 ]
  %484 = phi i32 [ %430, %428 ], [ %430, %436 ], [ %469, %472 ], [ %469, %468 ]
  %485 = add nuw nsw i64 %429, 1
  %486 = icmp eq i64 %485, 24
  br i1 %486, label %420, label %428, !llvm.loop !31

487:                                              ; preds = %511
  %488 = icmp eq i64 %424, 0
  br i1 %488, label %503, label %489

489:                                              ; preds = %487, %422
  %490 = phi i64 [ 0, %422 ], [ %546, %487 ]
  %491 = phi double [ 0.000000e+00, %422 ], [ %545, %487 ]
  %492 = icmp ne i64 %424, 0
  tail call void @llvm.assume(i1 %492)
  br label %493

493:                                              ; preds = %493, %489
  %494 = phi i64 [ %490, %489 ], [ %500, %493 ]
  %495 = phi double [ %491, %489 ], [ %499, %493 ]
  %496 = phi i64 [ 0, %489 ], [ %501, %493 ]
  %497 = getelementptr inbounds nuw [8 x i8], ptr %6, i64 %494
  %498 = load double, ptr %497, align 8, !tbaa !29
  %499 = fadd double %495, %498
  %500 = add nuw nsw i64 %494, 1
  %501 = add i64 %496, 1
  %502 = icmp eq i64 %501, %424
  br i1 %502, label %503, label %493, !llvm.loop !32

503:                                              ; preds = %493, %487
  %504 = phi double [ %545, %487 ], [ %499, %493 ]
  %505 = uitofp nneg i32 %482 to double
  %506 = fdiv double %504, %505
  %507 = and i64 %423, 3
  %508 = icmp ult i32 %482, 4
  br i1 %508, label %551, label %509

509:                                              ; preds = %503
  %510 = and i64 %423, 2147483644
  br label %570

511:                                              ; preds = %511, %426
  %512 = phi i64 [ 0, %426 ], [ %546, %511 ]
  %513 = phi double [ 0.000000e+00, %426 ], [ %545, %511 ]
  %514 = phi i64 [ 0, %426 ], [ %547, %511 ]
  %515 = getelementptr inbounds nuw [8 x i8], ptr %6, i64 %512
  %516 = load double, ptr %515, align 16, !tbaa !29
  %517 = fadd double %513, %516
  %518 = getelementptr inbounds nuw [8 x i8], ptr %6, i64 %512
  %519 = getelementptr inbounds nuw i8, ptr %518, i64 8
  %520 = load double, ptr %519, align 8, !tbaa !29
  %521 = fadd double %517, %520
  %522 = getelementptr inbounds nuw [8 x i8], ptr %6, i64 %512
  %523 = getelementptr inbounds nuw i8, ptr %522, i64 16
  %524 = load double, ptr %523, align 16, !tbaa !29
  %525 = fadd double %521, %524
  %526 = getelementptr inbounds nuw [8 x i8], ptr %6, i64 %512
  %527 = getelementptr inbounds nuw i8, ptr %526, i64 24
  %528 = load double, ptr %527, align 8, !tbaa !29
  %529 = fadd double %525, %528
  %530 = getelementptr inbounds nuw [8 x i8], ptr %6, i64 %512
  %531 = getelementptr inbounds nuw i8, ptr %530, i64 32
  %532 = load double, ptr %531, align 16, !tbaa !29
  %533 = fadd double %529, %532
  %534 = getelementptr inbounds nuw [8 x i8], ptr %6, i64 %512
  %535 = getelementptr inbounds nuw i8, ptr %534, i64 40
  %536 = load double, ptr %535, align 8, !tbaa !29
  %537 = fadd double %533, %536
  %538 = getelementptr inbounds nuw [8 x i8], ptr %6, i64 %512
  %539 = getelementptr inbounds nuw i8, ptr %538, i64 48
  %540 = load double, ptr %539, align 16, !tbaa !29
  %541 = fadd double %537, %540
  %542 = getelementptr inbounds nuw [8 x i8], ptr %6, i64 %512
  %543 = getelementptr inbounds nuw i8, ptr %542, i64 56
  %544 = load double, ptr %543, align 8, !tbaa !29
  %545 = fadd double %541, %544
  %546 = add nuw nsw i64 %512, 8
  %547 = add i64 %514, 8
  %548 = icmp eq i64 %547, %427
  br i1 %548, label %487, label %511, !llvm.loop !34

549:                                              ; preds = %570
  %550 = icmp eq i64 %507, 0
  br i1 %550, label %566, label %551

551:                                              ; preds = %549, %503
  %552 = phi i64 [ 0, %503 ], [ %593, %549 ]
  %553 = phi double [ 0.000000e+00, %503 ], [ %592, %549 ]
  %554 = icmp ne i64 %507, 0
  tail call void @llvm.assume(i1 %554)
  br label %555

555:                                              ; preds = %555, %551
  %556 = phi i64 [ %552, %551 ], [ %563, %555 ]
  %557 = phi double [ %553, %551 ], [ %562, %555 ]
  %558 = phi i64 [ 0, %551 ], [ %564, %555 ]
  %559 = getelementptr inbounds nuw [8 x i8], ptr %6, i64 %556
  %560 = load double, ptr %559, align 8, !tbaa !29
  %561 = fsub double %560, %506
  %562 = tail call double @llvm.fmuladd.f64(double %561, double %561, double %557)
  %563 = add nuw nsw i64 %556, 1
  %564 = add i64 %558, 1
  %565 = icmp eq i64 %564, %507
  br i1 %565, label %566, label %555, !llvm.loop !35

566:                                              ; preds = %555, %549
  %567 = phi double [ %592, %549 ], [ %562, %555 ]
  %568 = fdiv double %567, %505
  %569 = tail call double @sqrt(double noundef %568) #15
  br label %596

570:                                              ; preds = %570, %509
  %571 = phi i64 [ 0, %509 ], [ %593, %570 ]
  %572 = phi double [ 0.000000e+00, %509 ], [ %592, %570 ]
  %573 = phi i64 [ 0, %509 ], [ %594, %570 ]
  %574 = getelementptr inbounds nuw [8 x i8], ptr %6, i64 %571
  %575 = load double, ptr %574, align 16, !tbaa !29
  %576 = fsub double %575, %506
  %577 = tail call double @llvm.fmuladd.f64(double %576, double %576, double %572)
  %578 = getelementptr inbounds nuw [8 x i8], ptr %6, i64 %571
  %579 = getelementptr inbounds nuw i8, ptr %578, i64 8
  %580 = load double, ptr %579, align 8, !tbaa !29
  %581 = fsub double %580, %506
  %582 = tail call double @llvm.fmuladd.f64(double %581, double %581, double %577)
  %583 = getelementptr inbounds nuw [8 x i8], ptr %6, i64 %571
  %584 = getelementptr inbounds nuw i8, ptr %583, i64 16
  %585 = load double, ptr %584, align 16, !tbaa !29
  %586 = fsub double %585, %506
  %587 = tail call double @llvm.fmuladd.f64(double %586, double %586, double %582)
  %588 = getelementptr inbounds nuw [8 x i8], ptr %6, i64 %571
  %589 = getelementptr inbounds nuw i8, ptr %588, i64 24
  %590 = load double, ptr %589, align 8, !tbaa !29
  %591 = fsub double %590, %506
  %592 = tail call double @llvm.fmuladd.f64(double %591, double %591, double %587)
  %593 = add nuw nsw i64 %571, 4
  %594 = add i64 %573, 4
  %595 = icmp eq i64 %594, %510
  br i1 %595, label %549, label %570, !llvm.loop !36

596:                                              ; preds = %566, %631
  %597 = phi i64 [ 0, %566 ], [ %633, %631 ]
  %598 = phi i32 [ %342, %566 ], [ %632, %631 ]
  %599 = icmp eq i64 %597, %361
  %600 = icmp eq i64 %597, %417
  %601 = or i1 %599, %600
  br i1 %601, label %631, label %602

602:                                              ; preds = %596
  %603 = getelementptr inbounds nuw [4 x i8], ptr %409, i64 %597
  %604 = load i32, ptr %603, align 4, !tbaa !20
  %605 = getelementptr [96 x i8], ptr %415, i64 %597
  %606 = load i32, ptr %605, align 4, !tbaa !20
  %607 = icmp sgt i32 %604, 999
  %608 = icmp sgt i32 %606, 999
  %609 = select i1 %607, i1 true, i1 %608
  br i1 %609, label %631, label %610

610:                                              ; preds = %602
  %611 = add nsw i32 %606, %604
  %612 = icmp eq i32 %611, %412
  %613 = icmp slt i32 %598, 4096
  %614 = select i1 %612, i1 %613, i1 false
  br i1 %614, label %615, label %631

615:                                              ; preds = %610
  %616 = getelementptr inbounds nuw [8 x i8], ptr @rind, i64 %597
  %617 = load double, ptr %616, align 8, !tbaa !29
  %618 = getelementptr inbounds nuw [8 x i8], ptr @rode, i64 %597
  %619 = load double, ptr %618, align 8, !tbaa !29
  %620 = fadd double %617, %619
  %621 = sext i32 %598 to i64
  %622 = getelementptr inbounds [8 x i8], ptr %3, i64 %621
  store double %620, ptr %622, align 8, !tbaa !29
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(4032) @memo, i8 -1, i64 4032, i1 false), !tbaa !28
  store i32 0, ptr @expcnt, align 4, !tbaa !20
  %623 = trunc nuw nsw i64 %597 to i32
  %624 = tail call fastcc i32 @dfs(i32 noundef %357, i32 noundef range(i32 -2147483648, 24) %623, i32 noundef 3)
  %625 = tail call fastcc i32 @dfs(i32 noundef range(i32 -2147483648, 24) %623, i32 noundef %408, i32 noundef 3)
  %626 = load i32, ptr @expcnt, align 4, !tbaa !20
  %627 = sitofp i32 %626 to double
  %628 = fneg double %627
  %629 = getelementptr inbounds [8 x i8], ptr %4, i64 %621
  store double %628, ptr %629, align 8, !tbaa !29
  %630 = add nsw i32 %598, 1
  br label %631

631:                                              ; preds = %610, %602, %615, %596
  %632 = phi i32 [ %598, %596 ], [ %598, %602 ], [ %598, %610 ], [ %630, %615 ]
  %633 = add nuw nsw i64 %597, 1
  %634 = icmp eq i64 %633, 24
  br i1 %634, label %635, label %596, !llvm.loop !37

635:                                              ; preds = %631
  %636 = fcmp ogt double %506, 0.000000e+00
  %637 = select i1 %636, double %506, double 1.000000e+00
  %638 = sitofp i32 %483 to double
  %639 = fdiv double %638, 2.400000e+01
  %640 = insertelement <2 x double> poison, double %505, i64 0
  %641 = insertelement <2 x double> %640, double %639, i64 1
  %642 = fadd <2 x double> %346, %641
  %643 = sitofp i32 %484 to double
  %644 = insertelement <2 x double> poison, double %643, i64 0
  %645 = insertelement <2 x double> %644, double %569, i64 1
  %646 = insertelement <2 x double> <double 2.400000e+01, double poison>, double %637, i64 1
  %647 = fdiv <2 x double> %645, %646
  %648 = fadd <2 x double> %345, %647
  %649 = add nsw i32 %341, 1
  br label %650

650:                                              ; preds = %635, %420
  %651 = phi i32 [ %342, %420 ], [ %632, %635 ]
  %652 = phi i32 [ %341, %420 ], [ %649, %635 ]
  %653 = phi <2 x double> [ %345, %420 ], [ %648, %635 ]
  %654 = phi <2 x double> [ %346, %420 ], [ %642, %635 ]
  call void @llvm.lifetime.end.p0(ptr nonnull %6) #15
  br label %655

655:                                              ; preds = %650, %393, %365
  %656 = phi i64 [ %352, %365 ], [ %399, %650 ], [ %399, %393 ]
  %657 = phi i32 [ %342, %365 ], [ %651, %650 ], [ %342, %393 ]
  %658 = phi i32 [ %341, %365 ], [ %652, %650 ], [ %341, %393 ]
  %659 = phi <2 x double> [ %345, %365 ], [ %653, %650 ], [ %345, %393 ]
  %660 = phi <2 x double> [ %346, %365 ], [ %654, %650 ], [ %346, %393 ]
  call void @llvm.lifetime.end.p0(ptr nonnull %5) #15
  %661 = add nuw nsw i32 %343, 1
  %662 = icmp eq i32 %661, 40
  br i1 %662, label %337, label %340, !llvm.loop !38

663:                                              ; preds = %163
  %664 = zext nneg i32 %657 to i64
  %665 = and i64 %664, 3
  %666 = icmp eq i32 %657, 3
  br i1 %666, label %671, label %667

667:                                              ; preds = %663
  %668 = and i64 %664, 2147483644
  br label %697

669:                                              ; preds = %697
  %670 = icmp eq i64 %665, 0
  br i1 %670, label %689, label %671

671:                                              ; preds = %669, %663
  %672 = phi i64 [ 0, %663 ], [ %732, %669 ]
  %673 = phi <2 x double> [ zeroinitializer, %663 ], [ %731, %669 ]
  %674 = icmp ne i64 %665, 0
  tail call void @llvm.assume(i1 %674)
  br label %675

675:                                              ; preds = %675, %671
  %676 = phi i64 [ %672, %671 ], [ %686, %675 ]
  %677 = phi <2 x double> [ %673, %671 ], [ %685, %675 ]
  %678 = phi i64 [ 0, %671 ], [ %687, %675 ]
  %679 = getelementptr inbounds nuw [8 x i8], ptr %3, i64 %676
  %680 = load double, ptr %679, align 8, !tbaa !29
  %681 = getelementptr inbounds nuw [8 x i8], ptr %4, i64 %676
  %682 = load double, ptr %681, align 8, !tbaa !29
  %683 = insertelement <2 x double> poison, double %682, i64 0
  %684 = insertelement <2 x double> %683, double %680, i64 1
  %685 = fadd <2 x double> %677, %684
  %686 = add nuw nsw i64 %676, 1
  %687 = add i64 %678, 1
  %688 = icmp eq i64 %687, %665
  br i1 %688, label %689, label %675, !llvm.loop !39

689:                                              ; preds = %675, %669
  %690 = phi <2 x double> [ %731, %669 ], [ %685, %675 ]
  %691 = uitofp nneg i32 %657 to double
  %692 = insertelement <2 x double> poison, double %691, i64 0
  %693 = shufflevector <2 x double> %692, <2 x double> poison, <2 x i32> zeroinitializer
  %694 = fdiv <2 x double> %690, %693
  %695 = and i64 %664, 1
  %696 = and i64 %664, 2147483646
  br label %757

697:                                              ; preds = %697, %667
  %698 = phi i64 [ 0, %667 ], [ %732, %697 ]
  %699 = phi <2 x double> [ zeroinitializer, %667 ], [ %731, %697 ]
  %700 = phi i64 [ 0, %667 ], [ %733, %697 ]
  %701 = getelementptr inbounds nuw [8 x i8], ptr %3, i64 %698
  %702 = load double, ptr %701, align 16, !tbaa !29
  %703 = getelementptr inbounds nuw [8 x i8], ptr %4, i64 %698
  %704 = load double, ptr %703, align 16, !tbaa !29
  %705 = insertelement <2 x double> poison, double %704, i64 0
  %706 = insertelement <2 x double> %705, double %702, i64 1
  %707 = fadd <2 x double> %699, %706
  %708 = or disjoint i64 %698, 1
  %709 = getelementptr inbounds nuw [8 x i8], ptr %3, i64 %708
  %710 = load double, ptr %709, align 8, !tbaa !29
  %711 = getelementptr inbounds nuw [8 x i8], ptr %4, i64 %708
  %712 = load double, ptr %711, align 8, !tbaa !29
  %713 = insertelement <2 x double> poison, double %712, i64 0
  %714 = insertelement <2 x double> %713, double %710, i64 1
  %715 = fadd <2 x double> %707, %714
  %716 = or disjoint i64 %698, 2
  %717 = getelementptr inbounds nuw [8 x i8], ptr %3, i64 %716
  %718 = load double, ptr %717, align 16, !tbaa !29
  %719 = getelementptr inbounds nuw [8 x i8], ptr %4, i64 %716
  %720 = load double, ptr %719, align 16, !tbaa !29
  %721 = insertelement <2 x double> poison, double %720, i64 0
  %722 = insertelement <2 x double> %721, double %718, i64 1
  %723 = fadd <2 x double> %715, %722
  %724 = or disjoint i64 %698, 3
  %725 = getelementptr inbounds nuw [8 x i8], ptr %3, i64 %724
  %726 = load double, ptr %725, align 8, !tbaa !29
  %727 = getelementptr inbounds nuw [8 x i8], ptr %4, i64 %724
  %728 = load double, ptr %727, align 8, !tbaa !29
  %729 = insertelement <2 x double> poison, double %728, i64 0
  %730 = insertelement <2 x double> %729, double %726, i64 1
  %731 = fadd <2 x double> %723, %730
  %732 = add nuw nsw i64 %698, 4
  %733 = add i64 %700, 4
  %734 = icmp eq i64 %733, %668
  br i1 %734, label %669, label %697, !llvm.loop !40

735:                                              ; preds = %757
  %736 = icmp eq i64 %695, 0
  br i1 %736, label %750, label %737

737:                                              ; preds = %735
  %738 = trunc i32 %657 to i1
  tail call void @llvm.assume(i1 %738)
  %739 = getelementptr inbounds nuw [8 x i8], ptr %3, i64 %785
  %740 = load double, ptr %739, align 8, !tbaa !29
  %741 = getelementptr inbounds nuw [8 x i8], ptr %4, i64 %785
  %742 = load double, ptr %741, align 8, !tbaa !29
  %743 = insertelement <2 x double> poison, double %742, i64 0
  %744 = insertelement <2 x double> %743, double %740, i64 1
  %745 = fsub <2 x double> %744, %694
  %746 = extractelement <2 x double> %745, i64 0
  %747 = extractelement <2 x double> %745, i64 1
  %748 = tail call double @llvm.fmuladd.f64(double %747, double %746, double %783)
  %749 = tail call <2 x double> @llvm.fmuladd.v2f64(<2 x double> %745, <2 x double> %745, <2 x double> %784)
  br label %750

750:                                              ; preds = %735, %737
  %751 = phi double [ %783, %735 ], [ %748, %737 ]
  %752 = phi <2 x double> [ %784, %735 ], [ %749, %737 ]
  %753 = fcmp ole <2 x double> %752, zeroinitializer
  %754 = extractelement <2 x i1> %753, i64 0
  %755 = extractelement <2 x i1> %753, i64 1
  %756 = select i1 %755, i1 true, i1 %754
  br i1 %756, label %794, label %788

757:                                              ; preds = %757, %689
  %758 = phi i64 [ 0, %689 ], [ %785, %757 ]
  %759 = phi double [ 0.000000e+00, %689 ], [ %783, %757 ]
  %760 = phi <2 x double> [ zeroinitializer, %689 ], [ %784, %757 ]
  %761 = phi i64 [ 0, %689 ], [ %786, %757 ]
  %762 = getelementptr inbounds nuw [8 x i8], ptr %3, i64 %758
  %763 = load double, ptr %762, align 16, !tbaa !29
  %764 = getelementptr inbounds nuw [8 x i8], ptr %4, i64 %758
  %765 = load double, ptr %764, align 16, !tbaa !29
  %766 = insertelement <2 x double> poison, double %765, i64 0
  %767 = insertelement <2 x double> %766, double %763, i64 1
  %768 = fsub <2 x double> %767, %694
  %769 = extractelement <2 x double> %768, i64 0
  %770 = extractelement <2 x double> %768, i64 1
  %771 = tail call double @llvm.fmuladd.f64(double %770, double %769, double %759)
  %772 = tail call <2 x double> @llvm.fmuladd.v2f64(<2 x double> %768, <2 x double> %768, <2 x double> %760)
  %773 = or disjoint i64 %758, 1
  %774 = getelementptr inbounds nuw [8 x i8], ptr %3, i64 %773
  %775 = load double, ptr %774, align 8, !tbaa !29
  %776 = getelementptr inbounds nuw [8 x i8], ptr %4, i64 %773
  %777 = load double, ptr %776, align 8, !tbaa !29
  %778 = insertelement <2 x double> poison, double %777, i64 0
  %779 = insertelement <2 x double> %778, double %775, i64 1
  %780 = fsub <2 x double> %779, %694
  %781 = extractelement <2 x double> %780, i64 0
  %782 = extractelement <2 x double> %780, i64 1
  %783 = tail call double @llvm.fmuladd.f64(double %782, double %781, double %771)
  %784 = tail call <2 x double> @llvm.fmuladd.v2f64(<2 x double> %780, <2 x double> %780, <2 x double> %772)
  %785 = add nuw nsw i64 %758, 2
  %786 = add i64 %761, 2
  %787 = icmp eq i64 %786, %696
  br i1 %787, label %735, label %757, !llvm.loop !41

788:                                              ; preds = %750
  %789 = shufflevector <2 x double> %752, <2 x double> poison, <2 x i32> <i32 1, i32 poison>
  %790 = fmul <2 x double> %789, %752
  %791 = extractelement <2 x double> %790, i64 0
  %792 = tail call double @sqrt(double noundef %791) #15
  %793 = fdiv double %751, %792
  br label %794

794:                                              ; preds = %788, %750, %163
  %795 = phi double [ 0.000000e+00, %163 ], [ %793, %788 ], [ 0.000000e+00, %750 ]
  %796 = shl i64 %161, 2
  %797 = call ptr @llvm.load.relative.i64(ptr @__const.main.dn.rel, i64 %796)
  %798 = sitofp i32 %658 to double
  %799 = extractelement <2 x double> %660, i64 1
  %800 = fdiv double %799, %798
  %801 = insertelement <2 x double> poison, double %798, i64 0
  %802 = shufflevector <2 x double> %801, <2 x double> poison, <2 x i32> zeroinitializer
  %803 = fdiv <2 x double> %659, %802
  %804 = extractelement <2 x double> %660, i64 0
  %805 = fdiv double %804, %798
  %806 = extractelement <2 x double> %803, i64 0
  %807 = extractelement <2 x double> %803, i64 1
  %808 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, ptr noundef %797, i32 noundef %658, double noundef %800, double noundef %806, double noundef %807, double noundef %805, double noundef %795)
  call void @llvm.lifetime.end.p0(ptr nonnull %4) #15
  call void @llvm.lifetime.end.p0(ptr nonnull %3) #15
  %809 = add nuw nsw i64 %161, 1
  %810 = icmp eq i64 %809, 4
  br i1 %810, label %811, label %160, !llvm.loop !42

811:                                              ; preds = %794, %157
  %812 = phi ptr [ @str.15, %157 ], [ @str, %794 ]
  %813 = tail call i32 @puts(ptr nonnull dereferenceable(1) %812)
  ret i32 0
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read)
declare i32 @strcmp(ptr noundef captures(none), ptr noundef captures(none)) local_unnamed_addr #1

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #2

; Function Attrs: nofree norecurse nosync nounwind sspstrong memory(readwrite, argmem: none, inaccessiblemem: none, target_mem: none) uwtable
define internal fastcc void @prep() unnamed_addr #3 {
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(192) @desc, i8 0, i64 192, i1 false), !tbaa !14
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(192) @anc, i8 0, i64 192, i1 false), !tbaa !14
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(192) @indeg, i8 0, i64 192, i1 false), !tbaa !29
  br label %1

1:                                                ; preds = %1, %0
  %2 = phi i64 [ 0, %0 ], [ %9, %1 ]
  %3 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %2
  %4 = load <2 x i64>, ptr %3, align 16, !tbaa !14
  %5 = tail call range(i64 0, 65) <2 x i64> @llvm.ctpop.v2i64(<2 x i64> %4)
  %6 = trunc nuw nsw <2 x i64> %5 to <2 x i32>
  %7 = uitofp nneg <2 x i32> %6 to <2 x double>
  %8 = getelementptr inbounds nuw [8 x i8], ptr @odeg, i64 %2
  store <2 x double> %7, ptr %8, align 16, !tbaa !29
  %9 = add nuw i64 %2, 2
  %10 = icmp eq i64 %9, 24
  br i1 %10, label %11, label %1, !llvm.loop !43

11:                                               ; preds = %1, %15
  %12 = phi i64 [ %16, %15 ], [ 0, %1 ]
  %13 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %12
  %14 = load i64, ptr %13, align 8, !tbaa !14
  br label %18

15:                                               ; preds = %36
  %16 = add nuw nsw i64 %12, 1
  %17 = icmp eq i64 %16, 24
  br i1 %17, label %39, label %11, !llvm.loop !46

18:                                               ; preds = %36, %11
  %19 = phi i64 [ 0, %11 ], [ %37, %36 ]
  %20 = shl nuw nsw i64 1, %19
  %21 = and i64 %14, %20
  %22 = icmp eq i64 %21, 0
  br i1 %22, label %27, label %23

23:                                               ; preds = %18
  %24 = getelementptr inbounds nuw [8 x i8], ptr @indeg, i64 %19
  %25 = load double, ptr %24, align 16, !tbaa !29
  %26 = fadd double %25, 1.000000e+00
  store double %26, ptr %24, align 16, !tbaa !29
  br label %27

27:                                               ; preds = %18, %23
  %28 = shl nuw nsw i64 2, %19
  %29 = and i64 %14, %28
  %30 = icmp eq i64 %29, 0
  br i1 %30, label %36, label %31

31:                                               ; preds = %27
  %32 = getelementptr inbounds nuw [8 x i8], ptr @indeg, i64 %19
  %33 = getelementptr inbounds nuw i8, ptr %32, i64 8
  %34 = load double, ptr %33, align 8, !tbaa !29
  %35 = fadd double %34, 1.000000e+00
  store double %35, ptr %33, align 8, !tbaa !29
  br label %36

36:                                               ; preds = %31, %27
  %37 = add nuw nsw i64 %19, 2
  %38 = icmp eq i64 %37, 24
  br i1 %38, label %15, label %18, !llvm.loop !47

39:                                               ; preds = %15, %60
  %40 = phi i64 [ %62, %60 ], [ 0, %15 ]
  %41 = shl nuw nsw i64 1, %40
  br label %42

42:                                               ; preds = %39, %55
  %43 = phi i64 [ %41, %39 ], [ %57, %55 ]
  %44 = phi i64 [ %41, %39 ], [ %58, %55 ]
  br label %45

45:                                               ; preds = %42, %45
  %46 = phi i64 [ %43, %42 ], [ %50, %45 ]
  %47 = phi i64 [ 0, %42 ], [ %53, %45 ]
  %48 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %46, i1 true)
  %49 = add i64 %46, -1
  %50 = and i64 %49, %46
  %51 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %48
  %52 = load i64, ptr %51, align 8, !tbaa !14
  %53 = or i64 %52, %47
  %54 = icmp eq i64 %50, 0
  br i1 %54, label %55, label %45, !llvm.loop !48

55:                                               ; preds = %45
  %56 = xor i64 %44, -1
  %57 = and i64 %53, %56
  %58 = or i64 %53, %44
  %59 = icmp eq i64 %57, 0
  br i1 %59, label %60, label %42, !llvm.loop !49

60:                                               ; preds = %55
  %61 = getelementptr inbounds nuw [8 x i8], ptr @desc, i64 %40
  store i64 %58, ptr %61, align 8, !tbaa !14
  %62 = add nuw nsw i64 %40, 1
  %63 = icmp eq i64 %62, 24
  br i1 %63, label %64, label %39, !llvm.loop !50

64:                                               ; preds = %60, %69
  %65 = phi i64 [ %70, %69 ], [ 0, %60 ]
  %66 = getelementptr inbounds nuw [8 x i8], ptr @desc, i64 %65
  %67 = load i64, ptr %66, align 8, !tbaa !14
  %68 = shl nuw nsw i64 1, %65
  br label %72

69:                                               ; preds = %90
  %70 = add nuw nsw i64 %65, 1
  %71 = icmp eq i64 %70, 24
  br i1 %71, label %93, label %64, !llvm.loop !51

72:                                               ; preds = %90, %64
  %73 = phi i64 [ 0, %64 ], [ %91, %90 ]
  %74 = shl nuw nsw i64 1, %73
  %75 = and i64 %67, %74
  %76 = icmp eq i64 %75, 0
  br i1 %76, label %81, label %77

77:                                               ; preds = %72
  %78 = getelementptr inbounds nuw [8 x i8], ptr @anc, i64 %73
  %79 = load i64, ptr %78, align 16, !tbaa !14
  %80 = or i64 %79, %68
  store i64 %80, ptr %78, align 16, !tbaa !14
  br label %81

81:                                               ; preds = %72, %77
  %82 = shl nuw nsw i64 2, %73
  %83 = and i64 %67, %82
  %84 = icmp eq i64 %83, 0
  br i1 %84, label %90, label %85

85:                                               ; preds = %81
  %86 = getelementptr inbounds nuw [8 x i8], ptr @anc, i64 %73
  %87 = getelementptr inbounds nuw i8, ptr %86, i64 8
  %88 = load i64, ptr %87, align 8, !tbaa !14
  %89 = or i64 %88, %68
  store i64 %89, ptr %87, align 8, !tbaa !14
  br label %90

90:                                               ; preds = %85, %81
  %91 = add nuw nsw i64 %73, 2
  %92 = icmp eq i64 %91, 24
  br i1 %92, label %69, label %72, !llvm.loop !52

93:                                               ; preds = %69, %108
  %94 = phi i64 [ %111, %108 ], [ 0, %69 ]
  %95 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %94
  %96 = load i64, ptr %95, align 8, !tbaa !14
  %97 = icmp eq i64 %96, 0
  br i1 %97, label %108, label %98

98:                                               ; preds = %93, %98
  %99 = phi i64 [ %103, %98 ], [ %96, %93 ]
  %100 = phi i64 [ %106, %98 ], [ 0, %93 ]
  %101 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %99, i1 true)
  %102 = add i64 %99, -1
  %103 = and i64 %102, %99
  %104 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %101
  %105 = load i64, ptr %104, align 8, !tbaa !14
  %106 = or i64 %105, %100
  %107 = icmp eq i64 %103, 0
  br i1 %107, label %108, label %98, !llvm.loop !53

108:                                              ; preds = %98, %93
  %109 = phi i64 [ 0, %93 ], [ %106, %98 ]
  %110 = getelementptr inbounds nuw [8 x i8], ptr @adj2, i64 %94
  store i64 %109, ptr %110, align 8, !tbaa !14
  %111 = add nuw nsw i64 %94, 1
  %112 = icmp eq i64 %111, 24
  br i1 %112, label %113, label %93, !llvm.loop !54

113:                                              ; preds = %108
  %114 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 16), align 16, !tbaa !29
  %115 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 48), align 16, !tbaa !29
  %116 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 80), align 16, !tbaa !29
  %117 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 112), align 16, !tbaa !29
  %118 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 144), align 16, !tbaa !29
  %119 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 176), align 16, !tbaa !29
  %120 = load <2 x double>, ptr @odeg, align 16, !tbaa !29
  %121 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 32), align 16, !tbaa !29
  %122 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 64), align 16, !tbaa !29
  %123 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 96), align 16, !tbaa !29
  %124 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 128), align 16, !tbaa !29
  %125 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 160), align 16, !tbaa !29
  %126 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 16), align 16, !tbaa !29
  %127 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 48), align 16, !tbaa !29
  %128 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 80), align 16, !tbaa !29
  %129 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 112), align 16, !tbaa !29
  %130 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 144), align 16, !tbaa !29
  %131 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 176), align 16, !tbaa !29
  %132 = load <2 x double>, ptr @indeg, align 16, !tbaa !29
  %133 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 32), align 16, !tbaa !29
  %134 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 64), align 16, !tbaa !29
  %135 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 96), align 16, !tbaa !29
  %136 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 128), align 16, !tbaa !29
  %137 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 160), align 16, !tbaa !29
  br label %138

138:                                              ; preds = %113, %148
  %139 = phi i64 [ %234, %148 ], [ 0, %113 ]
  %140 = getelementptr inbounds nuw [8 x i8], ptr @indeg, i64 %139
  %141 = load double, ptr %140, align 8, !tbaa !29
  %142 = getelementptr inbounds nuw [8 x i8], ptr @odeg, i64 %139
  %143 = load double, ptr %142, align 8, !tbaa !29
  br label %144

144:                                              ; preds = %144, %138
  %145 = phi i32 [ 0, %138 ], [ %146, %144 ]
  %146 = add nuw nsw i32 %145, 1
  %147 = icmp eq i32 %146, 24
  br i1 %147, label %148, label %144, !llvm.loop !55

148:                                              ; preds = %144
  %149 = insertelement <2 x double> poison, double %143, i64 0
  %150 = shufflevector <2 x double> %149, <2 x double> poison, <2 x i32> zeroinitializer
  %151 = fcmp olt <2 x double> %114, %150
  %152 = zext <2 x i1> %151 to <2 x i32>
  %153 = fcmp olt <2 x double> %115, %150
  %154 = zext <2 x i1> %153 to <2 x i32>
  %155 = add nuw nsw <2 x i32> %152, %154
  %156 = fcmp olt <2 x double> %116, %150
  %157 = zext <2 x i1> %156 to <2 x i32>
  %158 = add nuw nsw <2 x i32> %155, %157
  %159 = fcmp olt <2 x double> %117, %150
  %160 = zext <2 x i1> %159 to <2 x i32>
  %161 = add nuw nsw <2 x i32> %158, %160
  %162 = fcmp olt <2 x double> %118, %150
  %163 = zext <2 x i1> %162 to <2 x i32>
  %164 = add nuw nsw <2 x i32> %161, %163
  %165 = fcmp olt <2 x double> %119, %150
  %166 = zext <2 x i1> %165 to <2 x i32>
  %167 = add nuw nsw <2 x i32> %164, %166
  %168 = fcmp olt <2 x double> %120, %150
  %169 = zext <2 x i1> %168 to <2 x i32>
  %170 = fcmp olt <2 x double> %121, %150
  %171 = zext <2 x i1> %170 to <2 x i32>
  %172 = add nuw nsw <2 x i32> %169, %171
  %173 = fcmp olt <2 x double> %122, %150
  %174 = zext <2 x i1> %173 to <2 x i32>
  %175 = add nuw nsw <2 x i32> %172, %174
  %176 = fcmp olt <2 x double> %123, %150
  %177 = zext <2 x i1> %176 to <2 x i32>
  %178 = add nuw nsw <2 x i32> %175, %177
  %179 = fcmp olt <2 x double> %124, %150
  %180 = zext <2 x i1> %179 to <2 x i32>
  %181 = add nuw nsw <2 x i32> %178, %180
  %182 = fcmp olt <2 x double> %125, %150
  %183 = zext <2 x i1> %182 to <2 x i32>
  %184 = add nuw nsw <2 x i32> %181, %183
  %185 = insertelement <2 x double> poison, double %141, i64 0
  %186 = shufflevector <2 x double> %185, <2 x double> poison, <2 x i32> zeroinitializer
  %187 = fcmp olt <2 x double> %126, %186
  %188 = zext <2 x i1> %187 to <2 x i32>
  %189 = fcmp olt <2 x double> %127, %186
  %190 = zext <2 x i1> %189 to <2 x i32>
  %191 = add nuw nsw <2 x i32> %188, %190
  %192 = fcmp olt <2 x double> %128, %186
  %193 = zext <2 x i1> %192 to <2 x i32>
  %194 = add nuw nsw <2 x i32> %191, %193
  %195 = fcmp olt <2 x double> %129, %186
  %196 = zext <2 x i1> %195 to <2 x i32>
  %197 = add nuw nsw <2 x i32> %194, %196
  %198 = fcmp olt <2 x double> %130, %186
  %199 = zext <2 x i1> %198 to <2 x i32>
  %200 = add nuw nsw <2 x i32> %197, %199
  %201 = fcmp olt <2 x double> %131, %186
  %202 = zext <2 x i1> %201 to <2 x i32>
  %203 = add nuw nsw <2 x i32> %200, %202
  %204 = fcmp olt <2 x double> %132, %186
  %205 = zext <2 x i1> %204 to <2 x i32>
  %206 = fcmp olt <2 x double> %133, %186
  %207 = zext <2 x i1> %206 to <2 x i32>
  %208 = add nuw nsw <2 x i32> %205, %207
  %209 = fcmp olt <2 x double> %134, %186
  %210 = zext <2 x i1> %209 to <2 x i32>
  %211 = add nuw nsw <2 x i32> %208, %210
  %212 = fcmp olt <2 x double> %135, %186
  %213 = zext <2 x i1> %212 to <2 x i32>
  %214 = add nuw nsw <2 x i32> %211, %213
  %215 = fcmp olt <2 x double> %136, %186
  %216 = zext <2 x i1> %215 to <2 x i32>
  %217 = add nuw nsw <2 x i32> %214, %216
  %218 = fcmp olt <2 x double> %137, %186
  %219 = zext <2 x i1> %218 to <2 x i32>
  %220 = add nuw nsw <2 x i32> %217, %219
  %221 = add nuw nsw <2 x i32> %167, %184
  %222 = tail call i32 @llvm.vector.reduce.add.v2i32(<2 x i32> %221)
  %223 = add nuw nsw <2 x i32> %203, %220
  %224 = tail call i32 @llvm.vector.reduce.add.v2i32(<2 x i32> %223)
  %225 = getelementptr inbounds nuw [8 x i8], ptr @rind, i64 %139
  %226 = getelementptr inbounds nuw [8 x i8], ptr @rode, i64 %139
  %227 = uitofp nneg i32 %222 to double
  %228 = uitofp nneg i32 %224 to double
  %229 = insertelement <2 x double> poison, double %228, i64 0
  %230 = insertelement <2 x double> %229, double %227, i64 1
  %231 = fdiv <2 x double> %230, splat (double 2.300000e+01)
  %232 = extractelement <2 x double> %231, i64 0
  store double %232, ptr %225, align 8, !tbaa !29
  %233 = extractelement <2 x double> %231, i64 1
  store double %233, ptr %226, align 8, !tbaa !29
  %234 = add nuw nsw i64 %139, 1
  %235 = icmp eq i64 %234, 24
  br i1 %235, label %236, label %138, !llvm.loop !56

236:                                              ; preds = %148, %240
  %237 = phi i64 [ %241, %240 ], [ 0, %148 ]
  %238 = getelementptr inbounds nuw [96 x i8], ptr @dist, i64 %237
  %239 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %237
  br label %243

240:                                              ; preds = %263
  %241 = add nuw nsw i64 %237, 1
  %242 = icmp eq i64 %241, 24
  br i1 %242, label %268, label %236, !llvm.loop !57

243:                                              ; preds = %263, %236
  %244 = phi i64 [ 0, %236 ], [ %266, %263 ]
  %245 = icmp eq i64 %237, %244
  br i1 %245, label %252, label %246

246:                                              ; preds = %243
  %247 = load i64, ptr %239, align 8, !tbaa !14
  %248 = shl nuw nsw i64 1, %244
  %249 = and i64 %247, %248
  %250 = icmp eq i64 %249, 0
  %251 = select i1 %250, i32 1000, i32 1
  br label %252

252:                                              ; preds = %243, %246
  %253 = phi i32 [ %251, %246 ], [ 0, %243 ]
  %254 = getelementptr inbounds nuw [4 x i8], ptr %238, i64 %244
  store i32 %253, ptr %254, align 8, !tbaa !20
  %255 = or disjoint i64 %244, 1
  %256 = icmp eq i64 %237, %255
  br i1 %256, label %263, label %257

257:                                              ; preds = %252
  %258 = load i64, ptr %239, align 8, !tbaa !14
  %259 = shl nuw nsw i64 2, %244
  %260 = and i64 %258, %259
  %261 = icmp eq i64 %260, 0
  %262 = select i1 %261, i32 1000, i32 1
  br label %263

263:                                              ; preds = %257, %252
  %264 = phi i32 [ %262, %257 ], [ 0, %252 ]
  %265 = getelementptr inbounds nuw [4 x i8], ptr %238, i64 %255
  store i32 %264, ptr %265, align 4, !tbaa !20
  %266 = add nuw nsw i64 %244, 2
  %267 = icmp eq i64 %266, 24
  br i1 %267, label %240, label %243, !llvm.loop !58

268:                                              ; preds = %240, %274
  %269 = phi i32 [ %275, %274 ], [ 0, %240 ]
  br label %271

270:                                              ; preds = %274
  ret void

271:                                              ; preds = %268, %277
  %272 = phi i64 [ 0, %268 ], [ %278, %277 ]
  %273 = getelementptr inbounds nuw [96 x i8], ptr @dist, i64 %272
  br label %280

274:                                              ; preds = %277
  %275 = add nuw nsw i32 %269, 1
  %276 = icmp eq i32 %275, 6
  br i1 %276, label %270, label %268, !llvm.loop !59

277:                                              ; preds = %310
  %278 = add nuw nsw i64 %272, 1
  %279 = icmp eq i64 %278, 24
  br i1 %279, label %274, label %271, !llvm.loop !60

280:                                              ; preds = %271, %310
  %281 = phi i64 [ 0, %271 ], [ %311, %310 ]
  %282 = getelementptr inbounds nuw [4 x i8], ptr %273, i64 %281
  %283 = load i32, ptr %282, align 4, !tbaa !20
  %284 = icmp sgt i32 %283, 999
  br i1 %284, label %310, label %285

285:                                              ; preds = %280
  %286 = getelementptr inbounds nuw [96 x i8], ptr @dist, i64 %281
  br label %287

287:                                              ; preds = %307, %285
  %288 = phi i64 [ 0, %285 ], [ %308, %307 ]
  %289 = load i32, ptr %282, align 4, !tbaa !20
  %290 = getelementptr inbounds nuw [4 x i8], ptr %286, i64 %288
  %291 = load i32, ptr %290, align 8, !tbaa !20
  %292 = add nsw i32 %291, %289
  %293 = getelementptr inbounds nuw [4 x i8], ptr %273, i64 %288
  %294 = load i32, ptr %293, align 8, !tbaa !20
  %295 = icmp slt i32 %292, %294
  br i1 %295, label %296, label %297

296:                                              ; preds = %287
  store i32 %292, ptr %293, align 8, !tbaa !20
  br label %297

297:                                              ; preds = %296, %287
  %298 = or disjoint i64 %288, 1
  %299 = load i32, ptr %282, align 4, !tbaa !20
  %300 = getelementptr inbounds nuw [4 x i8], ptr %286, i64 %298
  %301 = load i32, ptr %300, align 4, !tbaa !20
  %302 = add nsw i32 %301, %299
  %303 = getelementptr inbounds nuw [4 x i8], ptr %273, i64 %298
  %304 = load i32, ptr %303, align 4, !tbaa !20
  %305 = icmp slt i32 %302, %304
  br i1 %305, label %306, label %307

306:                                              ; preds = %297
  store i32 %302, ptr %303, align 4, !tbaa !20
  br label %307

307:                                              ; preds = %306, %297
  %308 = add nuw nsw i64 %288, 2
  %309 = icmp eq i64 %308, 24
  br i1 %309, label %310, label %287, !llvm.loop !61

310:                                              ; preds = %307, %280
  %311 = add nuw nsw i64 %281, 1
  %312 = icmp eq i64 %311, 24
  br i1 %312, label %277, label %280, !llvm.loop !62
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #2

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fmuladd.f64(double, double, double) #4

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(errnomem: write)
declare double @sqrt(double noundef) local_unnamed_addr #5

; Function Attrs: nofree nounwind
declare noundef i32 @printf(ptr noundef readonly captures(none), ...) local_unnamed_addr #6

; Function Attrs: nofree nounwind
declare noalias noundef ptr @fopen(ptr noundef readonly captures(none), ptr noundef readonly captures(none)) local_unnamed_addr #6

; Function Attrs: nofree nounwind
declare noundef i32 @fprintf(ptr noundef captures(none), ptr noundef readonly captures(none), ...) local_unnamed_addr #6

; Function Attrs: nofree nounwind
declare noundef i32 @fclose(ptr noundef captures(none)) local_unnamed_addr #6

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #7

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.cttz.i64(i64, i1 immarg) #8

; Function Attrs: nofree nosync nounwind sspstrong memory(readwrite, argmem: none, inaccessiblemem: none, target_mem: none) uwtable
define internal fastcc range(i32 -128, 128) i32 @dfs(i32 noundef %0, i32 noundef %1, i32 noundef range(i32 1, 4) %2) unnamed_addr #9 {
  %4 = mul nsw i32 %0, 24
  %5 = add nsw i32 %4, %1
  %6 = mul nsw i32 %5, 7
  %7 = add nsw i32 %6, %2
  %8 = sext i32 %7 to i64
  %9 = getelementptr inbounds i8, ptr @memo, i64 %8
  %10 = load i8, ptr %9, align 1, !tbaa !28
  %11 = icmp eq i8 %10, -1
  br i1 %11, label %14, label %12

12:                                               ; preds = %3
  %13 = sext i8 %10 to i32
  br label %60

14:                                               ; preds = %3
  %15 = load i32, ptr @expcnt, align 4, !tbaa !20
  %16 = add nsw i32 %15, 1
  store i32 %16, ptr @expcnt, align 4, !tbaa !20
  %17 = sext i32 %0 to i64
  %18 = getelementptr inbounds [8 x i8], ptr @adj, i64 %17
  %19 = load i64, ptr %18, align 8, !tbaa !14
  %20 = zext i32 %1 to i64
  %21 = shl nuw i64 1, %20
  %22 = and i64 %19, %21
  %23 = icmp eq i64 %22, 0
  br i1 %23, label %25, label %24

24:                                               ; preds = %14
  store i8 1, ptr %9, align 1, !tbaa !28
  br label %60

25:                                               ; preds = %14
  %26 = icmp samesign ult i32 %2, 2
  br i1 %26, label %27, label %28

27:                                               ; preds = %25
  store i8 0, ptr %9, align 1, !tbaa !28
  br label %60

28:                                               ; preds = %25
  %29 = add nsw i32 %2, -1
  %30 = sext i32 %4 to i64
  %31 = zext i32 %0 to i64
  br label %32

32:                                               ; preds = %28, %56
  %33 = phi i64 [ 0, %28 ], [ %57, %56 ]
  %34 = icmp eq i64 %33, %31
  %35 = icmp eq i64 %33, %20
  %36 = or i1 %34, %35
  br i1 %36, label %56, label %37

37:                                               ; preds = %32
  %38 = add nsw i64 %33, %30
  %39 = mul nsw i64 %38, 7
  %40 = getelementptr i8, ptr @memo, i64 %39
  %41 = getelementptr i8, ptr %40, i64 1
  %42 = load i8, ptr %41, align 1, !tbaa !28
  switch i8 %42, label %51 [
    i8 -1, label %43
    i8 0, label %56
  ]

43:                                               ; preds = %37
  %44 = load i32, ptr @expcnt, align 4, !tbaa !20
  %45 = add nsw i32 %44, 1
  store i32 %45, ptr @expcnt, align 4, !tbaa !20
  %46 = shl nuw nsw i64 1, %33
  %47 = and i64 %46, %19
  %48 = icmp eq i64 %47, 0
  br i1 %48, label %50, label %49

49:                                               ; preds = %43
  store i8 1, ptr %41, align 1, !tbaa !28
  br label %51

50:                                               ; preds = %43
  store i8 0, ptr %41, align 1, !tbaa !28
  br label %56

51:                                               ; preds = %37, %49
  %52 = trunc nuw nsw i64 %33 to i32
  %53 = tail call fastcc i32 @dfs(i32 noundef %52, i32 noundef %1, i32 noundef %29)
  %54 = icmp eq i32 %53, 0
  br i1 %54, label %56, label %55

55:                                               ; preds = %51
  store i8 1, ptr %9, align 1, !tbaa !28
  br label %60

56:                                               ; preds = %37, %50, %51, %32
  %57 = add nuw nsw i64 %33, 1
  %58 = icmp eq i64 %57, 24
  br i1 %58, label %59, label %32, !llvm.loop !63

59:                                               ; preds = %56
  store i8 0, ptr %9, align 1, !tbaa !28
  br label %60

60:                                               ; preds = %55, %59, %27, %24, %12
  %61 = phi i32 [ %13, %12 ], [ 0, %27 ], [ 1, %24 ], [ 0, %59 ], [ 1, %55 ]
  ret i32 %61
}

; Function Attrs: nofree nounwind
declare noundef i32 @puts(ptr noundef readonly captures(none)) local_unnamed_addr #10

; Function Attrs: nofree nounwind
declare noundef i64 @fwrite(ptr noundef readonly captures(none), i64 noundef, i64 noundef, ptr noundef captures(none)) local_unnamed_addr #10

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <2 x double> @llvm.fmuladd.v2f64(<2 x double>, <2 x double>, <2 x double>) #11

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write)
declare void @llvm.assume(i1 noundef) #12

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare <2 x i64> @llvm.ctpop.v2i64(<2 x i64>) #11

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.vector.reduce.add.v2i32(<2 x i32>) #11

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: read)
declare ptr @llvm.load.relative.i64(ptr, i64) #13

attributes #0 = { nofree nounwind sspstrong uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #3 = { nofree norecurse nosync nounwind sspstrong memory(readwrite, argmem: none, inaccessiblemem: none, target_mem: none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #5 = { mustprogress nocallback nofree nosync nounwind willreturn memory(errnomem: write) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #6 = { nofree nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #7 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #8 = { mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #9 = { nofree nosync nounwind sspstrong memory(readwrite, argmem: none, inaccessiblemem: none, target_mem: none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #10 = { nofree nounwind }
attributes #11 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #12 = { nocallback nofree nosync nounwind willreturn memory(inaccessiblemem: write) }
attributes #13 = { nocallback nofree nosync nounwind willreturn memory(argmem: read) }
attributes #14 = { nounwind willreturn memory(read) }
attributes #15 = { nounwind }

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
!12 = distinct !{!12, !13}
!13 = !{!"llvm.loop.mustprogress"}
!14 = !{!15, !15, i64 0}
!15 = !{!"long", !7, i64 0}
!16 = distinct !{!16, !13}
!17 = distinct !{!17, !13}
!18 = distinct !{!18, !13}
!19 = distinct !{!19, !13}
!20 = !{!6, !6, i64 0}
!21 = distinct !{!21, !13}
!22 = distinct !{!22, !13}
!23 = distinct !{!23, !13}
!24 = distinct !{!24, !13}
!25 = distinct !{!25, !13}
!26 = distinct !{!26, !13}
!27 = distinct !{!27, !13}
!28 = !{!7, !7, i64 0}
!29 = !{!30, !30, i64 0}
!30 = !{!"double", !7, i64 0}
!31 = distinct !{!31, !13}
!32 = distinct !{!32, !33}
!33 = !{!"llvm.loop.unroll.disable"}
!34 = distinct !{!34, !13}
!35 = distinct !{!35, !33}
!36 = distinct !{!36, !13}
!37 = distinct !{!37, !13}
!38 = distinct !{!38, !13}
!39 = distinct !{!39, !33}
!40 = distinct !{!40, !13}
!41 = distinct !{!41, !13}
!42 = distinct !{!42, !13}
!43 = distinct !{!43, !13, !44, !45}
!44 = !{!"llvm.loop.isvectorized", i32 1}
!45 = !{!"llvm.loop.unroll.runtime.disable"}
!46 = distinct !{!46, !13}
!47 = distinct !{!47, !13}
!48 = distinct !{!48, !13}
!49 = distinct !{!49, !13}
!50 = distinct !{!50, !13}
!51 = distinct !{!51, !13}
!52 = distinct !{!52, !13}
!53 = distinct !{!53, !13}
!54 = distinct !{!54, !13}
!55 = distinct !{!55, !13}
!56 = distinct !{!56, !13}
!57 = distinct !{!57, !13}
!58 = distinct !{!58, !13}
!59 = distinct !{!59, !13}
!60 = distinct !{!60, !13}
!61 = distinct !{!61, !13, !44}
!62 = distinct !{!62, !13}
!63 = distinct !{!63, !13}
