
/home/lscoughlin/sql-jobs/POST-O0/blaise-sql/target/probe-work/out/plain-release.bin:     file format elf64-x86-64


Disassembly of section .text:

ADDR <Sql_Pool_TSqlPool_Exec>:
	55                   	push   %rbp
	48 89 e5             	mov    %rsp,%rbp
	48 81 ec e0 02 00 00 	sub    $0x2e0,%rsp
	4c 89 bd a8 fd ff ff 	mov    %r15,-0x258(%rbp)
	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
	48 89 75 f0          	mov    %rsi,-0x10(%rbp)
	48 89 55 e8          	mov    %rdx,-0x18(%rbp)
	48 89 4d e0          	mov    %rcx,-0x20(%rbp)
	4c 89 45 d8          	mov    %r8,-0x28(%rbp)
	48 8b 75 d8          	mov    -0x28(%rbp),%rsi
	48 8d 7d c8          	lea    -0x38(%rbp),%rdi
	48 c7 c2 10 00 00 00 	mov    $0x10,%rdx
	e8 20 c4 05 00       	call   ADDR <memcpy>
	48 8d 45 c8          	lea    -0x38(%rbp),%rax
	48 89 45 d8          	mov    %rax,-0x28(%rbp)
	31 c0                	xor    %eax,%eax
	48 89 45 b8          	mov    %rax,-0x48(%rbp)
	48 c7 45 b0 00 00 00 	movq   $0x0,-0x50(%rbp)
	00 
	48 c7 c7 43 00 00 00 	mov    $0x43,%rdi
	48 8d 35 c1 48 01 00 	lea    0x148c1(%rip),%rsi        # ADDR <_FieldCleanup_Sql_Pool_TSqlPooledConnection>
	e8 9a 28 03 00       	call   ADDR <_ClassAlloc>
	48 8d 0d 1e 0d 07 00 	lea    0x70d1e(%rip),%rcx        # ADDR <vtable_Sql_Pool_TSqlPooledConnection>
	48 89 08             	mov    %rcx,(%rax)
	50                   	push   %rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 b6 40 03 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	58                   	pop    %rax
	53                   	push   %rbx
	48 89 c3             	mov    %rax,%rbx
	48 83 ec 10          	sub    $0x10,%rsp
	48 89 04 24          	mov    %rax,(%rsp)
	48 8b 45 d8          	mov    -0x28(%rbp),%rax
	50                   	push   %rax
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	5e                   	pop    %rsi
	4c 89 d7             	mov    %r10,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 b4 db ff ff       	call   ADDR <Sql_Pool_TSqlPool_AcquireSession>
	48 83 c4 08          	add    $0x8,%rsp
	50                   	push   %rax
	48 8b 45 f8          	mov    -0x8(%rbp),%rax
	50                   	push   %rax
	48 8b 44 24 08       	mov    0x8(%rsp),%rax
	48 89 c2             	mov    %rax,%rdx
	5e                   	pop    %rsi
	48 89 df             	mov    %rbx,%rdi
	e8 47 79 00 00       	call   ADDR <Sql_Pool_TSqlPooledConnection_Create>
	48 83 ec 28          	sub    $0x28,%rsp
	48 89 04 24          	mov    %rax,(%rsp)
	48 89 54 24 08       	mov    %rdx,0x8(%rsp)
	48 89 5c 24 10       	mov    %rbx,0x10(%rsp)
	f2 0f 11 44 24 18    	movsd  %xmm0,0x18(%rsp)
	f2 0f 11 4c 24 20    	movsd  %xmm1,0x20(%rsp)
	48 8b 7c 24 28       	mov    0x28(%rsp),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 08 29 03 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	48 8b 04 24          	mov    (%rsp),%rax
	48 8b 54 24 08       	mov    0x8(%rsp),%rdx
	48 8b 5c 24 10       	mov    0x10(%rsp),%rbx
	f2 0f 10 44 24 18    	movsd  0x18(%rsp),%xmm0
	f2 0f 10 4c 24 20    	movsd  0x20(%rsp),%xmm1
	48 83 c4 28          	add    $0x28,%rsp
	48 83 c4 08          	add    $0x8,%rsp
	48 83 c4 10          	add    $0x10,%rsp
	48 89 d8             	mov    %rbx,%rax
	5b                   	pop    %rbx
	50                   	push   %rax
	48 8b 45 b0          	mov    -0x50(%rbp),%rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 c9 28 03 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	58                   	pop    %rax
	48 89 45 b0          	mov    %rax,-0x50(%rbp)
	48 8d bd b0 fd ff ff 	lea    -0x250(%rbp),%rdi
	e8 d0 a2 04 00       	call   ADDR <_PushExcFrame>
	48 8d bd b0 fd ff ff 	lea    -0x250(%rbp),%rdi
	e8 2f 54 02 00       	call   ADDR <_blaise_setjmp>
	85 c0                	test   %eax,%eax
	0f 85 92 01 00 00    	jne    ADDR <Sql_Pool_TSqlPool_Exec+0x2e2>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_Exec+0x155>
	41 56                	push   %r14
	48 83 ec 10          	sub    $0x10,%rsp
	49 89 e6             	mov    %rsp,%r14
	4c 89 f7             	mov    %r14,%rdi
	31 f6                	xor    %esi,%esi
	48 c7 c2 10 00 00 00 	mov    $0x10,%rdx
	48 83 ec 08          	sub    $0x8,%rsp
	e8 14 c5 05 00       	call   ADDR <memset>
	48 83 c4 08          	add    $0x8,%rsp
	48 83 ec 20          	sub    $0x20,%rsp
	48 8d 04 24          	lea    (%rsp),%rax
	50                   	push   %rax
	48 8b 3c 24          	mov    (%rsp),%rdi
	31 f6                	xor    %esi,%esi
	48 c7 c2 20 00 00 00 	mov    $0x20,%rdx
	e8 f5 c4 05 00       	call   ADDR <memset>
	48 83 ec 30          	sub    $0x30,%rsp
	48 8b 44 24 30       	mov    0x30(%rsp),%rax
	48 89 04 24          	mov    %rax,(%rsp)
	48 8b 4d b0          	mov    -0x50(%rbp),%rcx
	48 8b 41 20          	mov    0x20(%rcx),%rax
	48 89 44 24 08       	mov    %rax,0x8(%rsp)
	48 8b 45 f0          	mov    -0x10(%rbp),%rax
	48 89 44 24 10       	mov    %rax,0x10(%rsp)
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 10          	add    $0x10,%rcx
	8b 01                	mov    (%rcx),%eax
	48 89 44 24 18       	mov    %rax,0x18(%rsp)
	48 8b 45 e8          	mov    -0x18(%rbp),%rax
	48 89 44 24 20       	mov    %rax,0x20(%rsp)
	48 8b 45 e0          	mov    -0x20(%rbp),%rax
	48 89 44 24 28       	mov    %rax,0x28(%rsp)
	48 8b 3c 24          	mov    (%rsp),%rdi
	48 8b 74 24 08       	mov    0x8(%rsp),%rsi
	48 8b 54 24 10       	mov    0x10(%rsp),%rdx
	48 8b 4c 24 18       	mov    0x18(%rsp),%rcx
	4c 8b 44 24 20       	mov    0x20(%rsp),%r8
	4c 8b 4c 24 28       	mov    0x28(%rsp),%r9
	48 83 c4 30          	add    $0x30,%rsp
	e8 3c 34 01 00       	call   ADDR <Sql_Pool_PoolSnapshot>
	48 83 c4 08          	add    $0x8,%rsp
	48 8d 04 24          	lea    (%rsp),%rax
	48 83 ec 08          	sub    $0x8,%rsp
	50                   	push   %rax
	48 8b 04 24          	mov    (%rsp),%rax
	50                   	push   %rax
	48 8b 45 d8          	mov    -0x28(%rbp),%rax
	50                   	push   %rax
	48 8b 45 b0          	mov    -0x50(%rbp),%rax
	48 89 c7             	mov    %rax,%rdi
	5a                   	pop    %rdx
	5e                   	pop    %rsi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 35 6c 00 00       	call   ADDR <Sql_Pool_TSqlPooledConnection_ExecOnCheckout>
	48 83 c4 08          	add    $0x8,%rsp
	48 83 ec 28          	sub    $0x28,%rsp
	48 89 04 24          	mov    %rax,(%rsp)
	48 89 54 24 08       	mov    %rdx,0x8(%rsp)
	48 89 5c 24 10       	mov    %rbx,0x10(%rsp)
	f2 0f 11 44 24 18    	movsd  %xmm0,0x18(%rsp)
	f2 0f 11 4c 24 20    	movsd  %xmm1,0x20(%rsp)
	48 8b 5c 24 28       	mov    0x28(%rsp),%rbx
	48 8b 3b             	mov    (%rbx),%rdi
	e8 0c 2a 03 00       	call   ADDR <_StringRelease>
	48 c7 03 00 00 00 00 	movq   $0x0,(%rbx)
	48 8b 7b 10          	mov    0x10(%rbx),%rdi
	e8 44 2d 03 00       	call   ADDR <_DynArrayRelease>
	48 c7 43 10 00 00 00 	movq   $0x0,0x10(%rbx)
	00 
	48 8b 7b 18          	mov    0x18(%rbx),%rdi
	e8 7b 27 03 00       	call   ADDR <_ClassRelease>
	48 c7 43 18 00 00 00 	movq   $0x0,0x18(%rbx)
	00 
	48 8b 04 24          	mov    (%rsp),%rax
	48 8b 54 24 08       	mov    0x8(%rsp),%rdx
	48 8b 5c 24 10       	mov    0x10(%rsp),%rbx
	f2 0f 10 44 24 18    	movsd  0x18(%rsp),%xmm0
	f2 0f 10 4c 24 20    	movsd  0x20(%rsp),%xmm1
	48 83 c4 28          	add    $0x28,%rsp
	48 83 c4 30          	add    $0x30,%rsp
	49 8d 0e             	lea    (%r14),%rcx
	48 89 01             	mov    %rax,(%rcx)
	48 89 51 08          	mov    %rdx,0x8(%rcx)
	53                   	push   %rbx
	48 8d 5d b8          	lea    -0x48(%rbp),%rbx
	48 89 df             	mov    %rbx,%rdi
	4c 89 f6             	mov    %r14,%rsi
	48 c7 c2 10 00 00 00 	mov    $0x10,%rdx
	e8 9a c1 05 00       	call   ADDR <memcpy>
	5b                   	pop    %rbx
	48 83 c4 10          	add    $0x10,%rsp
	41 5e                	pop    %r14
	e8 db a1 04 00       	call   ADDR <_PopExcFrame>
	48 8b 7d b0          	mov    -0x50(%rbp),%rdi
	e8 1b 27 03 00       	call   ADDR <_ClassRelease>
	48 c7 45 b0 00 00 00 	movq   $0x0,-0x50(%rbp)
	00 
	e9 37 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_Exec+0x319>
	e8 f9 b8 04 00       	call   ADDR <_CurrentException>
	50                   	push   %rax
	48 83 ec 08          	sub    $0x8,%rsp
	e8 b6 a1 04 00       	call   ADDR <_PopExcFrame>
	48 83 c4 08          	add    $0x8,%rsp
	48 8b 7d b0          	mov    -0x50(%rbp),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 ee 26 03 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	48 c7 45 b0 00 00 00 	movq   $0x0,-0x50(%rbp)
	00 
	5f                   	pop    %rdi
	e8 92 b8 04 00       	call   ADDR <_Reraise>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_Exec+0x319>
	48 8b 7d b0          	mov    -0x50(%rbp),%rdi
	e8 ce 26 03 00       	call   ADDR <_ClassRelease>
	48 8d 4d b8          	lea    -0x48(%rbp),%rcx
	48 8b 01             	mov    (%rcx),%rax
	48 8b 51 08          	mov    0x8(%rcx),%rdx
	4c 8b bd a8 fd ff ff 	mov    -0x258(%rbp),%r15
	48 89 ec             	mov    %rbp,%rsp
	5d                   	pop    %rbp
	c3                   	ret
