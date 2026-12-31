"""Started by Claude Code. Passes MCP messages between it and the running assistant."""
import socket, sys, threading
s = socket.socket(socket.AF_UNIX); s.connect(sys.argv[1])
def back():
    for line in s.makefile():
        print(line, end="", flush=True)
threading.Thread(target=back, daemon=True).start()
for line in sys.stdin:
    s.sendall(line.encode())
