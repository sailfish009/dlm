; ModuleID = 'src/ded.c'
source_filename = "src/ded.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

%struct.Node = type { i64 }

@.str = private unnamed_addr constant [12 x i8] c"--emit-maru\00", align 1
@.str.1 = private unnamed_addr constant [32 x i8] c"NATIVEDED-C q=3 ok=%d certs=%d\0A\00", align 1
@.str.3 = private unnamed_addr constant [17 x i8] c"NATIVEDED-C-PASS\00", align 1
@.str.4 = private unnamed_addr constant [17 x i8] c"NATIVEDED-C-FAIL\00", align 1
@blocked = internal unnamed_addr global [16 x i32] zeroinitializer, align 32
@g = internal unnamed_addr global [16 x %struct.Node] zeroinitializer, align 64
@.str.5 = private unnamed_addr constant [2 x i8] c"w\00", align 1
@.str.6 = private unnamed_addr constant [54 x i8] c";; \EC\9E\90\EB\8F\99 \EC\83\9D\EC\84\B1 (ded.c --emit-maru). \EC\88\98\EC\A0\95 \EA\B8\88\EC\A7\80.\0A\00", align 1
@.str.7 = private unnamed_addr constant [19 x i8] c"(define ded-n %d)\0A\00", align 1
@.str.8 = private unnamed_addr constant [24 x i8] c"(define ded-edges (list\00", align 1
@.str.9 = private unnamed_addr constant [14 x i8] c" (list %d %d)\00", align 1
@.str.10 = private unnamed_addr constant [4 x i8] c"))\0A\00", align 1
@.str.11 = private unnamed_addr constant [26 x i8] c"(define ded-blocked (list\00", align 1
@.str.12 = private unnamed_addr constant [4 x i8] c" %d\00", align 1
@.str.13 = private unnamed_addr constant [36 x i8] c"(define q%d (list %d %d %d %d (list\00", align 1
@.str.14 = private unnamed_addr constant [5 x i8] c")))\0A\00", align 1
@.str.15 = private unnamed_addr constant [49 x i8] c"NATIVEDED-EMIT path=%s n=%d edges=%d blocked=%d\0A\00", align 1

; Function Attrs: nofree nounwind sspstrong uwtable
define dso_local range(i32 0, 2) i32 @main(i32 noundef %0, ptr nofree noundef readonly captures(none) %1) local_unnamed_addr #0 {
  %3 = alloca [64 x i32], align 16
  %4 = alloca i32, align 4
  %5 = alloca [64 x i32], align 16
  %6 = alloca i32, align 4
  %7 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @g, i64 32), align 16, !tbaa !9
  %8 = or <2 x i64> %7, <i64 32, i64 64>
  store <2 x i64> %8, ptr getelementptr inbounds nuw (i8, ptr @g, i64 32), align 16, !tbaa !9
  %9 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @g, i64 64), align 16, !tbaa !9
  %10 = or <2 x i64> %9, <i64 512, i64 1024>
  store <2 x i64> %10, ptr getelementptr inbounds nuw (i8, ptr @g, i64 64), align 16, !tbaa !9
  %11 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @g, i64 80), align 16, !tbaa !9
  %12 = or <2 x i64> %11, <i64 2048, i64 4096>
  store <2 x i64> %12, ptr getelementptr inbounds nuw (i8, ptr @g, i64 80), align 16, !tbaa !9
  %13 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @g, i64 96), align 16, !tbaa !9
  %14 = or <2 x i64> %13, <i64 8192, i64 16384>
  store <2 x i64> %14, ptr getelementptr inbounds nuw (i8, ptr @g, i64 96), align 16, !tbaa !9
  %15 = load i64, ptr getelementptr inbounds nuw (i8, ptr @g, i64 112), align 16, !tbaa !9
  %16 = or i64 %15, 32768
  store i64 %16, ptr getelementptr inbounds nuw (i8, ptr @g, i64 112), align 16, !tbaa !9
  %17 = load <2 x i64>, ptr @g, align 16, !tbaa !9
  %18 = or <2 x i64> %17, <i64 10, i64 4>
  store <2 x i64> %18, ptr @g, align 16, !tbaa !9
  %19 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @g, i64 16), align 16, !tbaa !9
  %20 = or <2 x i64> %19, <i64 136, i64 16>
  store <2 x i64> %20, ptr getelementptr inbounds nuw (i8, ptr @g, i64 16), align 16, !tbaa !9
  %21 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @g, i64 48), align 16, !tbaa !9
  %22 = or <2 x i64> %21, <i64 128, i64 768>
  store <2 x i64> %22, ptr getelementptr inbounds nuw (i8, ptr @g, i64 48), align 16, !tbaa !9
  store i32 1, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 20), align 4, !tbaa !12
  store i32 1, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 44), align 4, !tbaa !12
  %23 = icmp sgt i32 %0, 2
  br i1 %23, label %24, label %323

24:                                               ; preds = %2
  %25 = getelementptr inbounds nuw i8, ptr %1, i64 8
  %26 = load ptr, ptr %25, align 8, !tbaa !13
  %27 = tail call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %26, ptr noundef nonnull dereferenceable(12) @.str) #8
  %28 = icmp eq i32 %27, 0
  br i1 %28, label %29, label %323

29:                                               ; preds = %24
  %30 = getelementptr inbounds nuw i8, ptr %1, i64 16
  %31 = load ptr, ptr %30, align 8, !tbaa !13
  %32 = tail call noalias ptr @fopen(ptr noundef %31, ptr noundef nonnull @.str.5)
  %33 = tail call i64 @fwrite(ptr nonnull @.str.6, i64 53, i64 1, ptr %32)
  %34 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %32, ptr noundef nonnull @.str.7, i32 noundef 16) #9
  %35 = tail call i64 @fwrite(ptr nonnull @.str.8, i64 23, i64 1, ptr %32)
  br label %36

36:                                               ; preds = %170, %29
  %37 = phi i64 [ 0, %29 ], [ %171, %170 ]
  %38 = getelementptr inbounds nuw [8 x i8], ptr @g, i64 %37
  %39 = load i64, ptr %38, align 8, !tbaa !9
  %40 = and i64 %39, 1
  %41 = icmp eq i64 %40, 0
  br i1 %41, label %51, label %47

42:                                               ; preds = %170
  %43 = tail call i64 @fwrite(ptr nonnull @.str.10, i64 3, i64 1, ptr %32)
  %44 = tail call i64 @fwrite(ptr nonnull @.str.11, i64 25, i64 1, ptr %32)
  %45 = load i32, ptr @blocked, align 16, !tbaa !12
  %46 = icmp eq i32 %45, 0
  br i1 %46, label %175, label %173

47:                                               ; preds = %36
  %48 = trunc nuw nsw i64 %37 to i32
  %49 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %32, ptr noundef nonnull @.str.9, i32 noundef %48, i32 noundef 0) #9
  %50 = load i64, ptr %38, align 8, !tbaa !9
  br label %51

51:                                               ; preds = %47, %36
  %52 = phi i64 [ %39, %36 ], [ %50, %47 ]
  %53 = and i64 %52, 2
  %54 = icmp eq i64 %53, 0
  br i1 %54, label %59, label %55

55:                                               ; preds = %51
  %56 = trunc nuw nsw i64 %37 to i32
  %57 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %32, ptr noundef nonnull @.str.9, i32 noundef %56, i32 noundef 1) #9
  %58 = load i64, ptr %38, align 8, !tbaa !9
  br label %59

59:                                               ; preds = %55, %51
  %60 = phi i64 [ %58, %55 ], [ %52, %51 ]
  %61 = and i64 %60, 4
  %62 = icmp eq i64 %61, 0
  br i1 %62, label %67, label %63

63:                                               ; preds = %59
  %64 = trunc nuw nsw i64 %37 to i32
  %65 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %32, ptr noundef nonnull @.str.9, i32 noundef %64, i32 noundef 2) #9
  %66 = load i64, ptr %38, align 8, !tbaa !9
  br label %67

67:                                               ; preds = %63, %59
  %68 = phi i64 [ %66, %63 ], [ %60, %59 ]
  %69 = and i64 %68, 8
  %70 = icmp eq i64 %69, 0
  br i1 %70, label %75, label %71

71:                                               ; preds = %67
  %72 = trunc nuw nsw i64 %37 to i32
  %73 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %32, ptr noundef nonnull @.str.9, i32 noundef %72, i32 noundef 3) #9
  %74 = load i64, ptr %38, align 8, !tbaa !9
  br label %75

75:                                               ; preds = %71, %67
  %76 = phi i64 [ %74, %71 ], [ %68, %67 ]
  %77 = and i64 %76, 16
  %78 = icmp eq i64 %77, 0
  br i1 %78, label %83, label %79

79:                                               ; preds = %75
  %80 = trunc nuw nsw i64 %37 to i32
  %81 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %32, ptr noundef nonnull @.str.9, i32 noundef %80, i32 noundef 4) #9
  %82 = load i64, ptr %38, align 8, !tbaa !9
  br label %83

83:                                               ; preds = %79, %75
  %84 = phi i64 [ %82, %79 ], [ %76, %75 ]
  %85 = and i64 %84, 32
  %86 = icmp eq i64 %85, 0
  br i1 %86, label %91, label %87

