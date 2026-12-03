; ModuleID = 'src/ded.c'
source_filename = "src/ded.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

%struct.Node = type { i64 }

@.str = private unnamed_addr constant [12 x i8] c"--emit-maru\00", align 1
@.str.1 = private unnamed_addr constant [32 x i8] c"NATIVEDED-C q=3 ok=%d certs=%d\0A\00", align 1
@.str.3 = private unnamed_addr constant [17 x i8] c"NATIVEDED-C-PASS\00", align 1
@.str.4 = private unnamed_addr constant [17 x i8] c"NATIVEDED-C-FAIL\00", align 1
@blocked = internal unnamed_addr global [16 x i32] zeroinitializer, align 16
@g = internal unnamed_addr global [16 x %struct.Node] zeroinitializer, align 16
@.str.5 = private unnamed_addr constant [2 x i8] c"w\00", align 1
@.str.6 = private unnamed_addr constant [54 x i8] c";; \EC\9E\90\EB\8F\99 \EC\83\9D\EC\84\B1 (ded.c --emit-maru). \EC\88\98\EC\A0\95 \EA\B8\88\EC\A7\80.\0A\00", align 1
@.str.7 = private unnamed_addr constant [19 x i8] c"(define ded-n %d)\0A\00", align 1
@.str.8 = private unnamed_addr constant [24 x i8] c"(define ded-edges (list\00", align 1
@.str.9 = private unnamed_addr constant [14 x i8] c" (list %d %d)\00", align 1
@.str.10 = private unnamed_addr constant [4 x i8] c"))\0A\00", align 1
@.str.11 = private unnamed_addr constant [26 x i8] c"(define ded-blocked (list\00", align 1
@.str.12 = private unnamed_addr constant [4 x i8] c" %d\00", align 1
@__const.emit_maru.qs = private unnamed_addr constant [3 x [3 x i32]] [[3 x i32] [i32 0, i32 3, i32 2], [3 x i32] [i32 0, i32 15, i32 20], [3 x i32] [i32 4, i32 8, i32 20]], align 16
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
  br i1 %23, label %25, label %24

24:                                               ; preds = %25, %2
  br label %232

25:                                               ; preds = %2
  %26 = getelementptr inbounds nuw i8, ptr %1, i64 8
  %27 = load ptr, ptr %26, align 8, !tbaa !13
  %28 = tail call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %27, ptr noundef nonnull dereferenceable(12) @.str) #6
  %29 = icmp eq i32 %28, 0
  br i1 %29, label %30, label %24

30:                                               ; preds = %25
  %31 = getelementptr inbounds nuw i8, ptr %1, i64 16
  %32 = load ptr, ptr %31, align 8, !tbaa !13
  %33 = tail call noalias ptr @fopen(ptr noundef %32, ptr noundef nonnull @.str.5)
  %34 = tail call i64 @fwrite(ptr nonnull @.str.6, i64 53, i64 1, ptr %33)
  %35 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %33, ptr noundef nonnull @.str.7, i32 noundef 16) #7
  %36 = tail call i64 @fwrite(ptr nonnull @.str.8, i64 23, i64 1, ptr %33)
  br label %37

37:                                               ; preds = %46, %30
  %38 = phi i64 [ 0, %30 ], [ %47, %46 ]
  %39 = getelementptr inbounds nuw [8 x i8], ptr @g, i64 %38
  %40 = trunc nuw nsw i64 %38 to i32
  br label %49

41:                                               ; preds = %46
  %42 = tail call i64 @fwrite(ptr nonnull @.str.10, i64 3, i64 1, ptr %33)
  %43 = tail call i64 @fwrite(ptr nonnull @.str.11, i64 25, i64 1, ptr %33)
  %44 = load i32, ptr @blocked, align 16, !tbaa !12
  %45 = icmp eq i32 %44, 0
  br i1 %45, label %63, label %61

46:                                               ; preds = %58
  %47 = add nuw nsw i64 %38, 1
  %48 = icmp eq i64 %47, 16
  br i1 %48, label %41, label %37, !llvm.loop !16

49:                                               ; preds = %58, %37
  %50 = phi i64 [ 0, %37 ], [ %59, %58 ]
  %51 = load i64, ptr %39, align 8, !tbaa !9
  %52 = shl nuw nsw i64 1, %50
  %53 = and i64 %51, %52
  %54 = icmp eq i64 %53, 0
  br i1 %54, label %58, label %55

55:                                               ; preds = %49
  %56 = trunc nuw nsw i64 %50 to i32
  %57 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %33, ptr noundef nonnull @.str.9, i32 noundef %40, i32 noundef %56) #7
  br label %58

