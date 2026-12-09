
/home/lscoughlin/sql-jobs/POST-O0/blaise-sql/target/probe-work/out/plain-release.bin:     file format elf64-x86-64


Disassembly of section .text:

ADDR <Sql_Core_TSqlSessionPort_OpenCursor>:
	55                   	push   %rbp
	48 89 e5             	mov    %rsp,%rbp
	48 81 ec 00 01 00 00 	sub    $0x100,%rsp
	48 c7 85 40 ff ff ff 	movq   $0x0,-0xc0(%rbp)
	00 00 00 00 
	48 c7 85 38 ff ff ff 	movq   $0x0,-0xc8(%rbp)
	00 00 00 00 
	48 c7 85 30 ff ff ff 	movq   $0x0,-0xd0(%rbp)
	00 00 00 00 
	48 c7 85 28 ff ff ff 	movq   $0x0,-0xd8(%rbp)
	00 00 00 00 
	48 c7 85 20 ff ff ff 	movq   $0x0,-0xe0(%rbp)
	00 00 00 00 
	48 c7 85 18 ff ff ff 	movq   $0x0,-0xe8(%rbp)
	00 00 00 00 
	48 c7 85 10 ff ff ff 	movq   $0x0,-0xf0(%rbp)
	00 00 00 00 
	48 c7 85 08 ff ff ff 	movq   $0x0,-0xf8(%rbp)
	00 00 00 00 
	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
	48 89 75 f0          	mov    %rsi,-0x10(%rbp)
	48 89 55 e8          	mov    %rdx,-0x18(%rbp)
	48 89 4d e0          	mov    %rcx,-0x20(%rbp)
	4c 89 45 b8          	mov    %r8,-0x48(%rbp)
	48 8b 75 e0          	mov    -0x20(%rbp),%rsi
	48 8d 7d c0          	lea    -0x40(%rbp),%rdi
	48 c7 c2 20 00 00 00 	mov    $0x20,%rdx
	e8 75 14 0a 00       	call   ADDR <memcpy>
	48 8d 45 c0          	lea    -0x40(%rbp),%rax
	48 89 45 e0          	mov    %rax,-0x20(%rbp)
	48 8b 75 b8          	mov    -0x48(%rbp),%rsi
	48 8d 7d a8          	lea    -0x58(%rbp),%rdi
	48 c7 c2 10 00 00 00 	mov    $0x10,%rdx
	e8 59 14 0a 00       	call   ADDR <memcpy>
	48 8d 45 a8          	lea    -0x58(%rbp),%rax
	48 89 45 b8          	mov    %rax,-0x48(%rbp)
	31 c0                	xor    %eax,%eax
	48 89 45 a0          	mov    %rax,-0x60(%rbp)
	48 8d 7d 88          	lea    -0x78(%rbp),%rdi
	31 f6                	xor    %esi,%esi
	48 c7 c2 18 00 00 00 	mov    $0x18,%rdx
	e8 66 16 0a 00       	call   ADDR <memset>
	48 8b 7d f0          	mov    -0x10(%rbp),%rdi
	e8 06 91 07 00       	call   ADDR <_ClassAddRef>
	48 8b 7d e8          	mov    -0x18(%rbp),%rdi
	e8 fd 90 07 00       	call   ADDR <_ClassAddRef>
	48 8b 45 f0          	mov    -0x10(%rbp),%rax
	50                   	push   %rax
	48 8b 45 e8          	mov    -0x18(%rbp),%rax
	50                   	push   %rax
	48 8b 45 e0          	mov    -0x20(%rbp),%rax
	50                   	push   %rax
	48 8b 45 b8          	mov    -0x48(%rbp),%rax
	50                   	push   %rax
	48 8d 45 88          	lea    -0x78(%rbp),%rax
	50                   	push   %rax
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	41 59                	pop    %r9
	41 58                	pop    %r8
	59                   	pop    %rcx
	5a                   	pop    %rdx
	5e                   	pop    %rsi
	4c 89 d7             	mov    %r10,%rdi
	e8 4d f8 ff ff       	call   ADDR <Sql_Core_TSqlSessionPort_Preflight>
	48 8d 45 88          	lea    -0x78(%rbp),%rax
	50                   	push   %rax
	48 8b 45 b8          	mov    -0x48(%rbp),%rax
	50                   	push   %rax
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 08          	add    $0x8,%rcx
	48 8b 01             	mov    (%rcx),%rax
	49 89 c2             	mov    %rax,%r10
	41 52                	push   %r10
	4c 89 d7             	mov    %r10,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 ab 90 07 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	41 5a                	pop    %r10
	4c 89 d0             	mov    %r10,%rax
	48 89 85 40 ff ff ff 	mov    %rax,-0xc0(%rbp)
	5a                   	pop    %rdx
	5e                   	pop    %rsi
	4c 89 d7             	mov    %r10,%rdi
	48 8b 07             	mov    (%rdi),%rax
	48 8b 40 30          	mov    0x30(%rax),%rax
	ff d0                	call   *%rax
	50                   	push   %rax
	48 8b 45 a0          	mov    -0x60(%rbp),%rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 3c 79 07 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	58                   	pop    %rax
	48 89 45 a0          	mov    %rax,-0x60(%rbp)
	48 8b bd 40 ff ff ff 	mov    -0xc0(%rbp),%rdi
	e8 27 79 07 00       	call   ADDR <_ClassRelease>
	48 c7 85 40 ff ff ff 	movq   $0x0,-0xc0(%rbp)
	00 00 00 00 
	53                   	push   %rbx
	48 8d 5d 88          	lea    -0x78(%rbp),%rbx
	48 8b 3b             	mov    (%rbx),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 7b 7b 07 00       	call   ADDR <_StringRelease>
	48 83 c4 08          	add    $0x8,%rsp
	48 c7 03 00 00 00 00 	movq   $0x0,(%rbx)
	48 8b 7b 10          	mov    0x10(%rbx),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 ab 7e 07 00       	call   ADDR <_DynArrayRelease>
	48 83 c4 08          	add    $0x8,%rsp
	48 c7 43 10 00 00 00 	movq   $0x0,0x10(%rbx)
	00 
	5b                   	pop    %rbx
	48 8b 7d f0          	mov    -0x10(%rbp),%rdi
	e8 dd 78 07 00       	call   ADDR <_ClassRelease>
	48 8b 7d e8          	mov    -0x18(%rbp),%rdi
	e8 d4 78 07 00       	call   ADDR <_ClassRelease>
	48 8b 45 a0          	mov    -0x60(%rbp),%rax
	48 89 ec             	mov    %rbp,%rsp
	5d                   	pop    %rbp
	c3                   	ret
	55                   	push   %rbp
	48 89 e5             	mov    %rsp,%rbp
	48 81 ec b0 00 00 00 	sub    $0xb0,%rsp
	4c 89 b5 60 ff ff ff 	mov    %r14,-0xa0(%rbp)
	4c 89 bd 58 ff ff ff 	mov    %r15,-0xa8(%rbp)
	4c 89 ad 50 ff ff ff 	mov    %r13,-0xb0(%rbp)
	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
	49 c7 c6 00 00 00 00 	mov    $0x0,%r14
	49 c7 c7 00 00 00 00 	mov    $0x0,%r15
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 8b 41 18          	mov    0x18(%rcx),%rax
	49 89 c7             	mov    %rax,%r15
	4c 89 f8             	mov    %r15,%rax
	48 83 f8 00          	cmp    $0x0,%rax
	0f 84 05 00 00 00    	je     ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x21a>
	e9 0e 00 00 00       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x228>
	c7 c0 04 00 00 00    	mov    $0x4,%eax
	49 89 c6             	mov    %rax,%r14
	e9 0f 00 00 00       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x237>
	4c 89 f8             	mov    %r15,%rax
	48 6b c0 02          	imul   $0x2,%rax,%rax
	49 89 c6             	mov    %rax,%r14
	e9 00 00 00 00       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x237>
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 8b 41 08          	mov    0x8(%rcx),%rax
	50                   	push   %rax
	4c 89 f0             	mov    %r14,%rax
	49 89 c5             	mov    %rax,%r13
	48 c7 c0 10 00 00 00 	mov    $0x10,%rax
	48 89 c1             	mov    %rax,%rcx
	4c 89 e8             	mov    %r13,%rax
	48 0f af c1          	imul   %rcx,%rax
	48 89 c6             	mov    %rax,%rsi
	5f                   	pop    %rdi
	e8 62 da 06 00       	call   ADDR <_BlaiseReallocMem>
	50                   	push   %rax
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	58                   	pop    %rax
	48 89 41 08          	mov    %rax,0x8(%rcx)
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 8b 41 08          	mov    0x8(%rcx),%rax
	49 89 c5             	mov    %rax,%r13
	4c 89 f8             	mov    %r15,%rax
	50                   	push   %rax
	48 c7 c0 10 00 00 00 	mov    $0x10,%rax
	48 89 c1             	mov    %rax,%rcx
	58                   	pop    %rax
	48 0f af c1          	imul   %rcx,%rax
	48 89 c1             	mov    %rax,%rcx
	4c 89 e8             	mov    %r13,%rax
	48 01 c8             	add    %rcx,%rax
	50                   	push   %rax
	4c 89 f0             	mov    %r14,%rax
	4c 89 f9             	mov    %r15,%rcx
	48 29 c8             	sub    %rcx,%rax
	49 89 c5             	mov    %rax,%r13
	48 c7 c0 10 00 00 00 	mov    $0x10,%rax
	48 89 c1             	mov    %rax,%rcx
	4c 89 e8             	mov    %r13,%rax
	48 0f af c1          	imul   %rcx,%rax
	48 89 c2             	mov    %rax,%rdx
	5f                   	pop    %rdi
	31 f6                	xor    %esi,%esi
	e8 73 14 0a 00       	call   ADDR <memset>
	4c 89 f0             	mov    %r14,%rax
	50                   	push   %rax
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	58                   	pop    %rax
	48 89 41 18          	mov    %rax,0x18(%rcx)
	4c 8b b5 60 ff ff ff 	mov    -0xa0(%rbp),%r14
	4c 8b bd 58 ff ff ff 	mov    -0xa8(%rbp),%r15
	4c 8b ad 50 ff ff ff 	mov    -0xb0(%rbp),%r13
	48 89 ec             	mov    %rbp,%rsp
	5d                   	pop    %rbp
	c3                   	ret
	55                   	push   %rbp
	48 89 e5             	mov    %rsp,%rbp
	48 81 ec c0 00 00 00 	sub    $0xc0,%rsp
	4c 89 b5 50 ff ff ff 	mov    %r14,-0xb0(%rbp)
	4c 89 ad 48 ff ff ff 	mov    %r13,-0xb8(%rbp)
	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
	48 89 75 f0          	mov    %rsi,-0x10(%rbp)
	31 c0                	xor    %eax,%eax
	48 89 45 e8          	mov    %rax,-0x18(%rbp)
	49 c7 c6 00 00 00 00 	mov    $0x0,%r14
	48 c7 c7 20 00 00 00 	mov    $0x20,%rdi
	48 8d 35 09 83 00 00 	lea    0x8309(%rip),%rsi        # ADDR <_FieldCleanup_Sql_Core_TSqlSessionPort+0x27>
	e8 81 76 07 00       	call   ADDR <_ClassAlloc>
	48 8d 0d 2d ee 0a 00 	lea    0xaee2d(%rip),%rcx        # ADDR <vtable_TList_Sql.Types.TSqlCommandResult>
	48 89 08             	mov    %rcx,(%rax)
	50                   	push   %rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 9d 8e 07 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	58                   	pop    %rax
	50                   	push   %rax
	48 8b 45 e8          	mov    -0x18(%rbp),%rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 47 77 07 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	58                   	pop    %rax
	48 89 45 e8          	mov    %rax,-0x18(%rbp)
	48 c7 c0 00 00 00 00 	mov    $0x0,%rax
	49 89 c6             	mov    %rax,%r14
	48 8b 45 f0          	mov    -0x10(%rbp),%rax
	48 89 45 d8          	mov    %rax,-0x28(%rbp)
	4c 89 f0             	mov    %r14,%rax
	48 8b 4d d8          	mov    -0x28(%rbp),%rcx
	48 39 c8             	cmp    %rcx,%rax
	0f 8f 41 00 00 00    	jg     ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x3bb>
	48 8b 45 f8          	mov    -0x8(%rbp),%rax
	50                   	push   %rax
	4c 89 f0             	mov    %r14,%rax
	48 6b c0 10          	imul   $0x10,%rax,%rax
	59                   	pop    %rcx
	48 01 c8             	add    %rcx,%rax
	50                   	push   %rax
	4c 8b 55 e8          	mov    -0x18(%rbp),%r10
	5e                   	pop    %rsi
	4c 89 d7             	mov    %r10,%rdi
	e8 3a 00 00 00       	call   ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x3d2>
	4c 89 f0             	mov    %r14,%rax
	48 8b 4d d8          	mov    -0x28(%rbp),%rcx
	48 39 c8             	cmp    %rcx,%rax
	0f 84 0c 00 00 00    	je     ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x3b4>
	48 83 c0 01          	add    $0x1,%rax
	49 89 c6             	mov    %rax,%r14
	e9 c6 ff ff ff       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x37a>
	48 83 c0 01          	add    $0x1,%rax
	49 89 c6             	mov    %rax,%r14
	48 8b 45 e8          	mov    -0x18(%rbp),%rax
	4c 8b b5 50 ff ff ff 	mov    -0xb0(%rbp),%r14
	4c 8b ad 48 ff ff ff 	mov    -0xb8(%rbp),%r13
	48 89 ec             	mov    %rbp,%rsp
	5d                   	pop    %rbp
	c3                   	ret
	55                   	push   %rbp
	48 89 e5             	mov    %rsp,%rbp
	48 81 ec c0 00 00 00 	sub    $0xc0,%rsp
	4c 89 b5 50 ff ff ff 	mov    %r14,-0xb0(%rbp)
	4c 89 ad 48 ff ff ff 	mov    %r13,-0xb8(%rbp)
	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
	48 89 75 f0          	mov    %rsi,-0x10(%rbp)
	48 8b 75 f0          	mov    -0x10(%rbp),%rsi
	48 8d 7d e0          	lea    -0x20(%rbp),%rdi
	48 c7 c2 10 00 00 00 	mov    $0x10,%rdx
	e8 f9 10 0a 00       	call   ADDR <memcpy>
	48 8d 45 e0          	lea    -0x20(%rbp),%rax
	48 89 45 f0          	mov    %rax,-0x10(%rbp)
	49 c7 c6 00 00 00 00 	mov    $0x0,%r14
	53                   	push   %rbx
	48 8b 5d f0          	mov    -0x10(%rbp),%rbx
	5b                   	pop    %rbx
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 8b 41 10          	mov    0x10(%rcx),%rax
	49 89 c5             	mov    %rax,%r13
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 8b 41 18          	mov    0x18(%rcx),%rax
	48 89 c1             	mov    %rax,%rcx
	4c 89 e8             	mov    %r13,%rax
	48 39 c8             	cmp    %rcx,%rax
	0f 84 05 00 00 00    	je     ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x443>
	e9 11 00 00 00       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x454>
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	4c 89 d7             	mov    %r10,%rdi
	e8 7c fd ff ff       	call   ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x1cb>
	e9 00 00 00 00       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x454>
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 8b 41 08          	mov    0x8(%rcx),%rax
	49 89 c5             	mov    %rax,%r13
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 8b 41 10          	mov    0x10(%rcx),%rax
	50                   	push   %rax
	48 c7 c0 10 00 00 00 	mov    $0x10,%rax
	48 89 c1             	mov    %rax,%rcx
	58                   	pop    %rax
	48 0f af c1          	imul   %rcx,%rax
	48 89 c1             	mov    %rax,%rcx
	4c 89 e8             	mov    %r13,%rax
	48 01 c8             	add    %rcx,%rax
	49 89 c6             	mov    %rax,%r14
	48 8b 45 f0          	mov    -0x10(%rbp),%rax
	50                   	push   %rax
	4c 89 f0             	mov    %r14,%rax
	53                   	push   %rbx
	41 57                	push   %r15
	48 83 ec 08          	sub    $0x8,%rsp
	49 89 c7             	mov    %rax,%r15
	48 8b 5c 24 18       	mov    0x18(%rsp),%rbx
	4c 89 ff             	mov    %r15,%rdi
	48 89 de             	mov    %rbx,%rsi
	48 c7 c2 10 00 00 00 	mov    $0x10,%rdx
	e8 54 10 0a 00       	call   ADDR <memcpy>
	48 83 c4 08          	add    $0x8,%rsp
	41 5f                	pop    %r15
	5b                   	pop    %rbx
	48 83 c4 08          	add    $0x8,%rsp
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 8b 41 10          	mov    0x10(%rcx),%rax
	48 83 c0 01          	add    $0x1,%rax
	50                   	push   %rax
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	58                   	pop    %rax
	48 89 41 10          	mov    %rax,0x10(%rcx)
	53                   	push   %rbx
	48 8b 5d f0          	mov    -0x10(%rbp),%rbx
	5b                   	pop    %rbx
	4c 8b b5 50 ff ff ff 	mov    -0xb0(%rbp),%r14
	4c 8b ad 48 ff ff ff 	mov    -0xb8(%rbp),%r13
	48 89 ec             	mov    %rbp,%rsp
	5d                   	pop    %rbp
	c3                   	ret
	55                   	push   %rbp
	48 89 e5             	mov    %rsp,%rbp
	48 81 ec c0 00 00 00 	sub    $0xc0,%rsp
	4c 89 b5 50 ff ff ff 	mov    %r14,-0xb0(%rbp)
	4c 89 bd 48 ff ff ff 	mov    %r15,-0xb8(%rbp)
	4c 89 ad 40 ff ff ff 	mov    %r13,-0xc0(%rbp)
	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
	49 89 f6             	mov    %rsi,%r14
	31 c0                	xor    %eax,%eax
	48 89 45 e0          	mov    %rax,-0x20(%rbp)
	49 c7 c7 00 00 00 00 	mov    $0x0,%r15
	4c 89 f0             	mov    %r14,%rax
	48 83 f8 00          	cmp    $0x0,%rax
	0f 9c c0             	setl   %al
	0f b6 c0             	movzbl %al,%eax
	85 c0                	test   %eax,%eax
	0f 85 1d 00 00 00    	jne    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x54c>
	4c 89 f0             	mov    %r14,%rax
	49 89 c5             	mov    %rax,%r13
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 8b 41 10          	mov    0x10(%rcx),%rax
	48 89 c1             	mov    %rax,%rcx
	4c 89 e8             	mov    %r13,%rax
	48 39 c8             	cmp    %rcx,%rax
	0f 9d c0             	setge  %al
	0f b6 c0             	movzbl %al,%eax
	48 85 c0             	test   %rax,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x55a>
	e9 29 01 00 00       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x683>
	48 c7 c7 10 00 00 00 	mov    $0x10,%rdi
	48 8d 35 ff 49 fa ff 	lea    -0x5b601(%rip),%rsi        # ADDR <_FieldCleanup_SysUtils_EListError>
	e8 36 74 07 00       	call   ADDR <_ClassAlloc>
	48 8d 0d e2 f0 0a 00 	lea    0xaf0e2(%rip),%rcx        # ADDR <vtable_SysUtils_EListError>
	48 89 08             	mov    %rcx,(%rax)
	50                   	push   %rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 52 8c 07 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	58                   	pop    %rax
	53                   	push   %rbx
	48 89 c3             	mov    %rax,%rbx
	48 83 ec 10          	sub    $0x10,%rsp
	48 89 04 24          	mov    %rax,(%rsp)
	48 83 ec 20          	sub    $0x20,%rsp
	48 8d 05 be 80 0a 00 	lea    0xa80be(%rip),%rax        # ADDR <__s9+0x18>
	48 89 04 24          	mov    %rax,(%rsp)
	4c 89 f0             	mov    %r14,%rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 96 fe 06 00       	call   ADDR <_Int64ToStr>
	48 83 c4 08          	add    $0x8,%rsp
	48 89 44 24 08       	mov    %rax,0x8(%rsp)
	48 8b 3c 24          	mov    (%rsp),%rdi
	48 8b 74 24 08       	mov    0x8(%rsp),%rsi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 77 83 07 00       	call   ADDR <_StringConcat>
	48 83 c4 08          	add    $0x8,%rsp
	48 89 44 24 10       	mov    %rax,0x10(%rsp)
	48 8b 7c 24 08       	mov    0x8(%rsp),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 17 76 07 00       	call   ADDR <_StringAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	48 8b 7c 24 08       	mov    0x8(%rsp),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 0f 77 07 00       	call   ADDR <_StringRelease>
	48 83 c4 08          	add    $0x8,%rsp
	48 8b 44 24 10       	mov    0x10(%rsp),%rax
	48 83 c4 20          	add    $0x20,%rsp
	50                   	push   %rax
	48 89 c7             	mov    %rax,%rdi
	e8 ef 75 07 00       	call   ADDR <_StringAddRef>
	48 8b 04 24          	mov    (%rsp),%rax
	48 89 c6             	mov    %rax,%rsi
	48 89 df             	mov    %rbx,%rdi
	e8 39 eb f9 ff       	call   ADDR <SysUtils_Exception_Create>
	48 83 ec 28          	sub    $0x28,%rsp
	48 89 04 24          	mov    %rax,(%rsp)
	48 89 54 24 08       	mov    %rdx,0x8(%rsp)
	48 89 5c 24 10       	mov    %rbx,0x10(%rsp)
	f2 0f 11 44 24 18    	movsd  %xmm0,0x18(%rsp)
	f2 0f 11 4c 24 20    	movsd  %xmm1,0x20(%rsp)
	48 8b 7c 24 28       	mov    0x28(%rsp),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 be 76 07 00       	call   ADDR <_StringRelease>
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
	48 89 c7             	mov    %rax,%rdi
	e8 31 04 09 00       	call   ADDR <_Raise>
	e9 00 00 00 00       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x683>
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 8b 41 08          	mov    0x8(%rcx),%rax
	49 89 c5             	mov    %rax,%r13
	4c 89 f0             	mov    %r14,%rax
	50                   	push   %rax
	48 c7 c0 10 00 00 00 	mov    $0x10,%rax
	48 89 c1             	mov    %rax,%rcx
	58                   	pop    %rax
	48 0f af c1          	imul   %rcx,%rax
	48 89 c1             	mov    %rax,%rcx
	4c 89 e8             	mov    %r13,%rax
	48 01 c8             	add    %rcx,%rax
	49 89 c7             	mov    %rax,%r15
	4c 89 f8             	mov    %r15,%rax
	48 89 c6             	mov    %rax,%rsi
	48 8d 7d e0          	lea    -0x20(%rbp),%rdi
	48 c7 c2 10 00 00 00 	mov    $0x10,%rdx
	e8 3d 0e 0a 00       	call   ADDR <memcpy>
	48 8d 4d e0          	lea    -0x20(%rbp),%rcx
	48 8b 01             	mov    (%rcx),%rax
	48 8b 51 08          	mov    0x8(%rcx),%rdx
	4c 8b b5 50 ff ff ff 	mov    -0xb0(%rbp),%r14
	4c 8b bd 48 ff ff ff 	mov    -0xb8(%rbp),%r15
	4c 8b ad 40 ff ff ff 	mov    -0xc0(%rbp),%r13
	48 89 ec             	mov    %rbp,%rsp
	5d                   	pop    %rbp
	c3                   	ret
	55                   	push   %rbp
	48 89 e5             	mov    %rsp,%rbp
	48 81 ec d0 00 00 00 	sub    $0xd0,%rsp
	4c 89 b5 48 ff ff ff 	mov    %r14,-0xb8(%rbp)
	4c 89 a5 40 ff ff ff 	mov    %r12,-0xc0(%rbp)
	4c 89 ad 38 ff ff ff 	mov    %r13,-0xc8(%rbp)
	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
	49 89 f6             	mov    %rsi,%r14
	48 89 55 e8          	mov    %rdx,-0x18(%rbp)
	48 8b 75 e8          	mov    -0x18(%rbp),%rsi
	48 8d 7d d8          	lea    -0x28(%rbp),%rdi
	48 c7 c2 10 00 00 00 	mov    $0x10,%rdx
	e8 d9 0d 0a 00       	call   ADDR <memcpy>
	48 8d 45 d8          	lea    -0x28(%rbp),%rax
	48 89 45 e8          	mov    %rax,-0x18(%rbp)
	49 c7 c4 00 00 00 00 	mov    $0x0,%r12
	53                   	push   %rbx
	48 8b 5d e8          	mov    -0x18(%rbp),%rbx
	5b                   	pop    %rbx
	4c 89 f0             	mov    %r14,%rax
	48 83 f8 00          	cmp    $0x0,%rax
	0f 9c c0             	setl   %al
	0f b6 c0             	movzbl %al,%eax
	85 c0                	test   %eax,%eax
	0f 85 1d 00 00 00    	jne    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x76e>
	4c 89 f0             	mov    %r14,%rax
	49 89 c5             	mov    %rax,%r13
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 8b 41 10          	mov    0x10(%rcx),%rax
	48 89 c1             	mov    %rax,%rcx
	4c 89 e8             	mov    %r13,%rax
	48 39 c8             	cmp    %rcx,%rax
	0f 9d c0             	setge  %al
	0f b6 c0             	movzbl %al,%eax
	48 85 c0             	test   %rax,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x77c>
	e9 29 01 00 00       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x8a5>
	48 c7 c7 10 00 00 00 	mov    $0x10,%rdi
	48 8d 35 dd 47 fa ff 	lea    -0x5b823(%rip),%rsi        # ADDR <_FieldCleanup_SysUtils_EListError>
	e8 14 72 07 00       	call   ADDR <_ClassAlloc>
	48 8d 0d c0 ee 0a 00 	lea    0xaeec0(%rip),%rcx        # ADDR <vtable_SysUtils_EListError>
	48 89 08             	mov    %rcx,(%rax)
	50                   	push   %rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 30 8a 07 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	58                   	pop    %rax
	53                   	push   %rbx
	48 89 c3             	mov    %rax,%rbx
	48 83 ec 10          	sub    $0x10,%rsp
	48 89 04 24          	mov    %rax,(%rsp)
	48 83 ec 20          	sub    $0x20,%rsp
	48 8d 05 9c 7e 0a 00 	lea    0xa7e9c(%rip),%rax        # ADDR <__s9+0x18>
	48 89 04 24          	mov    %rax,(%rsp)
	4c 89 f0             	mov    %r14,%rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 74 fc 06 00       	call   ADDR <_Int64ToStr>
	48 83 c4 08          	add    $0x8,%rsp
	48 89 44 24 08       	mov    %rax,0x8(%rsp)
	48 8b 3c 24          	mov    (%rsp),%rdi
	48 8b 74 24 08       	mov    0x8(%rsp),%rsi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 55 81 07 00       	call   ADDR <_StringConcat>
	48 83 c4 08          	add    $0x8,%rsp
	48 89 44 24 10       	mov    %rax,0x10(%rsp)
	48 8b 7c 24 08       	mov    0x8(%rsp),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 f5 73 07 00       	call   ADDR <_StringAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	48 8b 7c 24 08       	mov    0x8(%rsp),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 ed 74 07 00       	call   ADDR <_StringRelease>
	48 83 c4 08          	add    $0x8,%rsp
	48 8b 44 24 10       	mov    0x10(%rsp),%rax
	48 83 c4 20          	add    $0x20,%rsp
	50                   	push   %rax
	48 89 c7             	mov    %rax,%rdi
	e8 cd 73 07 00       	call   ADDR <_StringAddRef>
	48 8b 04 24          	mov    (%rsp),%rax
	48 89 c6             	mov    %rax,%rsi
	48 89 df             	mov    %rbx,%rdi
	e8 17 e9 f9 ff       	call   ADDR <SysUtils_Exception_Create>
	48 83 ec 28          	sub    $0x28,%rsp
	48 89 04 24          	mov    %rax,(%rsp)
	48 89 54 24 08       	mov    %rdx,0x8(%rsp)
	48 89 5c 24 10       	mov    %rbx,0x10(%rsp)
	f2 0f 11 44 24 18    	movsd  %xmm0,0x18(%rsp)
	f2 0f 11 4c 24 20    	movsd  %xmm1,0x20(%rsp)
	48 8b 7c 24 28       	mov    0x28(%rsp),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 9c 74 07 00       	call   ADDR <_StringRelease>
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
	48 89 c7             	mov    %rax,%rdi
	e8 0f 02 09 00       	call   ADDR <_Raise>
	e9 00 00 00 00       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x8a5>
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 8b 41 08          	mov    0x8(%rcx),%rax
	49 89 c5             	mov    %rax,%r13
	4c 89 f0             	mov    %r14,%rax
	50                   	push   %rax
	48 c7 c0 10 00 00 00 	mov    $0x10,%rax
	48 89 c1             	mov    %rax,%rcx
	58                   	pop    %rax
	48 0f af c1          	imul   %rcx,%rax
	48 89 c1             	mov    %rax,%rcx
	4c 89 e8             	mov    %r13,%rax
	48 01 c8             	add    %rcx,%rax
	49 89 c4             	mov    %rax,%r12
	48 8b 45 e8          	mov    -0x18(%rbp),%rax
	50                   	push   %rax
	4c 89 e0             	mov    %r12,%rax
	53                   	push   %rbx
	41 57                	push   %r15
	48 83 ec 08          	sub    $0x8,%rsp
	49 89 c7             	mov    %rax,%r15
	48 8b 5c 24 18       	mov    0x18(%rsp),%rbx
	4c 89 ff             	mov    %r15,%rdi
	48 89 de             	mov    %rbx,%rsi
	48 c7 c2 10 00 00 00 	mov    $0x10,%rdx
	e8 08 0c 0a 00       	call   ADDR <memcpy>
	48 83 c4 08          	add    $0x8,%rsp
	41 5f                	pop    %r15
	5b                   	pop    %rbx
	48 83 c4 08          	add    $0x8,%rsp
	53                   	push   %rbx
	48 8b 5d e8          	mov    -0x18(%rbp),%rbx
	5b                   	pop    %rbx
	4c 8b b5 48 ff ff ff 	mov    -0xb8(%rbp),%r14
	4c 8b a5 40 ff ff ff 	mov    -0xc0(%rbp),%r12
	4c 8b ad 38 ff ff ff 	mov    -0xc8(%rbp),%r13
	48 89 ec             	mov    %rbp,%rsp
	5d                   	pop    %rbp
	c3                   	ret
	55                   	push   %rbp
	48 89 e5             	mov    %rsp,%rbp
	48 81 ec e0 00 00 00 	sub    $0xe0,%rsp
	4c 89 b5 40 ff ff ff 	mov    %r14,-0xc0(%rbp)
	4c 89 bd 38 ff ff ff 	mov    %r15,-0xc8(%rbp)
	48 89 9d 30 ff ff ff 	mov    %rbx,-0xd0(%rbp)
	4c 89 ad 28 ff ff ff 	mov    %r13,-0xd8(%rbp)
	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
	48 89 75 f0          	mov    %rsi,-0x10(%rbp)
	48 8b 75 f0          	mov    -0x10(%rbp),%rsi
	48 8d 7d e0          	lea    -0x20(%rbp),%rdi
	48 c7 c2 10 00 00 00 	mov    $0x10,%rdx
	e8 9a 0b 0a 00       	call   ADDR <memcpy>
	48 8d 45 e0          	lea    -0x20(%rbp),%rax
	48 89 45 f0          	mov    %rax,-0x10(%rbp)
	31 c0                	xor    %eax,%eax
	49 89 c7             	mov    %rax,%r15
	49 c7 c6 00 00 00 00 	mov    $0x0,%r14
	48 c7 c3 00 00 00 00 	mov    $0x0,%rbx
	c7 c0 01 00 00 00    	mov    $0x1,%eax
	48 f7 d8             	neg    %rax
	49 89 c7             	mov    %rax,%r15
	c7 c0 00 00 00 00    	mov    $0x0,%eax
	49 89 c6             	mov    %rax,%r14
	e9 59 00 00 00       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x9f4>
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 8b 41 08          	mov    0x8(%rcx),%rax
	49 89 c5             	mov    %rax,%r13
	4c 89 f0             	mov    %r14,%rax
	50                   	push   %rax
	48 c7 c0 10 00 00 00 	mov    $0x10,%rax
	48 89 c1             	mov    %rax,%rcx
	58                   	pop    %rax
	48 0f af c1          	imul   %rcx,%rax
	48 89 c1             	mov    %rax,%rcx
	4c 89 e8             	mov    %r13,%rax
	48 01 c8             	add    %rcx,%rax
	48 89 c3             	mov    %rax,%rbx
	c7 c0 00 00 00 00    	mov    $0x0,%eax
	48 83 f8 01          	cmp    $0x1,%rax
	0f 84 05 00 00 00    	je     ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x9da>
	e9 10 00 00 00       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x9ea>
	4c 89 f0             	mov    %r14,%rax
	49 89 c7             	mov    %rax,%r15
	e9 31 00 00 00       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0xa16>
	e9 00 00 00 00       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x9ea>
	4c 89 f0             	mov    %r14,%rax
	48 83 c0 01          	add    $0x1,%rax
	49 89 c6             	mov    %rax,%r14
	4c 89 f0             	mov    %r14,%rax
	49 89 c5             	mov    %rax,%r13
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 8b 41 10          	mov    0x10(%rcx),%rax
	48 89 c1             	mov    %rax,%rcx
	4c 89 e8             	mov    %r13,%rax
	48 39 c8             	cmp    %rcx,%rax
	0f 8c 8a ff ff ff    	jl     ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x99b>
	e9 00 00 00 00       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0xa16>
	4c 89 f8             	mov    %r15,%rax
	4c 8b b5 40 ff ff ff 	mov    -0xc0(%rbp),%r14
	4c 8b bd 38 ff ff ff 	mov    -0xc8(%rbp),%r15
	48 8b 9d 30 ff ff ff 	mov    -0xd0(%rbp),%rbx
	4c 8b ad 28 ff ff ff 	mov    -0xd8(%rbp),%r13
	48 89 ec             	mov    %rbp,%rsp
	5d                   	pop    %rbp
	c3                   	ret
	55                   	push   %rbp
	48 89 e5             	mov    %rsp,%rbp
	48 81 ec e0 00 00 00 	sub    $0xe0,%rsp
	4c 89 b5 38 ff ff ff 	mov    %r14,-0xc8(%rbp)
	4c 89 a5 30 ff ff ff 	mov    %r12,-0xd0(%rbp)
	4c 89 ad 28 ff ff ff 	mov    %r13,-0xd8(%rbp)
	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
	49 89 f4             	mov    %rsi,%r12
	48 89 55 e8          	mov    %rdx,-0x18(%rbp)
	48 8b 75 e8          	mov    -0x18(%rbp),%rsi
	48 8d 7d d8          	lea    -0x28(%rbp),%rdi
	48 c7 c2 10 00 00 00 	mov    $0x10,%rdx
	e8 87 0a 0a 00       	call   ADDR <memcpy>
	48 8d 45 d8          	lea    -0x28(%rbp),%rax
	48 89 45 e8          	mov    %rax,-0x18(%rbp)
	48 c7 45 d0 00 00 00 	movq   $0x0,-0x30(%rbp)
	00 
	48 c7 45 c8 00 00 00 	movq   $0x0,-0x38(%rbp)
	00 
	49 c7 c6 00 00 00 00 	mov    $0x0,%r14
	53                   	push   %rbx
	48 8b 5d e8          	mov    -0x18(%rbp),%rbx
	5b                   	pop    %rbx
	4c 89 e0             	mov    %r12,%rax
	48 83 f8 00          	cmp    $0x0,%rax
	0f 9c c0             	setl   %al
	0f b6 c0             	movzbl %al,%eax
	85 c0                	test   %eax,%eax
	0f 85 1d 00 00 00    	jne    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0xad0>
	4c 89 e0             	mov    %r12,%rax
	49 89 c5             	mov    %rax,%r13
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 8b 41 10          	mov    0x10(%rcx),%rax
	48 89 c1             	mov    %rax,%rcx
	4c 89 e8             	mov    %r13,%rax
	48 39 c8             	cmp    %rcx,%rax
	0f 9f c0             	setg   %al
	0f b6 c0             	movzbl %al,%eax
	48 85 c0             	test   %rax,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0xade>
	e9 29 01 00 00       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0xc07>
	48 c7 c7 10 00 00 00 	mov    $0x10,%rdi
	48 8d 35 7b 44 fa ff 	lea    -0x5bb85(%rip),%rsi        # ADDR <_FieldCleanup_SysUtils_EListError>
	e8 b2 6e 07 00       	call   ADDR <_ClassAlloc>
	48 8d 0d 5e eb 0a 00 	lea    0xaeb5e(%rip),%rcx        # ADDR <vtable_SysUtils_EListError>
	48 89 08             	mov    %rcx,(%rax)
	50                   	push   %rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 ce 86 07 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	58                   	pop    %rax
	53                   	push   %rbx
	48 89 c3             	mov    %rax,%rbx
	48 83 ec 10          	sub    $0x10,%rsp
	48 89 04 24          	mov    %rax,(%rsp)
	48 83 ec 20          	sub    $0x20,%rsp
	48 8d 05 3a 7b 0a 00 	lea    0xa7b3a(%rip),%rax        # ADDR <__s9+0x18>
	48 89 04 24          	mov    %rax,(%rsp)
	4c 89 e0             	mov    %r12,%rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 12 f9 06 00       	call   ADDR <_Int64ToStr>
	48 83 c4 08          	add    $0x8,%rsp
	48 89 44 24 08       	mov    %rax,0x8(%rsp)
	48 8b 3c 24          	mov    (%rsp),%rdi
	48 8b 74 24 08       	mov    0x8(%rsp),%rsi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 f3 7d 07 00       	call   ADDR <_StringConcat>
	48 83 c4 08          	add    $0x8,%rsp
	48 89 44 24 10       	mov    %rax,0x10(%rsp)
	48 8b 7c 24 08       	mov    0x8(%rsp),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 93 70 07 00       	call   ADDR <_StringAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	48 8b 7c 24 08       	mov    0x8(%rsp),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 8b 71 07 00       	call   ADDR <_StringRelease>
	48 83 c4 08          	add    $0x8,%rsp
	48 8b 44 24 10       	mov    0x10(%rsp),%rax
	48 83 c4 20          	add    $0x20,%rsp
	50                   	push   %rax
	48 89 c7             	mov    %rax,%rdi
	e8 6b 70 07 00       	call   ADDR <_StringAddRef>
	48 8b 04 24          	mov    (%rsp),%rax
	48 89 c6             	mov    %rax,%rsi
	48 89 df             	mov    %rbx,%rdi
	e8 b5 e5 f9 ff       	call   ADDR <SysUtils_Exception_Create>
	48 83 ec 28          	sub    $0x28,%rsp
	48 89 04 24          	mov    %rax,(%rsp)
	48 89 54 24 08       	mov    %rdx,0x8(%rsp)
	48 89 5c 24 10       	mov    %rbx,0x10(%rsp)
	f2 0f 11 44 24 18    	movsd  %xmm0,0x18(%rsp)
	f2 0f 11 4c 24 20    	movsd  %xmm1,0x20(%rsp)
	48 8b 7c 24 28       	mov    0x28(%rsp),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 3a 71 07 00       	call   ADDR <_StringRelease>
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
	48 89 c7             	mov    %rax,%rdi
	e8 ad fe 08 00       	call   ADDR <_Raise>
	e9 00 00 00 00       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0xc07>
	48 8b 45 e8          	mov    -0x18(%rbp),%rax
	50                   	push   %rax
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	5e                   	pop    %rsi
	4c 89 d7             	mov    %r10,%rdi
	e8 b9 f7 ff ff       	call   ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x3d2>
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 8b 41 10          	mov    0x10(%rcx),%rax
	48 83 e8 01          	sub    $0x1,%rax
	49 89 c6             	mov    %rax,%r14
	e9 99 00 00 00       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0xcc6>
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 8b 41 08          	mov    0x8(%rcx),%rax
	49 89 c5             	mov    %rax,%r13
	4c 89 f0             	mov    %r14,%rax
	50                   	push   %rax
	48 c7 c0 10 00 00 00 	mov    $0x10,%rax
	48 89 c1             	mov    %rax,%rcx
	58                   	pop    %rax
	48 0f af c1          	imul   %rcx,%rax
	48 89 c1             	mov    %rax,%rcx
	4c 89 e8             	mov    %r13,%rax
	48 01 c8             	add    %rcx,%rax
	48 89 45 c8          	mov    %rax,-0x38(%rbp)
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 8b 41 08          	mov    0x8(%rcx),%rax
	49 89 c5             	mov    %rax,%r13
	4c 89 f0             	mov    %r14,%rax
	48 83 e8 01          	sub    $0x1,%rax
	50                   	push   %rax
	48 c7 c0 10 00 00 00 	mov    $0x10,%rax
	48 89 c1             	mov    %rax,%rcx
	58                   	pop    %rax
	48 0f af c1          	imul   %rcx,%rax
	48 89 c1             	mov    %rax,%rcx
	4c 89 e8             	mov    %r13,%rax
	48 01 c8             	add    %rcx,%rax
	48 89 45 d0          	mov    %rax,-0x30(%rbp)
	48 8b 45 d0          	mov    -0x30(%rbp),%rax
	50                   	push   %rax
	48 8b 45 c8          	mov    -0x38(%rbp),%rax
	53                   	push   %rbx
	41 57                	push   %r15
	48 83 ec 08          	sub    $0x8,%rsp
	49 89 c7             	mov    %rax,%r15
	48 8b 5c 24 18       	mov    0x18(%rsp),%rbx
	4c 89 ff             	mov    %r15,%rdi
	48 89 de             	mov    %rbx,%rsi
	48 c7 c2 10 00 00 00 	mov    $0x10,%rdx
	e8 4f 08 0a 00       	call   ADDR <memcpy>
	48 83 c4 08          	add    $0x8,%rsp
	41 5f                	pop    %r15
	5b                   	pop    %rbx
	48 83 c4 08          	add    $0x8,%rsp
	4c 89 f0             	mov    %r14,%rax
	48 83 e8 01          	sub    $0x1,%rax
	49 89 c6             	mov    %rax,%r14
	4c 89 f0             	mov    %r14,%rax
	4c 89 e1             	mov    %r12,%rcx
	48 39 c8             	cmp    %rcx,%rax
	0f 8f 58 ff ff ff    	jg     ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0xc2d>
	e9 00 00 00 00       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0xcda>
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 8b 41 08          	mov    0x8(%rcx),%rax
	49 89 c5             	mov    %rax,%r13
	4c 89 e0             	mov    %r12,%rax
	50                   	push   %rax
	48 c7 c0 10 00 00 00 	mov    $0x10,%rax
	48 89 c1             	mov    %rax,%rcx
	58                   	pop    %rax
	48 0f af c1          	imul   %rcx,%rax
	48 89 c1             	mov    %rax,%rcx
	4c 89 e8             	mov    %r13,%rax
	48 01 c8             	add    %rcx,%rax
	48 89 45 c8          	mov    %rax,-0x38(%rbp)
	48 8b 45 e8          	mov    -0x18(%rbp),%rax
	50                   	push   %rax
	48 8b 45 c8          	mov    -0x38(%rbp),%rax
	53                   	push   %rbx
	41 57                	push   %r15
	48 83 ec 08          	sub    $0x8,%rsp
	49 89 c7             	mov    %rax,%r15
	48 8b 5c 24 18       	mov    0x18(%rsp),%rbx
	4c 89 ff             	mov    %r15,%rdi
	48 89 de             	mov    %rbx,%rsi
	48 c7 c2 10 00 00 00 	mov    $0x10,%rdx
	e8 d1 07 0a 00       	call   ADDR <memcpy>
	48 83 c4 08          	add    $0x8,%rsp
	41 5f                	pop    %r15
	5b                   	pop    %rbx
	48 83 c4 08          	add    $0x8,%rsp
	53                   	push   %rbx
	48 8b 5d e8          	mov    -0x18(%rbp),%rbx
	5b                   	pop    %rbx
	4c 8b b5 38 ff ff ff 	mov    -0xc8(%rbp),%r14
	4c 8b a5 30 ff ff ff 	mov    -0xd0(%rbp),%r12
	4c 8b ad 28 ff ff ff 	mov    -0xd8(%rbp),%r13
	48 89 ec             	mov    %rbp,%rsp
	5d                   	pop    %rbp
	c3                   	ret
	55                   	push   %rbp
	48 89 e5             	mov    %rsp,%rbp
	48 81 ec c0 00 00 00 	sub    $0xc0,%rsp
	4c 89 b5 50 ff ff ff 	mov    %r14,-0xb0(%rbp)
	4c 89 bd 48 ff ff ff 	mov    %r15,-0xb8(%rbp)
	4c 89 ad 40 ff ff ff 	mov    %r13,-0xc0(%rbp)
	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
	48 89 75 f0          	mov    %rsi,-0x10(%rbp)
	49 c7 c6 00 00 00 00 	mov    $0x0,%r14
	49 c7 c7 00 00 00 00 	mov    $0x0,%r15
	48 8b 7d f0          	mov    -0x10(%rbp),%rdi
	e8 3d 84 07 00       	call   ADDR <_ClassAddRef>
	48 8b 45 f0          	mov    -0x10(%rbp),%rax
	48 83 f8 00          	cmp    $0x0,%rax
	0f 84 05 00 00 00    	je     ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0xdac>
	e9 0a 00 00 00       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0xdb6>
	e9 d7 00 00 00       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0xe88>
	e9 00 00 00 00       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0xdb6>
	48 8b 4d f0          	mov    -0x10(%rbp),%rcx
	48 8b 41 10          	mov    0x10(%rcx),%rax
	49 89 c7             	mov    %rax,%r15
	c7 c0 00 00 00 00    	mov    $0x0,%eax
	49 89 c6             	mov    %rax,%r14
	4c 89 f8             	mov    %r15,%rax
	48 83 e8 01          	sub    $0x1,%rax
	48 89 45 d8          	mov    %rax,-0x28(%rbp)
	4c 89 f0             	mov    %r14,%rax
	48 8b 4d d8          	mov    -0x28(%rbp),%rcx
	48 39 c8             	cmp    %rcx,%rax
	0f 8f a3 00 00 00    	jg     ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0xe88>
	48 83 ec 10          	sub    $0x10,%rsp
	4c 89 f0             	mov    %r14,%rax
	50                   	push   %rax
	48 8b 45 f0          	mov    -0x10(%rbp),%rax
	48 89 c7             	mov    %rax,%rdi
	5e                   	pop    %rsi
	e8 ec f6 ff ff       	call   ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x4e6>
	48 8d 0c 24          	lea    (%rsp),%rcx
	48 89 01             	mov    %rax,(%rcx)
	48 89 51 08          	mov    %rdx,0x8(%rcx)
	48 8d 04 24          	lea    (%rsp),%rax
	48 83 ec 08          	sub    $0x8,%rsp
	50                   	push   %rax
	48 8b 04 24          	mov    (%rsp),%rax
	50                   	push   %rax
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	5e                   	pop    %rsi
	4c 89 d7             	mov    %r10,%rdi
	e8 b2 f5 ff ff       	call   ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x3d2>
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
	4c 89 f0             	mov    %r14,%rax
	48 8b 4d d8          	mov    -0x28(%rbp),%rcx
	48 39 c8             	cmp    %rcx,%rax
	0f 84 0c 00 00 00    	je     ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0xe81>
	48 83 c0 01          	add    $0x1,%rax
	49 89 c6             	mov    %rax,%r14
	e9 64 ff ff ff       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0xde5>
	48 83 c0 01          	add    $0x1,%rax
	49 89 c6             	mov    %rax,%r14
	48 8b 7d f0          	mov    -0x10(%rbp),%rdi
	e8 05 6c 07 00       	call   ADDR <_ClassRelease>
	4c 8b b5 50 ff ff ff 	mov    -0xb0(%rbp),%r14
	4c 8b bd 48 ff ff ff 	mov    -0xb8(%rbp),%r15
	4c 8b ad 40 ff ff ff 	mov    -0xc0(%rbp),%r13
	48 89 ec             	mov    %rbp,%rsp
	5d                   	pop    %rbp
	c3                   	ret
	55                   	push   %rbp
	48 89 e5             	mov    %rsp,%rbp
	48 81 ec d0 00 00 00 	sub    $0xd0,%rsp
	4c 89 b5 40 ff ff ff 	mov    %r14,-0xc0(%rbp)
	4c 89 a5 38 ff ff ff 	mov    %r12,-0xc8(%rbp)
	4c 89 ad 30 ff ff ff 	mov    %r13,-0xd0(%rbp)
	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
	49 89 f4             	mov    %rsi,%r12
	48 c7 45 e8 00 00 00 	movq   $0x0,-0x18(%rbp)
	00 
	48 c7 45 e0 00 00 00 	movq   $0x0,-0x20(%rbp)
	00 
	49 c7 c6 00 00 00 00 	mov    $0x0,%r14
	48 8d 7d c8          	lea    -0x38(%rbp),%rdi
	31 f6                	xor    %esi,%esi
	48 c7 c2 10 00 00 00 	mov    $0x10,%rdx
	e8 32 08 0a 00       	call   ADDR <memset>
	4c 89 e0             	mov    %r12,%rax
	48 83 f8 00          	cmp    $0x0,%rax
	0f 9c c0             	setl   %al
	0f b6 c0             	movzbl %al,%eax
	85 c0                	test   %eax,%eax
	0f 85 1d 00 00 00    	jne    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0xf2d>
	4c 89 e0             	mov    %r12,%rax
	49 89 c5             	mov    %rax,%r13
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 8b 41 10          	mov    0x10(%rcx),%rax
	48 89 c1             	mov    %rax,%rcx
	4c 89 e8             	mov    %r13,%rax
	48 39 c8             	cmp    %rcx,%rax
	0f 9d c0             	setge  %al
	0f b6 c0             	movzbl %al,%eax
	48 85 c0             	test   %rax,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0xf3b>
	e9 29 01 00 00       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x1064>
	48 c7 c7 10 00 00 00 	mov    $0x10,%rdi
	48 8d 35 1e 40 fa ff 	lea    -0x5bfe2(%rip),%rsi        # ADDR <_FieldCleanup_SysUtils_EListError>
	e8 55 6a 07 00       	call   ADDR <_ClassAlloc>
	48 8d 0d 01 e7 0a 00 	lea    0xae701(%rip),%rcx        # ADDR <vtable_SysUtils_EListError>
	48 89 08             	mov    %rcx,(%rax)
	50                   	push   %rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 71 82 07 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	58                   	pop    %rax
	53                   	push   %rbx
	48 89 c3             	mov    %rax,%rbx
	48 83 ec 10          	sub    $0x10,%rsp
	48 89 04 24          	mov    %rax,(%rsp)
	48 83 ec 20          	sub    $0x20,%rsp
	48 8d 05 dd 76 0a 00 	lea    0xa76dd(%rip),%rax        # ADDR <__s9+0x18>
	48 89 04 24          	mov    %rax,(%rsp)
	4c 89 e0             	mov    %r12,%rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 b5 f4 06 00       	call   ADDR <_Int64ToStr>
	48 83 c4 08          	add    $0x8,%rsp
	48 89 44 24 08       	mov    %rax,0x8(%rsp)
	48 8b 3c 24          	mov    (%rsp),%rdi
	48 8b 74 24 08       	mov    0x8(%rsp),%rsi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 96 79 07 00       	call   ADDR <_StringConcat>
	48 83 c4 08          	add    $0x8,%rsp
	48 89 44 24 10       	mov    %rax,0x10(%rsp)
	48 8b 7c 24 08       	mov    0x8(%rsp),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 36 6c 07 00       	call   ADDR <_StringAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	48 8b 7c 24 08       	mov    0x8(%rsp),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 2e 6d 07 00       	call   ADDR <_StringRelease>
	48 83 c4 08          	add    $0x8,%rsp
	48 8b 44 24 10       	mov    0x10(%rsp),%rax
	48 83 c4 20          	add    $0x20,%rsp
	50                   	push   %rax
	48 89 c7             	mov    %rax,%rdi
	e8 0e 6c 07 00       	call   ADDR <_StringAddRef>
	48 8b 04 24          	mov    (%rsp),%rax
	48 89 c6             	mov    %rax,%rsi
	48 89 df             	mov    %rbx,%rdi
	e8 58 e1 f9 ff       	call   ADDR <SysUtils_Exception_Create>
	48 83 ec 28          	sub    $0x28,%rsp
	48 89 04 24          	mov    %rax,(%rsp)
	48 89 54 24 08       	mov    %rdx,0x8(%rsp)
	48 89 5c 24 10       	mov    %rbx,0x10(%rsp)
	f2 0f 11 44 24 18    	movsd  %xmm0,0x18(%rsp)
	f2 0f 11 4c 24 20    	movsd  %xmm1,0x20(%rsp)
	48 8b 7c 24 28       	mov    0x28(%rsp),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 dd 6c 07 00       	call   ADDR <_StringRelease>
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
	48 89 c7             	mov    %rax,%rdi
	e8 50 fa 08 00       	call   ADDR <_Raise>
	e9 00 00 00 00       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x1064>
	4c 89 e0             	mov    %r12,%rax
	49 89 c6             	mov    %rax,%r14
	e9 99 00 00 00       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x1108>
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 8b 41 08          	mov    0x8(%rcx),%rax
	49 89 c5             	mov    %rax,%r13
	4c 89 f0             	mov    %r14,%rax
	50                   	push   %rax
	48 c7 c0 10 00 00 00 	mov    $0x10,%rax
	48 89 c1             	mov    %rax,%rcx
	58                   	pop    %rax
	48 0f af c1          	imul   %rcx,%rax
	48 89 c1             	mov    %rax,%rcx
	4c 89 e8             	mov    %r13,%rax
	48 01 c8             	add    %rcx,%rax
	48 89 45 e0          	mov    %rax,-0x20(%rbp)
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 8b 41 08          	mov    0x8(%rcx),%rax
	49 89 c5             	mov    %rax,%r13
	4c 89 f0             	mov    %r14,%rax
	48 83 c0 01          	add    $0x1,%rax
	50                   	push   %rax
	48 c7 c0 10 00 00 00 	mov    $0x10,%rax
	48 89 c1             	mov    %rax,%rcx
	58                   	pop    %rax
	48 0f af c1          	imul   %rcx,%rax
	48 89 c1             	mov    %rax,%rcx
	4c 89 e8             	mov    %r13,%rax
	48 01 c8             	add    %rcx,%rax
	48 89 45 e8          	mov    %rax,-0x18(%rbp)
	48 8b 45 e8          	mov    -0x18(%rbp),%rax
	50                   	push   %rax
	48 8b 45 e0          	mov    -0x20(%rbp),%rax
	53                   	push   %rbx
	41 57                	push   %r15
	48 83 ec 08          	sub    $0x8,%rsp
	49 89 c7             	mov    %rax,%r15
	48 8b 5c 24 18       	mov    0x18(%rsp),%rbx
	4c 89 ff             	mov    %r15,%rdi
	48 89 de             	mov    %rbx,%rsi
	48 c7 c2 10 00 00 00 	mov    $0x10,%rdx
	e8 0d 04 0a 00       	call   ADDR <memcpy>
	48 83 c4 08          	add    $0x8,%rsp
	41 5f                	pop    %r15
	5b                   	pop    %rbx
	48 83 c4 08          	add    $0x8,%rsp
	4c 89 f0             	mov    %r14,%rax
	48 83 c0 01          	add    $0x1,%rax
	49 89 c6             	mov    %rax,%r14
	4c 89 f0             	mov    %r14,%rax
	49 89 c5             	mov    %rax,%r13
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 8b 41 10          	mov    0x10(%rcx),%rax
	48 83 e8 01          	sub    $0x1,%rax
	48 89 c1             	mov    %rax,%rcx
	4c 89 e8             	mov    %r13,%rax
	48 39 c8             	cmp    %rcx,%rax
	0f 8c 46 ff ff ff    	jl     ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x106f>
	e9 00 00 00 00       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x112e>
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 8b 41 10          	mov    0x10(%rcx),%rax
	48 83 e8 01          	sub    $0x1,%rax
	50                   	push   %rax
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	58                   	pop    %rax
	48 89 41 10          	mov    %rax,0x10(%rcx)
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 8b 41 08          	mov    0x8(%rcx),%rax
	49 89 c5             	mov    %rax,%r13
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 8b 41 10          	mov    0x10(%rcx),%rax
	50                   	push   %rax
	48 c7 c0 10 00 00 00 	mov    $0x10,%rax
	48 89 c1             	mov    %rax,%rcx
	58                   	pop    %rax
	48 0f af c1          	imul   %rcx,%rax
	48 89 c1             	mov    %rax,%rcx
	4c 89 e8             	mov    %r13,%rax
	48 01 c8             	add    %rcx,%rax
	48 89 45 e0          	mov    %rax,-0x20(%rbp)
	48 8d 45 c8          	lea    -0x38(%rbp),%rax
	50                   	push   %rax
	48 8b 45 e0          	mov    -0x20(%rbp),%rax
	53                   	push   %rbx
	41 57                	push   %r15
	48 83 ec 08          	sub    $0x8,%rsp
	49 89 c7             	mov    %rax,%r15
	48 8b 5c 24 18       	mov    0x18(%rsp),%rbx
	4c 89 ff             	mov    %r15,%rdi
	48 89 de             	mov    %rbx,%rsi
	48 c7 c2 10 00 00 00 	mov    $0x10,%rdx
	e8 62 03 0a 00       	call   ADDR <memcpy>
	48 83 c4 08          	add    $0x8,%rsp
	41 5f                	pop    %r15
	5b                   	pop    %rbx
	48 83 c4 08          	add    $0x8,%rsp
	4c 8b b5 40 ff ff ff 	mov    -0xc0(%rbp),%r14
	4c 8b a5 38 ff ff ff 	mov    -0xc8(%rbp),%r12
	4c 8b ad 30 ff ff ff 	mov    -0xd0(%rbp),%r13
	48 89 ec             	mov    %rbp,%rsp
	5d                   	pop    %rbp
	c3                   	ret
	55                   	push   %rbp
	48 89 e5             	mov    %rsp,%rbp
	48 81 ec c0 00 00 00 	sub    $0xc0,%rsp
	4c 89 b5 50 ff ff ff 	mov    %r14,-0xb0(%rbp)
	4c 89 a5 48 ff ff ff 	mov    %r12,-0xb8(%rbp)
	4c 89 ad 40 ff ff ff 	mov    %r13,-0xc0(%rbp)
	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
	49 c7 c6 00 00 00 00 	mov    $0x0,%r14
	49 c7 c4 00 00 00 00 	mov    $0x0,%r12
	48 8d 7d d8          	lea    -0x28(%rbp),%rdi
	31 f6                	xor    %esi,%esi
	48 c7 c2 10 00 00 00 	mov    $0x10,%rdx
	e8 26 05 0a 00       	call   ADDR <memset>
	c7 c0 00 00 00 00    	mov    $0x0,%eax
	49 89 c6             	mov    %rax,%r14
	e9 68 00 00 00       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x127d>
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 8b 41 08          	mov    0x8(%rcx),%rax
	49 89 c5             	mov    %rax,%r13
	4c 89 f0             	mov    %r14,%rax
	50                   	push   %rax
	48 c7 c0 10 00 00 00 	mov    $0x10,%rax
	48 89 c1             	mov    %rax,%rcx
	58                   	pop    %rax
	48 0f af c1          	imul   %rcx,%rax
	48 89 c1             	mov    %rax,%rcx
	4c 89 e8             	mov    %r13,%rax
	48 01 c8             	add    %rcx,%rax
	49 89 c4             	mov    %rax,%r12
	48 8d 45 d8          	lea    -0x28(%rbp),%rax
	50                   	push   %rax
	4c 89 e0             	mov    %r12,%rax
	53                   	push   %rbx
	41 57                	push   %r15
	48 83 ec 08          	sub    $0x8,%rsp
	49 89 c7             	mov    %rax,%r15
	48 8b 5c 24 18       	mov    0x18(%rsp),%rbx
	4c 89 ff             	mov    %r15,%rdi
	48 89 de             	mov    %rbx,%rsi
	48 c7 c2 10 00 00 00 	mov    $0x10,%rdx
	e8 98 02 0a 00       	call   ADDR <memcpy>
	48 83 c4 08          	add    $0x8,%rsp
	41 5f                	pop    %r15
	5b                   	pop    %rbx
	48 83 c4 08          	add    $0x8,%rsp
	4c 89 f0             	mov    %r14,%rax
	48 83 c0 01          	add    $0x1,%rax
	49 89 c6             	mov    %rax,%r14
	4c 89 f0             	mov    %r14,%rax
	49 89 c5             	mov    %rax,%r13
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 8b 41 10          	mov    0x10(%rcx),%rax
	48 89 c1             	mov    %rax,%rcx
	4c 89 e8             	mov    %r13,%rax
	48 39 c8             	cmp    %rcx,%rax
	0f 8c 7b ff ff ff    	jl     ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x1215>
	e9 00 00 00 00       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x129f>
	c7 c0 00 00 00 00    	mov    $0x0,%eax
	50                   	push   %rax
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	58                   	pop    %rax
	48 89 41 10          	mov    %rax,0x10(%rcx)
	4c 8b b5 50 ff ff ff 	mov    -0xb0(%rbp),%r14
	4c 8b a5 48 ff ff ff 	mov    -0xb8(%rbp),%r12
	4c 8b ad 40 ff ff ff 	mov    -0xc0(%rbp),%r13
	48 89 ec             	mov    %rbp,%rsp
	5d                   	pop    %rbp
	c3                   	ret
	55                   	push   %rbp
	48 89 e5             	mov    %rsp,%rbp
	48 81 ec c0 00 00 00 	sub    $0xc0,%rsp
	4c 89 b5 50 ff ff ff 	mov    %r14,-0xb0(%rbp)
	4c 89 a5 48 ff ff ff 	mov    %r12,-0xb8(%rbp)
	4c 89 ad 40 ff ff ff 	mov    %r13,-0xc0(%rbp)
	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
	49 c7 c6 00 00 00 00 	mov    $0x0,%r14
	49 c7 c4 00 00 00 00 	mov    $0x0,%r12
	48 8d 7d d8          	lea    -0x28(%rbp),%rdi
	31 f6                	xor    %esi,%esi
	48 c7 c2 10 00 00 00 	mov    $0x10,%rdx
	e8 20 04 0a 00       	call   ADDR <memset>
	c7 c0 00 00 00 00    	mov    $0x0,%eax
	49 89 c6             	mov    %rax,%r14
	e9 68 00 00 00       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x1383>
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 8b 41 08          	mov    0x8(%rcx),%rax
	49 89 c5             	mov    %rax,%r13
	4c 89 f0             	mov    %r14,%rax
	50                   	push   %rax
	48 c7 c0 10 00 00 00 	mov    $0x10,%rax
	48 89 c1             	mov    %rax,%rcx
	58                   	pop    %rax
	48 0f af c1          	imul   %rcx,%rax
	48 89 c1             	mov    %rax,%rcx
	4c 89 e8             	mov    %r13,%rax
	48 01 c8             	add    %rcx,%rax
	49 89 c4             	mov    %rax,%r12
	48 8d 45 d8          	lea    -0x28(%rbp),%rax
	50                   	push   %rax
	4c 89 e0             	mov    %r12,%rax
	53                   	push   %rbx
	41 57                	push   %r15
	48 83 ec 08          	sub    $0x8,%rsp
	49 89 c7             	mov    %rax,%r15
	48 8b 5c 24 18       	mov    0x18(%rsp),%rbx
	4c 89 ff             	mov    %r15,%rdi
	48 89 de             	mov    %rbx,%rsi
	48 c7 c2 10 00 00 00 	mov    $0x10,%rdx
	e8 92 01 0a 00       	call   ADDR <memcpy>
	48 83 c4 08          	add    $0x8,%rsp
	41 5f                	pop    %r15
	5b                   	pop    %rbx
	48 83 c4 08          	add    $0x8,%rsp
	4c 89 f0             	mov    %r14,%rax
	48 83 c0 01          	add    $0x1,%rax
	49 89 c6             	mov    %rax,%r14
	4c 89 f0             	mov    %r14,%rax
	49 89 c5             	mov    %rax,%r13
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 8b 41 10          	mov    0x10(%rcx),%rax
	48 89 c1             	mov    %rax,%rcx
	4c 89 e8             	mov    %r13,%rax
	48 39 c8             	cmp    %rcx,%rax
	0f 8c 7b ff ff ff    	jl     ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x131b>
	e9 00 00 00 00       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x13a5>
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 8b 41 08          	mov    0x8(%rcx),%rax
	48 89 c7             	mov    %rax,%rdi
	e8 85 c8 06 00       	call   ADDR <_BlaiseFreeMem>
	48 31 c0             	xor    %rax,%rax
	50                   	push   %rax
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	58                   	pop    %rax
	48 89 41 08          	mov    %rax,0x8(%rcx)
	c7 c0 00 00 00 00    	mov    $0x0,%eax
	50                   	push   %rax
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	58                   	pop    %rax
	48 89 41 10          	mov    %rax,0x10(%rcx)
	c7 c0 00 00 00 00    	mov    $0x0,%eax
	50                   	push   %rax
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	58                   	pop    %rax
	48 89 41 18          	mov    %rax,0x18(%rcx)
	4c 8b b5 50 ff ff ff 	mov    -0xb0(%rbp),%r14
	4c 8b a5 48 ff ff ff 	mov    -0xb8(%rbp),%r12
	4c 8b ad 40 ff ff ff 	mov    -0xc0(%rbp),%r13
	48 89 ec             	mov    %rbp,%rsp
	5d                   	pop    %rbp
	c3                   	ret
	55                   	push   %rbp
	48 89 e5             	mov    %rsp,%rbp
	48 81 ec 90 00 00 00 	sub    $0x90,%rsp
	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
	31 c0                	xor    %eax,%eax
	48 89 45 f0          	mov    %rax,-0x10(%rbp)
	48 c7 c7 20 00 00 00 	mov    $0x20,%rdi
	48 8d 35 25 72 00 00 	lea    0x7225(%rip),%rsi        # ADDR <_FieldCleanup_Sql_Core_TSqlSessionPort+0x45>
	e8 7f 65 07 00       	call   ADDR <_ClassAlloc>
	48 8d 0d 03 dd 0a 00 	lea    0xadd03(%rip),%rcx        # ADDR <vtable_TListEnumerator_Sql.Types.TSqlCommandResult>
	48 89 08             	mov    %rcx,(%rax)
	50                   	push   %rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 9b 7d 07 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	58                   	pop    %rax
	53                   	push   %rbx
	48 89 c3             	mov    %rax,%rbx
	48 83 ec 10          	sub    $0x10,%rsp
	48 89 04 24          	mov    %rax,(%rsp)
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 8b 41 08          	mov    0x8(%rcx),%rax
	50                   	push   %rax
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 8b 41 10          	mov    0x10(%rcx),%rax
	48 89 c2             	mov    %rax,%rdx
	5e                   	pop    %rsi
	48 89 df             	mov    %rbx,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 c2 10 00 00       	call   ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x252f>
	48 83 c4 08          	add    $0x8,%rsp
	48 83 c4 10          	add    $0x10,%rsp
	48 89 d8             	mov    %rbx,%rax
	5b                   	pop    %rbx
	50                   	push   %rax
	48 8b 45 f0          	mov    -0x10(%rbp),%rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 0c 66 07 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	58                   	pop    %rax
	48 89 45 f0          	mov    %rax,-0x10(%rbp)
	48 8b 45 f0          	mov    -0x10(%rbp),%rax
	48 89 ec             	mov    %rbp,%rsp
	5d                   	pop    %rbp
	c3                   	ret
	55                   	push   %rbp
	48 89 e5             	mov    %rsp,%rbp
	48 81 ec c0 00 00 00 	sub    $0xc0,%rsp
	48 c7 45 88 00 00 00 	movq   $0x0,-0x78(%rbp)
	00 
	48 c7 45 80 00 00 00 	movq   $0x0,-0x80(%rbp)
	00 
	48 c7 85 78 ff ff ff 	movq   $0x0,-0x88(%rbp)
	00 00 00 00 
	48 c7 85 70 ff ff ff 	movq   $0x0,-0x90(%rbp)
	00 00 00 00 
	48 c7 85 68 ff ff ff 	movq   $0x0,-0x98(%rbp)
	00 00 00 00 
	48 c7 85 60 ff ff ff 	movq   $0x0,-0xa0(%rbp)
	00 00 00 00 
	48 c7 85 58 ff ff ff 	movq   $0x0,-0xa8(%rbp)
	00 00 00 00 
	48 c7 85 50 ff ff ff 	movq   $0x0,-0xb0(%rbp)
	00 00 00 00 
	4c 89 b5 48 ff ff ff 	mov    %r14,-0xb8(%rbp)
	4c 89 ad 40 ff ff ff 	mov    %r13,-0xc0(%rbp)
	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
	48 89 75 e8          	mov    %rsi,-0x18(%rbp)
	48 8b 75 e8          	mov    -0x18(%rbp),%rsi
	48 8d 55 e8          	lea    -0x18(%rbp),%rdx
	48 8b 06             	mov    (%rsi),%rax
	48 8b 4e 08          	mov    0x8(%rsi),%rcx
	48 89 02             	mov    %rax,(%rdx)
	48 89 4a 08          	mov    %rcx,0x8(%rdx)
	31 c0                	xor    %eax,%eax
	48 89 45 e0          	mov    %rax,-0x20(%rbp)
	49 c7 c6 00 00 00 00 	mov    $0x0,%r14
	48 c7 c7 20 00 00 00 	mov    $0x20,%rdi
	48 8d 35 e6 70 00 00 	lea    0x70e6(%rip),%rsi        # ADDR <_FieldCleanup_Sql_Core_TSqlSessionPort+0x27>
	e8 5e 64 07 00       	call   ADDR <_ClassAlloc>
	48 8d 0d 0a dc 0a 00 	lea    0xadc0a(%rip),%rcx        # ADDR <vtable_TList_Sql.Types.TSqlCommandResult>
	48 89 08             	mov    %rcx,(%rax)
	50                   	push   %rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 7a 7c 07 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	58                   	pop    %rax
	50                   	push   %rax
	48 8b 45 e0          	mov    -0x20(%rbp),%rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 24 65 07 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	58                   	pop    %rax
	48 89 45 e0          	mov    %rax,-0x20(%rbp)
	c7 c0 00 00 00 00    	mov    $0x0,%eax
	49 89 c6             	mov    %rax,%r14
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 10          	add    $0x10,%rcx
	48 8b 01             	mov    (%rcx),%rax
	48 83 e8 01          	sub    $0x1,%rax
	48 89 45 d0          	mov    %rax,-0x30(%rbp)
	4c 89 f0             	mov    %r14,%rax
	48 8b 4d d0          	mov    -0x30(%rbp),%rcx
	48 39 c8             	cmp    %rcx,%rax
	0f 8f 80 01 00 00    	jg     ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x1727>
	48 83 ec 10          	sub    $0x10,%rsp
	4c 89 f0             	mov    %r14,%rax
	50                   	push   %rax
	48 8b 45 f8          	mov    -0x8(%rbp),%rax
	48 89 c7             	mov    %rax,%rdi
	5e                   	pop    %rsi
	e8 2a ef ff ff       	call   ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x4e6>
	48 8d 0c 24          	lea    (%rsp),%rcx
	48 89 01             	mov    %rax,(%rcx)
	48 89 51 08          	mov    %rdx,0x8(%rcx)
	48 8d 04 24          	lea    (%rsp),%rax
	48 83 ec 08          	sub    $0x8,%rsp
	50                   	push   %rax
	48 83 ec 10          	sub    $0x10,%rsp
	48 8b 44 24 10       	mov    0x10(%rsp),%rax
	48 89 04 24          	mov    %rax,(%rsp)
	4c 8d 5d e8          	lea    -0x18(%rbp),%r11
	49 8b 43 08          	mov    0x8(%r11),%rax
	50                   	push   %rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 e4 7b 07 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	58                   	pop    %rax
	48 89 45 88          	mov    %rax,-0x78(%rbp)
	48 8b 34 24          	mov    (%rsp),%rsi
	4c 8d 5d e8          	lea    -0x18(%rbp),%r11
	4d 8b 13             	mov    (%r11),%r10
	49 8b 7b 08          	mov    0x8(%r11),%rdi
	41 ff d2             	call   *%r10
	48 83 ec 28          	sub    $0x28,%rsp
	48 89 04 24          	mov    %rax,(%rsp)
	48 89 54 24 08       	mov    %rdx,0x8(%rsp)
	48 89 5c 24 10       	mov    %rbx,0x10(%rsp)
	f2 0f 11 44 24 18    	movsd  %xmm0,0x18(%rsp)
	f2 0f 11 4c 24 20    	movsd  %xmm1,0x20(%rsp)
	48 8b 5c 24 38       	mov    0x38(%rsp),%rbx
	48 8b 04 24          	mov    (%rsp),%rax
	48 8b 54 24 08       	mov    0x8(%rsp),%rdx
	48 8b 5c 24 10       	mov    0x10(%rsp),%rbx
	f2 0f 10 44 24 18    	movsd  0x18(%rsp),%xmm0
	f2 0f 10 4c 24 20    	movsd  0x20(%rsp),%xmm1
	48 83 c4 28          	add    $0x28,%rsp
	48 83 c4 30          	add    $0x30,%rsp
	48 0f b6 c0          	movzbq %al,%rax
	50                   	push   %rax
	48 8b 7d 88          	mov    -0x78(%rbp),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 32 64 07 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	48 c7 45 88 00 00 00 	movq   $0x0,-0x78(%rbp)
	00 
	58                   	pop    %rax
	48 85 c0             	test   %rax,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x167f>
	e9 85 00 00 00       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x1704>
	48 83 ec 10          	sub    $0x10,%rsp
	4c 89 f0             	mov    %r14,%rax
	50                   	push   %rax
	48 8b 45 f8          	mov    -0x8(%rbp),%rax
	48 89 c7             	mov    %rax,%rdi
	5e                   	pop    %rsi
	e8 52 ee ff ff       	call   ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x4e6>
	48 8d 0c 24          	lea    (%rsp),%rcx
	48 89 01             	mov    %rax,(%rcx)
	48 89 51 08          	mov    %rdx,0x8(%rcx)
	48 8d 04 24          	lea    (%rsp),%rax
	48 83 ec 08          	sub    $0x8,%rsp
	50                   	push   %rax
	48 8b 04 24          	mov    (%rsp),%rax
	50                   	push   %rax
	4c 8b 55 e0          	mov    -0x20(%rbp),%r10
	5e                   	pop    %rsi
	4c 89 d7             	mov    %r10,%rdi
	e8 18 ed ff ff       	call   ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x3d2>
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
	e9 00 00 00 00       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x1704>
	4c 89 f0             	mov    %r14,%rax
	48 8b 4d d0          	mov    -0x30(%rbp),%rcx
	48 39 c8             	cmp    %rcx,%rax
	0f 84 0c 00 00 00    	je     ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x1720>
	48 83 c0 01          	add    $0x1,%rax
	49 89 c6             	mov    %rax,%r14
	e9 87 fe ff ff       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x15a7>
	48 83 c0 01          	add    $0x1,%rax
	49 89 c6             	mov    %rax,%r14
	48 8b 45 e0          	mov    -0x20(%rbp),%rax
	4c 8b b5 48 ff ff ff 	mov    -0xb8(%rbp),%r14
	4c 8b ad 40 ff ff ff 	mov    -0xc0(%rbp),%r13
	48 89 ec             	mov    %rbp,%rsp
	5d                   	pop    %rbp
	c3                   	ret
	55                   	push   %rbp
	48 89 e5             	mov    %rsp,%rbp
	48 81 ec c0 00 00 00 	sub    $0xc0,%rsp
	48 c7 45 90 00 00 00 	movq   $0x0,-0x70(%rbp)
	00 
	48 c7 45 88 00 00 00 	movq   $0x0,-0x78(%rbp)
	00 
	48 c7 45 80 00 00 00 	movq   $0x0,-0x80(%rbp)
	00 
	48 c7 85 78 ff ff ff 	movq   $0x0,-0x88(%rbp)
	00 00 00 00 
	48 c7 85 70 ff ff ff 	movq   $0x0,-0x90(%rbp)
	00 00 00 00 
	48 c7 85 68 ff ff ff 	movq   $0x0,-0x98(%rbp)
	00 00 00 00 
	48 c7 85 60 ff ff ff 	movq   $0x0,-0xa0(%rbp)
	00 00 00 00 
	48 c7 85 58 ff ff ff 	movq   $0x0,-0xa8(%rbp)
	00 00 00 00 
	4c 89 b5 50 ff ff ff 	mov    %r14,-0xb0(%rbp)
	4c 89 ad 48 ff ff ff 	mov    %r13,-0xb8(%rbp)
	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
	48 89 75 e8          	mov    %rsi,-0x18(%rbp)
	48 8b 75 e8          	mov    -0x18(%rbp),%rsi
	48 8d 55 e8          	lea    -0x18(%rbp),%rdx
	48 8b 06             	mov    (%rsi),%rax
	48 8b 4e 08          	mov    0x8(%rsi),%rcx
	48 89 02             	mov    %rax,(%rdx)
	48 89 4a 08          	mov    %rcx,0x8(%rdx)
	49 c7 c6 00 00 00 00 	mov    $0x0,%r14
	c7 c0 00 00 00 00    	mov    $0x0,%eax
	49 89 c6             	mov    %rax,%r14
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 10          	add    $0x10,%rcx
	48 8b 01             	mov    (%rcx),%rax
	48 83 e8 01          	sub    $0x1,%rax
	48 89 45 d8          	mov    %rax,-0x28(%rbp)
	4c 89 f0             	mov    %r14,%rax
	48 8b 4d d8          	mov    -0x28(%rbp),%rcx
	48 39 c8             	cmp    %rcx,%rax
	0f 8f df 00 00 00    	jg     ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x18d6>
	48 83 ec 10          	sub    $0x10,%rsp
	4c 89 f0             	mov    %r14,%rax
	50                   	push   %rax
	48 8b 45 f8          	mov    -0x8(%rbp),%rax
	48 89 c7             	mov    %rax,%rdi
	5e                   	pop    %rsi
	e8 da ec ff ff       	call   ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x4e6>
	48 8d 0c 24          	lea    (%rsp),%rcx
	48 89 01             	mov    %rax,(%rcx)
	48 89 51 08          	mov    %rdx,0x8(%rcx)
	48 8d 04 24          	lea    (%rsp),%rax
	48 83 ec 08          	sub    $0x8,%rsp
	50                   	push   %rax
	48 83 ec 10          	sub    $0x10,%rsp
	48 8b 44 24 10       	mov    0x10(%rsp),%rax
	48 89 04 24          	mov    %rax,(%rsp)
	4c 8d 5d e8          	lea    -0x18(%rbp),%r11
	49 8b 43 08          	mov    0x8(%r11),%rax
	50                   	push   %rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 94 79 07 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	58                   	pop    %rax
	48 89 45 90          	mov    %rax,-0x70(%rbp)
	48 8b 34 24          	mov    (%rsp),%rsi
	4c 8d 5d e8          	lea    -0x18(%rbp),%r11
	4d 8b 13             	mov    (%r11),%r10
	49 8b 7b 08          	mov    0x8(%r11),%rdi
	41 ff d2             	call   *%r10
	48 83 ec 28          	sub    $0x28,%rsp
	48 89 04 24          	mov    %rax,(%rsp)
	48 89 54 24 08       	mov    %rdx,0x8(%rsp)
	48 89 5c 24 10       	mov    %rbx,0x10(%rsp)
	f2 0f 11 44 24 18    	movsd  %xmm0,0x18(%rsp)
	f2 0f 11 4c 24 20    	movsd  %xmm1,0x20(%rsp)
	48 8b 5c 24 38       	mov    0x38(%rsp),%rbx
	48 8b 04 24          	mov    (%rsp),%rax
	48 8b 54 24 08       	mov    0x8(%rsp),%rdx
	48 8b 5c 24 10       	mov    0x10(%rsp),%rbx
	f2 0f 10 44 24 18    	movsd  0x18(%rsp),%xmm0
	f2 0f 10 4c 24 20    	movsd  0x20(%rsp),%xmm1
	48 83 c4 28          	add    $0x28,%rsp
	48 83 c4 30          	add    $0x30,%rsp
	48 8b 7d 90          	mov    -0x70(%rbp),%rdi
	e8 eb 61 07 00       	call   ADDR <_ClassRelease>
	48 c7 45 90 00 00 00 	movq   $0x0,-0x70(%rbp)
	00 
	4c 89 f0             	mov    %r14,%rax
	48 8b 4d d8          	mov    -0x28(%rbp),%rcx
	48 39 c8             	cmp    %rcx,%rax
	0f 84 0c 00 00 00    	je     ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x18cf>
	48 83 c0 01          	add    $0x1,%rax
	49 89 c6             	mov    %rax,%r14
	e9 28 ff ff ff       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x17f7>
	48 83 c0 01          	add    $0x1,%rax
	49 89 c6             	mov    %rax,%r14
	4c 8b b5 50 ff ff ff 	mov    -0xb0(%rbp),%r14
	4c 8b ad 48 ff ff ff 	mov    -0xb8(%rbp),%r13
	48 89 ec             	mov    %rbp,%rsp
	5d                   	pop    %rbp
	c3                   	ret
	55                   	push   %rbp
	48 89 e5             	mov    %rsp,%rbp
	48 81 ec d0 00 00 00 	sub    $0xd0,%rsp
	48 c7 45 88 00 00 00 	movq   $0x0,-0x78(%rbp)
	00 
	48 c7 45 80 00 00 00 	movq   $0x0,-0x80(%rbp)
	00 
	48 c7 85 78 ff ff ff 	movq   $0x0,-0x88(%rbp)
	00 00 00 00 
	48 c7 85 70 ff ff ff 	movq   $0x0,-0x90(%rbp)
	00 00 00 00 
	48 c7 85 68 ff ff ff 	movq   $0x0,-0x98(%rbp)
	00 00 00 00 
	48 c7 85 60 ff ff ff 	movq   $0x0,-0xa0(%rbp)
	00 00 00 00 
	48 c7 85 58 ff ff ff 	movq   $0x0,-0xa8(%rbp)
	00 00 00 00 
	48 c7 85 50 ff ff ff 	movq   $0x0,-0xb0(%rbp)
	00 00 00 00 
	4c 89 b5 48 ff ff ff 	mov    %r14,-0xb8(%rbp)
	4c 89 bd 40 ff ff ff 	mov    %r15,-0xc0(%rbp)
	4c 89 ad 38 ff ff ff 	mov    %r13,-0xc8(%rbp)
	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
	48 89 75 e8          	mov    %rsi,-0x18(%rbp)
	48 8b 75 e8          	mov    -0x18(%rbp),%rsi
	48 8d 55 e8          	lea    -0x18(%rbp),%rdx
	48 8b 06             	mov    (%rsi),%rax
	48 8b 4e 08          	mov    0x8(%rsi),%rcx
	48 89 02             	mov    %rax,(%rdx)
	48 89 4a 08          	mov    %rcx,0x8(%rdx)
	31 c0                	xor    %eax,%eax
	41 88 c7             	mov    %al,%r15b
	49 c7 c6 00 00 00 00 	mov    $0x0,%r14
	c7 c0 00 00 00 00    	mov    $0x0,%eax
	41 88 c7             	mov    %al,%r15b
	c7 c0 00 00 00 00    	mov    $0x0,%eax
	49 89 c6             	mov    %rax,%r14
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 10          	add    $0x10,%rcx
	48 8b 01             	mov    (%rcx),%rax
	48 83 e8 01          	sub    $0x1,%rax
	48 89 45 d0          	mov    %rax,-0x30(%rbp)
	4c 89 f0             	mov    %r14,%rax
	48 8b 4d d0          	mov    -0x30(%rbp),%rcx
	48 39 c8             	cmp    %rcx,%rax
	0f 8f 0e 01 00 00    	jg     ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x1ac8>
	48 83 ec 10          	sub    $0x10,%rsp
	4c 89 f0             	mov    %r14,%rax
	50                   	push   %rax
	48 8b 45 f8          	mov    -0x8(%rbp),%rax
	48 89 c7             	mov    %rax,%rdi
	5e                   	pop    %rsi
	e8 17 eb ff ff       	call   ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x4e6>
	48 8d 0c 24          	lea    (%rsp),%rcx
	48 89 01             	mov    %rax,(%rcx)
	48 89 51 08          	mov    %rdx,0x8(%rcx)
	48 8d 04 24          	lea    (%rsp),%rax
	48 83 ec 08          	sub    $0x8,%rsp
	50                   	push   %rax
	48 83 ec 10          	sub    $0x10,%rsp
	48 8b 44 24 10       	mov    0x10(%rsp),%rax
	48 89 04 24          	mov    %rax,(%rsp)
	4c 8d 5d e8          	lea    -0x18(%rbp),%r11
	49 8b 43 08          	mov    0x8(%r11),%rax
	50                   	push   %rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 d1 77 07 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	58                   	pop    %rax
	48 89 45 88          	mov    %rax,-0x78(%rbp)
	48 8b 34 24          	mov    (%rsp),%rsi
	4c 8d 5d e8          	lea    -0x18(%rbp),%r11
	4d 8b 13             	mov    (%r11),%r10
	49 8b 7b 08          	mov    0x8(%r11),%rdi
	41 ff d2             	call   *%r10
	48 83 ec 28          	sub    $0x28,%rsp
	48 89 04 24          	mov    %rax,(%rsp)
	48 89 54 24 08       	mov    %rdx,0x8(%rsp)
	48 89 5c 24 10       	mov    %rbx,0x10(%rsp)
	f2 0f 11 44 24 18    	movsd  %xmm0,0x18(%rsp)
	f2 0f 11 4c 24 20    	movsd  %xmm1,0x20(%rsp)
	48 8b 5c 24 38       	mov    0x38(%rsp),%rbx
	48 8b 04 24          	mov    (%rsp),%rax
	48 8b 54 24 08       	mov    0x8(%rsp),%rdx
	48 8b 5c 24 10       	mov    0x10(%rsp),%rbx
	f2 0f 10 44 24 18    	movsd  0x18(%rsp),%xmm0
	f2 0f 10 4c 24 20    	movsd  0x20(%rsp),%xmm1
	48 83 c4 28          	add    $0x28,%rsp
	48 83 c4 30          	add    $0x30,%rsp
	48 0f b6 c0          	movzbq %al,%rax
	50                   	push   %rax
	48 8b 7d 88          	mov    -0x78(%rbp),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 1f 60 07 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	48 c7 45 88 00 00 00 	movq   $0x0,-0x78(%rbp)
	00 
	58                   	pop    %rax
	48 85 c0             	test   %rax,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x1a92>
	e9 13 00 00 00       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x1aa5>
	c7 c0 01 00 00 00    	mov    $0x1,%eax
	41 88 c7             	mov    %al,%r15b
	e9 28 00 00 00       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x1ac8>
	e9 00 00 00 00       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x1aa5>
	4c 89 f0             	mov    %r14,%rax
	48 8b 4d d0          	mov    -0x30(%rbp),%rcx
	48 39 c8             	cmp    %rcx,%rax
	0f 84 0c 00 00 00    	je     ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x1ac1>
	48 83 c0 01          	add    $0x1,%rax
	49 89 c6             	mov    %rax,%r14
	e9 f9 fe ff ff       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x19ba>
	48 83 c0 01          	add    $0x1,%rax
	49 89 c6             	mov    %rax,%r14
	49 0f b6 c7          	movzbq %r15b,%rax
	4c 8b b5 48 ff ff ff 	mov    -0xb8(%rbp),%r14
	4c 8b bd 40 ff ff ff 	mov    -0xc0(%rbp),%r15
	4c 8b ad 38 ff ff ff 	mov    -0xc8(%rbp),%r13
	48 89 ec             	mov    %rbp,%rsp
	5d                   	pop    %rbp
	c3                   	ret
	55                   	push   %rbp
	48 89 e5             	mov    %rsp,%rbp
	48 81 ec d0 00 00 00 	sub    $0xd0,%rsp
	48 c7 45 88 00 00 00 	movq   $0x0,-0x78(%rbp)
	00 
	48 c7 45 80 00 00 00 	movq   $0x0,-0x80(%rbp)
	00 
	48 c7 85 78 ff ff ff 	movq   $0x0,-0x88(%rbp)
	00 00 00 00 
	48 c7 85 70 ff ff ff 	movq   $0x0,-0x90(%rbp)
	00 00 00 00 
	48 c7 85 68 ff ff ff 	movq   $0x0,-0x98(%rbp)
	00 00 00 00 
	48 c7 85 60 ff ff ff 	movq   $0x0,-0xa0(%rbp)
	00 00 00 00 
	48 c7 85 58 ff ff ff 	movq   $0x0,-0xa8(%rbp)
	00 00 00 00 
	48 c7 85 50 ff ff ff 	movq   $0x0,-0xb0(%rbp)
	00 00 00 00 
	4c 89 b5 48 ff ff ff 	mov    %r14,-0xb8(%rbp)
	4c 89 bd 40 ff ff ff 	mov    %r15,-0xc0(%rbp)
	4c 89 ad 38 ff ff ff 	mov    %r13,-0xc8(%rbp)
	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
	48 89 75 e8          	mov    %rsi,-0x18(%rbp)
	48 8b 75 e8          	mov    -0x18(%rbp),%rsi
	48 8d 55 e8          	lea    -0x18(%rbp),%rdx
	48 8b 06             	mov    (%rsi),%rax
	48 8b 4e 08          	mov    0x8(%rsi),%rcx
	48 89 02             	mov    %rax,(%rdx)
	48 89 4a 08          	mov    %rcx,0x8(%rdx)
	31 c0                	xor    %eax,%eax
	41 88 c7             	mov    %al,%r15b
	49 c7 c6 00 00 00 00 	mov    $0x0,%r14
	c7 c0 01 00 00 00    	mov    $0x1,%eax
	41 88 c7             	mov    %al,%r15b
	c7 c0 00 00 00 00    	mov    $0x0,%eax
	49 89 c6             	mov    %rax,%r14
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 10          	add    $0x10,%rcx
	48 8b 01             	mov    (%rcx),%rax
	48 83 e8 01          	sub    $0x1,%rax
	48 89 45 d0          	mov    %rax,-0x30(%rbp)
	4c 89 f0             	mov    %r14,%rax
	48 8b 4d d0          	mov    -0x30(%rbp),%rcx
	48 39 c8             	cmp    %rcx,%rax
	0f 8f 11 01 00 00    	jg     ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x1cc8>
	48 83 ec 10          	sub    $0x10,%rsp
	4c 89 f0             	mov    %r14,%rax
	50                   	push   %rax
	48 8b 45 f8          	mov    -0x8(%rbp),%rax
	48 89 c7             	mov    %rax,%rdi
	5e                   	pop    %rsi
	e8 1a e9 ff ff       	call   ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x4e6>
	48 8d 0c 24          	lea    (%rsp),%rcx
	48 89 01             	mov    %rax,(%rcx)
	48 89 51 08          	mov    %rdx,0x8(%rcx)
	48 8d 04 24          	lea    (%rsp),%rax
	48 83 ec 08          	sub    $0x8,%rsp
	50                   	push   %rax
	48 83 ec 10          	sub    $0x10,%rsp
	48 8b 44 24 10       	mov    0x10(%rsp),%rax
	48 89 04 24          	mov    %rax,(%rsp)
	4c 8d 5d e8          	lea    -0x18(%rbp),%r11
	49 8b 43 08          	mov    0x8(%r11),%rax
	50                   	push   %rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 d4 75 07 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	58                   	pop    %rax
	48 89 45 88          	mov    %rax,-0x78(%rbp)
	48 8b 34 24          	mov    (%rsp),%rsi
	4c 8d 5d e8          	lea    -0x18(%rbp),%r11
	4d 8b 13             	mov    (%r11),%r10
	49 8b 7b 08          	mov    0x8(%r11),%rdi
	41 ff d2             	call   *%r10
	48 83 ec 28          	sub    $0x28,%rsp
	48 89 04 24          	mov    %rax,(%rsp)
	48 89 54 24 08       	mov    %rdx,0x8(%rsp)
	48 89 5c 24 10       	mov    %rbx,0x10(%rsp)
	f2 0f 11 44 24 18    	movsd  %xmm0,0x18(%rsp)
	f2 0f 11 4c 24 20    	movsd  %xmm1,0x20(%rsp)
	48 8b 5c 24 38       	mov    0x38(%rsp),%rbx
	48 8b 04 24          	mov    (%rsp),%rax
	48 8b 54 24 08       	mov    0x8(%rsp),%rdx
	48 8b 5c 24 10       	mov    0x10(%rsp),%rbx
	f2 0f 10 44 24 18    	movsd  0x18(%rsp),%xmm0
	f2 0f 10 4c 24 20    	movsd  0x20(%rsp),%xmm1
	48 83 c4 28          	add    $0x28,%rsp
	48 83 c4 30          	add    $0x30,%rsp
	48 0f b6 c0          	movzbq %al,%rax
	83 f0 01             	xor    $0x1,%eax
	50                   	push   %rax
	48 8b 7d 88          	mov    -0x78(%rbp),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 1f 5e 07 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	48 c7 45 88 00 00 00 	movq   $0x0,-0x78(%rbp)
	00 
	58                   	pop    %rax
	48 85 c0             	test   %rax,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x1c92>
	e9 13 00 00 00       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x1ca5>
	c7 c0 00 00 00 00    	mov    $0x0,%eax
	41 88 c7             	mov    %al,%r15b
	e9 28 00 00 00       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x1cc8>
	e9 00 00 00 00       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x1ca5>
	4c 89 f0             	mov    %r14,%rax
	48 8b 4d d0          	mov    -0x30(%rbp),%rcx
	48 39 c8             	cmp    %rcx,%rax
	0f 84 0c 00 00 00    	je     ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x1cc1>
	48 83 c0 01          	add    $0x1,%rax
	49 89 c6             	mov    %rax,%r14
	e9 f6 fe ff ff       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x1bb7>
	48 83 c0 01          	add    $0x1,%rax
	49 89 c6             	mov    %rax,%r14
	49 0f b6 c7          	movzbq %r15b,%rax
	4c 8b b5 48 ff ff ff 	mov    -0xb8(%rbp),%r14
	4c 8b bd 40 ff ff ff 	mov    -0xc0(%rbp),%r15
	4c 8b ad 38 ff ff ff 	mov    -0xc8(%rbp),%r13
	48 89 ec             	mov    %rbp,%rsp
	5d                   	pop    %rbp
	c3                   	ret
	55                   	push   %rbp
	48 89 e5             	mov    %rsp,%rbp
	48 81 ec e0 00 00 00 	sub    $0xe0,%rsp
	48 c7 85 78 ff ff ff 	movq   $0x0,-0x88(%rbp)
	00 00 00 00 
	48 c7 85 70 ff ff ff 	movq   $0x0,-0x90(%rbp)
	00 00 00 00 
	48 c7 85 68 ff ff ff 	movq   $0x0,-0x98(%rbp)
	00 00 00 00 
	48 c7 85 60 ff ff ff 	movq   $0x0,-0xa0(%rbp)
	00 00 00 00 
	48 c7 85 58 ff ff ff 	movq   $0x0,-0xa8(%rbp)
	00 00 00 00 
	48 c7 85 50 ff ff ff 	movq   $0x0,-0xb0(%rbp)
	00 00 00 00 
	48 c7 85 48 ff ff ff 	movq   $0x0,-0xb8(%rbp)
	00 00 00 00 
	48 c7 85 40 ff ff ff 	movq   $0x0,-0xc0(%rbp)
	00 00 00 00 
	4c 89 b5 38 ff ff ff 	mov    %r14,-0xc8(%rbp)
	4c 89 bd 30 ff ff ff 	mov    %r15,-0xd0(%rbp)
	4c 89 ad 28 ff ff ff 	mov    %r13,-0xd8(%rbp)
	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
	48 89 75 e8          	mov    %rsi,-0x18(%rbp)
	48 89 55 d8          	mov    %rdx,-0x28(%rbp)
	48 8b 75 e8          	mov    -0x18(%rbp),%rsi
	48 8d 55 e8          	lea    -0x18(%rbp),%rdx
	48 8b 06             	mov    (%rsi),%rax
	48 8b 4e 08          	mov    0x8(%rsi),%rcx
	48 89 02             	mov    %rax,(%rdx)
	48 89 4a 08          	mov    %rcx,0x8(%rdx)
	31 c0                	xor    %eax,%eax
	41 88 c7             	mov    %al,%r15b
	49 c7 c6 00 00 00 00 	mov    $0x0,%r14
	c7 c0 00 00 00 00    	mov    $0x0,%eax
	41 88 c7             	mov    %al,%r15b
	c7 c0 00 00 00 00    	mov    $0x0,%eax
	49 89 c6             	mov    %rax,%r14
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 10          	add    $0x10,%rcx
	48 8b 01             	mov    (%rcx),%rax
	48 83 e8 01          	sub    $0x1,%rax
	48 89 45 c0          	mov    %rax,-0x40(%rbp)
	4c 89 f0             	mov    %r14,%rax
	48 8b 4d c0          	mov    -0x40(%rbp),%rcx
	48 39 c8             	cmp    %rcx,%rax
	0f 8f 39 01 00 00    	jg     ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x1efa>
	48 83 ec 10          	sub    $0x10,%rsp
	4c 89 f0             	mov    %r14,%rax
	50                   	push   %rax
	48 8b 45 f8          	mov    -0x8(%rbp),%rax
	48 89 c7             	mov    %rax,%rdi
	5e                   	pop    %rsi
	e8 10 e7 ff ff       	call   ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x4e6>
	48 8d 0c 24          	lea    (%rsp),%rcx
	48 89 01             	mov    %rax,(%rcx)
	48 89 51 08          	mov    %rdx,0x8(%rcx)
	48 8d 04 24          	lea    (%rsp),%rax
	48 83 ec 08          	sub    $0x8,%rsp
	50                   	push   %rax
	48 83 ec 10          	sub    $0x10,%rsp
	48 8b 44 24 10       	mov    0x10(%rsp),%rax
	48 89 04 24          	mov    %rax,(%rsp)
	4c 8d 5d e8          	lea    -0x18(%rbp),%r11
	49 8b 43 08          	mov    0x8(%r11),%rax
	50                   	push   %rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 ca 73 07 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	58                   	pop    %rax
	48 89 85 78 ff ff ff 	mov    %rax,-0x88(%rbp)
	48 8b 34 24          	mov    (%rsp),%rsi
	4c 8d 5d e8          	lea    -0x18(%rbp),%r11
	4d 8b 13             	mov    (%r11),%r10
	49 8b 7b 08          	mov    0x8(%r11),%rdi
	41 ff d2             	call   *%r10
	48 83 ec 28          	sub    $0x28,%rsp
	48 89 04 24          	mov    %rax,(%rsp)
	48 89 54 24 08       	mov    %rdx,0x8(%rsp)
	48 89 5c 24 10       	mov    %rbx,0x10(%rsp)
	f2 0f 11 44 24 18    	movsd  %xmm0,0x18(%rsp)
	f2 0f 11 4c 24 20    	movsd  %xmm1,0x20(%rsp)
	48 8b 5c 24 38       	mov    0x38(%rsp),%rbx
	48 8b 04 24          	mov    (%rsp),%rax
	48 8b 54 24 08       	mov    0x8(%rsp),%rdx
	48 8b 5c 24 10       	mov    0x10(%rsp),%rbx
	f2 0f 10 44 24 18    	movsd  0x18(%rsp),%xmm0
	f2 0f 10 4c 24 20    	movsd  0x20(%rsp),%xmm1
	48 83 c4 28          	add    $0x28,%rsp
	48 83 c4 30          	add    $0x30,%rsp
	48 0f b6 c0          	movzbq %al,%rax
	50                   	push   %rax
	48 8b bd 78 ff ff ff 	mov    -0x88(%rbp),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 12 5c 07 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	48 c7 85 78 ff ff ff 	movq   $0x0,-0x88(%rbp)
	00 00 00 00 
	58                   	pop    %rax
	48 85 c0             	test   %rax,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x1ea2>
	e9 35 00 00 00       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x1ed7>
	53                   	push   %rbx
	48 8b 5d d8          	mov    -0x28(%rbp),%rbx
	5b                   	pop    %rbx
	4c 89 f0             	mov    %r14,%rax
	50                   	push   %rax
	48 8b 45 f8          	mov    -0x8(%rbp),%rax
	48 89 c7             	mov    %rax,%rdi
	5e                   	pop    %rsi
	e8 2d e6 ff ff       	call   ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x4e6>
	48 8b 4d d8          	mov    -0x28(%rbp),%rcx
	48 89 01             	mov    %rax,(%rcx)
	48 89 51 08          	mov    %rdx,0x8(%rcx)
	c7 c0 01 00 00 00    	mov    $0x1,%eax
	41 88 c7             	mov    %al,%r15b
	e9 28 00 00 00       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x1efa>
	e9 00 00 00 00       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x1ed7>
	4c 89 f0             	mov    %r14,%rax
	48 8b 4d c0          	mov    -0x40(%rbp),%rcx
	48 39 c8             	cmp    %rcx,%rax
	0f 84 0c 00 00 00    	je     ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x1ef3>
	48 83 c0 01          	add    $0x1,%rax
	49 89 c6             	mov    %rax,%r14
	e9 ce fe ff ff       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x1dc1>
	48 83 c0 01          	add    $0x1,%rax
	49 89 c6             	mov    %rax,%r14
	49 0f b6 c7          	movzbq %r15b,%rax
	4c 8b b5 38 ff ff ff 	mov    -0xc8(%rbp),%r14
	4c 8b bd 30 ff ff ff 	mov    -0xd0(%rbp),%r15
	4c 8b ad 28 ff ff ff 	mov    -0xd8(%rbp),%r13
	48 89 ec             	mov    %rbp,%rsp
	5d                   	pop    %rbp
	c3                   	ret
	55                   	push   %rbp
	48 89 e5             	mov    %rsp,%rbp
	48 81 ec e0 00 00 00 	sub    $0xe0,%rsp
	48 c7 85 78 ff ff ff 	movq   $0x0,-0x88(%rbp)
	00 00 00 00 
	48 c7 85 70 ff ff ff 	movq   $0x0,-0x90(%rbp)
	00 00 00 00 
	48 c7 85 68 ff ff ff 	movq   $0x0,-0x98(%rbp)
	00 00 00 00 
	48 c7 85 60 ff ff ff 	movq   $0x0,-0xa0(%rbp)
	00 00 00 00 
	48 c7 85 58 ff ff ff 	movq   $0x0,-0xa8(%rbp)
	00 00 00 00 
	48 c7 85 50 ff ff ff 	movq   $0x0,-0xb0(%rbp)
	00 00 00 00 
	48 c7 85 48 ff ff ff 	movq   $0x0,-0xb8(%rbp)
	00 00 00 00 
	48 c7 85 40 ff ff ff 	movq   $0x0,-0xc0(%rbp)
	00 00 00 00 
	4c 89 b5 38 ff ff ff 	mov    %r14,-0xc8(%rbp)
	4c 89 bd 30 ff ff ff 	mov    %r15,-0xd0(%rbp)
	4c 89 ad 28 ff ff ff 	mov    %r13,-0xd8(%rbp)
	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
	48 89 75 e8          	mov    %rsi,-0x18(%rbp)
	48 8b 75 e8          	mov    -0x18(%rbp),%rsi
	48 8d 55 e8          	lea    -0x18(%rbp),%rdx
	48 8b 06             	mov    (%rsi),%rax
	48 8b 4e 08          	mov    0x8(%rsi),%rcx
	48 89 02             	mov    %rax,(%rdx)
	48 89 4a 08          	mov    %rcx,0x8(%rdx)
	49 c7 c7 00 00 00 00 	mov    $0x0,%r15
	49 c7 c6 00 00 00 00 	mov    $0x0,%r14
	48 8d 7d c8          	lea    -0x38(%rbp),%rdi
	31 f6                	xor    %esi,%esi
	48 c7 c2 10 00 00 00 	mov    $0x10,%rdx
	e8 5f f7 09 00       	call   ADDR <memset>
	c7 c0 01 00 00 00    	mov    $0x1,%eax
	49 89 c7             	mov    %rax,%r15
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 10          	add    $0x10,%rcx
	48 8b 01             	mov    (%rcx),%rax
	48 83 e8 01          	sub    $0x1,%rax
	48 89 45 c0          	mov    %rax,-0x40(%rbp)
	4c 89 f8             	mov    %r15,%rax
	48 8b 4d c0          	mov    -0x40(%rbp),%rcx
	48 39 c8             	cmp    %rcx,%rax
	0f 8f 0f 02 00 00    	jg     ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x2209>
	53                   	push   %rbx
	48 8d 5d c8          	lea    -0x38(%rbp),%rbx
	5b                   	pop    %rbx
	4c 89 f8             	mov    %r15,%rax
	50                   	push   %rax
	48 8b 45 f8          	mov    -0x8(%rbp),%rax
	48 89 c7             	mov    %rax,%rdi
	5e                   	pop    %rsi
	e8 d5 e4 ff ff       	call   ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x4e6>
	48 8d 4d c8          	lea    -0x38(%rbp),%rcx
	48 89 01             	mov    %rax,(%rcx)
	48 89 51 08          	mov    %rdx,0x8(%rcx)
	4c 89 f8             	mov    %r15,%rax
	48 83 e8 01          	sub    $0x1,%rax
	49 89 c6             	mov    %rax,%r14
	e9 94 00 00 00       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x20bf>
	48 83 ec 10          	sub    $0x10,%rsp
	4c 89 f0             	mov    %r14,%rax
	50                   	push   %rax
	48 8b 45 f8          	mov    -0x8(%rbp),%rax
	48 89 c7             	mov    %rax,%rdi
	5e                   	pop    %rsi
	e8 a6 e4 ff ff       	call   ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x4e6>
	48 8d 0c 24          	lea    (%rsp),%rcx
	48 89 01             	mov    %rax,(%rcx)
	48 89 51 08          	mov    %rdx,0x8(%rcx)
	48 8d 04 24          	lea    (%rsp),%rax
	48 83 ec 08          	sub    $0x8,%rsp
	50                   	push   %rax
	4c 89 f0             	mov    %r14,%rax
	48 83 c0 01          	add    $0x1,%rax
	50                   	push   %rax
	48 8b 44 24 08       	mov    0x8(%rsp),%rax
	50                   	push   %rax
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	5a                   	pop    %rdx
	5e                   	pop    %rsi
	4c 89 d7             	mov    %r10,%rdi
	e8 78 e6 ff ff       	call   ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x6e8>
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
	4c 89 f0             	mov    %r14,%rax
	48 83 e8 01          	sub    $0x1,%rax
	49 89 c6             	mov    %rax,%r14
	4c 89 f0             	mov    %r14,%rax
	48 83 f8 00          	cmp    $0x0,%rax
	0f 9d c0             	setge  %al
	0f b6 c0             	movzbl %al,%eax
	85 c0                	test   %eax,%eax
	0f 84 c8 00 00 00    	je     ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x219c>
	48 83 ec 10          	sub    $0x10,%rsp
	4c 89 f0             	mov    %r14,%rax
	50                   	push   %rax
	48 8b 45 f8          	mov    -0x8(%rbp),%rax
	48 89 c7             	mov    %rax,%rdi
	5e                   	pop    %rsi
	e8 fd e3 ff ff       	call   ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x4e6>
	48 8d 0c 24          	lea    (%rsp),%rcx
	48 89 01             	mov    %rax,(%rcx)
	48 89 51 08          	mov    %rdx,0x8(%rcx)
	48 8d 04 24          	lea    (%rsp),%rax
	48 83 ec 08          	sub    $0x8,%rsp
	50                   	push   %rax
	48 83 ec 10          	sub    $0x10,%rsp
	48 8b 44 24 10       	mov    0x10(%rsp),%rax
	48 89 04 24          	mov    %rax,(%rsp)
	48 8d 45 c8          	lea    -0x38(%rbp),%rax
	48 89 44 24 08       	mov    %rax,0x8(%rsp)
	4c 8d 5d e8          	lea    -0x18(%rbp),%r11
	49 8b 43 08          	mov    0x8(%r11),%rax
	50                   	push   %rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 ae 70 07 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	58                   	pop    %rax
	48 89 85 78 ff ff ff 	mov    %rax,-0x88(%rbp)
	48 8b 34 24          	mov    (%rsp),%rsi
	48 8b 54 24 08       	mov    0x8(%rsp),%rdx
	4c 8d 5d e8          	lea    -0x18(%rbp),%r11
	4d 8b 13             	mov    (%r11),%r10
	49 8b 7b 08          	mov    0x8(%r11),%rdi
	41 ff d2             	call   *%r10
	48 83 ec 28          	sub    $0x28,%rsp
	48 89 04 24          	mov    %rax,(%rsp)
	48 89 54 24 08       	mov    %rdx,0x8(%rsp)
	48 89 5c 24 10       	mov    %rbx,0x10(%rsp)
	f2 0f 11 44 24 18    	movsd  %xmm0,0x18(%rsp)
	f2 0f 11 4c 24 20    	movsd  %xmm1,0x20(%rsp)
	48 8b 5c 24 38       	mov    0x38(%rsp),%rbx
	48 8b 04 24          	mov    (%rsp),%rax
	48 8b 54 24 08       	mov    0x8(%rsp),%rdx
	48 8b 5c 24 10       	mov    0x10(%rsp),%rbx
	f2 0f 10 44 24 18    	movsd  0x18(%rsp),%xmm0
	f2 0f 10 4c 24 20    	movsd  0x20(%rsp),%xmm1
	48 83 c4 28          	add    $0x28,%rsp
	48 83 c4 30          	add    $0x30,%rsp
	48 63 c0             	movslq %eax,%rax
	83 f8 00             	cmp    $0x0,%eax
	0f 9f c0             	setg   %al
	0f b6 c0             	movzbl %al,%eax
	50                   	push   %rax
	48 8b bd 78 ff ff ff 	mov    -0x88(%rbp),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 e9 58 07 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	48 c7 85 78 ff ff ff 	movq   $0x0,-0x88(%rbp)
	00 00 00 00 
	58                   	pop    %rax
	48 85 c0             	test   %rax,%rax
	0f 85 65 fe ff ff    	jne    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x202b>
	e9 00 00 00 00       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x21cb>
	4c 89 f0             	mov    %r14,%rax
	48 83 c0 01          	add    $0x1,%rax
	50                   	push   %rax
	48 8d 45 c8          	lea    -0x38(%rbp),%rax
	50                   	push   %rax
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	5a                   	pop    %rdx
	5e                   	pop    %rsi
	4c 89 d7             	mov    %r10,%rdi
	e8 02 e5 ff ff       	call   ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x6e8>
	4c 89 f8             	mov    %r15,%rax
	48 8b 4d c0          	mov    -0x40(%rbp),%rcx
	48 39 c8             	cmp    %rcx,%rax
	0f 84 0c 00 00 00    	je     ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x2202>
	48 83 c0 01          	add    $0x1,%rax
	49 89 c7             	mov    %rax,%r15
	e9 f8 fd ff ff       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x1ffa>
	48 83 c0 01          	add    $0x1,%rax
	49 89 c7             	mov    %rax,%r15
	4c 8b b5 38 ff ff ff 	mov    -0xc8(%rbp),%r14
	4c 8b bd 30 ff ff ff 	mov    -0xd0(%rbp),%r15
	4c 8b ad 28 ff ff ff 	mov    -0xd8(%rbp),%r13
	48 89 ec             	mov    %rbp,%rsp
	5d                   	pop    %rbp
	c3                   	ret
	55                   	push   %rbp
	48 89 e5             	mov    %rsp,%rbp
	48 81 ec 00 01 00 00 	sub    $0x100,%rsp
	48 c7 85 58 ff ff ff 	movq   $0x0,-0xa8(%rbp)
	00 00 00 00 
	48 c7 85 50 ff ff ff 	movq   $0x0,-0xb0(%rbp)
	00 00 00 00 
	48 c7 85 48 ff ff ff 	movq   $0x0,-0xb8(%rbp)
	00 00 00 00 
	48 c7 85 40 ff ff ff 	movq   $0x0,-0xc0(%rbp)
	00 00 00 00 
	48 c7 85 38 ff ff ff 	movq   $0x0,-0xc8(%rbp)
	00 00 00 00 
	48 c7 85 30 ff ff ff 	movq   $0x0,-0xd0(%rbp)
	00 00 00 00 
	48 c7 85 28 ff ff ff 	movq   $0x0,-0xd8(%rbp)
	00 00 00 00 
	48 c7 85 20 ff ff ff 	movq   $0x0,-0xe0(%rbp)
	00 00 00 00 
	4c 89 b5 18 ff ff ff 	mov    %r14,-0xe8(%rbp)
	4c 89 bd 10 ff ff ff 	mov    %r15,-0xf0(%rbp)
	4c 89 a5 08 ff ff ff 	mov    %r12,-0xf8(%rbp)
	4c 89 ad 00 ff ff ff 	mov    %r13,-0x100(%rbp)
	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
	48 89 75 f0          	mov    %rsi,-0x10(%rbp)
	48 89 55 d0          	mov    %rdx,-0x30(%rbp)
	48 89 4d c8          	mov    %rcx,-0x38(%rbp)
	48 8b 75 f0          	mov    -0x10(%rbp),%rsi
	48 8d 7d e0          	lea    -0x20(%rbp),%rdi
	48 c7 c2 10 00 00 00 	mov    $0x10,%rdx
	e8 3a f2 09 00       	call   ADDR <memcpy>
	48 8d 45 e0          	lea    -0x20(%rbp),%rax
	48 89 45 f0          	mov    %rax,-0x10(%rbp)
	48 8b 75 d0          	mov    -0x30(%rbp),%rsi
	48 8d 55 d0          	lea    -0x30(%rbp),%rdx
	48 8b 06             	mov    (%rsi),%rax
	48 8b 4e 08          	mov    0x8(%rsi),%rcx
	48 89 02             	mov    %rax,(%rdx)
	48 89 4a 08          	mov    %rcx,0x8(%rdx)
	31 c0                	xor    %eax,%eax
	88 45 c0             	mov    %al,-0x40(%rbp)
	49 c7 c6 00 00 00 00 	mov    $0x0,%r14
	49 c7 c4 00 00 00 00 	mov    $0x0,%r12
	49 c7 c7 00 00 00 00 	mov    $0x0,%r15
	48 c7 45 a0 00 00 00 	movq   $0x0,-0x60(%rbp)
	00 
	53                   	push   %rbx
	48 8b 5d f0          	mov    -0x10(%rbp),%rbx
	5b                   	pop    %rbx
	c7 c0 00 00 00 00    	mov    $0x0,%eax
	88 45 c0             	mov    %al,-0x40(%rbp)
	c7 c0 00 00 00 00    	mov    $0x0,%eax
	49 89 c6             	mov    %rax,%r14
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 10          	add    $0x10,%rcx
	48 8b 01             	mov    (%rcx),%rax
	48 83 e8 01          	sub    $0x1,%rax
	49 89 c4             	mov    %rax,%r12
	e9 62 01 00 00       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x2497>
	4c 89 f0             	mov    %r14,%rax
	4c 89 e1             	mov    %r12,%rcx
	48 01 c8             	add    %rcx,%rax
	c7 c1 02 00 00 00    	mov    $0x2,%ecx
	48 85 c9             	test   %rcx,%rcx
	0f 85 07 00 00 00    	jne    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x2354>
	e8 24 ef 08 00       	call   ADDR <_DivByZero>
	31 c9                	xor    %ecx,%ecx
	48 99                	cqto
	48 f7 f9             	idiv   %rcx
	49 89 c7             	mov    %rax,%r15
	48 83 ec 10          	sub    $0x10,%rsp
	4c 89 f8             	mov    %r15,%rax
	50                   	push   %rax
	48 8b 45 f8          	mov    -0x8(%rbp),%rax
	48 89 c7             	mov    %rax,%rdi
	5e                   	pop    %rsi
	e8 75 e1 ff ff       	call   ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x4e6>
	48 8d 0c 24          	lea    (%rsp),%rcx
	48 89 01             	mov    %rax,(%rcx)
	48 89 51 08          	mov    %rdx,0x8(%rcx)
	48 8d 04 24          	lea    (%rsp),%rax
	48 83 ec 08          	sub    $0x8,%rsp
	50                   	push   %rax
	48 83 ec 10          	sub    $0x10,%rsp
	48 8b 44 24 10       	mov    0x10(%rsp),%rax
	48 89 04 24          	mov    %rax,(%rsp)
	48 8b 45 f0          	mov    -0x10(%rbp),%rax
	48 89 44 24 08       	mov    %rax,0x8(%rsp)
	4c 8d 5d d0          	lea    -0x30(%rbp),%r11
	49 8b 43 08          	mov    0x8(%r11),%rax
	50                   	push   %rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 26 6e 07 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	58                   	pop    %rax
	48 89 85 58 ff ff ff 	mov    %rax,-0xa8(%rbp)
	48 8b 34 24          	mov    (%rsp),%rsi
	48 8b 54 24 08       	mov    0x8(%rsp),%rdx
	4c 8d 5d d0          	lea    -0x30(%rbp),%r11
	4d 8b 13             	mov    (%r11),%r10
	49 8b 7b 08          	mov    0x8(%r11),%rdi
	41 ff d2             	call   *%r10
	48 83 ec 28          	sub    $0x28,%rsp
	48 89 04 24          	mov    %rax,(%rsp)
	48 89 54 24 08       	mov    %rdx,0x8(%rsp)
	48 89 5c 24 10       	mov    %rbx,0x10(%rsp)
	f2 0f 11 44 24 18    	movsd  %xmm0,0x18(%rsp)
	f2 0f 11 4c 24 20    	movsd  %xmm1,0x20(%rsp)
	48 8b 5c 24 38       	mov    0x38(%rsp),%rbx
	48 8b 04 24          	mov    (%rsp),%rax
	48 8b 54 24 08       	mov    0x8(%rsp),%rdx
	48 8b 5c 24 10       	mov    0x10(%rsp),%rbx
	f2 0f 10 44 24 18    	movsd  0x18(%rsp),%xmm0
	f2 0f 10 4c 24 20    	movsd  0x20(%rsp),%xmm1
	48 83 c4 28          	add    $0x28,%rsp
	48 83 c4 30          	add    $0x30,%rsp
	48 63 c0             	movslq %eax,%rax
	48 89 45 a0          	mov    %rax,-0x60(%rbp)
	48 8b bd 58 ff ff ff 	mov    -0xa8(%rbp),%rdi
	e8 6b 56 07 00       	call   ADDR <_ClassRelease>
	48 c7 85 58 ff ff ff 	movq   $0x0,-0xa8(%rbp)
	00 00 00 00 
	48 8b 45 a0          	mov    -0x60(%rbp),%rax
	48 83 f8 00          	cmp    $0x0,%rax
	0f 84 05 00 00 00    	je     ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x2449>
	e9 1d 00 00 00       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x2466>
	4c 89 f8             	mov    %r15,%rax
	48 8b 4d c8          	mov    -0x38(%rbp),%rcx
	48 89 01             	mov    %rax,(%rcx)
	c7 c0 01 00 00 00    	mov    $0x1,%eax
	88 45 c0             	mov    %al,-0x40(%rbp)
	e9 54 00 00 00       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x24b5>
	e9 00 00 00 00       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x2466>
	48 8b 45 a0          	mov    -0x60(%rbp),%rax
	48 83 f8 00          	cmp    $0x0,%rax
	0f 8c 05 00 00 00    	jl     ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x2479>
	e9 0f 00 00 00       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x2488>
	4c 89 f8             	mov    %r15,%rax
	48 83 c0 01          	add    $0x1,%rax
	49 89 c6             	mov    %rax,%r14
	e9 0f 00 00 00       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x2497>
	4c 89 f8             	mov    %r15,%rax
	48 83 e8 01          	sub    $0x1,%rax
	49 89 c4             	mov    %rax,%r12
	e9 00 00 00 00       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x2497>
	4c 89 f0             	mov    %r14,%rax
	4c 89 e1             	mov    %r12,%rcx
	48 39 c8             	cmp    %rcx,%rax
	0f 8e 8f fe ff ff    	jle    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x2335>
	e9 00 00 00 00       	jmp    ADDR <Sql_Core_TSqlSessionPort_OpenCursor+0x24ab>
	4c 89 f0             	mov    %r14,%rax
	48 8b 4d c8          	mov    -0x38(%rbp),%rcx
	48 89 01             	mov    %rax,(%rcx)
	53                   	push   %rbx
	48 8b 5d f0          	mov    -0x10(%rbp),%rbx
	5b                   	pop    %rbx
	48 0f b6 45 c0       	movzbq -0x40(%rbp),%rax
	4c 8b b5 18 ff ff ff 	mov    -0xe8(%rbp),%r14
	4c 8b bd 10 ff ff ff 	mov    -0xf0(%rbp),%r15
	4c 8b a5 08 ff ff ff 	mov    -0xf8(%rbp),%r12
	4c 8b ad 00 ff ff ff 	mov    -0x100(%rbp),%r13
	48 89 ec             	mov    %rbp,%rsp
	5d                   	pop    %rbp
	c3                   	ret
	55                   	push   %rbp
	48 89 e5             	mov    %rsp,%rbp
	48 81 ec a0 00 00 00 	sub    $0xa0,%rsp
	4c 89 b5 68 ff ff ff 	mov    %r14,-0x98(%rbp)
	4c 89 ad 60 ff ff ff 	mov    %r13,-0xa0(%rbp)
	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
	31 c0                	xor    %eax,%eax
	41 88 c6             	mov    %al,%r14b
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 8b 41 10          	mov    0x10(%rcx),%rax
	48 83 f8 00          	cmp    $0x0,%rax
	0f 94 c0             	sete   %al
	0f b6 c0             	movzbl %al,%eax
	41 88 c6             	mov    %al,%r14b
	49 0f b6 c6          	movzbq %r14b,%rax
	4c 8b b5 68 ff ff ff 	mov    -0x98(%rbp),%r14
	4c 8b ad 60 ff ff ff 	mov    -0xa0(%rbp),%r13
	48 89 ec             	mov    %rbp,%rsp
	5d                   	pop    %rbp
	c3                   	ret
	55                   	push   %rbp
	48 89 e5             	mov    %rsp,%rbp
	48 81 ec b0 00 00 00 	sub    $0xb0,%rsp
	4c 89 b5 60 ff ff ff 	mov    %r14,-0xa0(%rbp)
	4c 89 bd 58 ff ff ff 	mov    %r15,-0xa8(%rbp)
	4c 89 ad 50 ff ff ff 	mov    %r13,-0xb0(%rbp)
	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
	49 89 f6             	mov    %rsi,%r14
	49 89 d7             	mov    %rdx,%r15
	4c 89 f0             	mov    %r14,%rax
	50                   	push   %rax
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	58                   	pop    %rax
	48 89 41 08          	mov    %rax,0x8(%rcx)
	c7 c0 01 00 00 00    	mov    $0x1,%eax
	48 f7 d8             	neg    %rax
	50                   	push   %rax
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	58                   	pop    %rax
	48 89 41 10          	mov    %rax,0x10(%rcx)
	4c 89 f8             	mov    %r15,%rax
	50                   	push   %rax
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	58                   	pop    %rax
	48 89 41 18          	mov    %rax,0x18(%rcx)
	4c 8b b5 60 ff ff ff 	mov    -0xa0(%rbp),%r14
	4c 8b bd 58 ff ff ff 	mov    -0xa8(%rbp),%r15
	4c 8b ad 50 ff ff ff 	mov    -0xb0(%rbp),%r13
	48 89 ec             	mov    %rbp,%rsp
	5d                   	pop    %rbp
	c3                   	ret
	55                   	push   %rbp
	48 89 e5             	mov    %rsp,%rbp
	48 81 ec a0 00 00 00 	sub    $0xa0,%rsp
	4c 89 b5 68 ff ff ff 	mov    %r14,-0x98(%rbp)
	4c 89 ad 60 ff ff ff 	mov    %r13,-0xa0(%rbp)
	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
	31 c0                	xor    %eax,%eax
	41 88 c6             	mov    %al,%r14b
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 8b 41 10          	mov    0x10(%rcx),%rax
	48 83 c0 01          	add    $0x1,%rax
	50                   	push   %rax
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	58                   	pop    %rax
	48 89 41 10          	mov    %rax,0x10(%rcx)
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 8b 41 10          	mov    0x10(%rcx),%rax
	49 89 c5             	mov    %rax,%r13
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 8b 41 18          	mov    0x18(%rcx),%rax
	48 89 c1             	mov    %rax,%rcx
	4c 89 e8             	mov    %r13,%rax
	48 39 c8             	cmp    %rcx,%rax
	0f 9c c0             	setl   %al
	0f b6 c0             	movzbl %al,%eax
	41 88 c6             	mov    %al,%r14b
	49 0f b6 c6          	movzbq %r14b,%rax
	4c 8b b5 68 ff ff ff 	mov    -0x98(%rbp),%r14
	4c 8b ad 60 ff ff ff 	mov    -0xa0(%rbp),%r13
	48 89 ec             	mov    %rbp,%rsp
	5d                   	pop    %rbp
	c3                   	ret
	55                   	push   %rbp
	48 89 e5             	mov    %rsp,%rbp
	48 81 ec b0 00 00 00 	sub    $0xb0,%rsp
	4c 89 b5 58 ff ff ff 	mov    %r14,-0xa8(%rbp)
	4c 89 ad 50 ff ff ff 	mov    %r13,-0xb0(%rbp)
	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
	31 c0                	xor    %eax,%eax
	48 89 45 e8          	mov    %rax,-0x18(%rbp)
	49 c7 c6 00 00 00 00 	mov    $0x0,%r14
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 8b 41 08          	mov    0x8(%rcx),%rax
	49 89 c5             	mov    %rax,%r13
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 8b 41 10          	mov    0x10(%rcx),%rax
	50                   	push   %rax
	48 c7 c0 10 00 00 00 	mov    $0x10,%rax
	48 89 c1             	mov    %rax,%rcx
	58                   	pop    %rax
	48 0f af c1          	imul   %rcx,%rax
	48 89 c1             	mov    %rax,%rcx
	4c 89 e8             	mov    %r13,%rax
	48 01 c8             	add    %rcx,%rax
	49 89 c6             	mov    %rax,%r14
	4c 89 f0             	mov    %r14,%rax
	48 89 c6             	mov    %rax,%rsi
	48 8d 7d e8          	lea    -0x18(%rbp),%rdi
	48 c7 c2 10 00 00 00 	mov    $0x10,%rdx
	e8 7d ee 09 00       	call   ADDR <memcpy>
	48 8d 4d e8          	lea    -0x18(%rbp),%rcx
	48 8b 01             	mov    (%rcx),%rax
	48 8b 51 08          	mov    0x8(%rcx),%rdx
	4c 8b b5 58 ff ff ff 	mov    -0xa8(%rbp),%r14
	4c 8b ad 50 ff ff ff 	mov    -0xb0(%rbp),%r13
	48 89 ec             	mov    %rbp,%rsp
	5d                   	pop    %rbp
	c3                   	ret