87:                                               ; preds = %83
  %88 = trunc nuw nsw i64 %37 to i32
  %89 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %32, ptr noundef nonnull @.str.9, i32 noundef %88, i32 noundef 5) #9
  %90 = load i64, ptr %38, align 8, !tbaa !9
  br label %91

91:                                               ; preds = %87, %83
  %92 = phi i64 [ %90, %87 ], [ %84, %83 ]
  %93 = and i64 %92, 64
  %94 = icmp eq i64 %93, 0
  br i1 %94, label %99, label %95

95:                                               ; preds = %91
  %96 = trunc nuw nsw i64 %37 to i32
  %97 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %32, ptr noundef nonnull @.str.9, i32 noundef %96, i32 noundef 6) #9
  %98 = load i64, ptr %38, align 8, !tbaa !9
  br label %99

99:                                               ; preds = %95, %91
  %100 = phi i64 [ %98, %95 ], [ %92, %91 ]
  %101 = and i64 %100, 128
  %102 = icmp eq i64 %101, 0
  br i1 %102, label %107, label %103

103:                                              ; preds = %99
  %104 = trunc nuw nsw i64 %37 to i32
  %105 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %32, ptr noundef nonnull @.str.9, i32 noundef %104, i32 noundef 7) #9
  %106 = load i64, ptr %38, align 8, !tbaa !9
  br label %107

107:                                              ; preds = %103, %99
  %108 = phi i64 [ %106, %103 ], [ %100, %99 ]
  %109 = and i64 %108, 256
  %110 = icmp eq i64 %109, 0
  br i1 %110, label %115, label %111

111:                                              ; preds = %107
  %112 = trunc nuw nsw i64 %37 to i32
  %113 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %32, ptr noundef nonnull @.str.9, i32 noundef %112, i32 noundef 8) #9
  %114 = load i64, ptr %38, align 8, !tbaa !9
  br label %115

115:                                              ; preds = %111, %107
  %116 = phi i64 [ %114, %111 ], [ %108, %107 ]
  %117 = and i64 %116, 512
  %118 = icmp eq i64 %117, 0
  br i1 %118, label %123, label %119

119:                                              ; preds = %115
  %120 = trunc nuw nsw i64 %37 to i32
  %121 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %32, ptr noundef nonnull @.str.9, i32 noundef %120, i32 noundef 9) #9
  %122 = load i64, ptr %38, align 8, !tbaa !9
  br label %123

123:                                              ; preds = %119, %115
  %124 = phi i64 [ %122, %119 ], [ %116, %115 ]
  %125 = and i64 %124, 1024
  %126 = icmp eq i64 %125, 0
  br i1 %126, label %131, label %127

127:                                              ; preds = %123
  %128 = trunc nuw nsw i64 %37 to i32
  %129 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %32, ptr noundef nonnull @.str.9, i32 noundef %128, i32 noundef 10) #9
  %130 = load i64, ptr %38, align 8, !tbaa !9
  br label %131

131:                                              ; preds = %127, %123
  %132 = phi i64 [ %130, %127 ], [ %124, %123 ]
  %133 = and i64 %132, 2048
  %134 = icmp eq i64 %133, 0
  br i1 %134, label %139, label %135

135:                                              ; preds = %131
  %136 = trunc nuw nsw i64 %37 to i32
  %137 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %32, ptr noundef nonnull @.str.9, i32 noundef %136, i32 noundef 11) #9
  %138 = load i64, ptr %38, align 8, !tbaa !9
  br label %139

139:                                              ; preds = %135, %131
  %140 = phi i64 [ %138, %135 ], [ %132, %131 ]
  %141 = and i64 %140, 4096
  %142 = icmp eq i64 %141, 0
  br i1 %142, label %147, label %143

143:                                              ; preds = %139
  %144 = trunc nuw nsw i64 %37 to i32
  %145 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %32, ptr noundef nonnull @.str.9, i32 noundef %144, i32 noundef 12) #9
  %146 = load i64, ptr %38, align 8, !tbaa !9
  br label %147

147:                                              ; preds = %143, %139
  %148 = phi i64 [ %146, %143 ], [ %140, %139 ]
  %149 = and i64 %148, 8192
  %150 = icmp eq i64 %149, 0
  br i1 %150, label %155, label %151

151:                                              ; preds = %147
  %152 = trunc nuw nsw i64 %37 to i32
  %153 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %32, ptr noundef nonnull @.str.9, i32 noundef %152, i32 noundef 13) #9
  %154 = load i64, ptr %38, align 8, !tbaa !9
  br label %155

155:                                              ; preds = %151, %147
  %156 = phi i64 [ %154, %151 ], [ %148, %147 ]
  %157 = and i64 %156, 16384
  %158 = icmp eq i64 %157, 0
  br i1 %158, label %163, label %159

159:                                              ; preds = %155
  %160 = trunc nuw nsw i64 %37 to i32
  %161 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %32, ptr noundef nonnull @.str.9, i32 noundef %160, i32 noundef 14) #9
  %162 = load i64, ptr %38, align 8, !tbaa !9
  br label %163

163:                                              ; preds = %159, %155
  %164 = phi i64 [ %162, %159 ], [ %156, %155 ]
  %165 = and i64 %164, 32768
  %166 = icmp eq i64 %165, 0
  br i1 %166, label %170, label %167

167:                                              ; preds = %163
  %168 = trunc nuw nsw i64 %37 to i32
  %169 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %32, ptr noundef nonnull @.str.9, i32 noundef %168, i32 noundef 15) #9
  br label %170

170:                                              ; preds = %167, %163
  %171 = add nuw nsw i64 %37, 1
  %172 = icmp eq i64 %171, 16
  br i1 %172, label %42, label %36, !llvm.loop !16

173:                                              ; preds = %42
  %174 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %32, ptr noundef nonnull @.str.12, i32 noundef 0) #9
  br label %175

175:                                              ; preds = %173, %42
  %176 = load i32, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 4), align 4, !tbaa !12
  %177 = icmp eq i32 %176, 0
  br i1 %177, label %180, label %178

178:                                              ; preds = %175
  %179 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %32, ptr noundef nonnull @.str.12, i32 noundef 1) #9
  br label %180

180:                                              ; preds = %178, %175
  %181 = load i32, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 8), align 8, !tbaa !12
  %182 = icmp eq i32 %181, 0
  br i1 %182, label %185, label %183

183:                                              ; preds = %180
  %184 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %32, ptr noundef nonnull @.str.12, i32 noundef 2) #9
  br label %185

185:                                              ; preds = %183, %180
  %186 = load i32, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 12), align 4, !tbaa !12
  %187 = icmp eq i32 %186, 0
  br i1 %187, label %190, label %188

188:                                              ; preds = %185
  %189 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %32, ptr noundef nonnull @.str.12, i32 noundef 3) #9
  br label %190

190:                                              ; preds = %188, %185
  %191 = load i32, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 16), align 16, !tbaa !12
  %192 = icmp eq i32 %191, 0
  br i1 %192, label %195, label %193

193:                                              ; preds = %190
  %194 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %32, ptr noundef nonnull @.str.12, i32 noundef 4) #9
  br label %195

195:                                              ; preds = %193, %190
  %196 = load i32, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 20), align 4, !tbaa !12
  %197 = icmp eq i32 %196, 0
  br i1 %197, label %200, label %198

198:                                              ; preds = %195
  %199 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %32, ptr noundef nonnull @.str.12, i32 noundef 5) #9
  br label %200

200:                                              ; preds = %198, %195
  %201 = load i32, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 24), align 8, !tbaa !12
  %202 = icmp eq i32 %201, 0
  br i1 %202, label %205, label %203

203:                                              ; preds = %200
  %204 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %32, ptr noundef nonnull @.str.12, i32 noundef 6) #9
  br label %205

205:                                              ; preds = %203, %200
  %206 = load i32, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 28), align 4, !tbaa !12
  %207 = icmp eq i32 %206, 0
  br i1 %207, label %210, label %208

208:                                              ; preds = %205
  %209 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %32, ptr noundef nonnull @.str.12, i32 noundef 7) #9
  br label %210

210:                                              ; preds = %208, %205
  %211 = load i32, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 32), align 16, !tbaa !12
  %212 = icmp eq i32 %211, 0
  br i1 %212, label %215, label %213

213:                                              ; preds = %210
  %214 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %32, ptr noundef nonnull @.str.12, i32 noundef 8) #9
  br label %215

215:                                              ; preds = %213, %210
  %216 = load i32, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 36), align 4, !tbaa !12
  %217 = icmp eq i32 %216, 0
  br i1 %217, label %220, label %218

218:                                              ; preds = %215
  %219 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %32, ptr noundef nonnull @.str.12, i32 noundef 9) #9
  br label %220

220:                                              ; preds = %218, %215
  %221 = load i32, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 40), align 8, !tbaa !12
  %222 = icmp eq i32 %221, 0
  br i1 %222, label %225, label %223

223:                                              ; preds = %220
  %224 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %32, ptr noundef nonnull @.str.12, i32 noundef 10) #9
  br label %225

225:                                              ; preds = %223, %220
  %226 = load i32, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 44), align 4, !tbaa !12
  %227 = icmp eq i32 %226, 0
  br i1 %227, label %230, label %228