58:                                               ; preds = %55, %49
  %59 = add nuw nsw i64 %50, 1
  %60 = icmp eq i64 %59, 16
  br i1 %60, label %46, label %49, !llvm.loop !18

61:                                               ; preds = %41
  %62 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %33, ptr noundef nonnull @.str.12, i32 noundef 0) #7
  br label %63

63:                                               ; preds = %61, %41
  %64 = load i32, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 4), align 4, !tbaa !12
  %65 = icmp eq i32 %64, 0
  br i1 %65, label %68, label %66

66:                                               ; preds = %63
  %67 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %33, ptr noundef nonnull @.str.12, i32 noundef 1) #7
  br label %68

68:                                               ; preds = %66, %63
  %69 = load i32, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 8), align 8, !tbaa !12
  %70 = icmp eq i32 %69, 0
  br i1 %70, label %73, label %71

71:                                               ; preds = %68
  %72 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %33, ptr noundef nonnull @.str.12, i32 noundef 2) #7
  br label %73

73:                                               ; preds = %71, %68
  %74 = load i32, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 12), align 4, !tbaa !12
  %75 = icmp eq i32 %74, 0
  br i1 %75, label %78, label %76

76:                                               ; preds = %73
  %77 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %33, ptr noundef nonnull @.str.12, i32 noundef 3) #7
  br label %78

78:                                               ; preds = %76, %73
  %79 = load i32, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 16), align 16, !tbaa !12
  %80 = icmp eq i32 %79, 0
  br i1 %80, label %83, label %81

81:                                               ; preds = %78
  %82 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %33, ptr noundef nonnull @.str.12, i32 noundef 4) #7
  br label %83

83:                                               ; preds = %81, %78
  %84 = load i32, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 20), align 4, !tbaa !12
  %85 = icmp eq i32 %84, 0
  br i1 %85, label %88, label %86

86:                                               ; preds = %83
  %87 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %33, ptr noundef nonnull @.str.12, i32 noundef 5) #7
  br label %88

88:                                               ; preds = %86, %83
  %89 = load i32, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 24), align 8, !tbaa !12
  %90 = icmp eq i32 %89, 0
  br i1 %90, label %93, label %91

91:                                               ; preds = %88
  %92 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %33, ptr noundef nonnull @.str.12, i32 noundef 6) #7
  br label %93

93:                                               ; preds = %91, %88
  %94 = load i32, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 28), align 4, !tbaa !12
  %95 = icmp eq i32 %94, 0
  br i1 %95, label %98, label %96

96:                                               ; preds = %93
  %97 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %33, ptr noundef nonnull @.str.12, i32 noundef 7) #7
  br label %98

98:                                               ; preds = %96, %93
  %99 = load i32, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 32), align 16, !tbaa !12
  %100 = icmp eq i32 %99, 0
  br i1 %100, label %103, label %101

101:                                              ; preds = %98
  %102 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %33, ptr noundef nonnull @.str.12, i32 noundef 8) #7
  br label %103

103:                                              ; preds = %101, %98
  %104 = load i32, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 36), align 4, !tbaa !12
  %105 = icmp eq i32 %104, 0
  br i1 %105, label %108, label %106

106:                                              ; preds = %103
  %107 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %33, ptr noundef nonnull @.str.12, i32 noundef 9) #7
  br label %108

108:                                              ; preds = %106, %103
  %109 = load i32, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 40), align 8, !tbaa !12
  %110 = icmp eq i32 %109, 0
  br i1 %110, label %113, label %111

111:                                              ; preds = %108
  %112 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %33, ptr noundef nonnull @.str.12, i32 noundef 10) #7
  br label %113

113:                                              ; preds = %111, %108
  %114 = load i32, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 44), align 4, !tbaa !12
  %115 = icmp eq i32 %114, 0
  br i1 %115, label %118, label %116

116:                                              ; preds = %113
  %117 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %33, ptr noundef nonnull @.str.12, i32 noundef 11) #7
  br label %118

118:                                              ; preds = %116, %113
  %119 = load i32, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 48), align 16, !tbaa !12
  %120 = icmp eq i32 %119, 0
  br i1 %120, label %123, label %121

121:                                              ; preds = %118
  %122 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %33, ptr noundef nonnull @.str.12, i32 noundef 12) #7
  br label %123

123:                                              ; preds = %121, %118
  %124 = load i32, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 52), align 4, !tbaa !12
  %125 = icmp eq i32 %124, 0
  br i1 %125, label %128, label %126

