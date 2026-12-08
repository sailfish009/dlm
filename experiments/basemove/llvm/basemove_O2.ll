; ModuleID = 'src/basemove.c'
source_filename = "src/basemove.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

%struct.Th = type { i32, i32, [3 x i32], [32 x [32 x i32]] }

@.str = private unnamed_addr constant [7 x i8] c"--emit\00", align 1
@.str.1 = private unnamed_addr constant [8 x i8] c"--guard\00", align 1
@.str.2 = private unnamed_addr constant [7 x i8] c"--gmap\00", align 1
@ops = internal unnamed_addr global i64 0, align 8
@ptype = internal unnamed_addr global [32 x [32 x i32]] zeroinitializer, align 16
@.str.4 = private unnamed_addr constant [5 x i8] c"base\00", align 1
@.str.5 = private unnamed_addr constant [6 x i8] c"guard\00", align 1
@.str.6 = private unnamed_addr constant [6 x i8] c"split\00", align 1
@.str.7 = private unnamed_addr constant [8 x i8] c"retract\00", align 1
@.str.8 = private unnamed_addr constant [10 x i8] c"exception\00", align 1
@.str.9 = private unnamed_addr constant [7 x i8] c"random\00", align 1
@__const.main.names.rel = private unnamed_addr constant [6 x i32] [i32 trunc (i64 sub (i64 ptrtoint (ptr @.str.4 to i64), i64 ptrtoint (ptr @__const.main.names.rel to i64)) to i32), i32 trunc (i64 sub (i64 ptrtoint (ptr @.str.5 to i64), i64 ptrtoint (ptr @__const.main.names.rel to i64)) to i32), i32 trunc (i64 sub (i64 ptrtoint (ptr @.str.6 to i64), i64 ptrtoint (ptr @__const.main.names.rel to i64)) to i32), i32 trunc (i64 sub (i64 ptrtoint (ptr @.str.7 to i64), i64 ptrtoint (ptr @__const.main.names.rel to i64)) to i32), i32 trunc (i64 sub (i64 ptrtoint (ptr @.str.8 to i64), i64 ptrtoint (ptr @__const.main.names.rel to i64)) to i32), i32 trunc (i64 sub (i64 ptrtoint (ptr @.str.9 to i64), i64 ptrtoint (ptr @__const.main.names.rel to i64)) to i32)], align 4
@.str.10 = private unnamed_addr constant [85 x i8] c"BM labels=measured-obs,intended-by-construction N=%d sample=%d best_guard=%d split=(\00", align 1
@.str.11 = private unnamed_addr constant [5 x i8] c"%s%d\00", align 1
@.str.12 = private unnamed_addr constant [2 x i8] c",\00", align 1
@.str.13 = private unnamed_addr constant [1 x i8] zeroinitializer, align 1
@.str.14 = private unnamed_addr constant [19 x i8] c") random_guard=%d\0A\00", align 1
@ispair = internal unnamed_addr global [32 x [32 x i32]] zeroinitializer, align 16
@.str.16 = private unnamed_addr constant [46 x i8] c"BM %-9s %d/%d %d/%d %d/%d %d %llu %llu %d %d\0A\00", align 1
@.str.17 = private unnamed_addr constant [55 x i8] c"BM-SEL guard_search=%llu split_search=%llu total=%llu\0A\00", align 1
@.str.18 = private unnamed_addr constant [71 x i8] c"BM-NULL guards=%d opos_mean=%.2f ominus_viol_mean=%.2f hold_mean=%.2f\0A\00", align 1
@.str.19 = private unnamed_addr constant [33 x i8] c"BM-GMAP %d %d/%d %d/%d %d/%d %d\0A\00", align 1
@.str.21 = private unnamed_addr constant [2 x i8] c"w\00", align 1
@.str.22 = private unnamed_addr constant [70 x i8] c";; \EC\9E\90\EB\8F\99 \EC\83\9D\EC\84\B1: basemove.c --emit (\EC\84\A0\ED\83\9D \EC\9D\B4\EB\A1\A0 = add-guard g=%d)\0A\00", align 1
@.str.23 = private unnamed_addr constant [35 x i8] c"(define bm-n %d)\0A(define bm-g %d)\0A\00", align 1
@.str.24 = private unnamed_addr constant [21 x i8] c"(define bm-cls (list\00", align 1
@.str.25 = private unnamed_addr constant [4 x i8] c" %d\00", align 1
@.str.26 = private unnamed_addr constant [26 x i8] c"))\0A(define bm-edges (list\00", align 1
@.str.27 = private unnamed_addr constant [14 x i8] c" (list %d %d)\00", align 1
@.str.28 = private unnamed_addr constant [25 x i8] c"))\0A(define bm-opos (list\00", align 1
@.str.29 = private unnamed_addr constant [27 x i8] c"))\0A(define bm-ominus (list\00", align 1
@.str.30 = private unnamed_addr constant [4 x i8] c"))\0A\00", align 1
@.str.31 = private unnamed_addr constant [26 x i8] c"(define bm-receipts (list\00", align 1
@.str.32 = private unnamed_addr constant [25 x i8] c"))\0A(define bm-keep (list\00", align 1
@.str.33 = private unnamed_addr constant [45 x i8] c"BM-EMIT guard=%d receipts=%d keep_sample=%d\0A\00", align 1
@E = internal unnamed_addr global [32 x i64] zeroinitializer, align 16
@gdeg = internal unnamed_addr global [32 x i32] zeroinitializer, align 16
@rs = internal unnamed_addr global i64 -7046029254386353131, align 8
@str = private unnamed_addr constant [14 x i8] c"BM-SPLIT-NONE\00", align 1
@str.34 = private unnamed_addr constant [75 x i8] c"BM arm opos oneg_viol hold_ok/hold_tot dl sel_ops derive_ops receipts keep\00", align 1
@str.35 = private unnamed_addr constant [11 x i8] c"BM-SUMMARY\00", align 1

; Function Attrs: nofree nounwind sspstrong uwtable
define dso_local range(i32 0, 2) i32 @main(i32 noundef %0, ptr nofree noundef readonly captures(none) %1) local_unnamed_addr #0 {
  %3 = alloca [1024 x i32], align 16
  %4 = alloca %struct.Th, align 4
  %5 = alloca [3 x i32], align 4
  %6 = alloca [2 x i32], align 4
  %7 = alloca %struct.Th, align 4
  %8 = alloca [3 x i32], align 4
  %9 = alloca %struct.Th, align 4
  %10 = alloca [6 x %struct.Th], align 16
  %11 = alloca %struct.Th, align 16
  %12 = alloca %struct.Th, align 4
  %13 = alloca %struct.Th, align 4
  %14 = alloca %struct.Th, align 16
  %15 = alloca %struct.Th, align 4
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(256) @E, i8 0, i64 256, i1 false)
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(4096) @ispair, i8 0, i64 4096, i1 false)
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(4096) @ptype, i8 0, i64 4096, i1 false)
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(128) @gdeg, i8 0, i64 128, i1 false)
  %16 = load i64, ptr @rs, align 8
  br label %17

17:                                               ; preds = %22, %2
  %18 = phi i64 [ 0, %2 ], [ %23, %22 ]
  %19 = phi i64 [ %16, %2 ], [ %45, %22 ]
  %20 = getelementptr inbounds nuw [8 x i8], ptr @E, i64 %18
  %21 = getelementptr inbounds nuw [128 x i8], ptr @ispair, i64 %18
  br label %25

22:                                               ; preds = %44
  %23 = add nuw nsw i64 %18, 1
  %24 = icmp eq i64 %23, 32
  br i1 %24, label %49, label %17, !llvm.loop !9

25:                                               ; preds = %44, %17
  %26 = phi i64 [ 0, %17 ], [ %47, %44 ]
  %27 = phi i64 [ %19, %17 ], [ %45, %44 ]
  %28 = phi i64 [ %19, %17 ], [ %46, %44 ]
  %29 = icmp eq i64 %18, %26
  br i1 %29, label %44, label %30

30:                                               ; preds = %25
  %31 = shl i64 %28, 13
  %32 = xor i64 %31, %28
  %33 = lshr i64 %32, 7
  %34 = xor i64 %33, %32
  %35 = shl i64 %34, 17
  %36 = xor i64 %35, %34
  store i64 %36, ptr @rs, align 8, !tbaa !11
  %37 = urem i64 %36, 100
  %38 = icmp samesign ult i64 %37, 22
  br i1 %38, label %39, label %44

39:                                               ; preds = %30
  %40 = shl nuw nsw i64 1, %26
  %41 = load i64, ptr %20, align 8, !tbaa !11
  %42 = or i64 %41, %40
  store i64 %42, ptr %20, align 8, !tbaa !11
  %43 = getelementptr inbounds nuw [4 x i8], ptr %21, i64 %26
  store i32 1, ptr %43, align 4, !tbaa !13
  br label %44

44:                                               ; preds = %39, %30, %25
  %45 = phi i64 [ %27, %25 ], [ %36, %30 ], [ %36, %39 ]
  %46 = phi i64 [ %28, %25 ], [ %36, %30 ], [ %36, %39 ]
  %47 = add nuw nsw i64 %26, 1
  %48 = icmp eq i64 %47, 32
  br i1 %48, label %22, label %25, !llvm.loop !14

49:                                               ; preds = %22, %49
  %50 = phi i64 [ %92, %49 ], [ 0, %22 ]
  %51 = getelementptr inbounds nuw [128 x i8], ptr @ispair, i64 %50
  %52 = getelementptr inbounds nuw i8, ptr %51, i64 16
  %53 = load <4 x i32>, ptr %51, align 16, !tbaa !13
  %54 = load <4 x i32>, ptr %52, align 16, !tbaa !13
  %55 = icmp ne <4 x i32> %53, zeroinitializer
  %56 = icmp ne <4 x i32> %54, zeroinitializer
  %57 = zext <4 x i1> %55 to <4 x i32>
  %58 = zext <4 x i1> %56 to <4 x i32>
  %59 = getelementptr inbounds nuw i8, ptr %51, i64 32
  %60 = getelementptr inbounds nuw i8, ptr %51, i64 48
  %61 = load <4 x i32>, ptr %59, align 16, !tbaa !13
  %62 = load <4 x i32>, ptr %60, align 16, !tbaa !13
  %63 = icmp ne <4 x i32> %61, zeroinitializer
  %64 = icmp ne <4 x i32> %62, zeroinitializer
  %65 = zext <4 x i1> %63 to <4 x i32>
  %66 = zext <4 x i1> %64 to <4 x i32>
  %67 = add nuw nsw <4 x i32> %57, %65
  %68 = add nuw nsw <4 x i32> %58, %66
  %69 = getelementptr inbounds nuw i8, ptr %51, i64 64
  %70 = getelementptr inbounds nuw i8, ptr %51, i64 80
  %71 = load <4 x i32>, ptr %69, align 16, !tbaa !13
  %72 = load <4 x i32>, ptr %70, align 16, !tbaa !13
  %73 = icmp ne <4 x i32> %71, zeroinitializer
  %74 = icmp ne <4 x i32> %72, zeroinitializer
  %75 = zext <4 x i1> %73 to <4 x i32>
  %76 = zext <4 x i1> %74 to <4 x i32>
  %77 = add nuw nsw <4 x i32> %67, %75
  %78 = add nuw nsw <4 x i32> %68, %76
  %79 = getelementptr inbounds nuw i8, ptr %51, i64 96
  %80 = getelementptr inbounds nuw i8, ptr %51, i64 112
  %81 = load <4 x i32>, ptr %79, align 16, !tbaa !13
  %82 = load <4 x i32>, ptr %80, align 16, !tbaa !13
  %83 = icmp ne <4 x i32> %81, zeroinitializer
  %84 = icmp ne <4 x i32> %82, zeroinitializer
  %85 = zext <4 x i1> %83 to <4 x i32>
  %86 = zext <4 x i1> %84 to <4 x i32>
  %87 = add nuw nsw <4 x i32> %77, %85
  %88 = add nuw nsw <4 x i32> %78, %86
  %89 = add nuw nsw <4 x i32> %88, %87
  %90 = tail call i32 @llvm.vector.reduce.add.v4i32(<4 x i32> %89)
  %91 = getelementptr inbounds nuw [4 x i8], ptr @gdeg, i64 %50
  store i32 %90, ptr %91, align 4, !tbaa !13
  %92 = add nuw nsw i64 %50, 1
  %93 = icmp eq i64 %92, 32
  br i1 %93, label %94, label %49, !llvm.loop !15

94:                                               ; preds = %49
  call void @llvm.lifetime.start.p0(ptr nonnull %3) #11
  br label %95

95:                                               ; preds = %104, %94
  %96 = phi i64 [ 0, %94 ], [ %105, %104 ]
  %97 = phi i32 [ 0, %94 ], [ %132, %104 ]
  %98 = getelementptr inbounds nuw [128 x i8], ptr @ispair, i64 %96
  %99 = shl nuw nsw i64 %96, 5
  br label %107

100:                                              ; preds = %104
  %101 = icmp sgt i32 %132, 1
  br i1 %101, label %102, label %136

102:                                              ; preds = %100
  %103 = zext nneg i32 %132 to i64
  br label %143

104:                                              ; preds = %131
  %105 = add nuw nsw i64 %96, 1
  %106 = icmp eq i64 %105, 32
  br i1 %106, label %100, label %95, !llvm.loop !16

107:                                              ; preds = %131, %95
  %108 = phi i64 [ 0, %95 ], [ %133, %131 ]
  %109 = phi i32 [ %97, %95 ], [ %132, %131 ]
  %110 = getelementptr inbounds nuw [4 x i8], ptr %98, i64 %108
  %111 = load i32, ptr %110, align 8, !tbaa !13
  %112 = icmp eq i32 %111, 0
  br i1 %112, label %119, label %113

113:                                              ; preds = %107
  %114 = add nuw nsw i64 %108, %99
  %115 = add nsw i32 %109, 1
  %116 = sext i32 %109 to i64
  %117 = getelementptr inbounds [4 x i8], ptr %3, i64 %116
  %118 = trunc nuw nsw i64 %114 to i32
  store i32 %118, ptr %117, align 4, !tbaa !13
  br label %119

119:                                              ; preds = %113, %107
  %120 = phi i32 [ %115, %113 ], [ %109, %107 ]
  %121 = or disjoint i64 %108, 1
  %122 = getelementptr inbounds nuw [4 x i8], ptr %98, i64 %121
  %123 = load i32, ptr %122, align 4, !tbaa !13
  %124 = icmp eq i32 %123, 0
  br i1 %124, label %131, label %125

125:                                              ; preds = %119
  %126 = add nuw nsw i64 %121, %99
  %127 = add nsw i32 %120, 1
  %128 = sext i32 %120 to i64
  %129 = getelementptr inbounds [4 x i8], ptr %3, i64 %128
  %130 = trunc nuw nsw i64 %126 to i32
  store i32 %130, ptr %129, align 4, !tbaa !13
  br label %131

