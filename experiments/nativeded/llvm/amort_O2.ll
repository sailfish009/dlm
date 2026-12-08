; ModuleID = 'src/amort.c'
source_filename = "src/amort.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@.str = private unnamed_addr constant [9 x i8] c"--verify\00", align 1
@.str.1 = private unnamed_addr constant [7 x i8] c"--emit\00", align 1
@.str.2 = private unnamed_addr constant [2 x i8] c"w\00", align 1
@.str.3 = private unnamed_addr constant [68 x i8] c";; \EC\9E\90\EB\8F\99 \EC\83\9D\EC\84\B1: amort.c --emit\0A(define am-n %d)\0A(define am-L %d)\0A\00", align 1
@.str.4 = private unnamed_addr constant [23 x i8] c"(define am-edges (list\00", align 1
@adj = internal unnamed_addr global [20 x i64] zeroinitializer, align 16
@.str.5 = private unnamed_addr constant [14 x i8] c" (list %d %d)\00", align 1
@.str.6 = private unnamed_addr constant [28 x i8] c"))\0A(define am-blocked (list\00", align 1
@blocked = internal unnamed_addr global [20 x i32] zeroinitializer, align 16
@.str.7 = private unnamed_addr constant [4 x i8] c" %d\00", align 1
@.str.8 = private unnamed_addr constant [23 x i8] c"))\0A(define am-qs (list\00", align 1
@.str.9 = private unnamed_addr constant [17 x i8] c" (list %d %d %d)\00", align 1
@.str.10 = private unnamed_addr constant [4 x i8] c"))\0A\00", align 1
@.str.11 = private unnamed_addr constant [27 x i8] c"AMORT-EMIT q=%d unique=%d\0A\00", align 1
@.str.12 = private unnamed_addr constant [96 x i8] c"AMORT-C labels=measured q=%d unique=%d table_builds=%d kernel_bfs=%d agree=%d/%d pos=%d neg=%d\0A\00", align 1
@.str.14 = private unnamed_addr constant [13 x i8] c"AMORT-C-PASS\00", align 1
@.str.15 = private unnamed_addr constant [13 x i8] c"AMORT-C-FAIL\00", align 1
@.str.16 = private unnamed_addr constant [2 x i8] c"r\00", align 1
@.str.18 = private unnamed_addr constant [14 x i8] c"(define am-qs\00", align 1
@.str.20 = private unnamed_addr constant [6 x i8] c"(list\00", align 1
@.str.22 = private unnamed_addr constant [9 x i8] c"%d %d %d\00", align 1
@.str.24 = private unnamed_addr constant [57 x i8] c"AMORT-C-VERIFY q=%d unique=%d agree=%d/%d pos=%d neg=%d\0A\00", align 1
@.str.25 = private unnamed_addr constant [20 x i8] c"AMORT-C-VERIFY-PASS\00", align 1
@.str.26 = private unnamed_addr constant [20 x i8] c"AMORT-C-VERIFY-FAIL\00", align 1
@str = private unnamed_addr constant [25 x i8] c"AMORT-C-VERIFY-FAIL open\00", align 1
@str.27 = private unnamed_addr constant [29 x i8] c"AMORT-C-VERIFY-FAIL no-am-qs\00", align 1
@str.28 = private unnamed_addr constant [29 x i8] c"AMORT-C-VERIFY-FAIL bad-list\00", align 1
@str.29 = private unnamed_addr constant [28 x i8] c"AMORT-C-VERIFY-FAIL bad-row\00", align 1

; Function Attrs: nounwind sspstrong uwtable
define dso_local range(i32 0, 2) i32 @main(i32 noundef %0, ptr nofree noundef readonly captures(none) %1) local_unnamed_addr #0 {
  %3 = alloca [20 x i64], align 16
  %4 = alloca [20 x i64], align 16
  %5 = alloca [20 x i64], align 16
  %6 = alloca [20 x [20 x i32]], align 16
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  %9 = alloca i32, align 4
  %10 = alloca [20 x [20 x i32]], align 16
  %11 = alloca [20 x i64], align 16
  %12 = alloca [20 x [20 x i32]], align 16
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(16) getelementptr inbounds nuw (i8, ptr @adj, i64 144), i8 0, i64 16, i1 false)
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(80) @blocked, i8 0, i64 80, i1 false)
  store i64 4, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 8), align 8, !tbaa !9
  store i64 16, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 24), align 8, !tbaa !9
  store i64 32, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 32), align 16, !tbaa !9
  store i64 64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 40), align 8, !tbaa !9
  store i64 128, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 48), align 16, !tbaa !9
  store i64 512, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 64), align 16, !tbaa !9
  store i64 1024, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 72), align 8, !tbaa !9
  store i64 2048, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 80), align 16, !tbaa !9
  store i64 4096, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 88), align 8, !tbaa !9
  store i64 16384, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 104), align 8, !tbaa !9
  store i64 32768, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 112), align 16, !tbaa !9
  store i64 131072, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 128), align 16, !tbaa !9
  store i64 262144, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 136), align 8, !tbaa !9
  store i64 524288, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 144), align 16, !tbaa !9
  store i64 10, ptr @adj, align 16, !tbaa !9
  store i64 136, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 16), align 16, !tbaa !9
  store i64 768, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 56), align 8, !tbaa !9
  store i64 73728, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 96), align 16, !tbaa !9
  store i64 589824, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 120), align 8, !tbaa !9
  store i32 1, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 20), align 4, !tbaa !11
  store i32 1, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 44), align 4, !tbaa !11
  store i32 1, ptr getelementptr inbounds nuw (i8, ptr @blocked, i64 68), align 4, !tbaa !11
  %13 = icmp sgt i32 %0, 2
  br i1 %13, label %14, label %299