126:                                              ; preds = %123
  %127 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %33, ptr noundef nonnull @.str.12, i32 noundef 13) #7
  br label %128

128:                                              ; preds = %126, %123
  %129 = load i32, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 56), align 8, !tbaa !12
  %130 = icmp eq i32 %129, 0
  br i1 %130, label %133, label %131

131:                                              ; preds = %128
  %132 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %33, ptr noundef nonnull @.str.12, i32 noundef 14) #7
  br label %133

133:                                              ; preds = %131, %128
  %134 = load i32, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 60), align 4, !tbaa !12
  %135 = icmp eq i32 %134, 0
  br i1 %135, label %138, label %136

136:                                              ; preds = %133
  %137 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %33, ptr noundef nonnull @.str.12, i32 noundef 15) #7
  br label %138

138:                                              ; preds = %136, %133
  %139 = tail call i64 @fwrite(ptr nonnull @.str.10, i64 3, i64 1, ptr %33)
  br label %140

140:                                              ; preds = %219, %138
  %141 = phi i64 [ 0, %138 ], [ %221, %219 ]
  %142 = getelementptr inbounds nuw [12 x i8], ptr @__const.emit_maru.qs, i64 %141
  %143 = load i32, ptr %142, align 4, !tbaa !12
  %144 = getelementptr inbounds nuw i8, ptr %142, i64 4
  %145 = load i32, ptr %144, align 4, !tbaa !12
  %146 = getelementptr inbounds nuw i8, ptr %142, i64 8
  %147 = load i32, ptr %146, align 4, !tbaa !12
  %148 = zext nneg i32 %143 to i64
  %149 = shl nuw i64 1, %148
  br label %150

150:                                              ; preds = %154, %140
  %151 = phi i32 [ %158, %154 ], [ 0, %140 ]
  %152 = phi i64 [ %156, %154 ], [ %149, %140 ]
  %153 = phi i64 [ %157, %154 ], [ %149, %140 ]
  br label %162

154:                                              ; preds = %190
  %155 = xor i64 %153, -1
  %156 = and i64 %191, %155
  %157 = or i64 %191, %153
  %158 = add nuw nsw i32 %151, 1
  %159 = icmp slt i32 %158, %147
  %160 = icmp ne i64 %156, 0
  %161 = select i1 %159, i1 %160, i1 false
  br i1 %161, label %150, label %194, !llvm.loop !19

162:                                              ; preds = %190, %150
  %163 = phi i64 [ 0, %150 ], [ %192, %190 ]
  %164 = phi i64 [ 0, %150 ], [ %191, %190 ]
  %165 = shl nuw nsw i64 1, %163
  %166 = and i64 %165, %152
  %167 = icmp eq i64 %166, 0
  br i1 %167, label %176, label %168

168:                                              ; preds = %162
  %169 = getelementptr inbounds nuw [4 x i8], ptr @blocked, i64 %163
  %170 = load i32, ptr %169, align 8, !tbaa !12
  %171 = icmp eq i32 %170, 0
  br i1 %171, label %172, label %176

172:                                              ; preds = %168
  %173 = getelementptr inbounds nuw [8 x i8], ptr @g, i64 %163
  %174 = load i64, ptr %173, align 16, !tbaa !9
  %175 = or i64 %174, %164
  br label %176

176:                                              ; preds = %172, %168, %162
  %177 = phi i64 [ %164, %168 ], [ %175, %172 ], [ %164, %162 ]
  %178 = or disjoint i64 %163, 1
  %179 = shl nuw nsw i64 2, %163
  %180 = and i64 %179, %152
  %181 = icmp eq i64 %180, 0
  br i1 %181, label %190, label %182

182:                                              ; preds = %176
  %183 = getelementptr inbounds nuw [4 x i8], ptr @blocked, i64 %178
  %184 = load i32, ptr %183, align 4, !tbaa !12
  %185 = icmp eq i32 %184, 0
  br i1 %185, label %186, label %190

186:                                              ; preds = %182
  %187 = getelementptr inbounds nuw [8 x i8], ptr @g, i64 %178
  %188 = load i64, ptr %187, align 8, !tbaa !9
  %189 = or i64 %188, %177
  br label %190

190:                                              ; preds = %186, %182, %176
  %191 = phi i64 [ %177, %182 ], [ %189, %186 ], [ %177, %176 ]
  %192 = add nuw nsw i64 %163, 2
  %193 = icmp eq i64 %192, 16
  br i1 %193, label %154, label %162, !llvm.loop !20