228:                                              ; preds = %225
  %229 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %32, ptr noundef nonnull @.str.12, i32 noundef 11) #9
  br label %230

230:                                              ; preds = %228, %225
  %231 = load i32, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 48), align 16, !tbaa !12
  %232 = icmp eq i32 %231, 0
  br i1 %232, label %235, label %233

233:                                              ; preds = %230
  %234 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %32, ptr noundef nonnull @.str.12, i32 noundef 12) #9
  br label %235

235:                                              ; preds = %233, %230
  %236 = load i32, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 52), align 4, !tbaa !12
  %237 = icmp eq i32 %236, 0
  br i1 %237, label %240, label %238

238:                                              ; preds = %235
  %239 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %32, ptr noundef nonnull @.str.12, i32 noundef 13) #9
  br label %240

240:                                              ; preds = %238, %235
  %241 = load i32, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 56), align 8, !tbaa !12
  %242 = icmp eq i32 %241, 0
  br i1 %242, label %245, label %243

243:                                              ; preds = %240
  %244 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %32, ptr noundef nonnull @.str.12, i32 noundef 14) #9
  br label %245

245:                                              ; preds = %243, %240
  %246 = load i32, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 60), align 4, !tbaa !12
  %247 = icmp eq i32 %246, 0
  br i1 %247, label %250, label %248

248:                                              ; preds = %245
  %249 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %32, ptr noundef nonnull @.str.12, i32 noundef 15) #9
  br label %250

250:                                              ; preds = %248, %245
  %251 = tail call i64 @fwrite(ptr nonnull @.str.10, i64 3, i64 1, ptr %32)
  %252 = tail call fastcc i64 @reach_from(i32 noundef 0, i32 noundef 2)
  call void @llvm.lifetime.start.p0(ptr nonnull %3) #9
  call void @llvm.lifetime.start.p0(ptr nonnull %4) #9
  store i32 0, ptr %4, align 4, !tbaa !12
  %253 = and i64 %252, 8
  %254 = icmp eq i64 %253, 0
  br i1 %254, label %271, label %255

255:                                              ; preds = %250
  %256 = call fastcc i32 @make_cert(i32 noundef 0, i32 noundef 3, i32 noundef 2, ptr noundef %3, ptr noundef %4)
  %257 = icmp eq i32 %256, 0
  %258 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %32, ptr noundef nonnull @.str.13, i32 noundef 0, i32 noundef 0, i32 noundef 3, i32 noundef 2, i32 noundef 1) #9
  br i1 %257, label %273, label %259

259:                                              ; preds = %255
  %260 = load i32, ptr %4, align 4, !tbaa !12
  %261 = icmp sgt i32 %260, 0
  br i1 %261, label %262, label %273

262:                                              ; preds = %259
  %263 = zext nneg i32 %260 to i64
  br label %264

264:                                              ; preds = %264, %262
  %265 = phi i64 [ 0, %262 ], [ %269, %264 ]
  %266 = getelementptr inbounds nuw [4 x i8], ptr %3, i64 %265
  %267 = load i32, ptr %266, align 4, !tbaa !12
  %268 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %32, ptr noundef nonnull @.str.12, i32 noundef %267) #9
  %269 = add nuw nsw i64 %265, 1
  %270 = icmp eq i64 %269, %263
  br i1 %270, label %273, label %264, !llvm.loop !18

271:                                              ; preds = %250
  %272 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %32, ptr noundef nonnull @.str.13, i32 noundef 0, i32 noundef 0, i32 noundef 3, i32 noundef 2, i32 noundef 0) #9
  br label %273

273:                                              ; preds = %264, %271, %259, %255
  %274 = tail call i64 @fwrite(ptr nonnull @.str.14, i64 4, i64 1, ptr %32)
  call void @llvm.lifetime.end.p0(ptr nonnull %4) #9
  call void @llvm.lifetime.end.p0(ptr nonnull %3) #9
  %275 = tail call fastcc i64 @reach_from(i32 noundef 0, i32 noundef 20)
  call void @llvm.lifetime.start.p0(ptr nonnull %3) #9
  call void @llvm.lifetime.start.p0(ptr nonnull %4) #9
  store i32 0, ptr %4, align 4, !tbaa !12
  %276 = and i64 %275, 32768
  %277 = icmp eq i64 %276, 0
  br i1 %277, label %294, label %278

278:                                              ; preds = %273
  %279 = call fastcc i32 @make_cert(i32 noundef 0, i32 noundef 15, i32 noundef 20, ptr noundef %3, ptr noundef %4)
  %280 = icmp eq i32 %279, 0
  %281 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %32, ptr noundef nonnull @.str.13, i32 noundef 1, i32 noundef 0, i32 noundef 15, i32 noundef 20, i32 noundef 1) #9
  br i1 %280, label %296, label %282

282:                                              ; preds = %278
  %283 = load i32, ptr %4, align 4, !tbaa !12
  %284 = icmp sgt i32 %283, 0
  br i1 %284, label %285, label %296

285:                                              ; preds = %282
  %286 = zext nneg i32 %283 to i64
  br label %287

287:                                              ; preds = %287, %285
  %288 = phi i64 [ 0, %285 ], [ %292, %287 ]
  %289 = getelementptr inbounds nuw [4 x i8], ptr %3, i64 %288
  %290 = load i32, ptr %289, align 4, !tbaa !12
  %291 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %32, ptr noundef nonnull @.str.12, i32 noundef %290) #9
  %292 = add nuw nsw i64 %288, 1
  %293 = icmp eq i64 %292, %286
  br i1 %293, label %296, label %287, !llvm.loop !18

294:                                              ; preds = %273
  %295 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %32, ptr noundef nonnull @.str.13, i32 noundef 1, i32 noundef 0, i32 noundef 15, i32 noundef 20, i32 noundef 0) #9
  br label %296

296:                                              ; preds = %287, %294, %282, %278
  %297 = tail call i64 @fwrite(ptr nonnull @.str.14, i64 4, i64 1, ptr %32)
  call void @llvm.lifetime.end.p0(ptr nonnull %4) #9
  call void @llvm.lifetime.end.p0(ptr nonnull %3) #9
  %298 = tail call fastcc i64 @reach_from(i32 noundef 4, i32 noundef 20)
  call void @llvm.lifetime.start.p0(ptr nonnull %3) #9
  call void @llvm.lifetime.start.p0(ptr nonnull %4) #9
  store i32 0, ptr %4, align 4, !tbaa !12
  %299 = and i64 %298, 256
  %300 = icmp eq i64 %299, 0
  br i1 %300, label %317, label %301

301:                                              ; preds = %296
  %302 = call fastcc i32 @make_cert(i32 noundef 4, i32 noundef 8, i32 noundef 20, ptr noundef %3, ptr noundef %4)
  %303 = icmp eq i32 %302, 0
  %304 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %32, ptr noundef nonnull @.str.13, i32 noundef 2, i32 noundef 4, i32 noundef 8, i32 noundef 20, i32 noundef 1) #9
  br i1 %303, label %319, label %305

305:                                              ; preds = %301
  %306 = load i32, ptr %4, align 4, !tbaa !12
  %307 = icmp sgt i32 %306, 0
  br i1 %307, label %308, label %319

308:                                              ; preds = %305
  %309 = zext nneg i32 %306 to i64
  br label %310

310:                                              ; preds = %310, %308
  %311 = phi i64 [ 0, %308 ], [ %315, %310 ]
  %312 = getelementptr inbounds nuw [4 x i8], ptr %3, i64 %311
  %313 = load i32, ptr %312, align 4, !tbaa !12
  %314 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %32, ptr noundef nonnull @.str.12, i32 noundef %313) #9
  %315 = add nuw nsw i64 %311, 1
  %316 = icmp eq i64 %315, %309
  br i1 %316, label %319, label %310, !llvm.loop !18

317:                                              ; preds = %296
  %318 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %32, ptr noundef nonnull @.str.13, i32 noundef 2, i32 noundef 4, i32 noundef 8, i32 noundef 20, i32 noundef 0) #9
  br label %319

319:                                              ; preds = %310, %301, %305, %317
  %320 = tail call i64 @fwrite(ptr nonnull @.str.14, i64 4, i64 1, ptr %32)
  call void @llvm.lifetime.end.p0(ptr nonnull %4) #9
  call void @llvm.lifetime.end.p0(ptr nonnull %3) #9
  %321 = tail call i32 @fclose(ptr noundef %32)
  %322 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.15, ptr noundef %31, i32 noundef 16, i32 noundef 0, i32 noundef 2)
  br label %477

323:                                              ; preds = %24, %2
  %324 = tail call fastcc i64 @reach_from(i32 noundef 0, i32 noundef 2)
  call void @llvm.lifetime.start.p0(ptr nonnull %5) #9
  call void @llvm.lifetime.start.p0(ptr nonnull %6) #9
  store i32 0, ptr %6, align 4, !tbaa !12
  %325 = and i64 %324, 8
  %326 = icmp eq i64 %325, 0
  br i1 %326, label %369, label %327

327:                                              ; preds = %323
  %328 = call fastcc i32 @make_cert(i32 noundef 0, i32 noundef 3, i32 noundef 2, ptr noundef %5, ptr noundef %6)
  %329 = icmp eq i32 %328, 0
  br i1 %329, label %369, label %330

