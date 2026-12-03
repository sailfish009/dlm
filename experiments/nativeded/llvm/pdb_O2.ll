; ModuleID = 'src/pdb.c'
source_filename = "src/pdb.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@.str = private unnamed_addr constant [7 x i8] c"--emit\00", align 1
@inject_bad = internal unnamed_addr global i1 false, align 4
@rs = internal unnamed_addr global i64 88172645463325252, align 8
@.str.1 = private unnamed_addr constant [2 x i8] c"w\00", align 1
@.str.2 = private unnamed_addr constant [78 x i8] c";; \EC\9E\90\EB\8F\99 \EC\83\9D\EC\84\B1: pdb.c --emit (breakout)\0A(define pd-n %d)\0A(define pd-R (list\00", align 1
@.str.3 = private unnamed_addr constant [4 x i8] c" %u\00", align 1
@R = internal unnamed_addr global [16 x i32] zeroinitializer, align 16
@.str.4 = private unnamed_addr constant [24 x i8] c"))\0A(define pd-pos (list\00", align 1
@pos = internal unnamed_addr global [16 x [16 x i32]] zeroinitializer, align 16
@.str.5 = private unnamed_addr constant [14 x i8] c" (list %d %d)\00", align 1
@.str.6 = private unnamed_addr constant [24 x i8] c"))\0A(define pd-neg (list\00", align 1
@neg = internal unnamed_addr global [16 x [16 x i32]] zeroinitializer, align 16
@.str.7 = private unnamed_addr constant [4 x i8] c"))\0A\00", align 1
@.str.8 = private unnamed_addr constant [27 x i8] c"PDB-EMIT steps=%d viol=%d\0A\00", align 1
@.str.9 = private unnamed_addr constant [74 x i8] c"PDB sat A(no-weights) viol=%d steps=%d | B(breakout=\CE\BB) viol=%d steps=%d\0A\00", align 1
@.str.10 = private unnamed_addr constant [56 x i8] c"PDB infeasible A viol=%d steps=%d | B viol=%d steps=%d\0A\00", align 1
@.str.12 = private unnamed_addr constant [11 x i8] c"PDB-C-PASS\00", align 1
@.str.13 = private unnamed_addr constant [14 x i8] c"PDB-C-PARTIAL\00", align 1
@W = internal unnamed_addr global [4352 x double] zeroinitializer, align 16

; Function Attrs: nofree nounwind sspstrong uwtable
define dso_local noundef i32 @main(i32 noundef %0, ptr nofree noundef readonly captures(none) %1) local_unnamed_addr #0 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = icmp sgt i32 %0, 2
  br i1 %8, label %9, label %293

9:                                                ; preds = %2
  %10 = getelementptr inbounds nuw i8, ptr %1, i64 8
  %11 = load ptr, ptr %10, align 8, !tbaa !9
  %12 = tail call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %11, ptr noundef nonnull dereferenceable(7) @.str) #9
  %13 = icmp eq i32 %12, 0
  br i1 %13, label %14, label %293

14:                                               ; preds = %9
  store i1 false, ptr @inject_bad, align 4
  store i64 88172645463325252, ptr @rs, align 8, !tbaa !12
  tail call fastcc void @build_obs()
  call void @llvm.lifetime.start.p0(ptr nonnull %3) #10
  store i32 0, ptr %3, align 4, !tbaa !14
  %15 = call fastcc i32 @run(i32 noundef 1, ptr noundef %3)
  %16 = getelementptr inbounds nuw i8, ptr %1, i64 16
  %17 = load ptr, ptr %16, align 8, !tbaa !9
  %18 = tail call noalias ptr @fopen(ptr noundef %17, ptr noundef nonnull @.str.1)
  %19 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %18, ptr noundef nonnull @.str.2, i32 noundef 16) #10
  %20 = load i32, ptr @R, align 16, !tbaa !14
  %21 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %18, ptr noundef nonnull @.str.3, i32 noundef %20) #10
  %22 = load i32, ptr getelementptr inbounds nuw (i8, ptr @R, i64 4), align 4, !tbaa !14
  %23 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %18, ptr noundef nonnull @.str.3, i32 noundef %22) #10
  %24 = load i32, ptr getelementptr inbounds nuw (i8, ptr @R, i64 8), align 8, !tbaa !14
  %25 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %18, ptr noundef nonnull @.str.3, i32 noundef %24) #10
  %26 = load i32, ptr getelementptr inbounds nuw (i8, ptr @R, i64 12), align 4, !tbaa !14
  %27 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %18, ptr noundef nonnull @.str.3, i32 noundef %26) #10
  %28 = load i32, ptr getelementptr inbounds nuw (i8, ptr @R, i64 16), align 16, !tbaa !14
  %29 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %18, ptr noundef nonnull @.str.3, i32 noundef %28) #10
  %30 = load i32, ptr getelementptr inbounds nuw (i8, ptr @R, i64 20), align 4, !tbaa !14
  %31 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %18, ptr noundef nonnull @.str.3, i32 noundef %30) #10
  %32 = load i32, ptr getelementptr inbounds nuw (i8, ptr @R, i64 24), align 8, !tbaa !14
  %33 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %18, ptr noundef nonnull @.str.3, i32 noundef %32) #10
  %34 = load i32, ptr getelementptr inbounds nuw (i8, ptr @R, i64 28), align 4, !tbaa !14
  %35 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %18, ptr noundef nonnull @.str.3, i32 noundef %34) #10
  %36 = load i32, ptr getelementptr inbounds nuw (i8, ptr @R, i64 32), align 16, !tbaa !14
  %37 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %18, ptr noundef nonnull @.str.3, i32 noundef %36) #10
  %38 = load i32, ptr getelementptr inbounds nuw (i8, ptr @R, i64 36), align 4, !tbaa !14
  %39 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %18, ptr noundef nonnull @.str.3, i32 noundef %38) #10
  %40 = load i32, ptr getelementptr inbounds nuw (i8, ptr @R, i64 40), align 8, !tbaa !14
  %41 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %18, ptr noundef nonnull @.str.3, i32 noundef %40) #10
  %42 = load i32, ptr getelementptr inbounds nuw (i8, ptr @R, i64 44), align 4, !tbaa !14
  %43 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %18, ptr noundef nonnull @.str.3, i32 noundef %42) #10
  %44 = load i32, ptr getelementptr inbounds nuw (i8, ptr @R, i64 48), align 16, !tbaa !14
  %45 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %18, ptr noundef nonnull @.str.3, i32 noundef %44) #10
  %46 = load i32, ptr getelementptr inbounds nuw (i8, ptr @R, i64 52), align 4, !tbaa !14
  %47 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %18, ptr noundef nonnull @.str.3, i32 noundef %46) #10
  %48 = load i32, ptr getelementptr inbounds nuw (i8, ptr @R, i64 56), align 8, !tbaa !14
  %49 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %18, ptr noundef nonnull @.str.3, i32 noundef %48) #10
  %50 = load i32, ptr getelementptr inbounds nuw (i8, ptr @R, i64 60), align 4, !tbaa !14
  %51 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %18, ptr noundef nonnull @.str.3, i32 noundef %50) #10
  %52 = tail call i64 @fwrite(ptr nonnull @.str.4, i64 23, i64 1, ptr %18)
  br label %53

53:                                               ; preds = %14, %168
  %54 = phi i64 [ 0, %14 ], [ %169, %168 ]
  %55 = getelementptr inbounds nuw [64 x i8], ptr @pos, i64 %54
  %56 = load i32, ptr %55, align 16, !tbaa !14
  %57 = icmp eq i32 %56, 0
  br i1 %57, label %63, label %60

58:                                               ; preds = %168
  %59 = tail call i64 @fwrite(ptr nonnull @.str.6, i64 23, i64 1, ptr %18)
  br label %171

60:                                               ; preds = %53
  %61 = trunc nuw nsw i64 %54 to i32
  %62 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %18, ptr noundef nonnull @.str.5, i32 noundef %61, i32 noundef 0) #10
  br label %63

63:                                               ; preds = %53, %60
  %64 = getelementptr inbounds nuw i8, ptr %55, i64 4
  %65 = load i32, ptr %64, align 4, !tbaa !14
  %66 = icmp eq i32 %65, 0
  br i1 %66, label %70, label %67

67:                                               ; preds = %63
  %68 = trunc nuw nsw i64 %54 to i32
  %69 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %18, ptr noundef nonnull @.str.5, i32 noundef %68, i32 noundef 1) #10
  br label %70

70:                                               ; preds = %67, %63
  %71 = getelementptr inbounds nuw i8, ptr %55, i64 8
  %72 = load i32, ptr %71, align 8, !tbaa !14
  %73 = icmp eq i32 %72, 0
  br i1 %73, label %77, label %74

74:                                               ; preds = %70
  %75 = trunc nuw nsw i64 %54 to i32
  %76 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %18, ptr noundef nonnull @.str.5, i32 noundef %75, i32 noundef 2) #10
  br label %77

77:                                               ; preds = %74, %70
  %78 = getelementptr inbounds nuw i8, ptr %55, i64 12
  %79 = load i32, ptr %78, align 4, !tbaa !14
  %80 = icmp eq i32 %79, 0
  br i1 %80, label %84, label %81

81:                                               ; preds = %77
  %82 = trunc nuw nsw i64 %54 to i32
  %83 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %18, ptr noundef nonnull @.str.5, i32 noundef %82, i32 noundef 3) #10
  br label %84

84:                                               ; preds = %81, %77
  %85 = getelementptr inbounds nuw i8, ptr %55, i64 16
  %86 = load i32, ptr %85, align 16, !tbaa !14
  %87 = icmp eq i32 %86, 0
  br i1 %87, label %91, label %88

88:                                               ; preds = %84
  %89 = trunc nuw nsw i64 %54 to i32
  %90 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %18, ptr noundef nonnull @.str.5, i32 noundef %89, i32 noundef 4) #10
  br label %91

91:                                               ; preds = %88, %84
  %92 = getelementptr inbounds nuw i8, ptr %55, i64 20
  %93 = load i32, ptr %92, align 4, !tbaa !14
  %94 = icmp eq i32 %93, 0
  br i1 %94, label %98, label %95

95:                                               ; preds = %91
  %96 = trunc nuw nsw i64 %54 to i32
  %97 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %18, ptr noundef nonnull @.str.5, i32 noundef %96, i32 noundef 5) #10
  br label %98

98:                                               ; preds = %95, %91
  %99 = getelementptr inbounds nuw i8, ptr %55, i64 24
  %100 = load i32, ptr %99, align 8, !tbaa !14
  %101 = icmp eq i32 %100, 0
  br i1 %101, label %105, label %102

102:                                              ; preds = %98
  %103 = trunc nuw nsw i64 %54 to i32
  %104 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %18, ptr noundef nonnull @.str.5, i32 noundef %103, i32 noundef 6) #10
  br label %105