131:                                              ; preds = %125, %119
  %132 = phi i32 [ %127, %125 ], [ %120, %119 ]
  %133 = add nuw nsw i64 %108, 2
  %134 = icmp eq i64 %133, 32
  br i1 %134, label %104, label %107, !llvm.loop !17

135:                                              ; preds = %143
  store i64 %152, ptr @rs, align 8, !tbaa !11
  br label %138

136:                                              ; preds = %100
  %137 = icmp eq i32 %132, 1
  br i1 %137, label %138, label %174

138:                                              ; preds = %136, %135
  %139 = add nsw i32 %132, -1
  %140 = tail call i32 @llvm.umin.i32(i32 %139, i32 119)
  %141 = add nuw nsw i32 %140, 1
  %142 = zext nneg i32 %141 to i64
  br label %159

143:                                              ; preds = %143, %102
  %144 = phi i64 [ %103, %102 ], [ %146, %143 ]
  %145 = phi i64 [ %45, %102 ], [ %152, %143 ]
  %146 = add nsw i64 %144, -1
  %147 = shl i64 %145, 13
  %148 = xor i64 %147, %145
  %149 = lshr i64 %148, 7
  %150 = xor i64 %149, %148
  %151 = shl i64 %150, 17
  %152 = xor i64 %151, %150
  %153 = urem i64 %152, %144
  %154 = getelementptr inbounds nuw [4 x i8], ptr %3, i64 %146
  %155 = load i32, ptr %154, align 4, !tbaa !13
  %156 = getelementptr inbounds nuw [4 x i8], ptr %3, i64 %153
  %157 = load i32, ptr %156, align 4, !tbaa !13
  store i32 %157, ptr %154, align 4, !tbaa !13
  store i32 %155, ptr %156, align 4, !tbaa !13
  %158 = icmp samesign ugt i64 %144, 2
  br i1 %158, label %143, label %135, !llvm.loop !18

159:                                              ; preds = %159, %138
  %160 = phi i64 [ 0, %138 ], [ %172, %159 ]
  %161 = getelementptr inbounds nuw [4 x i8], ptr %3, i64 %160
  %162 = load i32, ptr %161, align 4, !tbaa !13
  %163 = sdiv i32 %162, 32
  %164 = srem i32 %162, 32
  %165 = and i32 %163, 3
  %166 = icmp eq i32 %165, 0
  %167 = select i1 %166, i32 2, i32 1
  %168 = sext i32 %163 to i64
  %169 = getelementptr inbounds [128 x i8], ptr @ptype, i64 %168
  %170 = sext i32 %164 to i64
  %171 = getelementptr inbounds [4 x i8], ptr %169, i64 %170
  store i32 %167, ptr %171, align 4, !tbaa !13
  %172 = add nuw nsw i64 %160, 1
  %173 = icmp eq i64 %172, %142
  br i1 %173, label %174, label %159, !llvm.loop !19

174:                                              ; preds = %159, %136
  call void @llvm.lifetime.end.p0(ptr nonnull %3) #11
  %175 = icmp sgt i32 %0, 1
  br i1 %175, label %187, label %178

176:                                              ; preds = %220
  %177 = icmp eq i32 %222, 0
  br label %178

178:                                              ; preds = %176, %174
  %179 = phi i1 [ true, %174 ], [ %177, %176 ]
  %180 = phi i32 [ -1, %174 ], [ %223, %176 ]
  %181 = phi ptr [ null, %174 ], [ %224, %176 ]
  store i64 0, ptr @ops, align 8, !tbaa !11
  %182 = getelementptr inbounds nuw i8, ptr %4, i64 4
  %183 = getelementptr inbounds nuw i8, ptr %4, i64 8
  %184 = getelementptr inbounds nuw i8, ptr %4, i64 12
  %185 = getelementptr inbounds nuw i8, ptr %4, i64 16
  %186 = getelementptr inbounds nuw i8, ptr %4, i64 20
  br label %244

187:                                              ; preds = %174, %220
  %188 = phi ptr [ %224, %220 ], [ null, %174 ]
  %189 = phi i32 [ %223, %220 ], [ -1, %174 ]
  %190 = phi i32 [ %222, %220 ], [ 0, %174 ]
  %191 = phi i32 [ %225, %220 ], [ 1, %174 ]
  %192 = sext i32 %191 to i64
  %193 = getelementptr inbounds [8 x i8], ptr %1, i64 %192
  %194 = load ptr, ptr %193, align 8, !tbaa !20
  %195 = tail call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %194, ptr noundef nonnull dereferenceable(7) @.str) #12
  %196 = icmp eq i32 %195, 0
  br i1 %196, label %197, label %204

197:                                              ; preds = %187
  %198 = add nsw i32 %191, 1
  %199 = icmp slt i32 %198, %0
  br i1 %199, label %200, label %204

200:                                              ; preds = %197
  %201 = sext i32 %198 to i64
  %202 = getelementptr inbounds [8 x i8], ptr %1, i64 %201
  %203 = load ptr, ptr %202, align 8, !tbaa !20
  br label %220

204:                                              ; preds = %197, %187
  %205 = tail call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %194, ptr noundef nonnull dereferenceable(8) @.str.1) #12
  %206 = icmp eq i32 %205, 0
  br i1 %206, label %207, label %216

207:                                              ; preds = %204
  %208 = add nsw i32 %191, 1
  %209 = icmp slt i32 %208, %0
  br i1 %209, label %210, label %216

210:                                              ; preds = %207
  %211 = sext i32 %208 to i64
  %212 = getelementptr inbounds [8 x i8], ptr %1, i64 %211
  %213 = load ptr, ptr %212, align 8, !tbaa !20
  %214 = tail call i64 @strtol(ptr noundef nonnull captures(none) %213, ptr noundef null, i32 noundef 10) #11, !inline_history !23
  %215 = trunc i64 %214 to i32
  br label %220

216:                                              ; preds = %207, %204
  %217 = tail call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %194, ptr noundef nonnull dereferenceable(7) @.str.2) #12
  %218 = icmp eq i32 %217, 0
  %219 = select i1 %218, i32 1, i32 %190
  br label %220

220:                                              ; preds = %216, %200, %210
  %221 = phi i32 [ %191, %216 ], [ %198, %200 ], [ %208, %210 ]
  %222 = phi i32 [ %219, %216 ], [ %190, %200 ], [ %190, %210 ]
  %223 = phi i32 [ %189, %216 ], [ %189, %200 ], [ %215, %210 ]
  %224 = phi ptr [ %188, %216 ], [ %203, %200 ], [ %188, %210 ]
  %225 = add nsw i32 %221, 1
  %226 = icmp slt i32 %225, %0
  br i1 %226, label %187, label %176, !llvm.loop !24

227:                                              ; preds = %283
  %228 = load i64, ptr @ops, align 8, !tbaa !11
  store i64 0, ptr @ops, align 8, !tbaa !11
  call void @llvm.lifetime.start.p0(ptr nonnull %5) #11
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 4 dereferenceable(12) %5, i8 -1, i64 12, i1 false)
  %229 = getelementptr inbounds nuw i8, ptr %8, i64 4
  %230 = getelementptr inbounds nuw i8, ptr %8, i64 8
  %231 = getelementptr inbounds nuw i8, ptr %9, i64 4
  %232 = getelementptr inbounds nuw i8, ptr %9, i64 8
  %233 = getelementptr inbounds nuw i8, ptr %9, i64 12
  %234 = getelementptr inbounds nuw i8, ptr %9, i64 16
  %235 = getelementptr inbounds nuw i8, ptr %9, i64 20
  %236 = getelementptr inbounds nuw i8, ptr %5, i64 8
  %237 = getelementptr inbounds nuw i8, ptr %6, i64 4
  %238 = getelementptr inbounds nuw i8, ptr %7, i64 4
  %239 = getelementptr inbounds nuw i8, ptr %7, i64 8
  %240 = getelementptr inbounds nuw i8, ptr %7, i64 12
  %241 = getelementptr inbounds nuw i8, ptr %7, i64 16
  %242 = getelementptr inbounds nuw i8, ptr %7, i64 20
  %243 = getelementptr inbounds nuw i8, ptr %5, i64 4
  br label %293

244:                                              ; preds = %178, %283
  %245 = phi i32 [ -1, %178 ], [ %290, %283 ]
  %246 = phi i32 [ 1073741824, %178 ], [ %288, %283 ]
  %247 = phi i32 [ 0, %178 ], [ %291, %283 ]
  call void @llvm.lifetime.start.p0(ptr nonnull %4) #11
  store i32 1, ptr %4, align 4, !tbaa !25
  store i32 1, ptr %182, align 4, !tbaa !27
  store i32 %247, ptr %183, align 4, !tbaa !13
  store i32 -1, ptr %184, align 4, !tbaa !13
  store i32 -1, ptr %185, align 4, !tbaa !13
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 4 dereferenceable(4096) %186, i8 0, i64 4096, i1 false)
  br label %248

248:                                              ; preds = %256, %244
  %249 = phi i64 [ 0, %244 ], [ %257, %256 ]
  %250 = phi i32 [ 0, %244 ], [ %279, %256 ]
  %251 = phi i32 [ 0, %244 ], [ %278, %256 ]
  %252 = phi i32 [ 0, %244 ], [ %280, %256 ]
  %253 = getelementptr inbounds nuw [128 x i8], ptr @ispair, i64 %249
  %254 = getelementptr inbounds nuw [128 x i8], ptr @ptype, i64 %249
  %255 = trunc nuw nsw i64 %249 to i32
  br label %259

256:                                              ; preds = %277
  %257 = add nuw nsw i64 %249, 1
  %258 = icmp eq i64 %257, 32
  br i1 %258, label %283, label %248, !llvm.loop !28

259:                                              ; preds = %277, %248
  %260 = phi i64 [ 0, %248 ], [ %281, %277 ]
  %261 = phi i32 [ %251, %248 ], [ %278, %277 ]
  %262 = phi i32 [ %250, %248 ], [ %279, %277 ]
  %263 = phi i32 [ %252, %248 ], [ %280, %277 ]
  %264 = getelementptr inbounds nuw [4 x i8], ptr %253, i64 %260
  %265 = load i32, ptr %264, align 4, !tbaa !13, !noalias !29
  %266 = icmp eq i32 %265, 0
  br i1 %266, label %277, label %267

267:                                              ; preds = %259
  %268 = trunc nuw nsw i64 %260 to i32
  %269 = call fastcc i32 @derives(ptr noundef nonnull readonly %4, i32 noundef %255, i32 noundef %268), !noalias !29
  %270 = getelementptr inbounds nuw [4 x i8], ptr %254, i64 %260
  %271 = load i32, ptr %270, align 4, !tbaa !13, !noalias !29
  switch i32 %271, label %277 [
    i32 1, label %272
    i32 2, label %275
  ]

272:                                              ; preds = %267
  %273 = add nsw i32 %261, 1
  %274 = add nsw i32 %269, %263
  br label %277

275:                                              ; preds = %267
  %276 = add nsw i32 %269, %262
  br label %277

277:                                              ; preds = %275, %272, %267, %259
  %278 = phi i32 [ %273, %272 ], [ %261, %259 ], [ %261, %275 ], [ %261, %267 ]
  %279 = phi i32 [ %262, %272 ], [ %262, %259 ], [ %276, %275 ], [ %262, %267 ]
  %280 = phi i32 [ %274, %272 ], [ %263, %259 ], [ %263, %275 ], [ %263, %267 ]
  %281 = add nuw nsw i64 %260, 1
  %282 = icmp eq i64 %281, 32
  br i1 %282, label %256, label %259, !llvm.loop !32

283:                                              ; preds = %256
  %284 = icmp ne i32 %280, %278
  %285 = icmp ne i32 %279, 0
  %286 = select i1 %284, i1 true, i1 %285
  %287 = icmp samesign ult i32 %246, 5
  %288 = select i1 %286, i32 %246, i32 4
  %289 = select i1 %286, i1 true, i1 %287
  %290 = select i1 %289, i32 %245, i32 %247
  call void @llvm.lifetime.end.p0(ptr nonnull %4) #11
  %291 = add nuw nsw i32 %247, 1
  %292 = icmp eq i32 %291, 13
  br i1 %292, label %227, label %244, !llvm.loop !33

293:                                              ; preds = %227, %305
  %294 = phi i32 [ -1, %227 ], [ %301, %305 ]
  %295 = phi i32 [ 2, %227 ], [ %307, %305 ]
  %296 = phi i32 [ -1, %227 ], [ %302, %305 ]
  %297 = icmp eq i32 %295, 2
  br label %313

298:                                              ; preds = %305
  store i32 %301, ptr %243, align 4
  store i32 -1, ptr %236, align 4
  store i32 %302, ptr %5, align 4
  %299 = load i64, ptr @ops, align 8, !tbaa !11
  store i64 0, ptr @ops, align 8, !tbaa !11
  br i1 %304, label %429, label %431

300:                                              ; preds = %322, %421
  %301 = phi i32 [ %422, %421 ], [ %319, %322 ]
  %302 = phi i32 [ %423, %421 ], [ %321, %322 ]
  %303 = phi i32 [ %424, %421 ], [ 0, %322 ]
  %304 = icmp eq i32 %303, 0
  br i1 %304, label %310, label %305, !llvm.loop !34

305:                                              ; preds = %310, %300
  %306 = phi i32 [ 0, %310 ], [ %303, %300 ]
  %307 = add nuw nsw i32 %295, 1
  %308 = icmp samesign ult i32 %295, 3
  %309 = and i1 %308, %304
  br i1 %309, label %293, label %298, !llvm.loop !35

310:                                              ; preds = %300
  %311 = add nuw nsw i32 %314, 1
  %312 = icmp samesign ugt i32 %314, 11
  br i1 %312, label %305, label %313, !llvm.loop !34

313:                                              ; preds = %293, %310
  %314 = phi i32 [ 1, %293 ], [ %311, %310 ]
  %315 = phi i32 [ %296, %293 ], [ %302, %310 ]
  %316 = phi i32 [ 0, %293 ], [ %314, %310 ]
  %317 = phi i32 [ %294, %293 ], [ %301, %310 ]
  br label %318

318:                                              ; preds = %313, %421
  %319 = phi i32 [ %422, %421 ], [ %317, %313 ]
  %320 = phi i32 [ %425, %421 ], [ %314, %313 ]
  %321 = phi i32 [ %423, %421 ], [ %315, %313 ]
  br i1 %297, label %324, label %322

322:                                              ; preds = %318
  %323 = icmp samesign ult i32 %320, 12
  br i1 %323, label %372, label %300

