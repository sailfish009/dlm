; ModuleID = 'src/semiring.c'
source_filename = "src/semiring.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@.str = private unnamed_addr constant [7 x i8] c"--emit\00", align 1
@rs = internal unnamed_addr global i64 0, align 8
@.str.1 = private unnamed_addr constant [132 x i8] c"SEMIRING labels=C-self-vs-C-BFS bool_match=%d/%d tropical_match=%d/%d bool_pos=%d bool_neg=%d fwd_unreachable=%d hop_eq_bminusa=%d\0A\00", align 1
@.str.2 = private unnamed_addr constant [114 x i8] c"SEMIRING units facts=%d | join: saved/fact=%d breakeven=%.0f net=%ld | hop: saved/fact=%d breakeven=%.0f net=%ld\0A\00", align 1
@.str.4 = private unnamed_addr constant [16 x i8] c"SEMIRING-C-PASS\00", align 1
@.str.5 = private unnamed_addr constant [16 x i8] c"SEMIRING-C-FAIL\00", align 1
@.str.6 = private unnamed_addr constant [2 x i8] c"w\00", align 1
@.str.7 = private unnamed_addr constant [89 x i8] c";; \EC\9E\90\EB\8F\99 \EC\83\9D\EC\84\B1: semiring.c --emit\0A(define sc-n %d)\0A(define sc-L %d)\0A(define sc-eps 0)\0A\00", align 1
@.str.8 = private unnamed_addr constant [23 x i8] c"(define sc-edges (list\00", align 1
@adj = internal unnamed_addr global [32 x i64] zeroinitializer, align 16
@.str.9 = private unnamed_addr constant [14 x i8] c" (list %d %d)\00", align 1
@.str.10 = private unnamed_addr constant [44 x i8] c"))\0A(define sc-S (list))\0A(define sr-qs (list\00", align 1
@.str.11 = private unnamed_addr constant [17 x i8] c" (list %d %d %d)\00", align 1
@.str.12 = private unnamed_addr constant [4 x i8] c"))\0A\00", align 1
@.str.13 = private unnamed_addr constant [24 x i8] c"SEMIRING-EMIT pairs=%d\0A\00", align 1

; Function Attrs: nofree nounwind sspstrong uwtable
define dso_local range(i32 0, 2) i32 @main(i32 noundef %0, ptr nofree noundef readonly captures(none) %1) local_unnamed_addr #0 {
  %3 = alloca [32 x i32], align 16
  %4 = alloca [32 x i32], align 16
  %5 = alloca [32 x [32 x i32]], align 16
  %6 = alloca [32 x i64], align 16
  %7 = alloca [32 x [32 x i32]], align 16
  %8 = icmp sgt i32 %0, 2
  br i1 %8, label %10, label %9

9:                                                ; preds = %10, %2
  br label %147

10:                                               ; preds = %2
  %11 = getelementptr inbounds nuw i8, ptr %1, i64 8
  %12 = load ptr, ptr %11, align 8, !tbaa !9
  %13 = tail call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %12, ptr noundef nonnull dereferenceable(7) @.str) #10
  %14 = icmp eq i32 %13, 0
  br i1 %14, label %15, label %9

15:                                               ; preds = %10
  %16 = getelementptr inbounds nuw i8, ptr %1, i64 16
  %17 = load ptr, ptr %16, align 8, !tbaa !9
  store i64 88172645463325252, ptr @rs, align 8, !tbaa !12
  tail call fastcc void @build()
  call void @llvm.lifetime.start.p0(ptr nonnull %5) #11
  br label %18

18:                                               ; preds = %22, %15
  %19 = phi i64 [ 0, %15 ], [ %23, %22 ]
  %20 = getelementptr inbounds nuw [128 x i8], ptr %5, i64 %19
  %21 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %19
  br label %25

22:                                               ; preds = %45
  %23 = add nuw nsw i64 %19, 1
  %24 = icmp eq i64 %23, 32
  br i1 %24, label %50, label %18, !llvm.loop !14

25:                                               ; preds = %45, %18
  %26 = phi i64 [ 0, %18 ], [ %48, %45 ]
  %27 = icmp eq i64 %19, %26
  br i1 %27, label %34, label %28

28:                                               ; preds = %25
  %29 = load i64, ptr %21, align 8, !tbaa !12
  %30 = shl nuw nsw i64 1, %26
  %31 = and i64 %29, %30
  %32 = icmp eq i64 %31, 0
  %33 = select i1 %32, i32 1000000, i32 1
  br label %34

34:                                               ; preds = %28, %25
  %35 = phi i32 [ %33, %28 ], [ 0, %25 ]
  %36 = getelementptr inbounds nuw [4 x i8], ptr %20, i64 %26
  store i32 %35, ptr %36, align 8, !tbaa !16
  %37 = or disjoint i64 %26, 1
  %38 = icmp eq i64 %19, %37
  br i1 %38, label %45, label %39