330:                                              ; preds = %327
  %331 = load i32, ptr %6, align 4, !tbaa !12
  %332 = icmp sgt i32 %331, 0
  %333 = load i32, ptr %5, align 16
  %334 = icmp eq i32 %333, 0
  %335 = select i1 %332, i1 %334, i1 false
  br i1 %335, label %336, label %369

336:                                              ; preds = %330
  %337 = add nsw i32 %331, -1
  %338 = zext nneg i32 %337 to i64
  %339 = getelementptr inbounds nuw [4 x i8], ptr %5, i64 %338
  %340 = load i32, ptr %339, align 4, !tbaa !12
  %341 = icmp ne i32 %340, 3
  %342 = icmp samesign ugt i32 %331, 3
  %343 = or i1 %342, %341
  br i1 %343, label %369, label %344

344:                                              ; preds = %336
  %345 = icmp eq i32 %337, 0
  br i1 %345, label %369, label %349

346:                                              ; preds = %361
  %347 = add nuw nsw i64 %350, 1
  %348 = icmp eq i64 %350, %338
  br i1 %348, label %369, label %349, !llvm.loop !19

349:                                              ; preds = %344, %346
  %350 = phi i64 [ %347, %346 ], [ 1, %344 ]
  %351 = phi i32 [ %353, %346 ], [ 0, %344 ]
  %352 = getelementptr inbounds nuw [4 x i8], ptr %5, i64 %350
  %353 = load i32, ptr %352, align 4, !tbaa !12
  %354 = sext i32 %351 to i64
  %355 = getelementptr inbounds [8 x i8], ptr @g, i64 %354
  %356 = load i64, ptr %355, align 8, !tbaa !9
  %357 = zext nneg i32 %353 to i64
  %358 = shl nuw i64 1, %357
  %359 = and i64 %358, %356
  %360 = icmp eq i64 %359, 0
  br i1 %360, label %369, label %361

361:                                              ; preds = %349
  %362 = sext i32 %353 to i64
  %363 = getelementptr inbounds [4 x i8], ptr @blocked, i64 %362
  %364 = load i32, ptr %363, align 4, !tbaa !12
  %365 = icmp eq i32 %364, 0
  %366 = icmp eq i32 %353, 3
  %367 = or i1 %366, %365
  br i1 %367, label %346, label %368, !llvm.loop !19

368:                                              ; preds = %361
  br label %369, !llvm.loop !19

369:                                              ; preds = %346, %349, %344, %368, %336, %330, %323, %327
  %370 = phi i32 [ 1, %327 ], [ 0, %323 ], [ 1, %330 ], [ 1, %336 ], [ 1, %368 ], [ 1, %344 ], [ 1, %349 ], [ 1, %346 ]
  %371 = phi i32 [ 0, %327 ], [ 1, %323 ], [ 0, %330 ], [ 0, %336 ], [ 0, %368 ], [ 1, %344 ], [ 1, %346 ], [ 0, %349 ]
  call void @llvm.lifetime.end.p0(ptr nonnull %6) #9
  call void @llvm.lifetime.end.p0(ptr nonnull %5) #9
  %372 = tail call fastcc i64 @reach_from(i32 noundef 0, i32 noundef 20)
  call void @llvm.lifetime.start.p0(ptr nonnull %5) #9
  call void @llvm.lifetime.start.p0(ptr nonnull %6) #9
  store i32 0, ptr %6, align 4, !tbaa !12
  %373 = and i64 %372, 32768
  %374 = icmp eq i64 %373, 0
  br i1 %374, label %418, label %375

375:                                              ; preds = %369
  %376 = call fastcc i32 @make_cert(i32 noundef 0, i32 noundef 15, i32 noundef 20, ptr noundef %5, ptr noundef %6)
  %377 = add nuw nsw i32 %370, 1
  %378 = icmp eq i32 %376, 0
  br i1 %378, label %418, label %379

379:                                              ; preds = %375
  %380 = load i32, ptr %6, align 4, !tbaa !12
  %381 = icmp sgt i32 %380, 0
  %382 = load i32, ptr %5, align 16
  %383 = icmp eq i32 %382, 0
  %384 = select i1 %381, i1 %383, i1 false
  br i1 %384, label %385, label %418

385:                                              ; preds = %379
  %386 = add nsw i32 %380, -1
  %387 = zext nneg i32 %386 to i64
  %388 = getelementptr inbounds nuw [4 x i8], ptr %5, i64 %387
  %389 = load i32, ptr %388, align 4, !tbaa !12
  %390 = icmp ne i32 %389, 15
  %391 = icmp samesign ugt i32 %380, 21
  %392 = or i1 %391, %390
  br i1 %392, label %418, label %393

393:                                              ; preds = %385
  %394 = icmp eq i32 %386, 0
  br i1 %394, label %418, label %398

395:                                              ; preds = %410
  %396 = add nuw nsw i64 %399, 1
  %397 = icmp eq i64 %399, %387
  br i1 %397, label %418, label %398, !llvm.loop !19

398:                                              ; preds = %393, %395
  %399 = phi i64 [ %396, %395 ], [ 1, %393 ]
  %400 = phi i32 [ %402, %395 ], [ 0, %393 ]
  %401 = getelementptr inbounds nuw [4 x i8], ptr %5, i64 %399
  %402 = load i32, ptr %401, align 4, !tbaa !12
  %403 = sext i32 %400 to i64
  %404 = getelementptr inbounds [8 x i8], ptr @g, i64 %403
  %405 = load i64, ptr %404, align 8, !tbaa !9
  %406 = zext nneg i32 %402 to i64
  %407 = shl nuw i64 1, %406
  %408 = and i64 %407, %405
  %409 = icmp eq i64 %408, 0
  br i1 %409, label %418, label %410

410:                                              ; preds = %398
  %411 = sext i32 %402 to i64
  %412 = getelementptr inbounds [4 x i8], ptr @blocked, i64 %411
  %413 = load i32, ptr %412, align 4, !tbaa !12
  %414 = icmp eq i32 %413, 0
  %415 = icmp eq i32 %402, 15
  %416 = or i1 %415, %414
  br i1 %416, label %395, label %417, !llvm.loop !19

417:                                              ; preds = %410
  br label %418, !llvm.loop !19

418:                                              ; preds = %398, %395, %393, %417, %385, %379, %375, %369
  %419 = phi i32 [ %377, %375 ], [ %370, %369 ], [ %377, %379 ], [ %377, %385 ], [ %377, %417 ], [ %377, %393 ], [ %377, %395 ], [ %377, %398 ]
  %420 = phi i32 [ 0, %375 ], [ 1, %369 ], [ 0, %379 ], [ 0, %385 ], [ 0, %417 ], [ 1, %393 ], [ 0, %398 ], [ 1, %395 ]
  %421 = add nuw nsw i32 %420, %371
  call void @llvm.lifetime.end.p0(ptr nonnull %6) #9
  call void @llvm.lifetime.end.p0(ptr nonnull %5) #9
  %422 = tail call fastcc i64 @reach_from(i32 noundef 4, i32 noundef 20)
  call void @llvm.lifetime.start.p0(ptr nonnull %5) #9
  call void @llvm.lifetime.start.p0(ptr nonnull %6) #9
  store i32 0, ptr %6, align 4, !tbaa !12
  %423 = and i64 %422, 256
  %424 = icmp eq i64 %423, 0
  br i1 %424, label %468, label %425

425:                                              ; preds = %418
  %426 = call fastcc i32 @make_cert(i32 noundef 4, i32 noundef 8, i32 noundef 20, ptr noundef %5, ptr noundef %6)
  %427 = add nuw nsw i32 %419, 1
  %428 = icmp eq i32 %426, 0
  br i1 %428, label %468, label %429

429:                                              ; preds = %425
  %430 = load i32, ptr %6, align 4, !tbaa !12
  %431 = icmp sgt i32 %430, 0
  %432 = load i32, ptr %5, align 16
  %433 = icmp eq i32 %432, 4
  %434 = select i1 %431, i1 %433, i1 false
  br i1 %434, label %435, label %468

435:                                              ; preds = %429
  %436 = add nsw i32 %430, -1
  %437 = zext nneg i32 %436 to i64
  %438 = getelementptr inbounds nuw [4 x i8], ptr %5, i64 %437
  %439 = load i32, ptr %438, align 4, !tbaa !12
  %440 = icmp ne i32 %439, 8
  %441 = icmp samesign ugt i32 %430, 21
  %442 = or i1 %441, %440
  br i1 %442, label %468, label %443

443:                                              ; preds = %435
  %444 = icmp eq i32 %436, 0
  br i1 %444, label %468, label %448

445:                                              ; preds = %460
  %446 = add nuw nsw i64 %449, 1
  %447 = icmp eq i64 %449, %437
  br i1 %447, label %468, label %448, !llvm.loop !19

448:                                              ; preds = %443, %445
  %449 = phi i64 [ %446, %445 ], [ 1, %443 ]
  %450 = phi i32 [ %452, %445 ], [ 4, %443 ]
  %451 = getelementptr inbounds nuw [4 x i8], ptr %5, i64 %449
  %452 = load i32, ptr %451, align 4, !tbaa !12
  %453 = sext i32 %450 to i64
  %454 = getelementptr inbounds [8 x i8], ptr @g, i64 %453
  %455 = load i64, ptr %454, align 8, !tbaa !9
  %456 = zext nneg i32 %452 to i64
  %457 = shl nuw i64 1, %456
  %458 = and i64 %457, %455
  %459 = icmp eq i64 %458, 0
  br i1 %459, label %468, label %460

