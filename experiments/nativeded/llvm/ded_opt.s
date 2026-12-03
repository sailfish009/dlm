	.att_syntax
	.file	"ded.c"
	.text
	.globl	main                            # -- Begin function main
	.prefalign	4, .Lfunc_end0, nop
	.type	main,@function
main:                                   # @main
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	subq	$368, %rsp                      # imm = 0x170
	movq	%fs:40, %rax
	movq	%rax, -8(%rbp)
	movl	$0, -340(%rbp)
	movl	%edi, -348(%rbp)
	movq	%rsi, -360(%rbp)
	callq	build_fixture
	cmpl	$3, -348(%rbp)
	jl	.LBB0_3
# %bb.1:
	movq	-360(%rbp), %rax
	movq	8(%rax), %rdi
	movabsq	$.L.str, %rsi
	callq	strcmp@PLT
	cmpl	$0, %eax
	jne	.LBB0_3
# %bb.2:
	movq	-360(%rbp), %rax
	movq	16(%rax), %rdi
	callq	emit_maru
	movl	$0, -340(%rbp)
	jmp	.LBB0_17
.LBB0_3:
	movl	$0, -316(%rbp)
	movl	$0, -336(%rbp)
	leaq	-48(%rbp), %rdi
	movabsq	$.L__const.emit_maru.qs, %rsi
	movl	$36, %edx
	callq	memcpy@PLT
	movl	$0, -312(%rbp)
.LBB0_4:                                # =>This Inner Loop Header: Depth=1
	cmpl	$3, -312(%rbp)
	jge	.LBB0_16
# %bb.5:                                #   in Loop: Header=BB0_4 Depth=1
	movslq	-312(%rbp), %rax
	leaq	-48(%rbp), %rcx
	imulq	$12, %rax, %rax
	addq	%rax, %rcx
	movl	(%rcx), %eax
	movl	%eax, -332(%rbp)
	movslq	-312(%rbp), %rax
	leaq	-48(%rbp), %rcx
	imulq	$12, %rax, %rax
	addq	%rax, %rcx
	movl	4(%rcx), %eax
	movl	%eax, -328(%rbp)
	movslq	-312(%rbp), %rax
	leaq	-48(%rbp), %rcx
	imulq	$12, %rax, %rax
	addq	%rax, %rcx
	movl	8(%rcx), %eax
	movl	%eax, -324(%rbp)
	movl	-332(%rbp), %edi
	movl	-324(%rbp), %esi
	callq	reach_from
	movq	%rax, -368(%rbp)
	movq	-368(%rbp), %rax
	movl	-328(%rbp), %ecx
                                        # kill: def $cl killed $rcx
	shrq	%cl, %rax
	andq	$1, %rax
	movl	%eax, -320(%rbp)
	movl	$0, -308(%rbp)
	cmpl	$0, -320(%rbp)
	je	.LBB0_7
# %bb.6:                                #   in Loop: Header=BB0_4 Depth=1
	movl	-332(%rbp), %edi
	movl	-328(%rbp), %esi
	movl	-324(%rbp), %edx
	leaq	-304(%rbp), %rcx
	leaq	-308(%rbp), %r8
	callq	make_cert
	jmp	.LBB0_8
.LBB0_7:                                #   in Loop: Header=BB0_4 Depth=1
	xorl	%eax, %eax
	jmp	.LBB0_8
.LBB0_8:                                #   in Loop: Header=BB0_4 Depth=1
	movl	%eax, -344(%rbp)
	cmpl	$0, -320(%rbp)
	je	.LBB0_10
# %bb.9:                                #   in Loop: Header=BB0_4 Depth=1
	movl	-336(%rbp), %eax
	addl	$1, %eax
	movl	%eax, -336(%rbp)
.LBB0_10:                               #   in Loop: Header=BB0_4 Depth=1
	movl	-344(%rbp), %ecx
	xorl	%eax, %eax
	cmpl	-320(%rbp), %ecx
	jne	.LBB0_14
# %bb.11:                               #   in Loop: Header=BB0_4 Depth=1
	movb	$1, %al
	cmpl	$0, -344(%rbp)
	je	.LBB0_13
# %bb.12:                               #   in Loop: Header=BB0_4 Depth=1
	movl	-332(%rbp), %edi
	movl	-328(%rbp), %esi
	movl	-324(%rbp), %edx
	leaq	-304(%rbp), %rcx
	movl	-308(%rbp), %r8d
	callq	check_cert
	cmpl	$0, %eax
	setne	%al
.LBB0_13:                               #   in Loop: Header=BB0_4 Depth=1
.LBB0_14:                               #   in Loop: Header=BB0_4 Depth=1
	andb	$1, %al
	movzbl	%al, %eax
	addl	-316(%rbp), %eax
	movl	%eax, -316(%rbp)