324:                                              ; preds = %318
  call void @llvm.lifetime.start.p0(ptr nonnull %6) #11
  store i32 %316, ptr %6, align 4, !tbaa !13
  store i32 %320, ptr %237, align 4, !tbaa !13
  call void @llvm.lifetime.start.p0(ptr nonnull %7) #11
  store i32 2, ptr %7, align 4, !tbaa !25
  store i32 2, ptr %238, align 4, !tbaa !27
  store i32 %316, ptr %239, align 4, !tbaa !13
  store i32 %320, ptr %240, align 4, !tbaa !13
  store i32 -1, ptr %241, align 4, !tbaa !13
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 4 dereferenceable(4096) %242, i8 0, i64 4096, i1 false)
  br label %325

325:                                              ; preds = %333, %324
  %326 = phi i64 [ 0, %324 ], [ %334, %333 ]
  %327 = phi i32 [ 0, %324 ], [ %356, %333 ]
  %328 = phi i32 [ 0, %324 ], [ %355, %333 ]
  %329 = phi i32 [ 0, %324 ], [ %357, %333 ]
  %330 = getelementptr inbounds nuw [128 x i8], ptr @ispair, i64 %326
  %331 = getelementptr inbounds nuw [128 x i8], ptr @ptype, i64 %326
  %332 = trunc nuw nsw i64 %326 to i32
  br label %336

333:                                              ; preds = %354
  %334 = add nuw nsw i64 %326, 1
  %335 = icmp eq i64 %334, 32
  br i1 %335, label %360, label %325, !llvm.loop !28

336:                                              ; preds = %354, %325
  %337 = phi i64 [ 0, %325 ], [ %358, %354 ]
  %338 = phi i32 [ %328, %325 ], [ %355, %354 ]
  %339 = phi i32 [ %327, %325 ], [ %356, %354 ]
  %340 = phi i32 [ %329, %325 ], [ %357, %354 ]
  %341 = getelementptr inbounds nuw [4 x i8], ptr %330, i64 %337
  %342 = load i32, ptr %341, align 4, !tbaa !13, !noalias !36
  %343 = icmp eq i32 %342, 0
  br i1 %343, label %354, label %344

344:                                              ; preds = %336
  %345 = trunc nuw nsw i64 %337 to i32
  %346 = call fastcc i32 @derives(ptr noundef nonnull readonly %7, i32 noundef %332, i32 noundef %345), !noalias !36
  %347 = getelementptr inbounds nuw [4 x i8], ptr %331, i64 %337
  %348 = load i32, ptr %347, align 4, !tbaa !13, !noalias !36
  switch i32 %348, label %354 [
    i32 1, label %349
    i32 2, label %352
  ]

349:                                              ; preds = %344
  %350 = add nsw i32 %338, 1
  %351 = add nsw i32 %346, %340
  br label %354

352:                                              ; preds = %344
  %353 = add nsw i32 %346, %339
  br label %354

354:                                              ; preds = %352, %349, %344, %336
  %355 = phi i32 [ %350, %349 ], [ %338, %336 ], [ %338, %352 ], [ %338, %344 ]
  %356 = phi i32 [ %339, %349 ], [ %339, %336 ], [ %353, %352 ], [ %339, %344 ]
  %357 = phi i32 [ %351, %349 ], [ %340, %336 ], [ %340, %352 ], [ %340, %344 ]
  %358 = add nuw nsw i64 %337, 1
  %359 = icmp eq i64 %358, 32
  br i1 %359, label %333, label %336, !llvm.loop !32

360:                                              ; preds = %333
  %361 = icmp ne i32 %357, %355
  %362 = icmp ne i32 %356, 0
  %363 = select i1 %361, i1 true, i1 %362
  br i1 %363, label %368, label %364

364:                                              ; preds = %360
  %365 = call fastcc i32 @nonredundant(ptr noundef %6, i32 noundef 2)
  %366 = icmp eq i32 %365, 0
  br i1 %366, label %368, label %367

367:                                              ; preds = %364
  br label %368

368:                                              ; preds = %367, %364, %360
  %369 = phi i32 [ %320, %367 ], [ %319, %364 ], [ %319, %360 ]
  %370 = phi i32 [ %316, %367 ], [ %321, %364 ], [ %321, %360 ]
  %371 = phi i32 [ 2, %367 ], [ 0, %364 ], [ 0, %360 ]
  call void @llvm.lifetime.end.p0(ptr nonnull %7) #11
  call void @llvm.lifetime.end.p0(ptr nonnull %6) #11
  br label %421

372:                                              ; preds = %322, %419
  %373 = phi i32 [ %374, %419 ], [ %320, %322 ]
  %374 = add nuw nsw i32 %373, 1
  call void @llvm.lifetime.start.p0(ptr nonnull %8) #11
  store i32 %316, ptr %8, align 4, !tbaa !13
  store i32 %320, ptr %229, align 4, !tbaa !13
  store i32 %374, ptr %230, align 4, !tbaa !13
  call void @llvm.lifetime.start.p0(ptr nonnull %9) #11
  store i32 2, ptr %9, align 4, !tbaa !25
  store i32 3, ptr %231, align 4, !tbaa !27
  store i32 %316, ptr %232, align 4, !tbaa !13
  store i32 %320, ptr %233, align 4, !tbaa !13
  store i32 %374, ptr %234, align 4, !tbaa !13
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 4 dereferenceable(4096) %235, i8 0, i64 4096, i1 false)
  br label %375

375:                                              ; preds = %383, %372
  %376 = phi i64 [ 0, %372 ], [ %384, %383 ]
  %377 = phi i32 [ 0, %372 ], [ %406, %383 ]
  %378 = phi i32 [ 0, %372 ], [ %405, %383 ]
  %379 = phi i32 [ 0, %372 ], [ %407, %383 ]
  %380 = getelementptr inbounds nuw [128 x i8], ptr @ispair, i64 %376
  %381 = getelementptr inbounds nuw [128 x i8], ptr @ptype, i64 %376
  %382 = trunc nuw nsw i64 %376 to i32
  br label %386

383:                                              ; preds = %404
  %384 = add nuw nsw i64 %376, 1
  %385 = icmp eq i64 %384, 32
  br i1 %385, label %410, label %375, !llvm.loop !28

386:                                              ; preds = %404, %375
  %387 = phi i64 [ 0, %375 ], [ %408, %404 ]
  %388 = phi i32 [ %378, %375 ], [ %405, %404 ]
  %389 = phi i32 [ %377, %375 ], [ %406, %404 ]
  %390 = phi i32 [ %379, %375 ], [ %407, %404 ]
  %391 = getelementptr inbounds nuw [4 x i8], ptr %380, i64 %387
  %392 = load i32, ptr %391, align 4, !tbaa !13, !noalias !39
  %393 = icmp eq i32 %392, 0
  br i1 %393, label %404, label %394

394:                                              ; preds = %386
  %395 = trunc nuw nsw i64 %387 to i32
  %396 = call fastcc i32 @derives(ptr noundef nonnull readonly %9, i32 noundef %382, i32 noundef %395), !noalias !39
  %397 = getelementptr inbounds nuw [4 x i8], ptr %381, i64 %387
  %398 = load i32, ptr %397, align 4, !tbaa !13, !noalias !39
  switch i32 %398, label %404 [
    i32 1, label %399
    i32 2, label %402
  ]

399:                                              ; preds = %394
  %400 = add nsw i32 %388, 1
  %401 = add nsw i32 %396, %390
  br label %404

402:                                              ; preds = %394
  %403 = add nsw i32 %396, %389
  br label %404

404:                                              ; preds = %402, %399, %394, %386
  %405 = phi i32 [ %400, %399 ], [ %388, %386 ], [ %388, %402 ], [ %388, %394 ]
  %406 = phi i32 [ %389, %399 ], [ %389, %386 ], [ %403, %402 ], [ %389, %394 ]
  %407 = phi i32 [ %401, %399 ], [ %390, %386 ], [ %390, %402 ], [ %390, %394 ]
  %408 = add nuw nsw i64 %387, 1
  %409 = icmp eq i64 %408, 32
  br i1 %409, label %383, label %386, !llvm.loop !32

410:                                              ; preds = %383
  %411 = icmp ne i32 %407, %405
  %412 = icmp ne i32 %406, 0
  %413 = select i1 %411, i1 true, i1 %412
  br i1 %413, label %419, label %414

414:                                              ; preds = %410
  %415 = call fastcc i32 @nonredundant(ptr noundef %8, i32 noundef 3)
  %416 = icmp eq i32 %415, 0
  br i1 %416, label %419, label %417

417:                                              ; preds = %414
  call void @llvm.lifetime.end.p0(ptr nonnull %9) #11
  call void @llvm.lifetime.end.p0(ptr nonnull %8) #11
  store i32 %320, ptr %243, align 4
  store i32 %374, ptr %236, align 4
  store i32 %316, ptr %5, align 4
  %418 = load i64, ptr @ops, align 8, !tbaa !11
  store i64 0, ptr @ops, align 8, !tbaa !11
  br label %431

419:                                              ; preds = %414, %410
  call void @llvm.lifetime.end.p0(ptr nonnull %9) #11
  call void @llvm.lifetime.end.p0(ptr nonnull %8) #11
  %420 = icmp samesign ult i32 %373, 11
  br i1 %420, label %372, label %421, !llvm.loop !42

421:                                              ; preds = %419, %368
  %422 = phi i32 [ %369, %368 ], [ %319, %419 ]
  %423 = phi i32 [ %370, %368 ], [ %321, %419 ]
  %424 = phi i32 [ %371, %368 ], [ 0, %419 ]
  %425 = add nuw nsw i32 %320, 1
  %426 = icmp samesign ult i32 %320, 12
  %427 = icmp eq i32 %424, 0
  %428 = and i1 %426, %427
  br i1 %428, label %318, label %300, !llvm.loop !43

429:                                              ; preds = %298
  %430 = tail call i32 @puts(ptr nonnull dereferenceable(1) @str)
  br label %1115

431:                                              ; preds = %417, %298
  %432 = phi i64 [ %418, %417 ], [ %299, %298 ]
  %433 = phi i32 [ 3, %417 ], [ %306, %298 ]
  %434 = phi i32 [ %316, %417 ], [ %302, %298 ]
  %435 = phi i32 [ %320, %417 ], [ %301, %298 ]
  %436 = phi i32 [ %374, %417 ], [ -1, %298 ]
  %437 = load i64, ptr @rs, align 8, !tbaa !11
  %438 = shl i64 %437, 13
  %439 = xor i64 %438, %437
  %440 = lshr i64 %439, 7
  %441 = xor i64 %440, %439
  %442 = shl i64 %441, 17
  %443 = xor i64 %442, %441
  store i64 %443, ptr @rs, align 8, !tbaa !11
  %444 = urem i64 %443, 13
  %445 = trunc nuw nsw i64 %444 to i32
  call void @llvm.lifetime.start.p0(ptr nonnull %10) #11
  %446 = getelementptr inbounds nuw i8, ptr %10, i64 4
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(24696) %10, i8 0, i64 24696, i1 false)
  store <4 x i32> <i32 1, i32 -1, i32 -1, i32 -1>, ptr %446, align 4, !tbaa !13
  %447 = getelementptr inbounds nuw i8, ptr %10, i64 20
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 4 dereferenceable(4096) %447, i8 0, i64 4096, i1 false)
  %448 = getelementptr inbounds nuw i8, ptr %10, i64 4116
  %449 = tail call i32 @llvm.smax.i32(i32 %290, i32 0)
  store i32 1, ptr %448, align 4, !tbaa !25
  %450 = getelementptr inbounds nuw i8, ptr %10, i64 4120
  store i32 1, ptr %450, align 8, !tbaa !27
  %451 = getelementptr inbounds nuw i8, ptr %10, i64 4124
  store i32 %449, ptr %451, align 4, !tbaa !13
  %452 = getelementptr inbounds nuw i8, ptr %10, i64 4128
  store i32 -1, ptr %452, align 16, !tbaa !13
  %453 = getelementptr inbounds nuw i8, ptr %10, i64 4132
  store i32 -1, ptr %453, align 4, !tbaa !13
  %454 = getelementptr inbounds nuw i8, ptr %10, i64 4136
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(4096) %454, i8 0, i64 4096, i1 false)
  %455 = icmp eq i32 %433, 2
  %456 = getelementptr inbounds nuw i8, ptr %10, i64 8232
  store i32 2, ptr %456, align 8, !tbaa !25
  %457 = getelementptr inbounds nuw i8, ptr %10, i64 8236
  %458 = getelementptr inbounds nuw i8, ptr %10, i64 8240
  %459 = getelementptr inbounds nuw i8, ptr %10, i64 8244
  br i1 %455, label %460, label %461

460:                                              ; preds = %431
  store i32 2, ptr %457, align 4, !tbaa !27
  store i32 %434, ptr %458, align 16, !tbaa !13
  store i32 %435, ptr %459, align 4, !tbaa !13
  br label %467

461:                                              ; preds = %431
  store i32 %433, ptr %457, align 4, !tbaa !27
  %462 = icmp eq i32 %433, 0
  br i1 %462, label %463, label %464

463:                                              ; preds = %461
  store i32 -1, ptr %458, align 16, !tbaa !13
  store i32 -1, ptr %459, align 4, !tbaa !13
  br label %467

464:                                              ; preds = %461
  store i32 %434, ptr %458, align 16, !tbaa !13
  store i32 %435, ptr %459, align 4, !tbaa !13
  %465 = icmp samesign ugt i32 %433, 2
  %466 = select i1 %465, i32 %436, i32 -1
  br label %467

467:                                              ; preds = %463, %464, %460
  %468 = phi i32 [ -1, %460 ], [ -1, %463 ], [ %466, %464 ]
  %469 = getelementptr inbounds nuw i8, ptr %10, i64 8248
  store i32 %468, ptr %469, align 8, !tbaa !13
  %470 = getelementptr inbounds nuw i8, ptr %10, i64 8252
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 4 dereferenceable(4096) %470, i8 0, i64 4096, i1 false)
  %471 = getelementptr inbounds nuw i8, ptr %10, i64 12348
  store <4 x i32> <i32 3, i32 1, i32 -1, i32 -1>, ptr %471, align 4, !tbaa !13
  %472 = getelementptr inbounds nuw i8, ptr %10, i64 12364
  store i32 -1, ptr %472, align 4, !tbaa !13
  %473 = getelementptr inbounds nuw i8, ptr %10, i64 12368
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(4096) %473, i8 0, i64 4096, i1 false)
  %474 = getelementptr inbounds nuw i8, ptr %10, i64 16464
  store <4 x i32> <i32 4, i32 1, i32 -1, i32 -1>, ptr %474, align 16, !tbaa !13
  %475 = getelementptr inbounds nuw i8, ptr %10, i64 16480
  store i32 -1, ptr %475, align 16, !tbaa !13
  %476 = getelementptr inbounds nuw i8, ptr %10, i64 16484
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 4 dereferenceable(4096) %476, i8 0, i64 4096, i1 false)
  %477 = getelementptr inbounds nuw i8, ptr %10, i64 20580
  store i32 1, ptr %477, align 4, !tbaa !25
  %478 = getelementptr inbounds nuw i8, ptr %10, i64 20584
  store i32 1, ptr %478, align 8, !tbaa !27
  %479 = getelementptr inbounds nuw i8, ptr %10, i64 20588
  store i32 %445, ptr %479, align 4, !tbaa !13
  %480 = getelementptr inbounds nuw i8, ptr %10, i64 20592
  store i32 -1, ptr %480, align 16, !tbaa !13
  %481 = getelementptr inbounds nuw i8, ptr %10, i64 20596
  store i32 -1, ptr %481, align 4, !tbaa !13
  %482 = getelementptr inbounds nuw i8, ptr %10, i64 20600
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 8 dereferenceable(4096) %482, i8 0, i64 4096, i1 false)
  br label %483