14:                                               ; preds = %2
  %15 = getelementptr inbounds nuw i8, ptr %1, i64 8
  %16 = load ptr, ptr %15, align 8, !tbaa !12
  %17 = tail call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %16, ptr noundef nonnull dereferenceable(9) @.str) #8
  %18 = icmp eq i32 %17, 0
  br i1 %18, label %19, label %177

19:                                               ; preds = %14
  %20 = getelementptr inbounds nuw i8, ptr %1, i64 16
  %21 = load ptr, ptr %20, align 8, !tbaa !12
  %22 = tail call noalias ptr @fopen(ptr noundef readonly %21, ptr noundef nonnull @.str.16)
  %23 = icmp eq ptr %22, null
  br i1 %23, label %24, label %26

24:                                               ; preds = %19
  %25 = tail call i32 @puts(ptr nonnull dereferenceable(1) @str)
  br label %529

26:                                               ; preds = %19
  %27 = tail call i32 @fseek(ptr noundef nonnull %22, i64 noundef 0, i32 noundef 2)
  %28 = tail call i64 @ftell(ptr noundef nonnull %22)
  %29 = tail call i32 @fseek(ptr noundef nonnull %22, i64 noundef 0, i32 noundef 0)
  %30 = add i64 %28, 1
  %31 = tail call noalias ptr @malloc(i64 noundef %30) #9
  %32 = icmp eq ptr %31, null
  br i1 %32, label %33, label %35

33:                                               ; preds = %26
  %34 = tail call i32 @fclose(ptr noundef nonnull %22)
  br label %529

35:                                               ; preds = %26
  %36 = tail call i64 @fread(ptr noundef nonnull %31, i64 noundef 1, i64 noundef %28, ptr noundef nonnull %22)
  %37 = getelementptr inbounds nuw i8, ptr %31, i64 %36
  store i8 0, ptr %37, align 1, !tbaa !15
  %38 = tail call i32 @fclose(ptr noundef nonnull %22)
  %39 = tail call ptr @strstr(ptr noundef nonnull dereferenceable(1) %31, ptr noundef nonnull dereferenceable(1) @.str.18) #8
  %40 = icmp eq ptr %39, null
  br i1 %40, label %41, label %43

41:                                               ; preds = %35
  tail call void @free(ptr noundef nonnull %31) #10
  %42 = tail call i32 @puts(ptr nonnull dereferenceable(1) @str.27)
  br label %529

43:                                               ; preds = %35
  %44 = tail call ptr @strstr(ptr noundef nonnull dereferenceable(1) %39, ptr noundef nonnull dereferenceable(1) @.str.20) #8
  %45 = icmp eq ptr %44, null
  br i1 %45, label %46, label %48

46:                                               ; preds = %43
  tail call void @free(ptr noundef nonnull %31) #10
  %47 = tail call i32 @puts(ptr nonnull dereferenceable(1) @str.28)
  br label %529

48:                                               ; preds = %43
  %49 = getelementptr inbounds nuw i8, ptr %44, i64 5
  call void @llvm.lifetime.start.p0(ptr nonnull %6) #10
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(1600) %6, i8 0, i64 1600, i1 false)
  %50 = tail call ptr @strstr(ptr noundef nonnull dereferenceable(1) %49, ptr noundef nonnull dereferenceable(1) @.str.20) #8
  %51 = icmp eq ptr %50, null
  br i1 %51, label %52, label %53

52:                                               ; preds = %48
  tail call void @free(ptr noundef nonnull %31) #10
  br label %151

53:                                               ; preds = %48, %131
  %54 = phi ptr [ %142, %131 ], [ %50, %48 ]
  %55 = phi i32 [ %141, %131 ], [ 0, %48 ]
  %56 = phi i32 [ %140, %131 ], [ 0, %48 ]
  %57 = phi i32 [ %138, %131 ], [ 0, %48 ]
  %58 = phi i32 [ %85, %131 ], [ 0, %48 ]
  %59 = phi i32 [ %137, %131 ], [ 0, %48 ]
  call void @llvm.lifetime.start.p0(ptr nonnull %7) #10
  store i32 -1, ptr %7, align 4, !tbaa !11
  call void @llvm.lifetime.start.p0(ptr nonnull %8) #10
  store i32 -1, ptr %8, align 4, !tbaa !11
  call void @llvm.lifetime.start.p0(ptr nonnull %9) #10
  store i32 -1, ptr %9, align 4, !tbaa !11
  %60 = getelementptr inbounds nuw i8, ptr %54, i64 5
  %61 = call i32 (ptr, ptr, ...) @__isoc99_sscanf(ptr noundef nonnull %60, ptr noundef nonnull @.str.22, ptr noundef nonnull %7, ptr noundef nonnull %8, ptr noundef nonnull %9) #10
  %62 = icmp eq i32 %61, 3
  br i1 %62, label %64, label %63

63:                                               ; preds = %53
  call void @llvm.lifetime.end.p0(ptr nonnull %9) #10
  call void @llvm.lifetime.end.p0(ptr nonnull %8) #10
  call void @llvm.lifetime.end.p0(ptr nonnull %7) #10
  br label %144

64:                                               ; preds = %53
  %65 = load i32, ptr %7, align 4, !tbaa !11
  %66 = icmp ugt i32 %65, 19
  %67 = load i32, ptr %8, align 4
  %68 = icmp ugt i32 %67, 19
  %69 = select i1 %66, i1 true, i1 %68
  %70 = load i32, ptr %9, align 4
  %71 = icmp ugt i32 %70, 1
  %72 = select i1 %69, i1 true, i1 %71
  br i1 %72, label %73, label %75

73:                                               ; preds = %64
  call void @free(ptr noundef %31) #10
  %74 = call i32 @puts(ptr nonnull dereferenceable(1) @str.29)
  call void @llvm.lifetime.end.p0(ptr nonnull %9) #10
  call void @llvm.lifetime.end.p0(ptr nonnull %8) #10
  call void @llvm.lifetime.end.p0(ptr nonnull %7) #10
  br label %175