39:                                               ; preds = %34
  %40 = load i64, ptr %21, align 8, !tbaa !12
  %41 = shl nuw nsw i64 2, %26
  %42 = and i64 %40, %41
  %43 = icmp eq i64 %42, 0
  %44 = select i1 %43, i32 1000000, i32 1
  br label %45

45:                                               ; preds = %39, %34
  %46 = phi i32 [ %44, %39 ], [ 0, %34 ]
  %47 = getelementptr inbounds nuw [4 x i8], ptr %20, i64 %37
  store i32 %46, ptr %47, align 4, !tbaa !16
  %48 = add nuw nsw i64 %26, 2
  %49 = icmp eq i64 %48, 32
  br i1 %49, label %22, label %25, !llvm.loop !17

50:                                               ; preds = %22, %55
  %51 = phi i32 [ %56, %55 ], [ 0, %22 ]
  br label %52

52:                                               ; preds = %58, %50
  %53 = phi i64 [ 0, %50 ], [ %59, %58 ]
  %54 = getelementptr inbounds nuw [128 x i8], ptr %5, i64 %53
  br label %61

55:                                               ; preds = %58
  %56 = add nuw nsw i32 %51, 1
  %57 = icmp eq i32 %56, 8
  br i1 %57, label %90, label %50, !llvm.loop !18

58:                                               ; preds = %87
  %59 = add nuw nsw i64 %53, 1
  %60 = icmp eq i64 %59, 32
  br i1 %60, label %55, label %52, !llvm.loop !19

61:                                               ; preds = %87, %52
  %62 = phi i64 [ 0, %52 ], [ %88, %87 ]
  %63 = getelementptr inbounds nuw [4 x i8], ptr %54, i64 %62
  %64 = load i32, ptr %63, align 4, !tbaa !16
  %65 = icmp sgt i32 %64, 999999
  br i1 %65, label %87, label %66

66:                                               ; preds = %61
  %67 = getelementptr inbounds nuw [128 x i8], ptr %5, i64 %62
  br label %68

68:                                               ; preds = %68, %66
  %69 = phi i64 [ 0, %66 ], [ %85, %68 ]
  %70 = load i32, ptr %63, align 4, !tbaa !16
  %71 = getelementptr inbounds nuw [4 x i8], ptr %67, i64 %69
  %72 = load i32, ptr %71, align 8, !tbaa !16
  %73 = add nsw i32 %72, %70
  %74 = getelementptr inbounds nuw [4 x i8], ptr %54, i64 %69
  %75 = load i32, ptr %74, align 8, !tbaa !16
  %76 = tail call i32 @llvm.smin.i32(i32 %73, i32 %75)
  store i32 %76, ptr %74, align 8
  %77 = or disjoint i64 %69, 1
  %78 = load i32, ptr %63, align 4, !tbaa !16
  %79 = getelementptr inbounds nuw [4 x i8], ptr %67, i64 %77
  %80 = load i32, ptr %79, align 4, !tbaa !16
  %81 = add nsw i32 %80, %78
  %82 = getelementptr inbounds nuw [4 x i8], ptr %54, i64 %77
  %83 = load i32, ptr %82, align 4, !tbaa !16
  %84 = tail call i32 @llvm.smin.i32(i32 %81, i32 %83)
  store i32 %84, ptr %82, align 4
  %85 = add nuw nsw i64 %69, 2
  %86 = icmp eq i64 %85, 32
  br i1 %86, label %87, label %68, !llvm.loop !20

87:                                               ; preds = %68, %61
  %88 = add nuw nsw i64 %62, 1
  %89 = icmp eq i64 %88, 32
  br i1 %89, label %58, label %61, !llvm.loop !22

90:                                               ; preds = %55
  %91 = tail call noalias ptr @fopen(ptr noundef readonly %17, ptr noundef nonnull @.str.6)
  %92 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %91, ptr noundef nonnull @.str.7, i32 noundef 32, i32 noundef 32) #11
  %93 = tail call i64 @fwrite(ptr nonnull @.str.8, i64 22, i64 1, ptr %91)
  br label %94

94:                                               ; preds = %100, %90
  %95 = phi i64 [ 0, %90 ], [ %101, %100 ]
  %96 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %95
  %97 = trunc nuw nsw i64 %95 to i32
  br label %103

98:                                               ; preds = %100
  %99 = tail call i64 @fwrite(ptr nonnull @.str.10, i64 43, i64 1, ptr %91)
  br label %115

100:                                              ; preds = %112
  %101 = add nuw nsw i64 %95, 1
  %102 = icmp eq i64 %101, 32
  br i1 %102, label %98, label %94, !llvm.loop !23

103:                                              ; preds = %112, %94
  %104 = phi i64 [ 0, %94 ], [ %113, %112 ]
  %105 = load i64, ptr %96, align 8, !tbaa !12
  %106 = shl nuw nsw i64 1, %104
  %107 = and i64 %105, %106
  %108 = icmp eq i64 %107, 0
  br i1 %108, label %112, label %109

