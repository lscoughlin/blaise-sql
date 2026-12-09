
/home/lscoughlin/sql-jobs/POST-O0/blaise-sql/target/probe-work/out/plain-release.bin:     file format elf64-x86-64


Disassembly of section .text:

ADDR <Sql_Pool_TSqlPool_AcquireSession>:
	55                   	push   %rbp
	48 89 e5             	mov    %rsp,%rbp
	48 81 ec 10 1d 00 00 	sub    $0x1d10,%rsp
	48 c7 85 30 e3 ff ff 	movq   $0x0,-0x1cd0(%rbp)
	00 00 00 00 
	48 c7 85 28 e3 ff ff 	movq   $0x0,-0x1cd8(%rbp)
	00 00 00 00 
	48 c7 85 20 e3 ff ff 	movq   $0x0,-0x1ce0(%rbp)
	00 00 00 00 
	48 c7 85 18 e3 ff ff 	movq   $0x0,-0x1ce8(%rbp)
	00 00 00 00 
	48 c7 85 10 e3 ff ff 	movq   $0x0,-0x1cf0(%rbp)
	00 00 00 00 
	48 c7 85 08 e3 ff ff 	movq   $0x0,-0x1cf8(%rbp)
	00 00 00 00 
	48 c7 85 00 e3 ff ff 	movq   $0x0,-0x1d00(%rbp)
	00 00 00 00 
	48 c7 85 f8 e2 ff ff 	movq   $0x0,-0x1d08(%rbp)
	00 00 00 00 
	4c 89 bd 78 e3 ff ff 	mov    %r15,-0x1c88(%rbp)
	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
	48 89 75 f0          	mov    %rsi,-0x10(%rbp)
	48 8b 75 f0          	mov    -0x10(%rbp),%rsi
	48 8d 7d e0          	lea    -0x20(%rbp),%rdi
	48 c7 c2 10 00 00 00 	mov    $0x10,%rdx
	e8 7f e7 05 00       	call   ADDR <memcpy>
	48 8d 45 e0          	lea    -0x20(%rbp),%rax
	48 89 45 f0          	mov    %rax,-0x10(%rbp)
	31 c0                	xor    %eax,%eax
	48 89 45 d8          	mov    %rax,-0x28(%rbp)
	48 c7 45 d0 00 00 00 	movq   $0x0,-0x30(%rbp)
	00 
	c7 45 c8 00 00 00 00 	movl   $0x0,-0x38(%rbp)
	c7 45 c0 00 00 00 00 	movl   $0x0,-0x40(%rbp)
	48 c7 45 b8 00 00 00 	movq   $0x0,-0x48(%rbp)
	00 
	c7 45 b0 00 00 00 00 	movl   $0x0,-0x50(%rbp)
	c7 45 a8 00 00 00 00 	movl   $0x0,-0x58(%rbp)
	c7 45 a0 00 00 00 00 	movl   $0x0,-0x60(%rbp)
	c7 45 98 00 00 00 00 	movl   $0x0,-0x68(%rbp)
	c7 45 90 00 00 00 00 	movl   $0x0,-0x70(%rbp)
	48 c7 45 88 00 00 00 	movq   $0x0,-0x78(%rbp)
	00 
	48 8b 7d d8          	mov    -0x28(%rbp),%rdi
	e8 b5 4c 03 00       	call   ADDR <_ClassRelease>
	48 c7 45 d8 00 00 00 	movq   $0x0,-0x28(%rbp)
	00 
	c7 c0 00 00 00 00    	mov    $0x0,%eax
	88 45 c8             	mov    %al,-0x38(%rbp)
	e9 50 15 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x164c>
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	49 83 c2 28          	add    $0x28,%r10
	4d 8b 12             	mov    (%r10),%r10
	41 52                	push   %r10
	4c 89 d7             	mov    %r10,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 c6 63 03 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	41 5a                	pop    %r10
	4c 89 d0             	mov    %r10,%rax
	48 89 85 30 e3 ff ff 	mov    %rax,-0x1cd0(%rbp)
	4c 89 d7             	mov    %r10,%rdi
	e8 1d 9e fb ff       	call   ADDR <async_mutex_TMutex_Lock_D_>
	48 8b bd 30 e3 ff ff 	mov    -0x1cd0(%rbp),%rdi
	e8 62 4c 03 00       	call   ADDR <_ClassRelease>
	48 c7 85 30 e3 ff ff 	movq   $0x0,-0x1cd0(%rbp)
	00 00 00 00 
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 58          	add    $0x58,%rcx
	48 0f b6 01          	movzbq (%rcx),%rax
	48 85 c0             	test   %rax,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x15e>
	e9 93 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x1f1>
	48 0f b6 45 c8       	movzbq -0x38(%rbp),%rax
	48 85 c0             	test   %rax,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x171>
	e9 1f 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x190>
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 50          	add    $0x50,%rcx
	48 8b 01             	mov    (%rcx),%rax
	48 83 e8 01          	sub    $0x1,%rax
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 50          	add    $0x50,%rcx
	48 89 01             	mov    %rax,(%rcx)
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x190>
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	49 83 c2 28          	add    $0x28,%r10
	4d 8b 12             	mov    (%r10),%r10
	41 52                	push   %r10
	4c 89 d7             	mov    %r10,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 32 63 03 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	41 5a                	pop    %r10
	4c 89 d0             	mov    %r10,%rax
	48 89 85 30 e3 ff ff 	mov    %rax,-0x1cd0(%rbp)
	4c 89 d7             	mov    %r10,%rdi
	e8 81 9e fb ff       	call   ADDR <async_mutex_TMutex_Unlock>
	48 8b bd 30 e3 ff ff 	mov    -0x1cd0(%rbp),%rdi
	e8 ce 4b 03 00       	call   ADDR <_ClassRelease>
	48 c7 85 30 e3 ff ff 	movq   $0x0,-0x1cd0(%rbp)
	00 00 00 00 
	48 8d 05 14 70 06 00 	lea    0x67014(%rip),%rax        # ADDR <__s0+0x18>
	48 89 c7             	mov    %rax,%rdi
	e8 42 56 01 00       	call   ADDR <Sql_Pool_FailPoolClosed>
	e9 74 14 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x1660>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x1f1>
	c7 c0 00 00 00 00    	mov    $0x0,%eax
	88 45 a0             	mov    %al,-0x60(%rbp)
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 50          	add    $0x50,%rcx
	48 8b 01             	mov    (%rcx),%rax
	48 83 f8 00          	cmp    $0x0,%rax
	0f 94 c0             	sete   %al
	0f b6 c0             	movzbl %al,%eax
	85 c0                	test   %eax,%eax
	0f 85 22 00 00 00    	jne    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x239>
	48 0f b6 45 c8       	movzbq -0x38(%rbp),%rax
	85 c0                	test   %eax,%eax
	0f 84 15 00 00 00    	je     ADDR <Sql_Pool_TSqlPool_AcquireSession+0x239>
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 50          	add    $0x50,%rcx
	48 8b 01             	mov    (%rcx),%rax
	48 83 f8 01          	cmp    $0x1,%rax
	0f 94 c0             	sete   %al
	0f b6 c0             	movzbl %al,%eax
	48 85 c0             	test   %rax,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x247>
	e9 1e 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x265>
	48 8d 45 d0          	lea    -0x30(%rbp),%rax
	50                   	push   %rax
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	5e                   	pop    %rsi
	4c 89 d7             	mov    %r10,%rdi
	e8 53 ee ff ff       	call   ADDR <Sql_Pool_TSqlPool_TryTakeIdle>
	48 0f b6 c0          	movzbq %al,%rax
	88 45 a0             	mov    %al,-0x60(%rbp)
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x265>
	c7 c0 00 00 00 00    	mov    $0x0,%eax
	88 45 98             	mov    %al,-0x68(%rbp)
	48 0f b6 45 a0       	movzbq -0x60(%rbp),%rax
	83 f0 01             	xor    $0x1,%eax
	85 c0                	test   %eax,%eax
	0f 84 2d 00 00 00    	je     ADDR <Sql_Pool_TSqlPool_AcquireSession+0x2ab>
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 40          	add    $0x40,%rcx
	48 8b 01             	mov    (%rcx),%rax
	50                   	push   %rax
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	4c 89 d7             	mov    %r10,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 cb ed ff ff       	call   ADDR <Sql_Pool_TSqlPool_PoolMax>
	48 83 c4 08          	add    $0x8,%rsp
	48 89 c1             	mov    %rax,%rcx
	58                   	pop    %rax
	48 39 c8             	cmp    %rcx,%rax
	0f 9c c0             	setl   %al
	0f b6 c0             	movzbl %al,%eax
	48 85 c0             	test   %rax,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x2b9>
	e9 28 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x2e1>
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 40          	add    $0x40,%rcx
	48 8b 01             	mov    (%rcx),%rax
	48 83 c0 01          	add    $0x1,%rax
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 40          	add    $0x40,%rcx
	48 89 01             	mov    %rax,(%rcx)
	c7 c0 01 00 00 00    	mov    $0x1,%eax
	88 45 98             	mov    %al,-0x68(%rbp)
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x2e1>
	48 0f b6 45 a0       	movzbq -0x60(%rbp),%rax
	83 f0 01             	xor    $0x1,%eax
	85 c0                	test   %eax,%eax
	0f 84 08 00 00 00    	je     ADDR <Sql_Pool_TSqlPool_AcquireSession+0x2f9>
	48 0f b6 45 98       	movzbq -0x68(%rbp),%rax
	83 f0 01             	xor    $0x1,%eax
	85 c0                	test   %eax,%eax
	0f 84 08 00 00 00    	je     ADDR <Sql_Pool_TSqlPool_AcquireSession+0x309>
	48 0f b6 45 c8       	movzbq -0x38(%rbp),%rax
	83 f0 01             	xor    $0x1,%eax
	48 85 c0             	test   %rax,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x317>
	e9 28 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x33f>
	c7 c0 01 00 00 00    	mov    $0x1,%eax
	88 45 c8             	mov    %al,-0x38(%rbp)
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 50          	add    $0x50,%rcx
	48 8b 01             	mov    (%rcx),%rax
	48 83 c0 01          	add    $0x1,%rax
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 50          	add    $0x50,%rcx
	48 89 01             	mov    %rax,(%rcx)
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x33f>
	48 0f b6 45 c8       	movzbq -0x38(%rbp),%rax
	85 c0                	test   %eax,%eax
	0f 84 12 00 00 00    	je     ADDR <Sql_Pool_TSqlPool_AcquireSession+0x35e>
	48 0f b6 45 a0       	movzbq -0x60(%rbp),%rax
	85 c0                	test   %eax,%eax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x35e>
	48 0f b6 45 98       	movzbq -0x68(%rbp),%rax
	48 85 c0             	test   %rax,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x36c>
	e9 28 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x394>
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 50          	add    $0x50,%rcx
	48 8b 01             	mov    (%rcx),%rax
	48 83 e8 01          	sub    $0x1,%rax
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 50          	add    $0x50,%rcx
	48 89 01             	mov    %rax,(%rcx)
	c7 c0 00 00 00 00    	mov    $0x0,%eax
	88 45 c8             	mov    %al,-0x38(%rbp)
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x394>
	48 8b 45 f0          	mov    -0x10(%rbp),%rax
	50                   	push   %rax
	48 8d 45 c0          	lea    -0x40(%rbp),%rax
	50                   	push   %rax
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	5a                   	pop    %rdx
	5e                   	pop    %rsi
	4c 89 d7             	mov    %r10,%rdi
	e8 d9 f6 ff ff       	call   ADDR <Sql_Pool_TSqlPool_RemainingMs>
	48 89 45 b8          	mov    %rax,-0x48(%rbp)
	48 0f b6 45 a0       	movzbq -0x60(%rbp),%rax
	83 f0 01             	xor    $0x1,%eax
	85 c0                	test   %eax,%eax
	0f 84 08 00 00 00    	je     ADDR <Sql_Pool_TSqlPool_AcquireSession+0x3c8>
	48 0f b6 45 98       	movzbq -0x68(%rbp),%rax
	83 f0 01             	xor    $0x1,%eax
	85 c0                	test   %eax,%eax
	0f 84 05 00 00 00    	je     ADDR <Sql_Pool_TSqlPool_AcquireSession+0x3d5>
	48 0f b6 45 c0       	movzbq -0x40(%rbp),%rax
	85 c0                	test   %eax,%eax
	0f 84 0e 00 00 00    	je     ADDR <Sql_Pool_TSqlPool_AcquireSession+0x3eb>
	48 8b 45 b8          	mov    -0x48(%rbp),%rax
	48 83 f8 00          	cmp    $0x0,%rax
	0f 9e c0             	setle  %al
	0f b6 c0             	movzbl %al,%eax
	48 85 c0             	test   %rax,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x3f9>
	e9 84 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x47d>
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 50          	add    $0x50,%rcx
	48 8b 01             	mov    (%rcx),%rax
	48 83 e8 01          	sub    $0x1,%rax
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 50          	add    $0x50,%rcx
	48 89 01             	mov    %rax,(%rcx)
	c7 c0 00 00 00 00    	mov    $0x0,%eax
	88 45 c8             	mov    %al,-0x38(%rbp)
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	49 83 c2 28          	add    $0x28,%r10
	4d 8b 12             	mov    (%r10),%r10
	41 52                	push   %r10
	4c 89 d7             	mov    %r10,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 a6 60 03 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	41 5a                	pop    %r10
	4c 89 d0             	mov    %r10,%rax
	48 89 85 30 e3 ff ff 	mov    %rax,-0x1cd0(%rbp)
	4c 89 d7             	mov    %r10,%rdi
	e8 f5 9b fb ff       	call   ADDR <async_mutex_TMutex_Unlock>
	48 8b bd 30 e3 ff ff 	mov    -0x1cd0(%rbp),%rdi
	e8 42 49 03 00       	call   ADDR <_ClassRelease>
	48 c7 85 30 e3 ff ff 	movq   $0x0,-0x1cd0(%rbp)
	00 00 00 00 
	48 8d 05 88 6d 06 00 	lea    0x66d88(%rip),%rax        # ADDR <__s0+0x18>
	48 89 c7             	mov    %rax,%rdi
	e8 93 54 01 00       	call   ADDR <Sql_Pool_FailPoolTimeout>
	e9 e8 11 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x1660>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x47d>
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	49 83 c2 28          	add    $0x28,%r10
	4d 8b 12             	mov    (%r10),%r10
	41 52                	push   %r10
	4c 89 d7             	mov    %r10,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 45 60 03 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	41 5a                	pop    %r10
	4c 89 d0             	mov    %r10,%rax
	48 89 85 30 e3 ff ff 	mov    %rax,-0x1cd0(%rbp)
	4c 89 d7             	mov    %r10,%rdi
	e8 94 9b fb ff       	call   ADDR <async_mutex_TMutex_Unlock>
	48 8b bd 30 e3 ff ff 	mov    -0x1cd0(%rbp),%rdi
	e8 e1 48 03 00       	call   ADDR <_ClassRelease>
	48 c7 85 30 e3 ff ff 	movq   $0x0,-0x1cd0(%rbp)
	00 00 00 00 
	48 0f b6 45 a0       	movzbq -0x60(%rbp),%rax
	48 85 c0             	test   %rax,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x4d8>
	e9 13 03 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x7eb>
	c7 c0 01 00 00 00    	mov    $0x1,%eax
	88 45 90             	mov    %al,-0x70(%rbp)
	48 8d bd 80 fd ff ff 	lea    -0x280(%rbp),%rdi
	e8 ca c2 04 00       	call   ADDR <_PushExcFrame>
	48 8d bd 80 fd ff ff 	lea    -0x280(%rbp),%rdi
	e8 29 74 02 00       	call   ADDR <_blaise_setjmp>
	85 c0                	test   %eax,%eax
	0f 85 87 00 00 00    	jne    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x588>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x506>
	48 83 ec 10          	sub    $0x10,%rsp
	e8 00 22 fa ff       	call   ADDR <Sql_Types_SqlNoDeadline>
	48 8d 0c 24          	lea    (%rsp),%rcx
	48 89 01             	mov    %rax,(%rcx)
	48 89 51 08          	mov    %rdx,0x8(%rcx)
	48 8d 04 24          	lea    (%rsp),%rax
	48 83 ec 08          	sub    $0x8,%rsp
	50                   	push   %rax
	48 8b 04 24          	mov    (%rsp),%rax
	50                   	push   %rax
	4c 8b 55 d0          	mov    -0x30(%rbp),%r10
	5e                   	pop    %rsi
	4c 89 d7             	mov    %r10,%rdi
	48 8b 07             	mov    (%rdi),%rax
	48 8b 40 78          	mov    0x78(%rax),%rax
	ff d0                	call   *%rax
	48 83 ec 28          	sub    $0x28,%rsp
	48 89 04 24          	mov    %rax,(%rsp)
	48 89 54 24 08       	mov    %rdx,0x8(%rsp)
	48 89 5c 24 10       	mov    %rbx,0x10(%rsp)
	f2 0f 11 44 24 18    	movsd  %xmm0,0x18(%rsp)
	f2 0f 11 4c 24 20    	movsd  %xmm1,0x20(%rsp)
	48 8b 5c 24 28       	mov    0x28(%rsp),%rbx
	48 8b 04 24          	mov    (%rsp),%rax
	48 8b 54 24 08       	mov    0x8(%rsp),%rdx
	48 8b 5c 24 10       	mov    0x10(%rsp),%rbx
	f2 0f 10 44 24 18    	movsd  0x18(%rsp),%xmm0
	f2 0f 10 4c 24 20    	movsd  0x20(%rsp),%xmm1
	48 83 c4 28          	add    $0x28,%rsp
	48 83 c4 20          	add    $0x20,%rsp
	e8 cf c2 04 00       	call   ADDR <_PopExcFrame>
	e9 e2 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x66a>
	e8 fe d9 04 00       	call   ADDR <_CurrentException>
	50                   	push   %rax
	48 83 ec 08          	sub    $0x8,%rsp
	e8 bb c2 04 00       	call   ADDR <_PopExcFrame>
	48 83 c4 08          	add    $0x8,%rsp
	41 5f                	pop    %r15
	4c 89 ff             	mov    %r15,%rdi
	48 8d 35 f4 c0 06 00 	lea    0x6c0f4(%rip),%rsi        # ADDR <typeinfo_SysUtils_Exception>
	e8 02 db 04 00       	call   ADDR <_IsInstance>
	85 c0                	test   %eax,%eax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x5b9>
	e9 a4 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x65d>
	48 8b 7d 88          	mov    -0x78(%rbp),%rdi
	e8 d9 47 03 00       	call   ADDR <_ClassRelease>
	4c 89 7d 88          	mov    %r15,-0x78(%rbp)
	48 8d bd 80 fb ff ff 	lea    -0x480(%rbp),%rdi
	e8 e5 c1 04 00       	call   ADDR <_PushExcFrame>
	48 8d bd 80 fb ff ff 	lea    -0x480(%rbp),%rdi
	e8 44 73 02 00       	call   ADDR <_blaise_setjmp>
	85 c0                	test   %eax,%eax
	0f 85 3b 00 00 00    	jne    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x621>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x5eb>
	48 8b 45 d0          	mov    -0x30(%rbp),%rax
	50                   	push   %rax
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	5e                   	pop    %rsi
	4c 89 d7             	mov    %r10,%rdi
	e8 99 f8 ff ff       	call   ADDR <Sql_Pool_TSqlPool_Forget>
	c7 c0 00 00 00 00    	mov    $0x0,%eax
	88 45 90             	mov    %al,-0x70(%rbp)
	e8 47 c2 04 00       	call   ADDR <_PopExcFrame>
	48 8b 7d 88          	mov    -0x78(%rbp),%rdi
	e8 87 47 03 00       	call   ADDR <_ClassRelease>
	48 c7 45 88 00 00 00 	movq   $0x0,-0x78(%rbp)
	00 
	e9 37 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x658>
	e8 65 d9 04 00       	call   ADDR <_CurrentException>
	50                   	push   %rax
	48 83 ec 08          	sub    $0x8,%rsp
	e8 22 c2 04 00       	call   ADDR <_PopExcFrame>
	48 83 c4 08          	add    $0x8,%rsp
	48 8b 7d 88          	mov    -0x78(%rbp),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 5a 47 03 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	48 c7 45 88 00 00 00 	movq   $0x0,-0x78(%rbp)
	00 
	5f                   	pop    %rdi
	e8 fe d8 04 00       	call   ADDR <_Reraise>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x658>
	e9 0d 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x66a>
	4c 89 ff             	mov    %r15,%rdi
	e8 ec d8 04 00       	call   ADDR <_Reraise>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x66a>
	48 0f b6 45 90       	movzbq -0x70(%rbp),%rax
	83 f0 01             	xor    $0x1,%eax
	48 85 c0             	test   %rax,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x680>
	e9 0a 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x68a>
	e9 c7 0f 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x164c>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x68a>
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	49 83 c2 28          	add    $0x28,%r10
	4d 8b 12             	mov    (%r10),%r10
	41 52                	push   %r10
	4c 89 d7             	mov    %r10,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 38 5e 03 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	41 5a                	pop    %r10
	4c 89 d0             	mov    %r10,%rax
	48 89 85 30 e3 ff ff 	mov    %rax,-0x1cd0(%rbp)
	4c 89 d7             	mov    %r10,%rdi
	e8 8f 98 fb ff       	call   ADDR <async_mutex_TMutex_Lock_D_>
	48 8b bd 30 e3 ff ff 	mov    -0x1cd0(%rbp),%rdi
	e8 d4 46 03 00       	call   ADDR <_ClassRelease>
	48 c7 85 30 e3 ff ff 	movq   $0x0,-0x1cd0(%rbp)
	00 00 00 00 
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 58          	add    $0x58,%rcx
	48 0f b6 01          	movzbq (%rcx),%rax
	48 85 c0             	test   %rax,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x6ec>
	e9 73 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x75f>
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	49 83 c2 28          	add    $0x28,%r10
	4d 8b 12             	mov    (%r10),%r10
	41 52                	push   %r10
	4c 89 d7             	mov    %r10,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 d6 5d 03 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	41 5a                	pop    %r10
	4c 89 d0             	mov    %r10,%rax
	48 89 85 30 e3 ff ff 	mov    %rax,-0x1cd0(%rbp)
	4c 89 d7             	mov    %r10,%rdi
	e8 25 99 fb ff       	call   ADDR <async_mutex_TMutex_Unlock>
	48 8b bd 30 e3 ff ff 	mov    -0x1cd0(%rbp),%rdi
	e8 72 46 03 00       	call   ADDR <_ClassRelease>
	48 c7 85 30 e3 ff ff 	movq   $0x0,-0x1cd0(%rbp)
	00 00 00 00 
	48 8b 45 d0          	mov    -0x30(%rbp),%rax
	50                   	push   %rax
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	5e                   	pop    %rsi
	4c 89 d7             	mov    %r10,%rdi
	e8 50 f7 ff ff       	call   ADDR <Sql_Pool_TSqlPool_Forget>
	48 8d 05 a6 6a 06 00 	lea    0x66aa6(%rip),%rax        # ADDR <__s0+0x18>
	48 89 c7             	mov    %rax,%rdi
	e8 d4 50 01 00       	call   ADDR <Sql_Pool_FailPoolClosed>
	e9 06 0f 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x1660>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x75f>
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	49 83 c2 28          	add    $0x28,%r10
	4d 8b 12             	mov    (%r10),%r10
	41 52                	push   %r10
	4c 89 d7             	mov    %r10,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 63 5d 03 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	41 5a                	pop    %r10
	4c 89 d0             	mov    %r10,%rax
	48 89 85 30 e3 ff ff 	mov    %rax,-0x1cd0(%rbp)
	4c 89 d7             	mov    %r10,%rdi
	e8 b2 98 fb ff       	call   ADDR <async_mutex_TMutex_Unlock>
	48 8b bd 30 e3 ff ff 	mov    -0x1cd0(%rbp),%rdi
	e8 ff 45 03 00       	call   ADDR <_ClassRelease>
	48 c7 85 30 e3 ff ff 	movq   $0x0,-0x1cd0(%rbp)
	00 00 00 00 
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	4c 89 d7             	mov    %r10,%rdi
	e8 31 ef ff ff       	call   ADDR <Sql_Pool_TSqlPool_NoteAcquired>
	48 8b 45 d0          	mov    -0x30(%rbp),%rax
	50                   	push   %rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 17 5d 03 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	48 8b 45 d8          	mov    -0x28(%rbp),%rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 c3 45 03 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	58                   	pop    %rax
	48 89 45 d8          	mov    %rax,-0x28(%rbp)
	e9 7a 0e 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x1660>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x7eb>
	48 0f b6 45 98       	movzbq -0x68(%rbp),%rax
	48 85 c0             	test   %rax,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x7fe>
	e9 ec 02 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0xaea>
	48 8d bd 80 f9 ff ff 	lea    -0x680(%rbp),%rdi
	e8 ad bf 04 00       	call   ADDR <_PushExcFrame>
	48 8d bd 80 f9 ff ff 	lea    -0x680(%rbp),%rdi
	e8 0c 71 02 00       	call   ADDR <_blaise_setjmp>
	85 c0                	test   %eax,%eax
	0f 85 76 00 00 00    	jne    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x894>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x823>
	48 8b 45 f0          	mov    -0x10(%rbp),%rax
	50                   	push   %rax
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 08          	add    $0x8,%rcx
	48 8b 01             	mov    (%rcx),%rax
	49 89 c2             	mov    %rax,%r10
	41 52                	push   %r10
	4c 89 d7             	mov    %r10,%rdi
	e8 9b 5c 03 00       	call   ADDR <_ClassAddRef>
	41 5a                	pop    %r10
	4c 89 d0             	mov    %r10,%rax
	48 89 85 30 e3 ff ff 	mov    %rax,-0x1cd0(%rbp)
	5e                   	pop    %rsi
	4c 89 d7             	mov    %r10,%rdi
	48 8b 07             	mov    (%rdi),%rax
	48 8b 40 20          	mov    0x20(%rax),%rax
	ff d0                	call   *%rax
	50                   	push   %rax
	48 8b 45 d0          	mov    -0x30(%rbp),%rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 31 45 03 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	58                   	pop    %rax
	48 89 45 d0          	mov    %rax,-0x30(%rbp)
	48 8b bd 30 e3 ff ff 	mov    -0x1cd0(%rbp),%rdi
	e8 1c 45 03 00       	call   ADDR <_ClassRelease>
	48 c7 85 30 e3 ff ff 	movq   $0x0,-0x1cd0(%rbp)
	00 00 00 00 
	e8 c3 bf 04 00       	call   ADDR <_PopExcFrame>
	e9 f5 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x989>
	e8 f2 d6 04 00       	call   ADDR <_CurrentException>
	50                   	push   %rax
	48 83 ec 08          	sub    $0x8,%rsp
	e8 af bf 04 00       	call   ADDR <_PopExcFrame>
	48 83 c4 08          	add    $0x8,%rsp
	41 5f                	pop    %r15
	4c 89 ff             	mov    %r15,%rdi
	48 8d 35 e8 bd 06 00 	lea    0x6bde8(%rip),%rsi        # ADDR <typeinfo_SysUtils_Exception>
	e8 f6 d7 04 00       	call   ADDR <_IsInstance>
	85 c0                	test   %eax,%eax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x8c5>
	e9 b7 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x97c>
	48 8b 7d 88          	mov    -0x78(%rbp),%rdi
	e8 cd 44 03 00       	call   ADDR <_ClassRelease>
	4c 89 7d 88          	mov    %r15,-0x78(%rbp)
	48 8d bd 80 f7 ff ff 	lea    -0x880(%rbp),%rdi
	e8 d9 be 04 00       	call   ADDR <_PushExcFrame>
	48 8d bd 80 f7 ff ff 	lea    -0x880(%rbp),%rdi
	e8 38 70 02 00       	call   ADDR <_blaise_setjmp>
	85 c0                	test   %eax,%eax
	0f 85 4e 00 00 00    	jne    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x940>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x8f7>
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	4c 89 d7             	mov    %r10,%rdi
	e8 7f e8 ff ff       	call   ADDR <Sql_Pool_TSqlPool_ReleaseCreationSlot>
	48 8b 45 88          	mov    -0x78(%rbp),%rax
	48 85 c0             	test   %rax,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x915>
	e8 76 d6 04 00       	call   ADDR <_CurrentException>
	48 c7 45 88 00 00 00 	movq   $0x0,-0x78(%rbp)
	00 
	48 89 c7             	mov    %rax,%rdi
	e8 2c d6 04 00       	call   ADDR <_Reraise>
	e8 28 bf 04 00       	call   ADDR <_PopExcFrame>
	48 8b 7d 88          	mov    -0x78(%rbp),%rdi
	e8 68 44 03 00       	call   ADDR <_ClassRelease>
	48 c7 45 88 00 00 00 	movq   $0x0,-0x78(%rbp)
	00 
	e9 37 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x977>
	e8 46 d6 04 00       	call   ADDR <_CurrentException>
	50                   	push   %rax
	48 83 ec 08          	sub    $0x8,%rsp
	e8 03 bf 04 00       	call   ADDR <_PopExcFrame>
	48 83 c4 08          	add    $0x8,%rsp
	48 8b 7d 88          	mov    -0x78(%rbp),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 3b 44 03 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	48 c7 45 88 00 00 00 	movq   $0x0,-0x78(%rbp)
	00 
	5f                   	pop    %rdi
	e8 df d5 04 00       	call   ADDR <_Reraise>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x977>
	e9 0d 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x989>
	4c 89 ff             	mov    %r15,%rdi
	e8 cd d5 04 00       	call   ADDR <_Reraise>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x989>
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	49 83 c2 28          	add    $0x28,%r10
	4d 8b 12             	mov    (%r10),%r10
	41 52                	push   %r10
	4c 89 d7             	mov    %r10,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 39 5b 03 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	41 5a                	pop    %r10
	4c 89 d0             	mov    %r10,%rax
	48 89 85 30 e3 ff ff 	mov    %rax,-0x1cd0(%rbp)
	4c 89 d7             	mov    %r10,%rdi
	e8 90 95 fb ff       	call   ADDR <async_mutex_TMutex_Lock_D_>
	48 8b bd 30 e3 ff ff 	mov    -0x1cd0(%rbp),%rdi
	e8 d5 43 03 00       	call   ADDR <_ClassRelease>
	48 c7 85 30 e3 ff ff 	movq   $0x0,-0x1cd0(%rbp)
	00 00 00 00 
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 58          	add    $0x58,%rcx
	48 0f b6 01          	movzbq (%rcx),%rax
	48 85 c0             	test   %rax,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x9eb>
	e9 73 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0xa5e>
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	49 83 c2 28          	add    $0x28,%r10
	4d 8b 12             	mov    (%r10),%r10
	41 52                	push   %r10
	4c 89 d7             	mov    %r10,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 d7 5a 03 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	41 5a                	pop    %r10
	4c 89 d0             	mov    %r10,%rax
	48 89 85 30 e3 ff ff 	mov    %rax,-0x1cd0(%rbp)
	4c 89 d7             	mov    %r10,%rdi
	e8 26 96 fb ff       	call   ADDR <async_mutex_TMutex_Unlock>
	48 8b bd 30 e3 ff ff 	mov    -0x1cd0(%rbp),%rdi
	e8 73 43 03 00       	call   ADDR <_ClassRelease>
	48 c7 85 30 e3 ff ff 	movq   $0x0,-0x1cd0(%rbp)
	00 00 00 00 
	48 8b 45 d0          	mov    -0x30(%rbp),%rax
	50                   	push   %rax
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	5e                   	pop    %rsi
	4c 89 d7             	mov    %r10,%rdi
	e8 51 f4 ff ff       	call   ADDR <Sql_Pool_TSqlPool_Forget>
	48 8d 05 a7 67 06 00 	lea    0x667a7(%rip),%rax        # ADDR <__s0+0x18>
	48 89 c7             	mov    %rax,%rdi
	e8 d5 4d 01 00       	call   ADDR <Sql_Pool_FailPoolClosed>
	e9 07 0c 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x1660>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0xa5e>
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	49 83 c2 28          	add    $0x28,%r10
	4d 8b 12             	mov    (%r10),%r10
	41 52                	push   %r10
	4c 89 d7             	mov    %r10,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 64 5a 03 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	41 5a                	pop    %r10
	4c 89 d0             	mov    %r10,%rax
	48 89 85 30 e3 ff ff 	mov    %rax,-0x1cd0(%rbp)
	4c 89 d7             	mov    %r10,%rdi
	e8 b3 95 fb ff       	call   ADDR <async_mutex_TMutex_Unlock>
	48 8b bd 30 e3 ff ff 	mov    -0x1cd0(%rbp),%rdi
	e8 00 43 03 00       	call   ADDR <_ClassRelease>
	48 c7 85 30 e3 ff ff 	movq   $0x0,-0x1cd0(%rbp)
	00 00 00 00 
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	4c 89 d7             	mov    %r10,%rdi
	e8 32 ec ff ff       	call   ADDR <Sql_Pool_TSqlPool_NoteAcquired>
	48 8b 45 d0          	mov    -0x30(%rbp),%rax
	50                   	push   %rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 18 5a 03 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	48 8b 45 d8          	mov    -0x28(%rbp),%rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 c4 42 03 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	58                   	pop    %rax
	48 89 45 d8          	mov    %rax,-0x28(%rbp)
	e9 7b 0b 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x1660>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0xaea>
	48 0f b6 45 c0       	movzbq -0x40(%rbp),%rax
	83 f0 01             	xor    $0x1,%eax
	48 85 c0             	test   %rax,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Pool_TSqlPool_AcquireSession+0xb00>
	e9 89 05 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x1089>
	48 8d bd 80 f5 ff ff 	lea    -0xa80(%rbp),%rdi
	e8 ab bc 04 00       	call   ADDR <_PushExcFrame>
	48 8d bd 80 f5 ff ff 	lea    -0xa80(%rbp),%rdi
	e8 0a 6e 02 00       	call   ADDR <_blaise_setjmp>
	85 c0                	test   %eax,%eax
	0f 85 71 00 00 00    	jne    ADDR <Sql_Pool_TSqlPool_AcquireSession+0xb91>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0xb25>
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	49 83 c2 30          	add    $0x30,%r10
	49 8b 42 08          	mov    0x8(%r10),%rax
	4d 8b 12             	mov    (%r10),%r10
	50                   	push   %rax
	41 52                	push   %r10
	4c 89 d7             	mov    %r10,%rdi
	e8 9c 59 03 00       	call   ADDR <_ClassAddRef>
	41 5a                	pop    %r10
	4c 89 d0             	mov    %r10,%rax
	48 89 85 30 e3 ff ff 	mov    %rax,-0x1cd0(%rbp)
	58                   	pop    %rax
	4c 8b 58 18          	mov    0x18(%rax),%r11
	4c 89 d7             	mov    %r10,%rdi
	41 ff d3             	call   *%r11
	50                   	push   %rax
	48 8b 45 d0          	mov    -0x30(%rbp),%rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 34 42 03 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	58                   	pop    %rax
	48 89 45 d0          	mov    %rax,-0x30(%rbp)
	48 8b bd 30 e3 ff ff 	mov    -0x1cd0(%rbp),%rdi
	e8 1f 42 03 00       	call   ADDR <_ClassRelease>
	48 c7 85 30 e3 ff ff 	movq   $0x0,-0x1cd0(%rbp)
	00 00 00 00 
	e8 c6 bc 04 00       	call   ADDR <_PopExcFrame>
	e9 d0 01 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0xd61>
	e8 f5 d3 04 00       	call   ADDR <_CurrentException>
	50                   	push   %rax
	48 83 ec 08          	sub    $0x8,%rsp
	e8 b2 bc 04 00       	call   ADDR <_PopExcFrame>
	48 83 c4 08          	add    $0x8,%rsp
	41 5f                	pop    %r15
	4c 89 ff             	mov    %r15,%rdi
	48 8d 35 73 f8 06 00 	lea    0x6f873(%rip),%rsi        # ADDR <typeinfo_async_fibers_EFiberCancelled>
	e8 f9 d4 04 00       	call   ADDR <_IsInstance>
	85 c0                	test   %eax,%eax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Pool_TSqlPool_AcquireSession+0xbc2>
	e9 b7 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0xc79>
	48 8b 7d 88          	mov    -0x78(%rbp),%rdi
	e8 d0 41 03 00       	call   ADDR <_ClassRelease>
	4c 89 7d 88          	mov    %r15,-0x78(%rbp)
	48 8d bd 80 f3 ff ff 	lea    -0xc80(%rbp),%rdi
	e8 dc bb 04 00       	call   ADDR <_PushExcFrame>
	48 8d bd 80 f3 ff ff 	lea    -0xc80(%rbp),%rdi
	e8 3b 6d 02 00       	call   ADDR <_blaise_setjmp>
	85 c0                	test   %eax,%eax
	0f 85 4e 00 00 00    	jne    ADDR <Sql_Pool_TSqlPool_AcquireSession+0xc3d>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0xbf4>
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	4c 89 d7             	mov    %r10,%rdi
	e8 43 e7 ff ff       	call   ADDR <Sql_Pool_TSqlPool_LeaveWaiter>
	48 8b 45 88          	mov    -0x78(%rbp),%rax
	48 85 c0             	test   %rax,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Pool_TSqlPool_AcquireSession+0xc12>
	e8 79 d3 04 00       	call   ADDR <_CurrentException>
	48 c7 45 88 00 00 00 	movq   $0x0,-0x78(%rbp)
	00 
	48 89 c7             	mov    %rax,%rdi
	e8 2f d3 04 00       	call   ADDR <_Reraise>
	e8 2b bc 04 00       	call   ADDR <_PopExcFrame>
	48 8b 7d 88          	mov    -0x78(%rbp),%rdi
	e8 6b 41 03 00       	call   ADDR <_ClassRelease>
	48 c7 45 88 00 00 00 	movq   $0x0,-0x78(%rbp)
	00 
	e9 37 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0xc74>
	e8 49 d3 04 00       	call   ADDR <_CurrentException>
	50                   	push   %rax
	48 83 ec 08          	sub    $0x8,%rsp
	e8 06 bc 04 00       	call   ADDR <_PopExcFrame>
	48 83 c4 08          	add    $0x8,%rsp
	48 8b 7d 88          	mov    -0x78(%rbp),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 3e 41 03 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	48 c7 45 88 00 00 00 	movq   $0x0,-0x78(%rbp)
	00 
	5f                   	pop    %rdi
	e8 e2 d2 04 00       	call   ADDR <_Reraise>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0xc74>
	e9 e8 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0xd61>
	4c 89 ff             	mov    %r15,%rdi
	48 8d 35 18 ba 06 00 	lea    0x6ba18(%rip),%rsi        # ADDR <typeinfo_SysUtils_Exception>
	e8 26 d4 04 00       	call   ADDR <_IsInstance>
	85 c0                	test   %eax,%eax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Pool_TSqlPool_AcquireSession+0xc95>
	e9 bf 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0xd54>
	48 8b 7d 88          	mov    -0x78(%rbp),%rdi
	e8 fd 40 03 00       	call   ADDR <_ClassRelease>
	4c 89 7d 88          	mov    %r15,-0x78(%rbp)
	48 8d bd 80 f1 ff ff 	lea    -0xe80(%rbp),%rdi
	e8 09 bb 04 00       	call   ADDR <_PushExcFrame>
	48 8d bd 80 f1 ff ff 	lea    -0xe80(%rbp),%rdi
	e8 68 6c 02 00       	call   ADDR <_blaise_setjmp>
	85 c0                	test   %eax,%eax
	0f 85 56 00 00 00    	jne    ADDR <Sql_Pool_TSqlPool_AcquireSession+0xd18>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0xcc7>
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	4c 89 d7             	mov    %r10,%rdi
	e8 70 e6 ff ff       	call   ADDR <Sql_Pool_TSqlPool_LeaveWaiter>
	48 8d 05 19 65 06 00 	lea    0x66519(%rip),%rax        # ADDR <__s0+0x18>
	48 89 c7             	mov    %rax,%rdi
	e8 47 4b 01 00       	call   ADDR <Sql_Pool_FailPoolClosed>
	e8 6b bb 04 00       	call   ADDR <_PopExcFrame>
	48 8b 7d 88          	mov    -0x78(%rbp),%rdi
	e8 ab 40 03 00       	call   ADDR <_ClassRelease>
	48 c7 45 88 00 00 00 	movq   $0x0,-0x78(%rbp)
	00 
	e9 63 09 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x1660>
	e8 50 bb 04 00       	call   ADDR <_PopExcFrame>
	48 8b 7d 88          	mov    -0x78(%rbp),%rdi
	e8 90 40 03 00       	call   ADDR <_ClassRelease>
	48 c7 45 88 00 00 00 	movq   $0x0,-0x78(%rbp)
	00 
	e9 37 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0xd4f>
	e8 6e d2 04 00       	call   ADDR <_CurrentException>
	50                   	push   %rax
	48 83 ec 08          	sub    $0x8,%rsp
	e8 2b bb 04 00       	call   ADDR <_PopExcFrame>
	48 83 c4 08          	add    $0x8,%rsp
	48 8b 7d 88          	mov    -0x78(%rbp),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 63 40 03 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	48 c7 45 88 00 00 00 	movq   $0x0,-0x78(%rbp)
	00 
	5f                   	pop    %rdi
	e8 07 d2 04 00       	call   ADDR <_Reraise>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0xd4f>
	e9 0d 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0xd61>
	4c 89 ff             	mov    %r15,%rdi
	e8 f5 d1 04 00       	call   ADDR <_Reraise>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0xd61>
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	4c 89 d7             	mov    %r10,%rdi
	e8 d6 e5 ff ff       	call   ADDR <Sql_Pool_TSqlPool_LeaveWaiter>
	c7 c0 00 00 00 00    	mov    $0x0,%eax
	88 45 c8             	mov    %al,-0x38(%rbp)
	c7 c0 01 00 00 00    	mov    $0x1,%eax
	88 45 90             	mov    %al,-0x70(%rbp)
	48 8d bd 80 ef ff ff 	lea    -0x1080(%rbp),%rdi
	e8 2c ba 04 00       	call   ADDR <_PushExcFrame>
	48 8d bd 80 ef ff ff 	lea    -0x1080(%rbp),%rdi
	e8 8b 6b 02 00       	call   ADDR <_blaise_setjmp>
	85 c0                	test   %eax,%eax
	0f 85 87 00 00 00    	jne    ADDR <Sql_Pool_TSqlPool_AcquireSession+0xe26>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0xda4>
	48 83 ec 10          	sub    $0x10,%rsp
	e8 62 19 fa ff       	call   ADDR <Sql_Types_SqlNoDeadline>
	48 8d 0c 24          	lea    (%rsp),%rcx
	48 89 01             	mov    %rax,(%rcx)
	48 89 51 08          	mov    %rdx,0x8(%rcx)
	48 8d 04 24          	lea    (%rsp),%rax
	48 83 ec 08          	sub    $0x8,%rsp
	50                   	push   %rax
	48 8b 04 24          	mov    (%rsp),%rax
	50                   	push   %rax
	4c 8b 55 d0          	mov    -0x30(%rbp),%r10
	5e                   	pop    %rsi
	4c 89 d7             	mov    %r10,%rdi
	48 8b 07             	mov    (%rdi),%rax
	48 8b 40 78          	mov    0x78(%rax),%rax
	ff d0                	call   *%rax
	48 83 ec 28          	sub    $0x28,%rsp
	48 89 04 24          	mov    %rax,(%rsp)
	48 89 54 24 08       	mov    %rdx,0x8(%rsp)
	48 89 5c 24 10       	mov    %rbx,0x10(%rsp)
	f2 0f 11 44 24 18    	movsd  %xmm0,0x18(%rsp)
	f2 0f 11 4c 24 20    	movsd  %xmm1,0x20(%rsp)
	48 8b 5c 24 28       	mov    0x28(%rsp),%rbx
	48 8b 04 24          	mov    (%rsp),%rax
	48 8b 54 24 08       	mov    0x8(%rsp),%rdx
	48 8b 5c 24 10       	mov    0x10(%rsp),%rbx
	f2 0f 10 44 24 18    	movsd  0x18(%rsp),%xmm0
	f2 0f 10 4c 24 20    	movsd  0x20(%rsp),%xmm1
	48 83 c4 28          	add    $0x28,%rsp
	48 83 c4 20          	add    $0x20,%rsp
	e8 31 ba 04 00       	call   ADDR <_PopExcFrame>
	e9 e2 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0xf08>
	e8 60 d1 04 00       	call   ADDR <_CurrentException>
	50                   	push   %rax
	48 83 ec 08          	sub    $0x8,%rsp
	e8 1d ba 04 00       	call   ADDR <_PopExcFrame>
	48 83 c4 08          	add    $0x8,%rsp
	41 5f                	pop    %r15
	4c 89 ff             	mov    %r15,%rdi
	48 8d 35 56 b8 06 00 	lea    0x6b856(%rip),%rsi        # ADDR <typeinfo_SysUtils_Exception>
	e8 64 d2 04 00       	call   ADDR <_IsInstance>
	85 c0                	test   %eax,%eax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Pool_TSqlPool_AcquireSession+0xe57>
	e9 a4 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0xefb>
	48 8b 7d 88          	mov    -0x78(%rbp),%rdi
	e8 3b 3f 03 00       	call   ADDR <_ClassRelease>
	4c 89 7d 88          	mov    %r15,-0x78(%rbp)
	48 8d bd 80 ed ff ff 	lea    -0x1280(%rbp),%rdi
	e8 47 b9 04 00       	call   ADDR <_PushExcFrame>
	48 8d bd 80 ed ff ff 	lea    -0x1280(%rbp),%rdi
	e8 a6 6a 02 00       	call   ADDR <_blaise_setjmp>
	85 c0                	test   %eax,%eax
	0f 85 3b 00 00 00    	jne    ADDR <Sql_Pool_TSqlPool_AcquireSession+0xebf>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0xe89>
	48 8b 45 d0          	mov    -0x30(%rbp),%rax
	50                   	push   %rax
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	5e                   	pop    %rsi
	4c 89 d7             	mov    %r10,%rdi
	e8 fb ef ff ff       	call   ADDR <Sql_Pool_TSqlPool_Forget>
	c7 c0 00 00 00 00    	mov    $0x0,%eax
	88 45 90             	mov    %al,-0x70(%rbp)
	e8 a9 b9 04 00       	call   ADDR <_PopExcFrame>
	48 8b 7d 88          	mov    -0x78(%rbp),%rdi
	e8 e9 3e 03 00       	call   ADDR <_ClassRelease>
	48 c7 45 88 00 00 00 	movq   $0x0,-0x78(%rbp)
	00 
	e9 37 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0xef6>
	e8 c7 d0 04 00       	call   ADDR <_CurrentException>
	50                   	push   %rax
	48 83 ec 08          	sub    $0x8,%rsp
	e8 84 b9 04 00       	call   ADDR <_PopExcFrame>
	48 83 c4 08          	add    $0x8,%rsp
	48 8b 7d 88          	mov    -0x78(%rbp),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 bc 3e 03 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	48 c7 45 88 00 00 00 	movq   $0x0,-0x78(%rbp)
	00 
	5f                   	pop    %rdi
	e8 60 d0 04 00       	call   ADDR <_Reraise>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0xef6>
	e9 0d 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0xf08>
	4c 89 ff             	mov    %r15,%rdi
	e8 4e d0 04 00       	call   ADDR <_Reraise>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0xf08>
	48 0f b6 45 90       	movzbq -0x70(%rbp),%rax
	83 f0 01             	xor    $0x1,%eax
	48 85 c0             	test   %rax,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Pool_TSqlPool_AcquireSession+0xf1e>
	e9 0a 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0xf28>
	e9 29 07 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x164c>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0xf28>
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	49 83 c2 28          	add    $0x28,%r10
	4d 8b 12             	mov    (%r10),%r10
	41 52                	push   %r10
	4c 89 d7             	mov    %r10,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 9a 55 03 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	41 5a                	pop    %r10
	4c 89 d0             	mov    %r10,%rax
	48 89 85 30 e3 ff ff 	mov    %rax,-0x1cd0(%rbp)
	4c 89 d7             	mov    %r10,%rdi
	e8 f1 8f fb ff       	call   ADDR <async_mutex_TMutex_Lock_D_>
	48 8b bd 30 e3 ff ff 	mov    -0x1cd0(%rbp),%rdi
	e8 36 3e 03 00       	call   ADDR <_ClassRelease>
	48 c7 85 30 e3 ff ff 	movq   $0x0,-0x1cd0(%rbp)
	00 00 00 00 
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 58          	add    $0x58,%rcx
	48 0f b6 01          	movzbq (%rcx),%rax
	48 85 c0             	test   %rax,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Pool_TSqlPool_AcquireSession+0xf8a>
	e9 73 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0xffd>
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	49 83 c2 28          	add    $0x28,%r10
	4d 8b 12             	mov    (%r10),%r10
	41 52                	push   %r10
	4c 89 d7             	mov    %r10,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 38 55 03 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	41 5a                	pop    %r10
	4c 89 d0             	mov    %r10,%rax
	48 89 85 30 e3 ff ff 	mov    %rax,-0x1cd0(%rbp)
	4c 89 d7             	mov    %r10,%rdi
	e8 87 90 fb ff       	call   ADDR <async_mutex_TMutex_Unlock>
	48 8b bd 30 e3 ff ff 	mov    -0x1cd0(%rbp),%rdi
	e8 d4 3d 03 00       	call   ADDR <_ClassRelease>
	48 c7 85 30 e3 ff ff 	movq   $0x0,-0x1cd0(%rbp)
	00 00 00 00 
	48 8b 45 d0          	mov    -0x30(%rbp),%rax
	50                   	push   %rax
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	5e                   	pop    %rsi
	4c 89 d7             	mov    %r10,%rdi
	e8 b2 ee ff ff       	call   ADDR <Sql_Pool_TSqlPool_Forget>
	48 8d 05 08 62 06 00 	lea    0x66208(%rip),%rax        # ADDR <__s0+0x18>
	48 89 c7             	mov    %rax,%rdi
	e8 36 48 01 00       	call   ADDR <Sql_Pool_FailPoolClosed>
	e9 68 06 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x1660>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0xffd>
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	49 83 c2 28          	add    $0x28,%r10
	4d 8b 12             	mov    (%r10),%r10
	41 52                	push   %r10
	4c 89 d7             	mov    %r10,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 c5 54 03 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	41 5a                	pop    %r10
	4c 89 d0             	mov    %r10,%rax
	48 89 85 30 e3 ff ff 	mov    %rax,-0x1cd0(%rbp)
	4c 89 d7             	mov    %r10,%rdi
	e8 14 90 fb ff       	call   ADDR <async_mutex_TMutex_Unlock>
	48 8b bd 30 e3 ff ff 	mov    -0x1cd0(%rbp),%rdi
	e8 61 3d 03 00       	call   ADDR <_ClassRelease>
	48 c7 85 30 e3 ff ff 	movq   $0x0,-0x1cd0(%rbp)
	00 00 00 00 
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	4c 89 d7             	mov    %r10,%rdi
	e8 93 e6 ff ff       	call   ADDR <Sql_Pool_TSqlPool_NoteAcquired>
	48 8b 45 d0          	mov    -0x30(%rbp),%rax
	50                   	push   %rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 79 54 03 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	48 8b 45 d8          	mov    -0x28(%rbp),%rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 25 3d 03 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	58                   	pop    %rax
	48 89 45 d8          	mov    %rax,-0x28(%rbp)
	e9 dc 05 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x1660>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x1089>
	48 8b 45 b8          	mov    -0x48(%rbp),%rax
	48 3d 60 ea 00 00    	cmp    $0xea60,%rax
	0f 8f 05 00 00 00    	jg     ADDR <Sql_Pool_TSqlPool_AcquireSession+0x109e>
	e9 0e 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x10ac>
	c7 c0 60 ea 00 00    	mov    $0xea60,%eax
	89 45 b0             	mov    %eax,-0x50(%rbp)
	e9 0f 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x10bb>
	48 8b 45 b8          	mov    -0x48(%rbp),%rax
	48 63 c0             	movslq %eax,%rax
	89 45 b0             	mov    %eax,-0x50(%rbp)
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x10bb>
	48 8d bd 80 eb ff ff 	lea    -0x1480(%rbp),%rdi
	e8 f0 b6 04 00       	call   ADDR <_PushExcFrame>
	48 8d bd 80 eb ff ff 	lea    -0x1480(%rbp),%rdi
	e8 4f 68 02 00       	call   ADDR <_blaise_setjmp>
	85 c0                	test   %eax,%eax
	0f 85 66 00 00 00    	jne    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x1141>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x10e0>
	48 63 45 b0          	movslq -0x50(%rbp),%rax
	50                   	push   %rax
	48 8d 45 d0          	lea    -0x30(%rbp),%rax
	50                   	push   %rax
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	49 83 c2 30          	add    $0x30,%r10
	49 8b 42 08          	mov    0x8(%r10),%rax
	4d 8b 12             	mov    (%r10),%r10
	50                   	push   %rax
	41 52                	push   %r10
	4c 89 d7             	mov    %r10,%rdi
	e8 d7 53 03 00       	call   ADDR <_ClassAddRef>
	41 5a                	pop    %r10
	4c 89 d0             	mov    %r10,%rax
	48 89 85 30 e3 ff ff 	mov    %rax,-0x1cd0(%rbp)
	58                   	pop    %rax
	4c 8b 58 20          	mov    0x20(%rax),%r11
	5a                   	pop    %rdx
	5e                   	pop    %rsi
	4c 89 d7             	mov    %r10,%rdi
	41 ff d3             	call   *%r11
	88 45 a8             	mov    %al,-0x58(%rbp)
	48 8b bd 30 e3 ff ff 	mov    -0x1cd0(%rbp),%rdi
	e8 6f 3c 03 00       	call   ADDR <_ClassRelease>
	48 c7 85 30 e3 ff ff 	movq   $0x0,-0x1cd0(%rbp)
	00 00 00 00 
	e8 16 b7 04 00       	call   ADDR <_PopExcFrame>
	e9 d0 01 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x1311>
	e8 45 ce 04 00       	call   ADDR <_CurrentException>
	50                   	push   %rax
	48 83 ec 08          	sub    $0x8,%rsp
	e8 02 b7 04 00       	call   ADDR <_PopExcFrame>
	48 83 c4 08          	add    $0x8,%rsp
	41 5f                	pop    %r15
	4c 89 ff             	mov    %r15,%rdi
	48 8d 35 c3 f2 06 00 	lea    0x6f2c3(%rip),%rsi        # ADDR <typeinfo_async_fibers_EFiberCancelled>
	e8 49 cf 04 00       	call   ADDR <_IsInstance>
	85 c0                	test   %eax,%eax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x1172>
	e9 b7 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x1229>
	48 8b 7d 88          	mov    -0x78(%rbp),%rdi
	e8 20 3c 03 00       	call   ADDR <_ClassRelease>
	4c 89 7d 88          	mov    %r15,-0x78(%rbp)
	48 8d bd 80 e9 ff ff 	lea    -0x1680(%rbp),%rdi
	e8 2c b6 04 00       	call   ADDR <_PushExcFrame>
	48 8d bd 80 e9 ff ff 	lea    -0x1680(%rbp),%rdi
	e8 8b 67 02 00       	call   ADDR <_blaise_setjmp>
	85 c0                	test   %eax,%eax
	0f 85 4e 00 00 00    	jne    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x11ed>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x11a4>
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	4c 89 d7             	mov    %r10,%rdi
	e8 93 e1 ff ff       	call   ADDR <Sql_Pool_TSqlPool_LeaveWaiter>
	48 8b 45 88          	mov    -0x78(%rbp),%rax
	48 85 c0             	test   %rax,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x11c2>
	e8 c9 cd 04 00       	call   ADDR <_CurrentException>
	48 c7 45 88 00 00 00 	movq   $0x0,-0x78(%rbp)
	00 
	48 89 c7             	mov    %rax,%rdi
	e8 7f cd 04 00       	call   ADDR <_Reraise>
	e8 7b b6 04 00       	call   ADDR <_PopExcFrame>
	48 8b 7d 88          	mov    -0x78(%rbp),%rdi
	e8 bb 3b 03 00       	call   ADDR <_ClassRelease>
	48 c7 45 88 00 00 00 	movq   $0x0,-0x78(%rbp)
	00 
	e9 37 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x1224>
	e8 99 cd 04 00       	call   ADDR <_CurrentException>
	50                   	push   %rax
	48 83 ec 08          	sub    $0x8,%rsp
	e8 56 b6 04 00       	call   ADDR <_PopExcFrame>
	48 83 c4 08          	add    $0x8,%rsp
	48 8b 7d 88          	mov    -0x78(%rbp),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 8e 3b 03 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	48 c7 45 88 00 00 00 	movq   $0x0,-0x78(%rbp)
	00 
	5f                   	pop    %rdi
	e8 32 cd 04 00       	call   ADDR <_Reraise>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x1224>
	e9 e8 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x1311>
	4c 89 ff             	mov    %r15,%rdi
	48 8d 35 68 b4 06 00 	lea    0x6b468(%rip),%rsi        # ADDR <typeinfo_SysUtils_Exception>
	e8 76 ce 04 00       	call   ADDR <_IsInstance>
	85 c0                	test   %eax,%eax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x1245>
	e9 bf 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x1304>
	48 8b 7d 88          	mov    -0x78(%rbp),%rdi
	e8 4d 3b 03 00       	call   ADDR <_ClassRelease>
	4c 89 7d 88          	mov    %r15,-0x78(%rbp)
	48 8d bd 80 e7 ff ff 	lea    -0x1880(%rbp),%rdi
	e8 59 b5 04 00       	call   ADDR <_PushExcFrame>
	48 8d bd 80 e7 ff ff 	lea    -0x1880(%rbp),%rdi
	e8 b8 66 02 00       	call   ADDR <_blaise_setjmp>
	85 c0                	test   %eax,%eax
	0f 85 56 00 00 00    	jne    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x12c8>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x1277>
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	4c 89 d7             	mov    %r10,%rdi
	e8 c0 e0 ff ff       	call   ADDR <Sql_Pool_TSqlPool_LeaveWaiter>
	48 8d 05 69 5f 06 00 	lea    0x65f69(%rip),%rax        # ADDR <__s0+0x18>
	48 89 c7             	mov    %rax,%rdi
	e8 97 45 01 00       	call   ADDR <Sql_Pool_FailPoolClosed>
	e8 bb b5 04 00       	call   ADDR <_PopExcFrame>
	48 8b 7d 88          	mov    -0x78(%rbp),%rdi
	e8 fb 3a 03 00       	call   ADDR <_ClassRelease>
	48 c7 45 88 00 00 00 	movq   $0x0,-0x78(%rbp)
	00 
	e9 b3 03 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x1660>
	e8 a0 b5 04 00       	call   ADDR <_PopExcFrame>
	48 8b 7d 88          	mov    -0x78(%rbp),%rdi
	e8 e0 3a 03 00       	call   ADDR <_ClassRelease>
	48 c7 45 88 00 00 00 	movq   $0x0,-0x78(%rbp)
	00 
	e9 37 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x12ff>
	e8 be cc 04 00       	call   ADDR <_CurrentException>
	50                   	push   %rax
	48 83 ec 08          	sub    $0x8,%rsp
	e8 7b b5 04 00       	call   ADDR <_PopExcFrame>
	48 83 c4 08          	add    $0x8,%rsp
	48 8b 7d 88          	mov    -0x78(%rbp),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 b3 3a 03 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	48 c7 45 88 00 00 00 	movq   $0x0,-0x78(%rbp)
	00 
	5f                   	pop    %rdi
	e8 57 cc 04 00       	call   ADDR <_Reraise>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x12ff>
	e9 0d 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x1311>
	4c 89 ff             	mov    %r15,%rdi
	e8 45 cc 04 00       	call   ADDR <_Reraise>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x1311>
	48 0f b6 45 a8       	movzbq -0x58(%rbp),%rax
	48 85 c0             	test   %rax,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x1324>
	e9 28 03 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x164c>
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	4c 89 d7             	mov    %r10,%rdi
	e8 13 e0 ff ff       	call   ADDR <Sql_Pool_TSqlPool_LeaveWaiter>
	c7 c0 00 00 00 00    	mov    $0x0,%eax
	88 45 c8             	mov    %al,-0x38(%rbp)
	c7 c0 01 00 00 00    	mov    $0x1,%eax
	88 45 90             	mov    %al,-0x70(%rbp)
	48 8d bd 80 e5 ff ff 	lea    -0x1a80(%rbp),%rdi
	e8 69 b4 04 00       	call   ADDR <_PushExcFrame>
	48 8d bd 80 e5 ff ff 	lea    -0x1a80(%rbp),%rdi
	e8 c8 65 02 00       	call   ADDR <_blaise_setjmp>
	85 c0                	test   %eax,%eax
	0f 85 87 00 00 00    	jne    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x13e9>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x1367>
	48 83 ec 10          	sub    $0x10,%rsp
	e8 9f 13 fa ff       	call   ADDR <Sql_Types_SqlNoDeadline>
	48 8d 0c 24          	lea    (%rsp),%rcx
	48 89 01             	mov    %rax,(%rcx)
	48 89 51 08          	mov    %rdx,0x8(%rcx)
	48 8d 04 24          	lea    (%rsp),%rax
	48 83 ec 08          	sub    $0x8,%rsp
	50                   	push   %rax
	48 8b 04 24          	mov    (%rsp),%rax
	50                   	push   %rax
	4c 8b 55 d0          	mov    -0x30(%rbp),%r10
	5e                   	pop    %rsi
	4c 89 d7             	mov    %r10,%rdi
	48 8b 07             	mov    (%rdi),%rax
	48 8b 40 78          	mov    0x78(%rax),%rax
	ff d0                	call   *%rax
	48 83 ec 28          	sub    $0x28,%rsp
	48 89 04 24          	mov    %rax,(%rsp)
	48 89 54 24 08       	mov    %rdx,0x8(%rsp)
	48 89 5c 24 10       	mov    %rbx,0x10(%rsp)
	f2 0f 11 44 24 18    	movsd  %xmm0,0x18(%rsp)
	f2 0f 11 4c 24 20    	movsd  %xmm1,0x20(%rsp)
	48 8b 5c 24 28       	mov    0x28(%rsp),%rbx
	48 8b 04 24          	mov    (%rsp),%rax
	48 8b 54 24 08       	mov    0x8(%rsp),%rdx
	48 8b 5c 24 10       	mov    0x10(%rsp),%rbx
	f2 0f 10 44 24 18    	movsd  0x18(%rsp),%xmm0
	f2 0f 10 4c 24 20    	movsd  0x20(%rsp),%xmm1
	48 83 c4 28          	add    $0x28,%rsp
	48 83 c4 20          	add    $0x20,%rsp
	e8 6e b4 04 00       	call   ADDR <_PopExcFrame>
	e9 e2 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x14cb>
	e8 9d cb 04 00       	call   ADDR <_CurrentException>
	50                   	push   %rax
	48 83 ec 08          	sub    $0x8,%rsp
	e8 5a b4 04 00       	call   ADDR <_PopExcFrame>
	48 83 c4 08          	add    $0x8,%rsp
	41 5f                	pop    %r15
	4c 89 ff             	mov    %r15,%rdi
	48 8d 35 93 b2 06 00 	lea    0x6b293(%rip),%rsi        # ADDR <typeinfo_SysUtils_Exception>
	e8 a1 cc 04 00       	call   ADDR <_IsInstance>
	85 c0                	test   %eax,%eax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x141a>
	e9 a4 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x14be>
	48 8b 7d 88          	mov    -0x78(%rbp),%rdi
	e8 78 39 03 00       	call   ADDR <_ClassRelease>
	4c 89 7d 88          	mov    %r15,-0x78(%rbp)
	48 8d bd 80 e3 ff ff 	lea    -0x1c80(%rbp),%rdi
	e8 84 b3 04 00       	call   ADDR <_PushExcFrame>
	48 8d bd 80 e3 ff ff 	lea    -0x1c80(%rbp),%rdi
	e8 e3 64 02 00       	call   ADDR <_blaise_setjmp>
	85 c0                	test   %eax,%eax
	0f 85 3b 00 00 00    	jne    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x1482>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x144c>
	48 8b 45 d0          	mov    -0x30(%rbp),%rax
	50                   	push   %rax
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	5e                   	pop    %rsi
	4c 89 d7             	mov    %r10,%rdi
	e8 38 ea ff ff       	call   ADDR <Sql_Pool_TSqlPool_Forget>
	c7 c0 00 00 00 00    	mov    $0x0,%eax
	88 45 90             	mov    %al,-0x70(%rbp)
	e8 e6 b3 04 00       	call   ADDR <_PopExcFrame>
	48 8b 7d 88          	mov    -0x78(%rbp),%rdi
	e8 26 39 03 00       	call   ADDR <_ClassRelease>
	48 c7 45 88 00 00 00 	movq   $0x0,-0x78(%rbp)
	00 
	e9 37 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x14b9>
	e8 04 cb 04 00       	call   ADDR <_CurrentException>
	50                   	push   %rax
	48 83 ec 08          	sub    $0x8,%rsp
	e8 c1 b3 04 00       	call   ADDR <_PopExcFrame>
	48 83 c4 08          	add    $0x8,%rsp
	48 8b 7d 88          	mov    -0x78(%rbp),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 f9 38 03 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	48 c7 45 88 00 00 00 	movq   $0x0,-0x78(%rbp)
	00 
	5f                   	pop    %rdi
	e8 9d ca 04 00       	call   ADDR <_Reraise>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x14b9>
	e9 0d 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x14cb>
	4c 89 ff             	mov    %r15,%rdi
	e8 8b ca 04 00       	call   ADDR <_Reraise>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x14cb>
	48 0f b6 45 90       	movzbq -0x70(%rbp),%rax
	83 f0 01             	xor    $0x1,%eax
	48 85 c0             	test   %rax,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x14e1>
	e9 0a 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x14eb>
	e9 66 01 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x164c>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x14eb>
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	49 83 c2 28          	add    $0x28,%r10
	4d 8b 12             	mov    (%r10),%r10
	41 52                	push   %r10
	4c 89 d7             	mov    %r10,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 d7 4f 03 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	41 5a                	pop    %r10
	4c 89 d0             	mov    %r10,%rax
	48 89 85 30 e3 ff ff 	mov    %rax,-0x1cd0(%rbp)
	4c 89 d7             	mov    %r10,%rdi
	e8 2e 8a fb ff       	call   ADDR <async_mutex_TMutex_Lock_D_>
	48 8b bd 30 e3 ff ff 	mov    -0x1cd0(%rbp),%rdi
	e8 73 38 03 00       	call   ADDR <_ClassRelease>
	48 c7 85 30 e3 ff ff 	movq   $0x0,-0x1cd0(%rbp)
	00 00 00 00 
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 58          	add    $0x58,%rcx
	48 0f b6 01          	movzbq (%rcx),%rax
	48 85 c0             	test   %rax,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x154d>
	e9 73 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x15c0>
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	49 83 c2 28          	add    $0x28,%r10
	4d 8b 12             	mov    (%r10),%r10
	41 52                	push   %r10
	4c 89 d7             	mov    %r10,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 75 4f 03 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	41 5a                	pop    %r10
	4c 89 d0             	mov    %r10,%rax
	48 89 85 30 e3 ff ff 	mov    %rax,-0x1cd0(%rbp)
	4c 89 d7             	mov    %r10,%rdi
	e8 c4 8a fb ff       	call   ADDR <async_mutex_TMutex_Unlock>
	48 8b bd 30 e3 ff ff 	mov    -0x1cd0(%rbp),%rdi
	e8 11 38 03 00       	call   ADDR <_ClassRelease>
	48 c7 85 30 e3 ff ff 	movq   $0x0,-0x1cd0(%rbp)
	00 00 00 00 
	48 8b 45 d0          	mov    -0x30(%rbp),%rax
	50                   	push   %rax
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	5e                   	pop    %rsi
	4c 89 d7             	mov    %r10,%rdi
	e8 ef e8 ff ff       	call   ADDR <Sql_Pool_TSqlPool_Forget>
	48 8d 05 45 5c 06 00 	lea    0x65c45(%rip),%rax        # ADDR <__s0+0x18>
	48 89 c7             	mov    %rax,%rdi
	e8 73 42 01 00       	call   ADDR <Sql_Pool_FailPoolClosed>
	e9 a5 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x1660>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x15c0>
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	49 83 c2 28          	add    $0x28,%r10
	4d 8b 12             	mov    (%r10),%r10
	41 52                	push   %r10
	4c 89 d7             	mov    %r10,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 02 4f 03 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	41 5a                	pop    %r10
	4c 89 d0             	mov    %r10,%rax
	48 89 85 30 e3 ff ff 	mov    %rax,-0x1cd0(%rbp)
	4c 89 d7             	mov    %r10,%rdi
	e8 51 8a fb ff       	call   ADDR <async_mutex_TMutex_Unlock>
	48 8b bd 30 e3 ff ff 	mov    -0x1cd0(%rbp),%rdi
	e8 9e 37 03 00       	call   ADDR <_ClassRelease>
	48 c7 85 30 e3 ff ff 	movq   $0x0,-0x1cd0(%rbp)
	00 00 00 00 
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	4c 89 d7             	mov    %r10,%rdi
	e8 d0 e0 ff ff       	call   ADDR <Sql_Pool_TSqlPool_NoteAcquired>
	48 8b 45 d0          	mov    -0x30(%rbp),%rax
	50                   	push   %rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 b6 4e 03 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	48 8b 45 d8          	mov    -0x28(%rbp),%rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 62 37 03 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	58                   	pop    %rax
	48 89 45 d8          	mov    %rax,-0x28(%rbp)
	e9 19 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x1660>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x164c>
	c7 c0 01 00 00 00    	mov    $0x1,%eax
	48 85 c0             	test   %rax,%rax
	0f 85 a1 ea ff ff    	jne    ADDR <Sql_Pool_TSqlPool_AcquireSession+0xfc>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_AcquireSession+0x1660>
	48 8b 7d d0          	mov    -0x30(%rbp),%rdi
	e8 32 37 03 00       	call   ADDR <_ClassRelease>
	48 8b 7d 88          	mov    -0x78(%rbp),%rdi
	e8 29 37 03 00       	call   ADDR <_ClassRelease>
	48 8b 45 d8          	mov    -0x28(%rbp),%rax
	4c 8b bd 78 e3 ff ff 	mov    -0x1c88(%rbp),%r15
	48 89 ec             	mov    %rbp,%rsp
	5d                   	pop    %rbp
	c3                   	ret