483:                                              ; preds = %467, %636
  %484 = phi i64 [ 0, %467 ], [ %637, %636 ]
  %485 = getelementptr inbounds nuw [128 x i8], ptr @ptype, i64 %484
  %486 = getelementptr inbounds nuw [128 x i8], ptr %476, i64 %484
  %487 = getelementptr inbounds nuw i8, ptr %485, i64 16
  %488 = load <4 x i32>, ptr %485, align 16, !tbaa !13
  %489 = load <4 x i32>, ptr %487, align 16, !tbaa !13
  %490 = icmp eq <4 x i32> %488, splat (i32 2)
  %491 = icmp eq <4 x i32> %489, splat (i32 2)
  %492 = extractelement <4 x i1> %490, i64 0
  br i1 %492, label %493, label %494

493:                                              ; preds = %483
  store i32 1, ptr %486, align 4, !tbaa !13
  br label %494

494:                                              ; preds = %493, %483
  %495 = extractelement <4 x i1> %490, i64 1
  br i1 %495, label %496, label %498

496:                                              ; preds = %494
  %497 = getelementptr inbounds nuw i8, ptr %486, i64 4
  store i32 1, ptr %497, align 8, !tbaa !13
  br label %498

498:                                              ; preds = %496, %494
  %499 = extractelement <4 x i1> %490, i64 2
  br i1 %499, label %500, label %502

500:                                              ; preds = %498
  %501 = getelementptr inbounds nuw i8, ptr %486, i64 8
  store i32 1, ptr %501, align 4, !tbaa !13
  br label %502

502:                                              ; preds = %500, %498
  %503 = extractelement <4 x i1> %490, i64 3
  br i1 %503, label %504, label %506

504:                                              ; preds = %502
  %505 = getelementptr inbounds nuw i8, ptr %486, i64 12
  store i32 1, ptr %505, align 16, !tbaa !13
  br label %506

506:                                              ; preds = %504, %502
  %507 = extractelement <4 x i1> %491, i64 0
  br i1 %507, label %508, label %510

508:                                              ; preds = %506
  %509 = getelementptr inbounds nuw i8, ptr %486, i64 16
  store i32 1, ptr %509, align 4, !tbaa !13
  br label %510

510:                                              ; preds = %508, %506
  %511 = extractelement <4 x i1> %491, i64 1
  br i1 %511, label %512, label %514

512:                                              ; preds = %510
  %513 = getelementptr inbounds nuw i8, ptr %486, i64 20
  store i32 1, ptr %513, align 8, !tbaa !13
  br label %514

514:                                              ; preds = %512, %510
  %515 = extractelement <4 x i1> %491, i64 2
  br i1 %515, label %516, label %518

516:                                              ; preds = %514
  %517 = getelementptr inbounds nuw i8, ptr %486, i64 24
  store i32 1, ptr %517, align 4, !tbaa !13
  br label %518

518:                                              ; preds = %516, %514
  %519 = extractelement <4 x i1> %491, i64 3
  br i1 %519, label %520, label %522

520:                                              ; preds = %518
  %521 = getelementptr inbounds nuw i8, ptr %486, i64 28
  store i32 1, ptr %521, align 16, !tbaa !13
  br label %522

522:                                              ; preds = %520, %518
  %523 = getelementptr inbounds nuw i8, ptr %485, i64 32
  %524 = getelementptr inbounds nuw i8, ptr %485, i64 48
  %525 = load <4 x i32>, ptr %523, align 16, !tbaa !13
  %526 = load <4 x i32>, ptr %524, align 16, !tbaa !13
  %527 = icmp eq <4 x i32> %525, splat (i32 2)
  %528 = icmp eq <4 x i32> %526, splat (i32 2)
  %529 = extractelement <4 x i1> %527, i64 0
  br i1 %529, label %530, label %532

530:                                              ; preds = %522
  %531 = getelementptr inbounds nuw i8, ptr %486, i64 32
  store i32 1, ptr %531, align 4, !tbaa !13
  br label %532

532:                                              ; preds = %530, %522
  %533 = extractelement <4 x i1> %527, i64 1
  br i1 %533, label %534, label %536

534:                                              ; preds = %532
  %535 = getelementptr inbounds nuw i8, ptr %486, i64 36
  store i32 1, ptr %535, align 8, !tbaa !13
  br label %536

536:                                              ; preds = %534, %532
  %537 = extractelement <4 x i1> %527, i64 2
  br i1 %537, label %538, label %540

538:                                              ; preds = %536
  %539 = getelementptr inbounds nuw i8, ptr %486, i64 40
  store i32 1, ptr %539, align 4, !tbaa !13
  br label %540

540:                                              ; preds = %538, %536
  %541 = extractelement <4 x i1> %527, i64 3
  br i1 %541, label %542, label %544

542:                                              ; preds = %540
  %543 = getelementptr inbounds nuw i8, ptr %486, i64 44
  store i32 1, ptr %543, align 16, !tbaa !13
  br label %544

544:                                              ; preds = %542, %540
  %545 = extractelement <4 x i1> %528, i64 0
  br i1 %545, label %546, label %548

546:                                              ; preds = %544
  %547 = getelementptr inbounds nuw i8, ptr %486, i64 48
  store i32 1, ptr %547, align 4, !tbaa !13
  br label %548

548:                                              ; preds = %546, %544
  %549 = extractelement <4 x i1> %528, i64 1
  br i1 %549, label %550, label %552

550:                                              ; preds = %548
  %551 = getelementptr inbounds nuw i8, ptr %486, i64 52
  store i32 1, ptr %551, align 8, !tbaa !13
  br label %552

552:                                              ; preds = %550, %548
  %553 = extractelement <4 x i1> %528, i64 2
  br i1 %553, label %554, label %556

554:                                              ; preds = %552
  %555 = getelementptr inbounds nuw i8, ptr %486, i64 56
  store i32 1, ptr %555, align 4, !tbaa !13
  br label %556

556:                                              ; preds = %554, %552
  %557 = extractelement <4 x i1> %528, i64 3
  br i1 %557, label %558, label %560

558:                                              ; preds = %556
  %559 = getelementptr inbounds nuw i8, ptr %486, i64 60
  store i32 1, ptr %559, align 16, !tbaa !13
  br label %560

560:                                              ; preds = %558, %556
  %561 = getelementptr inbounds nuw i8, ptr %485, i64 64
  %562 = getelementptr inbounds nuw i8, ptr %485, i64 80
  %563 = load <4 x i32>, ptr %561, align 16, !tbaa !13
  %564 = load <4 x i32>, ptr %562, align 16, !tbaa !13
  %565 = icmp eq <4 x i32> %563, splat (i32 2)
  %566 = icmp eq <4 x i32> %564, splat (i32 2)
  %567 = extractelement <4 x i1> %565, i64 0
  br i1 %567, label %568, label %570

568:                                              ; preds = %560
  %569 = getelementptr inbounds nuw i8, ptr %486, i64 64
  store i32 1, ptr %569, align 4, !tbaa !13
  br label %570

570:                                              ; preds = %568, %560
  %571 = extractelement <4 x i1> %565, i64 1
  br i1 %571, label %572, label %574

572:                                              ; preds = %570
  %573 = getelementptr inbounds nuw i8, ptr %486, i64 68
  store i32 1, ptr %573, align 8, !tbaa !13
  br label %574

574:                                              ; preds = %572, %570
  %575 = extractelement <4 x i1> %565, i64 2
  br i1 %575, label %576, label %578

576:                                              ; preds = %574
  %577 = getelementptr inbounds nuw i8, ptr %486, i64 72
  store i32 1, ptr %577, align 4, !tbaa !13
  br label %578

578:                                              ; preds = %576, %574
  %579 = extractelement <4 x i1> %565, i64 3
  br i1 %579, label %580, label %582

580:                                              ; preds = %578
  %581 = getelementptr inbounds nuw i8, ptr %486, i64 76
  store i32 1, ptr %581, align 16, !tbaa !13
  br label %582

582:                                              ; preds = %580, %578
  %583 = extractelement <4 x i1> %566, i64 0
  br i1 %583, label %584, label %586

584:                                              ; preds = %582
  %585 = getelementptr inbounds nuw i8, ptr %486, i64 80
  store i32 1, ptr %585, align 4, !tbaa !13
  br label %586

586:                                              ; preds = %584, %582
  %587 = extractelement <4 x i1> %566, i64 1
  br i1 %587, label %588, label %590

588:                                              ; preds = %586
  %589 = getelementptr inbounds nuw i8, ptr %486, i64 84
  store i32 1, ptr %589, align 8, !tbaa !13
  br label %590

590:                                              ; preds = %588, %586
  %591 = extractelement <4 x i1> %566, i64 2
  br i1 %591, label %592, label %594

592:                                              ; preds = %590
  %593 = getelementptr inbounds nuw i8, ptr %486, i64 88
  store i32 1, ptr %593, align 4, !tbaa !13
  br label %594

594:                                              ; preds = %592, %590
  %595 = extractelement <4 x i1> %566, i64 3
  br i1 %595, label %596, label %598

596:                                              ; preds = %594
  %597 = getelementptr inbounds nuw i8, ptr %486, i64 92
  store i32 1, ptr %597, align 16, !tbaa !13
  br label %598

598:                                              ; preds = %596, %594
  %599 = getelementptr inbounds nuw i8, ptr %485, i64 96
  %600 = getelementptr inbounds nuw i8, ptr %485, i64 112
  %601 = load <4 x i32>, ptr %599, align 16, !tbaa !13
  %602 = load <4 x i32>, ptr %600, align 16, !tbaa !13
  %603 = icmp eq <4 x i32> %601, splat (i32 2)
  %604 = icmp eq <4 x i32> %602, splat (i32 2)
  %605 = extractelement <4 x i1> %603, i64 0
  br i1 %605, label %606, label %608

606:                                              ; preds = %598
  %607 = getelementptr inbounds nuw i8, ptr %486, i64 96
  store i32 1, ptr %607, align 4, !tbaa !13
  br label %608

608:                                              ; preds = %606, %598
  %609 = extractelement <4 x i1> %603, i64 1
  br i1 %609, label %610, label %612

610:                                              ; preds = %608
  %611 = getelementptr inbounds nuw i8, ptr %486, i64 100
  store i32 1, ptr %611, align 8, !tbaa !13
  br label %612

612:                                              ; preds = %610, %608
  %613 = extractelement <4 x i1> %603, i64 2
  br i1 %613, label %614, label %616

614:                                              ; preds = %612
  %615 = getelementptr inbounds nuw i8, ptr %486, i64 104
  store i32 1, ptr %615, align 4, !tbaa !13
  br label %616

616:                                              ; preds = %614, %612
  %617 = extractelement <4 x i1> %603, i64 3
  br i1 %617, label %618, label %620

618:                                              ; preds = %616
  %619 = getelementptr inbounds nuw i8, ptr %486, i64 108
  store i32 1, ptr %619, align 16, !tbaa !13
  br label %620

620:                                              ; preds = %618, %616
  %621 = extractelement <4 x i1> %604, i64 0
  br i1 %621, label %622, label %624

622:                                              ; preds = %620
  %623 = getelementptr inbounds nuw i8, ptr %486, i64 112
  store i32 1, ptr %623, align 4, !tbaa !13
  br label %624

624:                                              ; preds = %622, %620
  %625 = extractelement <4 x i1> %604, i64 1
  br i1 %625, label %626, label %628

626:                                              ; preds = %624
  %627 = getelementptr inbounds nuw i8, ptr %486, i64 116
  store i32 1, ptr %627, align 8, !tbaa !13
  br label %628

628:                                              ; preds = %626, %624
  %629 = extractelement <4 x i1> %604, i64 2
  br i1 %629, label %630, label %632

630:                                              ; preds = %628
  %631 = getelementptr inbounds nuw i8, ptr %486, i64 120
  store i32 1, ptr %631, align 4, !tbaa !13
  br label %632

632:                                              ; preds = %630, %628
  %633 = extractelement <4 x i1> %604, i64 3
  br i1 %633, label %634, label %636

634:                                              ; preds = %632
  %635 = getelementptr inbounds nuw i8, ptr %486, i64 124
  store i32 1, ptr %635, align 16, !tbaa !13
  br label %636

636:                                              ; preds = %634, %632
  %637 = add nuw nsw i64 %484, 1
  %638 = icmp eq i64 %637, 32
  br i1 %638, label %639, label %483, !llvm.loop !44

639:                                              ; preds = %636
  %640 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.10, i32 noundef 32, i32 noundef 120, i32 noundef %290)
  %641 = icmp sgt i32 %433, 0
  br i1 %641, label %642, label %645

642:                                              ; preds = %639
  %643 = zext nneg i32 %433 to i64
  %644 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.11, ptr noundef nonnull @.str.13, i32 noundef %434)
  br label %650

645:                                              ; preds = %650, %639
  %646 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.14, i32 noundef %445)
  %647 = tail call i32 @puts(ptr nonnull dereferenceable(1) @str.34)
  %648 = getelementptr inbounds nuw i8, ptr %11, i64 16
  %649 = getelementptr inbounds nuw i8, ptr %11, i64 20
  br label %665

650:                                              ; preds = %642, %650
  %651 = phi i64 [ 1, %642 ], [ %655, %650 ]
  %652 = getelementptr inbounds nuw [4 x i8], ptr %5, i64 %651
  %653 = load i32, ptr %652, align 4, !tbaa !13
  %654 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.11, ptr noundef nonnull @.str.12, i32 noundef %653)
  %655 = add nuw nsw i64 %651, 1
  %656 = icmp eq i64 %655, %643
  br i1 %656, label %645, label %650, !llvm.loop !45

657:                                              ; preds = %793
  %658 = add i64 %432, %228
  %659 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.17, i64 noundef %228, i64 noundef %432, i64 noundef %658)
  %660 = getelementptr inbounds nuw i8, ptr %12, i64 4
  %661 = getelementptr inbounds nuw i8, ptr %12, i64 8
  %662 = getelementptr inbounds nuw i8, ptr %12, i64 12
  %663 = getelementptr inbounds nuw i8, ptr %12, i64 16
  %664 = getelementptr inbounds nuw i8, ptr %12, i64 20
  br label %839

