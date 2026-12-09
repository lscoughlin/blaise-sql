
/home/lscoughlin/sql-jobs/POST-O0/blaise-sql/target/probe-work/out/plain-release.bin:     file format elf64-x86-64


Disassembly of section .text:

ADDR <Sql_Pool_TSqlPool_Query>:
	55                   	push   %rbp
	48 89 e5             	mov    %rsp,%rbp
	48 81 ec f0 04 00 00 	sub    $0x4f0,%rsp
	4c 89 bd 98 fb ff ff 	mov    %r15,-0x468(%rbp)
	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
	48 89 75 f0          	mov    %rsi,-0x10(%rbp)
	48 89 55 e8          	mov    %rdx,-0x18(%rbp)
	48 89 4d e0          	mov    %rcx,-0x20(%rbp)
	4c 89 45 d8          	mov    %r8,-0x28(%rbp)
	48 8b 75 d8          	mov    -0x28(%rbp),%rsi
	48 8d 7d c8          	lea    -0x38(%rbp),%rdi
	48 c7 c2 10 00 00 00 	mov    $0x10,%rdx
	e8 e7 c0 05 00       	call   ADDR <memcpy>
	48 8d 45 c8          	lea    -0x38(%rbp),%rax
	48 89 45 d8          	mov    %rax,-0x28(%rbp)
	31 c0                	xor    %eax,%eax
	48 89 45 c0          	mov    %rax,-0x40(%rbp)
	48 c7 45 b8 00 00 00 	movq   $0x0,-0x48(%rbp)
	00 
	48 c7 45 b0 00 00 00 	movq   $0x0,-0x50(%rbp)
	00 
	48 c7 45 a8 00 00 00 	movq   $0x0,-0x58(%rbp)
	00 
	48 c7 45 a0 00 00 00 	movq   $0x0,-0x60(%rbp)
	00 
	48 c7 c7 43 00 00 00 	mov    $0x43,%rdi
	48 8d 35 70 45 01 00 	lea    0x14570(%rip),%rsi        # ADDR <_FieldCleanup_Sql_Pool_TSqlPooledConnection>
	e8 49 25 03 00       	call   ADDR <_ClassAlloc>
	48 8d 0d cd 09 07 00 	lea    0x709cd(%rip),%rcx        # ADDR <vtable_Sql_Pool_TSqlPooledConnection>
	48 89 08             	mov    %rcx,(%rax)
	50                   	push   %rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 65 3d 03 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	58                   	pop    %rax
	53                   	push   %rbx
	48 89 c3             	mov    %rax,%rbx
	48 83 ec 10          	sub    $0x10,%rsp
	48 89 04 24          	mov    %rax,(%rsp)
	48 8b 45 d8          	mov    -0x28(%rbp),%rax
	50                   	push   %rax
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	5e                   	pop    %rsi
	4c 89 d7             	mov    %r10,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 63 d8 ff ff       	call   ADDR <Sql_Pool_TSqlPool_AcquireSession>
	48 83 c4 08          	add    $0x8,%rsp
	50                   	push   %rax
	48 8b 45 f8          	mov    -0x8(%rbp),%rax
	50                   	push   %rax
	48 8b 44 24 08       	mov    0x8(%rsp),%rax
	48 89 c2             	mov    %rax,%rdx
	5e                   	pop    %rsi
	48 89 df             	mov    %rbx,%rdi
	e8 f6 75 00 00       	call   ADDR <Sql_Pool_TSqlPooledConnection_Create>
	48 83 ec 28          	sub    $0x28,%rsp
	48 89 04 24          	mov    %rax,(%rsp)
	48 89 54 24 08       	mov    %rdx,0x8(%rsp)
	48 89 5c 24 10       	mov    %rbx,0x10(%rsp)
	f2 0f 11 44 24 18    	movsd  %xmm0,0x18(%rsp)
	f2 0f 11 4c 24 20    	movsd  %xmm1,0x20(%rsp)
	48 8b 7c 24 28       	mov    0x28(%rsp),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 b7 25 03 00       	call   ADDR <_ClassRelease>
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
	48 8b 45 b8          	mov    -0x48(%rbp),%rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 78 25 03 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	58                   	pop    %rax
	48 89 45 b8          	mov    %rax,-0x48(%rbp)
	48 8d bd a0 fd ff ff 	lea    -0x260(%rbp),%rdi
	e8 7f 9f 04 00       	call   ADDR <_PushExcFrame>
	48 8d bd a0 fd ff ff 	lea    -0x260(%rbp),%rdi
	e8 de 50 02 00       	call   ADDR <_blaise_setjmp>
	85 c0                	test   %eax,%eax
	0f 85 87 02 00 00    	jne    ADDR <Sql_Pool_TSqlPool_Query+0x3ef>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_Query+0x16d>
	48 83 ec 20          	sub    $0x20,%rsp
	48 8d 04 24          	lea    (%rsp),%rax
	50                   	push   %rax
	48 8b 3c 24          	mov    (%rsp),%rdi
	31 f6                	xor    %esi,%esi
	48 c7 c2 20 00 00 00 	mov    $0x20,%rdx
	48 83 ec 08          	sub    $0x8,%rsp
	e8 c2 c1 05 00       	call   ADDR <memset>
	48 83 c4 08          	add    $0x8,%rsp
	48 83 ec 30          	sub    $0x30,%rsp
	48 8b 44 24 30       	mov    0x30(%rsp),%rax
	48 89 04 24          	mov    %rax,(%rsp)
	48 8b 4d b8          	mov    -0x48(%rbp),%rcx
	48 8b 41 20          	mov    0x20(%rcx),%rax
	48 89 44 24 08       	mov    %rax,0x8(%rsp)
	48 8b 45 f0          	mov    -0x10(%rbp),%rax
	48 89 44 24 10       	mov    %rax,0x10(%rsp)
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 10          	add    $0x10,%rcx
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
	e8 01 31 01 00       	call   ADDR <Sql_Pool_PoolSnapshot>
	48 83 c4 08          	add    $0x8,%rsp
	48 83 c4 08          	add    $0x8,%rsp
	48 8d 04 24          	lea    (%rsp),%rax
	48 83 ec 08          	sub    $0x8,%rsp
	50                   	push   %rax
	48 8b 04 24          	mov    (%rsp),%rax
	50                   	push   %rax
	48 8b 45 d8          	mov    -0x28(%rbp),%rax
	50                   	push   %rax
	4c 8b 55 b8          	mov    -0x48(%rbp),%r10
	5a                   	pop    %rdx
	5e                   	pop    %rsi
	4c 89 d7             	mov    %r10,%rdi
	e8 e6 6b 00 00       	call   ADDR <Sql_Pool_TSqlPooledConnection_OpenOnCheckout>
	48 83 ec 28          	sub    $0x28,%rsp
	48 89 04 24          	mov    %rax,(%rsp)
	48 89 54 24 08       	mov    %rdx,0x8(%rsp)
	48 89 5c 24 10       	mov    %rbx,0x10(%rsp)
	f2 0f 11 44 24 18    	movsd  %xmm0,0x18(%rsp)
	f2 0f 11 4c 24 20    	movsd  %xmm1,0x20(%rsp)
	48 8b 5c 24 28       	mov    0x28(%rsp),%rbx
	48 8b 3b             	mov    (%rbx),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 d1 26 03 00       	call   ADDR <_StringRelease>
	48 83 c4 08          	add    $0x8,%rsp
	48 c7 03 00 00 00 00 	movq   $0x0,(%rbx)
	48 8b 7b 10          	mov    0x10(%rbx),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 01 2a 03 00       	call   ADDR <_DynArrayRelease>
	48 83 c4 08          	add    $0x8,%rsp
	48 c7 43 10 00 00 00 	movq   $0x0,0x10(%rbx)
	00 
	48 8b 7b 18          	mov    0x18(%rbx),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 30 24 03 00       	call   ADDR <_ClassRelease>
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
	48 8b 45 a8          	mov    -0x58(%rbp),%rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 f1 23 03 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	58                   	pop    %rax
	48 89 45 a8          	mov    %rax,-0x58(%rbp)
	48 8b 45 a8          	mov    -0x58(%rbp),%rax
	48 89 c7             	mov    %rax,%rdi
	e8 cf 3b 01 00       	call   ADDR <Sql_Pool_DriverColumns>
	50                   	push   %rax
	48 8b 4d b8          	mov    -0x48(%rbp),%rcx
	48 8b 41 28          	mov    0x28(%rcx),%rax
	50                   	push   %rax
	48 8b 45 a8          	mov    -0x58(%rbp),%rax
	50                   	push   %rax
	48 8b 44 24 10       	mov    0x10(%rsp),%rax
	50                   	push   %rax
	48 8b 45 d8          	mov    -0x28(%rbp),%rax
	48 89 c1             	mov    %rax,%rcx
	5a                   	pop    %rdx
	5e                   	pop    %rsi
	5f                   	pop    %rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 2e 40 02 00       	call   ADDR <Sql_RowSets_NewSqlRowSet>
	48 83 c4 08          	add    $0x8,%rsp
	48 83 ec 28          	sub    $0x28,%rsp
	48 89 04 24          	mov    %rax,(%rsp)
	48 89 54 24 08       	mov    %rdx,0x8(%rsp)
	48 89 5c 24 10       	mov    %rbx,0x10(%rsp)
	f2 0f 11 44 24 18    	movsd  %xmm0,0x18(%rsp)
	f2 0f 11 4c 24 20    	movsd  %xmm1,0x20(%rsp)
	48 8b 7c 24 28       	mov    0x28(%rsp),%rdi
	e8 40 29 03 00       	call   ADDR <_DynArrayRelease>
	48 8b 04 24          	mov    (%rsp),%rax
	48 8b 54 24 08       	mov    0x8(%rsp),%rdx
	48 8b 5c 24 10       	mov    0x10(%rsp),%rbx
	f2 0f 10 44 24 18    	movsd  0x18(%rsp),%xmm0
	f2 0f 10 4c 24 20    	movsd  0x20(%rsp),%xmm1
	48 83 c4 28          	add    $0x28,%rsp
	48 83 c4 08          	add    $0x8,%rsp
	50                   	push   %rax
	48 8b 45 b0          	mov    -0x50(%rbp),%rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 55 23 03 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	58                   	pop    %rax
	48 89 45 b0          	mov    %rax,-0x50(%rbp)
	48 c7 c7 19 00 00 00 	mov    $0x19,%rdi
	48 8d 35 cf 45 01 00 	lea    0x145cf(%rip),%rsi        # ADDR <_FieldCleanup_Sql_Pool_TSqlOwningRowSet>
	e8 46 22 03 00       	call   ADDR <_ClassAlloc>
	48 8d 0d e2 08 07 00 	lea    0x708e2(%rip),%rcx        # ADDR <vtable_Sql_Pool_TSqlOwningRowSet>
	48 89 08             	mov    %rcx,(%rax)
	50                   	push   %rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 62 3a 03 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	58                   	pop    %rax
	53                   	push   %rbx
	48 89 c3             	mov    %rax,%rbx
	48 83 ec 10          	sub    $0x10,%rsp
	48 89 04 24          	mov    %rax,(%rsp)
	48 8b 45 b0          	mov    -0x50(%rbp),%rax
	50                   	push   %rax
	48 8b 45 b8          	mov    -0x48(%rbp),%rax
	48 89 c2             	mov    %rax,%rdx
	5e                   	pop    %rsi
	48 89 df             	mov    %rbx,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 f0 e6 00 00       	call   ADDR <Sql_Pool_TSqlOwningRowSet_Create>
	48 83 c4 08          	add    $0x8,%rsp
	48 83 c4 10          	add    $0x10,%rsp
	48 89 d8             	mov    %rbx,%rax
	5b                   	pop    %rbx
	50                   	push   %rax
	48 8b 45 c0          	mov    -0x40(%rbp),%rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 db 22 03 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	58                   	pop    %rax
	48 89 45 c0          	mov    %rax,-0x40(%rbp)
	e8 84 9d 04 00       	call   ADDR <_PopExcFrame>
	e9 fa 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_Query+0x4e9>
	e8 b3 b4 04 00       	call   ADDR <_CurrentException>
	50                   	push   %rax
	48 83 ec 08          	sub    $0x8,%rsp
	e8 70 9d 04 00       	call   ADDR <_PopExcFrame>
	48 83 c4 08          	add    $0x8,%rsp
	41 5f                	pop    %r15
	4c 89 ff             	mov    %r15,%rdi
	48 8d 35 a9 9b 06 00 	lea    0x69ba9(%rip),%rsi        # ADDR <typeinfo_SysUtils_Exception>
	e8 b7 b5 04 00       	call   ADDR <_IsInstance>
	85 c0                	test   %eax,%eax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Pool_TSqlPool_Query+0x420>
	e9 bc 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_Query+0x4dc>
	48 8b 7d a0          	mov    -0x60(%rbp),%rdi
	e8 8e 22 03 00       	call   ADDR <_ClassRelease>
	4c 89 7d a0          	mov    %r15,-0x60(%rbp)
	48 8d bd a0 fb ff ff 	lea    -0x460(%rbp),%rdi
	e8 9a 9c 04 00       	call   ADDR <_PushExcFrame>
	48 8d bd a0 fb ff ff 	lea    -0x460(%rbp),%rdi
	e8 f9 4d 02 00       	call   ADDR <_blaise_setjmp>
	85 c0                	test   %eax,%eax
	0f 85 53 00 00 00    	jne    ADDR <Sql_Pool_TSqlPool_Query+0x4a0>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_Query+0x452>
	48 8b 7d b8          	mov    -0x48(%rbp),%rdi
	e8 5c 22 03 00       	call   ADDR <_ClassRelease>
	48 c7 45 b8 00 00 00 	movq   $0x0,-0x48(%rbp)
	00 
	48 8b 45 a0          	mov    -0x60(%rbp),%rax
	48 85 c0             	test   %rax,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Pool_TSqlPool_Query+0x475>
	e8 32 b4 04 00       	call   ADDR <_CurrentException>
	48 c7 45 a0 00 00 00 	movq   $0x0,-0x60(%rbp)
	00 
	48 89 c7             	mov    %rax,%rdi
	e8 e8 b3 04 00       	call   ADDR <_Reraise>
	e8 e4 9c 04 00       	call   ADDR <_PopExcFrame>
	48 8b 7d a0          	mov    -0x60(%rbp),%rdi
	e8 24 22 03 00       	call   ADDR <_ClassRelease>
	48 c7 45 a0 00 00 00 	movq   $0x0,-0x60(%rbp)
	00 
	e9 37 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_Query+0x4d7>
	e8 02 b4 04 00       	call   ADDR <_CurrentException>
	50                   	push   %rax
	48 83 ec 08          	sub    $0x8,%rsp
	e8 bf 9c 04 00       	call   ADDR <_PopExcFrame>
	48 83 c4 08          	add    $0x8,%rsp
	48 8b 7d a0          	mov    -0x60(%rbp),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 f7 21 03 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	48 c7 45 a0 00 00 00 	movq   $0x0,-0x60(%rbp)
	00 
	5f                   	pop    %rdi
	e8 9b b3 04 00       	call   ADDR <_Reraise>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_Query+0x4d7>
	e9 0d 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_Query+0x4e9>
	4c 89 ff             	mov    %r15,%rdi
	e8 89 b3 04 00       	call   ADDR <_Reraise>
	e9 00 00 00 00       	jmp    ADDR <Sql_Pool_TSqlPool_Query+0x4e9>
	48 8b 7d b8          	mov    -0x48(%rbp),%rdi
	e8 c5 21 03 00       	call   ADDR <_ClassRelease>
	48 8b 7d b0          	mov    -0x50(%rbp),%rdi
	e8 bc 21 03 00       	call   ADDR <_ClassRelease>
	48 8b 7d a8          	mov    -0x58(%rbp),%rdi
	e8 b3 21 03 00       	call   ADDR <_ClassRelease>
	48 8b 7d a0          	mov    -0x60(%rbp),%rdi
	e8 aa 21 03 00       	call   ADDR <_ClassRelease>
	48 8b 45 c0          	mov    -0x40(%rbp),%rax
	4c 8b bd 98 fb ff ff 	mov    -0x468(%rbp),%r15
	48 89 ec             	mov    %rbp,%rsp
	5d                   	pop    %rbp
	c3                   	ret
