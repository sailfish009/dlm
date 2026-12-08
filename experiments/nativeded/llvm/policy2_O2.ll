; ModuleID = 'src/policy2.c'
source_filename = "src/policy2.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

@.str = private unnamed_addr constant [6 x i8] c"chain\00", align 1
@.str.1 = private unnamed_addr constant [5 x i8] c"tree\00", align 1
@.str.2 = private unnamed_addr constant [5 x i8] c"grid\00", align 1
@.str.3 = private unnamed_addr constant [8 x i8] c"randdag\00", align 1
@.str.4 = private unnamed_addr constant [57 x i8] c"P2 baseline chain=%.1f tree=%.1f grid=%.1f randdag=%.1f\0A\00", align 1
@.str.5 = private unnamed_addr constant [10 x i8] c"P2 arm=%c\00", align 1
@.str.6 = private unnamed_addr constant [29 x i8] c" | %s %.1f (%.1f%%,acc=%d%%)\00", align 1
@.str.8 = private unnamed_addr constant [76 x i8] c"P2-CAPBOUND n=%d (<=DMAX \EC\BA\A1\EC\9D\B4 \EB\AC\BC\EB\A6\B0 \EC\A7\88\EC\9D\98 \EC\88\98; 0 \EC\9D\B4\EB\A9\B4 \EC\BA\A1 \EB\AF\B8\EA\B0\9C\EC\9E\85)\0A\00", align 1
@p2_cap_bound = internal unnamed_addr global i32 0, align 4
@rs = internal unnamed_addr global i64 0, align 8
@memo = internal unnamed_addr global [4032 x i8] zeroinitializer, align 16
@ARMS = internal unnamed_addr constant [3 x [8 x i32]] [[8 x i32] [i32 0, i32 1, i32 5, i32 6, i32 9, i32 -1, i32 0, i32 0], [8 x i32] [i32 0, i32 1, i32 2, i32 3, i32 4, i32 7, i32 -1, i32 0], [8 x i32] [i32 0, i32 1, i32 9, i32 7, i32 8, i32 -1, i32 0, i32 0]], align 16
@W = internal unnamed_addr global [3 x [10 x i32]] zeroinitializer, align 16
@feat = internal unnamed_addr global [10 x double] zeroinitializer, align 16
@adj = internal unnamed_addr global [24 x i64] zeroinitializer, align 16
@indeg = internal unnamed_addr global [24 x double] zeroinitializer, align 16
@odeg = internal unnamed_addr global [24 x double] zeroinitializer, align 16
@rind = internal unnamed_addr global [24 x double] zeroinitializer, align 16
@rode = internal unnamed_addr global [24 x double] zeroinitializer, align 16
@adj2 = internal unnamed_addr global [24 x i64] zeroinitializer, align 16
@expcnt = internal unnamed_addr global i32 0, align 4
@str = private unnamed_addr constant [11 x i8] c"P2-SUMMARY\00", align 1

; Function Attrs: nofree nounwind sspstrong uwtable
define dso_local noundef i32 @main() local_unnamed_addr #0 {
  %1 = alloca i32, align 4
  %2 = alloca i32, align 4
  br label %90

3:                                                ; preds = %287
  call void @llvm.lifetime.start.p0(ptr nonnull %1) #12
  %4 = call fastcc double @eval(i32 noundef 0, i32 noundef -1, ptr noundef %1)
  call void @llvm.lifetime.end.p0(ptr nonnull %1) #12
  call void @llvm.lifetime.start.p0(ptr nonnull %1) #12
  %5 = call fastcc double @eval(i32 noundef 1, i32 noundef -1, ptr noundef %1)
  call void @llvm.lifetime.end.p0(ptr nonnull %1) #12
  call void @llvm.lifetime.start.p0(ptr nonnull %1) #12
  %6 = call fastcc double @eval(i32 noundef 2, i32 noundef -1, ptr noundef %1)
  call void @llvm.lifetime.end.p0(ptr nonnull %1) #12
  call void @llvm.lifetime.start.p0(ptr nonnull %1) #12
  %7 = call fastcc double @eval(i32 noundef 3, i32 noundef -1, ptr noundef %1)
  call void @llvm.lifetime.end.p0(ptr nonnull %1) #12
  %8 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.4, double noundef %4, double noundef %5, double noundef %6, double noundef %7)
  %9 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, i32 noundef 65)
  call void @llvm.lifetime.start.p0(ptr nonnull %2) #12
  %10 = call fastcc double @eval(i32 noundef 0, i32 noundef 0, ptr noundef %2)
  %11 = fsub double %4, %10
  %12 = fdiv double %11, %4
  %13 = fmul double %12, 1.000000e+02
  %14 = load i32, ptr %2, align 4, !tbaa !9
  %15 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.6, ptr noundef nonnull @.str, double noundef %10, double noundef %13, i32 noundef %14)
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #12
  call void @llvm.lifetime.start.p0(ptr nonnull %2) #12
  %16 = call fastcc double @eval(i32 noundef 1, i32 noundef 0, ptr noundef %2)
  %17 = fsub double %5, %16
  %18 = fdiv double %17, %5
  %19 = fmul double %18, 1.000000e+02
  %20 = load i32, ptr %2, align 4, !tbaa !9
  %21 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.6, ptr noundef nonnull @.str.1, double noundef %16, double noundef %19, i32 noundef %20)
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #12
  call void @llvm.lifetime.start.p0(ptr nonnull %2) #12
  %22 = call fastcc double @eval(i32 noundef 2, i32 noundef 0, ptr noundef %2)
  %23 = fsub double %6, %22
  %24 = fdiv double %23, %6
  %25 = fmul double %24, 1.000000e+02
  %26 = load i32, ptr %2, align 4, !tbaa !9
  %27 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.6, ptr noundef nonnull @.str.2, double noundef %22, double noundef %25, i32 noundef %26)
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #12
  call void @llvm.lifetime.start.p0(ptr nonnull %2) #12
  %28 = call fastcc double @eval(i32 noundef 3, i32 noundef 0, ptr noundef %2)
  %29 = fsub double %7, %28
  %30 = fdiv double %29, %7
  %31 = fmul double %30, 1.000000e+02
  %32 = load i32, ptr %2, align 4, !tbaa !9
  %33 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.6, ptr noundef nonnull @.str.3, double noundef %28, double noundef %31, i32 noundef %32)
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #12
  %34 = tail call i32 @putchar(i32 10)
  %35 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, i32 noundef 66)
  call void @llvm.lifetime.start.p0(ptr nonnull %2) #12
  %36 = call fastcc double @eval(i32 noundef 0, i32 noundef 1, ptr noundef %2)
  %37 = fsub double %4, %36
  %38 = fdiv double %37, %4
  %39 = fmul double %38, 1.000000e+02
  %40 = load i32, ptr %2, align 4, !tbaa !9
  %41 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.6, ptr noundef nonnull @.str, double noundef %36, double noundef %39, i32 noundef %40)
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #12
  call void @llvm.lifetime.start.p0(ptr nonnull %2) #12
  %42 = call fastcc double @eval(i32 noundef 1, i32 noundef 1, ptr noundef %2)
  %43 = fsub double %5, %42
  %44 = fdiv double %43, %5
  %45 = fmul double %44, 1.000000e+02
  %46 = load i32, ptr %2, align 4, !tbaa !9
  %47 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.6, ptr noundef nonnull @.str.1, double noundef %42, double noundef %45, i32 noundef %46)
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #12
  call void @llvm.lifetime.start.p0(ptr nonnull %2) #12
  %48 = call fastcc double @eval(i32 noundef 2, i32 noundef 1, ptr noundef %2)
  %49 = fsub double %6, %48
  %50 = fdiv double %49, %6
  %51 = fmul double %50, 1.000000e+02
  %52 = load i32, ptr %2, align 4, !tbaa !9
  %53 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.6, ptr noundef nonnull @.str.2, double noundef %48, double noundef %51, i32 noundef %52)
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #12
  call void @llvm.lifetime.start.p0(ptr nonnull %2) #12
  %54 = call fastcc double @eval(i32 noundef 3, i32 noundef 1, ptr noundef %2)
  %55 = fsub double %7, %54
  %56 = fdiv double %55, %7
  %57 = fmul double %56, 1.000000e+02
  %58 = load i32, ptr %2, align 4, !tbaa !9
  %59 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.6, ptr noundef nonnull @.str.3, double noundef %54, double noundef %57, i32 noundef %58)
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #12
  %60 = tail call i32 @putchar(i32 10)
  %61 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.5, i32 noundef 67)
  call void @llvm.lifetime.start.p0(ptr nonnull %2) #12
  %62 = call fastcc double @eval(i32 noundef 0, i32 noundef 2, ptr noundef %2)
  %63 = fsub double %4, %62
  %64 = fdiv double %63, %4
  %65 = fmul double %64, 1.000000e+02
  %66 = load i32, ptr %2, align 4, !tbaa !9
  %67 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.6, ptr noundef nonnull @.str, double noundef %62, double noundef %65, i32 noundef %66)
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #12
  call void @llvm.lifetime.start.p0(ptr nonnull %2) #12
  %68 = call fastcc double @eval(i32 noundef 1, i32 noundef 2, ptr noundef %2)
  %69 = fsub double %5, %68
  %70 = fdiv double %69, %5
  %71 = fmul double %70, 1.000000e+02
  %72 = load i32, ptr %2, align 4, !tbaa !9
  %73 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.6, ptr noundef nonnull @.str.1, double noundef %68, double noundef %71, i32 noundef %72)
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #12
  call void @llvm.lifetime.start.p0(ptr nonnull %2) #12
  %74 = call fastcc double @eval(i32 noundef 2, i32 noundef 2, ptr noundef %2)
  %75 = fsub double %6, %74
  %76 = fdiv double %75, %6
  %77 = fmul double %76, 1.000000e+02
  %78 = load i32, ptr %2, align 4, !tbaa !9
  %79 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.6, ptr noundef nonnull @.str.2, double noundef %74, double noundef %77, i32 noundef %78)
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #12
  call void @llvm.lifetime.start.p0(ptr nonnull %2) #12
  %80 = call fastcc double @eval(i32 noundef 3, i32 noundef 2, ptr noundef %2)
  %81 = fsub double %7, %80
  %82 = fdiv double %81, %7
  %83 = fmul double %82, 1.000000e+02
  %84 = load i32, ptr %2, align 4, !tbaa !9
  %85 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.6, ptr noundef nonnull @.str.3, double noundef %80, double noundef %83, i32 noundef %84)
  call void @llvm.lifetime.end.p0(ptr nonnull %2) #12
  %86 = tail call i32 @putchar(i32 10)
  %87 = load i32, ptr @p2_cap_bound, align 4, !tbaa !9
  %88 = tail call i32 (ptr, ...) @printf(ptr noundef nonnull dereferenceable(1) @.str.8, i32 noundef %87)
  %89 = tail call i32 @puts(ptr nonnull dereferenceable(1) @str)
  ret i32 0

