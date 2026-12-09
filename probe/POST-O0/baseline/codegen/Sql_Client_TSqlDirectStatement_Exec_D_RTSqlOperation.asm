
/home/lscoughlin/sql-jobs/POST-O0/blaise-sql/target/probe-work/out/plain-release.bin:     file format elf64-x86-64


Disassembly of section .text:

ADDR <Sql_Client_TSqlDirectStatement_Exec_D_RTSqlOperation>:
	55                   	push   %rbp
	48 89 e5             	mov    %rsp,%rbp
	48 81 ec d0 06 00 00 	sub    $0x6d0,%rsp
	48 c7 85 70 f9 ff ff 	movq   $0x0,-0x690(%rbp)
	00 00 00 00 
	48 c7 85 68 f9 ff ff 	movq   $0x0,-0x698(%rbp)
	00 00 00 00 
	48 c7 85 60 f9 ff ff 	movq   $0x0,-0x6a0(%rbp)
	00 00 00 00 
	48 c7 85 58 f9 ff ff 	movq   $0x0,-0x6a8(%rbp)
	00 00 00 00 
	48 c7 85 50 f9 ff ff 	movq   $0x0,-0x6b0(%rbp)
	00 00 00 00 
	48 c7 85 48 f9 ff ff 	movq   $0x0,-0x6b8(%rbp)
	00 00 00 00 
	48 c7 85 40 f9 ff ff 	movq   $0x0,-0x6c0(%rbp)
	00 00 00 00 
	48 c7 85 38 f9 ff ff 	movq   $0x0,-0x6c8(%rbp)
	00 00 00 00 
	4c 89 bd b8 f9 ff ff 	mov    %r15,-0x648(%rbp)
	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
	48 89 75 f0          	mov    %rsi,-0x10(%rbp)
	48 8b 75 f0          	mov    -0x10(%rbp),%rsi
	48 8d 7d e0          	lea    -0x20(%rbp),%rdi
	48 c7 c2 10 00 00 00 	mov    $0x10,%rdx
	e8 55 65 07 00       	call   ADDR <memcpy>
	48 8d 45 e0          	lea    -0x20(%rbp),%rax
	48 89 45 f0          	mov    %rax,-0x10(%rbp)
	31 c0                	xor    %eax,%eax
	48 89 45 d0          	mov    %rax,-0x30(%rbp)
	48 c7 45 c8 00 00 00 	movq   $0x0,-0x38(%rbp)
	00 
	48 8d 05 be e2 07 00 	lea    0x7e2be(%rip),%rax        # ADDR <__s16+0x18>
	50                   	push   %rax
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	5e                   	pop    %rsi
	4c 89 d7             	mov    %r10,%rdi
	e8 0b f5 ff ff       	call   ADDR <Sql_Client_TSqlDirectStatement_RequireTxUsable>
	48 8d bd c0 fd ff ff 	lea    -0x240(%rbp),%rdi
	e8 d0 44 06 00       	call   ADDR <_PushExcFrame>
	48 8d bd c0 fd ff ff 	lea    -0x240(%rbp),%rdi
	e8 2f f6 03 00       	call   ADDR <_blaise_setjmp>
	85 c0                	test   %eax,%eax
	0f 85 56 01 00 00    	jne    ADDR <Sql_Client_TSqlDirectStatement_Exec_D_RTSqlOperation+0x227>
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectStatement_Exec_D_RTSqlOperation+0xd6>
	41 56                	push   %r14
	48 83 ec 10          	sub    $0x10,%rsp
	49 89 e6             	mov    %rsp,%r14
	4c 89 f7             	mov    %r14,%rdi
	31 f6                	xor    %esi,%esi
	48 c7 c2 10 00 00 00 	mov    $0x10,%rdx
	48 83 ec 08          	sub    $0x8,%rsp
	e8 14 67 07 00       	call   ADDR <memset>
	48 83 c4 08          	add    $0x8,%rsp
	48 83 ec 20          	sub    $0x20,%rsp
	48 8d 04 24          	lea    (%rsp),%rax
	50                   	push   %rax
	48 8b 3c 24          	mov    (%rsp),%rdi
	31 f6                	xor    %esi,%esi
	48 c7 c2 20 00 00 00 	mov    $0x20,%rdx
	e8 f5 66 07 00       	call   ADDR <memset>
	48 8b 45 f8          	mov    -0x8(%rbp),%rax
	48 89 c6             	mov    %rax,%rsi
	48 8b 3c 24          	mov    (%rsp),%rdi
	e8 42 a7 fe ff       	call   ADDR <Sql_Client_TSqlPreparedStatement_Snapshot>
	48 83 c4 08          	add    $0x8,%rsp
	48 8d 04 24          	lea    (%rsp),%rax
	48 83 ec 08          	sub    $0x8,%rsp
	50                   	push   %rax
	48 8b 04 24          	mov    (%rsp),%rax
	50                   	push   %rax
	48 8b 45 f0          	mov    -0x10(%rbp),%rax
	50                   	push   %rax
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 28          	add    $0x28,%rcx
	48 8b 01             	mov    (%rcx),%rax
	50                   	push   %rax
	48 89 c7             	mov    %rax,%rdi
	e8 63 e1 04 00       	call   ADDR <_ClassAddRef>
	58                   	pop    %rax
	48 89 85 70 f9 ff ff 	mov    %rax,-0x690(%rbp)
	48 89 c7             	mov    %rax,%rdi
	5a                   	pop    %rdx
	5e                   	pop    %rsi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 55 d9 ff ff       	call   ADDR <Sql_Client_TSqlDirectConnection_ExecSnapshot>
	48 83 c4 08          	add    $0x8,%rsp
	48 83 ec 28          	sub    $0x28,%rsp
	48 89 04 24          	mov    %rax,(%rsp)
	48 89 54 24 08       	mov    %rdx,0x8(%rsp)
	48 89 5c 24 10       	mov    %rbx,0x10(%rsp)
	f2 0f 11 44 24 18    	movsd  %xmm0,0x18(%rsp)
	f2 0f 11 4c 24 20    	movsd  %xmm1,0x20(%rsp)
	48 8b 5c 24 28       	mov    0x28(%rsp),%rbx
	48 8b 3b             	mov    (%rbx),%rdi
	e8 4e cc 04 00       	call   ADDR <_StringRelease>
	48 c7 03 00 00 00 00 	movq   $0x0,(%rbx)
	48 8b 7b 10          	mov    0x10(%rbx),%rdi
	e8 86 cf 04 00       	call   ADDR <_DynArrayRelease>
	48 c7 43 10 00 00 00 	movq   $0x0,0x10(%rbx)
	00 
	48 8b 7b 18          	mov    0x18(%rbx),%rdi
	e8 bd c9 04 00       	call   ADDR <_ClassRelease>
	48 c7 43 18 00 00 00 	movq   $0x0,0x18(%rbx)
	00 
	48 8b 04 24          	mov    (%rsp),%rax
	48 8b 54 24 08       	mov    0x8(%rsp),%rdx
	48 8b 5c 24 10       	mov    0x10(%rsp),%rbx
	f2 0f 10 44 24 18    	movsd  0x18(%rsp),%xmm0
	f2 0f 10 4c 24 20    	movsd  0x20(%rsp),%xmm1
	48 83 c4 28          	add    $0x28,%rsp
	48 83 c4 30          	add    $0x30,%rsp
	49 8d 0e             	lea    (%r14),%rcx
	48 89 01             	mov    %rax,(%rcx)
	48 89 51 08          	mov    %rdx,0x8(%rcx)
	53                   	push   %rbx
	48 8d 5d d0          	lea    -0x30(%rbp),%rbx
	48 89 df             	mov    %rbx,%rdi
	4c 89 f6             	mov    %r14,%rsi
	48 c7 c2 10 00 00 00 	mov    $0x10,%rdx
	e8 dc 63 07 00       	call   ADDR <memcpy>
	5b                   	pop    %rbx
	48 83 c4 10          	add    $0x10,%rsp
	41 5e                	pop    %r14
	48 8b bd 70 f9 ff ff 	mov    -0x690(%rbp),%rdi
	e8 5f c9 04 00       	call   ADDR <_ClassRelease>
	48 c7 85 70 f9 ff ff 	movq   $0x0,-0x690(%rbp)
	00 00 00 00 
	e8 06 44 06 00       	call   ADDR <_PopExcFrame>
	e9 7e 02 00 00       	jmp    ADDR <Sql_Client_TSqlDirectStatement_Exec_D_RTSqlOperation+0x4a5>
	e8 35 5b 06 00       	call   ADDR <_CurrentException>
	50                   	push   %rax
	48 83 ec 08          	sub    $0x8,%rsp
	e8 f2 43 06 00       	call   ADDR <_PopExcFrame>
	48 83 c4 08          	add    $0x8,%rsp
	41 5f                	pop    %r15
	4c 89 ff             	mov    %r15,%rdi
	48 8d 35 b3 7f 08 00 	lea    0x87fb3(%rip),%rsi        # ADDR <typeinfo_async_fibers_EFiberCancelled>
	e8 39 5c 06 00       	call   ADDR <_IsInstance>
	85 c0                	test   %eax,%eax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Client_TSqlDirectStatement_Exec_D_RTSqlOperation+0x258>
	e9 12 01 00 00       	jmp    ADDR <Sql_Client_TSqlDirectStatement_Exec_D_RTSqlOperation+0x36a>
	48 8b 7d c8          	mov    -0x38(%rbp),%rdi
	e8 10 c9 04 00       	call   ADDR <_ClassRelease>
	4c 89 7d c8          	mov    %r15,-0x38(%rbp)
	48 8d bd c0 fb ff ff 	lea    -0x440(%rbp),%rdi
	e8 1c 43 06 00       	call   ADDR <_PushExcFrame>
	48 8d bd c0 fb ff ff 	lea    -0x440(%rbp),%rdi
	e8 7b f4 03 00       	call   ADDR <_blaise_setjmp>
	85 c0                	test   %eax,%eax
	0f 85 a9 00 00 00    	jne    ADDR <Sql_Client_TSqlDirectStatement_Exec_D_RTSqlOperation+0x32e>
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectStatement_Exec_D_RTSqlOperation+0x28a>
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 30          	add    $0x30,%rcx
	48 8b 01             	mov    (%rcx),%rax
	48 83 f8 00          	cmp    $0x0,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Client_TSqlDirectStatement_Exec_D_RTSqlOperation+0x2a4>
	e9 4d 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectStatement_Exec_D_RTSqlOperation+0x2f1>
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	49 83 c2 30          	add    $0x30,%r10
	4d 8b 12             	mov    (%r10),%r10
	41 52                	push   %r10
	4c 89 d7             	mov    %r10,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 f4 df 04 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	41 5a                	pop    %r10
	4c 89 d0             	mov    %r10,%rax
	48 89 85 70 f9 ff ff 	mov    %rax,-0x690(%rbp)
	4c 89 d7             	mov    %r10,%rdi
	e8 ab 46 fd ff       	call   ADDR <Sql_Core_TSqlTxTracker_NoteCommandFailure>
	48 8b bd 70 f9 ff ff 	mov    -0x690(%rbp),%rdi
	e8 90 c8 04 00       	call   ADDR <_ClassRelease>
	48 c7 85 70 f9 ff ff 	movq   $0x0,-0x690(%rbp)
	00 00 00 00 
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectStatement_Exec_D_RTSqlOperation+0x2f1>
	48 8b 45 c8          	mov    -0x38(%rbp),%rax
	48 85 c0             	test   %rax,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Client_TSqlDirectStatement_Exec_D_RTSqlOperation+0x303>
	e8 5e 5a 06 00       	call   ADDR <_CurrentException>
	48 c7 45 c8 00 00 00 	movq   $0x0,-0x38(%rbp)
	00 
	48 89 c7             	mov    %rax,%rdi
	e8 14 5a 06 00       	call   ADDR <_Reraise>
	e8 10 43 06 00       	call   ADDR <_PopExcFrame>
	48 8b 7d c8          	mov    -0x38(%rbp),%rdi
	e8 50 c8 04 00       	call   ADDR <_ClassRelease>
	48 c7 45 c8 00 00 00 	movq   $0x0,-0x38(%rbp)
	00 
	e9 37 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectStatement_Exec_D_RTSqlOperation+0x365>
	e8 2e 5a 06 00       	call   ADDR <_CurrentException>
	50                   	push   %rax
	48 83 ec 08          	sub    $0x8,%rsp
	e8 eb 42 06 00       	call   ADDR <_PopExcFrame>
	48 83 c4 08          	add    $0x8,%rsp
	48 8b 7d c8          	mov    -0x38(%rbp),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 23 c8 04 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	48 c7 45 c8 00 00 00 	movq   $0x0,-0x38(%rbp)
	00 
	5f                   	pop    %rdi
	e8 c7 59 06 00       	call   ADDR <_Reraise>
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectStatement_Exec_D_RTSqlOperation+0x365>
	e9 3b 01 00 00       	jmp    ADDR <Sql_Client_TSqlDirectStatement_Exec_D_RTSqlOperation+0x4a5>
	4c 89 ff             	mov    %r15,%rdi
	48 8d 35 fd 40 08 00 	lea    0x840fd(%rip),%rsi        # ADDR <typeinfo_SysUtils_Exception>
	e8 0b 5b 06 00       	call   ADDR <_IsInstance>
	85 c0                	test   %eax,%eax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Client_TSqlDirectStatement_Exec_D_RTSqlOperation+0x386>
	e9 12 01 00 00       	jmp    ADDR <Sql_Client_TSqlDirectStatement_Exec_D_RTSqlOperation+0x498>
	48 8b 7d c8          	mov    -0x38(%rbp),%rdi
	e8 e2 c7 04 00       	call   ADDR <_ClassRelease>
	4c 89 7d c8          	mov    %r15,-0x38(%rbp)
	48 8d bd c0 f9 ff ff 	lea    -0x640(%rbp),%rdi
	e8 ee 41 06 00       	call   ADDR <_PushExcFrame>
	48 8d bd c0 f9 ff ff 	lea    -0x640(%rbp),%rdi
	e8 4d f3 03 00       	call   ADDR <_blaise_setjmp>
	85 c0                	test   %eax,%eax
	0f 85 a9 00 00 00    	jne    ADDR <Sql_Client_TSqlDirectStatement_Exec_D_RTSqlOperation+0x45c>
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectStatement_Exec_D_RTSqlOperation+0x3b8>
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 30          	add    $0x30,%rcx
	48 8b 01             	mov    (%rcx),%rax
	48 83 f8 00          	cmp    $0x0,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Client_TSqlDirectStatement_Exec_D_RTSqlOperation+0x3d2>
	e9 4d 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectStatement_Exec_D_RTSqlOperation+0x41f>
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	49 83 c2 30          	add    $0x30,%r10
	4d 8b 12             	mov    (%r10),%r10
	41 52                	push   %r10
	4c 89 d7             	mov    %r10,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 c6 de 04 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	41 5a                	pop    %r10
	4c 89 d0             	mov    %r10,%rax
	48 89 85 70 f9 ff ff 	mov    %rax,-0x690(%rbp)
	4c 89 d7             	mov    %r10,%rdi
	e8 7d 45 fd ff       	call   ADDR <Sql_Core_TSqlTxTracker_NoteCommandFailure>
	48 8b bd 70 f9 ff ff 	mov    -0x690(%rbp),%rdi
	e8 62 c7 04 00       	call   ADDR <_ClassRelease>
	48 c7 85 70 f9 ff ff 	movq   $0x0,-0x690(%rbp)
	00 00 00 00 
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectStatement_Exec_D_RTSqlOperation+0x41f>
	48 8b 45 c8          	mov    -0x38(%rbp),%rax
	48 85 c0             	test   %rax,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Client_TSqlDirectStatement_Exec_D_RTSqlOperation+0x431>
	e8 30 59 06 00       	call   ADDR <_CurrentException>
	48 c7 45 c8 00 00 00 	movq   $0x0,-0x38(%rbp)
	00 
	48 89 c7             	mov    %rax,%rdi
	e8 e6 58 06 00       	call   ADDR <_Reraise>
	e8 e2 41 06 00       	call   ADDR <_PopExcFrame>
	48 8b 7d c8          	mov    -0x38(%rbp),%rdi
	e8 22 c7 04 00       	call   ADDR <_ClassRelease>
	48 c7 45 c8 00 00 00 	movq   $0x0,-0x38(%rbp)
	00 
	e9 37 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectStatement_Exec_D_RTSqlOperation+0x493>
	e8 00 59 06 00       	call   ADDR <_CurrentException>
	50                   	push   %rax
	48 83 ec 08          	sub    $0x8,%rsp
	e8 bd 41 06 00       	call   ADDR <_PopExcFrame>
	48 83 c4 08          	add    $0x8,%rsp
	48 8b 7d c8          	mov    -0x38(%rbp),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 f5 c6 04 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	48 c7 45 c8 00 00 00 	movq   $0x0,-0x38(%rbp)
	00 
	5f                   	pop    %rdi
	e8 99 58 06 00       	call   ADDR <_Reraise>
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectStatement_Exec_D_RTSqlOperation+0x493>
	e9 0d 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectStatement_Exec_D_RTSqlOperation+0x4a5>
	4c 89 ff             	mov    %r15,%rdi
	e8 87 58 06 00       	call   ADDR <_Reraise>
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectStatement_Exec_D_RTSqlOperation+0x4a5>
	48 8b 7d c8          	mov    -0x38(%rbp),%rdi
	e8 c3 c6 04 00       	call   ADDR <_ClassRelease>
	48 8d 4d d0          	lea    -0x30(%rbp),%rcx
	48 8b 01             	mov    (%rcx),%rax
	48 8b 51 08          	mov    0x8(%rcx),%rdx
	4c 8b bd b8 f9 ff ff 	mov    -0x648(%rbp),%r15
	48 89 ec             	mov    %rbp,%rsp
	5d                   	pop    %rbp
	c3                   	ret
