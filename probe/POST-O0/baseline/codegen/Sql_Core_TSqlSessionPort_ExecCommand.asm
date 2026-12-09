
/home/lscoughlin/sql-jobs/POST-O0/blaise-sql/target/probe-work/out/plain-release.bin:     file format elf64-x86-64


Disassembly of section .text:

ADDR <Sql_Core_TSqlSessionPort_ExecCommand>:
	55                   	push   %rbp
	48 89 e5             	mov    %rsp,%rbp
	48 81 ec 00 01 00 00 	sub    $0x100,%rsp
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
	48 c7 85 00 ff ff ff 	movq   $0x0,-0x100(%rbp)
	00 00 00 00 
	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
	48 89 75 f0          	mov    %rsi,-0x10(%rbp)
	48 89 55 e8          	mov    %rdx,-0x18(%rbp)
	48 89 4d e0          	mov    %rcx,-0x20(%rbp)
	4c 89 45 b8          	mov    %r8,-0x48(%rbp)
	48 8b 75 e0          	mov    -0x20(%rbp),%rsi
	48 8d 7d c0          	lea    -0x40(%rbp),%rdi
	48 c7 c2 20 00 00 00 	mov    $0x20,%rdx
	e8 36 16 0a 00       	call   ADDR <memcpy>
	48 8d 45 c0          	lea    -0x40(%rbp),%rax
	48 89 45 e0          	mov    %rax,-0x20(%rbp)
	48 8b 75 b8          	mov    -0x48(%rbp),%rsi
	48 8d 7d a8          	lea    -0x58(%rbp),%rdi
	48 c7 c2 10 00 00 00 	mov    $0x10,%rdx
	e8 1a 16 0a 00       	call   ADDR <memcpy>
	48 8d 45 a8          	lea    -0x58(%rbp),%rax
	48 89 45 b8          	mov    %rax,-0x48(%rbp)
	31 c0                	xor    %eax,%eax
	48 89 45 98          	mov    %rax,-0x68(%rbp)
	48 8d 7d 80          	lea    -0x80(%rbp),%rdi
	31 f6                	xor    %esi,%esi
	48 c7 c2 18 00 00 00 	mov    $0x18,%rdx
	e8 27 18 0a 00       	call   ADDR <memset>
	48 8b 7d f0          	mov    -0x10(%rbp),%rdi
	e8 c7 92 07 00       	call   ADDR <_ClassAddRef>
	48 8b 7d e8          	mov    -0x18(%rbp),%rdi
	e8 be 92 07 00       	call   ADDR <_ClassAddRef>
	48 8b 45 f0          	mov    -0x10(%rbp),%rax
	50                   	push   %rax
	48 8b 45 e8          	mov    -0x18(%rbp),%rax
	50                   	push   %rax
	48 8b 45 e0          	mov    -0x20(%rbp),%rax
	50                   	push   %rax
	48 8b 45 b8          	mov    -0x48(%rbp),%rax
	50                   	push   %rax
	48 8d 45 80          	lea    -0x80(%rbp),%rax
	50                   	push   %rax
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	41 59                	pop    %r9
	41 58                	pop    %r8
	59                   	pop    %rcx
	5a                   	pop    %rdx
	5e                   	pop    %rsi
	4c 89 d7             	mov    %r10,%rdi
	e8 0e fa ff ff       	call   ADDR <Sql_Core_TSqlSessionPort_Preflight>
	53                   	push   %rbx
	48 8d 5d 98          	lea    -0x68(%rbp),%rbx
	5b                   	pop    %rbx
	48 8d 45 80          	lea    -0x80(%rbp),%rax
	50                   	push   %rax
	48 8b 45 b8          	mov    -0x48(%rbp),%rax
	50                   	push   %rax
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 08          	add    $0x8,%rcx
	48 8b 01             	mov    (%rcx),%rax
	50                   	push   %rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 6a 92 07 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	58                   	pop    %rax
	48 89 85 38 ff ff ff 	mov    %rax,-0xc8(%rbp)
	48 89 c7             	mov    %rax,%rdi
	5a                   	pop    %rdx
	5e                   	pop    %rsi
	48 8b 07             	mov    (%rdi),%rax
	48 8b 40 28          	mov    0x28(%rax),%rax
	ff d0                	call   *%rax
	48 8d 4d 98          	lea    -0x68(%rbp),%rcx
	48 89 01             	mov    %rax,(%rcx)
	48 89 51 08          	mov    %rdx,0x8(%rcx)
	48 8b bd 38 ff ff ff 	mov    -0xc8(%rbp),%rdi
	e8 f9 7a 07 00       	call   ADDR <_ClassRelease>
	48 c7 85 38 ff ff ff 	movq   $0x0,-0xc8(%rbp)
	00 00 00 00 
	53                   	push   %rbx
	48 8d 5d 80          	lea    -0x80(%rbp),%rbx
	48 8b 3b             	mov    (%rbx),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 4d 7d 07 00       	call   ADDR <_StringRelease>
	48 83 c4 08          	add    $0x8,%rsp
	48 c7 03 00 00 00 00 	movq   $0x0,(%rbx)
	48 8b 7b 10          	mov    0x10(%rbx),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 7d 80 07 00       	call   ADDR <_DynArrayRelease>
	48 83 c4 08          	add    $0x8,%rsp
	48 c7 43 10 00 00 00 	movq   $0x0,0x10(%rbx)
	00 
	5b                   	pop    %rbx
	48 8b 7d f0          	mov    -0x10(%rbp),%rdi
	e8 af 7a 07 00       	call   ADDR <_ClassRelease>
	48 8b 7d e8          	mov    -0x18(%rbp),%rdi
	e8 a6 7a 07 00       	call   ADDR <_ClassRelease>
	48 8d 4d 98          	lea    -0x68(%rbp),%rcx
	48 8b 01             	mov    (%rcx),%rax
	48 8b 51 08          	mov    0x8(%rcx),%rdx
	48 89 ec             	mov    %rbp,%rsp
	5d                   	pop    %rbp
	c3                   	ret