105:                                              ; preds = %102, %98
  %106 = getelementptr inbounds nuw i8, ptr %55, i64 28
  %107 = load i32, ptr %106, align 4, !tbaa !14
  %108 = icmp eq i32 %107, 0
  br i1 %108, label %112, label %109

109:                                              ; preds = %105
  %110 = trunc nuw nsw i64 %54 to i32
  %111 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %18, ptr noundef nonnull @.str.5, i32 noundef %110, i32 noundef 7) #10
  br label %112

112:                                              ; preds = %109, %105
  %113 = getelementptr inbounds nuw i8, ptr %55, i64 32
  %114 = load i32, ptr %113, align 16, !tbaa !14
  %115 = icmp eq i32 %114, 0
  br i1 %115, label %119, label %116

116:                                              ; preds = %112
  %117 = trunc nuw nsw i64 %54 to i32
  %118 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %18, ptr noundef nonnull @.str.5, i32 noundef %117, i32 noundef 8) #10
  br label %119

119:                                              ; preds = %116, %112
  %120 = getelementptr inbounds nuw i8, ptr %55, i64 36
  %121 = load i32, ptr %120, align 4, !tbaa !14
  %122 = icmp eq i32 %121, 0
  br i1 %122, label %126, label %123

123:                                              ; preds = %119
  %124 = trunc nuw nsw i64 %54 to i32
  %125 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %18, ptr noundef nonnull @.str.5, i32 noundef %124, i32 noundef 9) #10
  br label %126

126:                                              ; preds = %123, %119
  %127 = getelementptr inbounds nuw i8, ptr %55, i64 40
  %128 = load i32, ptr %127, align 8, !tbaa !14
  %129 = icmp eq i32 %128, 0
  br i1 %129, label %133, label %130

130:                                              ; preds = %126
  %131 = trunc nuw nsw i64 %54 to i32
  %132 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %18, ptr noundef nonnull @.str.5, i32 noundef %131, i32 noundef 10) #10
  br label %133

133:                                              ; preds = %130, %126
  %134 = getelementptr inbounds nuw i8, ptr %55, i64 44
  %135 = load i32, ptr %134, align 4, !tbaa !14
  %136 = icmp eq i32 %135, 0
  br i1 %136, label %140, label %137

137:                                              ; preds = %133
  %138 = trunc nuw nsw i64 %54 to i32
  %139 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %18, ptr noundef nonnull @.str.5, i32 noundef %138, i32 noundef 11) #10
  br label %140

140:                                              ; preds = %137, %133
  %141 = getelementptr inbounds nuw i8, ptr %55, i64 48
  %142 = load i32, ptr %141, align 16, !tbaa !14
  %143 = icmp eq i32 %142, 0
  br i1 %143, label %147, label %144

144:                                              ; preds = %140
  %145 = trunc nuw nsw i64 %54 to i32
  %146 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %18, ptr noundef nonnull @.str.5, i32 noundef %145, i32 noundef 12) #10
  br label %147

147:                                              ; preds = %144, %140
  %148 = getelementptr inbounds nuw i8, ptr %55, i64 52
  %149 = load i32, ptr %148, align 4, !tbaa !14
  %150 = icmp eq i32 %149, 0
  br i1 %150, label %154, label %151

151:                                              ; preds = %147
  %152 = trunc nuw nsw i64 %54 to i32
  %153 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %18, ptr noundef nonnull @.str.5, i32 noundef %152, i32 noundef 13) #10
  br label %154

154:                                              ; preds = %151, %147
  %155 = getelementptr inbounds nuw i8, ptr %55, i64 56
  %156 = load i32, ptr %155, align 8, !tbaa !14
  %157 = icmp eq i32 %156, 0
  br i1 %157, label %161, label %158

158:                                              ; preds = %154
  %159 = trunc nuw nsw i64 %54 to i32
  %160 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %18, ptr noundef nonnull @.str.5, i32 noundef %159, i32 noundef 14) #10
  br label %161

161:                                              ; preds = %158, %154
  %162 = getelementptr inbounds nuw i8, ptr %55, i64 60
  %163 = load i32, ptr %162, align 4, !tbaa !14
  %164 = icmp eq i32 %163, 0
  br i1 %164, label %168, label %165

165:                                              ; preds = %161
  %166 = trunc nuw nsw i64 %54 to i32
  %167 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %18, ptr noundef nonnull @.str.5, i32 noundef %166, i32 noundef 15) #10
  br label %168

168:                                              ; preds = %165, %161
  %169 = add nuw nsw i64 %54, 1
  %170 = icmp eq i64 %169, 16
  br i1 %170, label %58, label %53, !llvm.loop !15

171:                                              ; preds = %58, %290
  %172 = phi i64 [ 0, %58 ], [ %291, %290 ]
  %173 = getelementptr inbounds nuw [64 x i8], ptr @neg, i64 %172
  %174 = load i32, ptr %173, align 16, !tbaa !14
  %175 = icmp eq i32 %174, 0
  br i1 %175, label %185, label %182

176:                                              ; preds = %290
  %177 = tail call i64 @fwrite(ptr nonnull @.str.7, i64 3, i64 1, ptr %18)
  %178 = tail call i32 @fclose(ptr noundef %18)
  %179 = load i32, ptr %3, align 4, !tbaa !14
  %180 = tail call fastcc i32 @viol()
  %181 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.8, i32 noundef %179, i32 noundef %180)
  call void @llvm.lifetime.end.p0(ptr nonnull %3) #10
  br label %312

182:                                              ; preds = %171
  %183 = trunc nuw nsw i64 %172 to i32
  %184 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %18, ptr noundef nonnull @.str.5, i32 noundef %183, i32 noundef 0) #10
  br label %185

185:                                              ; preds = %171, %182
  %186 = getelementptr inbounds nuw i8, ptr %173, i64 4
  %187 = load i32, ptr %186, align 4, !tbaa !14
  %188 = icmp eq i32 %187, 0
  br i1 %188, label %192, label %189

189:                                              ; preds = %185
  %190 = trunc nuw nsw i64 %172 to i32
  %191 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %18, ptr noundef nonnull @.str.5, i32 noundef %190, i32 noundef 1) #10
  br label %192

192:                                              ; preds = %189, %185
  %193 = getelementptr inbounds nuw i8, ptr %173, i64 8
  %194 = load i32, ptr %193, align 8, !tbaa !14
  %195 = icmp eq i32 %194, 0
  br i1 %195, label %199, label %196

196:                                              ; preds = %192
  %197 = trunc nuw nsw i64 %172 to i32
  %198 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %18, ptr noundef nonnull @.str.5, i32 noundef %197, i32 noundef 2) #10
  br label %199

199:                                              ; preds = %196, %192
  %200 = getelementptr inbounds nuw i8, ptr %173, i64 12
  %201 = load i32, ptr %200, align 4, !tbaa !14
  %202 = icmp eq i32 %201, 0
  br i1 %202, label %206, label %203

203:                                              ; preds = %199
  %204 = trunc nuw nsw i64 %172 to i32
  %205 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %18, ptr noundef nonnull @.str.5, i32 noundef %204, i32 noundef 3) #10
  br label %206

206:                                              ; preds = %203, %199
  %207 = getelementptr inbounds nuw i8, ptr %173, i64 16
  %208 = load i32, ptr %207, align 16, !tbaa !14
  %209 = icmp eq i32 %208, 0
  br i1 %209, label %213, label %210

210:                                              ; preds = %206
  %211 = trunc nuw nsw i64 %172 to i32
  %212 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %18, ptr noundef nonnull @.str.5, i32 noundef %211, i32 noundef 4) #10
  br label %213

213:                                              ; preds = %210, %206
  %214 = getelementptr inbounds nuw i8, ptr %173, i64 20
  %215 = load i32, ptr %214, align 4, !tbaa !14
  %216 = icmp eq i32 %215, 0
  br i1 %216, label %220, label %217

217:                                              ; preds = %213
  %218 = trunc nuw nsw i64 %172 to i32
  %219 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %18, ptr noundef nonnull @.str.5, i32 noundef %218, i32 noundef 5) #10
  br label %220

220:                                              ; preds = %217, %213
  %221 = getelementptr inbounds nuw i8, ptr %173, i64 24
  %222 = load i32, ptr %221, align 8, !tbaa !14
  %223 = icmp eq i32 %222, 0
  br i1 %223, label %227, label %224

224:                                              ; preds = %220
  %225 = trunc nuw nsw i64 %172 to i32
  %226 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %18, ptr noundef nonnull @.str.5, i32 noundef %225, i32 noundef 6) #10
  br label %227

227:                                              ; preds = %224, %220
  %228 = getelementptr inbounds nuw i8, ptr %173, i64 28
  %229 = load i32, ptr %228, align 4, !tbaa !14
  %230 = icmp eq i32 %229, 0
  br i1 %230, label %234, label %231

231:                                              ; preds = %227
  %232 = trunc nuw nsw i64 %172 to i32
  %233 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %18, ptr noundef nonnull @.str.5, i32 noundef %232, i32 noundef 7) #10
  br label %234

234:                                              ; preds = %231, %227
  %235 = getelementptr inbounds nuw i8, ptr %173, i64 32
  %236 = load i32, ptr %235, align 16, !tbaa !14
  %237 = icmp eq i32 %236, 0
  br i1 %237, label %241, label %238

238:                                              ; preds = %234
  %239 = trunc nuw nsw i64 %172 to i32
  %240 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %18, ptr noundef nonnull @.str.5, i32 noundef %239, i32 noundef 8) #10
  br label %241

241:                                              ; preds = %238, %234
  %242 = getelementptr inbounds nuw i8, ptr %173, i64 36
  %243 = load i32, ptr %242, align 4, !tbaa !14
  %244 = icmp eq i32 %243, 0
  br i1 %244, label %248, label %245

245:                                              ; preds = %241
  %246 = trunc nuw nsw i64 %172 to i32
  %247 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %18, ptr noundef nonnull @.str.5, i32 noundef %246, i32 noundef 9) #10
  br label %248

248:                                              ; preds = %245, %241
  %249 = getelementptr inbounds nuw i8, ptr %173, i64 40
  %250 = load i32, ptr %249, align 8, !tbaa !14
  %251 = icmp eq i32 %250, 0
  br i1 %251, label %255, label %252

252:                                              ; preds = %248
  %253 = trunc nuw nsw i64 %172 to i32
  %254 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %18, ptr noundef nonnull @.str.5, i32 noundef %253, i32 noundef 10) #10
  br label %255

255:                                              ; preds = %252, %248
  %256 = getelementptr inbounds nuw i8, ptr %173, i64 44
  %257 = load i32, ptr %256, align 4, !tbaa !14
  %258 = icmp eq i32 %257, 0
  br i1 %258, label %262, label %259

259:                                              ; preds = %255
  %260 = trunc nuw nsw i64 %172 to i32
  %261 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %18, ptr noundef nonnull @.str.5, i32 noundef %260, i32 noundef 11) #10
  br label %262