194:                                              ; preds = %154
  %195 = zext nneg i32 %145 to i64
  call void @llvm.lifetime.start.p0(ptr nonnull %3) #7
  call void @llvm.lifetime.start.p0(ptr nonnull %4) #7
  store i32 0, ptr %4, align 4, !tbaa !12
  %196 = shl nuw i64 1, %195
  %197 = and i64 %157, %196
  %198 = icmp eq i64 %197, 0
  br i1 %198, label %216, label %199

199:                                              ; preds = %194
  %200 = call fastcc i32 @make_cert(i32 noundef %143, i32 noundef %145, i32 noundef %147, ptr noundef %3, ptr noundef %4)
  %201 = icmp eq i32 %200, 0
  %202 = trunc nuw nsw i64 %141 to i32
  %203 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %33, ptr noundef nonnull @.str.13, i32 noundef %202, i32 noundef %143, i32 noundef %145, i32 noundef %147, i32 noundef 1) #7
  br i1 %201, label %219, label %204

204:                                              ; preds = %199
  %205 = load i32, ptr %4, align 4, !tbaa !12
  %206 = icmp sgt i32 %205, 0
  br i1 %206, label %207, label %219

207:                                              ; preds = %204
  %208 = zext nneg i32 %205 to i64
  br label %209

209:                                              ; preds = %209, %207
  %210 = phi i64 [ 0, %207 ], [ %214, %209 ]
  %211 = getelementptr inbounds nuw [4 x i8], ptr %3, i64 %210
  %212 = load i32, ptr %211, align 4, !tbaa !12
  %213 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %33, ptr noundef nonnull @.str.12, i32 noundef %212) #7
  %214 = add nuw nsw i64 %210, 1
  %215 = icmp eq i64 %214, %208
  br i1 %215, label %219, label %209, !llvm.loop !21

216:                                              ; preds = %194
  %217 = trunc nuw nsw i64 %141 to i32
  %218 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %33, ptr noundef nonnull @.str.13, i32 noundef %217, i32 noundef %143, i32 noundef %145, i32 noundef %147, i32 noundef 0) #7
  br label %219

219:                                              ; preds = %209, %216, %204, %199
  %220 = tail call i64 @fwrite(ptr nonnull @.str.14, i64 4, i64 1, ptr %33)
  call void @llvm.lifetime.end.p0(ptr nonnull %4) #7
  call void @llvm.lifetime.end.p0(ptr nonnull %3) #7
  %221 = add nuw nsw i64 %141, 1
  %222 = icmp eq i64 %221, 3
  br i1 %222, label %223, label %140, !llvm.loop !22

223:                                              ; preds = %219
  %224 = tail call i32 @fclose(ptr noundef %33)
  %225 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.15, ptr noundef %32, i32 noundef 16, i32 noundef 0, i32 noundef 2)
  br label %342

226:                                              ; preds = %336
  %227 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.1, i32 noundef %339, i32 noundef %337)
  %228 = icmp ne i32 %339, 3
  %229 = select i1 %228, ptr @.str.4, ptr @.str.3
  %230 = tail call i32 @puts(ptr nonnull dereferenceable(1) %229)
  %231 = zext i1 %228 to i32
  br label %342

232:                                              ; preds = %24, %336
  %233 = phi i64 [ %340, %336 ], [ 0, %24 ]
  %234 = phi i32 [ %339, %336 ], [ 0, %24 ]
  %235 = phi i32 [ %337, %336 ], [ 0, %24 ]
  %236 = getelementptr inbounds nuw [12 x i8], ptr @__const.emit_maru.qs, i64 %233
  %237 = load i32, ptr %236, align 4, !tbaa !12
  %238 = getelementptr inbounds nuw i8, ptr %236, i64 4
  %239 = load i32, ptr %238, align 4, !tbaa !12
  %240 = getelementptr inbounds nuw i8, ptr %236, i64 8
  %241 = load i32, ptr %240, align 4, !tbaa !12
  %242 = zext nneg i32 %237 to i64
  %243 = shl nuw i64 1, %242
  br label %244

244:                                              ; preds = %232, %248
  %245 = phi i32 [ %252, %248 ], [ 0, %232 ]
  %246 = phi i64 [ %250, %248 ], [ %243, %232 ]
  %247 = phi i64 [ %251, %248 ], [ %243, %232 ]
  br label %256

