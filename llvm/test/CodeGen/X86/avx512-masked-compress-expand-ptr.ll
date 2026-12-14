; RUN: llc < %s -mtriple=x86_64-unknown-linux-gnu -mattr=+avx512f | FileCheck %s

define dso_local void @test_compress_ptr(ptr %src, ptr %mask_src, ptr %dst) {
; CHECK-LABEL: test_compress_ptr:
; CHECK: vmovdqu64 (%rdi), %zmm0
; CHECK: vpcmpnleuq (%rsi), %zmm0, %k1
; CHECK: vpcompressq %zmm0, (%rdx) {%k1}
; CHECK: vzeroupper
; CHECK: retq
  %wide.load = load <8 x ptr>, ptr %src, align 8
  %wide.load17 = load <8 x ptr>, ptr %mask_src, align 8
  %cmp = icmp ugt <8 x ptr> %wide.load, %wide.load17
  call void @llvm.masked.compressstore.v8p0.p0(<8 x ptr> %wide.load, ptr align 8 %dst, <8 x i1> %cmp)
  ret void
}

define dso_local void @test_expand_ptr(ptr %src, ptr %dst, ptr %mask_dst) {
; CHECK-LABEL: test_expand_ptr:
; CHECK: vmovdqu64 (%rdi), %zmm0
; CHECK: vpcmpnleuq (%rdx), %zmm0, %k1
; CHECK: vmovdqu64 (%rsi), %zmm0
; CHECK: vpexpandq (%rdi), %zmm0 {%k1}
; CHECK: vzeroupper
; CHECK: retq
  %wide.load = load <8 x ptr>, ptr %src, align 8
  %wide.load17 = load <8 x ptr>, ptr %mask_dst, align 8
  %cmp = icmp ugt <8 x ptr> %wide.load, %wide.load17
  %pass_through = load <8 x ptr>, ptr %dst, align 8
  %expanded = call <8 x ptr> @llvm.masked.expandload.v8p0.p0(ptr align 8 %src, <8 x i1> %cmp, <8 x ptr> %pass_through)
  store <8 x ptr> %expanded, ptr %dst, align 8
  ret void
}

declare void @llvm.masked.compressstore.v8p0.p0(<8 x ptr>, ptr, <8 x i1>)
declare <8 x ptr> @llvm.masked.expandload.v8p0.p0(ptr, <8 x i1>, <8 x ptr>)