262:                                              ; preds = %259, %255
  %263 = getelementptr inbounds nuw i8, ptr %173, i64 48
  %264 = load i32, ptr %263, align 16, !tbaa !14
  %265 = icmp eq i32 %264, 0
  br i1 %265, label %269, label %266

266:                                              ; preds = %262
  %267 = trunc nuw nsw i64 %172 to i32
  %268 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %18, ptr noundef nonnull @.str.5, i32 noundef %267, i32 noundef 12) #10
  br label %269

269:                                              ; preds = %266, %262
  %270 = getelementptr inbounds nuw i8, ptr %173, i64 52
  %271 = load i32, ptr %270, align 4, !tbaa !14
  %272 = icmp eq i32 %271, 0
  br i1 %272, label %276, label %273

273:                                              ; preds = %269
  %274 = trunc nuw nsw i64 %172 to i32
  %275 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %18, ptr noundef nonnull @.str.5, i32 noundef %274, i32 noundef 13) #10
  br label %276

276:                                              ; preds = %273, %269
  %277 = getelementptr inbounds nuw i8, ptr %173, i64 56
  %278 = load i32, ptr %277, align 8, !tbaa !14
  %279 = icmp eq i32 %278, 0
  br i1 %279, label %283, label %280

280:                                              ; preds = %276
  %281 = trunc nuw nsw i64 %172 to i32
  %282 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %18, ptr noundef nonnull @.str.5, i32 noundef %281, i32 noundef 14) #10
  br label %283

283:                                              ; preds = %280, %276
  %284 = getelementptr inbounds nuw i8, ptr %173, i64 60
  %285 = load i32, ptr %284, align 4, !tbaa !14
  %286 = icmp eq i32 %285, 0
  br i1 %286, label %290, label %287

287:                                              ; preds = %283
  %288 = trunc nuw nsw i64 %172 to i32
  %289 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef %18, ptr noundef nonnull @.str.5, i32 noundef %288, i32 noundef 15) #10
  br label %290

290:                                              ; preds = %287, %283
  %291 = add nuw nsw i64 %172, 1
  %292 = icmp eq i64 %291, 16
  br i1 %292, label %176, label %171, !llvm.loop !17

293:                                              ; preds = %9, %2
  call void @llvm.lifetime.start.p0(ptr nonnull %4) #10
  call void @llvm.lifetime.start.p0(ptr nonnull %5) #10
  store i1 false, ptr @inject_bad, align 4
  store i64 88172645463325252, ptr @rs, align 8, !tbaa !12
  tail call fastcc void @build_obs()
  call void @llvm.lifetime.start.p0(ptr nonnull %6) #10
  call void @llvm.lifetime.start.p0(ptr nonnull %7) #10
  store i64 88172645463325252, ptr @rs, align 8, !tbaa !12
  %294 = call fastcc i32 @run(i32 noundef 0, ptr noundef %6)
  store i64 88172645463325252, ptr @rs, align 8, !tbaa !12
  %295 = call fastcc i32 @run(i32 noundef 1, ptr noundef %7)
  %296 = load i32, ptr %6, align 4, !tbaa !14
  %297 = load i32, ptr %7, align 4, !tbaa !14
  %298 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.9, i32 noundef %294, i32 noundef %296, i32 noundef %295, i32 noundef %297)
  store i1 true, ptr @inject_bad, align 4
  store i64 88172645463325252, ptr @rs, align 8, !tbaa !12
  tail call fastcc void @build_obs()
  store i64 88172645463325252, ptr @rs, align 8, !tbaa !12
  %299 = call fastcc i32 @run(i32 noundef 0, ptr noundef %4)
  store i64 88172645463325252, ptr @rs, align 8, !tbaa !12
  %300 = call fastcc i32 @run(i32 noundef 1, ptr noundef %5)
  %301 = load i32, ptr %4, align 4, !tbaa !14
  %302 = load i32, ptr %5, align 4, !tbaa !14
  %303 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.10, i32 noundef %299, i32 noundef %301, i32 noundef %300, i32 noundef %302)
  %304 = icmp eq i32 %295, 0
  %305 = shl nsw i32 %297, 1
  %306 = icmp slt i32 %305, %296
  %307 = select i1 %304, i1 %306, i1 false
  %308 = icmp slt i32 %300, %299
  %309 = select i1 %307, i1 %308, i1 false
  %310 = select i1 %309, ptr @.str.12, ptr @.str.13
  %311 = tail call i32 @puts(ptr nonnull dereferenceable(1) %310)
  call void @llvm.lifetime.end.p0(ptr nonnull %7) #10
  call void @llvm.lifetime.end.p0(ptr nonnull %6) #10
  call void @llvm.lifetime.end.p0(ptr nonnull %5) #10
  call void @llvm.lifetime.end.p0(ptr nonnull %4) #10
  br label %312

312:                                              ; preds = %293, %176
  ret i32 0
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read)
declare i32 @strcmp(ptr noundef captures(none), ptr noundef captures(none)) local_unnamed_addr #1

; Function Attrs: nofree norecurse nosync nounwind sspstrong memory(readwrite, argmem: none, inaccessiblemem: none, target_mem: none) uwtable
define internal fastcc void @build_obs() unnamed_addr #2 {
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(64) @R, i8 0, i64 64, i1 false), !tbaa !14
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(1024) @pos, i8 0, i64 1024, i1 false)
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(1024) @neg, i8 0, i64 1024, i1 false)
  br label %3

1:                                                ; preds = %21, %3
  %2 = icmp eq i64 %5, 16
  br i1 %2, label %24, label %3, !llvm.loop !18

3:                                                ; preds = %0, %1
  %4 = phi i64 [ 0, %0 ], [ %5, %1 ]
  %5 = add nuw nsw i64 %4, 1
  %6 = icmp samesign ult i64 %4, 15
  br i1 %6, label %7, label %1

7:                                                ; preds = %3
  %8 = getelementptr inbounds nuw [4 x i8], ptr @R, i64 %4
  %9 = trunc nuw nsw i64 %5 to i32
  %10 = trunc nuw i64 %4 to i32
  %11 = mul nuw i32 %10, 3
  br label %12

12:                                               ; preds = %7, %21
  %13 = phi i32 [ %9, %7 ], [ %22, %21 ]
  %14 = add nuw nsw i32 %13, %11
  %15 = urem i32 %14, 5
  %16 = icmp samesign ult i32 %15, 2
  br i1 %16, label %17, label %21

17:                                               ; preds = %12
  %18 = shl nuw nsw i32 1, %13
  %19 = load i32, ptr %8, align 4, !tbaa !14
  %20 = or i32 %19, %18
  store i32 %20, ptr %8, align 4, !tbaa !14
  br label %21

21:                                               ; preds = %12, %17
  %22 = add nuw nsw i32 %13, 1
  %23 = icmp eq i32 %22, 16
  br i1 %23, label %1, label %12, !llvm.loop !19

24:                                               ; preds = %1, %30
  %25 = phi i32 [ %31, %30 ], [ 0, %1 ]
  br label %26

26:                                               ; preds = %24, %33
  %27 = phi i64 [ 0, %24 ], [ %34, %33 ]
  %28 = getelementptr inbounds nuw [4 x i8], ptr @R, i64 %27
  %29 = load i32, ptr %28, align 4, !tbaa !14
  br label %36

30:                                               ; preds = %33
  %31 = add nuw nsw i32 %25, 1
  %32 = icmp eq i32 %31, 16
  br i1 %32, label %70, label %24, !llvm.loop !20

33:                                               ; preds = %66
  %34 = add nuw nsw i64 %27, 1
  %35 = icmp eq i64 %34, 16
  br i1 %35, label %30, label %26, !llvm.loop !21

36:                                               ; preds = %26, %66
  %37 = phi i64 [ 0, %26 ], [ %68, %66 ]
  %38 = phi i32 [ %29, %26 ], [ %67, %66 ]
  %39 = trunc nuw nsw i64 %37 to i32
  %40 = shl nuw nsw i32 1, %39
  %41 = and i32 %38, %40
  %42 = icmp eq i32 %41, 0
  br i1 %42, label %66, label %43

43:                                               ; preds = %36
  %44 = getelementptr inbounds nuw [4 x i8], ptr @R, i64 %37
  br label %45

45:                                               ; preds = %62, %43
  %46 = phi i32 [ %38, %43 ], [ %63, %62 ]
  %47 = phi i32 [ 0, %43 ], [ %64, %62 ]
  %48 = load i32, ptr %44, align 4, !tbaa !14
  %49 = shl nuw nsw i32 1, %47
  %50 = and i32 %48, %49
  %51 = icmp eq i32 %50, 0
  br i1 %51, label %54, label %52

52:                                               ; preds = %45
  %53 = or i32 %46, %49
  store i32 %53, ptr %28, align 4, !tbaa !14
  br label %54

54:                                               ; preds = %45, %52
  %55 = phi i32 [ %46, %45 ], [ %53, %52 ]
  %56 = load i32, ptr %44, align 4, !tbaa !14
  %57 = shl nuw nsw i32 2, %47
  %58 = and i32 %56, %57
  %59 = icmp eq i32 %58, 0
  br i1 %59, label %62, label %60

60:                                               ; preds = %54
  %61 = or i32 %55, %57
  store i32 %61, ptr %28, align 4, !tbaa !14
  br label %62

62:                                               ; preds = %60, %54
  %63 = phi i32 [ %55, %54 ], [ %61, %60 ]
  %64 = add nuw nsw i32 %47, 2
  %65 = icmp eq i32 %64, 16
  br i1 %65, label %66, label %45, !llvm.loop !22

66:                                               ; preds = %62, %36
  %67 = phi i32 [ %38, %36 ], [ %63, %62 ]
  %68 = add nuw nsw i64 %37, 1
  %69 = icmp eq i64 %68, 16
  br i1 %69, label %33, label %36, !llvm.loop !23

70:                                               ; preds = %30, %75
  %71 = phi i64 [ %76, %75 ], [ 0, %30 ]
  %72 = phi i32 [ %93, %75 ], [ 0, %30 ]
  %73 = getelementptr inbounds nuw [4 x i8], ptr @R, i64 %71
  %74 = getelementptr inbounds nuw [64 x i8], ptr @pos, i64 %71
  br label %79

75:                                               ; preds = %92
  %76 = add nuw nsw i64 %71, 1
  %77 = icmp samesign ult i64 %71, 15
  %78 = select i1 %77, i1 %96, i1 false
  br i1 %78, label %70, label %98, !llvm.loop !24

79:                                               ; preds = %70, %92
  %80 = phi i64 [ 0, %70 ], [ %94, %92 ]
  %81 = phi i32 [ %72, %70 ], [ %93, %92 ]
  %82 = icmp eq i64 %71, %80
  br i1 %82, label %92, label %83

83:                                               ; preds = %79
  %84 = load i32, ptr %73, align 4, !tbaa !14
  %85 = trunc nuw nsw i64 %80 to i32
  %86 = shl nuw nsw i32 1, %85
  %87 = and i32 %84, %86
  %88 = icmp eq i32 %87, 0
  br i1 %88, label %92, label %89