# %bb.15:                               #   in Loop: Header=BB0_4 Depth=1
	movl	-312(%rbp), %eax
	addl	$1, %eax
	movl	%eax, -312(%rbp)
	jmp	.LBB0_4
.LBB0_16:
	movl	-316(%rbp), %esi
	movl	-336(%rbp), %edx
	movabsq	$.L.str.1, %rdi
	movb	$0, %al
	callq	printf@PLT
	movl	-316(%rbp), %eax
	movabsq	$.L.str.4, %rsi
	movabsq	$.L.str.3, %rcx
	cmpl	$3, %eax
	cmoveq	%rcx, %rsi
	movabsq	$.L.str.2, %rdi
	movb	$0, %al
	callq	printf@PLT
	movl	-316(%rbp), %eax
	movl	$1, %ecx
	xorl	%edx, %edx
	cmpl	$3, %eax
	cmovel	%edx, %ecx
	movl	%ecx, -340(%rbp)
.LBB0_17:
	movl	-340(%rbp), %eax
	movq	%fs:40, %rcx
	movq	-8(%rbp), %rdx
	cmpq	%rdx, %rcx
	jne	.LBB0_19
# %bb.18:                               # %SP_return
	addq	$368, %rsp                      # imm = 0x170
	popq	%rbp
	.cfi_def_cfa %rsp, 8
	retq
.LBB0_19:                               # %CallStackCheckFailBlk
	.cfi_def_cfa %rbp, 16
	callq	__stack_chk_fail@PLT
.Lfunc_end0:
	.size	main, .Lfunc_end0-main
	.cfi_endproc
                                        # -- End function
	.prefalign	4, .Lfunc_end1, nop     # -- Begin function build_fixture
	.type	build_fixture,@function
build_fixture:                          # @build_fixture
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	subq	$16, %rsp
	movl	$0, -4(%rbp)
.LBB1_1:                                # =>This Inner Loop Header: Depth=1
	movl	-4(%rbp), %eax
	addl	$1, %eax
	cmpl	$16, %eax
	jge	.LBB1_4
# %bb.2:                                #   in Loop: Header=BB1_1 Depth=1
	movl	-4(%rbp), %edi
	movl	-4(%rbp), %esi
	addl	$1, %esi
	callq	add_edge
# %bb.3:                                #   in Loop: Header=BB1_1 Depth=1
	movl	-4(%rbp), %eax
	addl	$1, %eax
	movl	%eax, -4(%rbp)
	jmp	.LBB1_1
.LBB1_4:
	xorl	%edi, %edi
	movl	$3, %esi
	callq	add_edge
	movl	$2, %edi
	movl	$7, %esi
	callq	add_edge
	movl	$7, %edi
	movl	$9, %esi
	callq	add_edge
	movl	$1, blocked+20
	movl	$1, blocked+44
	movb	$1, nblocked
	addq	$16, %rsp
	popq	%rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end1:
	.size	build_fixture, .Lfunc_end1-build_fixture
	.cfi_endproc
                                        # -- End function
	.prefalign	4, .Lfunc_end2, nop     # -- Begin function emit_maru
	.type	emit_maru,@function
emit_maru:                              # @emit_maru
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	subq	$384, %rsp                      # imm = 0x180
	movq	%fs:40, %rax
	movq	%rax, -8(%rbp)
	movq	%rdi, -368(%rbp)
	movq	-368(%rbp), %rdi
	movabsq	$.L.str.5, %rsi
	callq	fopen@PLT
	movq	%rax, -320(%rbp)
	movq	-320(%rbp), %rdi
	movabsq	$.L.str.6, %rsi
	movb	$0, %al
	callq	fprintf@PLT
	movq	-320(%rbp), %rdi
	movabsq	$.L.str.7, %rsi
	movl	$16, %edx
	movb	$0, %al
	callq	fprintf@PLT
	movq	-320(%rbp), %rdi
	movabsq	$.L.str.8, %rsi
	movb	$0, %al
	callq	fprintf@PLT
	movl	$0, -332(%rbp)
.LBB2_1:                                # =>This Loop Header: Depth=1
                                        #     Child Loop BB2_3 Depth 2
	cmpl	$16, -332(%rbp)
	jge	.LBB2_10
# %bb.2:                                #   in Loop: Header=BB2_1 Depth=1
	movl	$0, -328(%rbp)
.LBB2_3:                                #   Parent Loop BB2_1 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	cmpl	$16, -328(%rbp)
	jge	.LBB2_8
# %bb.4:                                #   in Loop: Header=BB2_3 Depth=2
	movl	-332(%rbp), %edi
	movl	-328(%rbp), %esi
	callq	has_edge
	cmpl	$0, %eax
	je	.LBB2_6
# %bb.5:                                #   in Loop: Header=BB2_3 Depth=2
	movq	-320(%rbp), %rdi
	movl	-332(%rbp), %edx
	movl	-328(%rbp), %ecx
	movabsq	$.L.str.9, %rsi
	movb	$0, %al
	callq	fprintf@PLT