90:                                               ; preds = %0, %287
  %91 = phi i64 [ 0, %0 ], [ %288, %287 ]
  %92 = getelementptr inbounds nuw [32 x i8], ptr @ARMS, i64 %91
  %93 = getelementptr inbounds nuw [40 x i8], ptr @W, i64 %91
  %94 = getelementptr inbounds nuw i8, ptr %92, i64 8
  %95 = getelementptr inbounds nuw i8, ptr %92, i64 12
  %96 = getelementptr inbounds nuw i8, ptr %92, i64 16
  %97 = icmp eq i64 %91, 1
  %98 = getelementptr inbounds nuw i8, ptr %92, i64 20
  br label %99

99:                                               ; preds = %104, %90
  %100 = phi i64 [ 0, %90 ], [ %105, %104 ]
  %101 = mul nuw nsw i64 %100, 7
  %102 = add nuw nsw i64 %101, 88172645463325252
  store i64 %102, ptr @rs, align 8, !tbaa !10
  tail call fastcc void @build_chain()
  tail call fastcc void @prep()
  %103 = load i64, ptr @rs, align 8, !tbaa !10
  br label %107

104:                                              ; preds = %137
  %105 = add nuw nsw i64 %100, 1
  %106 = icmp eq i64 %105, 10
  br i1 %106, label %287, label %99, !llvm.loop !12

107:                                              ; preds = %137, %99
  %108 = phi i32 [ 0, %99 ], [ %138, %137 ]
  %109 = phi i64 [ %103, %99 ], [ %127, %137 ]
  %110 = shl i64 %109, 13
  %111 = xor i64 %110, %109
  %112 = lshr i64 %111, 7
  %113 = xor i64 %112, %111
  %114 = shl i64 %113, 17
  %115 = xor i64 %114, %113
  %116 = lshr i64 %115, 11
  %117 = uitofp nneg i64 %116 to double
  %118 = fmul nnan double %117, f0x3CA0000000000000
  %119 = fmul nnan double %118, 2.200000e+01
  %120 = fptosi double %119 to i32
  %121 = add nsw i32 %120, 1
  %122 = shl i64 %115, 13
  %123 = xor i64 %122, %115
  %124 = lshr i64 %123, 7
  %125 = xor i64 %124, %123
  %126 = shl i64 %125, 17
  %127 = xor i64 %126, %125
  store i64 %127, ptr @rs, align 8, !tbaa !10
  %128 = lshr i64 %127, 11
  %129 = uitofp nneg i64 %128 to double
  %130 = fmul nnan double %129, f0x3CA0000000000000
  %131 = sub i32 23, %120
  %132 = sitofp i32 %131 to double
  %133 = fmul double %130, %132
  %134 = fptosi double %133 to i32
  %135 = add nsw i32 %121, %134
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(4032) @memo, i8 -1, i64 4032, i1 false), !tbaa !14
  store i32 0, ptr @expcnt, align 4, !tbaa !9
  %136 = tail call fastcc range(i32 -128, 128) i32 @dfs(i32 noundef %120, i32 noundef %135, i32 noundef 6, i32 noundef -1)
  br label %140

137:                                              ; preds = %284
  %138 = add nuw nsw i32 %108, 1
  %139 = icmp eq i32 %138, 8
  br i1 %139, label %104, label %107, !llvm.loop !15

140:                                              ; preds = %284, %107
  %141 = phi i64 [ 0, %107 ], [ %285, %284 ]
  %142 = getelementptr inbounds nuw i8, ptr @memo, i64 %141
  %143 = load i8, ptr %142, align 1, !tbaa !14
  %144 = icmp eq i8 %143, -1
  br i1 %144, label %284, label %145

145:                                              ; preds = %140
  %146 = trunc i64 %141 to i16
  %147 = urem i16 %146, 7
  %148 = udiv i16 %146, 7
  %149 = udiv i16 %146, 168
  %150 = urem i16 %148, 24
  %151 = uitofp nneg i16 %147 to double
  %152 = fdiv double %151, 6.000000e+00
  store double %152, ptr @feat, align 16, !tbaa !16
  %153 = zext nneg i16 %149 to i64
  %154 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %153
  %155 = load i64, ptr %154, align 8, !tbaa !10
  %156 = shl nuw nsw i64 1, %153
  %157 = and i64 %155, %156
  %158 = icmp eq i64 %157, 0
  %159 = select i1 %158, double 0.000000e+00, double 1.000000e+00
  store double %159, ptr getelementptr inbounds nuw (i8, ptr @feat, i64 8), align 8, !tbaa !16
  %160 = zext nneg i16 %150 to i64
  %161 = shl nuw nsw i64 1, %160
  %162 = and i64 %155, %161
  %163 = icmp eq i64 %162, 0
  %164 = select i1 %163, double 0.000000e+00, double 1.000000e+00
  store double %164, ptr getelementptr inbounds nuw (i8, ptr @feat, i64 16), align 16, !tbaa !16
  %165 = getelementptr inbounds nuw [8 x i8], ptr @adj2, i64 %153
  %166 = load i64, ptr %165, align 8, !tbaa !10
  %167 = and i64 %166, %156
  %168 = icmp eq i64 %167, 0
  %169 = select i1 %168, double 0.000000e+00, double 1.000000e+00
  store double %169, ptr getelementptr inbounds nuw (i8, ptr @feat, i64 24), align 8, !tbaa !16
  %170 = and i64 %166, %161
  %171 = icmp eq i64 %170, 0
  %172 = select i1 %171, double 0.000000e+00, double 1.000000e+00
  store double %172, ptr getelementptr inbounds nuw (i8, ptr @feat, i64 32), align 16, !tbaa !16
  %173 = getelementptr inbounds nuw [8 x i8], ptr @indeg, i64 %153
  %174 = load double, ptr %173, align 8, !tbaa !16
  %175 = getelementptr inbounds nuw [8 x i8], ptr @odeg, i64 %153
  %176 = load double, ptr %175, align 8, !tbaa !16
  %177 = insertelement <2 x double> poison, double %174, i64 0
  %178 = insertelement <2 x double> %177, double %176, i64 1
  %179 = fdiv <2 x double> %178, splat (double 2.400000e+01)
  store <2 x double> %179, ptr getelementptr inbounds nuw (i8, ptr @feat, i64 40), align 8, !tbaa !16
  %180 = getelementptr inbounds nuw [8 x i8], ptr @rind, i64 %153
  %181 = load double, ptr %180, align 8, !tbaa !16
  store double %181, ptr getelementptr inbounds nuw (i8, ptr @feat, i64 56), align 8, !tbaa !16
  %182 = getelementptr inbounds nuw [8 x i8], ptr @rode, i64 %153
  %183 = load double, ptr %182, align 8, !tbaa !16
  store double %183, ptr getelementptr inbounds nuw (i8, ptr @feat, i64 64), align 16, !tbaa !16
  store double 0.000000e+00, ptr getelementptr inbounds nuw (i8, ptr @feat, i64 72), align 8, !tbaa !16
  %184 = load <2 x i32>, ptr %93, align 8, !tbaa !9
  %185 = load i32, ptr %94, align 8, !tbaa !9
  %186 = zext nneg i32 %185 to i64
  %187 = getelementptr inbounds nuw [8 x i8], ptr @feat, i64 %186
  %188 = load double, ptr %187, align 8, !tbaa !16
  %189 = getelementptr inbounds nuw [4 x i8], ptr %93, i64 %186
  %190 = load i32, ptr %189, align 4, !tbaa !9
  %191 = load i32, ptr %95, align 4, !tbaa !9
  %192 = zext nneg i32 %191 to i64
  %193 = getelementptr inbounds nuw [8 x i8], ptr @feat, i64 %192
  %194 = load double, ptr %193, align 8, !tbaa !16
  %195 = getelementptr inbounds nuw [4 x i8], ptr %93, i64 %192
  %196 = load i32, ptr %195, align 4, !tbaa !9
  %197 = shufflevector <2 x i32> %184, <2 x i32> poison, <4 x i32> <i32 0, i32 1, i32 poison, i32 poison>
  %198 = insertelement <4 x i32> %197, i32 %190, i64 2
  %199 = insertelement <4 x i32> %198, i32 %196, i64 3
  %200 = sitofp <4 x i32> %199 to <4 x double>
  %201 = insertelement <4 x double> poison, double %152, i64 0
  %202 = insertelement <4 x double> %201, double %159, i64 1
  %203 = insertelement <4 x double> %202, double %188, i64 2
  %204 = insertelement <4 x double> %203, double %194, i64 3
  %205 = fmul <4 x double> %204, %200
  %206 = fdiv <4 x double> %205, splat (double 1.000000e+03)
  %207 = extractelement <4 x double> %206, i64 0
  %208 = fadd double %207, 0.000000e+00
  %209 = extractelement <4 x double> %206, i64 1
  %210 = fadd double %208, %209
  %211 = extractelement <4 x double> %206, i64 2
  %212 = fadd double %210, %211
  %213 = extractelement <4 x double> %206, i64 3
  %214 = fadd double %212, %213
  %215 = load i32, ptr %96, align 16, !tbaa !9
  %216 = zext nneg i32 %215 to i64
  %217 = getelementptr inbounds nuw [4 x i8], ptr %93, i64 %216
  %218 = load i32, ptr %217, align 4, !tbaa !9
  %219 = sitofp i32 %218 to double
  %220 = getelementptr inbounds nuw [8 x i8], ptr @feat, i64 %216
  %221 = load double, ptr %220, align 8, !tbaa !16
  %222 = fmul double %221, %219
  %223 = fdiv double %222, 1.000000e+03
  %224 = fadd double %214, %223
  br i1 %97, label %225, label %236

