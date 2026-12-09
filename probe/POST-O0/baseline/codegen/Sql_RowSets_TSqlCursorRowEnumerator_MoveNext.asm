
/home/lscoughlin/sql-jobs/POST-O0/blaise-sql/target/probe-work/out/plain-release.bin:     file format elf64-x86-64


Disassembly of section .text:

ADDR <Sql_RowSets_TSqlCursorRowEnumerator_MoveNext>:
	55                   	push   %rbp
	48 89 e5             	mov    %rsp,%rbp
	48 81 ec a0 00 00 00 	sub    $0xa0,%rsp
	4c 89 b5 68 ff ff ff 	mov    %r14,-0x98(%rbp)
	4c 89 ad 60 ff ff ff 	mov    %r13,-0xa0(%rbp)
	48 89 7d f8          	mov    %rdi,-0x8(%rbp)
	31 c0                	xor    %eax,%eax
	41 88 c6             	mov    %al,%r14b
	48 8b 4d f8          	mov    -0x8(%rbp),%rcx
	48 83 c1 19          	add    $0x19,%rcx
	48 0f b6 01          	movzbq (%rcx),%rax
	48 85 c0             	test   %rax,%rax
	0f 85 05 00 00 00    	jne    ADDR <Sql_RowSets_TSqlCursorRowEnumerator_MoveNext+0x3c>
	e9 13 00 00 00       	jmp    ADDR <Sql_RowSets_TSqlCursorRowEnumerator_MoveNext+0x4f>
	c7 c0 00 00 00 00    	mov    $0x0,%eax
	41 88 c6             	mov    %al,%r14b
	e9 18 00 00 00       	jmp    ADDR <Sql_RowSets_TSqlCursorRowEnumerator_MoveNext+0x62>
	e9 00 00 00 00       	jmp    ADDR <Sql_RowSets_TSqlCursorRowEnumerator_MoveNext+0x4f>
	4c 8b 55 f8          	mov    -0x8(%rbp),%r10
	4c 89 d7             	mov    %r10,%rdi
	e8 97 f5 ff ff       	call   ADDR <Sql_RowSets_TSqlCursorRowEnumerator_FetchNext>
	48 0f b6 c0          	movzbq %al,%rax
	41 88 c6             	mov    %al,%r14b
	49 0f b6 c6          	movzbq %r14b,%rax
	4c 8b b5 68 ff ff ff 	mov    -0x98(%rbp),%r14
	4c 8b ad 60 ff ff ff 	mov    -0xa0(%rbp),%r13
	48 89 ec             	mov    %rbp,%rsp
	5d                   	pop    %rbp
	c3                   	ret