109:                                              ; preds = %103
  %110 = trunc nuw nsw i64 %104 to i32
  %111 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %91, ptr noundef nonnull @.str.9, i32 noundef %97, i32 noundef %110) #11
  br label %112

112:                                              ; preds = %109, %103
  %113 = add nuw nsw i64 %104, 1
  %114 = icmp eq i64 %113, 32
  br i1 %114, label %100, label %103, !llvm.loop !24

115:                                              ; preds = %120, %98
  %116 = phi i64 [ 0, %98 ], [ %121, %120 ]
  %117 = phi i32 [ 0, %98 ], [ %136, %120 ]
  %118 = getelementptr inbounds nuw [128 x i8], ptr %5, i64 %116
  %119 = trunc nuw nsw i64 %116 to i32
  br label %123

120:                                              ; preds = %135
  %121 = add nuw nsw i64 %116, 1
  %122 = icmp eq i64 %121, 32
  br i1 %122, label %139, label %115, !llvm.loop !25

123:                                              ; preds = %135, %115
  %124 = phi i64 [ 0, %115 ], [ %137, %135 ]
  %125 = phi i32 [ %117, %115 ], [ %136, %135 ]
  %126 = icmp eq i64 %116, %124
  br i1 %126, label %135, label %127

127:                                              ; preds = %123
  %128 = getelementptr inbounds nuw [4 x i8], ptr %118, i64 %124
  %129 = load i32, ptr %128, align 4, !tbaa !16
  %130 = icmp sgt i32 %129, 999999
  %131 = select i1 %130, i32 -1, i32 %129
  %132 = trunc nuw nsw i64 %124 to i32
  %133 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %91, ptr noundef nonnull @.str.11, i32 noundef %119, i32 noundef %132, i32 noundef %131) #11
  %134 = add nsw i32 %125, 1
  br label %135

135:                                              ; preds = %127, %123
  %136 = phi i32 [ %125, %123 ], [ %134, %127 ]
  %137 = add nuw nsw i64 %124, 1
  %138 = icmp eq i64 %137, 32
  br i1 %138, label %120, label %123, !llvm.loop !26

139:                                              ; preds = %120
  %140 = tail call i64 @fwrite(ptr nonnull @.str.12, i64 3, i64 1, ptr %91)
  %141 = tail call i32 @fclose(ptr noundef %91)
  %142 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.13, i32 noundef %136)
  call void @llvm.lifetime.end.p0(ptr nonnull %5) #11
  br label %384

143:                                              ; preds = %268
  %144 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.1, i32 noundef %362, i32 noundef %360, i32 noundef %361, i32 noundef %360, i32 noundef %359, i32 noundef %358, i32 noundef %357, i32 noundef %356)
  %145 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.2, i32 noundef 100, i32 noundef 2, double noundef 6.000000e+01, i64 noundef 80, i32 noundef 1, double noundef 1.200000e+02, i64 noundef -20)
  %146 = icmp eq i32 %362, %360
  br i1 %146, label %365, label %380

147:                                              ; preds = %9, %268
  %148 = phi i64 [ %269, %268 ], [ 0, %9 ]
  %149 = phi i32 [ %362, %268 ], [ 0, %9 ]
  %150 = phi i32 [ %361, %268 ], [ 0, %9 ]
  %151 = phi i32 [ %360, %268 ], [ 0, %9 ]
  %152 = phi i32 [ %359, %268 ], [ 0, %9 ]
  %153 = phi i32 [ %358, %268 ], [ 0, %9 ]
  %154 = phi i32 [ %357, %268 ], [ 0, %9 ]
  %155 = phi i32 [ %356, %268 ], [ 0, %9 ]
  %156 = mul nuw nsw i64 %148, 1000
  %157 = add nuw nsw i64 %156, 88172645463325252
  store i64 %157, ptr @rs, align 8, !tbaa !12
  tail call fastcc void @build()
  call void @llvm.lifetime.start.p0(ptr nonnull %6) #11
  call void @llvm.memcpy.p0.p0.i64(ptr noundef nonnull align 16 dereferenceable(256) %6, ptr noundef nonnull align 16 dereferenceable(256) @adj, i64 256, i1 false), !tbaa !12
  br label %158

158:                                              ; preds = %160, %147
  %159 = phi i32 [ %161, %160 ], [ 0, %147 ]
  br label %163

160:                                              ; preds = %178
  %161 = add nuw nsw i32 %159, 1
  %162 = icmp eq i32 %161, 8
  br i1 %162, label %182, label %158, !llvm.loop !27

163:                                              ; preds = %178, %158
  %164 = phi i64 [ 0, %158 ], [ %180, %178 ]
  %165 = getelementptr inbounds nuw [8 x i8], ptr %6, i64 %164
  %166 = load i64, ptr %165, align 8, !tbaa !12
  %167 = icmp eq i64 %166, 0
  br i1 %167, label %178, label %168