248:                                              ; preds = %284
  %249 = xor i64 %247, -1
  %250 = and i64 %285, %249
  %251 = or i64 %285, %247
  %252 = add nuw nsw i32 %245, 1
  %253 = icmp slt i32 %252, %241
  %254 = icmp ne i64 %250, 0
  %255 = select i1 %253, i1 %254, i1 false
  br i1 %255, label %244, label %288, !llvm.loop !19

256:                                              ; preds = %284, %244
  %257 = phi i64 [ 0, %244 ], [ %286, %284 ]
  %258 = phi i64 [ 0, %244 ], [ %285, %284 ]
  %259 = shl nuw nsw i64 1, %257
  %260 = and i64 %259, %246
  %261 = icmp eq i64 %260, 0
  br i1 %261, label %270, label %262

262:                                              ; preds = %256
  %263 = getelementptr inbounds nuw [4 x i8], ptr @blocked, i64 %257
  %264 = load i32, ptr %263, align 8, !tbaa !12
  %265 = icmp eq i32 %264, 0
  br i1 %265, label %266, label %270

266:                                              ; preds = %262
  %267 = getelementptr inbounds nuw [8 x i8], ptr @g, i64 %257
  %268 = load i64, ptr %267, align 16, !tbaa !9
  %269 = or i64 %268, %258
  br label %270

270:                                              ; preds = %266, %262, %256
  %271 = phi i64 [ %258, %262 ], [ %269, %266 ], [ %258, %256 ]
  %272 = or disjoint i64 %257, 1
  %273 = shl nuw nsw i64 2, %257
  %274 = and i64 %273, %246
  %275 = icmp eq i64 %274, 0
  br i1 %275, label %284, label %276

276:                                              ; preds = %270
  %277 = getelementptr inbounds nuw [4 x i8], ptr @blocked, i64 %272
  %278 = load i32, ptr %277, align 4, !tbaa !12
  %279 = icmp eq i32 %278, 0
  br i1 %279, label %280, label %284

280:                                              ; preds = %276
  %281 = getelementptr inbounds nuw [8 x i8], ptr @g, i64 %272
  %282 = load i64, ptr %281, align 8, !tbaa !9
  %283 = or i64 %282, %271
  br label %284

284:                                              ; preds = %280, %276, %270
  %285 = phi i64 [ %271, %276 ], [ %283, %280 ], [ %271, %270 ]
  %286 = add nuw nsw i64 %257, 2
  %287 = icmp eq i64 %286, 16
  br i1 %287, label %248, label %256, !llvm.loop !20

288:                                              ; preds = %248
  %289 = zext nneg i32 %239 to i64
  call void @llvm.lifetime.start.p0(ptr nonnull %5) #7
  call void @llvm.lifetime.start.p0(ptr nonnull %6) #7
  store i32 0, ptr %6, align 4, !tbaa !12
  %290 = shl nuw i64 1, %289
  %291 = and i64 %251, %290
  %292 = icmp eq i64 %291, 0
  br i1 %292, label %336, label %293

293:                                              ; preds = %288
  %294 = call fastcc i32 @make_cert(i32 noundef %237, i32 noundef %239, i32 noundef %241, ptr noundef %5, ptr noundef %6)
  %295 = add nsw i32 %235, 1
  %296 = icmp eq i32 %294, 0
  br i1 %296, label %336, label %297

297:                                              ; preds = %293
  %298 = load i32, ptr %6, align 4, !tbaa !12
  %299 = icmp sgt i32 %298, 0
  %300 = load i32, ptr %5, align 16
  %301 = icmp eq i32 %300, %237
  %302 = select i1 %299, i1 %301, i1 false
  br i1 %302, label %303, label %336

303:                                              ; preds = %297
  %304 = add nsw i32 %298, -1
  %305 = zext nneg i32 %304 to i64
  %306 = getelementptr inbounds nuw [4 x i8], ptr %5, i64 %305
  %307 = load i32, ptr %306, align 4, !tbaa !12
  %308 = icmp ne i32 %307, %239
  %309 = icmp sgt i32 %304, %241
  %310 = or i1 %309, %308
  br i1 %310, label %336, label %311

311:                                              ; preds = %303
  %312 = icmp eq i32 %304, 0
  br i1 %312, label %336, label %316

313:                                              ; preds = %328
  %314 = add nuw nsw i64 %317, 1
  %315 = icmp eq i64 %317, %305
  br i1 %315, label %336, label %316, !llvm.loop !23

