
/home/lscoughlin/sql-jobs/POST-O0/blaise-sql/target/probe-work/out/plain-release.bin:     file format elf64-x86-64


Disassembly of section .text:

ADDR <Sql_Pool_TSqlPool_Acquire>:
	55                   	push   %rbp
	48 89 e5             	mov    %rsp,%rbp
	48 81 ec b0 00 00 00 	sub    $0xb0,%rsp
	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
	48 89 75 f0          	mov    %rsi,-0x10(%rbp)
	48 8b 75 f0          	mov    -0x10(%rbp),%rsi
	48 8d 7d e0          	lea    -0x20(%rbp),%rdi
	48 c7 c2 10 00 00 00 	mov    $0x10,%rdx
	e8 65 cb 05 00       	call   ADDR <memcpy>
	48 8d 45 e0          	lea    -0x20(%rbp),%rax
	48 89 45 f0          	mov    %rax,-0x10(%rbp)
	31 c0                	xor    %eax,%eax
	48 89 45 d8          	mov    %rax,-0x28(%rbp)
	48 c7 c7 43 00 00 00 	mov    $0x43,%rdi
	48 8d 35 0e 50 01 00 	lea    0x1500e(%rip),%rsi        # ADDR <_FieldCleanup_Sql_Pool_TSqlPooledConnection>
	e8 e7 2f 03 00       	call   ADDR <_ClassAlloc>
	48 8d 0d 6b 14 07 00 	lea    0x7146b(%rip),%rcx        # ADDR <vtable_Sql_Pool_TSqlPooledConnection>
	48 89 08             	mov    %rcx,(%rax)
	50                   	push   %rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 03 48 03 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	58                   	pop    %rax
	53                   	push   %rbx
	48 89 c3             	mov    %rax,%rbx
	48 83 ec 10          	sub    $0x10,%rsp
	48 89 04 24          	mov    %rax,(%rsp)
	48 8b 45 f0          	mov    -0x10(%rbp),%rax
	50                   	push   %rax
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	5e                   	pop    %rsi
	4c 89 d7             	mov    %r10,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 01 e3 ff ff       	call   ADDR <Sql_Pool_TSqlPool_AcquireSession>
	48 83 c4 08          	add    $0x8,%rsp
	50                   	push   %rax
	48 8b 45 f8          	mov    -0x8(%rbp),%rax
	50                   	push   %rax
	48 8b 44 24 08       	mov    0x8(%rsp),%rax
	48 89 c2             	mov    %rax,%rdx
	5e                   	pop    %rsi
	48 89 df             	mov    %rbx,%rdi
	e8 94 80 00 00       	call   ADDR <Sql_Pool_TSqlPooledConnection_Create>
	48 83 ec 28          	sub    $0x28,%rsp
	48 89 04 24          	mov    %rax,(%rsp)
	48 89 54 24 08       	mov    %rdx,0x8(%rsp)
	48 89 5c 24 10       	mov    %rbx,0x10(%rsp)
	f2 0f 11 44 24 18    	movsd  %xmm0,0x18(%rsp)
	f2 0f 11 4c 24 20    	movsd  %xmm1,0x20(%rsp)
	48 8b 7c 24 28       	mov    0x28(%rsp),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 55 30 03 00       	call   ADDR <_ClassRelease>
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
	48 8b 45 d8          	mov    -0x28(%rbp),%rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 16 30 03 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	58                   	pop    %rax
	48 89 45 d8          	mov    %rax,-0x28(%rbp)
	48 8b 45 d8          	mov    -0x28(%rbp),%rax
	48 89 ec             	mov    %rbp,%rsp
	5d                   	pop    %rbp
	c3                   	ret