225:                                              ; preds = %145
  %226 = load i32, ptr %98, align 4, !tbaa !9
  %227 = zext nneg i32 %226 to i64
  %228 = getelementptr inbounds nuw [4 x i8], ptr %93, i64 %227
  %229 = load i32, ptr %228, align 4, !tbaa !9
  %230 = sitofp i32 %229 to double
  %231 = getelementptr inbounds nuw [8 x i8], ptr @feat, i64 %227
  %232 = load double, ptr %231, align 8, !tbaa !16
  %233 = fmul double %232, %230
  %234 = fdiv double %233, 1.000000e+03
  %235 = fadd double %224, %234
  br label %236

236:                                              ; preds = %225, %145
  %237 = phi double [ %235, %225 ], [ %224, %145 ]
  %238 = fneg double %237
  %239 = tail call double @exp(double noundef %238) #12
  %240 = fadd double %239, 1.000000e+00
  %241 = fdiv double 1.000000e+00, %240
  %242 = icmp eq i8 %143, 1
  %243 = uitofp i1 %242 to double
  %244 = fsub double %243, %241
  %245 = insertelement <2 x double> poison, double %152, i64 0
  %246 = insertelement <2 x double> %245, double %159, i64 1
  %247 = insertelement <2 x double> poison, double %244, i64 0
  %248 = shufflevector <2 x double> %247, <2 x double> poison, <2 x i32> zeroinitializer
  %249 = fmul <2 x double> %246, %248
  %250 = fmul <2 x double> %249, splat (double 5.000000e-02)
  %251 = fmul <2 x double> %250, splat (double 1.000000e+03)
  %252 = fptosi <2 x double> %251 to <2 x i32>
  %253 = add nsw <2 x i32> %184, %252
  store <2 x i32> %253, ptr %93, align 8, !tbaa !9
  %254 = fmul double %188, %244
  %255 = fmul double %254, 5.000000e-02
  %256 = fmul double %255, 1.000000e+03
  %257 = fptosi double %256 to i32
  %258 = load i32, ptr %189, align 4, !tbaa !9
  %259 = add nsw i32 %258, %257
  store i32 %259, ptr %189, align 4, !tbaa !9
  %260 = fmul double %194, %244
  %261 = fmul double %260, 5.000000e-02
  %262 = fmul double %261, 1.000000e+03
  %263 = fptosi double %262 to i32
  %264 = load i32, ptr %195, align 4, !tbaa !9
  %265 = add nsw i32 %264, %263
  store i32 %265, ptr %195, align 4, !tbaa !9
  %266 = fmul double %221, %244
  %267 = fmul double %266, 5.000000e-02
  %268 = fmul double %267, 1.000000e+03
  %269 = fptosi double %268 to i32
  %270 = load i32, ptr %217, align 4, !tbaa !9
  %271 = add nsw i32 %270, %269
  store i32 %271, ptr %217, align 4, !tbaa !9
  br i1 %97, label %272, label %284

272:                                              ; preds = %236
  %273 = load i32, ptr %98, align 4, !tbaa !9
  %274 = zext nneg i32 %273 to i64
  %275 = getelementptr inbounds nuw [8 x i8], ptr @feat, i64 %274
  %276 = load double, ptr %275, align 8, !tbaa !16
  %277 = fmul double %244, %276
  %278 = fmul double %277, 5.000000e-02
  %279 = fmul double %278, 1.000000e+03
  %280 = fptosi double %279 to i32
  %281 = getelementptr inbounds nuw [4 x i8], ptr %93, i64 %274
  %282 = load i32, ptr %281, align 4, !tbaa !9
  %283 = add nsw i32 %282, %280
  store i32 %283, ptr %281, align 4, !tbaa !9
  br label %284

284:                                              ; preds = %272, %236, %140
  %285 = add nuw nsw i64 %141, 1
  %286 = icmp eq i64 %285, 4032
  br i1 %286, label %137, label %140, !llvm.loop !18

287:                                              ; preds = %104
  %288 = add nuw nsw i64 %91, 1
  %289 = icmp eq i64 %288, 3
  br i1 %289, label %3, label %90, !llvm.loop !19
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nofree nosync nounwind sspstrong memory(readwrite, inaccessiblemem: none, target_mem: none) uwtable
define internal fastcc double @eval(i32 noundef range(i32 -2147483648, 4) %0, i32 noundef range(i32 -2147483648, 3) %1, ptr nofree noundef nonnull writeonly captures(none) %2) unnamed_addr #2 {
  %4 = load i32, ptr @p2_cap_bound, align 4
  br label %9

5:                                                ; preds = %106
  %6 = mul nsw i32 %360, 100
  %7 = sdiv i32 %6, 40
  store i32 %7, ptr %2, align 4, !tbaa !9
  %8 = fdiv double %344, 4.000000e+01
  ret double %8

9:                                                ; preds = %3, %106
  %10 = phi i64 [ 0, %3 ], [ %107, %106 ]
  %11 = phi double [ 0.000000e+00, %3 ], [ %344, %106 ]
  %12 = phi i32 [ 0, %3 ], [ %360, %106 ]
  %13 = phi i32 [ %4, %3 ], [ %356, %106 ]
  %14 = mul nuw nsw i64 %10, 37
  %15 = add nuw nsw i64 %14, 88172645463325352
  store i64 %15, ptr @rs, align 8, !tbaa !10
  switch i32 %0, label %43 [
    i32 0, label %16
    i32 1, label %18
    i32 2, label %42
  ]

16:                                               ; preds = %9
  tail call fastcc void @build_chain()
  %17 = load i64, ptr @rs, align 8, !tbaa !10
  br label %104

18:                                               ; preds = %9
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(192) @adj, i8 0, i64 192, i1 false)
  br label %19

19:                                               ; preds = %19, %18
  %20 = phi i64 [ 1, %18 ], [ %40, %19 ]
  %21 = phi i64 [ %15, %18 ], [ %27, %19 ]
  %22 = shl i64 %21, 13
  %23 = xor i64 %22, %21
  %24 = lshr i64 %23, 7
  %25 = xor i64 %24, %23
  %26 = shl i64 %25, 17
  %27 = xor i64 %26, %25
  %28 = lshr i64 %27, 11
  %29 = uitofp nneg i64 %28 to double
  %30 = fmul nnan double %29, f0x3CA0000000000000
  %31 = trunc nuw nsw i64 %20 to i32
  %32 = uitofp nneg i32 %31 to double
  %33 = fmul double %30, %32
  %34 = fptosi double %33 to i32
  %35 = shl nuw nsw i64 1, %20
  %36 = sext i32 %34 to i64
  %37 = getelementptr inbounds [8 x i8], ptr @adj, i64 %36
  %38 = load i64, ptr %37, align 8, !tbaa !10
  %39 = or i64 %38, %35
  store i64 %39, ptr %37, align 8, !tbaa !10
  %40 = add nuw nsw i64 %20, 1
  %41 = icmp eq i64 %40, 24
  br i1 %41, label %104, label %19, !llvm.loop !20

42:                                               ; preds = %9
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(16) getelementptr inbounds nuw (i8, ptr @adj, i64 176), i8 0, i64 16, i1 false)
  store i64 66, ptr @adj, align 16, !tbaa !10
  store i64 132, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 8), align 8, !tbaa !10
  store i64 264, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 16), align 16, !tbaa !10
  store i64 528, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 24), align 8, !tbaa !10
  store i64 1056, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 32), align 16, !tbaa !10
  store i64 2048, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 40), align 8, !tbaa !10
  store i64 4224, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 48), align 16, !tbaa !10
  store i64 8448, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 56), align 8, !tbaa !10
  store i64 16896, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 64), align 16, !tbaa !10
  store i64 33792, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 72), align 8, !tbaa !10
  store i64 67584, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 80), align 16, !tbaa !10
  store i64 131072, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 88), align 8, !tbaa !10
  store i64 270336, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 96), align 16, !tbaa !10
  store i64 540672, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 104), align 8, !tbaa !10
  store i64 1081344, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 112), align 16, !tbaa !10
  store i64 2162688, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 120), align 8, !tbaa !10
  store i64 4325376, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 128), align 16, !tbaa !10
  store i64 8388608, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 136), align 8, !tbaa !10
  store i64 524288, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 144), align 16, !tbaa !10
  store i64 1048576, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 152), align 8, !tbaa !10
  store i64 2097152, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 160), align 16, !tbaa !10
  store i64 4194304, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 168), align 8, !tbaa !10
  store i64 8388608, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 176), align 16, !tbaa !10
  br label %104

43:                                               ; preds = %9
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(192) @adj, i8 0, i64 192, i1 false)
  br label %76

44:                                               ; preds = %101
  store i64 %92, ptr @rs, align 8, !tbaa !10
  br label %45

45:                                               ; preds = %76, %44
  %46 = phi i64 [ %92, %44 ], [ %79, %76 ]
  %47 = add nuw nsw i64 %78, 1
  %48 = icmp eq i64 %80, 24
  br i1 %48, label %49, label %76, !llvm.loop !21

