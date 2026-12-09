
/home/lscoughlin/sql-jobs/POST-O0/blaise-sql/target/probe-work/out/plain-release.bin:     file format elf64-x86-64


Disassembly of section .text:

ADDR <Sql_Client_TSqlDirectConnection_Close>:
	55                   	push   %rbp
	48 89 e5             	mov    %rsp,%rbp
	48 81 ec b0 10 00 00 	sub    $0x10b0,%rsp
	48 c7 85 88 ef ff ff 	movq   $0x0,-0x1078(%rbp)
	00 00 00 00 
	48 c7 85 80 ef ff ff 	movq   $0x0,-0x1080(%rbp)
	00 00 00 00 
	48 c7 85 78 ef ff ff 	movq   $0x0,-0x1088(%rbp)
	00 00 00 00 
	48 c7 85 70 ef ff ff 	movq   $0x0,-0x1090(%rbp)
	00 00 00 00 
	48 c7 85 68 ef ff ff 	movq   $0x0,-0x1098(%rbp)
	00 00 00 00 
	48 c7 85 60 ef ff ff 	movq   $0x0,-0x10a0(%rbp)
	00 00 00 00 
	48 c7 85 58 ef ff ff 	movq   $0x0,-0x10a8(%rbp)
	00 00 00 00 
	48 c7 85 50 ef ff ff 	movq   $0x0,-0x10b0(%rbp)
	00 00 00 00 
	4c 89 bd d0 ef ff ff 	mov    %r15,-0x1030(%rbp)
	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
	48 c7 45 f0 00 00 00 	movq   $0x0,-0x10(%rbp)
	00 
	48 c7 45 e8 00 00 00 	movq   $0x0,-0x18(%rbp)
	00 
	48 c7 45 e0 00 00 00 	movq   $0x0,-0x20(%rbp)
	00 
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 51          	add    $0x51,%rcx
	48 0f b6 01          	movzbq (%rcx),%rax
	48 85 c0             	test   %rax,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Client_TSqlDirectConnection_Close+0xa0>
	e9 0a 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_Close+0xaa>
	e9 70 06 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_Close+0x715>
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_Close+0xaa>
	c7 c0 01 00 00 00    	mov    $0x1,%eax
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 51          	add    $0x51,%rcx
	88 01                	mov    %al,(%rcx)
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 10          	add    $0x10,%rcx
	48 8b 01             	mov    (%rcx),%rax
	48 83 f8 00          	cmp    $0x0,%rax
	0f 84 05 00 00 00    	je     ADDR <Sql_Client_TSqlDirectConnection_Close+0xd4>
	e9 0a 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_Close+0xde>
	e9 3c 06 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_Close+0x715>
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_Close+0xde>
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 48          	add    $0x48,%rcx
	48 8b 01             	mov    (%rcx),%rax
	50                   	push   %rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 e1 f4 04 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	48 8b 45 f0          	mov    -0x10(%rbp),%rax
	48 89 c7             	mov    %rax,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 8d dd 04 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	58                   	pop    %rax
	48 89 45 f0          	mov    %rax,-0x10(%rbp)
	48 31 c0             	xor    %rax,%rax
	41 57                	push   %r15
	4c 8b 7d f8          	mov    -0x8(%rbp),%r15
	49 83 c7 48          	add    $0x48,%r15
	50                   	push   %rax
	48 89 c7             	mov    %rax,%rdi
	e8 ae f4 04 00       	call   ADDR <_ClassAddRef>
	49 8b 3f             	mov    (%r15),%rdi
	e8 66 dd 04 00       	call   ADDR <_ClassRelease>
	58                   	pop    %rax
	49 89 07             	mov    %rax,(%r15)
	41 5f                	pop    %r15
	48 8b 45 f0          	mov    -0x10(%rbp),%rax
	48 83 f8 00          	cmp    $0x0,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Client_TSqlDirectConnection_Close+0x14a>
	e9 58 01 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_Close+0x2a2>
	c7 c0 01 00 00 00    	mov    $0x1,%eax
	50                   	push   %rax
	48 8b 4d f0          	mov    -0x10(%rbp),%rcx
	58                   	pop    %rax
	88 41 30             	mov    %al,0x30(%rcx)
	48 8d bd e0 fd ff ff 	lea    -0x220(%rbp),%rdi
	e8 4e 57 06 00       	call   ADDR <_PushExcFrame>
	48 8d bd e0 fd ff ff 	lea    -0x220(%rbp),%rdi
	e8 ad 08 04 00       	call   ADDR <_blaise_setjmp>
	85 c0                	test   %eax,%eax
	0f 85 5d 00 00 00    	jne    ADDR <Sql_Client_TSqlDirectConnection_Close+0x1d6>
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_Close+0x17e>
	48 8b 45 f0          	mov    -0x10(%rbp),%rax
	48 89 c1             	mov    %rax,%rcx
	48 8d 49 20          	lea    0x20(%rcx),%rcx
	48 8b 01             	mov    (%rcx),%rax
	49 89 c2             	mov    %rax,%r10
	41 52                	push   %r10
	4c 89 d7             	mov    %r10,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 3a f4 04 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	41 5a                	pop    %r10
	4c 89 d0             	mov    %r10,%rax
	48 89 85 88 ef ff ff 	mov    %rax,-0x1078(%rbp)
	4c 89 d7             	mov    %r10,%rdi
	e8 56 5b fd ff       	call   ADDR <Sql_Core_TSqlTxTracker_MarkRolledBack>
	48 8b bd 88 ef ff ff 	mov    -0x1078(%rbp),%rdi
	e8 d6 dc 04 00       	call   ADDR <_ClassRelease>
	48 c7 85 88 ef ff ff 	movq   $0x0,-0x1078(%rbp)
	00 00 00 00 
	e8 7d 57 06 00       	call   ADDR <_PopExcFrame>
	e9 c7 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_Close+0x29d>
	e8 ac 6e 06 00       	call   ADDR <_CurrentException>
	50                   	push   %rax
	48 83 ec 08          	sub    $0x8,%rsp
	e8 69 57 06 00       	call   ADDR <_PopExcFrame>
	48 83 c4 08          	add    $0x8,%rsp
	41 5f                	pop    %r15
	4c 89 ff             	mov    %r15,%rdi
	48 8d 35 a2 55 08 00 	lea    0x855a2(%rip),%rsi        # ADDR <typeinfo_SysUtils_Exception>
	e8 b0 6f 06 00       	call   ADDR <_IsInstance>
	85 c0                	test   %eax,%eax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Client_TSqlDirectConnection_Close+0x207>
	e9 89 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_Close+0x290>
	48 8b 7d e0          	mov    -0x20(%rbp),%rdi
	e8 87 dc 04 00       	call   ADDR <_ClassRelease>
	4c 89 7d e0          	mov    %r15,-0x20(%rbp)
	48 8d bd e0 fb ff ff 	lea    -0x420(%rbp),%rdi
	e8 93 56 06 00       	call   ADDR <_PushExcFrame>
	48 8d bd e0 fb ff ff 	lea    -0x420(%rbp),%rdi
	e8 f2 07 04 00       	call   ADDR <_blaise_setjmp>
	85 c0                	test   %eax,%eax
	0f 85 20 00 00 00    	jne    ADDR <Sql_Client_TSqlDirectConnection_Close+0x254>
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_Close+0x239>
	e8 10 57 06 00       	call   ADDR <_PopExcFrame>
	48 8b 7d e0          	mov    -0x20(%rbp),%rdi
	e8 50 dc 04 00       	call   ADDR <_ClassRelease>
	48 c7 45 e0 00 00 00 	movq   $0x0,-0x20(%rbp)
	00 
	e9 37 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_Close+0x28b>
	e8 2e 6e 06 00       	call   ADDR <_CurrentException>
	50                   	push   %rax
	48 83 ec 08          	sub    $0x8,%rsp
	e8 eb 56 06 00       	call   ADDR <_PopExcFrame>
	48 83 c4 08          	add    $0x8,%rsp
	48 8b 7d e0          	mov    -0x20(%rbp),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 23 dc 04 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	48 c7 45 e0 00 00 00 	movq   $0x0,-0x20(%rbp)
	00 
	5f                   	pop    %rdi
	e8 c7 6d 06 00       	call   ADDR <_Reraise>
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_Close+0x28b>
	e9 0d 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_Close+0x29d>
	4c 89 ff             	mov    %r15,%rdi
	e8 b5 6d 06 00       	call   ADDR <_Reraise>
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_Close+0x29d>
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_Close+0x2a2>
	48 8d bd e0 f9 ff ff 	lea    -0x620(%rbp),%rdi
	e8 05 56 06 00       	call   ADDR <_PushExcFrame>
	48 8d bd e0 f9 ff ff 	lea    -0x620(%rbp),%rdi
	e8 64 07 04 00       	call   ADDR <_blaise_setjmp>
	85 c0                	test   %eax,%eax
	0f 85 76 00 00 00    	jne    ADDR <Sql_Client_TSqlDirectConnection_Close+0x338>
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_Close+0x2c7>
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 28          	add    $0x28,%rcx
	48 8b 01             	mov    (%rcx),%rax
	48 83 f8 00          	cmp    $0x0,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Client_TSqlDirectConnection_Close+0x2e1>
	e9 4d 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_Close+0x32e>
	c7 c0 01 00 00 00    	mov    $0x1,%eax
	50                   	push   %rax
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	49 83 c2 28          	add    $0x28,%r10
	4d 8b 12             	mov    (%r10),%r10
	41 52                	push   %r10
	4c 89 d7             	mov    %r10,%rdi
	e8 da f2 04 00       	call   ADDR <_ClassAddRef>
	41 5a                	pop    %r10
	4c 89 d0             	mov    %r10,%rax
	48 89 85 88 ef ff ff 	mov    %rax,-0x1078(%rbp)
	5e                   	pop    %rsi
	4c 89 d7             	mov    %r10,%rdi
	e8 47 c7 00 00       	call   ADDR <Sql_Leases_TSqlCheckout_Retire>
	48 8b bd 88 ef ff ff 	mov    -0x1078(%rbp),%rdi
	e8 79 db 04 00       	call   ADDR <_ClassRelease>
	48 c7 85 88 ef ff ff 	movq   $0x0,-0x1078(%rbp)
	00 00 00 00 
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_Close+0x32e>
	e8 1b 56 06 00       	call   ADDR <_PopExcFrame>
	e9 c7 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_Close+0x3ff>
	e8 4a 6d 06 00       	call   ADDR <_CurrentException>
	50                   	push   %rax
	48 83 ec 08          	sub    $0x8,%rsp
	e8 07 56 06 00       	call   ADDR <_PopExcFrame>
	48 83 c4 08          	add    $0x8,%rsp
	41 5f                	pop    %r15
	4c 89 ff             	mov    %r15,%rdi
	48 8d 35 40 54 08 00 	lea    0x85440(%rip),%rsi        # ADDR <typeinfo_SysUtils_Exception>
	e8 4e 6e 06 00       	call   ADDR <_IsInstance>
	85 c0                	test   %eax,%eax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Client_TSqlDirectConnection_Close+0x369>
	e9 89 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_Close+0x3f2>
	48 8b 7d e0          	mov    -0x20(%rbp),%rdi
	e8 25 db 04 00       	call   ADDR <_ClassRelease>
	4c 89 7d e0          	mov    %r15,-0x20(%rbp)
	48 8d bd e0 f7 ff ff 	lea    -0x820(%rbp),%rdi
	e8 31 55 06 00       	call   ADDR <_PushExcFrame>
	48 8d bd e0 f7 ff ff 	lea    -0x820(%rbp),%rdi
	e8 90 06 04 00       	call   ADDR <_blaise_setjmp>
	85 c0                	test   %eax,%eax
	0f 85 20 00 00 00    	jne    ADDR <Sql_Client_TSqlDirectConnection_Close+0x3b6>
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_Close+0x39b>
	e8 ae 55 06 00       	call   ADDR <_PopExcFrame>
	48 8b 7d e0          	mov    -0x20(%rbp),%rdi
	e8 ee da 04 00       	call   ADDR <_ClassRelease>
	48 c7 45 e0 00 00 00 	movq   $0x0,-0x20(%rbp)
	00 
	e9 37 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_Close+0x3ed>
	e8 cc 6c 06 00       	call   ADDR <_CurrentException>
	50                   	push   %rax
	48 83 ec 08          	sub    $0x8,%rsp
	e8 89 55 06 00       	call   ADDR <_PopExcFrame>
	48 83 c4 08          	add    $0x8,%rsp
	48 8b 7d e0          	mov    -0x20(%rbp),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 c1 da 04 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	48 c7 45 e0 00 00 00 	movq   $0x0,-0x20(%rbp)
	00 
	5f                   	pop    %rdi
	e8 65 6c 06 00       	call   ADDR <_Reraise>
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_Close+0x3ed>
	e9 0d 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_Close+0x3ff>
	4c 89 ff             	mov    %r15,%rdi
	e8 53 6c 06 00       	call   ADDR <_Reraise>
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_Close+0x3ff>
	c7 c0 00 00 00 00    	mov    $0x0,%eax
	48 89 45 e8          	mov    %rax,-0x18(%rbp)
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 30          	add    $0x30,%rcx
	48 8b 01             	mov    (%rcx),%rax
	48 89 c7             	mov    %rax,%rdi
	e8 ca ab 04 00       	call   ADDR <_DynArrayLength>
	48 ff c8             	dec    %rax
	48 89 85 d8 ef ff ff 	mov    %rax,-0x1028(%rbp)
	48 8b 45 e8          	mov    -0x18(%rbp),%rax
	48 8b 8d d8 ef ff ff 	mov    -0x1028(%rbp),%rcx
	48 39 c8             	cmp    %rcx,%rax
	0f 8f 96 01 00 00    	jg     ADDR <Sql_Client_TSqlDirectConnection_Close+0x5d0>
	48 8d bd e0 f5 ff ff 	lea    -0xa20(%rbp),%rdi
	e8 6d 54 06 00       	call   ADDR <_PushExcFrame>
	48 8d bd e0 f5 ff ff 	lea    -0xa20(%rbp),%rdi
	e8 cc 05 04 00       	call   ADDR <_blaise_setjmp>
	85 c0                	test   %eax,%eax
	0f 85 86 00 00 00    	jne    ADDR <Sql_Client_TSqlDirectConnection_Close+0x4e0>
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_Close+0x45f>
	c7 c0 01 00 00 00    	mov    $0x1,%eax
	50                   	push   %rax
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 30          	add    $0x30,%rcx
	48 8b 01             	mov    (%rcx),%rax
	50                   	push   %rax
	48 8b 45 e8          	mov    -0x18(%rbp),%rax
	48 8b 0c 24          	mov    (%rsp),%rcx
	48 85 c9             	test   %rcx,%rcx
	0f 84 0a 00 00 00    	je     ADDR <Sql_Client_TSqlDirectConnection_Close+0x48d>
	48 3b 41 f8          	cmp    -0x8(%rcx),%rax
	0f 82 05 00 00 00    	jb     ADDR <Sql_Client_TSqlDirectConnection_Close+0x492>
	e8 d6 72 06 00       	call   ADDR <_Raise_RangeError>
	48 6b c0 08          	imul   $0x8,%rax,%rax
	59                   	pop    %rcx
	48 01 c8             	add    %rcx,%rax
	48 8b 00             	mov    (%rax),%rax
	49 89 c2             	mov    %rax,%r10
	41 52                	push   %r10
	4c 89 d7             	mov    %r10,%rdi
	e8 2d f1 04 00       	call   ADDR <_ClassAddRef>
	41 5a                	pop    %r10
	4c 89 d0             	mov    %r10,%rax
	48 89 85 88 ef ff ff 	mov    %rax,-0x1078(%rbp)
	5e                   	pop    %rsi
	4c 89 d7             	mov    %r10,%rdi
	e8 9a c5 00 00       	call   ADDR <Sql_Leases_TSqlCheckout_Retire>
	48 8b bd 88 ef ff ff 	mov    -0x1078(%rbp),%rdi
	e8 cc d9 04 00       	call   ADDR <_ClassRelease>
	48 c7 85 88 ef ff ff 	movq   $0x0,-0x1078(%rbp)
	00 00 00 00 
	e8 73 54 06 00       	call   ADDR <_PopExcFrame>
	e9 c7 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_Close+0x5a7>
	e8 a2 6b 06 00       	call   ADDR <_CurrentException>
	50                   	push   %rax
	48 83 ec 08          	sub    $0x8,%rsp
	e8 5f 54 06 00       	call   ADDR <_PopExcFrame>
	48 83 c4 08          	add    $0x8,%rsp
	41 5f                	pop    %r15
	4c 89 ff             	mov    %r15,%rdi
	48 8d 35 98 52 08 00 	lea    0x85298(%rip),%rsi        # ADDR <typeinfo_SysUtils_Exception>
	e8 a6 6c 06 00       	call   ADDR <_IsInstance>
	85 c0                	test   %eax,%eax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Client_TSqlDirectConnection_Close+0x511>
	e9 89 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_Close+0x59a>
	48 8b 7d e0          	mov    -0x20(%rbp),%rdi
	e8 7d d9 04 00       	call   ADDR <_ClassRelease>
	4c 89 7d e0          	mov    %r15,-0x20(%rbp)
	48 8d bd e0 f3 ff ff 	lea    -0xc20(%rbp),%rdi
	e8 89 53 06 00       	call   ADDR <_PushExcFrame>
	48 8d bd e0 f3 ff ff 	lea    -0xc20(%rbp),%rdi
	e8 e8 04 04 00       	call   ADDR <_blaise_setjmp>
	85 c0                	test   %eax,%eax
	0f 85 20 00 00 00    	jne    ADDR <Sql_Client_TSqlDirectConnection_Close+0x55e>
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_Close+0x543>
	e8 06 54 06 00       	call   ADDR <_PopExcFrame>
	48 8b 7d e0          	mov    -0x20(%rbp),%rdi
	e8 46 d9 04 00       	call   ADDR <_ClassRelease>
	48 c7 45 e0 00 00 00 	movq   $0x0,-0x20(%rbp)
	00 
	e9 37 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_Close+0x595>
	e8 24 6b 06 00       	call   ADDR <_CurrentException>
	50                   	push   %rax
	48 83 ec 08          	sub    $0x8,%rsp
	e8 e1 53 06 00       	call   ADDR <_PopExcFrame>
	48 83 c4 08          	add    $0x8,%rsp
	48 8b 7d e0          	mov    -0x20(%rbp),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 19 d9 04 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	48 c7 45 e0 00 00 00 	movq   $0x0,-0x20(%rbp)
	00 
	5f                   	pop    %rdi
	e8 bd 6a 06 00       	call   ADDR <_Reraise>
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_Close+0x595>
	e9 0d 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_Close+0x5a7>
	4c 89 ff             	mov    %r15,%rdi
	e8 ab 6a 06 00       	call   ADDR <_Reraise>
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_Close+0x5a7>
	48 8b 45 e8          	mov    -0x18(%rbp),%rax
	48 8b 8d d8 ef ff ff 	mov    -0x1028(%rbp),%rcx
	48 39 c8             	cmp    %rcx,%rax
	0f 84 0d 00 00 00    	je     ADDR <Sql_Client_TSqlDirectConnection_Close+0x5c8>
	48 83 c0 01          	add    $0x1,%rax
	48 89 45 e8          	mov    %rax,-0x18(%rbp)
	e9 72 fe ff ff       	jmp    ADDR <Sql_Client_TSqlDirectConnection_Close+0x43a>
	48 83 c0 01          	add    $0x1,%rax
	48 89 45 e8          	mov    %rax,-0x18(%rbp)
	48 8d bd e0 f1 ff ff 	lea    -0xe20(%rbp),%rdi
	e8 d7 52 06 00       	call   ADDR <_PushExcFrame>
	48 8d bd e0 f1 ff ff 	lea    -0xe20(%rbp),%rdi
	e8 36 04 04 00       	call   ADDR <_blaise_setjmp>
	85 c0                	test   %eax,%eax
	0f 85 5e 00 00 00    	jne    ADDR <Sql_Client_TSqlDirectConnection_Close+0x64e>
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_Close+0x5f5>
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	49 83 c2 10          	add    $0x10,%r10
	4d 8b 12             	mov    (%r10),%r10
	41 52                	push   %r10
	4c 89 d7             	mov    %r10,%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 c9 ef 04 00       	call   ADDR <_ClassAddRef>
	48 83 c4 08          	add    $0x8,%rsp
	41 5a                	pop    %r10
	4c 89 d0             	mov    %r10,%rax
	48 89 85 88 ef ff ff 	mov    %rax,-0x1078(%rbp)
	4c 89 d7             	mov    %r10,%rdi
	48 8b 07             	mov    (%rdi),%rax
	48 8b 80 80 00 00 00 	mov    0x80(%rax),%rax
	ff d0                	call   *%rax
	48 8b bd 88 ef ff ff 	mov    -0x1078(%rbp),%rdi
	e8 5e d8 04 00       	call   ADDR <_ClassRelease>
	48 c7 85 88 ef ff ff 	movq   $0x0,-0x1078(%rbp)
	00 00 00 00 
	e8 05 53 06 00       	call   ADDR <_PopExcFrame>
	e9 c7 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_Close+0x715>
	e8 34 6a 06 00       	call   ADDR <_CurrentException>
	50                   	push   %rax
	48 83 ec 08          	sub    $0x8,%rsp
	e8 f1 52 06 00       	call   ADDR <_PopExcFrame>
	48 83 c4 08          	add    $0x8,%rsp
	41 5f                	pop    %r15
	4c 89 ff             	mov    %r15,%rdi
	48 8d 35 2a 51 08 00 	lea    0x8512a(%rip),%rsi        # ADDR <typeinfo_SysUtils_Exception>
	e8 38 6b 06 00       	call   ADDR <_IsInstance>
	85 c0                	test   %eax,%eax
	0f 85 05 00 00 00    	jne    ADDR <Sql_Client_TSqlDirectConnection_Close+0x67f>
	e9 89 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_Close+0x708>
	48 8b 7d e0          	mov    -0x20(%rbp),%rdi
	e8 0f d8 04 00       	call   ADDR <_ClassRelease>
	4c 89 7d e0          	mov    %r15,-0x20(%rbp)
	48 8d bd e0 ef ff ff 	lea    -0x1020(%rbp),%rdi
	e8 1b 52 06 00       	call   ADDR <_PushExcFrame>
	48 8d bd e0 ef ff ff 	lea    -0x1020(%rbp),%rdi
	e8 7a 03 04 00       	call   ADDR <_blaise_setjmp>
	85 c0                	test   %eax,%eax
	0f 85 20 00 00 00    	jne    ADDR <Sql_Client_TSqlDirectConnection_Close+0x6cc>
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_Close+0x6b1>
	e8 98 52 06 00       	call   ADDR <_PopExcFrame>
	48 8b 7d e0          	mov    -0x20(%rbp),%rdi
	e8 d8 d7 04 00       	call   ADDR <_ClassRelease>
	48 c7 45 e0 00 00 00 	movq   $0x0,-0x20(%rbp)
	00 
	e9 37 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_Close+0x703>
	e8 b6 69 06 00       	call   ADDR <_CurrentException>
	50                   	push   %rax
	48 83 ec 08          	sub    $0x8,%rsp
	e8 73 52 06 00       	call   ADDR <_PopExcFrame>
	48 83 c4 08          	add    $0x8,%rsp
	48 8b 7d e0          	mov    -0x20(%rbp),%rdi
	48 83 ec 08          	sub    $0x8,%rsp
	e8 ab d7 04 00       	call   ADDR <_ClassRelease>
	48 83 c4 08          	add    $0x8,%rsp
	48 c7 45 e0 00 00 00 	movq   $0x0,-0x20(%rbp)
	00 
	5f                   	pop    %rdi
	e8 4f 69 06 00       	call   ADDR <_Reraise>
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_Close+0x703>
	e9 0d 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_Close+0x715>
	4c 89 ff             	mov    %r15,%rdi
	e8 3d 69 06 00       	call   ADDR <_Reraise>
	e9 00 00 00 00       	jmp    ADDR <Sql_Client_TSqlDirectConnection_Close+0x715>
	48 8b 7d f0          	mov    -0x10(%rbp),%rdi
	e8 79 d7 04 00       	call   ADDR <_ClassRelease>
	48 8b 7d e0          	mov    -0x20(%rbp),%rdi
	e8 70 d7 04 00       	call   ADDR <_ClassRelease>
	4c 8b bd d0 ef ff ff 	mov    -0x1030(%rbp),%r15
	48 89 ec             	mov    %rbp,%rsp
	5d                   	pop    %rbp
	c3                   	ret