89:                                               ; preds = %83
  %90 = getelementptr inbounds nuw [4 x i8], ptr %74, i64 %80
  store i32 1, ptr %90, align 4, !tbaa !14
  %91 = add nsw i32 %81, 1
  br label %92

92:                                               ; preds = %79, %83, %89
  %93 = phi i32 [ %91, %89 ], [ %81, %83 ], [ %81, %79 ]
  %94 = add nuw nsw i64 %80, 1
  %95 = icmp samesign ult i64 %80, 15
  %96 = icmp slt i32 %93, 20
  %97 = select i1 %95, i1 %96, i1 false
  br i1 %97, label %79, label %75, !llvm.loop !25

98:                                               ; preds = %75, %107
  %99 = phi i64 [ %108, %107 ], [ 0, %75 ]
  %100 = phi i32 [ %130, %107 ], [ 0, %75 ]
  %101 = getelementptr inbounds nuw [4 x i8], ptr @R, i64 %99
  %102 = trunc nuw nsw i64 %99 to i32
  %103 = shl nuw nsw i32 1, %102
  %104 = getelementptr inbounds nuw [64 x i8], ptr @neg, i64 %99
  br label %111

105:                                              ; preds = %107
  %106 = load i1, ptr @inject_bad, align 4
  br i1 %106, label %135, label %136

107:                                              ; preds = %129
  %108 = add nuw nsw i64 %99, 1
  %109 = icmp samesign ult i64 %99, 15
  %110 = select i1 %109, i1 %133, i1 false
  br i1 %110, label %98, label %105, !llvm.loop !26

111:                                              ; preds = %98, %129
  %112 = phi i64 [ 0, %98 ], [ %131, %129 ]
  %113 = phi i32 [ %100, %98 ], [ %130, %129 ]
  %114 = icmp eq i64 %99, %112
  br i1 %114, label %129, label %115

115:                                              ; preds = %111
  %116 = load i32, ptr %101, align 4, !tbaa !14
  %117 = trunc nuw nsw i64 %112 to i32
  %118 = shl nuw nsw i32 1, %117
  %119 = and i32 %116, %118
  %120 = icmp eq i32 %119, 0
  br i1 %120, label %121, label %129

121:                                              ; preds = %115
  %122 = getelementptr inbounds nuw [4 x i8], ptr @R, i64 %112
  %123 = load i32, ptr %122, align 4, !tbaa !14
  %124 = and i32 %123, %103
  %125 = icmp eq i32 %124, 0
  br i1 %125, label %126, label %129

126:                                              ; preds = %121
  %127 = getelementptr inbounds nuw [4 x i8], ptr %104, i64 %112
  store i32 1, ptr %127, align 4, !tbaa !14
  %128 = add nsw i32 %113, 1
  br label %129

129:                                              ; preds = %111, %115, %121, %126
  %130 = phi i32 [ %113, %115 ], [ %113, %121 ], [ %128, %126 ], [ %113, %111 ]
  %131 = add nuw nsw i64 %112, 1
  %132 = icmp samesign ult i64 %112, 15
  %133 = icmp slt i32 %130, 20
  %134 = select i1 %132, i1 %133, i1 false
  br i1 %134, label %111, label %107, !llvm.loop !27

135:                                              ; preds = %105
  store i32 1, ptr getelementptr inbounds nuw (i8, ptr @pos, i64 4), align 4, !tbaa !14
  store i32 1, ptr getelementptr inbounds nuw (i8, ptr @pos, i64 72), align 8, !tbaa !14
  store i32 1, ptr getelementptr inbounds nuw (i8, ptr @neg, i64 8), align 8, !tbaa !14
  br label %136

136:                                              ; preds = %135, %105
  %137 = load i64, ptr @rs, align 8
  br label %138

138:                                              ; preds = %136, %145
  %139 = phi i64 [ 0, %136 ], [ %146, %145 ]
  %140 = phi i32 [ 0, %136 ], [ %193, %145 ]
  %141 = phi i64 [ %137, %136 ], [ %191, %145 ]
  %142 = getelementptr inbounds nuw [64 x i8], ptr @pos, i64 %139
  %143 = getelementptr inbounds nuw [64 x i8], ptr @neg, i64 %139
  br label %149

144:                                              ; preds = %145
  ret void

145:                                              ; preds = %190
  %146 = add nuw nsw i64 %139, 1
  %147 = icmp samesign ult i64 %139, 15
  %148 = select i1 %147, i1 %196, i1 false
  br i1 %148, label %138, label %144, !llvm.loop !28

149:                                              ; preds = %138, %190
  %150 = phi i64 [ 0, %138 ], [ %194, %190 ]
  %151 = phi i64 [ %141, %138 ], [ %191, %190 ]
  %152 = phi i32 [ %140, %138 ], [ %193, %190 ]
  %153 = phi i64 [ %141, %138 ], [ %192, %190 ]
  %154 = getelementptr inbounds nuw [4 x i8], ptr %142, i64 %150
  %155 = load i32, ptr %154, align 4, !tbaa !14
  %156 = icmp eq i32 %155, 0
  br i1 %156, label %171, label %157

157:                                              ; preds = %149
  %158 = shl i64 %153, 13
  %159 = xor i64 %158, %153
  %160 = lshr i64 %159, 7
  %161 = xor i64 %160, %159
  %162 = shl i64 %161, 17
  %163 = xor i64 %162, %161
  store i64 %163, ptr @rs, align 8, !tbaa !12
  %164 = lshr i64 %163, 11
  %165 = uitofp nneg i64 %164 to double
  %166 = fmul nnan double %165, f0x3CA0000000000000
  %167 = fcmp olt double %166, 1.000000e-01
  br i1 %167, label %168, label %171

168:                                              ; preds = %157
  store i32 0, ptr %154, align 4, !tbaa !14
  %169 = getelementptr inbounds nuw [4 x i8], ptr %143, i64 %150
  store i32 1, ptr %169, align 4, !tbaa !14
  %170 = add nsw i32 %152, 1
  br label %190

171:                                              ; preds = %157, %149
  %172 = phi i64 [ %163, %157 ], [ %151, %149 ]
  %173 = phi i64 [ %163, %157 ], [ %153, %149 ]
  %174 = getelementptr inbounds nuw [4 x i8], ptr %143, i64 %150
  %175 = load i32, ptr %174, align 4, !tbaa !14
  %176 = icmp eq i32 %175, 0
  br i1 %176, label %190, label %177

177:                                              ; preds = %171
  %178 = shl i64 %173, 13
  %179 = xor i64 %178, %173
  %180 = lshr i64 %179, 7
  %181 = xor i64 %180, %179
  %182 = shl i64 %181, 17
  %183 = xor i64 %182, %181
  store i64 %183, ptr @rs, align 8, !tbaa !12
  %184 = lshr i64 %183, 11
  %185 = uitofp nneg i64 %184 to double
  %186 = fmul nnan double %185, f0x3CA0000000000000
  %187 = fcmp olt double %186, 1.000000e-01
  br i1 %187, label %188, label %190

188:                                              ; preds = %177
  store i32 0, ptr %174, align 4, !tbaa !14
  store i32 1, ptr %154, align 4, !tbaa !14
  %189 = add nsw i32 %152, 1
  br label %190

190:                                              ; preds = %168, %188, %177, %171
  %191 = phi i64 [ %163, %168 ], [ %183, %188 ], [ %183, %177 ], [ %172, %171 ]
  %192 = phi i64 [ %163, %168 ], [ %183, %188 ], [ %183, %177 ], [ %173, %171 ]
  %193 = phi i32 [ %170, %168 ], [ %189, %188 ], [ %152, %177 ], [ %152, %171 ]
  %194 = add nuw nsw i64 %150, 1
  %195 = icmp samesign ult i64 %150, 15
  %196 = icmp slt i32 %193, 4
  %197 = select i1 %195, i1 %196, i1 false
  br i1 %197, label %149, label %145, !llvm.loop !29
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #3

; Function Attrs: nofree norecurse nosync nounwind sspstrong memory(readwrite, inaccessiblemem: none, target_mem: none) uwtable
define internal fastcc i32 @run(i32 noundef range(i32 0, 2) %0, ptr nofree noundef nonnull writeonly captures(none) %1) unnamed_addr #4 {
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(64) @R, i8 0, i64 64, i1 false), !tbaa !14
  %3 = load i64, ptr @rs, align 8, !tbaa !12
  br label %4

4:                                                ; preds = %24, %2
  %5 = phi i64 [ 0, %2 ], [ %25, %24 ]
  %6 = phi i64 [ %3, %2 ], [ %35, %24 ]
  %7 = getelementptr inbounds nuw [4 x i8], ptr @R, i64 %5
  br label %27

8:                                                ; preds = %24
  store i64 %35, ptr @rs, align 8, !tbaa !12
  br label %9

9:                                                ; preds = %9, %8
  %10 = phi i64 [ 0, %8 ], [ %22, %9 ]
  %11 = getelementptr inbounds nuw [8 x i8], ptr @W, i64 %10
  %12 = getelementptr inbounds nuw i8, ptr %11, i64 16
  store <2 x double> splat (double 1.000000e+00), ptr %11, align 16, !tbaa !30
  store <2 x double> splat (double 1.000000e+00), ptr %12, align 16, !tbaa !30
  %13 = getelementptr inbounds nuw [8 x i8], ptr @W, i64 %10
  %14 = getelementptr inbounds nuw i8, ptr %13, i64 32
  %15 = getelementptr inbounds nuw i8, ptr %13, i64 48
  store <2 x double> splat (double 1.000000e+00), ptr %14, align 16, !tbaa !30
  store <2 x double> splat (double 1.000000e+00), ptr %15, align 16, !tbaa !30
  %16 = getelementptr inbounds nuw [8 x i8], ptr @W, i64 %10
  %17 = getelementptr inbounds nuw i8, ptr %16, i64 64
  %18 = getelementptr inbounds nuw i8, ptr %16, i64 80
  store <2 x double> splat (double 1.000000e+00), ptr %17, align 16, !tbaa !30
  store <2 x double> splat (double 1.000000e+00), ptr %18, align 16, !tbaa !30
  %19 = getelementptr inbounds nuw [8 x i8], ptr @W, i64 %10
  %20 = getelementptr inbounds nuw i8, ptr %19, i64 96
  %21 = getelementptr inbounds nuw i8, ptr %19, i64 112
  store <2 x double> splat (double 1.000000e+00), ptr %20, align 16, !tbaa !30
  store <2 x double> splat (double 1.000000e+00), ptr %21, align 16, !tbaa !30
  %22 = add nuw nsw i64 %10, 16
  %23 = icmp eq i64 %22, 4352
  br i1 %23, label %47, label %9, !llvm.loop !32