49:                                               ; preds = %45
  %50 = load <2 x i64>, ptr @adj, align 16, !tbaa !10
  %51 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 16), align 16, !tbaa !10
  %52 = or <2 x i64> %50, <i64 2, i64 4>
  %53 = or <2 x i64> %51, <i64 8, i64 16>
  store <2 x i64> %52, ptr @adj, align 16, !tbaa !10
  store <2 x i64> %53, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 16), align 16, !tbaa !10
  %54 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 32), align 16, !tbaa !10
  %55 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 48), align 16, !tbaa !10
  %56 = or <2 x i64> %54, <i64 32, i64 64>
  %57 = or <2 x i64> %55, <i64 128, i64 256>
  store <2 x i64> %56, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 32), align 16, !tbaa !10
  store <2 x i64> %57, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 48), align 16, !tbaa !10
  %58 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 64), align 16, !tbaa !10
  %59 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 80), align 16, !tbaa !10
  %60 = or <2 x i64> %58, <i64 512, i64 1024>
  %61 = or <2 x i64> %59, <i64 2048, i64 4096>
  store <2 x i64> %60, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 64), align 16, !tbaa !10
  store <2 x i64> %61, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 80), align 16, !tbaa !10
  %62 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 96), align 16, !tbaa !10
  %63 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 112), align 16, !tbaa !10
  %64 = or <2 x i64> %62, <i64 8192, i64 16384>
  %65 = or <2 x i64> %63, <i64 32768, i64 65536>
  store <2 x i64> %64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 96), align 16, !tbaa !10
  store <2 x i64> %65, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 112), align 16, !tbaa !10
  %66 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 128), align 16, !tbaa !10
  %67 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 144), align 16, !tbaa !10
  %68 = or <2 x i64> %66, <i64 131072, i64 262144>
  %69 = or <2 x i64> %67, <i64 524288, i64 1048576>
  store <2 x i64> %68, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 128), align 16, !tbaa !10
  store <2 x i64> %69, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 144), align 16, !tbaa !10
  %70 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 160), align 16, !tbaa !10
  %71 = or i64 %70, 2097152
  store i64 %71, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 160), align 16, !tbaa !10
  %72 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 168), align 8, !tbaa !10
  %73 = or i64 %72, 4194304
  store i64 %73, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 168), align 8, !tbaa !10
  %74 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 176), align 16, !tbaa !10
  %75 = or i64 %74, 8388608
  store i64 %75, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 176), align 16, !tbaa !10
  br label %104

76:                                               ; preds = %45, %43
  %77 = phi i64 [ 0, %43 ], [ %80, %45 ]
  %78 = phi i64 [ 1, %43 ], [ %47, %45 ]
  %79 = phi i64 [ %15, %43 ], [ %46, %45 ]
  %80 = add nuw nsw i64 %77, 1
  %81 = icmp samesign ult i64 %77, 23
  br i1 %81, label %82, label %45

82:                                               ; preds = %76
  %83 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %77
  br label %84

84:                                               ; preds = %101, %82
  %85 = phi i64 [ %78, %82 ], [ %102, %101 ]
  %86 = phi i64 [ %79, %82 ], [ %92, %101 ]
  %87 = shl i64 %86, 13
  %88 = xor i64 %87, %86
  %89 = lshr i64 %88, 7
  %90 = xor i64 %89, %88
  %91 = shl i64 %90, 17
  %92 = xor i64 %91, %90
  %93 = lshr i64 %92, 11
  %94 = uitofp nneg i64 %93 to double
  %95 = fmul nnan double %94, f0x3CA0000000000000
  %96 = fcmp olt double %95, 1.800000e-01
  br i1 %96, label %97, label %101

97:                                               ; preds = %84
  %98 = shl nuw nsw i64 1, %85
  %99 = load i64, ptr %83, align 8, !tbaa !10
  %100 = or i64 %99, %98
  store i64 %100, ptr %83, align 8, !tbaa !10
  br label %101

101:                                              ; preds = %97, %84
  %102 = add nuw nsw i64 %85, 1
  %103 = icmp eq i64 %102, 24
  br i1 %103, label %44, label %84, !llvm.loop !22

104:                                              ; preds = %19, %49, %42, %16
  %105 = phi i64 [ %17, %16 ], [ %46, %49 ], [ %15, %42 ], [ %27, %19 ]
  tail call fastcc void @prep()
  br label %109

106:                                              ; preds = %355
  %107 = add nuw nsw i64 %10, 1
  %108 = icmp eq i64 %107, 5
  br i1 %108, label %5, label %9, !llvm.loop !23

109:                                              ; preds = %104, %355
  %110 = phi i32 [ %13, %104 ], [ %356, %355 ]
  %111 = phi double [ %11, %104 ], [ %344, %355 ]
  %112 = phi i32 [ %12, %104 ], [ %360, %355 ]
  %113 = phi i32 [ 0, %104 ], [ %361, %355 ]
  %114 = phi i64 [ %105, %104 ], [ %133, %355 ]
  %115 = phi i32 [ %13, %104 ], [ %357, %355 ]
  %116 = shl i64 %114, 13
  %117 = xor i64 %116, %114
  %118 = lshr i64 %117, 7
  %119 = xor i64 %118, %117
  %120 = shl i64 %119, 17
  %121 = xor i64 %120, %119
  %122 = lshr i64 %121, 11
  %123 = uitofp nneg i64 %122 to double
  %124 = fmul nnan double %123, f0x3CA0000000000000
  %125 = fmul nnan double %124, 2.200000e+01
  %126 = fptosi double %125 to i32
  %127 = add nsw i32 %126, 1
  %128 = shl i64 %121, 13
  %129 = xor i64 %128, %121
  %130 = lshr i64 %129, 7
  %131 = xor i64 %130, %129
  %132 = shl i64 %131, 17
  %133 = xor i64 %132, %131
  store i64 %133, ptr @rs, align 8, !tbaa !10
  %134 = lshr i64 %133, 11
  %135 = uitofp nneg i64 %134 to double
  %136 = fmul nnan double %135, f0x3CA0000000000000
  %137 = sub i32 23, %126
  %138 = sitofp i32 %137 to double
  %139 = fmul double %136, %138
  %140 = fptosi double %139 to i32
  %141 = add nsw i32 %127, %140
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(4032) @memo, i8 -1, i64 4032, i1 false), !tbaa !14
  store i32 0, ptr @expcnt, align 4, !tbaa !9
  %142 = tail call fastcc range(i32 -128, 128) i32 @dfs(i32 noundef %126, i32 noundef %141, i32 noundef 6, i32 noundef range(i32 -2147483648, 3) %1)
  %143 = load i32, ptr @expcnt, align 4, !tbaa !9
  %144 = zext nneg i32 %126 to i64
  %145 = shl nuw i64 1, %144
  br label %146

146:                                              ; preds = %146, %109
  %147 = phi i64 [ %145, %109 ], [ %151, %146 ]
  %148 = phi i64 [ 0, %109 ], [ %154, %146 ]
  %149 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %147, i1 true)
  %150 = add i64 %147, -1
  %151 = and i64 %150, %147
  %152 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %149
  %153 = load i64, ptr %152, align 8, !tbaa !10
  %154 = or i64 %153, %148
  %155 = icmp eq i64 %151, 0
  br i1 %155, label %156, label %146, !llvm.loop !24

156:                                              ; preds = %146
  %157 = xor i64 %145, -1
  %158 = and i64 %154, %157
  %159 = or i64 %154, %145
  %160 = icmp eq i64 %158, 0
  br i1 %160, label %233, label %161

161:                                              ; preds = %156, %161
  %162 = phi i64 [ %166, %161 ], [ %158, %156 ]
  %163 = phi i64 [ %169, %161 ], [ 0, %156 ]
  %164 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %162, i1 true)
  %165 = add i64 %162, -1
  %166 = and i64 %165, %162
  %167 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %164
  %168 = load i64, ptr %167, align 8, !tbaa !10
  %169 = or i64 %168, %163
  %170 = icmp eq i64 %166, 0
  br i1 %170, label %171, label %161, !llvm.loop !24

171:                                              ; preds = %161
  %172 = xor i64 %159, -1
  %173 = and i64 %169, %172
  %174 = or i64 %169, %159
  %175 = icmp eq i64 %173, 0
  br i1 %175, label %233, label %176

176:                                              ; preds = %171, %176
  %177 = phi i64 [ %181, %176 ], [ %173, %171 ]
  %178 = phi i64 [ %184, %176 ], [ 0, %171 ]
  %179 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %177, i1 true)
  %180 = add i64 %177, -1
  %181 = and i64 %180, %177
  %182 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %179
  %183 = load i64, ptr %182, align 8, !tbaa !10
  %184 = or i64 %183, %178
  %185 = icmp eq i64 %181, 0
  br i1 %185, label %186, label %176, !llvm.loop !24

186:                                              ; preds = %176
  %187 = xor i64 %174, -1
  %188 = and i64 %184, %187
  %189 = or i64 %184, %174
  %190 = icmp eq i64 %188, 0
  br i1 %190, label %233, label %191

191:                                              ; preds = %186, %191
  %192 = phi i64 [ %196, %191 ], [ %188, %186 ]
  %193 = phi i64 [ %199, %191 ], [ 0, %186 ]
  %194 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %192, i1 true)
  %195 = add i64 %192, -1
  %196 = and i64 %195, %192
  %197 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %194
  %198 = load i64, ptr %197, align 8, !tbaa !10
  %199 = or i64 %198, %193
  %200 = icmp eq i64 %196, 0
  br i1 %200, label %201, label %191, !llvm.loop !24

201:                                              ; preds = %191
  %202 = xor i64 %189, -1
  %203 = and i64 %199, %202
  %204 = or i64 %199, %189
  %205 = icmp eq i64 %203, 0
  br i1 %205, label %233, label %206

206:                                              ; preds = %201, %206
  %207 = phi i64 [ %211, %206 ], [ %203, %201 ]
  %208 = phi i64 [ %214, %206 ], [ 0, %201 ]
  %209 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %207, i1 true)
  %210 = add i64 %207, -1
  %211 = and i64 %210, %207
  %212 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %209
  %213 = load i64, ptr %212, align 8, !tbaa !10
  %214 = or i64 %213, %208
  %215 = icmp eq i64 %211, 0
  br i1 %215, label %216, label %206, !llvm.loop !24

216:                                              ; preds = %206
  %217 = xor i64 %204, -1
  %218 = and i64 %214, %217
  %219 = or i64 %214, %204
  %220 = icmp eq i64 %218, 0
  br i1 %220, label %233, label %221

221:                                              ; preds = %216, %221
  %222 = phi i64 [ %226, %221 ], [ %218, %216 ]
  %223 = phi i64 [ %229, %221 ], [ 0, %216 ]
  %224 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %222, i1 true)
  %225 = add i64 %222, -1
  %226 = and i64 %225, %222
  %227 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %224
  %228 = load i64, ptr %227, align 8, !tbaa !10
  %229 = or i64 %228, %223
  %230 = icmp eq i64 %226, 0
  br i1 %230, label %231, label %221, !llvm.loop !24

231:                                              ; preds = %221
  %232 = or i64 %229, %219
  br label %233

233:                                              ; preds = %156, %171, %186, %201, %216, %231
  %234 = phi i64 [ %159, %156 ], [ %174, %171 ], [ %189, %186 ], [ %204, %201 ], [ %219, %216 ], [ %232, %231 ]
  br label %235