75:                                               ; preds = %64
  %76 = zext nneg i32 %65 to i64
  %77 = getelementptr inbounds nuw [80 x i8], ptr %6, i64 %76
  %78 = zext nneg i32 %67 to i64
  %79 = getelementptr inbounds nuw [4 x i8], ptr %77, i64 %78
  %80 = load i32, ptr %79, align 4, !tbaa !11
  %81 = icmp eq i32 %80, 0
  br i1 %81, label %82, label %84

82:                                               ; preds = %75
  store i32 1, ptr %79, align 4, !tbaa !11
  %83 = add nsw i32 %58, 1
  br label %84

84:                                               ; preds = %82, %75
  %85 = phi i32 [ %58, %75 ], [ %83, %82 ]
  %86 = shl nuw nsw i64 1, %76
  br label %87

87:                                               ; preds = %91, %84
  %88 = phi i32 [ 0, %84 ], [ %95, %91 ]
  %89 = phi i64 [ %86, %84 ], [ %93, %91 ]
  %90 = phi i64 [ %86, %84 ], [ %94, %91 ]
  br label %99

91:                                               ; preds = %127
  %92 = xor i64 %90, -1
  %93 = and i64 %128, %92
  %94 = or i64 %128, %90
  %95 = add nuw nsw i32 %88, 1
  %96 = icmp samesign ult i32 %88, 5
  %97 = icmp ne i64 %93, 0
  %98 = select i1 %96, i1 %97, i1 false
  br i1 %98, label %87, label %131, !llvm.loop !16

99:                                               ; preds = %127, %87
  %100 = phi i64 [ 0, %87 ], [ %129, %127 ]
  %101 = phi i64 [ 0, %87 ], [ %128, %127 ]
  %102 = shl nuw nsw i64 1, %100
  %103 = and i64 %102, %89
  %104 = icmp eq i64 %103, 0
  br i1 %104, label %113, label %105

105:                                              ; preds = %99
  %106 = getelementptr inbounds nuw [4 x i8], ptr @blocked, i64 %100
  %107 = load i32, ptr %106, align 8, !tbaa !11
  %108 = icmp eq i32 %107, 0
  br i1 %108, label %109, label %113

109:                                              ; preds = %105
  %110 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %100
  %111 = load i64, ptr %110, align 16, !tbaa !9
  %112 = or i64 %111, %101
  br label %113

113:                                              ; preds = %109, %105, %99
  %114 = phi i64 [ %101, %105 ], [ %112, %109 ], [ %101, %99 ]
  %115 = or disjoint i64 %100, 1
  %116 = shl nuw nsw i64 2, %100
  %117 = and i64 %116, %89
  %118 = icmp eq i64 %117, 0
  br i1 %118, label %127, label %119

119:                                              ; preds = %113
  %120 = getelementptr inbounds nuw [4 x i8], ptr @blocked, i64 %115
  %121 = load i32, ptr %120, align 4, !tbaa !11
  %122 = icmp eq i32 %121, 0
  br i1 %122, label %123, label %127

123:                                              ; preds = %119
  %124 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %115
  %125 = load i64, ptr %124, align 8, !tbaa !9
  %126 = or i64 %125, %114
  br label %127

127:                                              ; preds = %123, %119, %113
  %128 = phi i64 [ %114, %119 ], [ %126, %123 ], [ %114, %113 ]
  %129 = add nuw nsw i64 %100, 2
  %130 = icmp eq i64 %129, 20
  br i1 %130, label %91, label %99, !llvm.loop !18

131:                                              ; preds = %91
  %132 = lshr i64 %94, %78
  %133 = trunc i64 %132 to i32
  %134 = and i32 %133, 1
  %135 = icmp eq i32 %134, %70
  %136 = zext i1 %135 to i32
  %137 = add nuw nsw i32 %59, %136
  %138 = add nuw nsw i32 %134, %57
  %139 = xor i32 %134, 1
  %140 = add nuw nsw i32 %139, %56
  %141 = add nuw nsw i32 %55, 1
  call void @llvm.lifetime.end.p0(ptr nonnull %9) #10
  call void @llvm.lifetime.end.p0(ptr nonnull %8) #10
  call void @llvm.lifetime.end.p0(ptr nonnull %7) #10
  %142 = call ptr @strstr(ptr noundef nonnull dereferenceable(1) %60, ptr noundef nonnull dereferenceable(1) @.str.20) #8
  %143 = icmp eq ptr %142, null
  br i1 %143, label %144, label %53

144:                                              ; preds = %131, %63
  %145 = phi i32 [ %59, %63 ], [ %137, %131 ]
  %146 = phi i32 [ %58, %63 ], [ %85, %131 ]
  %147 = phi i32 [ %57, %63 ], [ %138, %131 ]
  %148 = phi i32 [ %56, %63 ], [ %140, %131 ]
  %149 = phi i32 [ %55, %63 ], [ %141, %131 ]
  call void @free(ptr noundef %31) #10
  %150 = icmp eq i32 %149, 300
  br i1 %150, label %158, label %151

151:                                              ; preds = %144, %52
  %152 = phi i32 [ 0, %52 ], [ %149, %144 ]
  %153 = phi i32 [ 0, %52 ], [ %148, %144 ]
  %154 = phi i32 [ 0, %52 ], [ %147, %144 ]
  %155 = phi i32 [ 0, %52 ], [ %146, %144 ]
  %156 = phi i32 [ 0, %52 ], [ %145, %144 ]
  %157 = call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.24, i32 noundef %152, i32 noundef %155, i32 noundef %156, i32 noundef %152, i32 noundef %154, i32 noundef %153)
  br label %171