316:                                              ; preds = %311, %313
  %317 = phi i64 [ %314, %313 ], [ 1, %311 ]
  %318 = phi i32 [ %320, %313 ], [ %237, %311 ]
  %319 = getelementptr inbounds nuw [4 x i8], ptr %5, i64 %317
  %320 = load i32, ptr %319, align 4, !tbaa !12
  %321 = sext i32 %318 to i64
  %322 = getelementptr inbounds [8 x i8], ptr @g, i64 %321
  %323 = load i64, ptr %322, align 8, !tbaa !9
  %324 = zext nneg i32 %320 to i64
  %325 = shl nuw i64 1, %324
  %326 = and i64 %325, %323
  %327 = icmp eq i64 %326, 0
  br i1 %327, label %336, label %328

328:                                              ; preds = %316
  %329 = sext i32 %320 to i64
  %330 = getelementptr inbounds [4 x i8], ptr @blocked, i64 %329
  %331 = load i32, ptr %330, align 4, !tbaa !12
  %332 = icmp eq i32 %331, 0
  %333 = icmp eq i32 %320, %239
  %334 = or i1 %333, %332
  br i1 %334, label %313, label %335, !llvm.loop !23

335:                                              ; preds = %328
  br label %336, !llvm.loop !23

336:                                              ; preds = %313, %316, %311, %335, %303, %297, %288, %293
  %337 = phi i32 [ %295, %293 ], [ %235, %288 ], [ %295, %297 ], [ %295, %303 ], [ %295, %335 ], [ %295, %311 ], [ %295, %316 ], [ %295, %313 ]
  %338 = phi i32 [ 0, %293 ], [ 1, %288 ], [ 0, %297 ], [ 0, %303 ], [ 0, %335 ], [ 1, %311 ], [ 1, %313 ], [ 0, %316 ]
  %339 = add nuw nsw i32 %338, %234
  call void @llvm.lifetime.end.p0(ptr nonnull %6) #7
  call void @llvm.lifetime.end.p0(ptr nonnull %5) #7
  %340 = add nuw nsw i64 %233, 1
  %341 = icmp eq i64 %340, 3
  br i1 %341, label %226, label %232, !llvm.loop !24

342:                                              ; preds = %226, %223
  %343 = phi i32 [ 0, %223 ], [ %231, %226 ]
  ret i32 %343
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read)
declare i32 @strcmp(ptr noundef captures(none), ptr noundef captures(none)) local_unnamed_addr #1

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #2

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.memcpy.p0.p0.i64(ptr noalias writeonly captures(none), ptr noalias readonly captures(none), i64, i1 immarg) #2

; Function Attrs: nofree norecurse nosync nounwind sspstrong memory(read, argmem: write, inaccessiblemem: none, target_mem: none) uwtable
define internal fastcc range(i32 0, 2) i32 @make_cert(i32 noundef %0, i32 noundef %1, i32 noundef %2, ptr nofree noundef nonnull writeonly captures(none) %3, ptr nofree noundef nonnull writeonly captures(none) %4) unnamed_addr #3 {
  %6 = alloca [16 x i32], align 16
  %7 = alloca [16 x i32], align 16
  %8 = alloca [16 x i32], align 16
  %9 = alloca [16 x i32], align 16
  call void @llvm.lifetime.start.p0(ptr nonnull %6) #7
  store <4 x i32> splat (i32 -2), ptr %6, align 16, !tbaa !12
  %10 = getelementptr inbounds nuw i8, ptr %6, i64 16
  store <4 x i32> splat (i32 -2), ptr %10, align 16, !tbaa !12
  %11 = getelementptr inbounds nuw i8, ptr %6, i64 32
  store <4 x i32> splat (i32 -2), ptr %11, align 16, !tbaa !12
  %12 = getelementptr inbounds nuw i8, ptr %6, i64 48
  store <4 x i32> splat (i32 -2), ptr %12, align 16, !tbaa !12
  %13 = sext i32 %0 to i64
  %14 = getelementptr inbounds [4 x i8], ptr %6, i64 %13
  store i32 -1, ptr %14, align 4, !tbaa !12
  call void @llvm.lifetime.start.p0(ptr nonnull %7) #7
  store i32 %0, ptr %7, align 16, !tbaa !12
  %15 = icmp sgt i32 %2, 0
  br i1 %15, label %21, label %16

16:                                               ; preds = %68, %25, %5
  %17 = sext i32 %1 to i64
  %18 = getelementptr inbounds [4 x i8], ptr %6, i64 %17
  %19 = load i32, ptr %18, align 4, !tbaa !12
  %20 = icmp eq i32 %19, -2
  br i1 %20, label %120, label %73