235:                                              ; preds = %235, %233
  %236 = phi i64 [ %145, %233 ], [ %240, %235 ]
  %237 = phi i64 [ 0, %233 ], [ %243, %235 ]
  %238 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %236, i1 true)
  %239 = add i64 %236, -1
  %240 = and i64 %239, %236
  %241 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %238
  %242 = load i64, ptr %241, align 8, !tbaa !10
  %243 = or i64 %242, %237
  %244 = icmp eq i64 %240, 0
  br i1 %244, label %245, label %235, !llvm.loop !24

245:                                              ; preds = %235
  %246 = xor i64 %145, -1
  %247 = and i64 %243, %246
  %248 = or i64 %243, %145
  %249 = icmp eq i64 %247, 0
  br i1 %249, label %322, label %250

250:                                              ; preds = %245, %250
  %251 = phi i64 [ %255, %250 ], [ %247, %245 ]
  %252 = phi i64 [ %258, %250 ], [ 0, %245 ]
  %253 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %251, i1 true)
  %254 = add i64 %251, -1
  %255 = and i64 %254, %251
  %256 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %253
  %257 = load i64, ptr %256, align 8, !tbaa !10
  %258 = or i64 %257, %252
  %259 = icmp eq i64 %255, 0
  br i1 %259, label %260, label %250, !llvm.loop !24

260:                                              ; preds = %250
  %261 = xor i64 %248, -1
  %262 = and i64 %258, %261
  %263 = or i64 %258, %248
  %264 = icmp eq i64 %262, 0
  br i1 %264, label %322, label %265

265:                                              ; preds = %260, %265
  %266 = phi i64 [ %270, %265 ], [ %262, %260 ]
  %267 = phi i64 [ %273, %265 ], [ 0, %260 ]
  %268 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %266, i1 true)
  %269 = add i64 %266, -1
  %270 = and i64 %269, %266
  %271 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %268
  %272 = load i64, ptr %271, align 8, !tbaa !10
  %273 = or i64 %272, %267
  %274 = icmp eq i64 %270, 0
  br i1 %274, label %275, label %265, !llvm.loop !24

275:                                              ; preds = %265
  %276 = xor i64 %263, -1
  %277 = and i64 %273, %276
  %278 = or i64 %273, %263
  %279 = icmp eq i64 %277, 0
  br i1 %279, label %322, label %280

280:                                              ; preds = %275, %280
  %281 = phi i64 [ %285, %280 ], [ %277, %275 ]
  %282 = phi i64 [ %288, %280 ], [ 0, %275 ]
  %283 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %281, i1 true)
  %284 = add i64 %281, -1
  %285 = and i64 %284, %281
  %286 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %283
  %287 = load i64, ptr %286, align 8, !tbaa !10
  %288 = or i64 %287, %282
  %289 = icmp eq i64 %285, 0
  br i1 %289, label %290, label %280, !llvm.loop !24

290:                                              ; preds = %280
  %291 = xor i64 %278, -1
  %292 = and i64 %288, %291
  %293 = or i64 %288, %278
  %294 = icmp eq i64 %292, 0
  br i1 %294, label %322, label %295

295:                                              ; preds = %290, %295
  %296 = phi i64 [ %300, %295 ], [ %292, %290 ]
  %297 = phi i64 [ %303, %295 ], [ 0, %290 ]
  %298 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %296, i1 true)
  %299 = add i64 %296, -1
  %300 = and i64 %299, %296
  %301 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %298
  %302 = load i64, ptr %301, align 8, !tbaa !10
  %303 = or i64 %302, %297
  %304 = icmp eq i64 %300, 0
  br i1 %304, label %305, label %295, !llvm.loop !24

305:                                              ; preds = %295
  %306 = xor i64 %293, -1
  %307 = and i64 %303, %306
  %308 = or i64 %303, %293
  %309 = icmp eq i64 %307, 0
  br i1 %309, label %322, label %310

310:                                              ; preds = %305, %310
  %311 = phi i64 [ %315, %310 ], [ %307, %305 ]
  %312 = phi i64 [ %318, %310 ], [ 0, %305 ]
  %313 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %311, i1 true)
  %314 = add i64 %311, -1
  %315 = and i64 %314, %311
  %316 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %313
  %317 = load i64, ptr %316, align 8, !tbaa !10
  %318 = or i64 %317, %312
  %319 = icmp eq i64 %315, 0
  br i1 %319, label %320, label %310, !llvm.loop !24

320:                                              ; preds = %310
  %321 = or i64 %318, %308
  br label %322

322:                                              ; preds = %320, %305, %290, %275, %260, %245
  %323 = phi i64 [ %248, %245 ], [ %263, %260 ], [ %278, %275 ], [ %293, %290 ], [ %308, %305 ], [ %321, %320 ]
  br label %324

324:                                              ; preds = %322, %337
  %325 = phi i64 [ %339, %337 ], [ %145, %322 ]
  %326 = phi i64 [ %341, %337 ], [ %145, %322 ]
  br label %327

327:                                              ; preds = %327, %324
  %328 = phi i64 [ %325, %324 ], [ %332, %327 ]
  %329 = phi i64 [ 0, %324 ], [ %335, %327 ]
  %330 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %328, i1 true)
  %331 = add i64 %328, -1
  %332 = and i64 %331, %328
  %333 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %330
  %334 = load i64, ptr %333, align 8, !tbaa !10
  %335 = or i64 %334, %329
  %336 = icmp eq i64 %332, 0
  br i1 %336, label %337, label %327, !llvm.loop !25

337:                                              ; preds = %327
  %338 = xor i64 %326, -1
  %339 = and i64 %335, %338
  %340 = icmp eq i64 %339, 0
  %341 = or i64 %335, %326
  br i1 %340, label %342, label %324

342:                                              ; preds = %337
  %343 = sitofp i32 %143 to double
  %344 = fadd double %111, %343
  %345 = zext nneg i32 %141 to i64
  %346 = lshr i64 %234, %345
  %347 = trunc i64 %346 to i32
  %348 = and i32 %347, 1
  %349 = xor i64 %326, %323
  %350 = shl nuw i64 1, %345
  %351 = and i64 %349, %350
  %352 = icmp eq i64 %351, 0
  br i1 %352, label %355, label %353

353:                                              ; preds = %342
  %354 = add nsw i32 %115, 1
  store i32 %354, ptr @p2_cap_bound, align 4, !tbaa !9
  br label %355

355:                                              ; preds = %353, %342
  %356 = phi i32 [ %354, %353 ], [ %110, %342 ]
  %357 = phi i32 [ %354, %353 ], [ %115, %342 ]
  %358 = icmp eq i32 %142, %348
  %359 = zext i1 %358 to i32
  %360 = add nsw i32 %112, %359
  %361 = add nuw nsw i32 %113, 1
  %362 = icmp eq i32 %361, 8
  br i1 %362, label %106, label %109, !llvm.loop !26
}

; Function Attrs: nofree nounwind
declare noundef i32 @printf(ptr noundef readonly captures(none), ...) local_unnamed_addr #3

; Function Attrs: nofree norecurse nosync nounwind sspstrong memory(readwrite, argmem: none, inaccessiblemem: none, target_mem: none) uwtable
define internal fastcc void @build_chain() unnamed_addr #4 {
  tail call void @llvm.memset.p0.i64(ptr noundef nonnull align 16 dereferenceable(192) @adj, i8 0, i64 192, i1 false)
  %1 = load <2 x i64>, ptr @adj, align 16, !tbaa !10
  %2 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 16), align 16, !tbaa !10
  %3 = or <2 x i64> %1, <i64 2, i64 4>
  %4 = or <2 x i64> %2, <i64 8, i64 16>
  store <2 x i64> %3, ptr @adj, align 16, !tbaa !10
  store <2 x i64> %4, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 16), align 16, !tbaa !10
  %5 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 32), align 16, !tbaa !10
  %6 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 48), align 16, !tbaa !10
  %7 = or <2 x i64> %5, <i64 32, i64 64>
  %8 = or <2 x i64> %6, <i64 128, i64 256>
  store <2 x i64> %7, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 32), align 16, !tbaa !10
  store <2 x i64> %8, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 48), align 16, !tbaa !10
  %9 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 64), align 16, !tbaa !10
  %10 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 80), align 16, !tbaa !10
  %11 = or <2 x i64> %9, <i64 512, i64 1024>
  %12 = or <2 x i64> %10, <i64 2048, i64 4096>
  store <2 x i64> %11, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 64), align 16, !tbaa !10
  store <2 x i64> %12, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 80), align 16, !tbaa !10
  %13 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 96), align 16, !tbaa !10
  %14 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 112), align 16, !tbaa !10
  %15 = or <2 x i64> %13, <i64 8192, i64 16384>
  %16 = or <2 x i64> %14, <i64 32768, i64 65536>
  store <2 x i64> %15, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 96), align 16, !tbaa !10
  store <2 x i64> %16, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 112), align 16, !tbaa !10
  %17 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 128), align 16, !tbaa !10
  %18 = load <2 x i64>, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 144), align 16, !tbaa !10
  %19 = or <2 x i64> %17, <i64 131072, i64 262144>
  %20 = or <2 x i64> %18, <i64 524288, i64 1048576>
  store <2 x i64> %19, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 128), align 16, !tbaa !10
  store <2 x i64> %20, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 144), align 16, !tbaa !10
  %21 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 160), align 16, !tbaa !10
  %22 = or i64 %21, 2097152
  store i64 %22, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 160), align 16, !tbaa !10
  %23 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 168), align 8, !tbaa !10
  %24 = or i64 %23, 4194304
  store i64 %24, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 168), align 8, !tbaa !10
  %25 = load i64, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 176), align 16, !tbaa !10
  %26 = or i64 %25, 8388608
  store i64 %26, ptr getelementptr inbounds nuw (i8, ptr @adj, i64 176), align 16, !tbaa !10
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
  store i64 %38, ptr @rs, align 8, !tbaa !10
  %39 = lshr i64 %38, 11
  %40 = uitofp nneg i64 %39 to double
  %41 = fmul nnan double %40, f0x3CA0000000000000
  %42 = fcmp olt double %41, 5.000000e-01
  br i1 %42, label %43, label %48