24:                                               ; preds = %44
  %25 = add nuw nsw i64 %5, 1
  %26 = icmp eq i64 %25, 16
  br i1 %26, label %8, label %4, !llvm.loop !35

27:                                               ; preds = %44, %4
  %28 = phi i32 [ 0, %4 ], [ %45, %44 ]
  %29 = phi i64 [ %6, %4 ], [ %35, %44 ]
  %30 = shl i64 %29, 13
  %31 = xor i64 %30, %29
  %32 = lshr i64 %31, 7
  %33 = xor i64 %32, %31
  %34 = shl i64 %33, 17
  %35 = xor i64 %34, %33
  %36 = lshr i64 %35, 11
  %37 = uitofp nneg i64 %36 to double
  %38 = fmul nnan double %37, f0x3CA0000000000000
  %39 = fcmp olt double %38, 3.000000e-01
  br i1 %39, label %40, label %44

40:                                               ; preds = %27
  %41 = shl nuw nsw i32 1, %28
  %42 = load i32, ptr %7, align 4, !tbaa !14
  %43 = or i32 %42, %41
  store i32 %43, ptr %7, align 4, !tbaa !14
  br label %44

44:                                               ; preds = %40, %27
  %45 = add nuw nsw i32 %28, 1
  %46 = icmp eq i32 %45, 16
  br i1 %46, label %24, label %27, !llvm.loop !36

47:                                               ; preds = %9
  %48 = icmp eq i32 %0, 0
  br label %49

49:                                               ; preds = %47, %255
  %50 = phi i32 [ 0, %47 ], [ %257, %255 ]
  %51 = phi i64 [ %35, %47 ], [ %256, %255 ]
  %52 = tail call fastcc i32 @viol()
  %53 = icmp eq i32 %52, 0
  br i1 %53, label %259, label %54

54:                                               ; preds = %49
  %55 = tail call fastcc double @cost()
  br label %58

56:                                               ; preds = %58
  %57 = icmp sgt i32 %95, -1
  br i1 %57, label %99, label %105

58:                                               ; preds = %54, %58
  %59 = phi double [ %55, %54 ], [ %96, %58 ]
  %60 = phi i32 [ -1, %54 ], [ %95, %58 ]
  %61 = phi i32 [ -1, %54 ], [ %94, %58 ]
  %62 = phi i32 [ 0, %54 ], [ %97, %58 ]
  %63 = phi i64 [ %51, %54 ], [ %80, %58 ]
  %64 = shl i64 %63, 13
  %65 = xor i64 %64, %63
  %66 = lshr i64 %65, 7
  %67 = xor i64 %66, %65
  %68 = shl i64 %67, 17
  %69 = xor i64 %68, %67
  %70 = lshr i64 %69, 11
  %71 = uitofp nneg i64 %70 to double
  %72 = fmul nnan double %71, f0x3CA0000000000000
  %73 = fmul nnan double %72, 1.600000e+01
  %74 = fptosi double %73 to i32
  %75 = shl i64 %69, 13
  %76 = xor i64 %75, %69
  %77 = lshr i64 %76, 7
  %78 = xor i64 %77, %76
  %79 = shl i64 %78, 17
  %80 = xor i64 %79, %78
  store i64 %80, ptr @rs, align 8, !tbaa !12
  %81 = lshr i64 %80, 11
  %82 = uitofp nneg i64 %81 to double
  %83 = fmul nnan double %82, f0x3CA0000000000000
  %84 = fmul nnan double %83, 1.600000e+01
  %85 = fptosi double %84 to i32
  %86 = shl nuw i32 1, %85
  %87 = sext i32 %74 to i64
  %88 = getelementptr inbounds [4 x i8], ptr @R, i64 %87
  %89 = load i32, ptr %88, align 4, !tbaa !14
  %90 = xor i32 %86, %89
  store i32 %90, ptr %88, align 4, !tbaa !14
  %91 = tail call fastcc double @cost()
  store i32 %89, ptr %88, align 4, !tbaa !14
  %92 = fadd double %59, f0xBD719799812DEA11
  %93 = fcmp olt double %91, %92
  %94 = select i1 %93, i32 %85, i32 %61
  %95 = select i1 %93, i32 %74, i32 %60
  %96 = select i1 %93, double %91, double %59
  %97 = add nuw nsw i32 %62, 1
  %98 = icmp eq i32 %97, 48
  br i1 %98, label %56, label %58, !llvm.loop !37

99:                                               ; preds = %56
  %100 = shl nuw i32 1, %94
  %101 = zext nneg i32 %95 to i64
  %102 = getelementptr inbounds nuw [4 x i8], ptr @R, i64 %101
  %103 = load i32, ptr %102, align 4, !tbaa !14
  %104 = xor i32 %103, %100
  store i32 %104, ptr %102, align 4, !tbaa !14
  br label %255

105:                                              ; preds = %56
  br i1 %48, label %227, label %106

106:                                              ; preds = %105, %134
  %107 = phi i64 [ %135, %134 ], [ 0, %105 ]
  %108 = getelementptr inbounds nuw [4 x i8], ptr @R, i64 %107
  %109 = load i32, ptr %108, align 8, !tbaa !14
  %110 = trunc nuw nsw i64 %107 to i32
  %111 = shl nuw nsw i32 1, %110
  %112 = and i32 %109, %111
  %113 = icmp eq i32 %112, 0
  br i1 %113, label %120, label %114

114:                                              ; preds = %106
  %115 = mul nuw nsw i64 %107, 136
  %116 = getelementptr inbounds nuw i8, ptr @W, i64 %115
  %117 = getelementptr inbounds nuw i8, ptr %116, i64 32768
  %118 = load double, ptr %117, align 16, !tbaa !30
  %119 = fadd double %118, 1.000000e+00
  store double %119, ptr %117, align 16, !tbaa !30
  br label %120

120:                                              ; preds = %106, %114
  %121 = or disjoint i64 %107, 1
  %122 = getelementptr inbounds nuw [4 x i8], ptr @R, i64 %121
  %123 = load i32, ptr %122, align 4, !tbaa !14
  %124 = trunc nuw nsw i64 %121 to i32
  %125 = shl nuw nsw i32 1, %124
  %126 = and i32 %123, %125
  %127 = icmp eq i32 %126, 0
  br i1 %127, label %134, label %128

128:                                              ; preds = %120
  %129 = mul nuw nsw i64 %121, 136
  %130 = getelementptr inbounds nuw i8, ptr @W, i64 %129
  %131 = getelementptr inbounds nuw i8, ptr %130, i64 32768
  %132 = load double, ptr %131, align 8, !tbaa !30
  %133 = fadd double %132, 1.000000e+00
  store double %133, ptr %131, align 8, !tbaa !30
  br label %134

134:                                              ; preds = %128, %120
  %135 = add nuw nsw i64 %107, 2
  %136 = icmp eq i64 %135, 16
  br i1 %136, label %137, label %106, !llvm.loop !38

137:                                              ; preds = %134, %142
  %138 = phi i64 [ %143, %142 ], [ 0, %134 ]
  %139 = getelementptr inbounds nuw [4 x i8], ptr @R, i64 %138
  %140 = shl nuw nsw i64 %138, 11
  %141 = getelementptr inbounds nuw i8, ptr @W, i64 %140
  br label %145

142:                                              ; preds = %179
  %143 = add nuw nsw i64 %138, 1
  %144 = icmp eq i64 %143, 16
  br i1 %144, label %182, label %137, !llvm.loop !39

145:                                              ; preds = %137, %179
  %146 = phi i64 [ 0, %137 ], [ %180, %179 ]
  %147 = icmp eq i64 %146, %138
  br i1 %147, label %179, label %148

148:                                              ; preds = %145
  %149 = load i32, ptr %139, align 4, !tbaa !14
  %150 = trunc nuw nsw i64 %146 to i32
  %151 = shl nuw nsw i32 1, %150
  %152 = and i32 %149, %151
  %153 = icmp eq i32 %152, 0
  br i1 %153, label %179, label %154

154:                                              ; preds = %148
  %155 = getelementptr inbounds nuw [4 x i8], ptr @R, i64 %146
  %156 = shl nuw nsw i64 %146, 7
  %157 = getelementptr inbounds nuw i8, ptr %141, i64 %156
  br label %158

158:                                              ; preds = %154, %176
  %159 = phi i64 [ 0, %154 ], [ %177, %176 ]
  %160 = icmp eq i64 %159, %138
  %161 = icmp eq i64 %159, %146
  %162 = or i1 %160, %161
  br i1 %162, label %176, label %163

163:                                              ; preds = %158
  %164 = load i32, ptr %155, align 4, !tbaa !14
  %165 = trunc nuw nsw i64 %159 to i32
  %166 = shl nuw nsw i32 1, %165
  %167 = and i32 %164, %166
  %168 = icmp ne i32 %167, 0
  %169 = and i32 %166, %149
  %170 = icmp eq i32 %169, 0
  %171 = and i1 %168, %170
  br i1 %171, label %172, label %176

172:                                              ; preds = %163
  %173 = getelementptr inbounds nuw [8 x i8], ptr %157, i64 %159
  %174 = load double, ptr %173, align 8, !tbaa !30
  %175 = fadd double %174, 1.000000e+00
  store double %175, ptr %173, align 8, !tbaa !30
  br label %176

176:                                              ; preds = %163, %172, %158
  %177 = add nuw nsw i64 %159, 1
  %178 = icmp eq i64 %177, 16
  br i1 %178, label %179, label %158, !llvm.loop !40

179:                                              ; preds = %176, %145, %148
  %180 = add nuw nsw i64 %146, 1
  %181 = icmp eq i64 %180, 16
  br i1 %181, label %142, label %145, !llvm.loop !41

182:                                              ; preds = %142, %190
  %183 = phi i64 [ %191, %190 ], [ 0, %142 ]
  %184 = getelementptr inbounds nuw [64 x i8], ptr @pos, i64 %183
  %185 = getelementptr inbounds nuw [64 x i8], ptr @neg, i64 %183
  %186 = getelementptr inbounds nuw [4 x i8], ptr @R, i64 %183
  %187 = shl nuw nsw i64 %183, 4
  %188 = getelementptr inbounds nuw [8 x i8], ptr @W, i64 %187
  %189 = getelementptr inbounds nuw [8 x i8], ptr @W, i64 %187
  br label %193

190:                                              ; preds = %224
  %191 = add nuw nsw i64 %183, 1
  %192 = icmp eq i64 %191, 16
  br i1 %192, label %227, label %182, !llvm.loop !42

193:                                              ; preds = %182, %224
  %194 = phi i64 [ 0, %182 ], [ %225, %224 ]
  %195 = getelementptr inbounds nuw [4 x i8], ptr %184, i64 %194
  %196 = load i32, ptr %195, align 4, !tbaa !14
  %197 = icmp eq i32 %196, 0
  br i1 %197, label %209, label %198