.LBB2_6:                                #   in Loop: Header=BB2_3 Depth=2
	jmp	.LBB2_7
.LBB2_7:                                #   in Loop: Header=BB2_3 Depth=2
	movl	-328(%rbp), %eax
	addl	$1, %eax
	movl	%eax, -328(%rbp)
	jmp	.LBB2_3
.LBB2_8:                                #   in Loop: Header=BB2_1 Depth=1
	jmp	.LBB2_9
.LBB2_9:                                #   in Loop: Header=BB2_1 Depth=1
	movl	-332(%rbp), %eax
	addl	$1, %eax
	movl	%eax, -332(%rbp)
	jmp	.LBB2_1
.LBB2_10:
	movq	-320(%rbp), %rdi
	movabsq	$.L.str.10, %rsi
	movb	$0, %al
	callq	fprintf@PLT
	movq	-320(%rbp), %rdi
	movabsq	$.L.str.11, %rsi
	movb	$0, %al
	callq	fprintf@PLT
	movl	$0, -324(%rbp)
.LBB2_11:                               # =>This Inner Loop Header: Depth=1
	cmpl	$16, -324(%rbp)
	jge	.LBB2_16
# %bb.12:                               #   in Loop: Header=BB2_11 Depth=1
	movl	-324(%rbp), %edi
	callq	is_blocked
	cmpl	$0, %eax
	je	.LBB2_14
# %bb.13:                               #   in Loop: Header=BB2_11 Depth=1
	movq	-320(%rbp), %rdi
	movl	-324(%rbp), %edx
	movabsq	$.L.str.12, %rsi
	movb	$0, %al
	callq	fprintf@PLT
.LBB2_14:                               #   in Loop: Header=BB2_11 Depth=1
	jmp	.LBB2_15
.LBB2_15:                               #   in Loop: Header=BB2_11 Depth=1
	movl	-324(%rbp), %eax
	addl	$1, %eax
	movl	%eax, -324(%rbp)
	jmp	.LBB2_11
.LBB2_16:
	movq	-320(%rbp), %rdi
	movabsq	$.L.str.10, %rsi
	movb	$0, %al
	callq	fprintf@PLT
	leaq	-48(%rbp), %rdi
	movabsq	$.L__const.emit_maru.qs, %rsi
	movl	$36, %edx
	callq	memcpy@PLT
	movl	$0, -312(%rbp)
.LBB2_17:                               # =>This Loop Header: Depth=1
                                        #     Child Loop BB2_23 Depth 2
	cmpl	$3, -312(%rbp)
	jge	.LBB2_29
# %bb.18:                               #   in Loop: Header=BB2_17 Depth=1
	movslq	-312(%rbp), %rax
	leaq	-48(%rbp), %rcx
	imulq	$12, %rax, %rax
	addq	%rax, %rcx
	movl	(%rcx), %eax
	movl	%eax, -348(%rbp)
	movslq	-312(%rbp), %rax
	leaq	-48(%rbp), %rcx
	imulq	$12, %rax, %rax
	addq	%rax, %rcx
	movl	4(%rcx), %eax
	movl	%eax, -344(%rbp)
	movslq	-312(%rbp), %rax
	leaq	-48(%rbp), %rcx
	imulq	$12, %rax, %rax
	addq	%rax, %rcx
	movl	8(%rcx), %eax
	movl	%eax, -340(%rbp)
	movl	-348(%rbp), %edi
	movl	-340(%rbp), %esi
	callq	reach_from
	movq	%rax, -376(%rbp)
	movq	-376(%rbp), %rax
	movl	-344(%rbp), %ecx
                                        # kill: def $cl killed $rcx
	shrq	%cl, %rax
	andq	$1, %rax
	movl	%eax, -352(%rbp)
	movl	$0, -308(%rbp)
	cmpl	$0, -352(%rbp)
	je	.LBB2_20
# %bb.19:                               #   in Loop: Header=BB2_17 Depth=1
	movl	-348(%rbp), %edi
	movl	-344(%rbp), %esi
	movl	-340(%rbp), %edx
	leaq	-304(%rbp), %rcx
	leaq	-308(%rbp), %r8
	callq	make_cert
	jmp	.LBB2_21
.LBB2_20:                               #   in Loop: Header=BB2_17 Depth=1
	xorl	%eax, %eax
	jmp	.LBB2_21
.LBB2_21:                               #   in Loop: Header=BB2_17 Depth=1
	movl	%eax, -356(%rbp)
	movq	-320(%rbp), %rdi
	movl	-312(%rbp), %edx
	movl	-348(%rbp), %ecx
	movl	-344(%rbp), %r8d
	movl	-340(%rbp), %r9d
	movl	-352(%rbp), %eax
	movabsq	$.L.str.13, %rsi
	movl	%eax, (%rsp)
	movb	$0, %al
	callq	fprintf@PLT
	cmpl	$0, -356(%rbp)
	je	.LBB2_27
