.intel_syntax noprefix
.global _start

_start:

mov rdi, 2 
mov rsi, 1
mov rdx, 0
mov rax, 0x29
syscall

mov rdi, rax
mov rsi, offset sockaddr
mov rdx, 16
mov rax, 0x31
syscall

mov rsi, 0
mov rax, 0x32 
syscall

mov rcx, offset socket
mov [rcx], rdi

iterative:

mov rcx, offset socket
mov rdi, [rcx]
# restore the initial socket

mov rsi, 0
mov rdx, 0
mov rax, 0x2b
syscall # accept

mov rbx, rax # save the client socket

mov rax, 0x39
syscall # fork

cmp rax, 0
jne parent # parent goes back to the loop
jmp child

parent:
mov rdi, rbx
mov rax, 3
syscall # close the client fd
jmp iterative

child:
mov rcx, offset socket
mov rdi, [rcx]
mov rax, 3
syscall # close the initial fd

mov rdi, rbx
mov rsi, rsp
mov rdx, 512
mov rax, 0
syscall # read from the client

mov r9, rax # how much we read from the request

mov rsi, rsp
cmp BYTE PTR [rsi], 'G'
je GET

add rsi, 5
mov rbx, 0

loop1:
cmp BYTE PTR [rsi+rbx], ' '
je end1
inc rbx
jmp loop1

end1:
mov BYTE PTR [rsi+rbx], 0
mov rbx, rdi # save the first descriptor of the client

mov rdi, rsi 
mov rsi, 1 
or rsi, 64
mov rdx, 511
mov rax, 2
syscall # open the file sent by the client

mov r10, rsp
dec r10
loop2:
inc r10
cmp BYTE PTR [r10] , '\r'
jne loop2
cmp BYTE PTR [r10+1] , '\n'
jne loop2
cmp BYTE PTR [r10+2] , '\r'
jne loop2
cmp BYTE PTR [r10+3] , '\n'
jne loop2

add r10, 4

mov rdx, r10
sub rdx, rsp
sub r9, rdx

mov rdi, rax # file to open
mov rsi, r10
mov rdx, r9
mov rax, 1
syscall # write to the file the content

mov rax, 3
syscall 

mov rdi, rbx
mov rbx, rdx # how many bytes we read
mov rsi, offset message
mov rdx, 19
mov rax, 1
syscall

mov rax, 3
syscall

mov rdi, 0
mov rax, 60
syscall

GET:

add rsi, 4
mov rbx, 0

loop3:
cmp BYTE PTR [rsi+rbx], ' '
je end3
inc rbx
jmp loop3

end3:
mov BYTE PTR [rsi+rbx], 0
mov rbx, rdi # save the first descriptor of the client

mov rdi, rsi 
mov rsi, 0
mov rax, 2
syscall # open the file sent by the client

mov rdi, rax # file to open
mov rsi, rsp
mov rdx, 256
mov rax, 0
syscall

mov rdx, rax # how many bytes we read

mov rax, 3
syscall 

mov rdi, rbx
mov rbx, rdx # how many bytes we read
mov rsi, offset message
mov rdx, 19
mov rax, 1
syscall

mov rsi, rsp
mov rdx, rbx
mov rax, 1
syscall

mov rax, 3
syscall

mov rdi, 0
mov rax, 60
syscall

.section .data
sockaddr:
        .2byte 2
        .2byte 0x5000
        .4byte 0
        .8byte 0
message:
        .string "HTTP/1.0 200 OK\r\n\r\n"
socket:
        .byte 0
content:
        .string "Content-Length"