460:                                              ; preds = %448
  %461 = sext i32 %452 to i64
  %462 = getelementptr inbounds [4 x i8], ptr @blocked, i64 %461
  %463 = load i32, ptr %462, align 4, !tbaa !12
  %464 = icmp eq i32 %463, 0
  %465 = icmp eq i32 %452, 8
  %466 = or i1 %465, %464
  br i1 %466, label %445, label %467, !llvm.loop !19

467:                                              ; preds = %460
  br label %468, !llvm.loop !19

468:                                              ; preds = %448, %445, %443, %467, %435, %429, %425, %418
  %469 = phi i32 [ %427, %425 ], [ %419, %418 ], [ %427, %429 ], [ %427, %435 ], [ %427, %467 ], [ %427, %443 ], [ %427, %445 ], [ %427, %448 ]
  %470 = phi i32 [ 0, %425 ], [ 1, %418 ], [ 0, %429 ], [ 0, %435 ], [ 0, %467 ], [ 1, %443 ], [ 0, %448 ], [ 1, %445 ]
  %471 = add nuw nsw i32 %470, %421
  call void @llvm.lifetime.end.p0(ptr nonnull %6) #9
  call void @llvm.lifetime.end.p0(ptr nonnull %5) #9
  %472 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.1, i32 noundef %471, i32 noundef %469)
  %473 = icmp ne i32 %471, 3
  %474 = select i1 %473, ptr @.str.4, ptr @.str.3
  %475 = tail call i32 @puts(ptr nonnull dereferenceable(1) %474)
  %476 = zext i1 %473 to i32
  br label %477

477:                                              ; preds = %468, %319
  %478 = phi i32 [ 0, %319 ], [ %476, %468 ]
  ret i32 %478
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read)
declare i32 @strcmp(ptr noundef captures(none), ptr noundef captures(none)) local_unnamed_addr #1

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #2

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #2

; Function Attrs: nofree norecurse nosync nounwind sspstrong memory(read, argmem: none, inaccessiblemem: none, target_mem: none) uwtable
define internal fastcc range(i64 1, 0) i64 @reach_from(i32 noundef %0, i32 noundef %1) unnamed_addr #3 {
  %3 = zext nneg i32 %0 to i64
  %4 = shl nuw i64 1, %3
  %5 = icmp sgt i32 %1, 0
  br i1 %5, label %6, label %90

6:                                                ; preds = %2
  %7 = load <8 x i32>, ptr @blocked, align 32
  %8 = icmp ne <8 x i32> %7, zeroinitializer
  %9 = load <8 x i64>, ptr @g, align 64
  %10 = load <6 x i32>, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 32), align 32
  %11 = icmp ne <6 x i32> %10, zeroinitializer
  %12 = load <6 x i64>, ptr getelementptr inbounds nuw (i8, ptr @g, i64 64), align 64
  %13 = load i32, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 56), align 8
  %14 = icmp ne i32 %13, 0
  %15 = load i64, ptr getelementptr inbounds nuw (i8, ptr @g, i64 112), align 16
  %16 = load i32, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 60), align 4
  %17 = icmp ne i32 %16, 0
  %18 = load i64, ptr getelementptr inbounds nuw (i8, ptr @g, i64 120), align 8
  br label %19

19:                                               ; preds = %6, %19
  %20 = phi i32 [ %86, %19 ], [ 0, %6 ]
  %21 = phi i64 [ %84, %19 ], [ %4, %6 ]
  %22 = phi i64 [ %85, %19 ], [ %4, %6 ]
  %23 = and i64 %21, 1
  %24 = and i64 %21, 2
  %25 = and i64 %21, 4
  %26 = and i64 %21, 8
  %27 = and i64 %21, 16
  %28 = and i64 %21, 32
  %29 = and i64 %21, 64
  %30 = and i64 %21, 128
  %31 = icmp eq i64 %30, 0
  %32 = icmp eq i64 %29, 0
  %33 = icmp eq i64 %28, 0
  %34 = icmp eq i64 %27, 0
  %35 = icmp eq i64 %26, 0
  %36 = icmp eq i64 %25, 0
  %37 = icmp eq i64 %24, 0
  %38 = icmp eq i64 %23, 0
  %39 = insertelement <8 x i1> poison, i1 %38, i64 0
  %40 = insertelement <8 x i1> %39, i1 %37, i64 1
  %41 = insertelement <8 x i1> %40, i1 %36, i64 2
  %42 = insertelement <8 x i1> %41, i1 %35, i64 3
  %43 = insertelement <8 x i1> %42, i1 %34, i64 4
  %44 = insertelement <8 x i1> %43, i1 %33, i64 5
  %45 = insertelement <8 x i1> %44, i1 %32, i64 6
  %46 = insertelement <8 x i1> %45, i1 %31, i64 7
  %47 = select <8 x i1> %46, <8 x i1> splat (i1 true), <8 x i1> %8
  %48 = select <8 x i1> %47, <8 x i64> zeroinitializer, <8 x i64> %9
  %49 = and i64 %21, 256
  %50 = and i64 %21, 512
  %51 = and i64 %21, 1024
  %52 = and i64 %21, 2048
  %53 = and i64 %21, 4096
  %54 = and i64 %21, 8192
  %55 = icmp eq i64 %54, 0
  %56 = icmp eq i64 %53, 0
  %57 = icmp eq i64 %52, 0
  %58 = icmp eq i64 %51, 0
  %59 = icmp eq i64 %50, 0
  %60 = icmp eq i64 %49, 0
  %61 = insertelement <6 x i1> poison, i1 %60, i64 0
  %62 = insertelement <6 x i1> %61, i1 %59, i64 1
  %63 = insertelement <6 x i1> %62, i1 %58, i64 2
  %64 = insertelement <6 x i1> %63, i1 %57, i64 3
  %65 = insertelement <6 x i1> %64, i1 %56, i64 4
  %66 = insertelement <6 x i1> %65, i1 %55, i64 5
  %67 = select <6 x i1> %66, <6 x i1> splat (i1 true), <6 x i1> %11
  %68 = select <6 x i1> %67, <6 x i64> zeroinitializer, <6 x i64> %12
  %69 = and i64 %21, 16384
  %70 = icmp eq i64 %69, 0
  %71 = select i1 %70, i1 true, i1 %14
  %72 = select i1 %71, i64 0, i64 %15
  %73 = shufflevector <6 x i64> %68, <6 x i64> poison, <8 x i32> <i32 0, i32 1, i32 2, i32 3, i32 4, i32 5, i32 poison, i32 poison>
  %74 = or <8 x i64> %48, %73
  %75 = shufflevector <8 x i64> %74, <8 x i64> %48, <8 x i32> <i32 0, i32 1, i32 2, i32 3, i32 4, i32 5, i32 14, i32 15>
  %76 = tail call i64 @llvm.vector.reduce.or.v8i64(<8 x i64> %75)
  %77 = or i64 %76, %72
  %78 = and i64 %21, 32768
  %79 = icmp eq i64 %78, 0
  %80 = select i1 %79, i1 true, i1 %17
  %81 = select i1 %80, i64 0, i64 %18
  %82 = or i64 %77, %81
  %83 = xor i64 %22, -1
  %84 = and i64 %82, %83
  %85 = or i64 %82, %22
  %86 = add nuw nsw i32 %20, 1
  %87 = icmp slt i32 %86, %1
  %88 = icmp ne i64 %84, 0
  %89 = select i1 %87, i1 %88, i1 false
  br i1 %89, label %19, label %90, !llvm.loop !20

90:                                               ; preds = %19, %2
  %91 = phi i64 [ %4, %2 ], [ %85, %19 ]
  ret i64 %91
}

; Function Attrs: nofree norecurse nosync nounwind sspstrong memory(read, argmem: write, inaccessiblemem: none, target_mem: none) uwtable
define internal fastcc range(i32 0, 2) i32 @make_cert(i32 noundef %0, i32 noundef %1, i32 noundef %2, ptr nofree noundef nonnull writeonly captures(none) %3, ptr nofree noundef nonnull writeonly captures(none) %4) unnamed_addr #4 {
  %6 = alloca [16 x i32], align 16
  %7 = alloca [16 x i32], align 16
  %8 = alloca [16 x i32], align 16
  %9 = alloca [16 x i32], align 16
  call void @llvm.lifetime.start.p0(ptr nonnull %6) #9
  %10 = getelementptr inbounds nuw i8, ptr %6, i64 4
  %11 = getelementptr inbounds nuw i8, ptr %6, i64 8
  %12 = getelementptr inbounds nuw i8, ptr %6, i64 12
  store <4 x i32> splat (i32 -2), ptr %6, align 16, !tbaa !12
  %13 = getelementptr inbounds nuw i8, ptr %6, i64 16
  %14 = getelementptr inbounds nuw i8, ptr %6, i64 20
  %15 = getelementptr inbounds nuw i8, ptr %6, i64 24
  %16 = getelementptr inbounds nuw i8, ptr %6, i64 28
  store <4 x i32> splat (i32 -2), ptr %13, align 16, !tbaa !12
  %17 = getelementptr inbounds nuw i8, ptr %6, i64 32
  %18 = getelementptr inbounds nuw i8, ptr %6, i64 36
  %19 = getelementptr inbounds nuw i8, ptr %6, i64 40
  %20 = getelementptr inbounds nuw i8, ptr %6, i64 44
  store <4 x i32> splat (i32 -2), ptr %17, align 16, !tbaa !12
  %21 = getelementptr inbounds nuw i8, ptr %6, i64 48
  %22 = getelementptr inbounds nuw i8, ptr %6, i64 52
  %23 = getelementptr inbounds nuw i8, ptr %6, i64 56
  %24 = getelementptr inbounds nuw i8, ptr %6, i64 60
  store <4 x i32> splat (i32 -2), ptr %21, align 16, !tbaa !12
  %25 = sext i32 %0 to i64
  %26 = getelementptr inbounds [4 x i8], ptr %6, i64 %25
  store i32 -1, ptr %26, align 4, !tbaa !12
  call void @llvm.lifetime.start.p0(ptr nonnull %7) #9
  store i32 %0, ptr %7, align 16, !tbaa !12
  %27 = icmp sgt i32 %2, 0
  br i1 %27, label %28, label %46