198:                                              ; preds = %193
  %199 = load i32, ptr %186, align 4, !tbaa !14
  %200 = trunc nuw nsw i64 %194 to i32
  %201 = shl nuw nsw i32 1, %200
  %202 = and i32 %199, %201
  %203 = icmp eq i32 %202, 0
  br i1 %203, label %204, label %209

204:                                              ; preds = %198
  %205 = getelementptr inbounds nuw [8 x i8], ptr %188, i64 %194
  %206 = getelementptr inbounds nuw i8, ptr %205, i64 32768
  %207 = load double, ptr %206, align 8, !tbaa !30
  %208 = fadd double %207, 1.000000e+00
  store double %208, ptr %206, align 8, !tbaa !30
  br label %209

209:                                              ; preds = %204, %198, %193
  %210 = getelementptr inbounds nuw [4 x i8], ptr %185, i64 %194
  %211 = load i32, ptr %210, align 4, !tbaa !14
  %212 = icmp eq i32 %211, 0
  br i1 %212, label %224, label %213

213:                                              ; preds = %209
  %214 = load i32, ptr %186, align 4, !tbaa !14
  %215 = trunc nuw nsw i64 %194 to i32
  %216 = shl nuw nsw i32 1, %215
  %217 = and i32 %214, %216
  %218 = icmp eq i32 %217, 0
  br i1 %218, label %224, label %219

219:                                              ; preds = %213
  %220 = getelementptr inbounds nuw [8 x i8], ptr %189, i64 %194
  %221 = getelementptr inbounds nuw i8, ptr %220, i64 32768
  %222 = load double, ptr %221, align 8, !tbaa !30
  %223 = fadd double %222, 1.000000e+00
  store double %223, ptr %221, align 8, !tbaa !30
  br label %224

224:                                              ; preds = %209, %213, %219
  %225 = add nuw nsw i64 %194, 1
  %226 = icmp eq i64 %225, 16
  br i1 %226, label %190, label %193, !llvm.loop !43

227:                                              ; preds = %190, %105
  %228 = shl i64 %80, 13
  %229 = xor i64 %228, %80
  %230 = lshr i64 %229, 7
  %231 = xor i64 %230, %229
  %232 = shl i64 %231, 17
  %233 = xor i64 %232, %231
  %234 = lshr i64 %233, 11
  %235 = uitofp nneg i64 %234 to double
  %236 = fmul nnan double %235, f0x3CA0000000000000
  %237 = fmul nnan double %236, 1.600000e+01
  %238 = fptosi double %237 to i32
  %239 = shl i64 %233, 13
  %240 = xor i64 %239, %233
  %241 = lshr i64 %240, 7
  %242 = xor i64 %241, %240
  %243 = shl i64 %242, 17
  %244 = xor i64 %243, %242
  store i64 %244, ptr @rs, align 8, !tbaa !12
  %245 = lshr i64 %244, 11
  %246 = uitofp nneg i64 %245 to double
  %247 = fmul nnan double %246, f0x3CA0000000000000
  %248 = fmul nnan double %247, 1.600000e+01
  %249 = fptosi double %248 to i32
  %250 = shl nuw i32 1, %249
  %251 = sext i32 %238 to i64
  %252 = getelementptr inbounds [4 x i8], ptr @R, i64 %251
  %253 = load i32, ptr %252, align 4, !tbaa !14
  %254 = xor i32 %250, %253
  store i32 %254, ptr %252, align 4, !tbaa !14
  br label %255

255:                                              ; preds = %227, %99
  %256 = phi i64 [ %244, %227 ], [ %80, %99 ]
  %257 = add nuw nsw i32 %50, 1
  %258 = icmp eq i32 %257, 4000
  br i1 %258, label %259, label %49, !llvm.loop !44

259:                                              ; preds = %49, %255
  %260 = phi i32 [ %50, %49 ], [ 4000, %255 ]
  store i32 %260, ptr %1, align 4, !tbaa !14
  %261 = tail call fastcc i32 @viol()
  ret i32 %261
}

; Function Attrs: nofree nounwind
declare noalias noundef ptr @fopen(ptr noundef readonly captures(none), ptr noundef readonly captures(none)) local_unnamed_addr #5

; Function Attrs: nofree nounwind
declare noundef i32 @fprintf(ptr noundef captures(none), ptr noundef readonly captures(none), ...) local_unnamed_addr #5

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #3

; Function Attrs: nofree nounwind
declare noundef i32 @fclose(ptr noundef captures(none)) local_unnamed_addr #5

; Function Attrs: nofree nounwind
declare noundef i32 @printf(ptr noundef readonly captures(none), ...) local_unnamed_addr #5

; Function Attrs: nofree norecurse nosync nounwind sspstrong memory(read, argmem: none, inaccessiblemem: none, target_mem: none) uwtable
define internal fastcc i32 @viol() unnamed_addr #6 {
  %1 = load i32, ptr @R, align 16, !tbaa !14
  %2 = and i32 %1, 1
  %3 = load i32, ptr getelementptr inbounds nuw (i8, ptr @R, i64 4), align 4, !tbaa !14
  %4 = lshr i32 %3, 1
  %5 = and i32 %4, 1
  %6 = add nuw nsw i32 %5, %2
  %7 = load i32, ptr getelementptr inbounds nuw (i8, ptr @R, i64 8), align 8, !tbaa !14
  %8 = lshr i32 %7, 2
  %9 = and i32 %8, 1
  %10 = add nuw nsw i32 %9, %6
  %11 = load i32, ptr getelementptr inbounds nuw (i8, ptr @R, i64 12), align 4, !tbaa !14
  %12 = lshr i32 %11, 3
  %13 = and i32 %12, 1
  %14 = add nuw nsw i32 %13, %10
  %15 = load i32, ptr getelementptr inbounds nuw (i8, ptr @R, i64 16), align 16, !tbaa !14
  %16 = lshr i32 %15, 4
  %17 = and i32 %16, 1
  %18 = add nuw nsw i32 %17, %14
  %19 = load i32, ptr getelementptr inbounds nuw (i8, ptr @R, i64 20), align 4, !tbaa !14
  %20 = lshr i32 %19, 5
  %21 = and i32 %20, 1
  %22 = add nuw nsw i32 %21, %18
  %23 = load i32, ptr getelementptr inbounds nuw (i8, ptr @R, i64 24), align 8, !tbaa !14
  %24 = lshr i32 %23, 6
  %25 = and i32 %24, 1
  %26 = add nuw nsw i32 %25, %22
  %27 = load i32, ptr getelementptr inbounds nuw (i8, ptr @R, i64 28), align 4, !tbaa !14
  %28 = lshr i32 %27, 7
  %29 = and i32 %28, 1
  %30 = add nuw nsw i32 %29, %26
  %31 = load i32, ptr getelementptr inbounds nuw (i8, ptr @R, i64 32), align 16, !tbaa !14
  %32 = lshr i32 %31, 8
  %33 = and i32 %32, 1
  %34 = add nuw nsw i32 %33, %30
  %35 = load i32, ptr getelementptr inbounds nuw (i8, ptr @R, i64 36), align 4, !tbaa !14
  %36 = lshr i32 %35, 9
  %37 = and i32 %36, 1
  %38 = add nuw nsw i32 %37, %34
  %39 = load i32, ptr getelementptr inbounds nuw (i8, ptr @R, i64 40), align 8, !tbaa !14
  %40 = lshr i32 %39, 10
  %41 = and i32 %40, 1
  %42 = add nuw nsw i32 %41, %38
  %43 = load i32, ptr getelementptr inbounds nuw (i8, ptr @R, i64 44), align 4, !tbaa !14
  %44 = lshr i32 %43, 11
  %45 = and i32 %44, 1
  %46 = add nuw nsw i32 %45, %42
  %47 = load i32, ptr getelementptr inbounds nuw (i8, ptr @R, i64 48), align 16, !tbaa !14
  %48 = lshr i32 %47, 12
  %49 = and i32 %48, 1
  %50 = add nuw nsw i32 %49, %46
  %51 = load i32, ptr getelementptr inbounds nuw (i8, ptr @R, i64 52), align 4, !tbaa !14
  %52 = lshr i32 %51, 13
  %53 = and i32 %52, 1
  %54 = add nuw nsw i32 %53, %50
  %55 = load i32, ptr getelementptr inbounds nuw (i8, ptr @R, i64 56), align 8, !tbaa !14
  %56 = lshr i32 %55, 14
  %57 = and i32 %56, 1
  %58 = add nuw nsw i32 %57, %54
  %59 = load i32, ptr getelementptr inbounds nuw (i8, ptr @R, i64 60), align 4, !tbaa !14
  %60 = lshr i32 %59, 15
  %61 = and i32 %60, 1
  %62 = add nuw nsw i32 %61, %58
  br label %67

63:                                               ; preds = %93, %124, %67
  %64 = phi i32 [ %70, %67 ], [ %94, %93 ], [ %125, %124 ]
  %65 = add nuw nsw i64 %69, 1
  %66 = icmp eq i64 %71, 16
  br i1 %66, label %128, label %67, !llvm.loop !45

67:                                               ; preds = %0, %63
  %68 = phi i64 [ 0, %0 ], [ %71, %63 ]
  %69 = phi i64 [ 1, %0 ], [ %65, %63 ]
  %70 = phi i32 [ %62, %0 ], [ %64, %63 ]
  %71 = add nuw nsw i64 %68, 1
  %72 = icmp samesign ult i64 %68, 15
  br i1 %72, label %73, label %63

73:                                               ; preds = %67
  %74 = getelementptr inbounds nuw [4 x i8], ptr @R, i64 %68
  %75 = load i32, ptr %74, align 4, !tbaa !14
  %76 = trunc nuw nsw i64 %68 to i32
  %77 = and i64 %68, 1
  %78 = icmp eq i64 %77, 0
  br i1 %78, label %79, label %93

79:                                               ; preds = %73
  %80 = trunc nuw nsw i64 %69 to i32
  %81 = shl nuw nsw i32 1, %80
  %82 = and i32 %75, %81
  %83 = icmp eq i32 %82, 0
  br i1 %83, label %90, label %84

84:                                               ; preds = %79
  %85 = getelementptr inbounds nuw [4 x i8], ptr @R, i64 %69
  %86 = load i32, ptr %85, align 4, !tbaa !14
  %87 = lshr i32 %86, %76
  %88 = and i32 %87, 1
  %89 = add nsw i32 %88, %70
  br label %90

90:                                               ; preds = %84, %79
  %91 = phi i32 [ %70, %79 ], [ %89, %84 ]
  %92 = add nuw nsw i64 %69, 1
  br label %93

93:                                               ; preds = %90, %73
  %94 = phi i32 [ poison, %73 ], [ %91, %90 ]
  %95 = phi i64 [ %69, %73 ], [ %92, %90 ]
  %96 = phi i32 [ %70, %73 ], [ %91, %90 ]
  %97 = icmp eq i64 %68, 14
  br i1 %97, label %63, label %98

