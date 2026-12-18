#!/usr/bin/env python3
"""dlm 0.0526 — 로컬 UDP DNS A 서버 (오프라인 게이트용).
사용: python3 tools/dns_server.py <port> <ip-A-B-C-D>
모든 A 질의에 지정 IPv4 로 응답한다. 종료는 SIGTERM/SIGINT."""
import socket, sys, struct

port = int(sys.argv[1])
ip = [int(x) for x in sys.argv[2].split('.')]
s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
s.bind(('127.0.0.1', port))
while True:
    try:
        q, addr = s.recvfrom(512)
    except OSError:
        break
    if len(q) < 12:
        continue
    tid = q[0:2]
    # 질문 이름 그대로 복사: offset 12 부터 0 까지
    p = 12
    while p < len(q) and q[p] != 0:
        p += 1 + q[p]
    qend = p + 1 + 4
    if qend > len(q):
        continue
    question = q[12:qend]
    ans = tid + b'\x81\x80' + b'\x00\x01' + b'\x00\x01' + b'\x00\x00' + b'\x00\x00'
    ans += question
    ans += b'\xc0\x0c' + b'\x00\x01' + b'\x00\x01' + b'\x00\x00\x00\x3c' + b'\x00\x04'
    ans += bytes(ip)
    s.sendto(ans, addr)