# %bb.22:                               #   in Loop: Header=BB2_17 Depth=1
	movl	$0, -336(%rbp)
.LBB2_23:                               #   Parent Loop BB2_17 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	movl	-336(%rbp), %eax
	cmpl	-308(%rbp), %eax
	jge	.LBB2_26
# %bb.24:                               #   in Loop: Header=BB2_23 Depth=2
	movq	-320(%rbp), %rdi
	movslq	-336(%rbp), %rax
	movl	-304(%rbp,%rax,4), %edx
	movabsq	$.L.str.12, %rsi
	movb	$0, %al
	callq	fprintf@PLT
# %bb.25:                               #   in Loop: Header=BB2_23 Depth=2
	movl	-336(%rbp), %eax
	addl	$1, %eax
	movl	%eax, -336(%rbp)
	jmp	.LBB2_23
.LBB2_26:                               #   in Loop: Header=BB2_17 Depth=1
	jmp	.LBB2_27
.LBB2_27:                               #   in Loop: Header=BB2_17 Depth=1
	movq	-320(%rbp), %rdi
	movabsq	$.L.str.14, %rsi
	movb	$0, %al
	callq	fprintf@PLT
# %bb.28:                               #   in Loop: Header=BB2_17 Depth=1
	movl	-312(%rbp), %eax
	addl	$1, %eax
	movl	%eax, -312(%rbp)
	jmp	.LBB2_17
.LBB2_29:
	movq	-320(%rbp), %rdi
	callq	fclose@PLT
	movq	-368(%rbp), %rsi
	movzbl	nblocked(%rip), %r8d
	addl	%r8d, %r8d
	movl	$.L.str.15, %edi
	movl	$16, %edx
	xorl	%ecx, %ecx
	xorl	%eax, %eax
	callq	printf@PLT
	movq	%fs:40, %rax
	movq	-8(%rbp), %rcx
	cmpq	%rcx, %rax
	jne	.LBB2_31
# %bb.30:                               # %SP_return
	addq	$384, %rsp                      # imm = 0x180
	popq	%rbp
	.cfi_def_cfa %rsp, 8
	retq
.LBB2_31:                               # %CallStackCheckFailBlk
	.cfi_def_cfa %rbp, 16
	callq	__stack_chk_fail@PLT
.Lfunc_end2:
	.size	emit_maru, .Lfunc_end2-emit_maru
	.cfi_endproc
                                        # -- End function
	.prefalign	4, .Lfunc_end3, nop     # -- Begin function reach_from
	.type	reach_from,@function
reach_from:                             # @reach_from
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	subq	$48, %rsp
	movl	%edi, -40(%rbp)
	movl	%esi, -36(%rbp)
	movl	-40(%rbp), %ecx
	movl	$1, %eax
                                        # kill: def $cl killed $rcx
	shlq	%cl, %rax
	movq	%rax, -24(%rbp)
	movq	-24(%rbp), %rax
	movq	%rax, -32(%rbp)
	movl	$0, -8(%rbp)
.LBB3_1:                                # =>This Loop Header: Depth=1
                                        #     Child Loop BB3_5 Depth 2
	movl	-8(%rbp), %ecx
	xorl	%eax, %eax
	cmpl	-36(%rbp), %ecx
	jge	.LBB3_3
# %bb.2:                                #   in Loop: Header=BB3_1 Depth=1
	cmpq	$0, -32(%rbp)
	setne	%al
.LBB3_3:                                #   in Loop: Header=BB3_1 Depth=1
	testb	$1, %al
	jne	.LBB3_4
	jmp	.LBB3_14
.LBB3_4:                                #   in Loop: Header=BB3_1 Depth=1
	movq	$0, -16(%rbp)
	movl	$0, -4(%rbp)
.LBB3_5:                                #   Parent Loop BB3_1 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	cmpl	$16, -4(%rbp)
	jge	.LBB3_12
# %bb.6:                                #   in Loop: Header=BB3_5 Depth=2
	movq	-32(%rbp), %rax
	movl	-4(%rbp), %ecx
                                        # kill: def $cl killed $rcx
	shrq	%cl, %rax
	andq	$1, %rax
	cmpq	$0, %rax
	je	.LBB3_10
# %bb.7:                                #   in Loop: Header=BB3_5 Depth=2
	movl	-4(%rbp), %edi
	callq	is_blocked
	cmpl	$0, %eax
	je	.LBB3_9
# %bb.8:                                #   in Loop: Header=BB3_5 Depth=2
	jmp	.LBB3_11