28:                                               ; preds = %5
  %29 = load i32, ptr %6, align 16
  %30 = load i32, ptr %10, align 4
  %31 = load i32, ptr %11, align 8
  %32 = load i32, ptr %12, align 4
  %33 = load i32, ptr %13, align 16
  %34 = load i32, ptr %14, align 4
  %35 = load i32, ptr %15, align 8
  %36 = load i32, ptr %16, align 4
  %37 = load i32, ptr %17, align 16
  %38 = load i32, ptr %18, align 4
  %39 = load i32, ptr %19, align 8
  %40 = load i32, ptr %20, align 4
  %41 = load i32, ptr %21, align 16
  %42 = load i32, ptr %22, align 4
  %43 = load i32, ptr %23, align 8
  %44 = load i32, ptr %24, align 4
  br label %51

45:                                               ; preds = %299
  store i32 %295, ptr %6, align 16
  store i32 %294, ptr %10, align 4
  store i32 %293, ptr %11, align 8
  store i32 %292, ptr %12, align 4
  store i32 %291, ptr %13, align 16
  store i32 %290, ptr %14, align 4
  store i32 %289, ptr %15, align 8
  store i32 %288, ptr %16, align 4
  store i32 %287, ptr %17, align 16
  store i32 %286, ptr %18, align 4
  store i32 %285, ptr %19, align 8
  store i32 %284, ptr %20, align 4
  store i32 %283, ptr %21, align 16
  store i32 %282, ptr %22, align 4
  store i32 %281, ptr %23, align 8
  store i32 %280, ptr %24, align 4
  br label %46

46:                                               ; preds = %45, %71, %5
  %47 = sext i32 %1 to i64
  %48 = getelementptr inbounds [4 x i8], ptr %6, i64 %47
  %49 = load i32, ptr %48, align 4, !tbaa !12
  %50 = icmp eq i32 %49, -2
  br i1 %50, label %351, label %304

51:                                               ; preds = %28, %299
  %52 = phi i32 [ %280, %299 ], [ %44, %28 ]
  %53 = phi i32 [ %281, %299 ], [ %43, %28 ]
  %54 = phi i32 [ %282, %299 ], [ %42, %28 ]
  %55 = phi i32 [ %283, %299 ], [ %41, %28 ]
  %56 = phi i32 [ %284, %299 ], [ %40, %28 ]
  %57 = phi i32 [ %285, %299 ], [ %39, %28 ]
  %58 = phi i32 [ %286, %299 ], [ %38, %28 ]
  %59 = phi i32 [ %287, %299 ], [ %37, %28 ]
  %60 = phi i32 [ %288, %299 ], [ %36, %28 ]
  %61 = phi i32 [ %289, %299 ], [ %35, %28 ]
  %62 = phi i32 [ %290, %299 ], [ %34, %28 ]
  %63 = phi i32 [ %291, %299 ], [ %33, %28 ]
  %64 = phi i32 [ %292, %299 ], [ %32, %28 ]
  %65 = phi i32 [ %293, %299 ], [ %31, %28 ]
  %66 = phi i32 [ %294, %299 ], [ %30, %28 ]
  %67 = phi i32 [ %295, %299 ], [ %29, %28 ]
  %68 = phi i32 [ %300, %299 ], [ 0, %28 ]
  %69 = phi i32 [ %296, %299 ], [ 1, %28 ]
  call void @llvm.lifetime.start.p0(ptr nonnull %8) #9
  %70 = icmp sgt i32 %69, 0
  br i1 %70, label %72, label %71

71:                                               ; preds = %51
  store i32 %67, ptr %6, align 16
  store i32 %66, ptr %10, align 4
  store i32 %65, ptr %11, align 8
  store i32 %64, ptr %12, align 4
  store i32 %63, ptr %13, align 16
  store i32 %62, ptr %14, align 4
  store i32 %61, ptr %15, align 8
  store i32 %60, ptr %16, align 4
  store i32 %59, ptr %17, align 16
  store i32 %58, ptr %18, align 4
  store i32 %57, ptr %19, align 8
  store i32 %56, ptr %20, align 4
  store i32 %55, ptr %21, align 16
  store i32 %54, ptr %22, align 4
  store i32 %53, ptr %23, align 8
  store i32 %52, ptr %24, align 4
  call void @llvm.lifetime.end.p0(ptr nonnull %8) #9
  br label %46

72:                                               ; preds = %51
  %73 = zext nneg i32 %69 to i64
  br label %79

74:                                               ; preds = %279
  %75 = icmp sgt i32 %296, 0
  br i1 %75, label %76, label %299

76:                                               ; preds = %74
  %77 = zext nneg i32 %296 to i64
  %78 = shl nuw nsw i64 %77, 2
  call void @llvm.memcpy.p0.p0.i64(ptr nonnull align 16 %7, ptr nonnull align 16 %8, i64 %78, i1 false), !tbaa !12
  br label %299

79:                                               ; preds = %72, %279
  %80 = phi i32 [ %52, %72 ], [ %280, %279 ]
  %81 = phi i32 [ %53, %72 ], [ %281, %279 ]
  %82 = phi i32 [ %54, %72 ], [ %282, %279 ]
  %83 = phi i32 [ %55, %72 ], [ %283, %279 ]
  %84 = phi i32 [ %56, %72 ], [ %284, %279 ]
  %85 = phi i32 [ %57, %72 ], [ %285, %279 ]
  %86 = phi i32 [ %58, %72 ], [ %286, %279 ]
  %87 = phi i32 [ %59, %72 ], [ %287, %279 ]
  %88 = phi i32 [ %60, %72 ], [ %288, %279 ]
  %89 = phi i32 [ %61, %72 ], [ %289, %279 ]
  %90 = phi i32 [ %62, %72 ], [ %290, %279 ]
  %91 = phi i32 [ %63, %72 ], [ %291, %279 ]
  %92 = phi i32 [ %64, %72 ], [ %292, %279 ]
  %93 = phi i32 [ %65, %72 ], [ %293, %279 ]
  %94 = phi i32 [ %66, %72 ], [ %294, %279 ]
  %95 = phi i32 [ %67, %72 ], [ %295, %279 ]
  %96 = phi i64 [ 0, %72 ], [ %297, %279 ]
  %97 = phi i32 [ 0, %72 ], [ %296, %279 ]
  %98 = getelementptr inbounds nuw [4 x i8], ptr %7, i64 %96
  %99 = load i32, ptr %98, align 4, !tbaa !12
  %100 = sext i32 %99 to i64
  %101 = getelementptr inbounds [4 x i8], ptr @blocked, i64 %100
  %102 = load i32, ptr %101, align 4, !tbaa !12
  %103 = icmp eq i32 %102, 0
  br i1 %103, label %104, label %279

104:                                              ; preds = %79
  %105 = getelementptr inbounds [8 x i8], ptr @g, i64 %100
  %106 = load i64, ptr %105, align 8, !tbaa !9
  %107 = trunc i64 %106 to i1
  %108 = icmp eq i32 %95, -2
  %109 = select i1 %107, i1 %108, i1 false
  br i1 %109, label %110, label %114

110:                                              ; preds = %104
  %111 = add nsw i32 %97, 1
  %112 = sext i32 %97 to i64
  %113 = getelementptr inbounds [4 x i8], ptr %8, i64 %112
  store i32 0, ptr %113, align 4, !tbaa !12
  br label %114

114:                                              ; preds = %104, %110
  %115 = phi i32 [ %99, %110 ], [ %95, %104 ]
  %116 = phi i32 [ %111, %110 ], [ %97, %104 ]
  %117 = and i64 %106, 2
  %118 = icmp ne i64 %117, 0
  %119 = icmp eq i32 %94, -2
  %120 = select i1 %118, i1 %119, i1 false
  br i1 %120, label %121, label %125

121:                                              ; preds = %114
  %122 = add nsw i32 %116, 1
  %123 = sext i32 %116 to i64
  %124 = getelementptr inbounds [4 x i8], ptr %8, i64 %123
  store i32 1, ptr %124, align 4, !tbaa !12
  br label %125

