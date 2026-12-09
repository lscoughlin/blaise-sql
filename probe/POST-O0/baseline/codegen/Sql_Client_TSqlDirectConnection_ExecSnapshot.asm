
/home/lscoughlin/sql-jobs/POST-O0/blaise-sql/target/probe-work/out/plain-release.bin:     file format elf64-x86-64


Disassembly of section .text:

ADDR <Sql_Client_TSqlDirectConnection_ExecSnapshot>:
	55                   	push   %rbp
	48 89 e5             	mov    %rsp,%rbp
	48 81 ec e0 00 00 00 	sub    $0xe0,%rsp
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
	48 c7 85 38 ff ff ff 	movq   $0x0,-0xc8(%rbp)
	00 00 00 00 
	48 c7 85 30 ff ff ff 	movq   $0x0,-0xd0(%rbp)
	00 00 00 00 
	48 c7 85 28 ff ff ff 	movq   $0x0,-0xd8(%rbp)
	00 00 00 00 
	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
	48 89 75 f0          	mov    %rsi,-0x10(%rbp)
	48 89 55 c8          	mov    %rdx,-0x38(%rbp)
	48 8b 75 f0          	mov    -0x10(%rbp),%rsi
	48 8d 7d d0          	lea    -0x30(%rbp),%rdi
	48 c7 c2 20 00 00 00 	mov    $0x20,%rdx
	e8 9f 8a 07 00       	call   ADDR <memcpy>
	48 8d 45 d0          	lea    -0x30(%rbp),%rax
	48 89 45 f0          	mov    %rax,-0x10(%rbp)
	48 8b 75 c8          	mov    -0x38(%rbp),%rsi
	48 8d 7d b8          	lea    -0x48(%rbp),%rdi
	48 c7 c2 10 00 00 00 	mov    $0x10,%rdx
	e8 83 8a 07 00       	call   ADDR <memcpy>
	48 8d 45 b8          	lea    -0x48(%rbp),%rax
	48 89 45 c8          	mov    %rax,-0x38(%rbp)
	31 c0                	xor    %eax,%eax
	48 89 45 a8          	mov    %rax,-0x58(%rbp)
	48 8d 05 f4 07 08 00 	lea    0x807f4(%rip),%rax        # ADDR <__s16+0x18>
	50                   	push   %rax
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	5e                   	pop    %rsi
	4c 89 d7             	mov    %r10,%rdi
	e8 3f f5 ff ff       	call   ADDR <Sql_Client_TSqlDirectConnection_RequireOpen>
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	4c 89 d7             	mov    %r10,%rdi
	e8 5b f8 ff ff       	call   ADDR <Sql_Client_TSqlDirectConnection_EnsureLiveCheckout>
	48 8d 05 d3 07 08 00 	lea    0x807d3(%rip),%rax        # ADDR <__s16+0x18>
	50                   	push   %rax
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	5e                   	pop    %rsi
	4c 89 d7             	mov    %r10,%rdi
	e8 1e f6 ff ff       	call   ADDR <Sql_Client_TSqlDirectConnection_RequireIdle>
	41 56                	push   %r14
	48 83 ec 10          	sub    $0x10,%rsp
	49 89 e6             	mov    %rsp,%r14
	4c 89 f7             	mov    %r14,%rdi
	31 f6                	xor    %esi,%esi
	48 c7 c2 10 00 00 00 	mov    $0x10,%rdx
	48 83 ec 08          	sub    $0x8,%rsp
	e8 4e 8c 07 00       	call   ADDR <memset>
	48 83 c4 08          	add    $0x8,%rsp
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 20          	add    $0x20,%rcx
	48 8b 01             	mov    (%rcx),%rax
	50                   	push   %rax
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 28          	add    $0x28,%rcx
	48 8b 09             	mov    (%rcx),%rcx
	48 8b 41 10          	mov    0x10(%rcx),%rax
	50                   	push   %rax
	48 8b 45 f0          	mov    -0x10(%rbp),%rax
	50                   	push   %rax
	48 8b 45 c8          	mov    -0x38(%rbp),%rax
	50                   	push   %rax
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 18          	add    $0x18,%rcx
	48 8b 01             	mov    (%rcx),%rax
	50                   	push   %rax
	48 89 c7             	mov    %rax,%rdi
	e8 b9 06 05 00       	call   ADDR <_ClassAddRef>
	58                   	pop    %rax
	48 89 85 60 ff ff ff 	mov    %rax,-0xa0(%rbp)
	48 89 c7             	mov    %rax,%rdi
	41 58                	pop    %r8
	59                   	pop    %rcx
	5a                   	pop    %rdx
	5e                   	pop    %rsi
	48 8b 07             	mov    (%rdi),%rax
	48 8b 40 20          	mov    0x20(%rax),%rax
	48 83 ec 08          	sub    $0x8,%rsp
	ff d0                	call   *%rax
	48 83 c4 08          	add    $0x8,%rsp
	49 8d 0e             	lea    (%r14),%rcx
	48 89 01             	mov    %rax,(%rcx)
	48 89 51 08          	mov    %rdx,0x8(%rcx)
	53                   	push   %rbx
	48 8d 5d a8          	lea    -0x58(%rbp),%rbx
	48 89 df             	mov    %rbx,%rdi
	4c 89 f6             	mov    %r14,%rsi
	48 c7 c2 10 00 00 00 	mov    $0x10,%rdx
	e8 a1 89 07 00       	call   ADDR <memcpy>
	5b                   	pop    %rbx
	48 83 c4 10          	add    $0x10,%rsp
	41 5e                	pop    %r14
	48 8b bd 60 ff ff ff 	mov    -0xa0(%rbp),%rdi
	e8 24 ef 04 00       	call   ADDR <_ClassRelease>
	48 c7 85 60 ff ff ff 	movq   $0x0,-0xa0(%rbp)
	00 00 00 00 
	48 8d 4d a8          	lea    -0x58(%rbp),%rcx
	48 8b 01             	mov    (%rcx),%rax
	48 8b 51 08          	mov    0x8(%rcx),%rdx
	48 89 ec             	mov    %rbp,%rsp
	5d                   	pop    %rbp
	c3                   	ret