43:                                               ; preds = %32
  %44 = shl nuw nsw i64 8, %29
  %45 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %29
  %46 = load i64, ptr %45, align 8, !tbaa !10
  %47 = or i64 %46, %44
  store i64 %47, ptr %45, align 8, !tbaa !10
  br label %48

48:                                               ; preds = %28, %32, %43
  %49 = phi i64 [ %30, %28 ], [ %38, %32 ], [ %38, %43 ]
  %50 = add nuw nsw i64 %29, 1
  %51 = icmp eq i64 %50, 24
  br i1 %51, label %53, label %28, !llvm.loop !27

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
  store i64 %63, ptr @rs, align 8, !tbaa !10
  %64 = lshr i64 %63, 11
  %65 = uitofp nneg i64 %64 to double
  %66 = fmul nnan double %65, f0x3CA0000000000000
  %67 = fcmp olt double %66, 5.000000e-01
  br i1 %67, label %68, label %73

68:                                               ; preds = %57
  %69 = shl nuw nsw i64 32, %54
  %70 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %54
  %71 = load i64, ptr %70, align 8, !tbaa !10
  %72 = or i64 %71, %69
  store i64 %72, ptr %70, align 8, !tbaa !10
  br label %73

73:                                               ; preds = %53, %57, %68
  %74 = phi i64 [ %55, %53 ], [ %63, %57 ], [ %63, %68 ]
  %75 = add nuw nsw i64 %54, 1
  %76 = icmp eq i64 %75, 24
  br i1 %76, label %52, label %53, !llvm.loop !28
}

; Function Attrs: nofree norecurse nosync nounwind sspstrong memory(readwrite, argmem: none, inaccessiblemem: none, target_mem: none) uwtable
define internal fastcc void @prep() unnamed_addr #4 {
  br label %1

1:                                                ; preds = %0, %10
  %2 = phi i64 [ 0, %0 ], [ %11, %10 ]
  %3 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %2
  %4 = load i64, ptr %3, align 8, !tbaa !10
  %5 = getelementptr inbounds nuw [8 x i8], ptr @indeg, i64 %2
  store double 0.000000e+00, ptr %5, align 8, !tbaa !16
  %6 = tail call range(i64 0, 65) i64 @llvm.ctpop.i64(i64 %4)
  %7 = trunc nuw nsw i64 %6 to i32
  %8 = uitofp nneg i32 %7 to double
  %9 = getelementptr inbounds nuw [8 x i8], ptr @odeg, i64 %2
  store double %8, ptr %9, align 8, !tbaa !16
  br label %38

10:                                               ; preds = %56
  %11 = add nuw nsw i64 %2, 1
  %12 = icmp eq i64 %11, 24
  br i1 %12, label %13, label %1, !llvm.loop !29

13:                                               ; preds = %10
  %14 = load <2 x double>, ptr @indeg, align 16, !tbaa !16
  %15 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 16), align 16, !tbaa !16
  %16 = load <2 x double>, ptr @odeg, align 16, !tbaa !16
  %17 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 16), align 16, !tbaa !16
  %18 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 32), align 16, !tbaa !16
  %19 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 48), align 16, !tbaa !16
  %20 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 32), align 16, !tbaa !16
  %21 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 48), align 16, !tbaa !16
  %22 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 64), align 16, !tbaa !16
  %23 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 80), align 16, !tbaa !16
  %24 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 64), align 16, !tbaa !16
  %25 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 80), align 16, !tbaa !16
  %26 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 96), align 16, !tbaa !16
  %27 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 112), align 16, !tbaa !16
  %28 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 96), align 16, !tbaa !16
  %29 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 112), align 16, !tbaa !16
  %30 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 128), align 16, !tbaa !16
  %31 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 144), align 16, !tbaa !16
  %32 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 128), align 16, !tbaa !16
  %33 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 144), align 16, !tbaa !16
  %34 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 160), align 16, !tbaa !16
  %35 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @indeg, i64 176), align 16, !tbaa !16
  %36 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 160), align 16, !tbaa !16
  %37 = load <2 x double>, ptr getelementptr inbounds nuw (i8, ptr @odeg, i64 176), align 16, !tbaa !16
  br label %59

38:                                               ; preds = %56, %1
  %39 = phi i64 [ 0, %1 ], [ %57, %56 ]
  %40 = shl nuw nsw i64 1, %39
  %41 = and i64 %40, %4
  %42 = icmp eq i64 %41, 0
  br i1 %42, label %47, label %43

43:                                               ; preds = %38
  %44 = getelementptr inbounds nuw [8 x i8], ptr @indeg, i64 %39
  %45 = load double, ptr %44, align 16, !tbaa !16
  %46 = fadd double %45, 1.000000e+00
  store double %46, ptr %44, align 16, !tbaa !16
  br label %47

47:                                               ; preds = %38, %43
  %48 = shl nuw nsw i64 2, %39
  %49 = and i64 %48, %4
  %50 = icmp eq i64 %49, 0
  br i1 %50, label %56, label %51

51:                                               ; preds = %47
  %52 = getelementptr inbounds nuw [8 x i8], ptr @indeg, i64 %39
  %53 = getelementptr inbounds nuw i8, ptr %52, i64 8
  %54 = load double, ptr %53, align 8, !tbaa !16
  %55 = fadd double %54, 1.000000e+00
  store double %55, ptr %53, align 8, !tbaa !16
  br label %56

56:                                               ; preds = %51, %47
  %57 = add nuw nsw i64 %39, 2
  %58 = icmp eq i64 %57, 24
  br i1 %58, label %10, label %38, !llvm.loop !30

59:                                               ; preds = %13, %59
  %60 = phi i64 [ %150, %59 ], [ 0, %13 ]
  %61 = getelementptr inbounds nuw [8 x i8], ptr @odeg, i64 %60
  %62 = load double, ptr %61, align 8, !tbaa !16
  %63 = insertelement <2 x double> poison, double %62, i64 0
  %64 = shufflevector <2 x double> %63, <2 x double> poison, <2 x i32> zeroinitializer
  %65 = getelementptr inbounds nuw [8 x i8], ptr @indeg, i64 %60
  %66 = load double, ptr %65, align 8, !tbaa !16
  %67 = insertelement <2 x double> poison, double %66, i64 0
  %68 = shufflevector <2 x double> %67, <2 x double> poison, <2 x i32> zeroinitializer
  %69 = fcmp olt <2 x double> %14, %68
  %70 = fcmp olt <2 x double> %15, %68
  %71 = zext <2 x i1> %69 to <2 x i32>
  %72 = zext <2 x i1> %70 to <2 x i32>
  %73 = fcmp olt <2 x double> %16, %64
  %74 = fcmp olt <2 x double> %17, %64
  %75 = zext <2 x i1> %73 to <2 x i32>
  %76 = zext <2 x i1> %74 to <2 x i32>
  %77 = fcmp olt <2 x double> %18, %68
  %78 = fcmp olt <2 x double> %19, %68
  %79 = zext <2 x i1> %77 to <2 x i32>
  %80 = zext <2 x i1> %78 to <2 x i32>
  %81 = add nuw nsw <2 x i32> %71, %79
  %82 = add nuw nsw <2 x i32> %72, %80
  %83 = fcmp olt <2 x double> %20, %64
  %84 = fcmp olt <2 x double> %21, %64
  %85 = zext <2 x i1> %83 to <2 x i32>
  %86 = zext <2 x i1> %84 to <2 x i32>
  %87 = add nuw nsw <2 x i32> %75, %85
  %88 = add nuw nsw <2 x i32> %76, %86
  %89 = fcmp olt <2 x double> %22, %68
  %90 = fcmp olt <2 x double> %23, %68
  %91 = zext <2 x i1> %89 to <2 x i32>
  %92 = zext <2 x i1> %90 to <2 x i32>
  %93 = add nuw nsw <2 x i32> %81, %91
  %94 = add nuw nsw <2 x i32> %82, %92
  %95 = fcmp olt <2 x double> %24, %64
  %96 = fcmp olt <2 x double> %25, %64
  %97 = zext <2 x i1> %95 to <2 x i32>
  %98 = zext <2 x i1> %96 to <2 x i32>
  %99 = add nuw nsw <2 x i32> %87, %97
  %100 = add nuw nsw <2 x i32> %88, %98
  %101 = fcmp olt <2 x double> %26, %68
  %102 = fcmp olt <2 x double> %27, %68
  %103 = zext <2 x i1> %101 to <2 x i32>
  %104 = zext <2 x i1> %102 to <2 x i32>
  %105 = add nuw nsw <2 x i32> %93, %103
  %106 = add nuw nsw <2 x i32> %94, %104
  %107 = fcmp olt <2 x double> %28, %64
  %108 = fcmp olt <2 x double> %29, %64
  %109 = zext <2 x i1> %107 to <2 x i32>
  %110 = zext <2 x i1> %108 to <2 x i32>
  %111 = add nuw nsw <2 x i32> %99, %109
  %112 = add nuw nsw <2 x i32> %100, %110
  %113 = fcmp olt <2 x double> %30, %68
  %114 = fcmp olt <2 x double> %31, %68
  %115 = zext <2 x i1> %113 to <2 x i32>
  %116 = zext <2 x i1> %114 to <2 x i32>
  %117 = add nuw nsw <2 x i32> %105, %115
  %118 = add nuw nsw <2 x i32> %106, %116
  %119 = fcmp olt <2 x double> %32, %64
  %120 = fcmp olt <2 x double> %33, %64
  %121 = zext <2 x i1> %119 to <2 x i32>
  %122 = zext <2 x i1> %120 to <2 x i32>
  %123 = add nuw nsw <2 x i32> %111, %121
  %124 = add nuw nsw <2 x i32> %112, %122
  %125 = fcmp olt <2 x double> %34, %68
  %126 = fcmp olt <2 x double> %35, %68
  %127 = zext <2 x i1> %125 to <2 x i32>
  %128 = zext <2 x i1> %126 to <2 x i32>
  %129 = add nuw nsw <2 x i32> %117, %127
  %130 = add nuw nsw <2 x i32> %118, %128
  %131 = fcmp olt <2 x double> %36, %64
  %132 = fcmp olt <2 x double> %37, %64
  %133 = zext <2 x i1> %131 to <2 x i32>
  %134 = zext <2 x i1> %132 to <2 x i32>
  %135 = add nuw nsw <2 x i32> %123, %133
  %136 = add nuw nsw <2 x i32> %124, %134
  %137 = add nuw nsw <2 x i32> %130, %129
  %138 = tail call i32 @llvm.vector.reduce.add.v2i32(<2 x i32> %137)
  %139 = add nuw nsw <2 x i32> %136, %135
  %140 = tail call i32 @llvm.vector.reduce.add.v2i32(<2 x i32> %139)
  %141 = getelementptr inbounds nuw [8 x i8], ptr @rind, i64 %60
  %142 = uitofp nneg i32 %140 to double
  %143 = uitofp nneg i32 %138 to double
  %144 = insertelement <2 x double> poison, double %143, i64 0
  %145 = insertelement <2 x double> %144, double %142, i64 1
  %146 = fdiv <2 x double> %145, splat (double 2.300000e+01)
  %147 = extractelement <2 x double> %146, i64 0
  store double %147, ptr %141, align 8, !tbaa !16
  %148 = getelementptr inbounds nuw [8 x i8], ptr @rode, i64 %60
  %149 = extractelement <2 x double> %146, i64 1
  store double %149, ptr %148, align 8, !tbaa !16
  %150 = add nuw nsw i64 %60, 1
  %151 = icmp eq i64 %150, 24
  br i1 %151, label %153, label %59, !llvm.loop !31

