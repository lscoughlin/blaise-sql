
/home/lscoughlin/sql-jobs/POST-O0/blaise-sql/target/probe-work/out/plain-release.bin:     file format elf64-x86-64


Disassembly of section .text:

ADDR <Sql_Client_TSqlDirectConnection_Query>:
	55                   	push   %rbp
	48 89 e5             	mov    %rsp,%rbp
	48 81 ec d0 00 00 00 	sub    $0xd0,%rsp
	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
	48 89 75 f0          	mov    %rsi,-0x10(%rbp)
	48 89 55 e8          	mov    %rdx,-0x18(%rbp)
	48 89 4d e0          	mov    %rcx,-0x20(%rbp)
	4c 89 45 d8          	mov    %r8,-0x28(%rbp)
	48 8b 75 d8          	mov    -0x28(%rbp),%rsi
	48 8d 7d c8          	lea    -0x38(%rbp),%rdi
	48 c7 c2 10 00 00 00 	mov    $0x10,%rdx
	e8 c9 7f 07 00       	call   ADDR <memcpy>
	48 8d 45 c8          	lea    -0x38(%rbp),%rax
	48 89 45 d8          	mov    %rax,-0x28(%rbp)
	31 c0                	xor    %eax,%eax
	48 89 45 c0          	mov    %rax,-0x40(%rbp)
	48 c7 45 b8 00 00 00 	movq   $0x0,-0x48(%rbp)
	00 
	48 8d 05 52 fd 07 00 	lea    0x7fd52(%rip),%rax        # ADDR <__s17+0x18>
	50                   	push   %rax
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	5e                   	pop    %rsi
	4c 89 d7             	mov    %r10,%rdi
	e8 42 e4 ff ff       	call   ADDR <Sql_Client_TSqlDirectConnection_RequireNoTx>
	48 83 ec 20          	sub    $0x20,%rsp
	48 8d 04 24          	lea    (%rsp),%rax
	50                   	push   %rax
	48 8b 3c 24          	mov    (%rsp),%rdi
	31 f6                	xor    %esi,%esi
	48 c7 c2 20 00 00 00 	mov    $0x20,%rdx
	48 83 ec 08          	sub    $0x8,%rsp
	e8 ac 81 07 00       	call   ADDR <memset>
	48 83 c4 08          	add    $0x8,%rsp
	48 83 ec 30          	sub    $0x30,%rsp
	48 8b 44 24 30       	mov    0x30(%rsp),%rax
	48 89 04 24          	mov    %rax,(%rsp)
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 20          	add    $0x20,%rcx
	48 8b 01             	mov    (%rcx),%rax
	48 89 44 24 08       	mov    %rax,0x8(%rsp)
	48 8b 45 f0          	mov    -0x10(%rbp),%rax
	48 89 44 24 10       	mov    %rax,0x10(%rsp)
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 40          	add    $0x40,%rcx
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
	48 83 ec 08          	sub    $0x8,%rsp
	e8 f5 a0 00 00       	call   ADDR <Sql_Client_ParamsSnapshot>
	48 83 c4 08          	add    $0x8,%rsp
	48 83 c4 08          	add    $0x8,%rsp
	48 8d 04 24          	lea    (%rsp),%rax
	48 83 ec 08          	sub    $0x8,%rsp
	50                   	push   %rax
	48 8b 04 24          	mov    (%rsp),%rax
	50                   	push   %rax
	48 8b 45 d8          	mov    -0x28(%rbp),%rax
	50                   	push   %rax
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	5a                   	pop    %rdx
	5e                   	pop    %rsi
	4c 89 d7             	mov    %r10,%rdi
	e8 6e f5 ff ff       	call   ADDR <Sql_Client_TSqlDirectConnection_OpenSnapshot>
	48 83 ec 28          	sub    $0x28,%rsp
	48 89 04 24          	mov    %rax,(%rsp)
	48 89 54 24 08       	mov    %rdx,0x8(%rsp)
	48 89 5c 24 10       	mov    %rbx,0x10(%rsp)
	f2 0f 11 44 24 18    	movsd  %xmm0,0x18(%rsp)
	f2 0f 11 4c 24 20    	movsd  %xmm1,0x20(%rsp)
	48 8b 5c 24 28       	mov    0x28(%rsp),%rbx
	48 8b 3b             	mov    (%rbx),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 b8 e6 04 00       	call   ADDR <_StringRelease>
	48 83 c4 08          	add    $0x8,%rsp
	48 c7 03 00 00 00 00 	movq   $0x0,(%rbx)
	48 8b 7b 10          	mov    0x10(%rbx),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 e8 e9 04 00       	call   ADDR <_DynArrayRelease>
	48 83 c4 08          	add    $0x8,%rsp
	48 c7 43 10 00 00 00 	movq   $0x0,0x10(%rbx)
	00 
	48 8b 7b 18          	mov    0x18(%rbx),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 17 e4 04 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	48 c7 43 18 00 00 00 	movq   $0x0,0x18(%rbx)
	00 
	48 8b 04 24          	mov    (%rsp),%rax
	48 8b 54 24 08       	mov    0x8(%rsp),%rdx
	48 8b 5c 24 10       	mov    0x10(%rsp),%rbx
	f2 0f 10 44 24 18    	movsd  0x18(%rsp),%xmm0
	f2 0f 10 4c 24 20    	movsd  0x20(%rsp),%xmm1
	48 83 c4 28          	add    $0x28,%rsp
	48 83 c4 30          	add    $0x30,%rsp
	50                   	push   %rax
	48 8b 45 b8          	mov    -0x48(%rbp),%rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 d8 e3 04 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	58                   	pop    %rax
	48 89 45 b8          	mov    %rax,-0x48(%rbp)
	48 8b 45 b8          	mov    -0x48(%rbp),%rax
	50                   	push   %rax
	48 8b 45 d8          	mov    -0x28(%rbp),%rax
	50                   	push   %rax
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	5a                   	pop    %rdx
	5e                   	pop    %rsi
	4c 89 d7             	mov    %r10,%rdi
	e8 8a ee ff ff       	call   ADDR <Sql_Client_TSqlDirectConnection_WrapCursor>
	50                   	push   %rax
	48 8b 45 c0          	mov    -0x40(%rbp),%rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 a6 e3 04 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	58                   	pop    %rax
	48 89 45 c0          	mov    %rax,-0x40(%rbp)
	48 8b 7d b8          	mov    -0x48(%rbp),%rdi
	e8 94 e3 04 00       	call   ADDR <_ClassRelease>
	48 8b 45 c0          	mov    -0x40(%rbp),%rax
	48 89 ec             	mov    %rbp,%rsp
	5d                   	pop    %rbp
	c3                   	ret
