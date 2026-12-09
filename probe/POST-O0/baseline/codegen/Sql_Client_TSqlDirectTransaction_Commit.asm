
/home/lscoughlin/sql-jobs/POST-O0/blaise-sql/target/probe-work/out/plain-release.bin:     file format elf64-x86-64


Disassembly of section .text:

ADDR <Sql_Client_TSqlDirectTransaction_Commit>:
	55                   	push   %rbp
	48 89 e5             	mov    %rsp,%rbp
	48 81 ec c0 08 00 00 	sub    $0x8c0,%rsp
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
	48 c7 85 50 f7 ff ff 	movq   $0x0,-0x8b0(%rbp)
	00 00 00 00 
	48 c7 85 48 f7 ff ff 	movq   $0x0,-0x8b8(%rbp)
	00 00 00 00 
	4c 89 bd c8 f7 ff ff 	mov    %r15,-0x838(%rbp)
	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
	48 89 75 f0          	mov    %rsi,-0x10(%rbp)
	48 8b 75 f0          	mov    -0x10(%rbp),%rsi
	48 8d 7d e0          	lea    -0x20(%rbp),%rdi
	48 c7 c2 10 00 00 00 	mov    $0x10,%rdx
	e8 9d 33 07 00       	call   ADDR <memcpy>
	48 8d 45 e0          	lea    -0x20(%rbp),%rax
	48 89 45 f0          	mov    %rax,-0x10(%rbp)
	48 c7 45 d8 00 00 00 	movq   $0x0,-0x28(%rbp)
	00 
	48 8d 05 b4 b2 07 00 	lea    0x7b2b4(%rip),%rax        # ADDR <__s25+0x18>
	50                   	push   %rax
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	5e                   	pop    %rsi
	4c 89 d7             	mov    %r10,%rdi
	e8 50 df ff ff       	call   ADDR <Sql_Client_TSqlDirectTransaction_CheckParent>
	48 8d 05 9f b2 07 00 	lea    0x7b29f(%rip),%rax        # ADDR <__s25+0x18>
	50                   	push   %rax
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	49 83 c2 20          	add    $0x20,%r10
	4d 8b 12             	mov    (%r10),%r10
	41 52                	push   %r10
	4c 89 d7             	mov    %r10,%rdi
	e8 31 b0 04 00       	call   ADDR <_ClassAddRef>
	41 5a                	pop    %r10
	4c 89 d0             	mov    %r10,%rax
	48 89 85 80 f7 ff ff 	mov    %rax,-0x880(%rbp)
	5e                   	pop    %rsi
	4c 89 d7             	mov    %r10,%rdi
	e8 66 15 fd ff       	call   ADDR <Sql_Core_TSqlTxTracker_CheckCommitAllowed>
	48 8b bd 80 f7 ff ff 	mov    -0x880(%rbp),%rdi
	e8 d0 98 04 00       	call   ADDR <_ClassRelease>
	48 c7 85 80 f7 ff ff 	movq   $0x0,-0x880(%rbp)
	00 00 00 00 
	48 8d 05 56 b2 07 00 	lea    0x7b256(%rip),%rax        # ADDR <__s25+0x18>
	50                   	push   %rax
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	49 83 c2 08          	add    $0x8,%r10
	4d 8b 12             	mov    (%r10),%r10
	41 52                	push   %r10
	4c 89 d7             	mov    %r10,%rdi
	e8 e8 af 04 00       	call   ADDR <_ClassAddRef>
	41 5a                	pop    %r10
	4c 89 d0             	mov    %r10,%rax
	48 89 85 80 f7 ff ff 	mov    %rax,-0x880(%rbp)
	5e                   	pop    %rsi
	4c 89 d7             	mov    %r10,%rdi
	e8 dc 9d ff ff       	call   ADDR <Sql_Client_TSqlDirectConnection_RequireOpen>
	48 8b bd 80 f7 ff ff 	mov    -0x880(%rbp),%rdi
	e8 87 98 04 00       	call   ADDR <_ClassRelease>
	48 c7 85 80 f7 ff ff 	movq   $0x0,-0x880(%rbp)
	00 00 00 00 
	48 8d 05 0d b2 07 00 	lea    0x7b20d(%rip),%rax        # ADDR <__s25+0x18>
	50                   	push   %rax
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	49 83 c2 08          	add    $0x8,%r10
	4d 8b 12             	mov    (%r10),%r10
	41 52                	push   %r10
	4c 89 d7             	mov    %r10,%rdi
	e8 9f af 04 00       	call   ADDR <_ClassAddRef>
	41 5a                	pop    %r10
	4c 89 d0             	mov    %r10,%rax
	48 89 85 80 f7 ff ff 	mov    %rax,-0x880(%rbp)
	5e                   	pop    %rsi
	4c 89 d7             	mov    %r10,%rdi
	e8 93 9e ff ff       	call   ADDR <Sql_Client_TSqlDirectConnection_RequireIdle>
	48 8b bd 80 f7 ff ff 	mov    -0x880(%rbp),%rdi
	e8 3e 98 04 00       	call   ADDR <_ClassRelease>
	48 c7 85 80 f7 ff ff 	movq   $0x0,-0x880(%rbp)
	00 00 00 00 
	48 8d bd d0 fd ff ff 	lea    -0x230(%rbp),%rdi
	e8 43 12 06 00       	call   ADDR <_PushExcFrame>
	48 8d bd d0 fd ff ff 	lea    -0x230(%rbp),%rdi
	e8 a2 c3 03 00       	call   ADDR <_blaise_setjmp>
	85 c0                	test   %eax,%eax
	0f 85 66 00 00 00    	jne    ADDR <Sql_Client_TSqlDirectTransaction_Commit+0x20c>
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectTransaction_Commit+0x1ab>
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
	e8 27 af 04 00       	call   ADDR <_ClassAddRef>
	41 5a                	pop    %r10
	4c 89 d0             	mov    %r10,%rax
	48 89 85 80 f7 ff ff 	mov    %rax,-0x880(%rbp)
	5e                   	pop    %rsi
	4c 89 d7             	mov    %r10,%rdi
	48 8b 07             	mov    (%rdi),%rax
	48 8b 40 60          	mov    0x60(%rax),%rax
	ff d0                	call   *%rax
	48 8b bd 80 f7 ff ff 	mov    -0x880(%rbp),%rdi
	e8 c2 97 04 00       	call   ADDR <_ClassRelease>
	48 c7 85 80 f7 ff ff 	movq   $0x0,-0x880(%rbp)
	00 00 00 00 
	e8 69 12 06 00       	call   ADDR <_PopExcFrame>
	e9 62 04 00 00       	jmp    ADDR <Sql_Client_TSqlDirectTransaction_Commit+0x66e>
	e8 98 29 06 00       	call   ADDR <_CurrentException>
	50                   	push   %rax
	48 83 ec 08          	sub    $0x8,%rsp
	e8 55 12 06 00       	call   ADDR <_PopExcFrame>
	48 83 c4 08          	add    $0x8,%rsp
	41 5f                	pop    %r15
	4c 89 ff             	mov    %r15,%rdi
	48 8d 35 36 3e 08 00 	lea    0x83e36(%rip),%rsi        # ADDR <typeinfo_Sql_Types_ESqlUnknownOutcomeError>
	e8 9c 2a 06 00       	call   ADDR <_IsInstance>
	85 c0                	test   %eax,%eax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Client_TSqlDirectTransaction_Commit+0x23d>
	e9 ff 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectTransaction_Commit+0x33c>
	48 8b 7d d8          	mov    -0x28(%rbp),%rdi
	e8 73 97 04 00       	call   ADDR <_ClassRelease>
	4c 89 7d d8          	mov    %r15,-0x28(%rbp)
	48 8d bd d0 fb ff ff 	lea    -0x430(%rbp),%rdi
	e8 7f 11 06 00       	call   ADDR <_PushExcFrame>
	48 8d bd d0 fb ff ff 	lea    -0x430(%rbp),%rdi
	e8 de c2 03 00       	call   ADDR <_blaise_setjmp>
	85 c0                	test   %eax,%eax
	0f 85 96 00 00 00    	jne    ADDR <Sql_Client_TSqlDirectTransaction_Commit+0x300>
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectTransaction_Commit+0x26f>
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	49 83 c2 20          	add    $0x20,%r10
	4d 8b 12             	mov    (%r10),%r10
	41 52                	push   %r10
	4c 89 d7             	mov    %r10,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 71 ae 04 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	41 5a                	pop    %r10
	4c 89 d0             	mov    %r10,%rax
	48 89 85 80 f7 ff ff 	mov    %rax,-0x880(%rbp)
	4c 89 d7             	mov    %r10,%rdi
	e8 b1 15 fd ff       	call   ADDR <Sql_Core_TSqlTxTracker_MarkUnknown>
	48 8b bd 80 f7 ff ff 	mov    -0x880(%rbp),%rdi
	e8 0d 97 04 00       	call   ADDR <_ClassRelease>
	48 c7 85 80 f7 ff ff 	movq   $0x0,-0x880(%rbp)
	00 00 00 00 
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	4c 89 d7             	mov    %r10,%rdi
	e8 78 e0 ff ff       	call   ADDR <Sql_Client_TSqlDirectTransaction_PoisonParentOnUnknown>
	48 8b 45 d8          	mov    -0x28(%rbp),%rax
	48 85 c0             	test   %rax,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Client_TSqlDirectTransaction_Commit+0x2d5>
	e8 d4 28 06 00       	call   ADDR <_CurrentException>
	48 c7 45 d8 00 00 00 	movq   $0x0,-0x28(%rbp)
	00 
	48 89 c7             	mov    %rax,%rdi
	e8 8a 28 06 00       	call   ADDR <_Reraise>
	e8 86 11 06 00       	call   ADDR <_PopExcFrame>
	48 8b 7d d8          	mov    -0x28(%rbp),%rdi
	e8 c6 96 04 00       	call   ADDR <_ClassRelease>
	48 c7 45 d8 00 00 00 	movq   $0x0,-0x28(%rbp)
	00 
	e9 37 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectTransaction_Commit+0x337>
	e8 a4 28 06 00       	call   ADDR <_CurrentException>
	50                   	push   %rax
	48 83 ec 08          	sub    $0x8,%rsp
	e8 61 11 06 00       	call   ADDR <_PopExcFrame>
	48 83 c4 08          	add    $0x8,%rsp
	48 8b 7d d8          	mov    -0x28(%rbp),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 99 96 04 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	48 c7 45 d8 00 00 00 	movq   $0x0,-0x28(%rbp)
	00 
	5f                   	pop    %rdi
	e8 3d 28 06 00       	call   ADDR <_Reraise>
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectTransaction_Commit+0x337>
	e9 32 03 00 00       	jmp    ADDR <Sql_Client_TSqlDirectTransaction_Commit+0x66e>
	4c 89 ff             	mov    %r15,%rdi
	48 8d 35 fb 4c 08 00 	lea    0x84cfb(%rip),%rsi        # ADDR <typeinfo_async_fibers_EFiberCancelled>
	e8 81 29 06 00       	call   ADDR <_IsInstance>
	85 c0                	test   %eax,%eax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Client_TSqlDirectTransaction_Commit+0x358>
	e9 fa 01 00 00       	jmp    ADDR <Sql_Client_TSqlDirectTransaction_Commit+0x552>
	48 8b 7d d8          	mov    -0x28(%rbp),%rdi
	e8 58 96 04 00       	call   ADDR <_ClassRelease>
	4c 89 7d d8          	mov    %r15,-0x28(%rbp)
	48 8d bd d0 f9 ff ff 	lea    -0x630(%rbp),%rdi
	e8 64 10 06 00       	call   ADDR <_PushExcFrame>
	48 8d bd d0 f9 ff ff 	lea    -0x630(%rbp),%rdi
	e8 c3 c1 03 00       	call   ADDR <_blaise_setjmp>
	85 c0                	test   %eax,%eax
	0f 85 91 01 00 00    	jne    ADDR <Sql_Client_TSqlDirectTransaction_Commit+0x516>
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectTransaction_Commit+0x38a>
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 08          	add    $0x8,%rcx
	48 8b 01             	mov    (%rcx),%rax
	48 83 f8 00          	cmp    $0x0,%rax
	0f 95 c0             	setne  %al
	0f b6 c0             	movzbl %al,%eax
	85 c0                	test   %eax,%eax
	0f 84 19 00 00 00    	je     ADDR <Sql_Client_TSqlDirectTransaction_Commit+0x3c0>
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 08          	add    $0x8,%rcx
	48 8b 09             	mov    (%rcx),%rcx
	48 8b 41 10          	mov    0x10(%rcx),%rax
	48 83 f8 00          	cmp    $0x0,%rax
	0f 95 c0             	setne  %al
	0f b6 c0             	movzbl %al,%eax
	85 c0                	test   %eax,%eax
	0f 84 3c 00 00 00    	je     ADDR <Sql_Client_TSqlDirectTransaction_Commit+0x404>
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 08          	add    $0x8,%rcx
	48 8b 09             	mov    (%rcx),%rcx
	48 8b 41 10          	mov    0x10(%rcx),%rax
	49 89 c2             	mov    %rax,%r10
	41 52                	push   %r10
	4c 89 d7             	mov    %r10,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 11 ad 04 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	41 5a                	pop    %r10
	4c 89 d0             	mov    %r10,%rax
	48 89 85 80 f7 ff ff 	mov    %rax,-0x880(%rbp)
	4c 89 d7             	mov    %r10,%rdi
	48 8b 07             	mov    (%rdi),%rax
	48 8b 40 70          	mov    0x70(%rax),%rax
	ff d0                	call   *%rax
	50                   	push   %rax
	48 8b bd 80 f7 ff ff 	mov    -0x880(%rbp),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 a4 95 04 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	48 c7 85 80 f7 ff ff 	movq   $0x0,-0x880(%rbp)
	00 00 00 00 
	58                   	pop    %rax
	48 85 c0             	test   %rax,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Client_TSqlDirectTransaction_Commit+0x433>
	e9 59 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectTransaction_Commit+0x48c>
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	49 83 c2 20          	add    $0x20,%r10
	4d 8b 12             	mov    (%r10),%r10
	41 52                	push   %r10
	4c 89 d7             	mov    %r10,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 ad ac 04 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	41 5a                	pop    %r10
	4c 89 d0             	mov    %r10,%rax
	48 89 85 80 f7 ff ff 	mov    %rax,-0x880(%rbp)
	4c 89 d7             	mov    %r10,%rdi
	e8 ed 13 fd ff       	call   ADDR <Sql_Core_TSqlTxTracker_MarkUnknown>
	48 8b bd 80 f7 ff ff 	mov    -0x880(%rbp),%rdi
	e8 49 95 04 00       	call   ADDR <_ClassRelease>
	48 c7 85 80 f7 ff ff 	movq   $0x0,-0x880(%rbp)
	00 00 00 00 
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	4c 89 d7             	mov    %r10,%rdi
	e8 b4 de ff ff       	call   ADDR <Sql_Client_TSqlDirectTransaction_PoisonParentOnUnknown>
	e9 4d 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectTransaction_Commit+0x4d9>
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	49 83 c2 20          	add    $0x20,%r10
	4d 8b 12             	mov    (%r10),%r10
	41 52                	push   %r10
	4c 89 d7             	mov    %r10,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 54 ac 04 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	41 5a                	pop    %r10
	4c 89 d0             	mov    %r10,%rax
	48 89 85 80 f7 ff ff 	mov    %rax,-0x880(%rbp)
	4c 89 d7             	mov    %r10,%rdi
	e8 0b 13 fd ff       	call   ADDR <Sql_Core_TSqlTxTracker_NoteCommandFailure>
	48 8b bd 80 f7 ff ff 	mov    -0x880(%rbp),%rdi
	e8 f0 94 04 00       	call   ADDR <_ClassRelease>
	48 c7 85 80 f7 ff ff 	movq   $0x0,-0x880(%rbp)
	00 00 00 00 
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectTransaction_Commit+0x4d9>
	48 8b 45 d8          	mov    -0x28(%rbp),%rax
	48 85 c0             	test   %rax,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Client_TSqlDirectTransaction_Commit+0x4eb>
	e8 be 26 06 00       	call   ADDR <_CurrentException>
	48 c7 45 d8 00 00 00 	movq   $0x0,-0x28(%rbp)
	00 
	48 89 c7             	mov    %rax,%rdi
	e8 74 26 06 00       	call   ADDR <_Reraise>
	e8 70 0f 06 00       	call   ADDR <_PopExcFrame>
	48 8b 7d d8          	mov    -0x28(%rbp),%rdi
	e8 b0 94 04 00       	call   ADDR <_ClassRelease>
	48 c7 45 d8 00 00 00 	movq   $0x0,-0x28(%rbp)
	00 
	e9 37 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectTransaction_Commit+0x54d>
	e8 8e 26 06 00       	call   ADDR <_CurrentException>
	50                   	push   %rax
	48 83 ec 08          	sub    $0x8,%rsp
	e8 4b 0f 06 00       	call   ADDR <_PopExcFrame>
	48 83 c4 08          	add    $0x8,%rsp
	48 8b 7d d8          	mov    -0x28(%rbp),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 83 94 04 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	48 c7 45 d8 00 00 00 	movq   $0x0,-0x28(%rbp)
	00 
	5f                   	pop    %rdi
	e8 27 26 06 00       	call   ADDR <_Reraise>
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectTransaction_Commit+0x54d>
	e9 1c 01 00 00       	jmp    ADDR <Sql_Client_TSqlDirectTransaction_Commit+0x66e>
	4c 89 ff             	mov    %r15,%rdi
	48 8d 35 5d 0d 08 00 	lea    0x80d5d(%rip),%rsi        # ADDR <typeinfo_SysUtils_Exception>
	e8 6b 27 06 00       	call   ADDR <_IsInstance>
	85 c0                	test   %eax,%eax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Client_TSqlDirectTransaction_Commit+0x56e>
	e9 f3 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectTransaction_Commit+0x661>
	48 8b 7d d8          	mov    -0x28(%rbp),%rdi
	e8 42 94 04 00       	call   ADDR <_ClassRelease>
	4c 89 7d d8          	mov    %r15,-0x28(%rbp)
	48 8d bd d0 f7 ff ff 	lea    -0x830(%rbp),%rdi
	e8 4e 0e 06 00       	call   ADDR <_PushExcFrame>
	48 8d bd d0 f7 ff ff 	lea    -0x830(%rbp),%rdi
	e8 ad bf 03 00       	call   ADDR <_blaise_setjmp>
	85 c0                	test   %eax,%eax
	0f 85 8a 00 00 00    	jne    ADDR <Sql_Client_TSqlDirectTransaction_Commit+0x625>
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectTransaction_Commit+0x5a0>
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	49 83 c2 20          	add    $0x20,%r10
	4d 8b 12             	mov    (%r10),%r10
	41 52                	push   %r10
	4c 89 d7             	mov    %r10,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 40 ab 04 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	41 5a                	pop    %r10
	4c 89 d0             	mov    %r10,%rax
	48 89 85 80 f7 ff ff 	mov    %rax,-0x880(%rbp)
	4c 89 d7             	mov    %r10,%rdi
	e8 f7 11 fd ff       	call   ADDR <Sql_Core_TSqlTxTracker_NoteCommandFailure>
	48 8b bd 80 f7 ff ff 	mov    -0x880(%rbp),%rdi
	e8 dc 93 04 00       	call   ADDR <_ClassRelease>
	48 c7 85 80 f7 ff ff 	movq   $0x0,-0x880(%rbp)
	00 00 00 00 
	48 8b 45 d8          	mov    -0x28(%rbp),%rax
	48 85 c0             	test   %rax,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Client_TSqlDirectTransaction_Commit+0x5fa>
	e8 af 25 06 00       	call   ADDR <_CurrentException>
	48 c7 45 d8 00 00 00 	movq   $0x0,-0x28(%rbp)
	00 
	48 89 c7             	mov    %rax,%rdi
	e8 65 25 06 00       	call   ADDR <_Reraise>
	e8 61 0e 06 00       	call   ADDR <_PopExcFrame>
	48 8b 7d d8          	mov    -0x28(%rbp),%rdi
	e8 a1 93 04 00       	call   ADDR <_ClassRelease>
	48 c7 45 d8 00 00 00 	movq   $0x0,-0x28(%rbp)
	00 
	e9 37 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectTransaction_Commit+0x65c>
	e8 7f 25 06 00       	call   ADDR <_CurrentException>
	50                   	push   %rax
	48 83 ec 08          	sub    $0x8,%rsp
	e8 3c 0e 06 00       	call   ADDR <_PopExcFrame>
	48 83 c4 08          	add    $0x8,%rsp
	48 8b 7d d8          	mov    -0x28(%rbp),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 74 93 04 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	48 c7 45 d8 00 00 00 	movq   $0x0,-0x28(%rbp)
	00 
	5f                   	pop    %rdi
	e8 18 25 06 00       	call   ADDR <_Reraise>
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectTransaction_Commit+0x65c>
	e9 0d 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectTransaction_Commit+0x66e>
	4c 89 ff             	mov    %r15,%rdi
	e8 06 25 06 00       	call   ADDR <_Reraise>
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectTransaction_Commit+0x66e>
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	49 83 c2 20          	add    $0x20,%r10
	4d 8b 12             	mov    (%r10),%r10
	41 52                	push   %r10
	4c 89 d7             	mov    %r10,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 72 aa 04 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	41 5a                	pop    %r10
	4c 89 d0             	mov    %r10,%rax
	48 89 85 80 f7 ff ff 	mov    %rax,-0x880(%rbp)
	4c 89 d7             	mov    %r10,%rdi
	e8 6a 11 fd ff       	call   ADDR <Sql_Core_TSqlTxTracker_MarkCommitted>
	48 8b bd 80 f7 ff ff 	mov    -0x880(%rbp),%rdi
	e8 0e 93 04 00       	call   ADDR <_ClassRelease>
	48 c7 85 80 f7 ff ff 	movq   $0x0,-0x880(%rbp)
	00 00 00 00 
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	4c 89 d7             	mov    %r10,%rdi
	e8 27 db ff ff       	call   ADDR <Sql_Client_TSqlDirectTransaction_DetachFromParent>
	48 8b 7d d8          	mov    -0x28(%rbp),%rdi
	e8 ee 92 04 00       	call   ADDR <_ClassRelease>
	4c 8b bd c8 f7 ff ff 	mov    -0x838(%rbp),%r15
	48 89 ec             	mov    %rbp,%rsp
	5d                   	pop    %rbp
	c3                   	ret
