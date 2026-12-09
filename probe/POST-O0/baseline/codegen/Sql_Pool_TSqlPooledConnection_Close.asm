
/home/lscoughlin/sql-jobs/POST-O0/blaise-sql/target/probe-work/out/plain-release.bin:     file format elf64-x86-64


Disassembly of section .text:

ADDR <Sql_Pool_TSqlPooledConnection_Close>:
	55                   	push   %rbp
	48 89 e5             	mov    %rsp,%rbp
	48 81 ec b0 08 00 00 	sub    $0x8b0,%rsp
	48 c7 85 90 f7 ff ff 	movq   $0x0,-0x870(%rbp)
	00 00 00 00 
	48 c7 85 88 f7 ff ff 	movq   $0x0,-0x878(%rbp)
	00 00 00 00 
	48 c7 85 80 f7 ff ff 	movq   $0x0,-0x880(%rbp)
	00 00 00 00 
	48 c7 85 78 f7 ff ff 	movq   $0x0,-0x888(%rbp)
	00 00 00 00 
	48 c7 85 70 f7 ff ff 	movq   $0x0,-0x890(%rbp)
	00 00 00 00 
	48 c7 85 68 f7 ff ff 	movq   $0x0,-0x898(%rbp)
	00 00 00 00 
	48 c7 85 60 f7 ff ff 	movq   $0x0,-0x8a0(%rbp)
	00 00 00 00 
	48 c7 85 58 f7 ff ff 	movq   $0x0,-0x8a8(%rbp)
	00 00 00 00 
	4c 89 bd d8 f7 ff ff 	mov    %r15,-0x828(%rbp)
	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
	48 c7 45 f0 00 00 00 	movq   $0x0,-0x10(%rbp)
	00 
	48 c7 45 e8 00 00 00 	movq   $0x0,-0x18(%rbp)
	00 
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 42          	add    $0x42,%rcx
	48 0f b6 01          	movzbq (%rcx),%rax
	48 85 c0             	test   %rax,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Pool_TSqlPooledConnection_Close+0x98>
	e9 0a 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPooledConnection_Close+0xa2>
	e9 5d 03 00 00       	jmp    ADDR <Sql_Pool_TSqlPooledConnection_Close+0x3fa>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPooledConnection_Close+0xa2>
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 08          	add    $0x8,%rcx
	48 8b 01             	mov    (%rcx),%rax
	48 83 f8 00          	cmp    $0x0,%rax
	0f 94 c0             	sete   %al
	0f b6 c0             	movzbl %al,%eax
	85 c0                	test   %eax,%eax
	0f 85 15 00 00 00    	jne    ADDR <Sql_Pool_TSqlPooledConnection_Close+0xd4>
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 10          	add    $0x10,%rcx
	48 8b 01             	mov    (%rcx),%rax
	48 83 f8 00          	cmp    $0x0,%rax
	0f 94 c0             	sete   %al
	0f b6 c0             	movzbl %al,%eax
	48 85 c0             	test   %rax,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Pool_TSqlPooledConnection_Close+0xe2>
	e9 2a 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPooledConnection_Close+0x10c>
	c7 c0 01 00 00 00    	mov    $0x1,%eax
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 42          	add    $0x42,%rcx
	88 01                	mov    %al,(%rcx)
	c7 c0 01 00 00 00    	mov    $0x1,%eax
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 41          	add    $0x41,%rcx
	88 01                	mov    %al,(%rcx)
	e9 f3 02 00 00       	jmp    ADDR <Sql_Pool_TSqlPooledConnection_Close+0x3fa>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPooledConnection_Close+0x10c>
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 38          	add    $0x38,%rcx
	48 8b 01             	mov    (%rcx),%rax
	50                   	push   %rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 d1 b2 02 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	48 8b 45 f0          	mov    -0x10(%rbp),%rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 7d 9b 02 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	58                   	pop    %rax
	48 89 45 f0          	mov    %rax,-0x10(%rbp)
	48 31 c0             	xor    %rax,%rax
	41 57                	push   %r15
	4c 8b 7d f8          	mov    -0x8(%rbp),%r15
	49 83 c7 38          	add    $0x38,%r15
	50                   	push   %rax
	48 89 c7             	mov    %rax,%rdi
	e8 9e b2 02 00       	call   ADDR <_ClassAddRef>
	49 8b 3f             	mov    (%r15),%rdi
	e8 56 9b 02 00       	call   ADDR <_ClassRelease>
	58                   	pop    %rax
	49 89 07             	mov    %rax,(%r15)
	41 5f                	pop    %r15
	48 8b 45 f0          	mov    -0x10(%rbp),%rax
	48 83 f8 00          	cmp    $0x0,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Pool_TSqlPooledConnection_Close+0x178>
	e9 64 01 00 00       	jmp    ADDR <Sql_Pool_TSqlPooledConnection_Close+0x2dc>
	c7 c0 01 00 00 00    	mov    $0x1,%eax
	50                   	push   %rax
	48 8b 4d f0          	mov    -0x10(%rbp),%rcx
	58                   	pop    %rax
	88 41 30             	mov    %al,0x30(%rcx)
	48 8d bd e0 fd ff ff 	lea    -0x220(%rbp),%rdi
	e8 3e 15 04 00       	call   ADDR <_PushExcFrame>
	48 8d bd e0 fd ff ff 	lea    -0x220(%rbp),%rdi
	e8 9d c6 01 00       	call   ADDR <_blaise_setjmp>
	85 c0                	test   %eax,%eax
	0f 85 5d 00 00 00    	jne    ADDR <Sql_Pool_TSqlPooledConnection_Close+0x204>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPooledConnection_Close+0x1ac>
	48 8b 45 f0          	mov    -0x10(%rbp),%rax
	48 89 c1             	mov    %rax,%rcx
	48 8d 49 20          	lea    0x20(%rcx),%rcx
	48 8b 01             	mov    (%rcx),%rax
	49 89 c2             	mov    %rax,%r10
	41 52                	push   %r10
	4c 89 d7             	mov    %r10,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 2a b2 02 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	41 5a                	pop    %r10
	4c 89 d0             	mov    %r10,%rax
	48 89 85 90 f7 ff ff 	mov    %rax,-0x870(%rbp)
	4c 89 d7             	mov    %r10,%rdi
	e8 46 19 fb ff       	call   ADDR <Sql_Core_TSqlTxTracker_MarkRolledBack>
	48 8b bd 90 f7 ff ff 	mov    -0x870(%rbp),%rdi
	e8 c6 9a 02 00       	call   ADDR <_ClassRelease>
	48 c7 85 90 f7 ff ff 	movq   $0x0,-0x870(%rbp)
	00 00 00 00 
	e8 6d 15 04 00       	call   ADDR <_PopExcFrame>
	e9 d3 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPooledConnection_Close+0x2d7>
	e8 9c 2c 04 00       	call   ADDR <_CurrentException>
	50                   	push   %rax
	48 83 ec 08          	sub    $0x8,%rsp
	e8 59 15 04 00       	call   ADDR <_PopExcFrame>
	48 83 c4 08          	add    $0x8,%rsp
	41 5f                	pop    %r15
	4c 89 ff             	mov    %r15,%rdi
	48 8d 35 92 13 06 00 	lea    0x61392(%rip),%rsi        # ADDR <typeinfo_SysUtils_Exception>
	e8 a0 2d 04 00       	call   ADDR <_IsInstance>
	85 c0                	test   %eax,%eax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Pool_TSqlPooledConnection_Close+0x235>
	e9 95 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPooledConnection_Close+0x2ca>
	48 8b 7d e8          	mov    -0x18(%rbp),%rdi
	e8 77 9a 02 00       	call   ADDR <_ClassRelease>
	4c 89 7d e8          	mov    %r15,-0x18(%rbp)
	48 8d bd e0 fb ff ff 	lea    -0x420(%rbp),%rdi
	e8 83 14 04 00       	call   ADDR <_PushExcFrame>
	48 8d bd e0 fb ff ff 	lea    -0x420(%rbp),%rdi
	e8 e2 c5 01 00       	call   ADDR <_blaise_setjmp>
	85 c0                	test   %eax,%eax
	0f 85 2c 00 00 00    	jne    ADDR <Sql_Pool_TSqlPooledConnection_Close+0x28e>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPooledConnection_Close+0x267>
	48 8b 45 e8          	mov    -0x18(%rbp),%rax
	48 89 c7             	mov    %rax,%rdi
	e8 aa a4 00 00       	call   ADDR <Sql_Pool_SwallowException>
	e8 f4 14 04 00       	call   ADDR <_PopExcFrame>
	48 8b 7d e8          	mov    -0x18(%rbp),%rdi
	e8 34 9a 02 00       	call   ADDR <_ClassRelease>
	48 c7 45 e8 00 00 00 	movq   $0x0,-0x18(%rbp)
	00 
	e9 37 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPooledConnection_Close+0x2c5>
	e8 12 2c 04 00       	call   ADDR <_CurrentException>
	50                   	push   %rax
	48 83 ec 08          	sub    $0x8,%rsp
	e8 cf 14 04 00       	call   ADDR <_PopExcFrame>
	48 83 c4 08          	add    $0x8,%rsp
	48 8b 7d e8          	mov    -0x18(%rbp),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 07 9a 02 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	48 c7 45 e8 00 00 00 	movq   $0x0,-0x18(%rbp)
	00 
	5f                   	pop    %rdi
	e8 ab 2b 04 00       	call   ADDR <_Reraise>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPooledConnection_Close+0x2c5>
	e9 0d 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPooledConnection_Close+0x2d7>
	4c 89 ff             	mov    %r15,%rdi
	e8 99 2b 04 00       	call   ADDR <_Reraise>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPooledConnection_Close+0x2d7>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPooledConnection_Close+0x2dc>
	48 8d bd e0 f9 ff ff 	lea    -0x620(%rbp),%rdi
	e8 e9 13 04 00       	call   ADDR <_PushExcFrame>
	48 8d bd e0 f9 ff ff 	lea    -0x620(%rbp),%rdi
	e8 48 c5 01 00       	call   ADDR <_blaise_setjmp>
	85 c0                	test   %eax,%eax
	0f 85 1b 00 00 00    	jne    ADDR <Sql_Pool_TSqlPooledConnection_Close+0x317>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPooledConnection_Close+0x301>
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	4c 89 d7             	mov    %r10,%rdi
	e8 bb e3 ff ff       	call   ADDR <Sql_Pool_TSqlPooledConnection_SettleForReturn>
	e8 5a 14 04 00       	call   ADDR <_PopExcFrame>
	e9 d3 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPooledConnection_Close+0x3ea>
	e8 89 2b 04 00       	call   ADDR <_CurrentException>
	50                   	push   %rax
	48 83 ec 08          	sub    $0x8,%rsp
	e8 46 14 04 00       	call   ADDR <_PopExcFrame>
	48 83 c4 08          	add    $0x8,%rsp
	41 5f                	pop    %r15
	4c 89 ff             	mov    %r15,%rdi
	48 8d 35 7f 12 06 00 	lea    0x6127f(%rip),%rsi        # ADDR <typeinfo_SysUtils_Exception>
	e8 8d 2c 04 00       	call   ADDR <_IsInstance>
	85 c0                	test   %eax,%eax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Pool_TSqlPooledConnection_Close+0x348>
	e9 95 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPooledConnection_Close+0x3dd>
	48 8b 7d e8          	mov    -0x18(%rbp),%rdi
	e8 64 99 02 00       	call   ADDR <_ClassRelease>
	4c 89 7d e8          	mov    %r15,-0x18(%rbp)
	48 8d bd e0 f7 ff ff 	lea    -0x820(%rbp),%rdi
	e8 70 13 04 00       	call   ADDR <_PushExcFrame>
	48 8d bd e0 f7 ff ff 	lea    -0x820(%rbp),%rdi
	e8 cf c4 01 00       	call   ADDR <_blaise_setjmp>
	85 c0                	test   %eax,%eax
	0f 85 2c 00 00 00    	jne    ADDR <Sql_Pool_TSqlPooledConnection_Close+0x3a1>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPooledConnection_Close+0x37a>
	48 8b 45 e8          	mov    -0x18(%rbp),%rax
	48 89 c7             	mov    %rax,%rdi
	e8 97 a3 00 00       	call   ADDR <Sql_Pool_SwallowException>
	e8 e1 13 04 00       	call   ADDR <_PopExcFrame>
	48 8b 7d e8          	mov    -0x18(%rbp),%rdi
	e8 21 99 02 00       	call   ADDR <_ClassRelease>
	48 c7 45 e8 00 00 00 	movq   $0x0,-0x18(%rbp)
	00 
	e9 37 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPooledConnection_Close+0x3d8>
	e8 ff 2a 04 00       	call   ADDR <_CurrentException>
	50                   	push   %rax
	48 83 ec 08          	sub    $0x8,%rsp
	e8 bc 13 04 00       	call   ADDR <_PopExcFrame>
	48 83 c4 08          	add    $0x8,%rsp
	48 8b 7d e8          	mov    -0x18(%rbp),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 f4 98 02 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	48 c7 45 e8 00 00 00 	movq   $0x0,-0x18(%rbp)
	00 
	5f                   	pop    %rdi
	e8 98 2a 04 00       	call   ADDR <_Reraise>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPooledConnection_Close+0x3d8>
	e9 0d 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPooledConnection_Close+0x3ea>
	4c 89 ff             	mov    %r15,%rdi
	e8 86 2a 04 00       	call   ADDR <_Reraise>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPooledConnection_Close+0x3ea>
	c7 c0 01 00 00 00    	mov    $0x1,%eax
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 41          	add    $0x41,%rcx
	88 01                	mov    %al,(%rcx)
	48 8b 7d f0          	mov    -0x10(%rbp),%rdi
	e8 b2 98 02 00       	call   ADDR <_ClassRelease>
	48 8b 7d e8          	mov    -0x18(%rbp),%rdi
	e8 a9 98 02 00       	call   ADDR <_ClassRelease>
	4c 8b bd d8 f7 ff ff 	mov    -0x828(%rbp),%r15
	48 89 ec             	mov    %rbp,%rsp
	5d                   	pop    %rbp
	c3                   	ret
