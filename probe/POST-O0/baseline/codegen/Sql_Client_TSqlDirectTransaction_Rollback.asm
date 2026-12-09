
/home/lscoughlin/sql-jobs/POST-O0/blaise-sql/target/probe-work/out/plain-release.bin:     file format elf64-x86-64


Disassembly of section .text:

ADDR <Sql_Client_TSqlDirectTransaction_Rollback>:
	55                   	push   %rbp
	48 89 e5             	mov    %rsp,%rbp
	48 81 ec a0 00 00 00 	sub    $0xa0,%rsp
	48 c7 45 98 00 00 00 	movq   $0x0,-0x68(%rbp)
	00 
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
	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
	48 89 75 f0          	mov    %rsi,-0x10(%rbp)
	48 8b 75 f0          	mov    -0x10(%rbp),%rsi
	48 8d 7d e0          	lea    -0x20(%rbp),%rdi
	48 c7 c2 10 00 00 00 	mov    $0x10,%rdx
	e8 d9 2c 07 00       	call   ADDR <memcpy>
	48 8d 45 e0          	lea    -0x20(%rbp),%rax
	48 89 45 f0          	mov    %rax,-0x10(%rbp)
	48 8d 05 18 ac 07 00 	lea    0x7ac18(%rip),%rax        # ADDR <__s26+0x18>
	50                   	push   %rax
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	5e                   	pop    %rsi
	4c 89 d7             	mov    %r10,%rdi
	e8 94 d8 ff ff       	call   ADDR <Sql_Client_TSqlDirectTransaction_CheckParent>
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 20          	add    $0x20,%rcx
	48 8b 09             	mov    (%rcx),%rcx
	8b 41 08             	mov    0x8(%rcx),%eax
	83 f8 00             	cmp    $0x0,%eax
	0f 95 c0             	setne  %al
	0f b6 c0             	movzbl %al,%eax
	85 c0                	test   %eax,%eax
	0f 84 17 00 00 00    	je     ADDR <Sql_Client_TSqlDirectTransaction_Rollback+0xc6>
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 20          	add    $0x20,%rcx
	48 8b 09             	mov    (%rcx),%rcx
	8b 41 08             	mov    0x8(%rcx),%eax
	83 f8 01             	cmp    $0x1,%eax
	0f 95 c0             	setne  %al
	0f b6 c0             	movzbl %al,%eax
	48 85 c0             	test   %rax,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Client_TSqlDirectTransaction_Rollback+0xd4>
	e9 0a 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectTransaction_Rollback+0xde>
	e9 9e 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectTransaction_Rollback+0x177>
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectTransaction_Rollback+0xde>
	48 8b 45 f0          	mov    -0x10(%rbp),%rax
	50                   	push   %rax
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 08          	add    $0x8,%rcx
	48 8b 01             	mov    (%rcx),%rax
	48 89 c1             	mov    %rax,%rcx
	48 8d 49 10          	lea    0x10(%rcx),%rcx
	48 8b 01             	mov    (%rcx),%rax
	49 89 c2             	mov    %rax,%r10
	41 52                	push   %r10
	4c 89 d7             	mov    %r10,%rdi
	e8 1d a9 04 00       	call   ADDR <_ClassAddRef>
	41 5a                	pop    %r10
	4c 89 d0             	mov    %r10,%rax
	48 89 45 98          	mov    %rax,-0x68(%rbp)
	5e                   	pop    %rsi
	4c 89 d7             	mov    %r10,%rdi
	48 8b 07             	mov    (%rdi),%rax
	48 8b 40 68          	mov    0x68(%rax),%rax
	ff d0                	call   *%rax
	48 8b 7d 98          	mov    -0x68(%rbp),%rdi
	e8 be 91 04 00       	call   ADDR <_ClassRelease>
	48 c7 45 98 00 00 00 	movq   $0x0,-0x68(%rbp)
	00 
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	49 83 c2 20          	add    $0x20,%r10
	4d 8b 12             	mov    (%r10),%r10
	41 52                	push   %r10
	4c 89 d7             	mov    %r10,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 dd a8 04 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	41 5a                	pop    %r10
	4c 89 d0             	mov    %r10,%rax
	48 89 45 98          	mov    %rax,-0x68(%rbp)
	4c 89 d7             	mov    %r10,%rdi
	e8 fc 0f fd ff       	call   ADDR <Sql_Core_TSqlTxTracker_MarkRolledBack>
	48 8b 7d 98          	mov    -0x68(%rbp),%rdi
	e8 7f 91 04 00       	call   ADDR <_ClassRelease>
	48 c7 45 98 00 00 00 	movq   $0x0,-0x68(%rbp)
	00 
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	4c 89 d7             	mov    %r10,%rdi
	e8 9b d9 ff ff       	call   ADDR <Sql_Client_TSqlDirectTransaction_DetachFromParent>
	48 89 ec             	mov    %rbp,%rsp
	5d                   	pop    %rbp
	c3                   	ret