.LBB3_9:                                #   in Loop: Header=BB3_5 Depth=2
	movslq	-4(%rbp), %rax
	movq	g(,%rax,8), %rax
	orq	-16(%rbp), %rax
	movq	%rax, -16(%rbp)
.LBB3_10:                               #   in Loop: Header=BB3_5 Depth=2
	jmp	.LBB3_11
.LBB3_11:                               #   in Loop: Header=BB3_5 Depth=2
	movl	-4(%rbp), %eax
	addl	$1, %eax
	movl	%eax, -4(%rbp)
	jmp	.LBB3_5
.LBB3_12:                               #   in Loop: Header=BB3_1 Depth=1
	movq	-24(%rbp), %rax
	xorq	$-1, %rax
	andq	-16(%rbp), %rax
	movq	%rax, -16(%rbp)
	movq	-16(%rbp), %rax
	orq	-24(%rbp), %rax
	movq	%rax, -24(%rbp)
	movq	-16(%rbp), %rax
	movq	%rax, -32(%rbp)
# %bb.13:                               #   in Loop: Header=BB3_1 Depth=1
	movl	-8(%rbp), %eax
	addl	$1, %eax
	movl	%eax, -8(%rbp)
	jmp	.LBB3_1
.LBB3_14:
	movq	-24(%rbp), %rax
	addq	$48, %rsp
	popq	%rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end3:
	.size	reach_from, .Lfunc_end3-reach_from
	.cfi_endproc
                                        # -- End function
	.prefalign	4, .Lfunc_end4, nop     # -- Begin function make_cert
	.type	make_cert,@function
make_cert:                              # @make_cert
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	subq	$352, %rsp                      # imm = 0x160
	movq	%fs:40, %rax
	movq	%rax, -8(%rbp)
	movl	%edi, -324(%rbp)
	movl	%esi, -320(%rbp)
	movl	%edx, -332(%rbp)
	movq	%rcx, -352(%rbp)
	movq	%r8, -344(%rbp)
	movl	$0, -304(%rbp)
.LBB4_1:                                # =>This Inner Loop Header: Depth=1
	cmpl	$16, -304(%rbp)
	jge	.LBB4_4
# %bb.2:                                #   in Loop: Header=BB4_1 Depth=1
	movslq	-304(%rbp), %rax
	movl	$-2, -80(%rbp,%rax,4)
# %bb.3:                                #   in Loop: Header=BB4_1 Depth=1
	movl	-304(%rbp), %eax
	addl	$1, %eax
	movl	%eax, -304(%rbp)
	jmp	.LBB4_1
.LBB4_4:
	movslq	-324(%rbp), %rax
	movl	$-1, -80(%rbp,%rax,4)
	movl	$1, -316(%rbp)
	movl	-324(%rbp), %eax
	movl	%eax, -144(%rbp)
	movl	$0, -312(%rbp)
.LBB4_5:                                # =>This Loop Header: Depth=1
                                        #     Child Loop BB4_9 Depth 2
                                        #       Child Loop BB4_13 Depth 3
                                        #     Child Loop BB4_22 Depth 2
	movl	-312(%rbp), %ecx
	xorl	%eax, %eax
	cmpl	-332(%rbp), %ecx
	jge	.LBB4_7
# %bb.6:                                #   in Loop: Header=BB4_5 Depth=1
	cmpl	$0, -316(%rbp)
	setne	%al
.LBB4_7:                                #   in Loop: Header=BB4_5 Depth=1
	testb	$1, %al
	jne	.LBB4_8
	jmp	.LBB4_27
.LBB4_8:                                #   in Loop: Header=BB4_5 Depth=1
	movl	$0, -300(%rbp)
	movl	$0, -296(%rbp)
.LBB4_9:                                #   Parent Loop BB4_5 Depth=1
                                        # =>  This Loop Header: Depth=2
                                        #       Child Loop BB4_13 Depth 3
	movl	-296(%rbp), %eax
	cmpl	-316(%rbp), %eax
	jge	.LBB4_21
# %bb.10:                               #   in Loop: Header=BB4_9 Depth=2
	movslq	-296(%rbp), %rax
	movl	-144(%rbp,%rax,4), %eax
	movl	%eax, -308(%rbp)
	movl	-308(%rbp), %edi
	callq	is_blocked
	cmpl	$0, %eax
	je	.LBB4_12
# %bb.11:                               #   in Loop: Header=BB4_9 Depth=2
	jmp	.LBB4_20
.LBB4_12:                               #   in Loop: Header=BB4_9 Depth=2
	movl	$0, -276(%rbp)
.LBB4_13:                               #   Parent Loop BB4_5 Depth=1
                                        #     Parent Loop BB4_9 Depth=2
                                        # =>    This Inner Loop Header: Depth=3
	cmpl	$16, -276(%rbp)
	jge	.LBB4_19