665:                                              ; preds = %645, %793
  %666 = phi i64 [ 0, %645 ], [ %796, %793 ]
  store i64 0, ptr @ops, align 8, !tbaa !11
  %667 = getelementptr inbounds nuw [4116 x i8], ptr %10, i64 %666
  br label %668

668:                                              ; preds = %682, %665
  %669 = phi i64 [ 0, %665 ], [ %683, %682 ]
  %670 = phi i32 [ 0, %665 ], [ %717, %682 ]
  %671 = phi i32 [ 0, %665 ], [ %716, %682 ]
  %672 = phi i32 [ 0, %665 ], [ %715, %682 ]
  %673 = phi i32 [ 0, %665 ], [ %714, %682 ]
  %674 = phi i32 [ 0, %665 ], [ %713, %682 ]
  %675 = phi i32 [ 0, %665 ], [ %718, %682 ]
  %676 = getelementptr inbounds nuw [128 x i8], ptr @ispair, i64 %669
  %677 = getelementptr inbounds nuw [128 x i8], ptr @ptype, i64 %669
  %678 = trunc nuw nsw i64 %669 to i32
  %679 = and i32 %678, 3
  %680 = icmp ne i32 %679, 0
  %681 = zext i1 %680 to i32
  br label %685

682:                                              ; preds = %712
  %683 = add nuw nsw i64 %669, 1
  %684 = icmp eq i64 %683, 32
  br i1 %684, label %721, label %668, !llvm.loop !28

685:                                              ; preds = %712, %668
  %686 = phi i64 [ 0, %668 ], [ %719, %712 ]
  %687 = phi i32 [ %674, %668 ], [ %713, %712 ]
  %688 = phi i32 [ %673, %668 ], [ %714, %712 ]
  %689 = phi i32 [ %672, %668 ], [ %715, %712 ]
  %690 = phi i32 [ %671, %668 ], [ %716, %712 ]
  %691 = phi i32 [ %670, %668 ], [ %717, %712 ]
  %692 = phi i32 [ %675, %668 ], [ %718, %712 ]
  %693 = getelementptr inbounds nuw [4 x i8], ptr %676, i64 %686
  %694 = load i32, ptr %693, align 4, !tbaa !13, !noalias !47
  %695 = icmp eq i32 %694, 0
  br i1 %695, label %712, label %696

696:                                              ; preds = %685
  %697 = trunc nuw nsw i64 %686 to i32
  %698 = call fastcc i32 @derives(ptr noundef nonnull readonly %667, i32 noundef %678, i32 noundef %697), !noalias !47
  %699 = getelementptr inbounds nuw [4 x i8], ptr %677, i64 %686
  %700 = load i32, ptr %699, align 4, !tbaa !13, !noalias !47
  switch i32 %700, label %707 [
    i32 1, label %701
    i32 2, label %704
  ]

701:                                              ; preds = %696
  %702 = add nsw i32 %689, 1
  %703 = add nsw i32 %698, %692
  br label %712

704:                                              ; preds = %696
  %705 = add nsw i32 %691, 1
  %706 = add nsw i32 %698, %690
  br label %712

707:                                              ; preds = %696
  %708 = add nsw i32 %688, 1
  %709 = icmp eq i32 %698, %681
  %710 = zext i1 %709 to i32
  %711 = add nsw i32 %687, %710
  br label %712

712:                                              ; preds = %707, %704, %701, %685
  %713 = phi i32 [ %687, %701 ], [ %711, %707 ], [ %687, %704 ], [ %687, %685 ]
  %714 = phi i32 [ %688, %701 ], [ %708, %707 ], [ %688, %704 ], [ %688, %685 ]
  %715 = phi i32 [ %702, %701 ], [ %689, %707 ], [ %689, %704 ], [ %689, %685 ]
  %716 = phi i32 [ %690, %701 ], [ %690, %707 ], [ %706, %704 ], [ %690, %685 ]
  %717 = phi i32 [ %691, %701 ], [ %691, %707 ], [ %705, %704 ], [ %691, %685 ]
  %718 = phi i32 [ %703, %701 ], [ %692, %707 ], [ %692, %704 ], [ %692, %685 ]
  %719 = add nuw nsw i64 %686, 1
  %720 = icmp eq i64 %719, 32
  br i1 %720, label %682, label %685, !llvm.loop !32

721:                                              ; preds = %682
  %722 = load i64, ptr @ops, align 8, !tbaa !11
  store i64 0, ptr @ops, align 8, !tbaa !11
  call void @llvm.lifetime.start.p0(ptr nonnull %11) #11
  store <4 x i32> <i32 0, i32 1, i32 -1, i32 -1>, ptr %11, align 16, !tbaa !13
  store i32 -1, ptr %648, align 16, !tbaa !13
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 4 dereferenceable(4096) %649, i8 0, i64 4096, i1 false)
  br label %723

723:                                              ; preds = %721, %798
  %724 = phi i64 [ 0, %721 ], [ %799, %798 ]
  %725 = phi i32 [ 0, %721 ], [ %824, %798 ]
  %726 = phi i32 [ 0, %721 ], [ %823, %798 ]
  %727 = getelementptr inbounds nuw [128 x i8], ptr @ispair, i64 %724
  %728 = trunc nuw nsw i64 %724 to i32
  br label %801

729:                                              ; preds = %798
  %730 = icmp eq i64 %666, 1
  %731 = icmp eq i64 %666, 2
  %732 = select i1 %731, i64 %432, i64 0
  %733 = select i1 %730, i64 %228, i64 %732
  %734 = shl i64 %666, 2
  %735 = call ptr @llvm.load.relative.i64(ptr @__const.main.names.rel, i64 %734)
  %736 = load i32, ptr %667, align 4, !tbaa !25
  switch i32 %736, label %792 [
    i32 0, label %793
    i32 1, label %739
    i32 2, label %740
    i32 3, label %744
    i32 4, label %737
  ]

737:                                              ; preds = %729
  %738 = getelementptr inbounds nuw i8, ptr %667, i64 20
  br label %745

739:                                              ; preds = %729
  br label %793

740:                                              ; preds = %729
  %741 = getelementptr inbounds nuw i8, ptr %667, i64 4
  %742 = load i32, ptr %741, align 4, !tbaa !27
  %743 = shl nsw i32 %742, 2
  br label %793

744:                                              ; preds = %729
  br label %793

745:                                              ; preds = %745, %737
  %746 = phi i64 [ 0, %737 ], [ %790, %745 ]
  %747 = phi i32 [ 2, %737 ], [ %789, %745 ]
  %748 = insertelement <4 x i32> <i32 poison, i32 0, i32 0, i32 0>, i32 %747, i64 0
  %749 = getelementptr inbounds nuw [128 x i8], ptr %738, i64 %746
  %750 = getelementptr inbounds nuw i8, ptr %749, i64 16
  %751 = load <4 x i32>, ptr %749, align 4, !tbaa !13
  %752 = load <4 x i32>, ptr %750, align 4, !tbaa !13
  %753 = icmp ne <4 x i32> %751, zeroinitializer
  %754 = icmp ne <4 x i32> %752, zeroinitializer
  %755 = zext <4 x i1> %753 to <4 x i32>
  %756 = zext <4 x i1> %754 to <4 x i32>
  %757 = add <4 x i32> %748, %755
  %758 = getelementptr inbounds nuw i8, ptr %749, i64 32
  %759 = getelementptr inbounds nuw i8, ptr %749, i64 48
  %760 = load <4 x i32>, ptr %758, align 4, !tbaa !13
  %761 = load <4 x i32>, ptr %759, align 4, !tbaa !13
  %762 = icmp ne <4 x i32> %760, zeroinitializer
  %763 = icmp ne <4 x i32> %761, zeroinitializer
  %764 = zext <4 x i1> %762 to <4 x i32>
  %765 = zext <4 x i1> %763 to <4 x i32>
  %766 = add <4 x i32> %757, %764
  %767 = add nuw nsw <4 x i32> %756, %765
  %768 = getelementptr inbounds nuw i8, ptr %749, i64 64
  %769 = getelementptr inbounds nuw i8, ptr %749, i64 80
  %770 = load <4 x i32>, ptr %768, align 4, !tbaa !13
  %771 = load <4 x i32>, ptr %769, align 4, !tbaa !13
  %772 = icmp ne <4 x i32> %770, zeroinitializer
  %773 = icmp ne <4 x i32> %771, zeroinitializer
  %774 = zext <4 x i1> %772 to <4 x i32>
  %775 = zext <4 x i1> %773 to <4 x i32>
  %776 = add <4 x i32> %766, %774
  %777 = add nuw nsw <4 x i32> %767, %775
  %778 = getelementptr inbounds nuw i8, ptr %749, i64 96
  %779 = getelementptr inbounds nuw i8, ptr %749, i64 112
  %780 = load <4 x i32>, ptr %778, align 4, !tbaa !13
  %781 = load <4 x i32>, ptr %779, align 4, !tbaa !13
  %782 = icmp ne <4 x i32> %780, zeroinitializer
  %783 = icmp ne <4 x i32> %781, zeroinitializer
  %784 = zext <4 x i1> %782 to <4 x i32>
  %785 = zext <4 x i1> %783 to <4 x i32>
  %786 = add <4 x i32> %776, %784
  %787 = add nuw nsw <4 x i32> %777, %785
  %788 = add <4 x i32> %787, %786
  %789 = tail call i32 @llvm.vector.reduce.add.v4i32(<4 x i32> %788)
  %790 = add nuw nsw i64 %746, 1
  %791 = icmp eq i64 %790, 32
  br i1 %791, label %793, label %745, !llvm.loop !50

792:                                              ; preds = %729
  br label %793

793:                                              ; preds = %745, %729, %739, %740, %744, %792
  %794 = phi i32 [ 0, %792 ], [ 2, %729 ], [ 4, %739 ], [ %743, %740 ], [ 1, %744 ], [ %789, %745 ]
  %795 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.16, ptr noundef %735, i32 noundef %718, i32 noundef %715, i32 noundef %716, i32 noundef %717, i32 noundef %713, i32 noundef %714, i32 noundef %794, i64 noundef %733, i64 noundef %722, i32 noundef %823, i32 noundef %824)
  call void @llvm.lifetime.end.p0(ptr nonnull %11) #11
  %796 = add nuw nsw i64 %666, 1
  %797 = icmp eq i64 %796, 6
  br i1 %797, label %657, label %665, !llvm.loop !51

798:                                              ; preds = %822
  %799 = add nuw nsw i64 %724, 1
  %800 = icmp eq i64 %799, 32
  br i1 %800, label %729, label %723, !llvm.loop !52

801:                                              ; preds = %723, %822
  %802 = phi i64 [ 0, %723 ], [ %825, %822 ]
  %803 = phi i32 [ %725, %723 ], [ %824, %822 ]
  %804 = phi i32 [ %726, %723 ], [ %823, %822 ]
  %805 = getelementptr inbounds nuw [4 x i8], ptr %727, i64 %802
  %806 = load i32, ptr %805, align 4, !tbaa !13
  %807 = icmp eq i32 %806, 0
  br i1 %807, label %822, label %808

808:                                              ; preds = %801
  %809 = trunc nuw nsw i64 %802 to i32
  %810 = call fastcc i32 @derives(ptr noundef %11, i32 noundef %728, i32 noundef %809)
  %811 = call fastcc i32 @derives(ptr noundef %667, i32 noundef %728, i32 noundef %809)
  %812 = icmp eq i32 %810, 0
  %813 = icmp ne i32 %811, 0
  %814 = select i1 %812, i1 true, i1 %813
  %815 = xor i1 %814, true
  %816 = zext i1 %815 to i32
  %817 = add nsw i32 %804, %816
  %818 = icmp ne i32 %810, 0
  %819 = select i1 %818, i1 %813, i1 false
  %820 = zext i1 %819 to i32
  %821 = add nsw i32 %803, %820
  br label %822

822:                                              ; preds = %801, %808
  %823 = phi i32 [ %817, %808 ], [ %804, %801 ]
  %824 = phi i32 [ %821, %808 ], [ %803, %801 ]
  %825 = add nuw nsw i64 %802, 1
  %826 = icmp eq i64 %825, 32
  br i1 %826, label %798, label %801, !llvm.loop !53

827:                                              ; preds = %896
  store i64 0, ptr @ops, align 8, !tbaa !11
  %828 = sitofp i32 %897 to double
  %829 = fdiv double %898, %828
  %830 = fdiv double %899, %828
  %831 = fdiv double %900, %828
  %832 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.18, i32 noundef %897, double noundef %829, double noundef %830, double noundef %831)
  br i1 %179, label %963, label %833

833:                                              ; preds = %827
  %834 = getelementptr inbounds nuw i8, ptr %13, i64 4
  %835 = getelementptr inbounds nuw i8, ptr %13, i64 8
  %836 = getelementptr inbounds nuw i8, ptr %13, i64 12
  %837 = getelementptr inbounds nuw i8, ptr %13, i64 16
  %838 = getelementptr inbounds nuw i8, ptr %13, i64 20
  br label %904

839:                                              ; preds = %657, %896
  %840 = phi i32 [ 0, %657 ], [ %901, %896 ]
  %841 = phi double [ 0.000000e+00, %657 ], [ %900, %896 ]
  %842 = phi double [ 0.000000e+00, %657 ], [ %899, %896 ]
  %843 = phi double [ 0.000000e+00, %657 ], [ %898, %896 ]
  %844 = phi i32 [ 0, %657 ], [ %897, %896 ]
  %845 = icmp eq i32 %840, %290
  br i1 %845, label %896, label %846

846:                                              ; preds = %839
  call void @llvm.lifetime.start.p0(ptr nonnull %12) #11
  store i32 1, ptr %12, align 4, !tbaa !25
  store i32 1, ptr %660, align 4, !tbaa !27
  store i32 %840, ptr %661, align 4, !tbaa !13
  store i32 -1, ptr %662, align 4, !tbaa !13
  store i32 -1, ptr %663, align 4, !tbaa !13
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 4 dereferenceable(4096) %664, i8 0, i64 4096, i1 false)
  br label %847

847:                                              ; preds = %858, %846
  %848 = phi i64 [ 0, %846 ], [ %859, %858 ]
  %849 = phi i32 [ 0, %846 ], [ %884, %858 ]
  %850 = phi i32 [ 0, %846 ], [ %883, %858 ]
  %851 = phi i32 [ 0, %846 ], [ %885, %858 ]
  %852 = getelementptr inbounds nuw [128 x i8], ptr @ispair, i64 %848
  %853 = getelementptr inbounds nuw [128 x i8], ptr @ptype, i64 %848
  %854 = trunc nuw nsw i64 %848 to i32
  %855 = and i32 %854, 3
  %856 = icmp ne i32 %855, 0
  %857 = zext i1 %856 to i32
  br label %861

858:                                              ; preds = %882
  %859 = add nuw nsw i64 %848, 1
  %860 = icmp eq i64 %859, 32
  br i1 %860, label %888, label %847, !llvm.loop !28