158:                                              ; preds = %144
  %159 = icmp eq i32 %145, 300
  %160 = icmp sgt i32 %146, 249
  %161 = select i1 %159, i1 %160, i1 false
  %162 = icmp ne i32 %147, 0
  %163 = select i1 %161, i1 %162, i1 false
  %164 = icmp ne i32 %148, 0
  %165 = select i1 %163, i1 %164, i1 false
  %166 = freeze i1 %165
  %167 = call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.24, i32 noundef 300, i32 noundef %146, i32 noundef %145, i32 noundef 300, i32 noundef %147, i32 noundef %148)
  %168 = select i1 %166, ptr @.str.25, ptr @.str.26
  %169 = xor i1 %166, true
  %170 = zext i1 %169 to i32
  br label %171

171:                                              ; preds = %158, %151
  %172 = phi i32 [ 1, %151 ], [ %170, %158 ]
  %173 = phi ptr [ @.str.26, %151 ], [ %168, %158 ]
  %174 = call i32 @puts(ptr nonnull dereferenceable(1) %173)
  br label %175

175:                                              ; preds = %171, %73
  %176 = phi i32 [ 1, %73 ], [ %172, %171 ]
  call void @llvm.lifetime.end.p0(ptr nonnull %6) #10
  br label %529

177:                                              ; preds = %14
  %178 = tail call i32 @strcmp(ptr noundef nonnull dereferenceable(1) %16, ptr noundef nonnull dereferenceable(7) @.str.1) #8
  %179 = icmp eq i32 %178, 0
  br i1 %179, label %180, label %299

180:                                              ; preds = %177
  %181 = getelementptr inbounds nuw i8, ptr %1, i64 16
  %182 = load ptr, ptr %181, align 8, !tbaa !12
  %183 = tail call noalias ptr @fopen(ptr noundef %182, ptr noundef nonnull @.str.2)
  %184 = icmp eq ptr %183, null
  br i1 %184, label %529, label %185

185:                                              ; preds = %180
  %186 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef nonnull %183, ptr noundef nonnull @.str.3, i32 noundef 20, i32 noundef 6) #10
  %187 = tail call i64 @fwrite(ptr nonnull @.str.4, i64 22, i64 1, ptr nonnull %183)
  br label %188

188:                                              ; preds = %185, %194
  %189 = phi i64 [ 0, %185 ], [ %195, %194 ]
  %190 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %189
  %191 = trunc nuw nsw i64 %189 to i32
  br label %197

192:                                              ; preds = %194
  %193 = tail call i64 @fwrite(ptr nonnull @.str.6, i64 27, i64 1, ptr nonnull %183)
  br label %211

194:                                              ; preds = %206
  %195 = add nuw nsw i64 %189, 1
  %196 = icmp eq i64 %195, 20
  br i1 %196, label %192, label %188, !llvm.loop !19

197:                                              ; preds = %188, %206
  %198 = phi i64 [ 0, %188 ], [ %207, %206 ]
  %199 = load i64, ptr %190, align 8, !tbaa !9
  %200 = shl nuw nsw i64 1, %198
  %201 = and i64 %199, %200
  %202 = icmp eq i64 %201, 0
  br i1 %202, label %206, label %203

203:                                              ; preds = %197
  %204 = trunc nuw nsw i64 %198 to i32
  %205 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef nonnull %183, ptr noundef nonnull @.str.5, i32 noundef %191, i32 noundef %204) #10
  br label %206

206:                                              ; preds = %197, %203
  %207 = add nuw nsw i64 %198, 1
  %208 = icmp eq i64 %207, 20
  br i1 %208, label %194, label %197, !llvm.loop !20

209:                                              ; preds = %219
  %210 = tail call i64 @fwrite(ptr nonnull @.str.8, i64 22, i64 1, ptr nonnull %183)
  call void @llvm.lifetime.start.p0(ptr nonnull %10) #10
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(1600) %10, i8 0, i64 1600, i1 false)
  br label %226

211:                                              ; preds = %192, %219
  %212 = phi i64 [ 0, %192 ], [ %220, %219 ]
  %213 = getelementptr inbounds nuw [4 x i8], ptr @blocked, i64 %212
  %214 = load i32, ptr %213, align 4, !tbaa !11
  %215 = icmp eq i32 %214, 0
  br i1 %215, label %219, label %216

216:                                              ; preds = %211
  %217 = trunc nuw nsw i64 %212 to i32
  %218 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef nonnull %183, ptr noundef nonnull @.str.7, i32 noundef %217) #10
  br label %219

219:                                              ; preds = %211, %216
  %220 = add nuw nsw i64 %212, 1
  %221 = icmp eq i64 %220, 20
  br i1 %221, label %209, label %211, !llvm.loop !21

222:                                              ; preds = %292
  %223 = tail call i64 @fwrite(ptr nonnull @.str.10, i64 3, i64 1, ptr nonnull %183)
  %224 = tail call i32 @fclose(ptr noundef nonnull %183)
  %225 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.11, i32 noundef 300, i32 noundef %246)
  call void @llvm.lifetime.end.p0(ptr nonnull %10) #10
  br label %529

226:                                              ; preds = %209, %292
  %227 = phi i32 [ 0, %209 ], [ %246, %292 ]
  %228 = phi i32 [ 0, %209 ], [ %297, %292 ]
  %229 = trunc nuw nsw i32 %228 to i16
  %230 = mul i16 %229, 131
  %231 = add i16 %230, 17
  %232 = urem i16 %231, 400
  %233 = udiv i16 %232, 20
  %234 = zext nneg i16 %233 to i32
  %235 = urem i16 %232, 20
  %236 = zext nneg i16 %235 to i32
  %237 = zext nneg i16 %233 to i64
  %238 = getelementptr inbounds nuw [80 x i8], ptr %10, i64 %237
  %239 = zext nneg i16 %235 to i64
  %240 = getelementptr inbounds nuw [4 x i8], ptr %238, i64 %239
  %241 = load i32, ptr %240, align 4, !tbaa !11
  %242 = icmp eq i32 %241, 0
  br i1 %242, label %243, label %245