# %bb.14:                               #   in Loop: Header=BB4_13 Depth=3
	movl	-308(%rbp), %edi
	movl	-276(%rbp), %esi
	callq	has_edge
	cmpl	$0, %eax
	je	.LBB4_17
# %bb.15:                               #   in Loop: Header=BB4_13 Depth=3
	movslq	-276(%rbp), %rax
	cmpl	$-2, -80(%rbp,%rax,4)
	jne	.LBB4_17
# %bb.16:                               #   in Loop: Header=BB4_13 Depth=3
	movl	-308(%rbp), %eax
	movslq	-276(%rbp), %rcx
	movl	%eax, -80(%rbp,%rcx,4)
	movl	-276(%rbp), %eax
	movl	-300(%rbp), %ecx
	movl	%ecx, %edx
	addl	$1, %edx
	movl	%edx, -300(%rbp)
	movslq	%ecx, %rcx
	movl	%eax, -208(%rbp,%rcx,4)
.LBB4_17:                               #   in Loop: Header=BB4_13 Depth=3
	jmp	.LBB4_18
.LBB4_18:                               #   in Loop: Header=BB4_13 Depth=3
	movl	-276(%rbp), %eax
	addl	$1, %eax
	movl	%eax, -276(%rbp)
	jmp	.LBB4_13
.LBB4_19:                               #   in Loop: Header=BB4_9 Depth=2
	jmp	.LBB4_20
.LBB4_20:                               #   in Loop: Header=BB4_9 Depth=2
	movl	-296(%rbp), %eax
	addl	$1, %eax
	movl	%eax, -296(%rbp)
	jmp	.LBB4_9
.LBB4_21:                               #   in Loop: Header=BB4_5 Depth=1
	movl	$0, -288(%rbp)
.LBB4_22:                               #   Parent Loop BB4_5 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	movl	-288(%rbp), %eax
	cmpl	-300(%rbp), %eax
	jge	.LBB4_25
# %bb.23:                               #   in Loop: Header=BB4_22 Depth=2
	movslq	-288(%rbp), %rax
	movl	-208(%rbp,%rax,4), %eax
	movslq	-288(%rbp), %rcx
	movl	%eax, -144(%rbp,%rcx,4)
# %bb.24:                               #   in Loop: Header=BB4_22 Depth=2
	movl	-288(%rbp), %eax
	addl	$1, %eax
	movl	%eax, -288(%rbp)
	jmp	.LBB4_22
.LBB4_25:                               #   in Loop: Header=BB4_5 Depth=1
	movl	-300(%rbp), %eax
	movl	%eax, -316(%rbp)
# %bb.26:                               #   in Loop: Header=BB4_5 Depth=1
	movl	-312(%rbp), %eax
	addl	$1, %eax
	movl	%eax, -312(%rbp)
	jmp	.LBB4_5
.LBB4_27:
	movslq	-320(%rbp), %rax
	cmpl	$-2, -80(%rbp,%rax,4)
	jne	.LBB4_29
# %bb.28:
	movl	$0, -328(%rbp)
	jmp	.LBB4_37
.LBB4_29:
	movl	$0, -284(%rbp)
	movl	-320(%rbp), %eax
	movl	%eax, -292(%rbp)
.LBB4_30:                               # =>This Inner Loop Header: Depth=1
	cmpl	$-1, -292(%rbp)
	je	.LBB4_32
# %bb.31:                               #   in Loop: Header=BB4_30 Depth=1
	movl	-292(%rbp), %eax
	movl	-284(%rbp), %ecx
	movl	%ecx, %edx
	addl	$1, %edx
	movl	%edx, -284(%rbp)
	movslq	%ecx, %rcx
	movl	%eax, -272(%rbp,%rcx,4)
	movslq	-292(%rbp), %rax
	movl	-80(%rbp,%rax,4), %eax
	movl	%eax, -292(%rbp)
	jmp	.LBB4_30
.LBB4_32:
	movl	$0, -280(%rbp)
.LBB4_33:                               # =>This Inner Loop Header: Depth=1
	movl	-280(%rbp), %eax
	cmpl	-284(%rbp), %eax
	jge	.LBB4_36
# %bb.34:                               #   in Loop: Header=BB4_33 Depth=1
	movl	-284(%rbp), %eax
	subl	$1, %eax
	subl	-280(%rbp), %eax
	cltq
	movl	-272(%rbp,%rax,4), %eax
	movq	-352(%rbp), %rcx
	movslq	-280(%rbp), %rdx
	movl	%eax, (%rcx,%rdx,4)
# %bb.35:                               #   in Loop: Header=BB4_33 Depth=1
	movl	-280(%rbp), %eax
	addl	$1, %eax
	movl	%eax, -280(%rbp)
	jmp	.LBB4_33
.LBB4_36:
	movl	-284(%rbp), %eax
	movq	-344(%rbp), %rcx
	movl	%eax, (%rcx)
	movl	$1, -328(%rbp)