168:                                              ; preds = %163, %168
  %169 = phi i64 [ %173, %168 ], [ %166, %163 ]
  %170 = phi i64 [ %176, %168 ], [ %166, %163 ]
  %171 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %169, i1 true)
  %172 = add i64 %169, -1
  %173 = and i64 %172, %169
  %174 = getelementptr inbounds nuw [8 x i8], ptr %6, i64 %171
  %175 = load i64, ptr %174, align 8, !tbaa !12
  %176 = or i64 %175, %170
  %177 = icmp eq i64 %173, 0
  br i1 %177, label %178, label %168, !llvm.loop !28

178:                                              ; preds = %168, %163
  %179 = phi i64 [ 0, %163 ], [ %176, %168 ]
  store i64 %179, ptr %165, align 8, !tbaa !12
  %180 = add nuw nsw i64 %164, 1
  %181 = icmp eq i64 %180, 32
  br i1 %181, label %160, label %163, !llvm.loop !29

182:                                              ; preds = %160
  call void @llvm.lifetime.start.p0(ptr nonnull %7) #11
  br label %183

183:                                              ; preds = %187, %182
  %184 = phi i64 [ 0, %182 ], [ %188, %187 ]
  %185 = getelementptr inbounds nuw [128 x i8], ptr %7, i64 %184
  %186 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %184
  br label %190

187:                                              ; preds = %210
  %188 = add nuw nsw i64 %184, 1
  %189 = icmp eq i64 %188, 32
  br i1 %189, label %215, label %183, !llvm.loop !14

190:                                              ; preds = %210, %183
  %191 = phi i64 [ 0, %183 ], [ %213, %210 ]
  %192 = icmp eq i64 %184, %191
  br i1 %192, label %199, label %193

193:                                              ; preds = %190
  %194 = load i64, ptr %186, align 8, !tbaa !12
  %195 = shl nuw nsw i64 1, %191
  %196 = and i64 %194, %195
  %197 = icmp eq i64 %196, 0
  %198 = select i1 %197, i32 1000000, i32 1
  br label %199

199:                                              ; preds = %193, %190
  %200 = phi i32 [ %198, %193 ], [ 0, %190 ]
  %201 = getelementptr inbounds nuw [4 x i8], ptr %185, i64 %191
  store i32 %200, ptr %201, align 8, !tbaa !16
  %202 = or disjoint i64 %191, 1
  %203 = icmp eq i64 %184, %202
  br i1 %203, label %210, label %204

204:                                              ; preds = %199
  %205 = load i64, ptr %186, align 8, !tbaa !12
  %206 = shl nuw nsw i64 2, %191
  %207 = and i64 %205, %206
  %208 = icmp eq i64 %207, 0
  %209 = select i1 %208, i32 1000000, i32 1
  br label %210

210:                                              ; preds = %204, %199
  %211 = phi i32 [ %209, %204 ], [ 0, %199 ]
  %212 = getelementptr inbounds nuw [4 x i8], ptr %185, i64 %202
  store i32 %211, ptr %212, align 4, !tbaa !16
  %213 = add nuw nsw i64 %191, 2
  %214 = icmp eq i64 %213, 32
  br i1 %214, label %187, label %190, !llvm.loop !17

215:                                              ; preds = %187, %220
  %216 = phi i32 [ %221, %220 ], [ 0, %187 ]
  br label %217

217:                                              ; preds = %223, %215
  %218 = phi i64 [ 0, %215 ], [ %224, %223 ]
  %219 = getelementptr inbounds nuw [128 x i8], ptr %7, i64 %218
  br label %226

220:                                              ; preds = %223
  %221 = add nuw nsw i32 %216, 1
  %222 = icmp eq i32 %221, 8
  br i1 %222, label %255, label %215, !llvm.loop !18

223:                                              ; preds = %252
  %224 = add nuw nsw i64 %218, 1
  %225 = icmp eq i64 %224, 32
  br i1 %225, label %220, label %217, !llvm.loop !19

226:                                              ; preds = %252, %217
  %227 = phi i64 [ 0, %217 ], [ %253, %252 ]
  %228 = getelementptr inbounds nuw [4 x i8], ptr %219, i64 %227
  %229 = load i32, ptr %228, align 4, !tbaa !16
  %230 = icmp sgt i32 %229, 999999
  br i1 %230, label %252, label %231

231:                                              ; preds = %226
  %232 = getelementptr inbounds nuw [128 x i8], ptr %7, i64 %227
  br label %233

