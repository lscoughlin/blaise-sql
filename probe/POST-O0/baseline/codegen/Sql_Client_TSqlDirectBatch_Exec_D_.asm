
/home/lscoughlin/sql-jobs/POST-O0/blaise-sql/target/probe-work/out/plain-release.bin:     file format elf64-x86-64


Disassembly of section .text:

ADDR <Sql_Client_TSqlDirectBatch_Exec_D_>:
	55                   	push   %rbp
	48 89 e5             	mov    %rsp,%rbp
	48 81 ec 90 00 00 00 	sub    $0x90,%rsp
	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
	31 c0                	xor    %eax,%eax
	48 89 45 f0          	mov    %rax,-0x10(%rbp)
	48 83 ec 10          	sub    $0x10,%rsp
	e8 2a 94 fb ff       	call   ADDR <Sql_Types_SqlNoDeadline>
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
	e8 67 fc ff ff       	call   ADDR <Sql_Client_TSqlDirectBatch_RunOp>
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
	50                   	push   %rax
	48 8b 45 f0          	mov    -0x10(%rbp),%rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 3a ba 04 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	58                   	pop    %rax
	48 89 45 f0          	mov    %rax,-0x10(%rbp)
	48 8b 45 f0          	mov    -0x10(%rbp),%rax
	48 89 ec             	mov    %rbp,%rsp
	5d                   	pop    %rbp
	c3                   	ret