.LBB4_37:
	movl	-328(%rbp), %eax
	movq	%fs:40, %rcx
	movq	-8(%rbp), %rdx
	cmpq	%rdx, %rcx
	jne	.LBB4_39
# %bb.38:                               # %SP_return
	addq	$352, %rsp                      # imm = 0x160
	popq	%rbp
	.cfi_def_cfa %rsp, 8
	retq
.LBB4_39:                               # %CallStackCheckFailBlk
	.cfi_def_cfa %rbp, 16
	callq	__stack_chk_fail@PLT
.Lfunc_end4:
	.size	make_cert, .Lfunc_end4-make_cert
	.cfi_endproc
                                        # -- End function
	.prefalign	4, .Lfunc_end5, nop     # -- Begin function check_cert
	.type	check_cert,@function
check_cert:                             # @check_cert
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	subq	$48, %rsp
	movl	%edi, -44(%rbp)
	movl	%esi, -20(%rbp)
	movl	%edx, -40(%rbp)
	movq	%rcx, -32(%rbp)
	movl	%r8d, -8(%rbp)
	cmpl	$1, -8(%rbp)
	jl	.LBB5_4
# %bb.1:
	movq	-32(%rbp), %rax
	movl	(%rax), %eax
	cmpl	-44(%rbp), %eax
	jne	.LBB5_4
# %bb.2:
	movq	-32(%rbp), %rax
	movl	-8(%rbp), %ecx
	subl	$1, %ecx
	movslq	%ecx, %rcx
	movl	(%rax,%rcx,4), %eax
	cmpl	-20(%rbp), %eax
	jne	.LBB5_4
# %bb.3:
	movl	-8(%rbp), %eax
	subl	$1, %eax
	cmpl	-40(%rbp), %eax
	jle	.LBB5_5
.LBB5_4:
	movl	$0, -12(%rbp)
	jmp	.LBB5_15
.LBB5_5:
	movl	$0, -4(%rbp)
.LBB5_6:                                # =>This Inner Loop Header: Depth=1
	movl	-4(%rbp), %eax
	addl	$1, %eax
	cmpl	-8(%rbp), %eax
	jge	.LBB5_14
# %bb.7:                                #   in Loop: Header=BB5_6 Depth=1
	movq	-32(%rbp), %rax
	movslq	-4(%rbp), %rcx
	movl	(%rax,%rcx,4), %eax
	movl	%eax, -36(%rbp)
	movq	-32(%rbp), %rax
	movl	-4(%rbp), %ecx
	addl	$1, %ecx
	movslq	%ecx, %rcx
	movl	(%rax,%rcx,4), %eax
	movl	%eax, -16(%rbp)
	movl	-36(%rbp), %edi
	movl	-16(%rbp), %esi
	callq	has_edge
	cmpl	$0, %eax
	jne	.LBB5_9
# %bb.8:
	movl	$0, -12(%rbp)
	jmp	.LBB5_15
.LBB5_9:                                #   in Loop: Header=BB5_6 Depth=1
	movl	-16(%rbp), %edi
	callq	is_blocked
	cmpl	$0, %eax
	je	.LBB5_12
# %bb.10:                               #   in Loop: Header=BB5_6 Depth=1
	movl	-16(%rbp), %eax
	cmpl	-20(%rbp), %eax
	je	.LBB5_12
# %bb.11:
	movl	$0, -12(%rbp)
	jmp	.LBB5_15
.LBB5_12:                               #   in Loop: Header=BB5_6 Depth=1
	jmp	.LBB5_13
.LBB5_13:                               #   in Loop: Header=BB5_6 Depth=1
	movl	-4(%rbp), %eax
	addl	$1, %eax
	movl	%eax, -4(%rbp)
	jmp	.LBB5_6
.LBB5_14:
	movl	$1, -12(%rbp)
.LBB5_15:
	movl	-12(%rbp), %eax
	addq	$48, %rsp
	popq	%rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end5:
	.size	check_cert, .Lfunc_end5-check_cert
	.cfi_endproc
                                        # -- End function
	.prefalign	4, .Lfunc_end6, nop     # -- Begin function add_edge
	.type	add_edge,@function
add_edge:                               # @add_edge
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	movl	%edi, -8(%rbp)
	movl	%esi, -4(%rbp)
	movl	-4(%rbp), %ecx
	movl	$1, %eax
                                        # kill: def $cl killed $rcx
	shlq	%cl, %rax
	movslq	-8(%rbp), %rcx
	orq	g(,%rcx,8), %rax
	movq	%rax, g(,%rcx,8)
	popq	%rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end6:
	.size	add_edge, .Lfunc_end6-add_edge
	.cfi_endproc
                                        # -- End function
	.prefalign	4, .Lfunc_end7, nop     # -- Begin function has_edge
	.type	has_edge,@function