861:                                              ; preds = %882, %847
  %862 = phi i64 [ 0, %847 ], [ %886, %882 ]
  %863 = phi i32 [ %850, %847 ], [ %883, %882 ]
  %864 = phi i32 [ %849, %847 ], [ %884, %882 ]
  %865 = phi i32 [ %851, %847 ], [ %885, %882 ]
  %866 = getelementptr inbounds nuw [4 x i8], ptr %852, i64 %862
  %867 = load i32, ptr %866, align 4, !tbaa !13, !noalias !54
  %868 = icmp eq i32 %867, 0
  br i1 %868, label %882, label %869

869:                                              ; preds = %861
  %870 = trunc nuw nsw i64 %862 to i32
  %871 = call fastcc i32 @derives(ptr noundef nonnull readonly %12, i32 noundef %854, i32 noundef %870), !noalias !54
  %872 = getelementptr inbounds nuw [4 x i8], ptr %853, i64 %862
  %873 = load i32, ptr %872, align 4, !tbaa !13, !noalias !54
  switch i32 %873, label %878 [
    i32 1, label %874
    i32 2, label %876
  ]

874:                                              ; preds = %869
  %875 = add nsw i32 %871, %865
  br label %882

876:                                              ; preds = %869
  %877 = add nsw i32 %871, %864
  br label %882

878:                                              ; preds = %869
  %879 = icmp eq i32 %871, %857
  %880 = zext i1 %879 to i32
  %881 = add nsw i32 %863, %880
  br label %882

882:                                              ; preds = %878, %876, %874, %861
  %883 = phi i32 [ %863, %874 ], [ %881, %878 ], [ %863, %876 ], [ %863, %861 ]
  %884 = phi i32 [ %864, %874 ], [ %864, %878 ], [ %877, %876 ], [ %864, %861 ]
  %885 = phi i32 [ %875, %874 ], [ %865, %878 ], [ %865, %876 ], [ %865, %861 ]
  %886 = add nuw nsw i64 %862, 1
  %887 = icmp eq i64 %886, 32
  br i1 %887, label %858, label %861, !llvm.loop !32

888:                                              ; preds = %858
  %889 = sitofp i32 %885 to double
  %890 = fadd double %843, %889
  %891 = sitofp i32 %884 to double
  %892 = fadd double %842, %891
  %893 = sitofp i32 %883 to double
  %894 = fadd double %841, %893
  %895 = add nsw i32 %844, 1
  call void @llvm.lifetime.end.p0(ptr nonnull %12) #11
  br label %896

896:                                              ; preds = %839, %888
  %897 = phi i32 [ %844, %839 ], [ %895, %888 ]
  %898 = phi double [ %843, %839 ], [ %890, %888 ]
  %899 = phi double [ %842, %839 ], [ %892, %888 ]
  %900 = phi double [ %841, %839 ], [ %894, %888 ]
  %901 = add nuw nsw i32 %840, 1
  %902 = icmp eq i32 %901, 13
  br i1 %902, label %827, label %839, !llvm.loop !57

903:                                              ; preds = %959
  store i64 0, ptr @ops, align 8, !tbaa !11
  br label %963

904:                                              ; preds = %833, %959
  %905 = phi i32 [ 0, %833 ], [ %961, %959 ]
  call void @llvm.lifetime.start.p0(ptr nonnull %13) #11
  store i32 1, ptr %13, align 4, !tbaa !25
  store i32 1, ptr %834, align 4, !tbaa !27
  store i32 %905, ptr %835, align 4, !tbaa !13
  store i32 -1, ptr %836, align 4, !tbaa !13
  store i32 -1, ptr %837, align 4, !tbaa !13
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 4 dereferenceable(4096) %838, i8 0, i64 4096, i1 false)
  br label %906

906:                                              ; preds = %920, %904
  %907 = phi i64 [ 0, %904 ], [ %921, %920 ]
  %908 = phi i32 [ 0, %904 ], [ %955, %920 ]
  %909 = phi i32 [ 0, %904 ], [ %954, %920 ]
  %910 = phi i32 [ 0, %904 ], [ %953, %920 ]
  %911 = phi i32 [ 0, %904 ], [ %952, %920 ]
  %912 = phi i32 [ 0, %904 ], [ %951, %920 ]
  %913 = phi i32 [ 0, %904 ], [ %956, %920 ]
  %914 = getelementptr inbounds nuw [128 x i8], ptr @ispair, i64 %907
  %915 = getelementptr inbounds nuw [128 x i8], ptr @ptype, i64 %907
  %916 = trunc nuw nsw i64 %907 to i32
  %917 = and i32 %916, 3
  %918 = icmp ne i32 %917, 0
  %919 = zext i1 %918 to i32
  br label %923

920:                                              ; preds = %950
  %921 = add nuw nsw i64 %907, 1
  %922 = icmp eq i64 %921, 32
  br i1 %922, label %959, label %906, !llvm.loop !28

923:                                              ; preds = %950, %906
  %924 = phi i64 [ 0, %906 ], [ %957, %950 ]
  %925 = phi i32 [ %912, %906 ], [ %951, %950 ]
  %926 = phi i32 [ %911, %906 ], [ %952, %950 ]
  %927 = phi i32 [ %910, %906 ], [ %953, %950 ]
  %928 = phi i32 [ %909, %906 ], [ %954, %950 ]
  %929 = phi i32 [ %908, %906 ], [ %955, %950 ]
  %930 = phi i32 [ %913, %906 ], [ %956, %950 ]
  %931 = getelementptr inbounds nuw [4 x i8], ptr %914, i64 %924
  %932 = load i32, ptr %931, align 4, !tbaa !13, !noalias !58
  %933 = icmp eq i32 %932, 0
  br i1 %933, label %950, label %934

934:                                              ; preds = %923
  %935 = trunc nuw nsw i64 %924 to i32
  %936 = call fastcc i32 @derives(ptr noundef nonnull readonly %13, i32 noundef %916, i32 noundef %935), !noalias !58
  %937 = getelementptr inbounds nuw [4 x i8], ptr %915, i64 %924
  %938 = load i32, ptr %937, align 4, !tbaa !13, !noalias !58
  switch i32 %938, label %945 [
    i32 1, label %939
    i32 2, label %942
  ]

939:                                              ; preds = %934
  %940 = add nsw i32 %927, 1
  %941 = add nsw i32 %936, %930
  br label %950

942:                                              ; preds = %934
  %943 = add nsw i32 %929, 1
  %944 = add nsw i32 %936, %928
  br label %950

945:                                              ; preds = %934
  %946 = add nsw i32 %926, 1
  %947 = icmp eq i32 %936, %919
  %948 = zext i1 %947 to i32
  %949 = add nsw i32 %925, %948
  br label %950

950:                                              ; preds = %945, %942, %939, %923
  %951 = phi i32 [ %925, %939 ], [ %949, %945 ], [ %925, %942 ], [ %925, %923 ]
  %952 = phi i32 [ %926, %939 ], [ %946, %945 ], [ %926, %942 ], [ %926, %923 ]
  %953 = phi i32 [ %940, %939 ], [ %927, %945 ], [ %927, %942 ], [ %927, %923 ]
  %954 = phi i32 [ %928, %939 ], [ %928, %945 ], [ %944, %942 ], [ %928, %923 ]
  %955 = phi i32 [ %929, %939 ], [ %929, %945 ], [ %943, %942 ], [ %929, %923 ]
  %956 = phi i32 [ %941, %939 ], [ %930, %945 ], [ %930, %942 ], [ %930, %923 ]
  %957 = add nuw nsw i64 %924, 1
  %958 = icmp eq i64 %957, 32
  br i1 %958, label %920, label %923, !llvm.loop !32

959:                                              ; preds = %920
  %960 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.19, i32 noundef %905, i32 noundef %956, i32 noundef %953, i32 noundef %954, i32 noundef %955, i32 noundef %951, i32 noundef %952, i32 noundef 4)
  call void @llvm.lifetime.end.p0(ptr nonnull %13) #11
  %961 = add nuw nsw i32 %905, 1
  %962 = icmp eq i32 %961, 13
  br i1 %962, label %903, label %904, !llvm.loop !61

963:                                              ; preds = %903, %827
  %964 = tail call i32 @puts(ptr nonnull dereferenceable(1) @str.35)
  %965 = icmp eq ptr %181, null
  br i1 %965, label %1113, label %966

966:                                              ; preds = %963
  %967 = tail call noalias ptr @fopen(ptr noundef nonnull %181, ptr noundef nonnull @.str.21)
  %968 = icmp eq ptr %967, null
  br i1 %968, label %1113, label %969

969:                                              ; preds = %966
  %970 = icmp slt i32 %180, 0
  %971 = select i1 %970, i32 %449, i32 %180
  %972 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef nonnull %967, ptr noundef nonnull @.str.22, i32 noundef %971) #11
  %973 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef nonnull %967, ptr noundef nonnull @.str.23, i32 noundef 32, i32 noundef %971) #11
  %974 = tail call i64 @fwrite(ptr nonnull @.str.24, i64 20, i64 1, ptr nonnull %967)
  br label %977

975:                                              ; preds = %977
  %976 = tail call i64 @fwrite(ptr nonnull @.str.26, i64 25, i64 1, ptr nonnull %967)
  br label %983

977:                                              ; preds = %969, %977
  %978 = phi i32 [ 0, %969 ], [ %981, %977 ]
  %979 = and i32 %978, 3
  %980 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef nonnull %967, ptr noundef nonnull @.str.25, i32 noundef %979) #11
  %981 = add nuw nsw i32 %978, 1
  %982 = icmp eq i32 %981, 32
  br i1 %982, label %975, label %977, !llvm.loop !62

983:                                              ; preds = %975, %989
  %984 = phi i64 [ 0, %975 ], [ %990, %989 ]
  %985 = getelementptr inbounds nuw [128 x i8], ptr @ispair, i64 %984
  %986 = trunc nuw nsw i64 %984 to i32
  br label %992

987:                                              ; preds = %989
  %988 = tail call i64 @fwrite(ptr nonnull @.str.28, i64 24, i64 1, ptr nonnull %967)
  br label %1003

989:                                              ; preds = %1000
  %990 = add nuw nsw i64 %984, 1
  %991 = icmp eq i64 %990, 32
  br i1 %991, label %987, label %983, !llvm.loop !63

992:                                              ; preds = %983, %1000
  %993 = phi i64 [ 0, %983 ], [ %1001, %1000 ]
  %994 = getelementptr inbounds nuw [4 x i8], ptr %985, i64 %993
  %995 = load i32, ptr %994, align 4, !tbaa !13
  %996 = icmp eq i32 %995, 0
  br i1 %996, label %1000, label %997

997:                                              ; preds = %992
  %998 = trunc nuw nsw i64 %993 to i32
  %999 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef nonnull %967, ptr noundef nonnull @.str.27, i32 noundef %986, i32 noundef %998) #11
  br label %1000

1000:                                             ; preds = %992, %997
  %1001 = add nuw nsw i64 %993, 1
  %1002 = icmp eq i64 %1001, 32
  br i1 %1002, label %989, label %992, !llvm.loop !64

1003:                                             ; preds = %987, %1009
  %1004 = phi i64 [ 0, %987 ], [ %1010, %1009 ]
  %1005 = getelementptr inbounds nuw [128 x i8], ptr @ptype, i64 %1004
  %1006 = trunc nuw nsw i64 %1004 to i32
  br label %1012

1007:                                             ; preds = %1009
  %1008 = tail call i64 @fwrite(ptr nonnull @.str.29, i64 26, i64 1, ptr nonnull %967)
  br label %1023

1009:                                             ; preds = %1020
  %1010 = add nuw nsw i64 %1004, 1
  %1011 = icmp eq i64 %1010, 32
  br i1 %1011, label %1007, label %1003, !llvm.loop !65

1012:                                             ; preds = %1003, %1020
  %1013 = phi i64 [ 0, %1003 ], [ %1021, %1020 ]
  %1014 = getelementptr inbounds nuw [4 x i8], ptr %1005, i64 %1013
  %1015 = load i32, ptr %1014, align 4, !tbaa !13
  %1016 = icmp eq i32 %1015, 1
  br i1 %1016, label %1017, label %1020

1017:                                             ; preds = %1012
  %1018 = trunc nuw nsw i64 %1013 to i32
  %1019 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef nonnull %967, ptr noundef nonnull @.str.27, i32 noundef %1006, i32 noundef %1018) #11
  br label %1020

1020:                                             ; preds = %1012, %1017
  %1021 = add nuw nsw i64 %1013, 1
  %1022 = icmp eq i64 %1021, 32
  br i1 %1022, label %1009, label %1012, !llvm.loop !66

1023:                                             ; preds = %1007, %1037
  %1024 = phi i64 [ 0, %1007 ], [ %1038, %1037 ]
  %1025 = getelementptr inbounds nuw [128 x i8], ptr @ptype, i64 %1024
  %1026 = trunc nuw nsw i64 %1024 to i32
  br label %1040

1027:                                             ; preds = %1037
  %1028 = tail call i64 @fwrite(ptr nonnull @.str.30, i64 3, i64 1, ptr nonnull %967)
  call void @llvm.lifetime.start.p0(ptr nonnull %14) #11
  store <4 x i32> <i32 0, i32 1, i32 -1, i32 -1>, ptr %14, align 16, !tbaa !13
  %1029 = getelementptr inbounds nuw i8, ptr %14, i64 16
  store i32 -1, ptr %1029, align 16, !tbaa !13
  %1030 = getelementptr inbounds nuw i8, ptr %14, i64 20
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 4 dereferenceable(4096) %1030, i8 0, i64 4096, i1 false)
  call void @llvm.lifetime.start.p0(ptr nonnull %15) #11
  store i32 1, ptr %15, align 4, !tbaa !25
  %1031 = getelementptr inbounds nuw i8, ptr %15, i64 4
  store i32 1, ptr %1031, align 4, !tbaa !27
  %1032 = getelementptr inbounds nuw i8, ptr %15, i64 8
  store i32 %971, ptr %1032, align 4, !tbaa !13
  %1033 = getelementptr inbounds nuw i8, ptr %15, i64 12
  store i32 -1, ptr %1033, align 4, !tbaa !13
  %1034 = getelementptr inbounds nuw i8, ptr %15, i64 16
  store i32 -1, ptr %1034, align 4, !tbaa !13
  %1035 = getelementptr inbounds nuw i8, ptr %15, i64 20
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 4 dereferenceable(4096) %1035, i8 0, i64 4096, i1 false)
  %1036 = tail call i64 @fwrite(ptr nonnull @.str.31, i64 25, i64 1, ptr nonnull %967)
  br label %1051

1037:                                             ; preds = %1048
  %1038 = add nuw nsw i64 %1024, 1
  %1039 = icmp eq i64 %1038, 32
  br i1 %1039, label %1027, label %1023, !llvm.loop !67

