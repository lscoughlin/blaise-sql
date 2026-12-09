
/home/lscoughlin/sql-jobs/POST-O0/blaise-sql/target/probe-work/out/plain-release.bin:     file format elf64-x86-64


Disassembly of section .text:

ADDR <Sql_Client_SqlConnect>:
	55                   	push   %rbp
	48 89 e5             	mov    %rsp,%rbp
	48 81 ec b0 00 00 00 	sub    $0xb0,%rsp
	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
	48 89 75 f0          	mov    %rsi,-0x10(%rbp)
	48 8b 75 f0          	mov    -0x10(%rbp),%rsi
	48 8d 7d e0          	lea    -0x20(%rbp),%rdi
	48 c7 c2 10 00 00 00 	mov    $0x10,%rdx
	e8 32 d2 06 00       	call   ADDR <memcpy>
	48 8d 45 e0          	lea    -0x20(%rbp),%rax
	48 89 45 f0          	mov    %rax,-0x10(%rbp)
	31 c0                	xor    %eax,%eax
	48 89 45 d8          	mov    %rax,-0x28(%rbp)
	48 c7 45 d0 00 00 00 	movq   $0x0,-0x30(%rbp)
	00 
	48 8b 7d f8          	mov    -0x8(%rbp),%rdi
	e8 e9 4e 04 00       	call   ADDR <_ClassAddRef>
	48 8b 45 f0          	mov    -0x10(%rbp),%rax
	50                   	push   %rax
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	5e                   	pop    %rsi
	4c 89 d7             	mov    %r10,%rdi
	48 8b 07             	mov    (%rdi),%rax
	48 8b 40 20          	mov    0x20(%rax),%rax
	ff d0                	call   *%rax
	50                   	push   %rax
	48 8b 45 d0          	mov    -0x30(%rbp),%rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 82 37 04 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	58                   	pop    %rax
	48 89 45 d0          	mov    %rax,-0x30(%rbp)
	48 c7 c7 52 00 00 00 	mov    $0x52,%rdi
	48 8d 35 56 04 00 00 	lea    0x456(%rip),%rsi        # ADDR <_FieldCleanup_Sql_Client_TSqlDirectConnection>
	e8 73 36 04 00       	call   ADDR <_ClassAlloc>
	48 8d 0d 47 08 08 00 	lea    0x80847(%rip),%rcx        # ADDR <vtable_Sql_Client_TSqlDirectConnection>
	48 89 08             	mov    %rcx,(%rax)
	50                   	push   %rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 8f 4e 04 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	58                   	pop    %rax
	53                   	push   %rbx
	48 89 c3             	mov    %rax,%rbx
	48 83 ec 10          	sub    $0x10,%rsp
	48 89 04 24          	mov    %rax,(%rsp)
	48 8b 45 f8          	mov    -0x8(%rbp),%rax
	50                   	push   %rax
	48 8b 45 d0          	mov    -0x30(%rbp),%rax
	50                   	push   %rax
	c7 c0 00 00 00 00    	mov    $0x0,%eax
	48 89 c1             	mov    %rax,%rcx
	5a                   	pop    %rdx
	5e                   	pop    %rsi
	48 89 df             	mov    %rbx,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 2b 37 ff ff       	call   ADDR <Sql_Client_TSqlDirectConnection_Create>
	48 83 c4 08          	add    $0x8,%rsp
	48 83 c4 10          	add    $0x10,%rsp
	48 89 d8             	mov    %rbx,%rax
	5b                   	pop    %rbx
	50                   	push   %rax
	48 8b 45 d8          	mov    -0x28(%rbp),%rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 00 37 04 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	58                   	pop    %rax
	48 89 45 d8          	mov    %rax,-0x28(%rbp)
	48 8b 7d d0          	mov    -0x30(%rbp),%rdi
	e8 ee 36 04 00       	call   ADDR <_ClassRelease>
	48 8b 7d f8          	mov    -0x8(%rbp),%rdi
	e8 e5 36 04 00       	call   ADDR <_ClassRelease>
	48 8b 45 d8          	mov    -0x28(%rbp),%rax
	48 89 ec             	mov    %rbp,%rsp
	5d                   	pop    %rbp
	c3                   	ret