152:                                              ; preds = %168
  ret void

153:                                              ; preds = %59, %168
  %154 = phi i64 [ %171, %168 ], [ 0, %59 ]
  %155 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %154
  %156 = load i64, ptr %155, align 8, !tbaa !10
  %157 = icmp eq i64 %156, 0
  br i1 %157, label %168, label %158

158:                                              ; preds = %153, %158
  %159 = phi i64 [ %163, %158 ], [ %156, %153 ]
  %160 = phi i64 [ %166, %158 ], [ 0, %153 ]
  %161 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %159, i1 true)
  %162 = add i64 %159, -1
  %163 = and i64 %162, %159
  %164 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %161
  %165 = load i64, ptr %164, align 8, !tbaa !10
  %166 = or i64 %165, %160
  %167 = icmp eq i64 %163, 0
  br i1 %167, label %168, label %158, !llvm.loop !32

168:                                              ; preds = %158, %153
  %169 = phi i64 [ 0, %153 ], [ %166, %158 ]
  %170 = getelementptr inbounds nuw [8 x i8], ptr @adj2, i64 %154
  store i64 %169, ptr %170, align 8, !tbaa !10
  %171 = add nuw nsw i64 %154, 1
  %172 = icmp eq i64 %171, 24
  br i1 %172, label %152, label %153, !llvm.loop !33
}

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(errnomem: write)
declare double @exp(double noundef) local_unnamed_addr #5

; Function Attrs: mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: write)
declare void @llvm.memset.p0.i64(ptr writeonly captures(none), i8, i64, i1 immarg) #6

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.ctpop.i64(i64) #7

; Function Attrs: mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare i64 @llvm.cttz.i64(i64, i1 immarg) #8

; Function Attrs: nofree nosync nounwind sspstrong memory(readwrite, argmem: none, inaccessiblemem: none, target_mem: none) uwtable
define internal fastcc range(i32 -128, 128) i32 @dfs(i32 noundef %0, i32 noundef %1, i32 noundef range(i32 -1, 7) %2, i32 noundef range(i32 -2147483648, 3) %3) unnamed_addr #9 {
  %5 = alloca [24 x i32], align 16
  %6 = alloca [24 x i32], align 16
  %7 = mul nsw i32 %0, 24
  %8 = add nsw i32 %7, %1
  %9 = mul nsw i32 %8, 7
  %10 = add nsw i32 %9, %2
  %11 = sext i32 %10 to i64
  %12 = getelementptr inbounds i8, ptr @memo, i64 %11
  %13 = load i8, ptr %12, align 1, !tbaa !14
  %14 = icmp eq i8 %13, -1
  br i1 %14, label %17, label %15

15:                                               ; preds = %4
  %16 = sext i8 %13 to i32
  br label %199

17:                                               ; preds = %4
  %18 = load i32, ptr @expcnt, align 4, !tbaa !9
  %19 = add nsw i32 %18, 1
  store i32 %19, ptr @expcnt, align 4, !tbaa !9
  %20 = icmp eq i32 %2, 0
  br i1 %20, label %21, label %25

21:                                               ; preds = %17
  %22 = icmp eq i32 %0, %1
  %23 = zext i1 %22 to i32
  %24 = zext i1 %22 to i8
  store i8 %24, ptr %12, align 1, !tbaa !14
  br label %199

25:                                               ; preds = %17
  %26 = sext i32 %0 to i64
  %27 = getelementptr inbounds [8 x i8], ptr @adj, i64 %26
  %28 = load i64, ptr %27, align 8, !tbaa !10
  %29 = zext nneg i32 %1 to i64
  %30 = shl nuw i64 1, %29
  %31 = and i64 %28, %30
  %32 = icmp eq i64 %31, 0
  br i1 %32, label %34, label %33

33:                                               ; preds = %25
  store i8 1, ptr %12, align 1, !tbaa !14
  br label %199

34:                                               ; preds = %25
  %35 = icmp slt i32 %2, 2
  br i1 %35, label %36, label %37

36:                                               ; preds = %34
  store i8 0, ptr %12, align 1, !tbaa !14
  br label %199

37:                                               ; preds = %34
  %38 = lshr i32 %2, 1
  call void @llvm.lifetime.start.p0(ptr nonnull %5) #12
  call void @llvm.lifetime.start.p0(ptr nonnull %6) #12
  %39 = uitofp nneg i32 %38 to double
  %40 = fdiv double %39, 6.000000e+00
  store double %40, ptr @feat, align 16, !tbaa !16
  %41 = getelementptr inbounds [8 x i8], ptr @adj2, i64 %26
  %42 = load i64, ptr %41, align 8, !tbaa !10
  %43 = icmp slt i32 %3, 0
  %44 = zext nneg i32 %3 to i64
  %45 = getelementptr inbounds nuw [32 x i8], ptr @ARMS, i64 %44
  %46 = getelementptr inbounds nuw [40 x i8], ptr @W, i64 %44
  %47 = getelementptr inbounds nuw i8, ptr %45, i64 8
  %48 = getelementptr inbounds nuw i8, ptr %45, i64 12
  %49 = getelementptr inbounds nuw i8, ptr %45, i64 16
  %50 = icmp eq i32 %3, 1
  %51 = getelementptr inbounds nuw i8, ptr %45, i64 20
  %52 = insertelement <4 x double> poison, double %40, i64 0
  br label %56

53:                                               ; preds = %150
  %54 = sub nsw i32 %2, %38
  %55 = icmp sgt i32 %3, -1
  br i1 %55, label %155, label %179

56:                                               ; preds = %37, %150
  %57 = phi i64 [ 0, %37 ], [ %153, %150 ]
  %58 = getelementptr inbounds nuw [4 x i8], ptr %5, i64 %57
  %59 = trunc nuw nsw i64 %57 to i32
  store i32 %59, ptr %58, align 4, !tbaa !9
  %60 = shl nuw nsw i64 1, %57
  %61 = and i64 %60, %28
  %62 = icmp eq i64 %61, 0
  %63 = select i1 %62, double 0.000000e+00, double 1.000000e+00
  store double %63, ptr getelementptr inbounds nuw (i8, ptr @feat, i64 8), align 8, !tbaa !16
  %64 = getelementptr inbounds nuw [8 x i8], ptr @adj, i64 %57
  %65 = load i64, ptr %64, align 8, !tbaa !10
  %66 = and i64 %65, %30
  %67 = icmp eq i64 %66, 0
  %68 = select i1 %67, double 0.000000e+00, double 1.000000e+00
  store double %68, ptr getelementptr inbounds nuw (i8, ptr @feat, i64 16), align 16, !tbaa !16
  %69 = and i64 %42, %60
  %70 = icmp eq i64 %69, 0
  %71 = select i1 %70, double 0.000000e+00, double 1.000000e+00
  store double %71, ptr getelementptr inbounds nuw (i8, ptr @feat, i64 24), align 8, !tbaa !16
  %72 = getelementptr inbounds nuw [8 x i8], ptr @adj2, i64 %57
  %73 = load i64, ptr %72, align 8, !tbaa !10
  %74 = and i64 %73, %30
  %75 = icmp eq i64 %74, 0
  %76 = select i1 %75, double 0.000000e+00, double 1.000000e+00
  store double %76, ptr getelementptr inbounds nuw (i8, ptr @feat, i64 32), align 16, !tbaa !16
  %77 = getelementptr inbounds nuw [8 x i8], ptr @indeg, i64 %57
  %78 = load double, ptr %77, align 8, !tbaa !16
  %79 = getelementptr inbounds nuw [8 x i8], ptr @odeg, i64 %57
  %80 = load double, ptr %79, align 8, !tbaa !16
  %81 = insertelement <2 x double> poison, double %78, i64 0
  %82 = insertelement <2 x double> %81, double %80, i64 1
  %83 = fdiv <2 x double> %82, splat (double 2.400000e+01)
  store <2 x double> %83, ptr getelementptr inbounds nuw (i8, ptr @feat, i64 40), align 8, !tbaa !16
  %84 = getelementptr inbounds nuw [8 x i8], ptr @rind, i64 %57
  %85 = load double, ptr %84, align 8, !tbaa !16
  store double %85, ptr getelementptr inbounds nuw (i8, ptr @feat, i64 56), align 8, !tbaa !16
  %86 = getelementptr inbounds nuw [8 x i8], ptr @rode, i64 %57
  %87 = load double, ptr %86, align 8, !tbaa !16
  store double %87, ptr getelementptr inbounds nuw (i8, ptr @feat, i64 64), align 16, !tbaa !16
  %88 = trunc i64 %57 to i32
  %89 = sub i32 %0, %88
  %90 = sitofp i32 %89 to double
  %91 = tail call double @llvm.fabs.f64(double %90)
  %92 = fdiv double %91, 2.400000e+01
  store double %92, ptr getelementptr inbounds nuw (i8, ptr @feat, i64 72), align 8, !tbaa !16
  br i1 %43, label %150, label %93

