
/home/lscoughlin/sql-jobs/POST-O0/blaise-sql/target/probe-work/out/plain-release.bin:     file format elf64-x86-64


Disassembly of section .text:

ADDR <Sql_Sets_NewCommandSet>:
	55                   	push   %rbp
	48 89 e5             	mov    %rsp,%rbp
	48 81 ec e0 08 00 00 	sub    $0x8e0,%rsp
	4c 89 bd a8 f7 ff ff 	mov    %r15,-0x858(%rbp)
	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
	48 89 75 f0          	mov    %rsi,-0x10(%rbp)
	48 89 55 e8          	mov    %rdx,-0x18(%rbp)
	48 89 4d e0          	mov    %rcx,-0x20(%rbp)
	48 8b 75 e0          	mov    -0x20(%rbp),%rsi
	48 8d 7d d0          	lea    -0x30(%rbp),%rdi
	48 c7 c2 10 00 00 00 	mov    $0x10,%rdx
	e8 f1 00 06 00       	call   ADDR <memcpy>
	48 8d 45 d0          	lea    -0x30(%rbp),%rax
	48 89 45 e0          	mov    %rax,-0x20(%rbp)
	31 c0                	xor    %eax,%eax
	48 89 45 c8          	mov    %rax,-0x38(%rbp)
	48 c7 45 c0 00 00 00 	movq   $0x0,-0x40(%rbp)
	00 
	48 c7 45 b8 00 00 00 	movq   $0x0,-0x48(%rbp)
	00 
	48 c7 45 b0 00 00 00 	movq   $0x0,-0x50(%rbp)
	00 
	48 8b 7d f8          	mov    -0x8(%rbp),%rdi
	e8 98 7d 03 00       	call   ADDR <_ClassAddRef>
	48 8b 7d f0          	mov    -0x10(%rbp),%rdi
	e8 8f 7d 03 00       	call   ADDR <_ClassAddRef>
	48 8b 45 f8          	mov    -0x8(%rbp),%rax
	48 83 f8 00          	cmp    $0x0,%rax
	0f 84 05 00 00 00    	je     ADDR <Sql_Sets_NewCommandSet+0x81>
	e9 d1 00 00 00       	jmp    ADDR <Sql_Sets_NewCommandSet+0x152>
	48 c7 c7 58 00 00 00 	mov    $0x58,%rdi
	48 8d 35 b8 43 fa ff 	lea    -0x5bc48(%rip),%rsi        # ADDR <_FieldCleanup_Sql_Types_ESqlStateError>
	e8 36 65 03 00       	call   ADDR <_ClassAlloc>
	48 8d 0d 62 0e 07 00 	lea    0x70e62(%rip),%rcx        # ADDR <vtable_Sql_Types_ESqlStateError>
	48 89 08             	mov    %rcx,(%rax)
	50                   	push   %rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 52 7d 03 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	58                   	pop    %rax
	53                   	push   %rbx
	48 89 c3             	mov    %rax,%rbx
	48 83 ec 10          	sub    $0x10,%rsp
	48 89 04 24          	mov    %rax,(%rsp)
	48 83 ec 40          	sub    $0x40,%rsp
	48 8d 05 e6 89 06 00 	lea    0x689e6(%rip),%rax        # ADDR <__s17+0x18>
	48 89 44 24 08       	mov    %rax,0x8(%rsp)
	48 8d 05 5a 86 06 00 	lea    0x6865a(%rip),%rax        # ADDR <__s1+0x18>
	48 89 44 24 10       	mov    %rax,0x10(%rsp)
	48 8d 05 06 8a 06 00 	lea    0x68a06(%rip),%rax        # ADDR <__s18+0x18>
	48 89 44 24 18       	mov    %rax,0x18(%rsp)
	48 8d 05 92 86 06 00 	lea    0x68692(%rip),%rax        # ADDR <__s3+0x18>
	48 89 44 24 20       	mov    %rax,0x20(%rsp)
	c7 c0 00 00 00 00    	mov    $0x0,%eax
	48 89 44 24 28       	mov    %rax,0x28(%rsp)
	c7 c0 00 00 00 00    	mov    $0x0,%eax
	48 89 44 24 30       	mov    %rax,0x30(%rsp)
	48 89 1c 24          	mov    %rbx,(%rsp)
	48 8b 3c 24          	mov    (%rsp),%rdi
	48 8b 74 24 08       	mov    0x8(%rsp),%rsi
	48 8b 54 24 10       	mov    0x10(%rsp),%rdx
	48 8b 4c 24 18       	mov    0x18(%rsp),%rcx
	4c 8b 44 24 20       	mov    0x20(%rsp),%r8
	4c 8b 4c 24 28       	mov    0x28(%rsp),%r9
	48 83 ec 08          	sub    $0x8,%rsp
	48 8b 44 24 38       	mov    0x38(%rsp),%rax
	48 89 04 24          	mov    %rax,(%rsp)
	e8 7c 73 f9 ff       	call   ADDR <Sql_Types_ESqlError_Create>
	48 83 c4 48          	add    $0x48,%rsp
	48 83 c4 10          	add    $0x10,%rsp
	48 89 d8             	mov    %rbx,%rax
	5b                   	pop    %rbx
	48 89 c7             	mov    %rax,%rdi
	e8 89 f5 04 00       	call   ADDR <_Raise>
	e9 00 00 00 00       	jmp    ADDR <Sql_Sets_NewCommandSet+0x152>
	48 8b 45 e8          	mov    -0x18(%rbp),%rax
	50                   	push   %rax
	48 8d 05 1f 86 06 00 	lea    0x6861f(%rip),%rax        # ADDR <__s3+0x18>
	48 89 c6             	mov    %rax,%rsi
	5f                   	pop    %rdi
	e8 c3 71 03 00       	call   ADDR <_StringEquals>
	83 f0 01             	xor    $0x1,%eax
	48 85 c0             	test   %rax,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Sets_NewCommandSet+0x178>
	e9 11 00 00 00       	jmp    ADDR <Sql_Sets_NewCommandSet+0x189>
	48 8b 45 e8          	mov    -0x18(%rbp),%rax
	48 89 c7             	mov    %rax,%rdi
	e8 58 60 fc ff       	call   ADDR <Sql_Core_SqlCheckSavepointName>
	e9 00 00 00 00       	jmp    ADDR <Sql_Sets_NewCommandSet+0x189>
	48 c7 c7 42 00 00 00 	mov    $0x42,%rdi
	48 8d 35 fe 04 00 00 	lea    0x4fe(%rip),%rsi        # ADDR <_FieldCleanup_Sql_Sets_TSqlCommandSetImpl>
	e8 2e 64 03 00       	call   ADDR <_ClassAlloc>
	48 8d 0d fa 3f 07 00 	lea    0x73ffa(%rip),%rcx        # ADDR <vtable_Sql_Sets_TSqlCommandSetImpl>
	48 89 08             	mov    %rcx,(%rax)
	50                   	push   %rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 4a 7c 03 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	58                   	pop    %rax
	53                   	push   %rbx
	48 89 c3             	mov    %rax,%rbx
	48 83 ec 10          	sub    $0x10,%rsp
	48 89 04 24          	mov    %rax,(%rsp)
	48 8b 45 f8          	mov    -0x8(%rbp),%rax
	50                   	push   %rax
	48 8b 45 f0          	mov    -0x10(%rbp),%rax
	50                   	push   %rax
	48 8b 45 e8          	mov    -0x18(%rbp),%rax
	50                   	push   %rax
	48 8b 45 e0          	mov    -0x20(%rbp),%rax
	49 89 c0             	mov    %rax,%r8
	59                   	pop    %rcx
	5a                   	pop    %rdx
	5e                   	pop    %rsi
	48 89 df             	mov    %rbx,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 f6 e3 ff ff       	call   ADDR <Sql_Sets_TSqlCommandSetImpl_Create>
	48 83 c4 08          	add    $0x8,%rsp
	48 83 c4 10          	add    $0x10,%rsp
	48 89 d8             	mov    %rbx,%rax
	5b                   	pop    %rbx
	50                   	push   %rax
	48 8b 45 c0          	mov    -0x40(%rbp),%rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 b7 64 03 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	58                   	pop    %rax
	48 89 45 c0          	mov    %rax,-0x40(%rbp)
	48 8b 45 c0          	mov    -0x40(%rbp),%rax
	50                   	push   %rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 dd 7b 03 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	48 8b 45 c8          	mov    -0x38(%rbp),%rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 89 64 03 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	58                   	pop    %rax
	48 89 45 c8          	mov    %rax,-0x38(%rbp)
	c7 c0 00 00 00 00    	mov    $0x0,%eax
	50                   	push   %rax
	48 8b 4d c0          	mov    -0x40(%rbp),%rcx
	58                   	pop    %rax
	88 41 41             	mov    %al,0x41(%rcx)
	48 8b 45 e8          	mov    -0x18(%rbp),%rax
	50                   	push   %rax
	48 8d 05 25 85 06 00 	lea    0x68525(%rip),%rax        # ADDR <__s3+0x18>
	48 89 c6             	mov    %rax,%rsi
	5f                   	pop    %rdi
	e8 c9 70 03 00       	call   ADDR <_StringEquals>
	83 f0 01             	xor    $0x1,%eax
	48 85 c0             	test   %rax,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Sets_NewCommandSet+0x272>
	e9 be 02 00 00       	jmp    ADDR <Sql_Sets_NewCommandSet+0x530>
	48 8d bd b0 fd ff ff 	lea    -0x250(%rbp),%rdi
	e8 5b de 04 00       	call   ADDR <_PushExcFrame>
	48 8d bd b0 fd ff ff 	lea    -0x250(%rbp),%rdi
	e8 ba 8f 02 00       	call   ADDR <_blaise_setjmp>
	85 c0                	test   %eax,%eax
	0f 85 61 00 00 00    	jne    ADDR <Sql_Sets_NewCommandSet+0x2f3>
	e9 00 00 00 00       	jmp    ADDR <Sql_Sets_NewCommandSet+0x297>
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	4c 89 d7             	mov    %r10,%rdi
	48 8b 07             	mov    (%rdi),%rax
	48 8b 40 30          	mov    0x30(%rax),%rax
	ff d0                	call   *%rax
	83 f0 01             	xor    $0x1,%eax
	48 85 c0             	test   %rax,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Sets_NewCommandSet+0x2b8>
	e9 1b 00 00 00       	jmp    ADDR <Sql_Sets_NewCommandSet+0x2d3>
	48 8b 45 e0          	mov    -0x20(%rbp),%rax
	50                   	push   %rax
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	5e                   	pop    %rsi
	4c 89 d7             	mov    %r10,%rdi
	48 8b 07             	mov    (%rdi),%rax
	48 8b 40 40          	mov    0x40(%rax),%rax
	ff d0                	call   *%rax
	e9 00 00 00 00       	jmp    ADDR <Sql_Sets_NewCommandSet+0x2d3>
	48 8b 45 e0          	mov    -0x20(%rbp),%rax
	50                   	push   %rax
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	5e                   	pop    %rsi
	4c 89 d7             	mov    %r10,%rdi
	48 8b 07             	mov    (%rdi),%rax
	48 8b 40 68          	mov    0x68(%rax),%rax
	ff d0                	call   *%rax
	e8 86 de 04 00       	call   ADDR <_PopExcFrame>
	e9 38 02 00 00       	jmp    ADDR <Sql_Sets_NewCommandSet+0x52b>
	e8 b5 f5 04 00       	call   ADDR <_CurrentException>
	50                   	push   %rax
	48 83 ec 08          	sub    $0x8,%rsp
	e8 72 de 04 00       	call   ADDR <_PopExcFrame>
	48 83 c4 08          	add    $0x8,%rsp
	41 5f                	pop    %r15
	4c 89 ff             	mov    %r15,%rdi
	48 8d 35 ab dc 06 00 	lea    0x6dcab(%rip),%rsi        # ADDR <typeinfo_SysUtils_Exception>
	e8 b9 f6 04 00       	call   ADDR <_IsInstance>
	85 c0                	test   %eax,%eax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Sets_NewCommandSet+0x324>
	e9 fa 01 00 00       	jmp    ADDR <Sql_Sets_NewCommandSet+0x51e>
	48 8b 7d b8          	mov    -0x48(%rbp),%rdi
	e8 90 63 03 00       	call   ADDR <_ClassRelease>
	4c 89 7d b8          	mov    %r15,-0x48(%rbp)
	48 8d bd b0 fb ff ff 	lea    -0x450(%rbp),%rdi
	e8 9c dd 04 00       	call   ADDR <_PushExcFrame>
	48 8d bd b0 fb ff ff 	lea    -0x450(%rbp),%rdi
	e8 fb 8e 02 00       	call   ADDR <_blaise_setjmp>
	85 c0                	test   %eax,%eax
	0f 85 91 01 00 00    	jne    ADDR <Sql_Sets_NewCommandSet+0x4e2>
	e9 00 00 00 00       	jmp    ADDR <Sql_Sets_NewCommandSet+0x356>
	c7 c0 01 00 00 00    	mov    $0x1,%eax
	50                   	push   %rax
	48 8b 4d c0          	mov    -0x40(%rbp),%rcx
	58                   	pop    %rax
	88 41 41             	mov    %al,0x41(%rcx)
	48 8d bd b0 f9 ff ff 	lea    -0x650(%rbp),%rdi
	e8 68 dd 04 00       	call   ADDR <_PushExcFrame>
	48 8d bd b0 f9 ff ff 	lea    -0x650(%rbp),%rdi
	e8 c7 8e 02 00       	call   ADDR <_blaise_setjmp>
	85 c0                	test   %eax,%eax
	0f 85 2b 00 00 00    	jne    ADDR <Sql_Sets_NewCommandSet+0x3b0>
	e9 00 00 00 00       	jmp    ADDR <Sql_Sets_NewCommandSet+0x38a>
	c7 c0 00 00 00 00    	mov    $0x0,%eax
	50                   	push   %rax
	c7 c0 00 00 00 00    	mov    $0x0,%eax
	50                   	push   %rax
	4c 8b 55 c0          	mov    -0x40(%rbp),%r10
	5a                   	pop    %rdx
	5e                   	pop    %rsi
	4c 89 d7             	mov    %r10,%rdi
	e8 f9 af ff ff       	call   ADDR <Sql_Sets_TSqlCommandSetImpl_GiveUpLease>
	e8 c9 dd 04 00       	call   ADDR <_PopExcFrame>
	e9 d3 00 00 00       	jmp    ADDR <Sql_Sets_NewCommandSet+0x483>
	e8 f8 f4 04 00       	call   ADDR <_CurrentException>
	50                   	push   %rax
	48 83 ec 08          	sub    $0x8,%rsp
	e8 b5 dd 04 00       	call   ADDR <_PopExcFrame>
	48 83 c4 08          	add    $0x8,%rsp
	41 5f                	pop    %r15
	4c 89 ff             	mov    %r15,%rdi
	48 8d 35 ee db 06 00 	lea    0x6dbee(%rip),%rsi        # ADDR <typeinfo_SysUtils_Exception>
	e8 fc f5 04 00       	call   ADDR <_IsInstance>
	85 c0                	test   %eax,%eax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Sets_NewCommandSet+0x3e1>
	e9 95 00 00 00       	jmp    ADDR <Sql_Sets_NewCommandSet+0x476>
	48 8b 7d b0          	mov    -0x50(%rbp),%rdi
	e8 d3 62 03 00       	call   ADDR <_ClassRelease>
	4c 89 7d b0          	mov    %r15,-0x50(%rbp)
	48 8d bd b0 f7 ff ff 	lea    -0x850(%rbp),%rdi
	e8 df dc 04 00       	call   ADDR <_PushExcFrame>
	48 8d bd b0 f7 ff ff 	lea    -0x850(%rbp),%rdi
	e8 3e 8e 02 00       	call   ADDR <_blaise_setjmp>
	85 c0                	test   %eax,%eax
	0f 85 2c 00 00 00    	jne    ADDR <Sql_Sets_NewCommandSet+0x43a>
	e9 00 00 00 00       	jmp    ADDR <Sql_Sets_NewCommandSet+0x413>
	48 8b 45 b0          	mov    -0x50(%rbp),%rax
	48 89 c7             	mov    %rax,%rdi
	e8 e3 f7 ff ff       	call   ADDR <Sql_Sets_SwallowException>
	e8 50 dd 04 00       	call   ADDR <_PopExcFrame>
	48 8b 7d b0          	mov    -0x50(%rbp),%rdi
	e8 90 62 03 00       	call   ADDR <_ClassRelease>
	48 c7 45 b0 00 00 00 	movq   $0x0,-0x50(%rbp)
	00 
	e9 37 00 00 00       	jmp    ADDR <Sql_Sets_NewCommandSet+0x471>
	e8 6e f4 04 00       	call   ADDR <_CurrentException>
	50                   	push   %rax
	48 83 ec 08          	sub    $0x8,%rsp
	e8 2b dd 04 00       	call   ADDR <_PopExcFrame>
	48 83 c4 08          	add    $0x8,%rsp
	48 8b 7d b0          	mov    -0x50(%rbp),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 63 62 03 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	48 c7 45 b0 00 00 00 	movq   $0x0,-0x50(%rbp)
	00 
	5f                   	pop    %rdi
	e8 07 f4 04 00       	call   ADDR <_Reraise>
	e9 00 00 00 00       	jmp    ADDR <Sql_Sets_NewCommandSet+0x471>
	e9 0d 00 00 00       	jmp    ADDR <Sql_Sets_NewCommandSet+0x483>
	4c 89 ff             	mov    %r15,%rdi
	e8 f5 f3 04 00       	call   ADDR <_Reraise>
	e9 00 00 00 00       	jmp    ADDR <Sql_Sets_NewCommandSet+0x483>
	48 8b 7d c8          	mov    -0x38(%rbp),%rdi
	e8 31 62 03 00       	call   ADDR <_ClassRelease>
	48 c7 45 c8 00 00 00 	movq   $0x0,-0x38(%rbp)
	00 
	48 8b 7d c8          	mov    -0x38(%rbp),%rdi
	e8 20 62 03 00       	call   ADDR <_ClassRelease>
	48 c7 45 c8 00 00 00 	movq   $0x0,-0x38(%rbp)
	00 
	48 8b 45 b8          	mov    -0x48(%rbp),%rax
	48 85 c0             	test   %rax,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Sets_NewCommandSet+0x4b7>
	e8 f6 f3 04 00       	call   ADDR <_CurrentException>
	48 c7 45 b8 00 00 00 	movq   $0x0,-0x48(%rbp)
	00 
	48 89 c7             	mov    %rax,%rdi
	e8 ac f3 04 00       	call   ADDR <_Reraise>
	e8 a8 dc 04 00       	call   ADDR <_PopExcFrame>
	48 8b 7d b8          	mov    -0x48(%rbp),%rdi
	e8 e8 61 03 00       	call   ADDR <_ClassRelease>
	48 c7 45 b8 00 00 00 	movq   $0x0,-0x48(%rbp)
	00 
	e9 37 00 00 00       	jmp    ADDR <Sql_Sets_NewCommandSet+0x519>
	e8 c6 f3 04 00       	call   ADDR <_CurrentException>
	50                   	push   %rax
	48 83 ec 08          	sub    $0x8,%rsp
	e8 83 dc 04 00       	call   ADDR <_PopExcFrame>
	48 83 c4 08          	add    $0x8,%rsp
	48 8b 7d b8          	mov    -0x48(%rbp),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 bb 61 03 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	48 c7 45 b8 00 00 00 	movq   $0x0,-0x48(%rbp)
	00 
	5f                   	pop    %rdi
	e8 5f f3 04 00       	call   ADDR <_Reraise>
	e9 00 00 00 00       	jmp    ADDR <Sql_Sets_NewCommandSet+0x519>
	e9 0d 00 00 00       	jmp    ADDR <Sql_Sets_NewCommandSet+0x52b>
	4c 89 ff             	mov    %r15,%rdi
	e8 4d f3 04 00       	call   ADDR <_Reraise>
	e9 00 00 00 00       	jmp    ADDR <Sql_Sets_NewCommandSet+0x52b>
	e9 00 00 00 00       	jmp    ADDR <Sql_Sets_NewCommandSet+0x530>
	48 8b 7d c0          	mov    -0x40(%rbp),%rdi
	e8 84 61 03 00       	call   ADDR <_ClassRelease>
	48 8b 7d b8          	mov    -0x48(%rbp),%rdi
	e8 7b 61 03 00       	call   ADDR <_ClassRelease>
	48 8b 7d b0          	mov    -0x50(%rbp),%rdi
	e8 72 61 03 00       	call   ADDR <_ClassRelease>
	48 8b 7d f8          	mov    -0x8(%rbp),%rdi
	e8 69 61 03 00       	call   ADDR <_ClassRelease>
	48 8b 7d f0          	mov    -0x10(%rbp),%rdi
	e8 60 61 03 00       	call   ADDR <_ClassRelease>
	48 8b 45 c8          	mov    -0x38(%rbp),%rax
	4c 8b bd a8 f7 ff ff 	mov    -0x858(%rbp),%r15
	48 89 ec             	mov    %rbp,%rsp
	5d                   	pop    %rbp
	c3                   	ret