233:                                              ; preds = %233, %231
  %234 = phi i64 [ 0, %231 ], [ %250, %233 ]
  %235 = load i32, ptr %228, align 4, !tbaa !16
  %236 = getelementptr inbounds nuw [4 x i8], ptr %232, i64 %234
  %237 = load i32, ptr %236, align 8, !tbaa !16
  %238 = add nsw i32 %237, %235
  %239 = getelementptr inbounds nuw [4 x i8], ptr %219, i64 %234
  %240 = load i32, ptr %239, align 8, !tbaa !16
  %241 = tail call i32 @llvm.smin.i32(i32 %238, i32 %240)
  store i32 %241, ptr %239, align 8
  %242 = or disjoint i64 %234, 1
  %243 = load i32, ptr %228, align 4, !tbaa !16
  %244 = getelementptr inbounds nuw [4 x i8], ptr %232, i64 %242
  %245 = load i32, ptr %244, align 4, !tbaa !16
  %246 = add nsw i32 %245, %243
  %247 = getelementptr inbounds nuw [4 x i8], ptr %219, i64 %242
  %248 = load i32, ptr %247, align 4, !tbaa !16
  %249 = tail call i32 @llvm.smin.i32(i32 %246, i32 %248)
  store i32 %249, ptr %247, align 4
  %250 = add nuw nsw i64 %234, 2
  %251 = icmp eq i64 %250, 32
  br i1 %251, label %252, label %233, !llvm.loop !30

252:                                              ; preds = %233, %226
  %253 = add nuw nsw i64 %227, 1
  %254 = icmp eq i64 %253, 32
  br i1 %254, label %223, label %226, !llvm.loop !22

255:                                              ; preds = %220, %271
  %256 = phi i64 [ %272, %271 ], [ 0, %220 ]
  %257 = phi i32 [ %362, %271 ], [ %149, %220 ]
  %258 = phi i32 [ %361, %271 ], [ %150, %220 ]
  %259 = phi i32 [ %360, %271 ], [ %151, %220 ]
  %260 = phi i32 [ %359, %271 ], [ %152, %220 ]
  %261 = phi i32 [ %358, %271 ], [ %153, %220 ]
  %262 = phi i32 [ %357, %271 ], [ %154, %220 ]
  %263 = phi i32 [ %356, %271 ], [ %155, %220 ]
  %264 = getelementptr inbounds nuw [4 x i8], ptr %3, i64 %256
  %265 = getelementptr inbounds nuw [8 x i8], ptr %6, i64 %256
  %266 = getelementptr inbounds nuw [128 x i8], ptr %7, i64 %256
  %267 = trunc nuw nsw i64 %256 to i32
  br label %274

268:                                              ; preds = %271
  call void @llvm.lifetime.end.p0(ptr nonnull %7) #11
  call void @llvm.lifetime.end.p0(ptr nonnull %6) #11
  %269 = add nuw nsw i64 %148, 1
  %270 = icmp eq i64 %269, 5
  br i1 %270, label %143, label %147, !llvm.loop !31

271:                                              ; preds = %355
  %272 = add nuw nsw i64 %256, 1
  %273 = icmp eq i64 %272, 32
  br i1 %273, label %268, label %255, !llvm.loop !32

274:                                              ; preds = %255, %355
  %275 = phi i64 [ 0, %255 ], [ %363, %355 ]
  %276 = phi i32 [ %257, %255 ], [ %362, %355 ]
  %277 = phi i32 [ %258, %255 ], [ %361, %355 ]
  %278 = phi i32 [ %259, %255 ], [ %360, %355 ]
  %279 = phi i32 [ %260, %255 ], [ %359, %355 ]
  %280 = phi i32 [ %261, %255 ], [ %358, %355 ]
  %281 = phi i32 [ %262, %255 ], [ %357, %355 ]
  %282 = phi i32 [ %263, %255 ], [ %356, %355 ]
  %283 = icmp eq i64 %256, %275
  br i1 %283, label %355, label %284

284:                                              ; preds = %274
  call void @llvm.lifetime.start.p0(ptr nonnull %3) #11
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(128) %3, i8 -1, i64 128, i1 false), !tbaa !16
  call void @llvm.lifetime.start.p0(ptr nonnull %4) #11
  store i32 %267, ptr %4, align 16, !tbaa !16
  store i32 0, ptr %264, align 4, !tbaa !16
  br label %289

285:                                              ; preds = %317, %289
  %286 = phi i32 [ %291, %289 ], [ %318, %317 ]
  %287 = sext i32 %286 to i64
  %288 = icmp slt i64 %292, %287
  br i1 %288, label %289, label %320, !llvm.loop !33

289:                                              ; preds = %285, %284
  %290 = phi i64 [ 0, %284 ], [ %292, %285 ]
  %291 = phi i32 [ 1, %284 ], [ %286, %285 ]
  %292 = add nuw nsw i64 %290, 1
  %293 = getelementptr inbounds nuw [4 x i8], ptr %4, i64 %290
  %294 = load i32, ptr %293, align 4, !tbaa !16
  %295 = sext i32 %294 to i64
  %296 = getelementptr inbounds [8 x i8], ptr @adj, i64 %295
  %297 = load i64, ptr %296, align 8, !tbaa !12
  %298 = icmp eq i64 %297, 0
  br i1 %298, label %285, label %299

