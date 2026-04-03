# Minimal HTTP Server (x86_64 Assembly)

Minimal HTTP server written in pure x86_64 assembly using Linux syscalls.

## Build

```bash
as -o program.o program.s
ld -o program program.o
```
## Run
```bash
./program
```
---
## Overview

TCP server (IPv4)
Uses socket, bind, listen, accept. 
Forks a process per connection. 
Handles basic HTTP requests. 
Supports GET and POST.
Reads and writes files directly

---

## Notes

Pure assembly (Intel syntax)
No libc
Direct syscalls only