98:                                               ; preds = %93, %124
  %99 = phi i64 [ %126, %124 ], [ %95, %93 ]
  %100 = phi i32 [ %125, %124 ], [ %96, %93 ]
  %101 = trunc nuw nsw i64 %99 to i32
  %102 = shl nuw nsw i32 1, %101
  %103 = and i32 %75, %102
  %104 = icmp eq i32 %103, 0
  br i1 %104, label %111, label %105

105:                                              ; preds = %98
  %106 = getelementptr inbounds nuw [4 x i8], ptr @R, i64 %99
  %107 = load i32, ptr %106, align 4, !tbaa !14
  %108 = lshr i32 %107, %76
  %109 = and i32 %108, 1
  %110 = add nsw i32 %109, %100
  br label %111

111:                                              ; preds = %105, %98
  %112 = phi i32 [ %100, %98 ], [ %110, %105 ]
  %113 = add nuw nsw i64 %99, 1
  %114 = trunc nuw nsw i64 %113 to i32
  %115 = shl nuw nsw i32 1, %114
  %116 = and i32 %75, %115
  %117 = icmp eq i32 %116, 0
  br i1 %117, label %124, label %118

118:                                              ; preds = %111
  %119 = getelementptr inbounds nuw [4 x i8], ptr @R, i64 %113
  %120 = load i32, ptr %119, align 4, !tbaa !14
  %121 = lshr i32 %120, %76
  %122 = and i32 %121, 1
  %123 = add nsw i32 %122, %112
  br label %124

124:                                              ; preds = %118, %111
  %125 = phi i32 [ %112, %111 ], [ %123, %118 ]
  %126 = add nuw nsw i64 %99, 2
  %127 = icmp eq i64 %126, 16
  br i1 %127, label %63, label %98, !llvm.loop !46

128:                                              ; preds = %63, %132
  %129 = phi i64 [ %133, %132 ], [ 0, %63 ]
  %130 = phi i32 [ %169, %132 ], [ %64, %63 ]
  %131 = getelementptr inbounds nuw [4 x i8], ptr @R, i64 %129
  br label %135

132:                                              ; preds = %168
  %133 = add nuw nsw i64 %129, 1
  %134 = icmp eq i64 %133, 16
  br i1 %134, label %172, label %128, !llvm.loop !47

135:                                              ; preds = %128, %168
  %136 = phi i64 [ 0, %128 ], [ %170, %168 ]
  %137 = phi i32 [ %130, %128 ], [ %169, %168 ]
  %138 = icmp eq i64 %136, %129
  br i1 %138, label %168, label %139

139:                                              ; preds = %135
  %140 = load i32, ptr %131, align 4, !tbaa !14
  %141 = trunc nuw nsw i64 %136 to i32
  %142 = shl nuw nsw i32 1, %141
  %143 = and i32 %140, %142
  %144 = icmp eq i32 %143, 0
  br i1 %144, label %168, label %145

145:                                              ; preds = %139
  %146 = getelementptr inbounds nuw [4 x i8], ptr @R, i64 %136
  %147 = xor i32 %140, -1
  br label %148

148:                                              ; preds = %145, %164
  %149 = phi i32 [ 0, %145 ], [ %166, %164 ]
  %150 = phi i32 [ %137, %145 ], [ %165, %164 ]
  %151 = zext nneg i32 %149 to i64
  %152 = icmp eq i64 %129, %151
  %153 = icmp eq i64 %136, %151
  %154 = or i1 %152, %153
  br i1 %154, label %164, label %155

155:                                              ; preds = %148
  %156 = load i32, ptr %146, align 4, !tbaa !14
  %157 = shl nuw nsw i32 1, %149
  %158 = and i32 %156, %157
  %159 = icmp eq i32 %158, 0
  br i1 %159, label %164, label %160

160:                                              ; preds = %155
  %161 = lshr i32 %147, %149
  %162 = and i32 %161, 1
  %163 = add nsw i32 %162, %150
  br label %164

164:                                              ; preds = %160, %155, %148
  %165 = phi i32 [ %150, %148 ], [ %150, %155 ], [ %163, %160 ]
  %166 = add nuw nsw i32 %149, 1
  %167 = icmp eq i32 %166, 16
  br i1 %167, label %168, label %148, !llvm.loop !48

168:                                              ; preds = %164, %135, %139
  %169 = phi i32 [ %137, %135 ], [ %137, %139 ], [ %165, %164 ]
  %170 = add nuw nsw i64 %136, 1
  %171 = icmp eq i64 %170, 16
  br i1 %171, label %132, label %135, !llvm.loop !49

172:                                              ; preds = %132, %179
  %173 = phi i64 [ %180, %179 ], [ 0, %132 ]
  %174 = phi i32 [ %207, %179 ], [ %169, %132 ]
  %175 = getelementptr inbounds nuw [64 x i8], ptr @pos, i64 %173
  %176 = getelementptr inbounds nuw [64 x i8], ptr @neg, i64 %173
  %177 = getelementptr inbounds nuw [4 x i8], ptr @R, i64 %173
  br label %182

178:                                              ; preds = %179
  ret i32 %207

179:                                              ; preds = %206
  %180 = add nuw nsw i64 %173, 1
  %181 = icmp eq i64 %180, 16
  br i1 %181, label %178, label %172, !llvm.loop !50

182:                                              ; preds = %172, %206
  %183 = phi i64 [ 0, %172 ], [ %208, %206 ]
  %184 = phi i32 [ %174, %172 ], [ %207, %206 ]
  %185 = getelementptr inbounds nuw [4 x i8], ptr %175, i64 %183
  %186 = load i32, ptr %185, align 4, !tbaa !14
  %187 = icmp eq i32 %186, 0
  br i1 %187, label %195, label %188

188:                                              ; preds = %182
  %189 = load i32, ptr %177, align 4, !tbaa !14
  %190 = xor i32 %189, -1
  %191 = trunc nuw nsw i64 %183 to i32
  %192 = lshr i32 %190, %191
  %193 = and i32 %192, 1
  %194 = add nsw i32 %193, %184
  br label %195

195:                                              ; preds = %188, %182
  %196 = phi i32 [ %194, %188 ], [ %184, %182 ]
  %197 = getelementptr inbounds nuw [4 x i8], ptr %176, i64 %183
  %198 = load i32, ptr %197, align 4, !tbaa !14
  %199 = icmp eq i32 %198, 0
  br i1 %199, label %206, label %200

200:                                              ; preds = %195
  %201 = load i32, ptr %177, align 4, !tbaa !14
  %202 = trunc nuw nsw i64 %183 to i32
  %203 = lshr i32 %201, %202
  %204 = and i32 %203, 1
  %205 = add nsw i32 %204, %196
  br label %206

206:                                              ; preds = %200, %195
  %207 = phi i32 [ %196, %195 ], [ %205, %200 ]
  %208 = add nuw nsw i64 %183, 1
  %209 = icmp eq i64 %208, 16
  br i1 %209, label %179, label %182, !llvm.loop !51
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #7

; Function Attrs: nofree norecurse nosync nounwind sspstrong memory(read, argmem: none, inaccessiblemem: none, target_mem: none) uwtable
define internal fastcc double @cost() unnamed_addr #6 {
  br label %1

1:                                                ; preds = %1, %0
  %2 = phi i64 [ 0, %0 ], [ %21, %1 ]
  %3 = phi double [ 0.000000e+00, %0 ], [ %20, %1 ]
  %4 = getelementptr inbounds nuw [4 x i8], ptr @R, i64 %2
  %5 = load i32, ptr %4, align 8, !tbaa !14
  %6 = trunc nuw nsw i64 %2 to i32
  %7 = shl nuw nsw i32 1, %6
  %8 = and i32 %5, %7
  %9 = icmp eq i32 %8, 0
  %10 = fadd double %3, 1.000000e+06
  %11 = select i1 %9, double %3, double %10
  %12 = or disjoint i64 %2, 1
  %13 = getelementptr inbounds nuw [4 x i8], ptr @R, i64 %12
  %14 = load i32, ptr %13, align 4, !tbaa !14
  %15 = trunc nuw nsw i64 %12 to i32
  %16 = shl nuw nsw i32 1, %15
  %17 = and i32 %14, %16
  %18 = icmp eq i32 %17, 0
  %19 = fadd double %11, 1.000000e+06
  %20 = select i1 %18, double %11, double %19
  %21 = add nuw nsw i64 %2, 2
  %22 = icmp eq i64 %21, 16
  br i1 %22, label %27, label %1, !llvm.loop !52

23:                                               ; preds = %55, %88, %27
  %24 = phi double [ %30, %27 ], [ %56, %55 ], [ %89, %88 ]
  %25 = add nuw nsw i64 %29, 1
  %26 = icmp eq i64 %31, 16
  br i1 %26, label %92, label %27, !llvm.loop !53

27:                                               ; preds = %1, %23
  %28 = phi i64 [ %31, %23 ], [ 0, %1 ]
  %29 = phi i64 [ %25, %23 ], [ 1, %1 ]
  %30 = phi double [ %24, %23 ], [ %20, %1 ]
  %31 = add nuw nsw i64 %28, 1
  %32 = icmp samesign ult i64 %28, 15
  br i1 %32, label %33, label %23

33:                                               ; preds = %27
  %34 = getelementptr inbounds nuw [4 x i8], ptr @R, i64 %28
  %35 = load i32, ptr %34, align 4, !tbaa !14
  %36 = trunc nuw nsw i64 %28 to i32
  %37 = shl nuw nsw i32 1, %36
  %38 = and i64 %28, 1
  %39 = icmp eq i64 %38, 0
  br i1 %39, label %40, label %55

40:                                               ; preds = %33
  %41 = trunc nuw nsw i64 %29 to i32
  %42 = shl nuw nsw i32 1, %41
  %43 = and i32 %35, %42
  %44 = icmp eq i32 %43, 0
  br i1 %44, label %52, label %45

45:                                               ; preds = %40
  %46 = getelementptr inbounds nuw [4 x i8], ptr @R, i64 %29
  %47 = load i32, ptr %46, align 4, !tbaa !14
  %48 = and i32 %47, %37
  %49 = icmp eq i32 %48, 0
  br i1 %49, label %52, label %50

50:                                               ; preds = %45
  %51 = fadd double %30, 1.000000e+06
  br label %52

52:                                               ; preds = %50, %45, %40
  %53 = phi double [ %51, %50 ], [ %30, %45 ], [ %30, %40 ]
  %54 = add nuw nsw i64 %29, 1
  br label %55

55:                                               ; preds = %52, %33
  %56 = phi double [ poison, %33 ], [ %53, %52 ]
  %57 = phi i64 [ %29, %33 ], [ %54, %52 ]
  %58 = phi double [ %30, %33 ], [ %53, %52 ]
  %59 = icmp eq i64 %28, 14
  br i1 %59, label %23, label %60