299:                                              ; preds = %289
  %300 = getelementptr inbounds [4 x i8], ptr %3, i64 %295
  br label %301

301:                                              ; preds = %317, %299
  %302 = phi i64 [ %297, %299 ], [ %306, %317 ]
  %303 = phi i32 [ %291, %299 ], [ %318, %317 ]
  %304 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %302, i1 true)
  %305 = add i64 %302, -1
  %306 = and i64 %305, %302
  %307 = getelementptr inbounds nuw [4 x i8], ptr %3, i64 %304
  %308 = load i32, ptr %307, align 4, !tbaa !16
  %309 = icmp slt i32 %308, 0
  br i1 %309, label %310, label %317

310:                                              ; preds = %301
  %311 = trunc nuw nsw i64 %304 to i32
  %312 = load i32, ptr %300, align 4, !tbaa !16
  %313 = add nsw i32 %312, 1
  store i32 %313, ptr %307, align 4, !tbaa !16
  %314 = add nsw i32 %303, 1
  %315 = sext i32 %303 to i64
  %316 = getelementptr inbounds [4 x i8], ptr %4, i64 %315
  store i32 %311, ptr %316, align 4, !tbaa !16
  br label %317

317:                                              ; preds = %310, %301
  %318 = phi i32 [ %314, %310 ], [ %303, %301 ]
  %319 = icmp eq i64 %306, 0
  br i1 %319, label %285, label %301, !llvm.loop !34

320:                                              ; preds = %285
  %321 = getelementptr inbounds nuw [4 x i8], ptr %3, i64 %275
  %322 = load i32, ptr %321, align 4, !tbaa !16
  call void @llvm.lifetime.end.p0(ptr nonnull %4) #11
  call void @llvm.lifetime.end.p0(ptr nonnull %3) #11
  %323 = load i64, ptr %265, align 8, !tbaa !12
  %324 = lshr i64 %323, %275
  %325 = getelementptr inbounds nuw [4 x i8], ptr %266, i64 %275
  %326 = load i32, ptr %325, align 4, !tbaa !16
  %327 = icmp sgt i32 %326, 999999
  %328 = select i1 %327, i32 -1, i32 %326
  %329 = add nsw i32 %278, 1
  %330 = icmp sgt i32 %322, -1
  %331 = xor i1 %330, true
  %332 = zext i1 %331 to i32
  %333 = add nsw i32 %280, %332
  %334 = zext i1 %330 to i32
  %335 = add nsw i32 %279, %334
  %336 = icmp samesign ult i64 %256, %275
  %337 = icmp slt i32 %322, 0
  %338 = select i1 %336, i1 %337, i1 false
  %339 = zext i1 %338 to i32
  %340 = add nsw i32 %281, %339
  %341 = sub nuw nsw i64 %275, %256
  %342 = zext i32 %326 to i64
  %343 = icmp eq i64 %341, %342
  %344 = select i1 %336, i1 %343, i1 false
  %345 = zext i1 %344 to i32
  %346 = add nsw i32 %282, %345
  %347 = trunc i64 %324 to i1
  %348 = xor i1 %330, %347
  %349 = xor i1 %348, true
  %350 = zext i1 %349 to i32
  %351 = add nsw i32 %276, %350
  %352 = icmp eq i32 %328, %322
  %353 = zext i1 %352 to i32
  %354 = add nsw i32 %277, %353
  br label %355

355:                                              ; preds = %274, %320
  %356 = phi i32 [ %282, %274 ], [ %346, %320 ]
  %357 = phi i32 [ %281, %274 ], [ %340, %320 ]
  %358 = phi i32 [ %280, %274 ], [ %333, %320 ]
  %359 = phi i32 [ %279, %274 ], [ %335, %320 ]
  %360 = phi i32 [ %278, %274 ], [ %329, %320 ]
  %361 = phi i32 [ %277, %274 ], [ %354, %320 ]
  %362 = phi i32 [ %276, %274 ], [ %351, %320 ]
  %363 = add nuw nsw i64 %275, 1
  %364 = icmp eq i64 %363, 32
  br i1 %364, label %271, label %274, !llvm.loop !35

365:                                              ; preds = %143
  %366 = icmp eq i32 %361, %360
  %367 = icmp sgt i32 %358, 0
  %368 = select i1 %366, i1 %367, i1 false
  %369 = icmp sgt i32 %359, 0
  %370 = select i1 %368, i1 %369, i1 false
  %371 = icmp sgt i32 %357, 19
  %372 = select i1 %370, i1 %371, i1 false
  br i1 %372, label %373, label %380