243:                                              ; preds = %226
  store i32 1, ptr %240, align 4, !tbaa !11
  %244 = add nsw i32 %227, 1
  br label %245

245:                                              ; preds = %243, %226
  %246 = phi i32 [ %227, %226 ], [ %244, %243 ]
  %247 = shl nuw nsw i64 1, %237
  br label %248

248:                                              ; preds = %252, %245
  %249 = phi i32 [ 0, %245 ], [ %256, %252 ]
  %250 = phi i64 [ %247, %245 ], [ %254, %252 ]
  %251 = phi i64 [ %247, %245 ], [ %255, %252 ]
  br label %260

252:                                              ; preds = %288
  %253 = xor i64 %251, -1
  %254 = and i64 %289, %253
  %255 = or i64 %289, %251
  %256 = add nuw nsw i32 %249, 1
  %257 = icmp samesign ult i32 %249, 5
  %258 = icmp ne i64 %254, 0
  %259 = select i1 %257, i1 %258, i1 false
  br i1 %259, label %248, label %292, !llvm.loop !16

260:                                              ; preds = %288, %248
  %261 = phi i64 [ 0, %248 ], [ %290, %288 ]
  %262 = phi i64 [ 0, %248 ], [ %289, %288 ]
  %263 = shl nuw nsw i64 1, %261
  %264 = and i64 %263, %250
  %265 = icmp eq i64 %264, 0
  br i1 %265, label %274, label %266

266:                                              ; preds = %260
  %267 = getelementptr inbounds nuw [4 x i8], ptr @blocked, i64 %261
  %268 = load i32, ptr %267, align 8, !tbaa !11
  %269 = icmp eq i32 %268, 0
  br i1 %269, label %270, label %274

270:                                              ; preds = %266
  %271 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %261
  %272 = load i64, ptr %271, align 16, !tbaa !9
  %273 = or i64 %272, %262
  br label %274

274:                                              ; preds = %270, %266, %260
  %275 = phi i64 [ %262, %266 ], [ %273, %270 ], [ %262, %260 ]
  %276 = or disjoint i64 %261, 1
  %277 = shl nuw nsw i64 2, %261
  %278 = and i64 %277, %250
  %279 = icmp eq i64 %278, 0
  br i1 %279, label %288, label %280

280:                                              ; preds = %274
  %281 = getelementptr inbounds nuw [4 x i8], ptr @blocked, i64 %276
  %282 = load i32, ptr %281, align 4, !tbaa !11
  %283 = icmp eq i32 %282, 0
  br i1 %283, label %284, label %288

284:                                              ; preds = %280
  %285 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %276
  %286 = load i64, ptr %285, align 8, !tbaa !9
  %287 = or i64 %286, %275
  br label %288

288:                                              ; preds = %284, %280, %274
  %289 = phi i64 [ %275, %280 ], [ %287, %284 ], [ %275, %274 ]
  %290 = add nuw nsw i64 %261, 2
  %291 = icmp eq i64 %290, 20
  br i1 %291, label %252, label %260, !llvm.loop !18

292:                                              ; preds = %252
  %293 = lshr i64 %255, %239
  %294 = trunc i64 %293 to i32
  %295 = and i32 %294, 1
  %296 = tail call i32 (ptr, ptr, ...) @fprintf(ptr noundef nonnull %183, ptr noundef nonnull @.str.9, i32 noundef %234, i32 noundef %236, i32 noundef %295) #10
  %297 = add nuw nsw i32 %228, 1
  %298 = icmp eq i32 %297, 300
  br i1 %298, label %222, label %226, !llvm.loop !22

299:                                              ; preds = %2, %177
  call void @llvm.lifetime.start.p0(ptr nonnull %11) #10
  call void @llvm.lifetime.start.p0(ptr nonnull %3) #10
  call void @llvm.lifetime.start.p0(ptr nonnull %4) #10
  call void @llvm.lifetime.start.p0(ptr nonnull %5) #10
  br label %405

300:                                              ; preds = %427, %330
  %301 = phi i64 [ %333, %330 ], [ 0, %427 ]
  %302 = getelementptr inbounds nuw [4 x i8], ptr @blocked, i64 %301
  %303 = load i32, ptr %302, align 4, !tbaa !11
  %304 = icmp eq i32 %303, 0
  br i1 %304, label %307, label %305

305:                                              ; preds = %300
  %306 = shl nuw nsw i64 1, %301
  br label %330

307:                                              ; preds = %300
  %308 = getelementptr inbounds nuw [8 x i8], ptr %3, i64 %301
  %309 = load i64, ptr %308, align 8, !tbaa !9
  br label %310

310:                                              ; preds = %326, %307
  %311 = phi i64 [ 0, %307 ], [ %328, %326 ]
  %312 = phi i64 [ 0, %307 ], [ %327, %326 ]
  %313 = shl nuw nsw i64 1, %311
  %314 = and i64 %313, %309
  %315 = icmp eq i64 %314, 0
  br i1 %315, label %326, label %316

316:                                              ; preds = %310
  %317 = getelementptr inbounds nuw [4 x i8], ptr @blocked, i64 %311
  %318 = load i32, ptr %317, align 4, !tbaa !11
  %319 = icmp eq i32 %318, 0
  br i1 %319, label %322, label %320

320:                                              ; preds = %316
  %321 = or i64 %313, %312
  br label %326

322:                                              ; preds = %316
  %323 = getelementptr inbounds nuw [8 x i8], ptr %3, i64 %311
  %324 = load i64, ptr %323, align 8, !tbaa !9
  %325 = or i64 %324, %312
  br label %326