1040:                                             ; preds = %1023, %1048
  %1041 = phi i64 [ 0, %1023 ], [ %1049, %1048 ]
  %1042 = getelementptr inbounds nuw [4 x i8], ptr %1025, i64 %1041
  %1043 = load i32, ptr %1042, align 4, !tbaa !13
  %1044 = icmp eq i32 %1043, 2
  br i1 %1044, label %1045, label %1048

1045:                                             ; preds = %1040
  %1046 = trunc nuw nsw i64 %1041 to i32
  %1047 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef nonnull %967, ptr noundef nonnull @.str.27, i32 noundef %1026, i32 noundef %1046) #11
  br label %1048

1048:                                             ; preds = %1040, %1045
  %1049 = add nuw nsw i64 %1041, 1
  %1050 = icmp eq i64 %1049, 32
  br i1 %1050, label %1037, label %1040, !llvm.loop !68

1051:                                             ; preds = %1027, %1058
  %1052 = phi i64 [ 0, %1027 ], [ %1059, %1058 ]
  %1053 = phi i32 [ 0, %1027 ], [ %1078, %1058 ]
  %1054 = getelementptr inbounds nuw [128 x i8], ptr @ispair, i64 %1052
  %1055 = trunc nuw nsw i64 %1052 to i32
  br label %1061

1056:                                             ; preds = %1058
  %1057 = tail call i64 @fwrite(ptr nonnull @.str.32, i64 24, i64 1, ptr nonnull %967)
  br label %1081

1058:                                             ; preds = %1077
  %1059 = add nuw nsw i64 %1052, 1
  %1060 = icmp eq i64 %1059, 32
  br i1 %1060, label %1056, label %1051, !llvm.loop !69

1061:                                             ; preds = %1051, %1077
  %1062 = phi i64 [ 0, %1051 ], [ %1079, %1077 ]
  %1063 = phi i32 [ %1053, %1051 ], [ %1078, %1077 ]
  %1064 = getelementptr inbounds nuw [4 x i8], ptr %1054, i64 %1062
  %1065 = load i32, ptr %1064, align 4, !tbaa !13
  %1066 = icmp eq i32 %1065, 0
  br i1 %1066, label %1077, label %1067

1067:                                             ; preds = %1061
  %1068 = trunc nuw nsw i64 %1062 to i32
  %1069 = call fastcc i32 @derives(ptr noundef %14, i32 noundef %1055, i32 noundef %1068)
  %1070 = icmp eq i32 %1069, 0
  br i1 %1070, label %1077, label %1071

1071:                                             ; preds = %1067
  %1072 = call fastcc i32 @derives(ptr noundef %15, i32 noundef %1055, i32 noundef %1068)
  %1073 = icmp eq i32 %1072, 0
  br i1 %1073, label %1074, label %1077

1074:                                             ; preds = %1071
  %1075 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef nonnull %967, ptr noundef nonnull @.str.27, i32 noundef %1055, i32 noundef %1068) #11
  %1076 = add nsw i32 %1063, 1
  br label %1077

1077:                                             ; preds = %1061, %1067, %1071, %1074
  %1078 = phi i32 [ %1063, %1071 ], [ %1076, %1074 ], [ %1063, %1067 ], [ %1063, %1061 ]
  %1079 = add nuw nsw i64 %1062, 1
  %1080 = icmp eq i64 %1079, 32
  br i1 %1080, label %1058, label %1061, !llvm.loop !70

1081:                                             ; preds = %1056, %1086
  %1082 = phi i64 [ 0, %1056 ], [ %1087, %1086 ]
  %1083 = phi i32 [ 0, %1056 ], [ %1106, %1086 ]
  %1084 = getelementptr inbounds nuw [128 x i8], ptr @ispair, i64 %1082
  %1085 = trunc nuw nsw i64 %1082 to i32
  br label %1089

1086:                                             ; preds = %1105
  %1087 = add nuw nsw i64 %1082, 1
  %1088 = icmp eq i64 %1087, 32
  br i1 %1088, label %1109, label %1081, !llvm.loop !71

1089:                                             ; preds = %1081, %1105
  %1090 = phi i64 [ 0, %1081 ], [ %1107, %1105 ]
  %1091 = phi i32 [ %1083, %1081 ], [ %1106, %1105 ]
  %1092 = getelementptr inbounds nuw [4 x i8], ptr %1084, i64 %1090
  %1093 = load i32, ptr %1092, align 4, !tbaa !13
  %1094 = icmp eq i32 %1093, 0
  br i1 %1094, label %1105, label %1095

1095:                                             ; preds = %1089
  %1096 = trunc nuw nsw i64 %1090 to i32
  %1097 = call fastcc i32 @derives(ptr noundef %14, i32 noundef %1085, i32 noundef %1096)
  %1098 = icmp eq i32 %1097, 0
  br i1 %1098, label %1105, label %1099

1099:                                             ; preds = %1095
  %1100 = call fastcc i32 @derives(ptr noundef %15, i32 noundef %1085, i32 noundef %1096)
  %1101 = icmp eq i32 %1100, 0
  br i1 %1101, label %1105, label %1102

1102:                                             ; preds = %1099
  %1103 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef nonnull %967, ptr noundef nonnull @.str.27, i32 noundef %1085, i32 noundef %1096) #11
  %1104 = add nsw i32 %1091, 1
  br label %1105

1105:                                             ; preds = %1089, %1095, %1099, %1102
  %1106 = phi i32 [ %1104, %1102 ], [ %1091, %1099 ], [ %1091, %1095 ], [ %1091, %1089 ]
  %1107 = add nuw nsw i64 %1090, 1
  %1108 = icmp eq i64 %1107, 32
  br i1 %1108, label %1086, label %1089, !llvm.loop !72

1109:                                             ; preds = %1086
  %1110 = tail call i64 @fwrite(ptr nonnull @.str.30, i64 3, i64 1, ptr nonnull %967)
  %1111 = tail call i32 @fclose(ptr noundef nonnull %967)
  %1112 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.33, i32 noundef %971, i32 noundef %1078, i32 noundef %1106)
  call void @llvm.lifetime.end.p0(ptr nonnull %15) #11
  call void @llvm.lifetime.end.p0(ptr nonnull %14) #11
  br label %1113

1113:                                             ; preds = %966, %963, %1109
  %1114 = phi i32 [ 0, %963 ], [ 0, %1109 ], [ 1, %966 ]
  call void @llvm.lifetime.end.p0(ptr nonnull %10) #11
  br label %1115

1115:                                             ; preds = %1113, %429
  %1116 = phi i32 [ %1114, %1113 ], [ 1, %429 ]
  call void @llvm.lifetime.end.p0(ptr nonnull %5) #11
  ret i32 %1116
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read)
declare i32 @strcmp(ptr noundef captures(none), ptr noundef captures(none)) local_unnamed_addr #2

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nofree norecurse nosync nounwind sspstrong memory(read, inaccessiblemem: none, target_mem: none) uwtable
define internal fastcc range(i32 0, 2) i32 @nonredundant(ptr nofree noundef nonnull readonly captures(none) %0, i32 noundef range(i32 2, 4) %1) unnamed_addr #3 {
  %3 = zext nneg i32 %1 to i64
  %4 = getelementptr inbounds nuw i8, ptr %0, i64 4
  %5 = icmp eq i32 %1, 2
  %6 = getelementptr inbounds nuw i8, ptr %0, i64 8
  br label %10

7:                                                ; preds = %22
  %8 = add nuw nsw i64 %11, 1
  %9 = icmp eq i64 %8, %3
  br i1 %9, label %167, label %10, !llvm.loop !73

10:                                               ; preds = %2, %7
  %11 = phi i64 [ 0, %2 ], [ %8, %7 ]
  %12 = getelementptr inbounds nuw [4 x i8], ptr %0, i64 %11
  %13 = load i32, ptr %12, align 4, !tbaa !13
  %14 = icmp eq i32 %13, 0
  %15 = icmp ult i32 %13, 5
  %16 = add i32 %13, -5
  %17 = icmp ult i32 %16, 4
  %18 = add nsw i32 %13, -1
  %19 = icmp eq i64 %11, 0
  %20 = icmp eq i64 %11, 1
  %21 = icmp eq i64 %11, 2
  br label %23

22:                                               ; preds = %162
  br i1 %163, label %167, label %7

23:                                               ; preds = %10, %162
  %24 = phi i64 [ 0, %10 ], [ %164, %162 ]
  br i1 %14, label %58, label %25

25:                                               ; preds = %23
  br i1 %15, label %26, label %31

26:                                               ; preds = %25
  %27 = trunc nuw nsw i64 %24 to i32
  %28 = and i32 %27, 3
  %29 = icmp eq i32 %28, %18
  %30 = zext i1 %29 to i32
  br label %55

31:                                               ; preds = %25
  br i1 %17, label %32, label %37

32:                                               ; preds = %31
  %33 = trunc nuw nsw i64 %24 to i32
  %34 = and i32 %33, 3
  %35 = icmp ne i32 %34, %16
  %36 = zext i1 %35 to i32
  br label %55

37:                                               ; preds = %31
  switch i32 %13, label %162 [
    i32 9, label %38
    i32 10, label %42
    i32 11, label %45
    i32 12, label %50
  ]

38:                                               ; preds = %37
  %39 = trunc nuw nsw i64 %24 to i32
  %40 = and i32 %39, 1
  %41 = xor i32 %40, 1
  br label %55

42:                                               ; preds = %37
  %43 = trunc nuw nsw i64 %24 to i32
  %44 = and i32 %43, 1
  br label %55

45:                                               ; preds = %37
  %46 = getelementptr inbounds nuw [4 x i8], ptr @gdeg, i64 %24
  %47 = load i32, ptr %46, align 4, !tbaa !13
  %48 = icmp sgt i32 %47, 3
  %49 = zext i1 %48 to i32
  br label %55

50:                                               ; preds = %37
  %51 = getelementptr inbounds nuw [4 x i8], ptr @gdeg, i64 %24
  %52 = load i32, ptr %51, align 4, !tbaa !13
  %53 = icmp slt i32 %52, 4
  %54 = zext i1 %53 to i32
  br label %55

55:                                               ; preds = %26, %32, %38, %42, %45, %50
  %56 = phi i32 [ %54, %50 ], [ %30, %26 ], [ %36, %32 ], [ %41, %38 ], [ %44, %42 ], [ %49, %45 ]
  %57 = icmp eq i32 %56, 0
  br i1 %57, label %162, label %58

58:                                               ; preds = %23, %55
  %59 = getelementptr inbounds nuw [4 x i8], ptr @gdeg, i64 %24
  %60 = trunc nuw nsw i64 %24 to i32
  %61 = and i32 %60, 1
  %62 = xor i32 %61, 1
  %63 = and i32 %60, 3
  br i1 %19, label %97, label %67

64:                                               ; preds = %129, %132, %157, %161
  %65 = phi i32 [ %130, %129 ], [ 1, %132 ], [ %130, %161 ], [ 1, %157 ]
  %66 = icmp ne i32 %65, 0
  br label %162

67:                                               ; preds = %58
  %68 = load i32, ptr %0, align 4, !tbaa !13
  %69 = icmp eq i32 %68, 0
  br i1 %69, label %97, label %70

70:                                               ; preds = %67
  %71 = icmp ult i32 %68, 5
  br i1 %71, label %72, label %76

72:                                               ; preds = %70
  %73 = add nsw i32 %68, -1
  %74 = icmp eq i32 %63, %73
  %75 = zext i1 %74 to i32
  br label %92

76:                                               ; preds = %70
  %77 = add i32 %68, -5
  %78 = icmp ult i32 %77, 4
  br i1 %78, label %79, label %82

79:                                               ; preds = %76
  %80 = icmp ne i32 %63, %77
  %81 = zext i1 %80 to i32
  br label %92

82:                                               ; preds = %76
  switch i32 %68, label %96 [
    i32 9, label %92
    i32 10, label %83
    i32 11, label %84
    i32 12, label %88
  ]

83:                                               ; preds = %82
  br label %92

84:                                               ; preds = %82
  %85 = load i32, ptr %59, align 4, !tbaa !13
  %86 = icmp sgt i32 %85, 3
  %87 = zext i1 %86 to i32
  br label %92

88:                                               ; preds = %82
  %89 = load i32, ptr %59, align 4, !tbaa !13
  %90 = icmp slt i32 %89, 4
  %91 = zext i1 %90 to i32
  br label %92

92:                                               ; preds = %82, %72, %79, %83, %84, %88
  %93 = phi i32 [ %91, %88 ], [ %75, %72 ], [ %81, %79 ], [ %87, %84 ], [ %61, %83 ], [ %62, %82 ]
  %94 = freeze i32 %93
  %95 = icmp eq i32 %94, 0
  br i1 %95, label %96, label %97

96:                                               ; preds = %82, %92
  br label %97

97:                                               ; preds = %58, %92, %96, %67
  %98 = phi i32 [ 0, %58 ], [ 0, %96 ], [ 1, %92 ], [ 1, %67 ]
  br i1 %20, label %129, label %99

99:                                               ; preds = %97
  %100 = load i32, ptr %4, align 4, !tbaa !13
  %101 = icmp eq i32 %100, 0
  br i1 %101, label %129, label %102

102:                                              ; preds = %99
  %103 = icmp ult i32 %100, 5
  br i1 %103, label %120, label %104

104:                                              ; preds = %102
  %105 = add i32 %100, -5
  %106 = icmp ult i32 %105, 4
  br i1 %106, label %117, label %107

107:                                              ; preds = %104
  switch i32 %100, label %128 [
    i32 9, label %124
    i32 10, label %116
    i32 11, label %112
    i32 12, label %108
  ]

108:                                              ; preds = %107
  %109 = load i32, ptr %59, align 4, !tbaa !13
  %110 = icmp slt i32 %109, 4
  %111 = zext i1 %110 to i32
  br label %124

112:                                              ; preds = %107
  %113 = load i32, ptr %59, align 4, !tbaa !13
  %114 = icmp sgt i32 %113, 3
  %115 = zext i1 %114 to i32
  br label %124

116:                                              ; preds = %107
  br label %124

117:                                              ; preds = %104
  %118 = icmp ne i32 %63, %105
  %119 = zext i1 %118 to i32
  br label %124

120:                                              ; preds = %102
  %121 = add nsw i32 %100, -1
  %122 = icmp eq i32 %63, %121
  %123 = zext i1 %122 to i32
  br label %124

124:                                              ; preds = %120, %117, %116, %112, %108, %107
  %125 = phi i32 [ %111, %108 ], [ %123, %120 ], [ %119, %117 ], [ %115, %112 ], [ %61, %116 ], [ %62, %107 ]
  %126 = freeze i32 %125
  %127 = icmp eq i32 %126, 0
  br i1 %127, label %128, label %129

128:                                              ; preds = %124, %107
  br label %129