21:                                               ; preds = %5, %68
  %22 = phi i32 [ %69, %68 ], [ 0, %5 ]
  %23 = phi i32 [ %65, %68 ], [ 1, %5 ]
  call void @llvm.lifetime.start.p0(ptr nonnull %8) #7
  %24 = icmp sgt i32 %23, 0
  br i1 %24, label %26, label %25

25:                                               ; preds = %21
  call void @llvm.lifetime.end.p0(ptr nonnull %8) #7
  br label %16

26:                                               ; preds = %21
  %27 = zext nneg i32 %23 to i64
  br label %33

28:                                               ; preds = %64
  %29 = icmp sgt i32 %65, 0
  br i1 %29, label %30, label %68

30:                                               ; preds = %28
  %31 = zext nneg i32 %65 to i64
  %32 = shl nuw nsw i64 %31, 2
  call void @llvm.memcpy.p0.p0.i64(ptr nonnull align 16 %7, ptr nonnull align 16 %8, i64 %32, i1 false), !tbaa !12
  br label %68

33:                                               ; preds = %26, %64
  %34 = phi i64 [ 0, %26 ], [ %66, %64 ]
  %35 = phi i32 [ 0, %26 ], [ %65, %64 ]
  %36 = getelementptr inbounds nuw [4 x i8], ptr %7, i64 %34
  %37 = load i32, ptr %36, align 4, !tbaa !12
  %38 = sext i32 %37 to i64
  %39 = getelementptr inbounds [4 x i8], ptr @blocked, i64 %38
  %40 = load i32, ptr %39, align 4, !tbaa !12
  %41 = icmp eq i32 %40, 0
  br i1 %41, label %42, label %64

42:                                               ; preds = %33
  %43 = getelementptr inbounds [8 x i8], ptr @g, i64 %38
  %44 = load i64, ptr %43, align 8, !tbaa !9
  br label %45

45:                                               ; preds = %42, %60
  %46 = phi i64 [ 0, %42 ], [ %62, %60 ]
  %47 = phi i32 [ %35, %42 ], [ %61, %60 ]
  %48 = shl nuw nsw i64 1, %46
  %49 = and i64 %44, %48
  %50 = icmp eq i64 %49, 0
  br i1 %50, label %60, label %51

51:                                               ; preds = %45
  %52 = getelementptr inbounds nuw [4 x i8], ptr %6, i64 %46
  %53 = load i32, ptr %52, align 4, !tbaa !12
  %54 = icmp eq i32 %53, -2
  br i1 %54, label %55, label %60

55:                                               ; preds = %51
  store i32 %37, ptr %52, align 4, !tbaa !12
  %56 = add nsw i32 %47, 1
  %57 = sext i32 %47 to i64
  %58 = getelementptr inbounds [4 x i8], ptr %8, i64 %57
  %59 = trunc nuw nsw i64 %46 to i32
  store i32 %59, ptr %58, align 4, !tbaa !12
  br label %60

60:                                               ; preds = %45, %51, %55
  %61 = phi i32 [ %56, %55 ], [ %47, %51 ], [ %47, %45 ]
  %62 = add nuw nsw i64 %46, 1
  %63 = icmp eq i64 %62, 16
  br i1 %63, label %64, label %45, !llvm.loop !25

64:                                               ; preds = %60, %33
  %65 = phi i32 [ %35, %33 ], [ %61, %60 ]
  %66 = add nuw nsw i64 %34, 1
  %67 = icmp eq i64 %66, %27
  br i1 %67, label %28, label %33, !llvm.loop !26

68:                                               ; preds = %30, %28
  call void @llvm.lifetime.end.p0(ptr nonnull %8) #7
  %69 = add nuw nsw i32 %22, 1
  %70 = icmp slt i32 %69, %2
  %71 = icmp ne i32 %65, 0
  %72 = and i1 %70, %71
  br i1 %72, label %21, label %16, !llvm.loop !27

73:                                               ; preds = %16
  call void @llvm.lifetime.start.p0(ptr nonnull %9) #7
  %74 = icmp eq i32 %1, -1
  br i1 %74, label %110, label %101

75:                                               ; preds = %101
  %76 = trunc nuw i64 %104 to i32
  %77 = shl i64 %104, 32
  %78 = ashr exact i64 %77, 30
  %79 = getelementptr i8, ptr %9, i64 %78
  %80 = icmp ult i64 %102, 7
  br i1 %80, label %99, label %81

81:                                               ; preds = %75
  %82 = and i64 %104, -8
  br label %83