125:                                              ; preds = %121, %114
  %126 = phi i32 [ %99, %121 ], [ %94, %114 ]
  %127 = phi i32 [ %122, %121 ], [ %116, %114 ]
  %128 = and i64 %106, 4
  %129 = icmp ne i64 %128, 0
  %130 = icmp eq i32 %93, -2
  %131 = select i1 %129, i1 %130, i1 false
  br i1 %131, label %132, label %136

132:                                              ; preds = %125
  %133 = add nsw i32 %127, 1
  %134 = sext i32 %127 to i64
  %135 = getelementptr inbounds [4 x i8], ptr %8, i64 %134
  store i32 2, ptr %135, align 4, !tbaa !12
  br label %136

136:                                              ; preds = %132, %125
  %137 = phi i32 [ %99, %132 ], [ %93, %125 ]
  %138 = phi i32 [ %133, %132 ], [ %127, %125 ]
  %139 = and i64 %106, 8
  %140 = icmp ne i64 %139, 0
  %141 = icmp eq i32 %92, -2
  %142 = select i1 %140, i1 %141, i1 false
  br i1 %142, label %143, label %147

143:                                              ; preds = %136
  %144 = add nsw i32 %138, 1
  %145 = sext i32 %138 to i64
  %146 = getelementptr inbounds [4 x i8], ptr %8, i64 %145
  store i32 3, ptr %146, align 4, !tbaa !12
  br label %147

147:                                              ; preds = %143, %136
  %148 = phi i32 [ %99, %143 ], [ %92, %136 ]
  %149 = phi i32 [ %144, %143 ], [ %138, %136 ]
  %150 = and i64 %106, 16
  %151 = icmp ne i64 %150, 0
  %152 = icmp eq i32 %91, -2
  %153 = select i1 %151, i1 %152, i1 false
  br i1 %153, label %154, label %158

154:                                              ; preds = %147
  %155 = add nsw i32 %149, 1
  %156 = sext i32 %149 to i64
  %157 = getelementptr inbounds [4 x i8], ptr %8, i64 %156
  store i32 4, ptr %157, align 4, !tbaa !12
  br label %158

158:                                              ; preds = %154, %147
  %159 = phi i32 [ %99, %154 ], [ %91, %147 ]
  %160 = phi i32 [ %155, %154 ], [ %149, %147 ]
  %161 = and i64 %106, 32
  %162 = icmp ne i64 %161, 0
  %163 = icmp eq i32 %90, -2
  %164 = select i1 %162, i1 %163, i1 false
  br i1 %164, label %165, label %169

165:                                              ; preds = %158
  %166 = add nsw i32 %160, 1
  %167 = sext i32 %160 to i64
  %168 = getelementptr inbounds [4 x i8], ptr %8, i64 %167
  store i32 5, ptr %168, align 4, !tbaa !12
  br label %169

169:                                              ; preds = %165, %158
  %170 = phi i32 [ %99, %165 ], [ %90, %158 ]
  %171 = phi i32 [ %166, %165 ], [ %160, %158 ]
  %172 = and i64 %106, 64
  %173 = icmp ne i64 %172, 0
  %174 = icmp eq i32 %89, -2
  %175 = select i1 %173, i1 %174, i1 false
  br i1 %175, label %176, label %180

176:                                              ; preds = %169
  %177 = add nsw i32 %171, 1
  %178 = sext i32 %171 to i64
  %179 = getelementptr inbounds [4 x i8], ptr %8, i64 %178
  store i32 6, ptr %179, align 4, !tbaa !12
  br label %180

180:                                              ; preds = %176, %169
  %181 = phi i32 [ %99, %176 ], [ %89, %169 ]
  %182 = phi i32 [ %177, %176 ], [ %171, %169 ]
  %183 = and i64 %106, 128
  %184 = icmp ne i64 %183, 0
  %185 = icmp eq i32 %88, -2
  %186 = select i1 %184, i1 %185, i1 false
  br i1 %186, label %187, label %191

187:                                              ; preds = %180
  %188 = add nsw i32 %182, 1
  %189 = sext i32 %182 to i64
  %190 = getelementptr inbounds [4 x i8], ptr %8, i64 %189
  store i32 7, ptr %190, align 4, !tbaa !12
  br label %191

191:                                              ; preds = %187, %180
  %192 = phi i32 [ %99, %187 ], [ %88, %180 ]
  %193 = phi i32 [ %188, %187 ], [ %182, %180 ]
  %194 = and i64 %106, 256
  %195 = icmp ne i64 %194, 0
  %196 = icmp eq i32 %87, -2
  %197 = select i1 %195, i1 %196, i1 false
  br i1 %197, label %198, label %202

198:                                              ; preds = %191
  %199 = add nsw i32 %193, 1
  %200 = sext i32 %193 to i64
  %201 = getelementptr inbounds [4 x i8], ptr %8, i64 %200
  store i32 8, ptr %201, align 4, !tbaa !12
  br label %202

202:                                              ; preds = %198, %191
  %203 = phi i32 [ %99, %198 ], [ %87, %191 ]
  %204 = phi i32 [ %199, %198 ], [ %193, %191 ]
  %205 = and i64 %106, 512
  %206 = icmp ne i64 %205, 0
  %207 = icmp eq i32 %86, -2
  %208 = select i1 %206, i1 %207, i1 false
  br i1 %208, label %209, label %213

209:                                              ; preds = %202
  %210 = add nsw i32 %204, 1
  %211 = sext i32 %204 to i64
  %212 = getelementptr inbounds [4 x i8], ptr %8, i64 %211
  store i32 9, ptr %212, align 4, !tbaa !12
  br label %213

213:                                              ; preds = %209, %202
  %214 = phi i32 [ %99, %209 ], [ %86, %202 ]
  %215 = phi i32 [ %210, %209 ], [ %204, %202 ]
  %216 = and i64 %106, 1024
  %217 = icmp ne i64 %216, 0
  %218 = icmp eq i32 %85, -2
  %219 = select i1 %217, i1 %218, i1 false
  br i1 %219, label %220, label %224

220:                                              ; preds = %213
  %221 = add nsw i32 %215, 1
  %222 = sext i32 %215 to i64
  %223 = getelementptr inbounds [4 x i8], ptr %8, i64 %222
  store i32 10, ptr %223, align 4, !tbaa !12
  br label %224

224:                                              ; preds = %220, %213
  %225 = phi i32 [ %99, %220 ], [ %85, %213 ]
  %226 = phi i32 [ %221, %220 ], [ %215, %213 ]
  %227 = and i64 %106, 2048
  %228 = icmp ne i64 %227, 0
  %229 = icmp eq i32 %84, -2
  %230 = select i1 %228, i1 %229, i1 false
  br i1 %230, label %231, label %235

231:                                              ; preds = %224
  %232 = add nsw i32 %226, 1
  %233 = sext i32 %226 to i64
  %234 = getelementptr inbounds [4 x i8], ptr %8, i64 %233
  store i32 11, ptr %234, align 4, !tbaa !12
  br label %235

235:                                              ; preds = %231, %224
  %236 = phi i32 [ %99, %231 ], [ %84, %224 ]
  %237 = phi i32 [ %232, %231 ], [ %226, %224 ]
  %238 = and i64 %106, 4096
  %239 = icmp ne i64 %238, 0
  %240 = icmp eq i32 %83, -2
  %241 = select i1 %239, i1 %240, i1 false
  br i1 %241, label %242, label %246

242:                                              ; preds = %235
  %243 = add nsw i32 %237, 1
  %244 = sext i32 %237 to i64
  %245 = getelementptr inbounds [4 x i8], ptr %8, i64 %244
  store i32 12, ptr %245, align 4, !tbaa !12
  br label %246

246:                                              ; preds = %242, %235
  %247 = phi i32 [ %99, %242 ], [ %83, %235 ]
  %248 = phi i32 [ %243, %242 ], [ %237, %235 ]
  %249 = and i64 %106, 8192
  %250 = icmp ne i64 %249, 0
  %251 = icmp eq i32 %82, -2
  %252 = select i1 %250, i1 %251, i1 false
  br i1 %252, label %253, label %257

253:                                              ; preds = %246
  %254 = add nsw i32 %248, 1
  %255 = sext i32 %248 to i64
  %256 = getelementptr inbounds [4 x i8], ptr %8, i64 %255
  store i32 13, ptr %256, align 4, !tbaa !12
  br label %257

257:                                              ; preds = %253, %246
  %258 = phi i32 [ %99, %253 ], [ %82, %246 ]
  %259 = phi i32 [ %254, %253 ], [ %248, %246 ]
  %260 = and i64 %106, 16384
  %261 = icmp ne i64 %260, 0
  %262 = icmp eq i32 %81, -2
  %263 = select i1 %261, i1 %262, i1 false
  br i1 %263, label %264, label %268

264:                                              ; preds = %257
  %265 = add nsw i32 %259, 1
  %266 = sext i32 %259 to i64
  %267 = getelementptr inbounds [4 x i8], ptr %8, i64 %266
  store i32 14, ptr %267, align 4, !tbaa !12
  br label %268