93:                                               ; preds = %56
  %94 = load i32, ptr %47, align 8, !tbaa !9
  %95 = zext nneg i32 %94 to i64
  %96 = getelementptr inbounds nuw [8 x i8], ptr @feat, i64 %95
  %97 = load double, ptr %96, align 8, !tbaa !16
  %98 = getelementptr inbounds nuw [4 x i8], ptr %46, i64 %95
  %99 = load i32, ptr %98, align 4, !tbaa !9
  %100 = load i32, ptr %48, align 4, !tbaa !9
  %101 = zext nneg i32 %100 to i64
  %102 = getelementptr inbounds nuw [8 x i8], ptr @feat, i64 %101
  %103 = load double, ptr %102, align 8, !tbaa !16
  %104 = getelementptr inbounds nuw [4 x i8], ptr %46, i64 %101
  %105 = load i32, ptr %104, align 4, !tbaa !9
  %106 = load <2 x i32>, ptr %46, align 8, !tbaa !9
  %107 = insertelement <4 x i32> poison, i32 %99, i64 2
  %108 = insertelement <4 x i32> %107, i32 %105, i64 3
  %109 = shufflevector <2 x i32> %106, <2 x i32> poison, <4 x i32> <i32 0, i32 1, i32 poison, i32 poison>
  %110 = shufflevector <4 x i32> %109, <4 x i32> %108, <4 x i32> <i32 0, i32 1, i32 6, i32 7>
  %111 = sitofp <4 x i32> %110 to <4 x double>
  %112 = insertelement <4 x double> %52, double %63, i64 1
  %113 = insertelement <4 x double> %112, double %97, i64 2
  %114 = insertelement <4 x double> %113, double %103, i64 3
  %115 = fmul <4 x double> %114, %111
  %116 = fdiv <4 x double> %115, splat (double 1.000000e+03)
  %117 = extractelement <4 x double> %116, i64 0
  %118 = fadd double %117, 0.000000e+00
  %119 = extractelement <4 x double> %116, i64 1
  %120 = fadd double %118, %119
  %121 = extractelement <4 x double> %116, i64 2
  %122 = fadd double %120, %121
  %123 = extractelement <4 x double> %116, i64 3
  %124 = fadd double %122, %123
  %125 = load i32, ptr %49, align 16, !tbaa !9
  %126 = zext nneg i32 %125 to i64
  %127 = getelementptr inbounds nuw [4 x i8], ptr %46, i64 %126
  %128 = load i32, ptr %127, align 4, !tbaa !9
  %129 = sitofp i32 %128 to double
  %130 = getelementptr inbounds nuw [8 x i8], ptr @feat, i64 %126
  %131 = load double, ptr %130, align 8, !tbaa !16
  %132 = fmul double %131, %129
  %133 = fdiv double %132, 1.000000e+03
  %134 = fadd double %124, %133
  br i1 %50, label %135, label %146

135:                                              ; preds = %93
  %136 = load i32, ptr %51, align 4, !tbaa !9
  %137 = zext nneg i32 %136 to i64
  %138 = getelementptr inbounds nuw [4 x i8], ptr %46, i64 %137
  %139 = load i32, ptr %138, align 4, !tbaa !9
  %140 = sitofp i32 %139 to double
  %141 = getelementptr inbounds nuw [8 x i8], ptr @feat, i64 %137
  %142 = load double, ptr %141, align 8, !tbaa !16
  %143 = fmul double %142, %140
  %144 = fdiv double %143, 1.000000e+03
  %145 = fadd double %134, %144
  br label %146

146:                                              ; preds = %93, %135
  %147 = phi double [ %145, %135 ], [ %134, %93 ]
  %148 = fmul double %147, 1.000000e+03
  %149 = fptosi double %148 to i32
  br label %150

150:                                              ; preds = %56, %146
  %151 = phi i32 [ %149, %146 ], [ 0, %56 ]
  %152 = getelementptr inbounds nuw [4 x i8], ptr %6, i64 %57
  store i32 %151, ptr %152, align 4, !tbaa !9
  %153 = add nuw nsw i64 %57, 1
  %154 = icmp eq i64 %153, 24
  br i1 %154, label %53, label %56, !llvm.loop !34

155:                                              ; preds = %53, %173
  %156 = phi i64 [ %177, %173 ], [ 1, %53 ]
  %157 = getelementptr inbounds nuw [4 x i8], ptr %5, i64 %156
  %158 = load i32, ptr %157, align 4, !tbaa !9
  %159 = getelementptr inbounds nuw [4 x i8], ptr %6, i64 %156
  %160 = load i32, ptr %159, align 4, !tbaa !9
  br label %161

161:                                              ; preds = %155, %167
  %162 = phi i64 [ %156, %155 ], [ %163, %167 ]
  %163 = add nsw i64 %162, -1
  %164 = getelementptr inbounds nuw [4 x i8], ptr %6, i64 %163
  %165 = load i32, ptr %164, align 4, !tbaa !9
  %166 = icmp slt i32 %165, %160
  br i1 %166, label %167, label %173

167:                                              ; preds = %161
  %168 = getelementptr inbounds nuw [4 x i8], ptr %5, i64 %163
  %169 = load i32, ptr %168, align 4, !tbaa !9
  %170 = getelementptr inbounds nuw [4 x i8], ptr %5, i64 %162
  store i32 %169, ptr %170, align 4, !tbaa !9
  %171 = getelementptr inbounds nuw [4 x i8], ptr %6, i64 %162
  store i32 %165, ptr %171, align 4, !tbaa !9
  %172 = icmp sgt i64 %162, 1
  br i1 %172, label %161, label %173, !llvm.loop !35

173:                                              ; preds = %167, %161
  %174 = phi i64 [ 0, %167 ], [ %162, %161 ]
  %175 = getelementptr inbounds [4 x i8], ptr %5, i64 %174
  store i32 %158, ptr %175, align 4, !tbaa !9
  %176 = getelementptr inbounds [4 x i8], ptr %6, i64 %174
  store i32 %160, ptr %176, align 4, !tbaa !9
  %177 = add nuw nsw i64 %156, 1
  %178 = icmp eq i64 %177, 24
  br i1 %178, label %179, label %155, !llvm.loop !36

179:                                              ; preds = %173, %53
  br label %180

180:                                              ; preds = %179, %193
  %181 = phi i64 [ %194, %193 ], [ 0, %179 ]
  %182 = getelementptr inbounds nuw [4 x i8], ptr %5, i64 %181
  %183 = load i32, ptr %182, align 4, !tbaa !9
  %184 = icmp eq i32 %183, %0
  %185 = icmp eq i32 %183, %1
  %186 = or i1 %184, %185
  br i1 %186, label %193, label %187

187:                                              ; preds = %180
  %188 = tail call fastcc i32 @dfs(i32 noundef %0, i32 noundef %183, i32 noundef %38, i32 noundef %3)
  %189 = icmp eq i32 %188, 0
  br i1 %189, label %193, label %190

190:                                              ; preds = %187
  %191 = tail call fastcc i32 @dfs(i32 noundef %183, i32 noundef %1, i32 noundef %54, i32 noundef %3)
  %192 = icmp eq i32 %191, 0
  br i1 %192, label %193, label %196

193:                                              ; preds = %180, %190, %187
  %194 = add nuw nsw i64 %181, 1
  %195 = icmp eq i64 %194, 24
  br i1 %195, label %196, label %180, !llvm.loop !37

196:                                              ; preds = %193, %190
  %197 = phi i8 [ 1, %190 ], [ 0, %193 ]
  %198 = phi i32 [ 1, %190 ], [ 0, %193 ]
  store i8 %197, ptr %12, align 1, !tbaa !14
  call void @llvm.lifetime.end.p0(ptr nonnull %6) #12
  call void @llvm.lifetime.end.p0(ptr nonnull %5) #12
  br label %199

199:                                              ; preds = %196, %36, %33, %21, %15
  %200 = phi i32 [ %16, %15 ], [ %23, %21 ], [ 1, %33 ], [ 0, %36 ], [ %198, %196 ]
  ret i32 %200
}

; Function Attrs: mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare double @llvm.fabs.f64(double) #7

; Function Attrs: nofree nounwind
declare noundef i32 @puts(ptr noundef readonly captures(none)) local_unnamed_addr #10

; Function Attrs: nofree nounwind
declare noundef i32 @putchar(i32 noundef) local_unnamed_addr #10

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.vector.reduce.add.v2i32(<2 x i32>) #11

attributes #0 = { nofree nounwind sspstrong uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #2 = { nofree nosync nounwind sspstrong memory(readwrite, inaccessiblemem: none, target_mem: none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nofree nounwind "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nofree norecurse nosync nounwind sspstrong memory(readwrite, argmem: none, inaccessiblemem: none, target_mem: none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #5 = { mustprogress nocallback nofree nosync nounwind willreturn memory(errnomem: write) "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #6 = { mustprogress nocallback nofree nosync nounwind willreturn memory(argmem: write) }
attributes #7 = { mustprogress nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #8 = { mustprogress nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #9 = { nofree nosync nounwind sspstrong memory(readwrite, argmem: none, inaccessiblemem: none, target_mem: none) uwtable "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cmov,+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #10 = { nofree nounwind }
attributes #11 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #12 = { nounwind }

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
!9 = !{!6, !6, i64 0}
!10 = !{!11, !11, i64 0}
!11 = !{!"long", !7, i64 0}
!12 = distinct !{!12, !13}
!13 = !{!"llvm.loop.mustprogress"}
!14 = !{!7, !7, i64 0}
!15 = distinct !{!15, !13}
!16 = !{!17, !17, i64 0}
!17 = !{!"double", !7, i64 0}
!18 = distinct !{!18, !13}
!19 = distinct !{!19, !13}
!20 = distinct !{!20, !13}
!21 = distinct !{!21, !13}
!22 = distinct !{!22, !13}
!23 = distinct !{!23, !13}
!24 = distinct !{!24, !13}
!25 = distinct !{!25, !13}
!26 = distinct !{!26, !13}
!27 = distinct !{!27, !13}
!28 = distinct !{!28, !13}
!29 = distinct !{!29, !13}
!30 = distinct !{!30, !13}
!31 = distinct !{!31, !13}
!32 = distinct !{!32, !13}
!33 = distinct !{!33, !13}
!34 = distinct !{!34, !13}
!35 = distinct !{!35, !13}
!36 = distinct !{!36, !13}
!37 = distinct !{!37, !13}