60:                                               ; preds = %55, %88
  %61 = phi i64 [ %90, %88 ], [ %57, %55 ]
  %62 = phi double [ %89, %88 ], [ %58, %55 ]
  %63 = trunc nuw nsw i64 %61 to i32
  %64 = shl nuw nsw i32 1, %63
  %65 = and i32 %35, %64
  %66 = icmp eq i32 %65, 0
  br i1 %66, label %74, label %67

67:                                               ; preds = %60
  %68 = getelementptr inbounds nuw [4 x i8], ptr @R, i64 %61
  %69 = load i32, ptr %68, align 4, !tbaa !14
  %70 = and i32 %69, %37
  %71 = icmp eq i32 %70, 0
  br i1 %71, label %74, label %72

72:                                               ; preds = %67
  %73 = fadd double %62, 1.000000e+06
  br label %74

74:                                               ; preds = %60, %67, %72
  %75 = phi double [ %73, %72 ], [ %62, %67 ], [ %62, %60 ]
  %76 = add nuw nsw i64 %61, 1
  %77 = trunc nuw nsw i64 %76 to i32
  %78 = shl nuw nsw i32 1, %77
  %79 = and i32 %35, %78
  %80 = icmp eq i32 %79, 0
  br i1 %80, label %88, label %81

81:                                               ; preds = %74
  %82 = getelementptr inbounds nuw [4 x i8], ptr @R, i64 %76
  %83 = load i32, ptr %82, align 4, !tbaa !14
  %84 = and i32 %83, %37
  %85 = icmp eq i32 %84, 0
  br i1 %85, label %88, label %86

86:                                               ; preds = %81
  %87 = fadd double %75, 1.000000e+06
  br label %88

88:                                               ; preds = %86, %81, %74
  %89 = phi double [ %87, %86 ], [ %75, %81 ], [ %75, %74 ]
  %90 = add nuw nsw i64 %61, 2
  %91 = icmp eq i64 %90, 16
  br i1 %91, label %23, label %60, !llvm.loop !54

92:                                               ; preds = %23, %98
  %93 = phi i64 [ %99, %98 ], [ 0, %23 ]
  %94 = phi double [ %139, %98 ], [ %24, %23 ]
  %95 = getelementptr inbounds nuw [4 x i8], ptr @R, i64 %93
  %96 = shl nuw nsw i64 %93, 11
  %97 = getelementptr inbounds nuw i8, ptr @W, i64 %96
  br label %101

98:                                               ; preds = %138
  %99 = add nuw nsw i64 %93, 1
  %100 = icmp eq i64 %99, 16
  br i1 %100, label %142, label %92, !llvm.loop !55

101:                                              ; preds = %92, %138
  %102 = phi i64 [ 0, %92 ], [ %140, %138 ]
  %103 = phi double [ %94, %92 ], [ %139, %138 ]
  %104 = icmp eq i64 %102, %93
  br i1 %104, label %138, label %105

105:                                              ; preds = %101
  %106 = load i32, ptr %95, align 4, !tbaa !14
  %107 = trunc nuw nsw i64 %102 to i32
  %108 = shl nuw nsw i32 1, %107
  %109 = and i32 %106, %108
  %110 = icmp eq i32 %109, 0
  br i1 %110, label %138, label %111

111:                                              ; preds = %105
  %112 = getelementptr inbounds nuw [4 x i8], ptr @R, i64 %102
  %113 = shl nuw nsw i64 %102, 7
  %114 = getelementptr inbounds nuw i8, ptr %97, i64 %113
  br label %115

115:                                              ; preds = %111, %134
  %116 = phi i64 [ 0, %111 ], [ %136, %134 ]
  %117 = phi double [ %103, %111 ], [ %135, %134 ]
  %118 = icmp eq i64 %116, %93
  %119 = icmp eq i64 %116, %102
  %120 = or i1 %118, %119
  br i1 %120, label %134, label %121

121:                                              ; preds = %115
  %122 = load i32, ptr %112, align 4, !tbaa !14
  %123 = trunc nuw nsw i64 %116 to i32
  %124 = shl nuw nsw i32 1, %123
  %125 = and i32 %122, %124
  %126 = icmp ne i32 %125, 0
  %127 = and i32 %124, %106
  %128 = icmp eq i32 %127, 0
  %129 = and i1 %126, %128
  br i1 %129, label %130, label %134

130:                                              ; preds = %121
  %131 = getelementptr inbounds nuw [8 x i8], ptr %114, i64 %116
  %132 = load double, ptr %131, align 8, !tbaa !30
  %133 = fadd double %117, %132
  br label %134

134:                                              ; preds = %121, %130, %115
  %135 = phi double [ %117, %115 ], [ %117, %121 ], [ %133, %130 ]
  %136 = add nuw nsw i64 %116, 1
  %137 = icmp eq i64 %136, 16
  br i1 %137, label %138, label %115, !llvm.loop !56

138:                                              ; preds = %134, %101, %105
  %139 = phi double [ %103, %101 ], [ %103, %105 ], [ %135, %134 ]
  %140 = add nuw nsw i64 %102, 1
  %141 = icmp eq i64 %140, 16
  br i1 %141, label %98, label %101, !llvm.loop !57

142:                                              ; preds = %98, %152
  %143 = phi i64 [ %153, %152 ], [ 0, %98 ]
  %144 = phi double [ %189, %152 ], [ %139, %98 ]
  %145 = getelementptr inbounds nuw [64 x i8], ptr @pos, i64 %143
  %146 = getelementptr inbounds nuw [64 x i8], ptr @neg, i64 %143
  %147 = getelementptr inbounds nuw [4 x i8], ptr @R, i64 %143
  %148 = shl nuw nsw i64 %143, 4
  %149 = getelementptr inbounds nuw [8 x i8], ptr @W, i64 %148
  %150 = getelementptr inbounds nuw [8 x i8], ptr @W, i64 %148
  br label %155

151:                                              ; preds = %152
  ret double %189

152:                                              ; preds = %188
  %153 = add nuw nsw i64 %143, 1
  %154 = icmp eq i64 %153, 16
  br i1 %154, label %151, label %142, !llvm.loop !58

155:                                              ; preds = %142, %188
  %156 = phi i64 [ 0, %142 ], [ %190, %188 ]
  %157 = phi double [ %144, %142 ], [ %189, %188 ]
  %158 = getelementptr inbounds nuw [4 x i8], ptr %145, i64 %156
  %159 = load i32, ptr %158, align 4, !tbaa !14
  %160 = icmp eq i32 %159, 0
  br i1 %160, label %172, label %161

161:                                              ; preds = %155
  %162 = load i32, ptr %147, align 4, !tbaa !14
  %163 = trunc nuw nsw i64 %156 to i32
  %164 = shl nuw nsw i32 1, %163
  %165 = and i32 %162, %164
  %166 = icmp eq i32 %165, 0
  br i1 %166, label %167, label %172

167:                                              ; preds = %161
  %168 = getelementptr inbounds nuw [8 x i8], ptr %149, i64 %156
  %169 = getelementptr inbounds nuw i8, ptr %168, i64 32768
  %170 = load double, ptr %169, align 8, !tbaa !30
  %171 = fadd double %157, %170
  br label %172

172:                                              ; preds = %167, %161, %155
  %173 = phi double [ %157, %161 ], [ %171, %167 ], [ %157, %155 ]
  %174 = getelementptr inbounds nuw [4 x i8], ptr %146, i64 %156
  %175 = load i32, ptr %174, align 4, !tbaa !14
  %176 = icmp eq i32 %175, 0
  br i1 %176, label %188, label %177

177:                                              ; preds = %172
  %178 = load i32, ptr %147, align 4, !tbaa !14
  %179 = trunc nuw nsw i64 %156 to i32
  %180 = shl nuw nsw i32 1, %179
  %181 = and i32 %178, %180
  %182 = icmp eq i32 %181, 0
  br i1 %182, label %188, label %183

183:                                              ; preds = %177
  %184 = getelementptr inbounds nuw [8 x i8], ptr %150, i64 %156
  %185 = getelementptr inbounds nuw i8, ptr %184, i64 32768
  %186 = load double, ptr %185, align 8, !tbaa !30
  %187 = fadd double %173, %186
  br label %188

188:                                              ; preds = %172, %177, %183
  %189 = phi double [ %187, %183 ], [ %173, %177 ], [ %173, %172 ]
  %190 = add nuw nsw i64 %156, 1
  %191 = icmp eq i64 %190, 16
  br i1 %191, label %152, label %155, !llvm.loop !59
}

; Function Attrs: nofree nounwind
declare noundef i32 @puts(ptr noundef readonly captures(none)) local_unnamed_addr #8

; Function Attrs: nofree nounwind
declare noundef i64 @fwrite(ptr noundef readonly captures(none), i64 noundef, i64 noundef, ptr noundef captures(none)) local_unnamed_addr #8

attributes #0 = { nofree nounwind sspstrong uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nofree norecurse nosync nounwind sspstrong memory(readwrite, argmem: none, inaccessiblemem: none, target_mem: none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #4 = { nofree norecurse nosync nounwind sspstrong memory(readwrite, inaccessiblemem: none, target_mem: none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { nofree nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #6 = { nofree norecurse nosync nounwind sspstrong memory(read, argmem: none, inaccessiblemem: none, target_mem: none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #7 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #8 = { nofree nounwind }
attributes #9 = { nounwind willreturn memory(read) }
attributes #10 = { nounwind }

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
!20 = distinct !{!20, !16}
!21 = distinct !{!21, !16}
!22 = distinct !{!22, !16}
!23 = distinct !{!23, !16}
!24 = distinct !{!24, !16}
!25 = distinct !{!25, !16}
!26 = distinct !{!26, !16}
!27 = distinct !{!27, !16}
!28 = distinct !{!28, !16}
!29 = distinct !{!29, !16}
!30 = !{!31, !31, i64 0}
!31 = !{!"double", !7, i64 0}
!32 = distinct !{!32, !16, !33, !34}
!33 = !{!"llvm.loop.isvectorized", i32 1}
!34 = !{!"llvm.loop.unroll.runtime.disable"}
!35 = distinct !{!35, !16}
!36 = distinct !{!36, !16}
!37 = distinct !{!37, !16}
!38 = distinct !{!38, !16}
!39 = distinct !{!39, !16}
!40 = distinct !{!40, !16}
!41 = distinct !{!41, !16}
!42 = distinct !{!42, !16}
!43 = distinct !{!43, !16}
!44 = distinct !{!44, !16}
!45 = distinct !{!45, !16}
!46 = distinct !{!46, !16}
!47 = distinct !{!47, !16}
!48 = distinct !{!48, !16}
!49 = distinct !{!49, !16}
!50 = distinct !{!50, !16}
!51 = distinct !{!51, !16}
!52 = distinct !{!52, !16}
!53 = distinct !{!53, !16}
!54 = distinct !{!54, !16}
!55 = distinct !{!55, !16}
!56 = distinct !{!56, !16}
!57 = distinct !{!57, !16}
!58 = distinct !{!58, !16}
!59 = distinct !{!59, !16}