has_edge:                               # @has_edge
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	movl	%edi, -8(%rbp)
	movl	%esi, -4(%rbp)
	movslq	-8(%rbp), %rax
	movq	g(,%rax,8), %rax
	movl	-4(%rbp), %ecx
                                        # kill: def $cl killed $rcx
	shrq	%cl, %rax
	andq	$1, %rax
                                        # kill: def $eax killed $eax killed $rax
	popq	%rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end7:
	.size	has_edge, .Lfunc_end7-has_edge
	.cfi_endproc
                                        # -- End function
	.prefalign	4, .Lfunc_end8, nop     # -- Begin function is_blocked
	.type	is_blocked,@function
is_blocked:                             # @is_blocked
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset %rbp, -16
	movq	%rsp, %rbp
	.cfi_def_cfa_register %rbp
	movl	%edi, -4(%rbp)
	movslq	-4(%rbp), %rax
	movl	blocked(,%rax,4), %eax
	popq	%rbp
	.cfi_def_cfa %rsp, 8
	retq
.Lfunc_end8:
	.size	is_blocked, .Lfunc_end8-is_blocked
	.cfi_endproc
                                        # -- End function
	.type	.L.str,@object                  # @.str
	.section	.rodata.str1.1,"aMS",@progbits,1
.L.str:
	.asciz	"--emit-maru"
	.size	.L.str, 12

	.type	.L.str.1,@object                # @.str.1
.L.str.1:
	.asciz	"NATIVEDED-C q=3 ok=%d certs=%d\n"
	.size	.L.str.1, 32

	.type	.L.str.2,@object                # @.str.2
.L.str.2:
	.asciz	"%s\n"
	.size	.L.str.2, 4

	.type	.L.str.3,@object                # @.str.3
.L.str.3:
	.asciz	"NATIVEDED-C-PASS"
	.size	.L.str.3, 17

	.type	.L.str.4,@object                # @.str.4
.L.str.4:
	.asciz	"NATIVEDED-C-FAIL"
	.size	.L.str.4, 17

	.type	blocked,@object                 # @blocked
	.local	blocked
	.comm	blocked,64,16
	.type	nblocked,@object                # @nblocked
	.local	nblocked
	.comm	nblocked,1,4
	.type	g,@object                       # @g
	.local	g
	.comm	g,128,16
	.type	.L.str.5,@object                # @.str.5
.L.str.5:
	.asciz	"w"
	.size	.L.str.5, 2

	.type	.L.str.6,@object                # @.str.6
.L.str.6:
	.asciz	";; \354\236\220\353\217\231 \354\203\235\354\204\261 (ded.c --emit-maru). \354\210\230\354\240\225 \352\270\210\354\247\200.\n"
	.size	.L.str.6, 54

	.type	.L.str.7,@object                # @.str.7
.L.str.7:
	.asciz	"(define ded-n %d)\n"
	.size	.L.str.7, 19

	.type	.L.str.8,@object                # @.str.8
.L.str.8:
	.asciz	"(define ded-edges (list"
	.size	.L.str.8, 24

	.type	.L.str.9,@object                # @.str.9
.L.str.9:
	.asciz	" (list %d %d)"
	.size	.L.str.9, 14

	.type	.L.str.10,@object               # @.str.10
.L.str.10:
	.asciz	"))\n"
	.size	.L.str.10, 4

	.type	.L.str.11,@object               # @.str.11
.L.str.11:
	.asciz	"(define ded-blocked (list"
	.size	.L.str.11, 26

	.type	.L.str.12,@object               # @.str.12
.L.str.12:
	.asciz	" %d"
	.size	.L.str.12, 4

	.type	.L__const.emit_maru.qs,@object  # @__const.emit_maru.qs
	.section	.rodata,"a",@progbits
	.p2align	4, 0x0
.L__const.emit_maru.qs:
	.long	0                               # 0x0
	.long	3                               # 0x3
	.long	2                               # 0x2
	.long	0                               # 0x0
	.long	15                              # 0xf
	.long	20                              # 0x14
	.long	4                               # 0x4
	.long	8                               # 0x8
	.long	20                              # 0x14
	.size	.L__const.emit_maru.qs, 36

	.type	.L.str.13,@object               # @.str.13
	.section	.rodata.str1.1,"aMS",@progbits,1
.L.str.13:
	.asciz	"(define q%d (list %d %d %d %d (list"
	.size	.L.str.13, 36

	.type	.L.str.14,@object               # @.str.14
.L.str.14:
	.asciz	")))\n"
	.size	.L.str.14, 5

	.type	.L.str.15,@object               # @.str.15
.L.str.15:
	.asciz	"NATIVEDED-EMIT path=%s n=%d edges=%d blocked=%d\n"
	.size	.L.str.15, 49

	.ident	"clang version 23.1.5"
	.section	".note.GNU-stack","",@progbits
