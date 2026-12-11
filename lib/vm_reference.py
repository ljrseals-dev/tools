#!/usr/bin/env python3
"""Independent reference interpreter for Embedded Suite VMB1 VM v1."""
from __future__ import annotations
import argparse
import struct
import sys
import zlib
from pathlib import Path

MAGIC = b"VMB1"
VERSION = 1
MAX_PAYLOAD = 4096
STACK_SIZE = 256
INT32_MIN = -(2**31)
INT32_MAX = 2**31 - 1

class ImageError(Exception):
    pass

def load_image(path: str) -> bytes:
    data = Path(path).read_bytes()
    if len(data) < 12:
        raise ImageError("truncated VMB1 header")
    magic, length, version, crc = struct.unpack("<4sHHI", data[:12])
    if magic != MAGIC:
        raise ImageError("invalid VMB1 magic")
    if version != VERSION:
        raise ImageError(f"unsupported VMB1 version: {version}")
    if length == 0 or length > MAX_PAYLOAD:
        raise ImageError(f"invalid VMB1 payload length: {length}")
    if len(data) < 12 + length:
        raise ImageError("truncated VMB1 payload")
    payload = data[12:12 + length]
    if zlib.crc32(payload) & 0xFFFFFFFF != crc:
        raise ImageError("VMB1 CRC-32 mismatch")
    return payload

def execute(code: bytes) -> tuple[list[str], int]:
    stack: list[int] = []
    pc = 0
    out: list[str] = []
    halted = False
    error = ""
    while pc < len(code) and not halted and not error:
        opcode = code[pc]
        pc += 1
        if opcode == 0x00:  # HALT
            halted = True
            out.append("VM Halted.")
        elif opcode == 0x01:  # PUSH unsigned byte
            if pc >= len(code):
                error = "truncated instruction"
            elif len(stack) >= STACK_SIZE:
                error = "stack overflow"
            else:
                stack.append(code[pc])
                pc += 1
        elif opcode == 0x02:  # ADD checked signed 32-bit
            if len(stack) < 2:
                error = "stack underflow"
            else:
                lhs, rhs = stack[-2], stack[-1]
                total = lhs + rhs
                if total < INT32_MIN or total > INT32_MAX:
                    error = "signed 32-bit arithmetic overflow"
                else:
                    stack[-2:] = [total]
        elif opcode == 0x03:  # PRINT is non-destructive
            if not stack:
                error = "stack underflow"
            else:
                out.append(f"Output: {stack[-1]}")
        else:
            out.append(f"Unknown Opcode: 0x{opcode:02X}")
            error = "unknown opcode"
    if not halted and not error:
        error = "program ended without HALT"
    if error:
        out.append(f"VM Error: {error}")
        return out, 3
    return out, 0

def main(argv: list[str]) -> int:
    parser = argparse.ArgumentParser(description="Execute a VMB1 v1 image with the Python reference VM.")
    parser.add_argument("--quiet", action="store_true", help="emit only VM trace lines")
    parser.add_argument("image")
    args = parser.parse_args(argv)
    try:
        code = load_image(args.image)
    except (OSError, ImageError) as exc:
        if not args.quiet:
            print(f"wasm-eval: invalid image: {exc}", file=sys.stderr)
        return 2
    trace, status = execute(code)
    if not args.quiet:
        print(f"== VMB1 Python reference: {args.image} ==")
    for line in trace:
        print(line)
    return status

if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