326:                                              ; preds = %322, %320, %310
  %327 = phi i64 [ %321, %320 ], [ %325, %322 ], [ %312, %310 ]
  %328 = add nuw nsw i64 %311, 1
  %329 = icmp eq i64 %328, 20
  br i1 %329, label %330, label %310, !llvm.loop !23

330:                                              ; preds = %326, %305
  %331 = phi i64 [ %306, %305 ], [ %327, %326 ]
  %332 = getelementptr inbounds nuw [8 x i8], ptr %4, i64 %301
  store i64 %331, ptr %332, align 8, !tbaa !9
  %333 = add nuw nsw i64 %301, 1
  %334 = icmp eq i64 %333, 20
  br i1 %334, label %335, label %300, !llvm.loop !24

335:                                              ; preds = %330, %365
  %336 = phi i64 [ %368, %365 ], [ 0, %330 ]
  %337 = getelementptr inbounds nuw [4 x i8], ptr @blocked, i64 %336
  %338 = load i32, ptr %337, align 4, !tbaa !11
  %339 = icmp eq i32 %338, 0
  br i1 %339, label %342, label %340

340:                                              ; preds = %335
  %341 = shl nuw nsw i64 1, %336
  br label %365

342:                                              ; preds = %335
  %343 = getelementptr inbounds nuw [8 x i8], ptr %4, i64 %336
  %344 = load i64, ptr %343, align 8, !tbaa !9
  br label %345

345:                                              ; preds = %361, %342
  %346 = phi i64 [ 0, %342 ], [ %363, %361 ]
  %347 = phi i64 [ 0, %342 ], [ %362, %361 ]
  %348 = shl nuw nsw i64 1, %346
  %349 = and i64 %348, %344
  %350 = icmp eq i64 %349, 0
  br i1 %350, label %361, label %351

351:                                              ; preds = %345
  %352 = getelementptr inbounds nuw [4 x i8], ptr @blocked, i64 %346
  %353 = load i32, ptr %352, align 4, !tbaa !11
  %354 = icmp eq i32 %353, 0
  br i1 %354, label %357, label %355

355:                                              ; preds = %351
  %356 = or i64 %348, %347
  br label %361

357:                                              ; preds = %351
  %358 = getelementptr inbounds nuw [8 x i8], ptr %4, i64 %346
  %359 = load i64, ptr %358, align 8, !tbaa !9
  %360 = or i64 %359, %347
  br label %361

361:                                              ; preds = %357, %355, %345
  %362 = phi i64 [ %356, %355 ], [ %360, %357 ], [ %347, %345 ]
  %363 = add nuw nsw i64 %346, 1
  %364 = icmp eq i64 %363, 20
  br i1 %364, label %365, label %345, !llvm.loop !23

365:                                              ; preds = %361, %340
  %366 = phi i64 [ %341, %340 ], [ %362, %361 ]
  %367 = getelementptr inbounds nuw [8 x i8], ptr %5, i64 %336
  store i64 %366, ptr %367, align 8, !tbaa !9
  %368 = add nuw nsw i64 %336, 1
  %369 = icmp eq i64 %368, 20
  br i1 %369, label %370, label %335, !llvm.loop !24

370:                                              ; preds = %365, %400
  %371 = phi i64 [ %403, %400 ], [ 0, %365 ]
  %372 = getelementptr inbounds nuw [4 x i8], ptr @blocked, i64 %371
  %373 = load i32, ptr %372, align 4, !tbaa !11
  %374 = icmp eq i32 %373, 0
  br i1 %374, label %377, label %375

375:                                              ; preds = %370
  %376 = shl nuw nsw i64 1, %371
  br label %400

377:                                              ; preds = %370
  %378 = getelementptr inbounds nuw [8 x i8], ptr %4, i64 %371
  %379 = load i64, ptr %378, align 8, !tbaa !9
  br label %380

380:                                              ; preds = %396, %377
  %381 = phi i64 [ 0, %377 ], [ %398, %396 ]
  %382 = phi i64 [ 0, %377 ], [ %397, %396 ]
  %383 = shl nuw nsw i64 1, %381
  %384 = and i64 %383, %379
  %385 = icmp eq i64 %384, 0
  br i1 %385, label %396, label %386

386:                                              ; preds = %380
  %387 = getelementptr inbounds nuw [4 x i8], ptr @blocked, i64 %381
  %388 = load i32, ptr %387, align 4, !tbaa !11
  %389 = icmp eq i32 %388, 0
  br i1 %389, label %392, label %390

390:                                              ; preds = %386
  %391 = or i64 %383, %382
  br label %396

392:                                              ; preds = %386
  %393 = getelementptr inbounds nuw [8 x i8], ptr %5, i64 %381
  %394 = load i64, ptr %393, align 8, !tbaa !9
  %395 = or i64 %394, %382
  br label %396

396:                                              ; preds = %392, %390, %380
  %397 = phi i64 [ %391, %390 ], [ %395, %392 ], [ %382, %380 ]
  %398 = add nuw nsw i64 %381, 1
  %399 = icmp eq i64 %398, 20
  br i1 %399, label %400, label %380, !llvm.loop !23

400:                                              ; preds = %396, %375
  %401 = phi i64 [ %376, %375 ], [ %397, %396 ]
  %402 = getelementptr inbounds nuw [8 x i8], ptr %11, i64 %371
  store i64 %401, ptr %402, align 8, !tbaa !9
  %403 = add nuw nsw i64 %371, 1
  %404 = icmp eq i64 %403, 20
  br i1 %404, label %432, label %370, !llvm.loop !24