373:                                              ; preds = %365
  %374 = sdiv i32 %360, 2
  %375 = icmp slt i32 %356, %374
  %376 = freeze i1 %375
  %377 = select i1 %376, ptr @.str.4, ptr @.str.5
  %378 = xor i1 %376, true
  %379 = zext i1 %378 to i32
  br label %380

380:                                              ; preds = %373, %143, %365
  %381 = phi i32 [ 1, %143 ], [ %379, %373 ], [ 1, %365 ]
  %382 = phi ptr [ @.str.5, %143 ], [ %377, %373 ], [ @.str.5, %365 ]
  %383 = tail call i32 @puts(ptr nonnull dereferenceable(1) %382)
  br label %384

384:                                              ; preds = %380, %139
  %385 = phi i32 [ 0, %139 ], [ %381, %380 ]
  ret i32 %385
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read)
declare i32 @strcmp(ptr noundef captures(none), ptr noundef captures(none)) local_unnamed_addr #1

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #2

; Function Attrs: nofree norecurse nosync nounwind sspstrong memory(readwrite, argmem: none, inaccessiblemem: none, target_mem: none) uwtable
define internal fastcc void @build() unnamed_addr #3 {
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(256) @adj, i8 0, i64 256, i1 false)
  %1 = load i64, ptr @rs, align 8, !tbaa !12
  br label %2

2:                                                ; preds = %0, %21
  %3 = phi i64 [ 0, %0 ], [ %23, %21 ]
  %4 = phi i64 [ 1, %0 ], [ %22, %21 ]
  %5 = phi i64 [ %1, %0 ], [ %11, %21 ]
  %6 = shl i64 %5, 13
  %7 = xor i64 %6, %5
  %8 = lshr i64 %7, 7
  %9 = xor i64 %8, %7
  %10 = shl i64 %9, 17
  %11 = xor i64 %10, %9
  %12 = lshr i64 %11, 11
  %13 = uitofp nneg i64 %12 to double
  %14 = fmul nnan double %13, f0x3CA0000000000000
  %15 = fcmp olt double %14, 5.500000e-01
  br i1 %15, label %16, label %21

16:                                               ; preds = %2
  %17 = shl nuw nsw i64 1, %4
  %18 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %3
  %19 = load i64, ptr %18, align 8, !tbaa !12
  %20 = or i64 %19, %17
  store i64 %20, ptr %18, align 8, !tbaa !12
  br label %21

21:                                               ; preds = %2, %16
  %22 = add nuw nsw i64 %4, 1
  %23 = add nuw nsw i64 %3, 1
  %24 = icmp eq i64 %23, 31
  br i1 %24, label %25, label %2, !llvm.loop !36

25:                                               ; preds = %21, %45
  %26 = phi i64 [ %47, %45 ], [ 0, %21 ]
  %27 = phi i64 [ %46, %45 ], [ %11, %21 ]
  %28 = icmp samesign ult i64 %26, 29
  br i1 %28, label %29, label %45

29:                                               ; preds = %25
  %30 = shl i64 %27, 13
  %31 = xor i64 %30, %27
  %32 = lshr i64 %31, 7
  %33 = xor i64 %32, %31
  %34 = shl i64 %33, 17
  %35 = xor i64 %34, %33
  %36 = lshr i64 %35, 11
  %37 = uitofp nneg i64 %36 to double
  %38 = fmul nnan double %37, f0x3CA0000000000000
  %39 = fcmp olt double %38, 5.000000e-01
  br i1 %39, label %40, label %45

40:                                               ; preds = %29
  %41 = shl nuw nsw i64 8, %26
  %42 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %26
  %43 = load i64, ptr %42, align 8, !tbaa !12
  %44 = or i64 %43, %41
  store i64 %44, ptr %42, align 8, !tbaa !12
  br label %45

45:                                               ; preds = %25, %29, %40
  %46 = phi i64 [ %27, %25 ], [ %35, %29 ], [ %35, %40 ]
  %47 = add nuw nsw i64 %26, 1
  %48 = icmp eq i64 %47, 32
  br i1 %48, label %49, label %25, !llvm.loop !37

49:                                               ; preds = %45, %69
  %50 = phi i64 [ %71, %69 ], [ 0, %45 ]
  %51 = phi i64 [ %70, %69 ], [ %46, %45 ]
  %52 = icmp samesign ult i64 %50, 27
  br i1 %52, label %53, label %69

53:                                               ; preds = %49
  %54 = shl i64 %51, 13
  %55 = xor i64 %54, %51
  %56 = lshr i64 %55, 7
  %57 = xor i64 %56, %55
  %58 = shl i64 %57, 17
  %59 = xor i64 %58, %57
  %60 = lshr i64 %59, 11
  %61 = uitofp nneg i64 %60 to double
  %62 = fmul nnan double %61, f0x3CA0000000000000
  %63 = fcmp olt double %62, 5.000000e-01
  br i1 %63, label %64, label %69

