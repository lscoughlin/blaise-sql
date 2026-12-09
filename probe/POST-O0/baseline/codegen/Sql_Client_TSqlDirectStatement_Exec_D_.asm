
/home/lscoughlin/sql-jobs/POST-O0/blaise-sql/target/probe-work/out/plain-release.bin:     file format elf64-x86-64


Disassembly of section .text:

ADDR <Sql_Client_TSqlDirectStatement_Exec_D_>:
	55                   	push   %rbp
	48 89 e5             	mov    %rsp,%rbp
	48 81 ec c0 06 00 00 	sub    $0x6c0,%rsp
	48 c7 85 80 f9 ff ff 	movq   $0x0,-0x680(%rbp)
	00 00 00 00 
	48 c7 85 78 f9 ff ff 	movq   $0x0,-0x688(%rbp)
	00 00 00 00 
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
	4c 89 bd c8 f9 ff ff 	mov    %r15,-0x638(%rbp)
	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
	31 c0                	xor    %eax,%eax
	48 89 45 e8          	mov    %rax,-0x18(%rbp)
	48 8d 7d d8          	lea    -0x28(%rbp),%rdi
	31 f6                	xor    %esi,%esi
	48 c7 c2 10 00 00 00 	mov    $0x10,%rdx
	e8 4f 6c 07 00       	call   ADDR <memset>
	48 c7 45 d0 00 00 00 	movq   $0x0,-0x30(%rbp)
	00 
	53                   	push   %rbx
	48 8d 5d d8          	lea    -0x28(%rbp),%rbx
	5b                   	pop    %rbx
	e8 19 a9 fb ff       	call   ADDR <Sql_Types_SqlNoDeadline>
	48 8d 4d d8          	lea    -0x28(%rbp),%rcx
	48 89 01             	mov    %rax,(%rcx)
	48 89 51 08          	mov    %rdx,0x8(%rcx)
	48 8d 05 83 e7 07 00 	lea    0x7e783(%rip),%rax        # ADDR <__s16+0x18>
	50                   	push   %rax
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	5e                   	pop    %rsi
	4c 89 d7             	mov    %r10,%rdi
	e8 d0 f9 ff ff       	call   ADDR <Sql_Client_TSqlDirectStatement_RequireTxUsable>
	48 8d bd d0 fd ff ff 	lea    -0x230(%rbp),%rdi
	e8 95 49 06 00       	call   ADDR <_PushExcFrame>
	48 8d bd d0 fd ff ff 	lea    -0x230(%rbp),%rdi
	e8 f4 fa 03 00       	call   ADDR <_blaise_setjmp>
	85 c0                	test   %eax,%eax
	0f 85 56 01 00 00    	jne    ADDR <Sql_Client_TSqlDirectStatement_Exec_D_+0x22f>
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectStatement_Exec_D_+0xde>
	41 56                	push   %r14
	48 83 ec 10          	sub    $0x10,%rsp
	49 89 e6             	mov    %rsp,%r14
	4c 89 f7             	mov    %r14,%rdi
	31 f6                	xor    %esi,%esi
	48 c7 c2 10 00 00 00 	mov    $0x10,%rdx
	48 83 ec 08          	sub    $0x8,%rsp
	e8 d9 6b 07 00       	call   ADDR <memset>
	48 83 c4 08          	add    $0x8,%rsp
	48 83 ec 20          	sub    $0x20,%rsp
	48 8d 04 24          	lea    (%rsp),%rax
	50                   	push   %rax
	48 8b 3c 24          	mov    (%rsp),%rdi
	31 f6                	xor    %esi,%esi
	48 c7 c2 20 00 00 00 	mov    $0x20,%rdx
	e8 ba 6b 07 00       	call   ADDR <memset>
	48 8b 45 f8          	mov    -0x8(%rbp),%rax
	48 89 c6             	mov    %rax,%rsi
	48 8b 3c 24          	mov    (%rsp),%rdi
	e8 07 ac fe ff       	call   ADDR <Sql_Client_TSqlPreparedStatement_Snapshot>
	48 83 c4 08          	add    $0x8,%rsp
	48 8d 04 24          	lea    (%rsp),%rax
	48 83 ec 08          	sub    $0x8,%rsp
	50                   	push   %rax
	48 8b 04 24          	mov    (%rsp),%rax
	50                   	push   %rax
	48 8d 45 d8          	lea    -0x28(%rbp),%rax
	50                   	push   %rax
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 28          	add    $0x28,%rcx
	48 8b 01             	mov    (%rcx),%rax
	50                   	push   %rax
	48 89 c7             	mov    %rax,%rdi
	e8 28 e6 04 00       	call   ADDR <_ClassAddRef>
	58                   	pop    %rax
	48 89 85 80 f9 ff ff 	mov    %rax,-0x680(%rbp)
	48 89 c7             	mov    %rax,%rdi
	5a                   	pop    %rdx
	5e                   	pop    %rsi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 1a de ff ff       	call   ADDR <Sql_Client_TSqlDirectConnection_ExecSnapshot>
	48 83 c4 08          	add    $0x8,%rsp
	48 83 ec 28          	sub    $0x28,%rsp
	48 89 04 24          	mov    %rax,(%rsp)
	48 89 54 24 08       	mov    %rdx,0x8(%rsp)
	48 89 5c 24 10       	mov    %rbx,0x10(%rsp)
	f2 0f 11 44 24 18    	movsd  %xmm0,0x18(%rsp)
	f2 0f 11 4c 24 20    	movsd  %xmm1,0x20(%rsp)
	48 8b 5c 24 28       	mov    0x28(%rsp),%rbx
	48 8b 3b             	mov    (%rbx),%rdi
	e8 13 d1 04 00       	call   ADDR <_StringRelease>
	48 c7 03 00 00 00 00 	movq   $0x0,(%rbx)
	48 8b 7b 10          	mov    0x10(%rbx),%rdi
	e8 4b d4 04 00       	call   ADDR <_DynArrayRelease>
	48 c7 43 10 00 00 00 	movq   $0x0,0x10(%rbx)
	00 
	48 8b 7b 18          	mov    0x18(%rbx),%rdi
	e8 82 ce 04 00       	call   ADDR <_ClassRelease>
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
	48 8d 5d e8          	lea    -0x18(%rbp),%rbx
	48 89 df             	mov    %rbx,%rdi
	4c 89 f6             	mov    %r14,%rsi
	48 c7 c2 10 00 00 00 	mov    $0x10,%rdx
	e8 a1 68 07 00       	call   ADDR <memcpy>
	5b                   	pop    %rbx
	48 83 c4 10          	add    $0x10,%rsp
	41 5e                	pop    %r14
	48 8b bd 80 f9 ff ff 	mov    -0x680(%rbp),%rdi
	e8 24 ce 04 00       	call   ADDR <_ClassRelease>
	48 c7 85 80 f9 ff ff 	movq   $0x0,-0x680(%rbp)
	00 00 00 00 
	e8 cb 48 06 00       	call   ADDR <_PopExcFrame>
	e9 7e 02 00 00       	jmp    ADDR <Sql_Client_TSqlDirectStatement_Exec_D_+0x4ad>
	e8 fa 5f 06 00       	call   ADDR <_CurrentException>
	50                   	push   %rax
	48 83 ec 08          	sub    $0x8,%rsp
	e8 b7 48 06 00       	call   ADDR <_PopExcFrame>
	48 83 c4 08          	add    $0x8,%rsp
	41 5f                	pop    %r15
	4c 89 ff             	mov    %r15,%rdi
	48 8d 35 78 84 08 00 	lea    0x88478(%rip),%rsi        # ADDR <typeinfo_async_fibers_EFiberCancelled>
	e8 fe 60 06 00       	call   ADDR <_IsInstance>
	85 c0                	test   %eax,%eax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Client_TSqlDirectStatement_Exec_D_+0x260>
	e9 12 01 00 00       	jmp    ADDR <Sql_Client_TSqlDirectStatement_Exec_D_+0x372>
	48 8b 7d d0          	mov    -0x30(%rbp),%rdi
	e8 d5 cd 04 00       	call   ADDR <_ClassRelease>
	4c 89 7d d0          	mov    %r15,-0x30(%rbp)
	48 8d bd d0 fb ff ff 	lea    -0x430(%rbp),%rdi
	e8 e1 47 06 00       	call   ADDR <_PushExcFrame>
	48 8d bd d0 fb ff ff 	lea    -0x430(%rbp),%rdi
	e8 40 f9 03 00       	call   ADDR <_blaise_setjmp>
	85 c0                	test   %eax,%eax
	0f 85 a9 00 00 00    	jne    ADDR <Sql_Client_TSqlDirectStatement_Exec_D_+0x336>
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectStatement_Exec_D_+0x292>
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 30          	add    $0x30,%rcx
	48 8b 01             	mov    (%rcx),%rax
	48 83 f8 00          	cmp    $0x0,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Client_TSqlDirectStatement_Exec_D_+0x2ac>
	e9 4d 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectStatement_Exec_D_+0x2f9>
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	49 83 c2 30          	add    $0x30,%r10
	4d 8b 12             	mov    (%r10),%r10
	41 52                	push   %r10
	4c 89 d7             	mov    %r10,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 b9 e4 04 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	41 5a                	pop    %r10
	4c 89 d0             	mov    %r10,%rax
	48 89 85 80 f9 ff ff 	mov    %rax,-0x680(%rbp)
	4c 89 d7             	mov    %r10,%rdi
	e8 70 4b fd ff       	call   ADDR <Sql_Core_TSqlTxTracker_NoteCommandFailure>
	48 8b bd 80 f9 ff ff 	mov    -0x680(%rbp),%rdi
	e8 55 cd 04 00       	call   ADDR <_ClassRelease>
	48 c7 85 80 f9 ff ff 	movq   $0x0,-0x680(%rbp)
	00 00 00 00 
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectStatement_Exec_D_+0x2f9>
	48 8b 45 d0          	mov    -0x30(%rbp),%rax
	48 85 c0             	test   %rax,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Client_TSqlDirectStatement_Exec_D_+0x30b>
	e8 23 5f 06 00       	call   ADDR <_CurrentException>
	48 c7 45 d0 00 00 00 	movq   $0x0,-0x30(%rbp)
	00 
	48 89 c7             	mov    %rax,%rdi
	e8 d9 5e 06 00       	call   ADDR <_Reraise>
	e8 d5 47 06 00       	call   ADDR <_PopExcFrame>
	48 8b 7d d0          	mov    -0x30(%rbp),%rdi
	e8 15 cd 04 00       	call   ADDR <_ClassRelease>
	48 c7 45 d0 00 00 00 	movq   $0x0,-0x30(%rbp)
	00 
	e9 37 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectStatement_Exec_D_+0x36d>
	e8 f3 5e 06 00       	call   ADDR <_CurrentException>
	50                   	push   %rax
	48 83 ec 08          	sub    $0x8,%rsp
	e8 b0 47 06 00       	call   ADDR <_PopExcFrame>
	48 83 c4 08          	add    $0x8,%rsp
	48 8b 7d d0          	mov    -0x30(%rbp),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 e8 cc 04 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	48 c7 45 d0 00 00 00 	movq   $0x0,-0x30(%rbp)
	00 
	5f                   	pop    %rdi
	e8 8c 5e 06 00       	call   ADDR <_Reraise>
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectStatement_Exec_D_+0x36d>
	e9 3b 01 00 00       	jmp    ADDR <Sql_Client_TSqlDirectStatement_Exec_D_+0x4ad>
	4c 89 ff             	mov    %r15,%rdi
	48 8d 35 c2 45 08 00 	lea    0x845c2(%rip),%rsi        # ADDR <typeinfo_SysUtils_Exception>
	e8 d0 5f 06 00       	call   ADDR <_IsInstance>
	85 c0                	test   %eax,%eax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Client_TSqlDirectStatement_Exec_D_+0x38e>
	e9 12 01 00 00       	jmp    ADDR <Sql_Client_TSqlDirectStatement_Exec_D_+0x4a0>
	48 8b 7d d0          	mov    -0x30(%rbp),%rdi
	e8 a7 cc 04 00       	call   ADDR <_ClassRelease>
	4c 89 7d d0          	mov    %r15,-0x30(%rbp)
	48 8d bd d0 f9 ff ff 	lea    -0x630(%rbp),%rdi
	e8 b3 46 06 00       	call   ADDR <_PushExcFrame>
	48 8d bd d0 f9 ff ff 	lea    -0x630(%rbp),%rdi
	e8 12 f8 03 00       	call   ADDR <_blaise_setjmp>
	85 c0                	test   %eax,%eax
	0f 85 a9 00 00 00    	jne    ADDR <Sql_Client_TSqlDirectStatement_Exec_D_+0x464>
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectStatement_Exec_D_+0x3c0>
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 30          	add    $0x30,%rcx
	48 8b 01             	mov    (%rcx),%rax
	48 83 f8 00          	cmp    $0x0,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Client_TSqlDirectStatement_Exec_D_+0x3da>
	e9 4d 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectStatement_Exec_D_+0x427>
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	49 83 c2 30          	add    $0x30,%r10
	4d 8b 12             	mov    (%r10),%r10
	41 52                	push   %r10
	4c 89 d7             	mov    %r10,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 8b e3 04 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	41 5a                	pop    %r10
	4c 89 d0             	mov    %r10,%rax
	48 89 85 80 f9 ff ff 	mov    %rax,-0x680(%rbp)
	4c 89 d7             	mov    %r10,%rdi
	e8 42 4a fd ff       	call   ADDR <Sql_Core_TSqlTxTracker_NoteCommandFailure>
	48 8b bd 80 f9 ff ff 	mov    -0x680(%rbp),%rdi
	e8 27 cc 04 00       	call   ADDR <_ClassRelease>
	48 c7 85 80 f9 ff ff 	movq   $0x0,-0x680(%rbp)
	00 00 00 00 
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectStatement_Exec_D_+0x427>
	48 8b 45 d0          	mov    -0x30(%rbp),%rax
	48 85 c0             	test   %rax,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Client_TSqlDirectStatement_Exec_D_+0x439>
	e8 f5 5d 06 00       	call   ADDR <_CurrentException>
	48 c7 45 d0 00 00 00 	movq   $0x0,-0x30(%rbp)
	00 
	48 89 c7             	mov    %rax,%rdi
	e8 ab 5d 06 00       	call   ADDR <_Reraise>
	e8 a7 46 06 00       	call   ADDR <_PopExcFrame>
	48 8b 7d d0          	mov    -0x30(%rbp),%rdi
	e8 e7 cb 04 00       	call   ADDR <_ClassRelease>
	48 c7 45 d0 00 00 00 	movq   $0x0,-0x30(%rbp)
	00 
	e9 37 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectStatement_Exec_D_+0x49b>
	e8 c5 5d 06 00       	call   ADDR <_CurrentException>
	50                   	push   %rax
	48 83 ec 08          	sub    $0x8,%rsp
	e8 82 46 06 00       	call   ADDR <_PopExcFrame>
	48 83 c4 08          	add    $0x8,%rsp
	48 8b 7d d0          	mov    -0x30(%rbp),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 ba cb 04 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	48 c7 45 d0 00 00 00 	movq   $0x0,-0x30(%rbp)
	00 
	5f                   	pop    %rdi
	e8 5e 5d 06 00       	call   ADDR <_Reraise>
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectStatement_Exec_D_+0x49b>
	e9 0d 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectStatement_Exec_D_+0x4ad>
	4c 89 ff             	mov    %r15,%rdi
	e8 4c 5d 06 00       	call   ADDR <_Reraise>
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectStatement_Exec_D_+0x4ad>
	48 8b 7d d0          	mov    -0x30(%rbp),%rdi
	e8 88 cb 04 00       	call   ADDR <_ClassRelease>
	48 8d 4d e8          	lea    -0x18(%rbp),%rcx
	48 8b 01             	mov    (%rcx),%rax
	48 8b 51 08          	mov    0x8(%rcx),%rdx
	4c 8b bd c8 f9 ff ff 	mov    -0x638(%rbp),%r15
	48 89 ec             	mov    %rbp,%rsp
	5d                   	pop    %rbp
	c3                   	ret