405:                                              ; preds = %427, %299
  %406 = phi i64 [ 0, %299 ], [ %430, %427 ]
  %407 = getelementptr inbounds nuw [4 x i8], ptr @blocked, i64 %406
  %408 = load i32, ptr %407, align 8, !tbaa !11
  %409 = icmp eq i32 %408, 0
  %410 = shl nuw nsw i64 1, %406
  br i1 %409, label %411, label %415

411:                                              ; preds = %405
  %412 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %406
  %413 = load i64, ptr %412, align 16, !tbaa !9
  %414 = or i64 %413, %410
  br label %415

415:                                              ; preds = %411, %405
  %416 = phi i64 [ %414, %411 ], [ %410, %405 ]
  %417 = getelementptr inbounds nuw [8 x i8], ptr %3, i64 %406
  store i64 %416, ptr %417, align 16, !tbaa !9
  %418 = or disjoint i64 %406, 1
  %419 = getelementptr inbounds nuw [4 x i8], ptr @blocked, i64 %418
  %420 = load i32, ptr %419, align 4, !tbaa !11
  %421 = icmp eq i32 %420, 0
  %422 = shl nuw nsw i64 2, %406
  br i1 %421, label %423, label %427

423:                                              ; preds = %415
  %424 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %418
  %425 = load i64, ptr %424, align 8, !tbaa !9
  %426 = or i64 %425, %422
  br label %427

427:                                              ; preds = %423, %415
  %428 = phi i64 [ %426, %423 ], [ %422, %415 ]
  %429 = getelementptr inbounds nuw [8 x i8], ptr %3, i64 %418
  store i64 %428, ptr %429, align 8, !tbaa !9
  %430 = add nuw nsw i64 %406, 2
  %431 = icmp eq i64 %430, 20
  br i1 %431, label %300, label %405, !llvm.loop !25

432:                                              ; preds = %400
  call void @llvm.lifetime.end.p0(ptr nonnull %5) #10
  call void @llvm.lifetime.end.p0(ptr nonnull %4) #10
  call void @llvm.lifetime.end.p0(ptr nonnull %3) #10
  call void @llvm.lifetime.start.p0(ptr nonnull %12) #10
  call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(1600) %12, i8 0, i64 1600, i1 false)
  br label %445

433:                                              ; preds = %512
  %434 = icmp ne i32 %524, 300
  %435 = icmp slt i32 %466, 250
  %436 = select i1 %434, i1 true, i1 %435
  %437 = icmp eq i32 %525, 0
  %438 = select i1 %436, i1 true, i1 %437
  %439 = icmp eq i32 %527, 0
  %440 = select i1 %438, i1 true, i1 %439
  %441 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.12, i32 noundef 300, i32 noundef %466, i32 noundef 3, i32 noundef 300, i32 noundef %524, i32 noundef 300, i32 noundef %525, i32 noundef %527)
  %442 = select i1 %440, ptr @.str.15, ptr @.str.14
  %443 = tail call i32 @puts(ptr nonnull dereferenceable(1) %442)
  %444 = zext i1 %440 to i32
  call void @llvm.lifetime.end.p0(ptr nonnull %12) #10
  call void @llvm.lifetime.end.p0(ptr nonnull %11) #10
  br label %529

445:                                              ; preds = %432, %512
  %446 = phi i32 [ 0, %432 ], [ %513, %512 ]
  %447 = phi i32 [ 0, %432 ], [ %527, %512 ]
  %448 = phi i32 [ 0, %432 ], [ %525, %512 ]
  %449 = phi i32 [ 0, %432 ], [ %466, %512 ]
  %450 = phi i32 [ 0, %432 ], [ %524, %512 ]
  %451 = trunc nuw nsw i32 %446 to i16
  %452 = mul i16 %451, 131
  %453 = add i16 %452, 17
  %454 = urem i16 %453, 400
  %455 = udiv i16 %454, 20
  %456 = urem i16 %454, 20
  %457 = zext nneg i16 %455 to i64
  %458 = getelementptr inbounds nuw [80 x i8], ptr %12, i64 %457
  %459 = zext nneg i16 %456 to i64
  %460 = getelementptr inbounds nuw [4 x i8], ptr %458, i64 %459
  %461 = load i32, ptr %460, align 4, !tbaa !11
  %462 = icmp eq i32 %461, 0
  br i1 %462, label %463, label %465

463:                                              ; preds = %445
  store i32 1, ptr %460, align 4, !tbaa !11
  %464 = add nsw i32 %449, 1
  br label %465

465:                                              ; preds = %463, %445
  %466 = phi i32 [ %449, %445 ], [ %464, %463 ]
  %467 = shl nuw nsw i64 1, %457
  br label %468

468:                                              ; preds = %472, %465
  %469 = phi i32 [ 0, %465 ], [ %476, %472 ]
  %470 = phi i64 [ %467, %465 ], [ %474, %472 ]
  %471 = phi i64 [ %467, %465 ], [ %475, %472 ]
  br label %480

472:                                              ; preds = %508
  %473 = xor i64 %471, -1
  %474 = and i64 %509, %473
  %475 = or i64 %509, %471
  %476 = add nuw nsw i32 %469, 1
  %477 = icmp samesign ult i32 %469, 5
  %478 = icmp ne i64 %474, 0
  %479 = select i1 %477, i1 %478, i1 false
  br i1 %479, label %468, label %512, !llvm.loop !16

480:                                              ; preds = %508, %468
  %481 = phi i64 [ 0, %468 ], [ %510, %508 ]
  %482 = phi i64 [ 0, %468 ], [ %509, %508 ]
  %483 = shl nuw nsw i64 1, %481
  %484 = and i64 %483, %470
  %485 = icmp eq i64 %484, 0
  br i1 %485, label %494, label %486

486:                                              ; preds = %480
  %487 = getelementptr inbounds nuw [4 x i8], ptr @blocked, i64 %481
  %488 = load i32, ptr %487, align 8, !tbaa !11
  %489 = icmp eq i32 %488, 0
  br i1 %489, label %490, label %494