129:                                              ; preds = %128, %124, %99, %97
  %130 = phi i32 [ %98, %97 ], [ %98, %128 ], [ 1, %124 ], [ 1, %99 ]
  %131 = or i1 %5, %21
  br i1 %131, label %64, label %132

132:                                              ; preds = %129
  %133 = load i32, ptr %6, align 4, !tbaa !13
  %134 = icmp eq i32 %133, 0
  br i1 %134, label %64, label %135

135:                                              ; preds = %132
  %136 = icmp ult i32 %133, 5
  br i1 %136, label %153, label %137

137:                                              ; preds = %135
  %138 = add i32 %133, -5
  %139 = icmp ult i32 %138, 4
  br i1 %139, label %150, label %140

140:                                              ; preds = %137
  switch i32 %133, label %161 [
    i32 9, label %157
    i32 10, label %149
    i32 11, label %145
    i32 12, label %141
  ]

141:                                              ; preds = %140
  %142 = load i32, ptr %59, align 4, !tbaa !13
  %143 = icmp slt i32 %142, 4
  %144 = zext i1 %143 to i32
  br label %157

145:                                              ; preds = %140
  %146 = load i32, ptr %59, align 4, !tbaa !13
  %147 = icmp sgt i32 %146, 3
  %148 = zext i1 %147 to i32
  br label %157

149:                                              ; preds = %140
  br label %157

150:                                              ; preds = %137
  %151 = icmp ne i32 %63, %138
  %152 = zext i1 %151 to i32
  br label %157

153:                                              ; preds = %135
  %154 = add nsw i32 %133, -1
  %155 = icmp eq i32 %63, %154
  %156 = zext i1 %155 to i32
  br label %157

157:                                              ; preds = %153, %150, %149, %145, %141, %140
  %158 = phi i32 [ %144, %141 ], [ %156, %153 ], [ %152, %150 ], [ %148, %145 ], [ %61, %149 ], [ %62, %140 ]
  %159 = freeze i32 %158
  %160 = icmp eq i32 %159, 0
  br i1 %160, label %161, label %64

161:                                              ; preds = %157, %140
  br label %64

162:                                              ; preds = %37, %55, %64
  %163 = phi i1 [ %66, %64 ], [ true, %55 ], [ true, %37 ]
  %164 = add nuw nsw i64 %24, 1
  %165 = icmp samesign ult i64 %24, 31
  %166 = select i1 %165, i1 %163, i1 false
  br i1 %166, label %23, label %22, !llvm.loop !74

167:                                              ; preds = %7, %22
  %168 = phi i32 [ 0, %22 ], [ 1, %7 ]
  ret i32 %168
}

; Function Attrs: nofree nounwind
declare noundef i32 @printf(ptr noundef readonly captures(none), ...) local_unnamed_addr #4

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #5

; Function Attrs: nofree norecurse nosync nounwind sspstrong memory(readwrite, argmem: read, inaccessiblemem: none, target_mem: none) uwtable
define internal fastcc range(i32 0, 2) i32 @derives(ptr nofree noundef nonnull readonly captures(none) %0, i32 noundef range(i32 -2147483648, 32) %1, i32 noundef range(i32 -2147483648, 32) %2) unnamed_addr #6 {
  %4 = load i32, ptr %0, align 4, !tbaa !25
  %5 = icmp eq i32 %4, 3
  br i1 %5, label %6, label %9

6:                                                ; preds = %3
  %7 = load i64, ptr @ops, align 8, !tbaa !11
  %8 = add i64 %7, 1
  store i64 %8, ptr @ops, align 8, !tbaa !11
  br label %106

9:                                                ; preds = %3
  %10 = sext i32 %1 to i64
  %11 = getelementptr inbounds [128 x i8], ptr @ispair, i64 %10
  %12 = sext i32 %2 to i64
  %13 = getelementptr inbounds [4 x i8], ptr %11, i64 %12
  %14 = load i32, ptr %13, align 4, !tbaa !13
  %15 = icmp eq i32 %14, 0
  %16 = load i64, ptr @ops, align 8, !tbaa !11
  %17 = add i64 %16, 1
  store i64 %17, ptr @ops, align 8, !tbaa !11
  br i1 %15, label %106, label %18

18:                                               ; preds = %9
  switch i32 %4, label %105 [
    i32 0, label %106
    i32 1, label %19
    i32 2, label %56
    i32 4, label %97
  ]

19:                                               ; preds = %18
  %20 = add i64 %16, 2
  store i64 %20, ptr @ops, align 8, !tbaa !11
  %21 = getelementptr inbounds nuw i8, ptr %0, i64 8
  %22 = load i32, ptr %21, align 4, !tbaa !13
  %23 = icmp eq i32 %22, 0
  br i1 %23, label %106, label %24

24:                                               ; preds = %19
  %25 = icmp ult i32 %22, 5
  br i1 %25, label %26, label %31

26:                                               ; preds = %24
  %27 = srem i32 %1, 4
  %28 = add nsw i32 %22, -1
  %29 = icmp eq i32 %27, %28
  %30 = zext i1 %29 to i32
  br label %106

31:                                               ; preds = %24
  %32 = add i32 %22, -5
  %33 = icmp ult i32 %32, 4
  br i1 %33, label %34, label %38

34:                                               ; preds = %31
  %35 = srem i32 %1, 4
  %36 = icmp ne i32 %35, %32
  %37 = zext i1 %36 to i32
  br label %106

38:                                               ; preds = %31
  switch i32 %22, label %106 [
    i32 9, label %39
    i32 10, label %42
    i32 11, label %46
    i32 12, label %51
  ]

39:                                               ; preds = %38
  %40 = and i32 %1, 1
  %41 = xor i32 %40, 1
  br label %106

42:                                               ; preds = %38
  %43 = and i32 %1, -2147483647
  %44 = icmp eq i32 %43, 1
  %45 = zext i1 %44 to i32
  br label %106

46:                                               ; preds = %38
  %47 = getelementptr inbounds [4 x i8], ptr @gdeg, i64 %10
  %48 = load i32, ptr %47, align 4, !tbaa !13
  %49 = icmp sgt i32 %48, 3
  %50 = zext i1 %49 to i32
  br label %106

51:                                               ; preds = %38
  %52 = getelementptr inbounds [4 x i8], ptr @gdeg, i64 %10
  %53 = load i32, ptr %52, align 4, !tbaa !13
  %54 = icmp slt i32 %53, 4
  %55 = zext i1 %54 to i32
  br label %106

56:                                               ; preds = %18
  %57 = getelementptr inbounds nuw i8, ptr %0, i64 4
  %58 = load i32, ptr %57, align 4, !tbaa !27
  %59 = sext i32 %58 to i64
  %60 = add i64 %17, %59
  store i64 %60, ptr @ops, align 8, !tbaa !11
  %61 = getelementptr inbounds nuw i8, ptr %0, i64 8
  %62 = icmp sgt i32 %58, 0
  br i1 %62, label %63, label %106

63:                                               ; preds = %56
  %64 = getelementptr inbounds [4 x i8], ptr @gdeg, i64 %10
  %65 = and i32 %1, -2147483647
  %66 = icmp eq i32 %65, 1
  %67 = trunc i32 %1 to i1
  %68 = srem i32 %1, 4
  %69 = zext nneg i32 %58 to i64
  br label %70

70:                                               ; preds = %94, %63
  %71 = phi i64 [ 0, %63 ], [ %95, %94 ]
  %72 = getelementptr inbounds nuw [4 x i8], ptr %61, i64 %71
  %73 = load i32, ptr %72, align 4, !tbaa !13
  %74 = icmp eq i32 %73, 0
  br i1 %74, label %106, label %75

75:                                               ; preds = %70
  %76 = icmp ult i32 %73, 5
  br i1 %76, label %77, label %80

77:                                               ; preds = %75
  %78 = add nsw i32 %73, -1
  %79 = icmp eq i32 %68, %78
  br i1 %79, label %106, label %94

80:                                               ; preds = %75
  %81 = add i32 %73, -5
  %82 = icmp ult i32 %81, 4
  br i1 %82, label %83, label %85

83:                                               ; preds = %80
  %84 = icmp eq i32 %68, %81
  br i1 %84, label %94, label %106

85:                                               ; preds = %80
  switch i32 %73, label %94 [
    i32 9, label %93
    i32 10, label %86
    i32 11, label %87
    i32 12, label %90
  ]

86:                                               ; preds = %85
  br i1 %66, label %106, label %94

87:                                               ; preds = %85
  %88 = load i32, ptr %64, align 4, !tbaa !13
  %89 = icmp slt i32 %88, 4
  br i1 %89, label %94, label %106

90:                                               ; preds = %85
  %91 = load i32, ptr %64, align 4, !tbaa !13
  %92 = icmp sgt i32 %91, 3
  br i1 %92, label %94, label %106

93:                                               ; preds = %85
  br i1 %67, label %94, label %106

94:                                               ; preds = %93, %90, %87, %86, %85, %83, %77
  %95 = add nuw nsw i64 %71, 1
  %96 = icmp eq i64 %95, %69
  br i1 %96, label %106, label %70, !llvm.loop !75

97:                                               ; preds = %18
  %98 = add i64 %16, 2
  store i64 %98, ptr @ops, align 8, !tbaa !11
  %99 = getelementptr inbounds nuw i8, ptr %0, i64 20
  %100 = getelementptr inbounds [128 x i8], ptr %99, i64 %10
  %101 = getelementptr inbounds [4 x i8], ptr %100, i64 %12
  %102 = load i32, ptr %101, align 4, !tbaa !13
  %103 = icmp eq i32 %102, 0
  %104 = zext i1 %103 to i32
  br label %106

105:                                              ; preds = %18
  br label %106

106:                                              ; preds = %94, %93, %90, %87, %86, %83, %77, %70, %9, %56, %51, %46, %42, %39, %38, %34, %26, %19, %18, %105, %97, %6
  %107 = phi i32 [ 0, %6 ], [ 0, %105 ], [ 0, %9 ], [ 1, %18 ], [ 0, %38 ], [ %104, %97 ], [ 1, %19 ], [ %30, %26 ], [ %37, %34 ], [ %41, %39 ], [ %45, %42 ], [ %50, %46 ], [ %55, %51 ], [ 0, %56 ], [ 0, %94 ], [ 1, %70 ], [ 1, %93 ], [ 1, %90 ], [ 1, %77 ], [ 1, %86 ], [ 1, %87 ], [ 1, %83 ]
  ret i32 %107
}

; Function Attrs: nofree nounwind
declare noalias noundef ptr @fopen(ptr noundef readonly captures(none), ptr noundef readonly captures(none)) local_unnamed_addr #4

; Function Attrs: nofree nounwind
declare noundef i32 @fprintf(ptr noundef captures(none), ptr noundef readonly captures(none), ...) local_unnamed_addr #4

; Function Attrs: nofree nounwind
declare noundef i32 @fclose(ptr noundef captures(none)) local_unnamed_addr #4

; Function Attrs: mustprogress nocallback nofree nounwind willreturn
declare i64 @strtol(ptr noundef readonly, ptr noundef captures(none), i32 noundef) local_unnamed_addr #7

; Function Attrs: nofree nounwind
declare noundef i32 @puts(ptr noundef readonly captures(none)) local_unnamed_addr #8

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.smax.i32(i32, i32) #9

; Function Attrs: nofree nounwind
declare noundef i64 @fwrite(ptr noundef readonly captures(none), i64 noundef, i64 noundef, ptr noundef captures(none)) local_unnamed_addr #8

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.umin.i32(i32, i32) #9

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.vector.reduce.add.v4i32(<4 x i32>) #9

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: read)
declare ptr @llvm.load.relative.i64(ptr, i64) #10

attributes #0 = { nofree nounwind sspstrong uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nofree norecurse nosync nounwind sspstrong memory(read, inaccessiblemem: none, target_mem: none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nofree nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #6 = { nofree norecurse nosync nounwind sspstrong memory(readwrite, argmem: read, inaccessiblemem: none, target_mem: none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #7 = { mustprogress nocallback nofree nounwind willreturn "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #8 = { nofree nounwind }
attributes #9 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #10 = { nocallback nofree nosync nounwind willreturn memory(argmem: read) }
attributes #11 = { nounwind }
attributes #12 = { nounwind willreturn memory(read) }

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
!13 = !{!6, !6, i64 0}
!14 = distinct !{!14, !10}
!15 = distinct !{!15, !10}
!16 = distinct !{!16, !10}
!17 = distinct !{!17, !10}
!18 = distinct !{!18, !10}
!19 = distinct !{!19, !10}
!20 = !{!21, !21, i64 0}
!21 = !{!"p1 omnipotent char", !22, i64 0}
!22 = !{!"any pointer", !7, i64 0}
!23 = distinct !{null}
!24 = distinct !{!24, !10}
!25 = !{!26, !6, i64 0}
!26 = !{!"", !6, i64 0, !6, i64 4, !7, i64 8, !7, i64 20}
!27 = !{!26, !6, i64 4}
!28 = distinct !{!28, !10}
!29 = !{!30}
!30 = distinct !{!30, !31, !"score: argument 0"}
!31 = distinct !{!31, !"score"}
!32 = distinct !{!32, !10}
!33 = distinct !{!33, !10}
!34 = distinct !{!34, !10}
!35 = distinct !{!35, !10}
!36 = !{!37}
!37 = distinct !{!37, !38, !"score: argument 0"}
!38 = distinct !{!38, !"score"}
!39 = !{!40}
!40 = distinct !{!40, !41, !"score: argument 0"}
!41 = distinct !{!41, !"score"}
!42 = distinct !{!42, !10}
!43 = distinct !{!43, !10}
!44 = distinct !{!44, !10}
!45 = distinct !{!45, !10, !46}
!46 = !{!"llvm.loop.peeled.count", i32 1}
!47 = !{!48}
!48 = distinct !{!48, !49, !"score: argument 0"}
!49 = distinct !{!49, !"score"}
!50 = distinct !{!50, !10}
!51 = distinct !{!51, !10}
!52 = distinct !{!52, !10}
!53 = distinct !{!53, !10}
!54 = !{!55}
!55 = distinct !{!55, !56, !"score: argument 0"}
!56 = distinct !{!56, !"score"}
!57 = distinct !{!57, !10}
!58 = !{!59}
!59 = distinct !{!59, !60, !"score: argument 0"}
!60 = distinct !{!60, !"score"}
!61 = distinct !{!61, !10}
!62 = distinct !{!62, !10}
!63 = distinct !{!63, !10}
!64 = distinct !{!64, !10}
!65 = distinct !{!65, !10}
!66 = distinct !{!66, !10}
!67 = distinct !{!67, !10}
!68 = distinct !{!68, !10}
!69 = distinct !{!69, !10}
!70 = distinct !{!70, !10}
!71 = distinct !{!71, !10}
!72 = distinct !{!72, !10}
!73 = distinct !{!73, !10}
!74 = distinct !{!74, !10}
!75 = distinct !{!75, !10}