83:                                               ; preds = %83, %81
  %84 = phi i64 [ 0, %81 ], [ %95, %83 ]
  %85 = xor i64 %84, -1
  %86 = getelementptr [4 x i8], ptr %79, i64 %85
  %87 = getelementptr i8, ptr %86, i64 -12
  %88 = getelementptr i8, ptr %86, i64 -28
  %89 = load <4 x i32>, ptr %87, align 4, !tbaa !12
  %90 = load <4 x i32>, ptr %88, align 4, !tbaa !12
  %91 = shufflevector <4 x i32> %89, <4 x i32> poison, <4 x i32> <i32 3, i32 2, i32 1, i32 0>
  %92 = shufflevector <4 x i32> %90, <4 x i32> poison, <4 x i32> <i32 3, i32 2, i32 1, i32 0>
  %93 = getelementptr inbounds nuw [4 x i8], ptr %3, i64 %84
  %94 = getelementptr inbounds nuw i8, ptr %93, i64 16
  store <4 x i32> %91, ptr %93, align 4, !tbaa !12
  store <4 x i32> %92, ptr %94, align 4, !tbaa !12
  %95 = add nuw i64 %84, 8
  %96 = icmp eq i64 %95, %82
  br i1 %96, label %97, label %83, !llvm.loop !28

97:                                               ; preds = %83
  %98 = icmp eq i64 %104, %82
  br i1 %98, label %110, label %99

99:                                               ; preds = %75, %97
  %100 = phi i64 [ 0, %75 ], [ %82, %97 ]
  br label %112

101:                                              ; preds = %73, %101
  %102 = phi i64 [ %104, %101 ], [ 0, %73 ]
  %103 = phi i32 [ %108, %101 ], [ %1, %73 ]
  %104 = add nuw i64 %102, 1
  %105 = getelementptr inbounds nuw [4 x i8], ptr %9, i64 %102
  store i32 %103, ptr %105, align 4, !tbaa !12
  %106 = sext i32 %103 to i64
  %107 = getelementptr inbounds [4 x i8], ptr %6, i64 %106
  %108 = load i32, ptr %107, align 4, !tbaa !12
  %109 = icmp eq i32 %108, -1
  br i1 %109, label %75, label %101, !llvm.loop !31

110:                                              ; preds = %112, %97, %73
  %111 = phi i32 [ 0, %73 ], [ %76, %97 ], [ %76, %112 ]
  store i32 %111, ptr %4, align 4, !tbaa !12
  call void @llvm.lifetime.end.p0(ptr nonnull %9) #7
  br label %120

112:                                              ; preds = %99, %112
  %113 = phi i64 [ %118, %112 ], [ %100, %99 ]
  %114 = xor i64 %113, -1
  %115 = getelementptr [4 x i8], ptr %79, i64 %114
  %116 = load i32, ptr %115, align 4, !tbaa !12
  %117 = getelementptr inbounds nuw [4 x i8], ptr %3, i64 %113
  store i32 %116, ptr %117, align 4, !tbaa !12
  %118 = add nuw nsw i64 %113, 1
  %119 = icmp eq i64 %113, %102
  br i1 %119, label %110, label %112, !llvm.loop !32

120:                                              ; preds = %16, %110
  %121 = phi i32 [ 1, %110 ], [ 0, %16 ]
  call void @llvm.lifetime.end.p0(ptr nonnull %7) #7
  call void @llvm.lifetime.end.p0(ptr nonnull %6) #7
  ret i32 %121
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

; Function Attrs: nofree nounwind
declare noundef i32 @puts(ptr noundef readonly captures(none)) local_unnamed_addr #5

; Function Attrs: nofree nounwind
declare noundef i64 @fwrite(ptr noundef readonly captures(none), i64 noundef, i64 noundef, ptr noundef captures(none)) local_unnamed_addr #5

attributes #0 = { nofree nounwind sspstrong uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #3 = { nofree norecurse nosync nounwind sspstrong memory(read, argmem: write, inaccessiblemem: none, target_mem: none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nofree nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nofree nounwind }
attributes #6 = { nounwind willreturn memory(read) }
attributes #7 = { nounwind }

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
!23 = distinct !{!23, !17}
!24 = distinct !{!24, !17}
!25 = distinct !{!25, !17}
!26 = distinct !{!26, !17}
!27 = distinct !{!27, !17}
!28 = distinct !{!28, !17, !29, !30}
!29 = !{!"llvm.loop.isvectorized", i32 1}
!30 = !{!"llvm.loop.unroll.runtime.disable"}
!31 = distinct !{!31, !17}
!32 = distinct !{!32, !17, !30, !29}