268:                                              ; preds = %264, %257
  %269 = phi i32 [ %99, %264 ], [ %81, %257 ]
  %270 = phi i32 [ %265, %264 ], [ %259, %257 ]
  %271 = and i64 %106, 32768
  %272 = icmp ne i64 %271, 0
  %273 = icmp eq i32 %80, -2
  %274 = select i1 %272, i1 %273, i1 false
  br i1 %274, label %275, label %279

275:                                              ; preds = %268
  %276 = add nsw i32 %270, 1
  %277 = sext i32 %270 to i64
  %278 = getelementptr inbounds [4 x i8], ptr %8, i64 %277
  store i32 15, ptr %278, align 4, !tbaa !12
  br label %279

279:                                              ; preds = %268, %275, %79
  %280 = phi i32 [ %80, %79 ], [ %99, %275 ], [ %80, %268 ]
  %281 = phi i32 [ %81, %79 ], [ %269, %275 ], [ %269, %268 ]
  %282 = phi i32 [ %82, %79 ], [ %258, %275 ], [ %258, %268 ]
  %283 = phi i32 [ %83, %79 ], [ %247, %275 ], [ %247, %268 ]
  %284 = phi i32 [ %84, %79 ], [ %236, %275 ], [ %236, %268 ]
  %285 = phi i32 [ %85, %79 ], [ %225, %275 ], [ %225, %268 ]
  %286 = phi i32 [ %86, %79 ], [ %214, %275 ], [ %214, %268 ]
  %287 = phi i32 [ %87, %79 ], [ %203, %275 ], [ %203, %268 ]
  %288 = phi i32 [ %88, %79 ], [ %192, %275 ], [ %192, %268 ]
  %289 = phi i32 [ %89, %79 ], [ %181, %275 ], [ %181, %268 ]
  %290 = phi i32 [ %90, %79 ], [ %170, %275 ], [ %170, %268 ]
  %291 = phi i32 [ %91, %79 ], [ %159, %275 ], [ %159, %268 ]
  %292 = phi i32 [ %92, %79 ], [ %148, %275 ], [ %148, %268 ]
  %293 = phi i32 [ %93, %79 ], [ %137, %275 ], [ %137, %268 ]
  %294 = phi i32 [ %94, %79 ], [ %126, %275 ], [ %126, %268 ]
  %295 = phi i32 [ %95, %79 ], [ %115, %275 ], [ %115, %268 ]
  %296 = phi i32 [ %97, %79 ], [ %276, %275 ], [ %270, %268 ]
  %297 = add nuw nsw i64 %96, 1
  %298 = icmp eq i64 %297, %73
  br i1 %298, label %74, label %79, !llvm.loop !21

299:                                              ; preds = %76, %74
  call void @llvm.lifetime.end.p0(ptr nonnull %8) #9
  %300 = add nuw nsw i32 %68, 1
  %301 = icmp slt i32 %300, %2
  %302 = icmp ne i32 %296, 0
  %303 = and i1 %301, %302
  br i1 %303, label %51, label %45, !llvm.loop !22

304:                                              ; preds = %46
  call void @llvm.lifetime.start.p0(ptr nonnull %9) #9
  %305 = icmp eq i32 %1, -1
  br i1 %305, label %341, label %332

306:                                              ; preds = %332
  %307 = trunc nuw i64 %335 to i32
  %308 = shl i64 %335, 32
  %309 = ashr exact i64 %308, 30
  %310 = getelementptr i8, ptr %9, i64 %309
  %311 = icmp ult i64 %333, 7
  br i1 %311, label %330, label %312

312:                                              ; preds = %306
  %313 = and i64 %335, -8
  br label %314

314:                                              ; preds = %314, %312
  %315 = phi i64 [ 0, %312 ], [ %326, %314 ]
  %316 = xor i64 %315, -1
  %317 = getelementptr [4 x i8], ptr %310, i64 %316
  %318 = getelementptr i8, ptr %317, i64 -12
  %319 = getelementptr i8, ptr %317, i64 -28
  %320 = load <4 x i32>, ptr %318, align 4, !tbaa !12
  %321 = load <4 x i32>, ptr %319, align 4, !tbaa !12
  %322 = shufflevector <4 x i32> %320, <4 x i32> poison, <4 x i32> <i32 3, i32 2, i32 1, i32 0>
  %323 = shufflevector <4 x i32> %321, <4 x i32> poison, <4 x i32> <i32 3, i32 2, i32 1, i32 0>
  %324 = getelementptr inbounds nuw [4 x i8], ptr %3, i64 %315
  %325 = getelementptr inbounds nuw i8, ptr %324, i64 16
  store <4 x i32> %322, ptr %324, align 4, !tbaa !12
  store <4 x i32> %323, ptr %325, align 4, !tbaa !12
  %326 = add nuw i64 %315, 8
  %327 = icmp eq i64 %326, %313
  br i1 %327, label %328, label %314, !llvm.loop !23

328:                                              ; preds = %314
  %329 = icmp eq i64 %335, %313
  br i1 %329, label %341, label %330

330:                                              ; preds = %306, %328
  %331 = phi i64 [ 0, %306 ], [ %313, %328 ]
  br label %343

332:                                              ; preds = %304, %332
  %333 = phi i64 [ %335, %332 ], [ 0, %304 ]
  %334 = phi i32 [ %339, %332 ], [ %1, %304 ]
  %335 = add nuw i64 %333, 1
  %336 = getelementptr inbounds nuw [4 x i8], ptr %9, i64 %333
  store i32 %334, ptr %336, align 4, !tbaa !12
  %337 = sext i32 %334 to i64
  %338 = getelementptr inbounds [4 x i8], ptr %6, i64 %337
  %339 = load i32, ptr %338, align 4, !tbaa !12
  %340 = icmp eq i32 %339, -1
  br i1 %340, label %306, label %332, !llvm.loop !26

341:                                              ; preds = %343, %328, %304
  %342 = phi i32 [ 0, %304 ], [ %307, %328 ], [ %307, %343 ]
  store i32 %342, ptr %4, align 4, !tbaa !12
  call void @llvm.lifetime.end.p0(ptr nonnull %9) #9
  br label %351

343:                                              ; preds = %330, %343
  %344 = phi i64 [ %349, %343 ], [ %331, %330 ]
  %345 = xor i64 %344, -1
  %346 = getelementptr [4 x i8], ptr %310, i64 %345
  %347 = load i32, ptr %346, align 4, !tbaa !12
  %348 = getelementptr inbounds nuw [4 x i8], ptr %3, i64 %344
  store i32 %347, ptr %348, align 4, !tbaa !12
  %349 = add nuw nsw i64 %344, 1
  %350 = icmp eq i64 %344, %333
  br i1 %350, label %341, label %343, !llvm.loop !27

351:                                              ; preds = %46, %341
  %352 = phi i32 [ 1, %341 ], [ 0, %46 ]
  call void @llvm.lifetime.end.p0(ptr nonnull %7) #9
  call void @llvm.lifetime.end.p0(ptr nonnull %6) #9
  ret i32 %352
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #2

; Function Attrs: nofree nounwind
declare noundef i32 @printf(ptr noundef readonly captures(none), ...) local_unnamed_addr #5

; Function Attrs: nofree nounwind
declare noalias noundef ptr @fopen(ptr noundef readonly captures(none), ptr noundef readonly captures(none)) local_unnamed_addr #5

; Function Attrs: nofree nounwind
declare noundef i32 @fprintf(ptr noundef captures(none), ptr noundef readonly captures(none), ...) local_unnamed_addr #5

; Function Attrs: nofree nounwind
declare noundef i32 @fclose(ptr noundef captures(none)) local_unnamed_addr #5

; Function Attrs: nofree nounwind
declare noundef i32 @puts(ptr noundef readonly captures(none)) local_unnamed_addr #6

; Function Attrs: nofree nounwind
declare noundef i64 @fwrite(ptr noundef readonly captures(none), i64 noundef, i64 noundef, ptr noundef captures(none)) local_unnamed_addr #6

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.vector.reduce.or.v8i64(<8 x i64>) #7

attributes #0 = { nofree nounwind sspstrong uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #3 = { nofree norecurse nosync nounwind sspstrong memory(read, argmem: none, inaccessiblemem: none, target_mem: none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nofree norecurse nosync nounwind sspstrong memory(read, argmem: write, inaccessiblemem: none, target_mem: none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nofree nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #6 = { nofree nounwind }
attributes #7 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #8 = { nounwind willreturn memory(read) }
attributes #9 = { nounwind }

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
!9 = !{!10, !11, i64 0}
!10 = !{!"", !11, i64 0}
!11 = !{!"long", !7, i64 0}
!12 = !{!6, !6, i64 0}
!13 = !{!14, !14, i64 0}
!14 = !{!"p1 omnipotent char", !15, i64 0}
!15 = !{!"any pointer", !7, i64 0}
!16 = distinct !{!16, !17}
!17 = !{!"llvm.loop.mustprogress"}
!18 = distinct !{!18, !17}
!19 = distinct !{!19, !17}
!20 = distinct !{!20, !17}
!21 = distinct !{!21, !17}
!22 = distinct !{!22, !17}
!23 = distinct !{!23, !17, !24, !25}
!24 = !{!"llvm.loop.isvectorized", i32 1}
!25 = !{!"llvm.loop.unroll.runtime.disable"}
!26 = distinct !{!26, !17}
!27 = distinct !{!27, !17, !25, !24}