64:                                               ; preds = %53
  %65 = shl nuw nsw i64 32, %50
  %66 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %50
  %67 = load i64, ptr %66, align 8, !tbaa !12
  %68 = or i64 %67, %65
  store i64 %68, ptr %66, align 8, !tbaa !12
  br label %69

69:                                               ; preds = %49, %53, %64
  %70 = phi i64 [ %51, %49 ], [ %59, %53 ], [ %59, %64 ]
  %71 = add nuw nsw i64 %50, 1
  %72 = icmp eq i64 %71, 32
  br i1 %72, label %73, label %49, !llvm.loop !38

73:                                               ; preds = %69, %92
  %74 = phi i64 [ %93, %92 ], [ 2, %69 ]
  %75 = phi i64 [ %81, %92 ], [ %70, %69 ]
  %76 = shl i64 %75, 13
  %77 = xor i64 %76, %75
  %78 = lshr i64 %77, 7
  %79 = xor i64 %78, %77
  %80 = shl i64 %79, 17
  %81 = xor i64 %80, %79
  %82 = lshr i64 %81, 11
  %83 = uitofp nneg i64 %82 to double
  %84 = fmul nnan double %83, f0x3CA0000000000000
  %85 = fcmp olt double %84, 2.000000e-01
  br i1 %85, label %86, label %92

86:                                               ; preds = %73
  %87 = add nsw i64 %74, -2
  %88 = shl nuw nsw i64 1, %87
  %89 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %74
  %90 = load i64, ptr %89, align 8, !tbaa !12
  %91 = or i64 %90, %88
  store i64 %91, ptr %89, align 8, !tbaa !12
  br label %92

92:                                               ; preds = %73, %86
  %93 = add nuw nsw i64 %74, 1
  %94 = icmp eq i64 %93, 32
  br i1 %94, label %95, label %73, !llvm.loop !39

95:                                               ; preds = %92
  store i64 %81, ptr @rs, align 8, !tbaa !12
  store i64 0, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 56), align 8, !tbaa !12
  store i64 0, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 152), align 8, !tbaa !12
  ret void
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #2

; Function Attrs: nofree nounwind
declare noundef i32 @printf(ptr noundef readonly captures(none), ...) local_unnamed_addr #4

; Function Attrs: nofree nounwind
declare noalias noundef ptr @fopen(ptr noundef readonly captures(none), ptr noundef readonly captures(none)) local_unnamed_addr #4

; Function Attrs: nofree nounwind
declare noundef i32 @fprintf(ptr noundef captures(none), ptr noundef readonly captures(none), ...) local_unnamed_addr #4

; Function Attrs: nofree nounwind
declare noundef i32 @fclose(ptr noundef captures(none)) local_unnamed_addr #4

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #5

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.cttz.i64(i64, i1 immarg) #6

; Function Attrs: nofree nounwind
declare noundef i32 @puts(ptr noundef readonly captures(none)) local_unnamed_addr #7

; Function Attrs: nofree nounwind
declare noundef i64 @fwrite(ptr noundef readonly captures(none), i64 noundef, i64 noundef, ptr noundef captures(none)) local_unnamed_addr #7

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.smin.i32(i32, i32) #8

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #9

attributes #0 = { nofree nounwind sspstrong uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #3 = { nofree norecurse nosync nounwind sspstrong memory(readwrite, argmem: none, inaccessiblemem: none, target_mem: none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nofree nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #6 = { mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #7 = { nofree nounwind }
attributes #8 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #9 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #10 = { nounwind willreturn memory(read) }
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
!10 = !{!"p1 omnipotent char", !11, i64 0}
!11 = !{!"any pointer", !7, i64 0}
!12 = !{!13, !13, i64 0}
!13 = !{!"long", !7, i64 0}
!14 = distinct !{!14, !15}
!15 = !{!"llvm.loop.mustprogress"}
!16 = !{!6, !6, i64 0}
!17 = distinct !{!17, !15}
!18 = distinct !{!18, !15}
!19 = distinct !{!19, !15}
!20 = distinct !{!20, !15, !21}
!21 = !{!"llvm.loop.isvectorized", i32 1}
!22 = distinct !{!22, !15}
!23 = distinct !{!23, !15}
!24 = distinct !{!24, !15}
!25 = distinct !{!25, !15}
!26 = distinct !{!26, !15}
!27 = distinct !{!27, !15}
!28 = distinct !{!28, !15}
!29 = distinct !{!29, !15}
!30 = distinct !{!30, !15, !21}
!31 = distinct !{!31, !15}
!32 = distinct !{!32, !15}
!33 = distinct !{!33, !15}
!34 = distinct !{!34, !15}
!35 = distinct !{!35, !15}
!36 = distinct !{!36, !15}
!37 = distinct !{!37, !15}
!38 = distinct !{!38, !15}
!39 = distinct !{!39, !15, !40}
!40 = !{!"llvm.loop.peeled.count", i32 2}