490:                                              ; preds = %486
  %491 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %481
  %492 = load i64, ptr %491, align 16, !tbaa !9
  %493 = or i64 %492, %482
  br label %494

494:                                              ; preds = %490, %486, %480
  %495 = phi i64 [ %482, %486 ], [ %493, %490 ], [ %482, %480 ]
  %496 = or disjoint i64 %481, 1
  %497 = shl nuw nsw i64 2, %481
  %498 = and i64 %497, %470
  %499 = icmp eq i64 %498, 0
  br i1 %499, label %508, label %500

500:                                              ; preds = %494
  %501 = getelementptr inbounds nuw [4 x i8], ptr @blocked, i64 %496
  %502 = load i32, ptr %501, align 4, !tbaa !11
  %503 = icmp eq i32 %502, 0
  br i1 %503, label %504, label %508

504:                                              ; preds = %500
  %505 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %496
  %506 = load i64, ptr %505, align 8, !tbaa !9
  %507 = or i64 %506, %495
  br label %508

508:                                              ; preds = %504, %500, %494
  %509 = phi i64 [ %495, %500 ], [ %507, %504 ], [ %495, %494 ]
  %510 = add nuw nsw i64 %481, 2
  %511 = icmp eq i64 %510, 20
  br i1 %511, label %472, label %480, !llvm.loop !18

512:                                              ; preds = %472
  %513 = add nuw nsw i32 %446, 1
  %514 = lshr i64 %475, %459
  %515 = trunc i64 %514 to i32
  %516 = and i32 %515, 1
  %517 = getelementptr inbounds nuw [8 x i8], ptr %11, i64 %457
  %518 = load i64, ptr %517, align 8, !tbaa !9
  %519 = lshr i64 %518, %459
  %520 = trunc i64 %519 to i32
  %521 = and i32 %520, 1
  %522 = icmp eq i32 %516, %521
  %523 = zext i1 %522 to i32
  %524 = add nuw nsw i32 %450, %523
  %525 = add nuw nsw i32 %516, %448
  %526 = xor i32 %516, 1
  %527 = add nuw nsw i32 %526, %447
  %528 = icmp eq i32 %513, 300
  br i1 %528, label %433, label %445, !llvm.loop !26

529:                                              ; preds = %175, %46, %41, %33, %24, %222, %180, %433
  %530 = phi i32 [ 1, %180 ], [ %444, %433 ], [ 0, %222 ], [ 1, %24 ], [ 1, %33 ], [ %176, %175 ], [ 1, %46 ], [ 1, %41 ]
  ret i32 %530
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read)
declare i32 @strcmp(ptr noundef captures(none), ptr noundef captures(none)) local_unnamed_addr #1

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #2

; Function Attrs: nofree nounwind
declare noalias noundef ptr @fopen(ptr noundef readonly captures(none), ptr noundef readonly captures(none)) local_unnamed_addr #3

; Function Attrs: nofree nounwind
declare noundef i32 @fprintf(ptr noundef captures(none), ptr noundef readonly captures(none), ...) local_unnamed_addr #3

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #2

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #4

; Function Attrs: nofree nounwind
declare noundef i32 @fclose(ptr noundef captures(none)) local_unnamed_addr #3

; Function Attrs: nofree nounwind
declare noundef i32 @printf(ptr noundef readonly captures(none), ...) local_unnamed_addr #3

; Function Attrs: nofree nounwind
declare noundef i32 @fseek(ptr noundef captures(none), i64 noundef, i32 noundef) local_unnamed_addr #3

; Function Attrs: nofree nounwind
declare noundef i64 @ftell(ptr noundef captures(none)) local_unnamed_addr #3

; Function Attrs: mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite, errnomem: write)
declare noalias noundef ptr @malloc(i64 noundef) local_unnamed_addr #5

; Function Attrs: nofree nounwind
declare noundef i64 @fread(ptr noundef writeonly captures(none), i64 noundef, i64 noundef, ptr noundef captures(none)) local_unnamed_addr #3

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read)
declare ptr @strstr(ptr noundef, ptr noundef captures(none)) local_unnamed_addr #1

; Function Attrs: mustprogress nounwind willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite)
declare void @free(ptr allocptr noundef captures(none)) local_unnamed_addr #6

; Function Attrs: nofree nounwind
declare noundef i32 @__isoc99_sscanf(ptr noundef readonly captures(none), ptr noundef readonly captures(none), ...) local_unnamed_addr #3

; Function Attrs: nofree nounwind
declare noundef i32 @puts(ptr noundef readonly captures(none)) local_unnamed_addr #7

; Function Attrs: nofree nounwind
declare noundef i64 @fwrite(ptr noundef readonly captures(none), i64 noundef, i64 noundef, ptr noundef captures(none)) local_unnamed_addr #7

attributes #0 = { nounwind sspstrong uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: read) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #3 = { nofree nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #5 = { mustprogress nofree nounwind willreturn allockind("alloc,uninitialized") allocsize(0) memory(inaccessiblemem: readwrite, errnomem: write) "alloc-family"="malloc" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #6 = { mustprogress nounwind willreturn allockind("free") memory(argmem: readwrite, inaccessiblemem: readwrite) "alloc-family"="malloc" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #7 = { nofree nounwind }
attributes #8 = { nounwind willreturn memory(read) }
attributes #9 = { nounwind allocsize(0) }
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
!10 = !{!"long", !7, i64 0}
!11 = !{!6, !6, i64 0}
!12 = !{!13, !13, i64 0}
!13 = !{!"p1 omnipotent char", !14, i64 0}
!14 = !{!"any pointer", !7, i64 0}
!15 = !{!7, !7, i64 0}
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
