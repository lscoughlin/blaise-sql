
/home/lscoughlin/sql-jobs/POST-O0/blaise-sql/target/probe-work/out/plain-release.bin:     file format elf64-x86-64


Disassembly of section .text:

ADDR <Sql_Client_TSqlDirectConnection_WrapCursor>:
	55                   	push   %rbp
	48 89 e5             	mov    %rsp,%rbp
	48 81 ec 30 09 00 00 	sub    $0x930,%rsp
	4c 89 bd a0 f7 ff ff 	mov    %r15,-0x860(%rbp)
	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
	48 89 75 f0          	mov    %rsi,-0x10(%rbp)
	48 89 55 e8          	mov    %rdx,-0x18(%rbp)
	48 8b 75 e8          	mov    -0x18(%rbp),%rsi
	48 8d 7d d8          	lea    -0x28(%rbp),%rdi
	48 c7 c2 10 00 00 00 	mov    $0x10,%rdx
	e8 65 8f 07 00       	call   ADDR <memcpy>
	48 8d 45 d8          	lea    -0x28(%rbp),%rax
	48 89 45 e8          	mov    %rax,-0x18(%rbp)
	31 c0                	xor    %eax,%eax
	48 89 45 d0          	mov    %rax,-0x30(%rbp)
	48 c7 45 c8 00 00 00 	movq   $0x0,-0x38(%rbp)
	00 
	48 c7 45 c0 00 00 00 	movq   $0x0,-0x40(%rbp)
	00 
	48 c7 45 b8 00 00 00 	movq   $0x0,-0x48(%rbp)
	00 
	48 c7 45 b0 00 00 00 	movq   $0x0,-0x50(%rbp)
	00 
	48 8b 7d f0          	mov    -0x10(%rbp),%rdi
	e8 04 0c 05 00       	call   ADDR <_ClassAddRef>
	4c 8b 55 f0          	mov    -0x10(%rbp),%r10
	4c 89 d7             	mov    %r10,%rdi
	48 8b 07             	mov    (%rdi),%rax
	48 8b 40 20          	mov    0x20(%rax),%rax
	ff d0                	call   *%rax
	48 89 c6             	mov    %rax,%rsi
	48 8b 7d c8          	mov    -0x38(%rbp),%rdi
	c7 c2 38 00 00 00    	mov    $0x38,%edx
	48 8d 0d 25 c9 00 00 	lea    0xc925(%rip),%rcx        # ADDR <__DynElems_2>
	e8 7f c6 04 00       	call   ADDR <_DynArraySetLengthM>
	48 89 45 c8          	mov    %rax,-0x38(%rbp)
	c7 c0 00 00 00 00    	mov    $0x0,%eax
	48 89 45 c0          	mov    %rax,-0x40(%rbp)
	48 8b 45 c8          	mov    -0x38(%rbp),%rax
	48 89 c7             	mov    %rax,%rdi
	e8 d0 c5 04 00       	call   ADDR <_DynArrayLength>
	48 ff c8             	dec    %rax
	48 89 85 a8 f7 ff ff 	mov    %rax,-0x858(%rbp)
	48 8b 45 c0          	mov    -0x40(%rbp),%rax
	48 8b 8d a8 f7 ff ff 	mov    -0x858(%rbp),%rcx
	48 39 c8             	cmp    %rcx,%rax
	0f 8f 14 01 00 00    	jg     ADDR <Sql_Client_TSqlDirectConnection_WrapCursor+0x1de>
	48 8b 45 c0          	mov    -0x40(%rbp),%rax
	48 8b 4d c8          	mov    -0x38(%rbp),%rcx
	48 85 c9             	test   %rcx,%rcx
	0f 84 0a 00 00 00    	je     ADDR <Sql_Client_TSqlDirectConnection_WrapCursor+0xe5>
	48 3b 41 f8          	cmp    -0x8(%rcx),%rax
	0f 82 05 00 00 00    	jb     ADDR <Sql_Client_TSqlDirectConnection_WrapCursor+0xea>
	e8 14 8d 06 00       	call   ADDR <_Raise_RangeError>
	48 89 85 10 f7 ff ff 	mov    %rax,-0x8f0(%rbp)
	53                   	push   %rbx
	41 57                	push   %r15
	48 8d 9d d0 f6 ff ff 	lea    -0x930(%rbp),%rbx
	48 89 df             	mov    %rbx,%rdi
	31 f6                	xor    %esi,%esi
	48 c7 c2 38 00 00 00 	mov    $0x38,%rdx
	e8 b8 90 07 00       	call   ADDR <memset>
	48 8d 03             	lea    (%rbx),%rax
	50                   	push   %rax
	48 8b 3c 24          	mov    (%rsp),%rdi
	31 f6                	xor    %esi,%esi
	48 c7 c2 38 00 00 00 	mov    $0x38,%rdx
	48 83 ec 08          	sub    $0x8,%rsp
	e8 9e 90 07 00       	call   ADDR <memset>
	48 83 c4 08          	add    $0x8,%rsp
	48 8b 45 c0          	mov    -0x40(%rbp),%rax
	50                   	push   %rax
	48 8b 45 f0          	mov    -0x10(%rbp),%rax
	48 89 c6             	mov    %rax,%rsi
	5a                   	pop    %rdx
	48 8b 3c 24          	mov    (%rsp),%rdi
	57                   	push   %rdi
	48 8b 06             	mov    (%rsi),%rax
	48 8b 40 28          	mov    0x28(%rax),%rax
	ff d0                	call   *%rax
	58                   	pop    %rax
	48 83 c4 08          	add    $0x8,%rsp
	48 8b 85 10 f7 ff ff 	mov    -0x8f0(%rbp),%rax
	48 8b 4d c8          	mov    -0x38(%rbp),%rcx
	48 85 c9             	test   %rcx,%rcx
	0f 84 0a 00 00 00    	je     ADDR <Sql_Client_TSqlDirectConnection_WrapCursor+0x168>
	48 3b 41 f8          	cmp    -0x8(%rcx),%rax
	0f 82 1d 00 00 00    	jb     ADDR <Sql_Client_TSqlDirectConnection_WrapCursor+0x185>
	48 8d 9d d0 f6 ff ff 	lea    -0x930(%rbp),%rbx
	48 8b 3b             	mov    (%rbx),%rdi
	e8 26 f6 04 00       	call   ADDR <_StringRelease>
	48 8b 7b 18          	mov    0x18(%rbx),%rdi
	e8 1d f6 04 00       	call   ADDR <_StringRelease>
	e8 79 8c 06 00       	call   ADDR <_Raise_RangeError>
	48 6b c0 38          	imul   $0x38,%rax,%rax
	48 01 c8             	add    %rcx,%rax
	49 89 c7             	mov    %rax,%r15
	49 8b 3f             	mov    (%r15),%rdi
	e8 06 f6 04 00       	call   ADDR <_StringRelease>
	49 8b 7f 18          	mov    0x18(%r15),%rdi
	e8 fd f5 04 00       	call   ADDR <_StringRelease>
	4c 89 ff             	mov    %r15,%rdi
	48 89 de             	mov    %rbx,%rsi
	48 c7 c2 38 00 00 00 	mov    $0x38,%rdx
	e8 e5 8d 07 00       	call   ADDR <memcpy>
	41 5f                	pop    %r15
	5b                   	pop    %rbx
	48 8b 45 c0          	mov    -0x40(%rbp),%rax
	48 8b 8d a8 f7 ff ff 	mov    -0x858(%rbp),%rcx
	48 39 c8             	cmp    %rcx,%rax
	0f 84 0d 00 00 00    	je     ADDR <Sql_Client_TSqlDirectConnection_WrapCursor+0x1d6>
	48 83 c0 01          	add    $0x1,%rax
	48 89 45 c0          	mov    %rax,-0x40(%rbp)
	e9 f4 fe ff ff       	jmp    ADDR <Sql_Client_TSqlDirectConnection_WrapCursor+0xca>
	48 83 c0 01          	add    $0x1,%rax
	48 89 45 c0          	mov    %rax,-0x40(%rbp)
	48 8d bd b0 fd ff ff 	lea    -0x250(%rbp),%rdi
	e8 5f 6d 06 00       	call   ADDR <_PushExcFrame>
	48 8d bd b0 fd ff ff 	lea    -0x250(%rbp),%rdi
	e8 be 1e 04 00       	call   ADDR <_blaise_setjmp>
	85 c0                	test   %eax,%eax
	0f 85 4e 00 00 00    	jne    ADDR <Sql_Client_TSqlDirectConnection_WrapCursor+0x24c>
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_WrapCursor+0x203>
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 28          	add    $0x28,%rcx
	48 8b 01             	mov    (%rcx),%rax
	50                   	push   %rax
	48 8b 45 f0          	mov    -0x10(%rbp),%rax
	50                   	push   %rax
	48 8b 45 c8          	mov    -0x38(%rbp),%rax
	50                   	push   %rax
	48 8b 45 e8          	mov    -0x18(%rbp),%rax
	48 89 c1             	mov    %rax,%rcx
	5a                   	pop    %rdx
	5e                   	pop    %rsi
	5f                   	pop    %rdi
	e8 7f 0f 04 00       	call   ADDR <Sql_RowSets_NewSqlRowSet>
	50                   	push   %rax
	48 8b 45 d0          	mov    -0x30(%rbp),%rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 f4 f2 04 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	58                   	pop    %rax
	48 89 45 d0          	mov    %rax,-0x30(%rbp)
	e8 9d 6d 06 00       	call   ADDR <_PopExcFrame>
	e9 f5 01 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_WrapCursor+0x441>
	e8 cc 84 06 00       	call   ADDR <_CurrentException>
	50                   	push   %rax
	48 83 ec 08          	sub    $0x8,%rsp
	e8 89 6d 06 00       	call   ADDR <_PopExcFrame>
	48 83 c4 08          	add    $0x8,%rsp
	41 5f                	pop    %r15
	4c 89 ff             	mov    %r15,%rdi
	48 8d 35 c2 6b 08 00 	lea    0x86bc2(%rip),%rsi        # ADDR <typeinfo_SysUtils_Exception>
	e8 d0 85 06 00       	call   ADDR <_IsInstance>
	85 c0                	test   %eax,%eax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Client_TSqlDirectConnection_WrapCursor+0x27d>
	e9 b7 01 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_WrapCursor+0x434>
	48 8b 7d b8          	mov    -0x48(%rbp),%rdi
	e8 a7 f2 04 00       	call   ADDR <_ClassRelease>
	4c 89 7d b8          	mov    %r15,-0x48(%rbp)
	48 8d bd b0 fb ff ff 	lea    -0x450(%rbp),%rdi
	e8 b3 6c 06 00       	call   ADDR <_PushExcFrame>
	48 8d bd b0 fb ff ff 	lea    -0x450(%rbp),%rdi
	e8 12 1e 04 00       	call   ADDR <_blaise_setjmp>
	85 c0                	test   %eax,%eax
	0f 85 4e 01 00 00    	jne    ADDR <Sql_Client_TSqlDirectConnection_WrapCursor+0x3f8>
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_WrapCursor+0x2af>
	48 8d bd b0 f9 ff ff 	lea    -0x650(%rbp),%rdi
	e8 8e 6c 06 00       	call   ADDR <_PushExcFrame>
	48 8d bd b0 f9 ff ff 	lea    -0x650(%rbp),%rdi
	e8 ed 1d 04 00       	call   ADDR <_blaise_setjmp>
	85 c0                	test   %eax,%eax
	0f 85 25 00 00 00    	jne    ADDR <Sql_Client_TSqlDirectConnection_WrapCursor+0x2f4>
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_WrapCursor+0x2d4>
	48 8b 45 e8          	mov    -0x18(%rbp),%rax
	50                   	push   %rax
	4c 8b 55 f0          	mov    -0x10(%rbp),%r10
	5e                   	pop    %rsi
	4c 89 d7             	mov    %r10,%rdi
	48 8b 07             	mov    (%rdi),%rax
	48 8b 40 40          	mov    0x40(%rax),%rax
	ff d0                	call   *%rax
	e8 f5 6c 06 00       	call   ADDR <_PopExcFrame>
	e9 c7 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_WrapCursor+0x3bb>
	e8 24 84 06 00       	call   ADDR <_CurrentException>
	50                   	push   %rax
	48 83 ec 08          	sub    $0x8,%rsp
	e8 e1 6c 06 00       	call   ADDR <_PopExcFrame>
	48 83 c4 08          	add    $0x8,%rsp
	41 5f                	pop    %r15
	4c 89 ff             	mov    %r15,%rdi
	48 8d 35 1a 6b 08 00 	lea    0x86b1a(%rip),%rsi        # ADDR <typeinfo_SysUtils_Exception>
	e8 28 85 06 00       	call   ADDR <_IsInstance>
	85 c0                	test   %eax,%eax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Client_TSqlDirectConnection_WrapCursor+0x325>
	e9 89 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_WrapCursor+0x3ae>
	48 8b 7d b0          	mov    -0x50(%rbp),%rdi
	e8 ff f1 04 00       	call   ADDR <_ClassRelease>
	4c 89 7d b0          	mov    %r15,-0x50(%rbp)
	48 8d bd b0 f7 ff ff 	lea    -0x850(%rbp),%rdi
	e8 0b 6c 06 00       	call   ADDR <_PushExcFrame>
	48 8d bd b0 f7 ff ff 	lea    -0x850(%rbp),%rdi
	e8 6a 1d 04 00       	call   ADDR <_blaise_setjmp>
	85 c0                	test   %eax,%eax
	0f 85 20 00 00 00    	jne    ADDR <Sql_Client_TSqlDirectConnection_WrapCursor+0x372>
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_WrapCursor+0x357>
	e8 88 6c 06 00       	call   ADDR <_PopExcFrame>
	48 8b 7d b0          	mov    -0x50(%rbp),%rdi
	e8 c8 f1 04 00       	call   ADDR <_ClassRelease>
	48 c7 45 b0 00 00 00 	movq   $0x0,-0x50(%rbp)
	00 
	e9 37 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_WrapCursor+0x3a9>
	e8 a6 83 06 00       	call   ADDR <_CurrentException>
	50                   	push   %rax
	48 83 ec 08          	sub    $0x8,%rsp
	e8 63 6c 06 00       	call   ADDR <_PopExcFrame>
	48 83 c4 08          	add    $0x8,%rsp
	48 8b 7d b0          	mov    -0x50(%rbp),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 9b f1 04 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	48 c7 45 b0 00 00 00 	movq   $0x0,-0x50(%rbp)
	00 
	5f                   	pop    %rdi
	e8 3f 83 06 00       	call   ADDR <_Reraise>
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_WrapCursor+0x3a9>
	e9 0d 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_WrapCursor+0x3bb>
	4c 89 ff             	mov    %r15,%rdi
	e8 2d 83 06 00       	call   ADDR <_Reraise>
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_WrapCursor+0x3bb>
	48 8b 45 b8          	mov    -0x48(%rbp),%rax
	48 85 c0             	test   %rax,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Client_TSqlDirectConnection_WrapCursor+0x3cd>
	e8 50 83 06 00       	call   ADDR <_CurrentException>
	48 c7 45 b8 00 00 00 	movq   $0x0,-0x48(%rbp)
	00 
	48 89 c7             	mov    %rax,%rdi
	e8 06 83 06 00       	call   ADDR <_Reraise>
	e8 02 6c 06 00       	call   ADDR <_PopExcFrame>
	48 8b 7d b8          	mov    -0x48(%rbp),%rdi
	e8 42 f1 04 00       	call   ADDR <_ClassRelease>
	48 c7 45 b8 00 00 00 	movq   $0x0,-0x48(%rbp)
	00 
	e9 37 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_WrapCursor+0x42f>
	e8 20 83 06 00       	call   ADDR <_CurrentException>
	50                   	push   %rax
	48 83 ec 08          	sub    $0x8,%rsp
	e8 dd 6b 06 00       	call   ADDR <_PopExcFrame>
	48 83 c4 08          	add    $0x8,%rsp
	48 8b 7d b8          	mov    -0x48(%rbp),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 15 f1 04 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	48 c7 45 b8 00 00 00 	movq   $0x0,-0x48(%rbp)
	00 
	5f                   	pop    %rdi
	e8 b9 82 06 00       	call   ADDR <_Reraise>
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_WrapCursor+0x42f>
	e9 0d 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_WrapCursor+0x441>
	4c 89 ff             	mov    %r15,%rdi
	e8 a7 82 06 00       	call   ADDR <_Reraise>
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_WrapCursor+0x441>
	48 8b 7d c8          	mov    -0x38(%rbp),%rdi
	e8 9b f6 04 00       	call   ADDR <_DynArrayRelease>
	48 8b 7d b8          	mov    -0x48(%rbp),%rdi
	e8 da f0 04 00       	call   ADDR <_ClassRelease>
	48 8b 7d b0          	mov    -0x50(%rbp),%rdi
	e8 d1 f0 04 00       	call   ADDR <_ClassRelease>
	48 8b 7d f0          	mov    -0x10(%rbp),%rdi
	e8 c8 f0 04 00       	call   ADDR <_ClassRelease>
	48 8b 45 d0          	mov    -0x30(%rbp),%rax
	4c 8b bd a0 f7 ff ff 	mov    -0x860(%rbp),%r15
	48 89 ec             	mov    %rbp,%rsp
	5d                   	pop    %rbp
	c3                   	ret
