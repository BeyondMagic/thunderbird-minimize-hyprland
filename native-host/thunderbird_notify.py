#!/usr/bin/env python3

import json
import struct
import subprocess
import sys
import os

def get_message():
    """Read a message from stdin and decode it."""
    raw_length = sys.stdin.buffer.read(4)
    if not raw_length:
        return None
    message_length = struct.unpack('@I', raw_length)[0]
    message = sys.stdin.buffer.read(message_length).decode('utf-8')
    return json.loads(message)

def send_message(message):
    """Encode and send a message to stdout."""
    encoded_message = json.dumps(message).encode('utf-8')
    sys.stdout.buffer.write(struct.pack('=I', len(encoded_message)))
    sys.stdout.buffer.write(encoded_message)
    sys.stdout.buffer.flush()

def execute_command(command, args):
    """Execute a system command with the given arguments."""
    try:
        cmd = [command] + args
        result = subprocess.run(cmd, capture_output=True, text=True, timeout=10)
        return {
            "success": True,
            "returncode": result.returncode,
            "stdout": result.stdout,
            "stderr": result.stderr
        }
    except subprocess.TimeoutExpired:
        return {"success": False, "error": "Command timed out"}
    except FileNotFoundError:
        return {"success": False, "error": f"Command '{command}' not found"}
    except Exception as e:
        return {"success": False, "error": str(e)}

def main():
    """Main native messaging loop."""
    while True:
        try:
            message = get_message()
            if message is None:
                break
            
            command = message.get("command")
            args = message.get("args", [])
            
            if command:
                result = execute_command(command, args)
                send_message(result)
            else:
                send_message({"success": False, "error": "No command specified"})
                
        except Exception as e:
            send_message({"success": False, "error": str(e)})
            break

if __name__ == "__main__":
    main()
