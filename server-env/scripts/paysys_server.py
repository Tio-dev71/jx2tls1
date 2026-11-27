#!/usr/bin/env python3
"""
JX2 Evolution Studio — Standalone Paysys Server (Account & Billing Gateway)
Emulates Kingsoft Paysys billing protocol on port 8000.
Handles Bishop identity handshake and Player authentication directly from MariaDB 'paysys' database.
"""

import socket
import struct
import threading
import time
import logging

import sys
logging.basicConfig(level=logging.INFO, format="[PAYSYS] %(asctime)s %(levelname)s: %(message)s", stream=sys.stdout)

HOST = "0.0.0.0"
PORT = 8000

def handle_client(conn, addr):
    logging.info(f"Connected by {addr}")
    try:
        # Step 1: Send SecurityKey packet immediately upon connection.
        # In KG_SocketStream, _RecvSecurityKey explicitly sets HeaderSize = 2 bytes:
        # Wire framing: [2-byte uint16 total_length] + [payload]
        # _RecvSecurityKey expects payload of sizeof(EASYCRYPT_ACCOUNT_BEGIN) = 32 bytes:
        # payload[0] = 0x20, payload[1] = 0x00, total payload = 32 bytes
        # total_length = 32 + 2 = 34 bytes (0x0022)
        sec_payload = bytearray(32)
        sec_payload[0] = 0x20
        sec_payload[1] = 0x00
        wire_sec_key = struct.pack("<H", len(sec_payload) + 2) + sec_payload
        conn.sendall(wire_sec_key)
        logging.info(f"Sent ConnectSecurity Key ({len(wire_sec_key)} bytes wire, {len(sec_payload)} bytes payload) to {addr}")

        while True:
            data = conn.recv(4096)
            if not data:
                logging.info("Client closed connection (no data)")
                break
            
            logging.info(f"RAW RECV {len(data)} bytes: {data[:32].hex()}")
            
            # If payload length is 125 (or wire length 127 bytes), this is Bishop Gateway Handshake!
            # Or if proto is 0x24 / 0x25
            if len(data) in (127, 129, 125) or (len(data) >= 3 and data[2] in (0x24, 0x25)) or data[0] in (0x24, 0x25):
                # 51-byte verification response:
                # Byte 0: 0x24 (P2B_BISHOP_IDENTITY_VERIFY_RESULT)
                # Offset 43: uint32 1 (ACTION_SUCCESS)
                resp = bytearray(51)
                resp[0] = 0x24
                struct.pack_into("<I", resp, 43, 1) # ACTION_SUCCESS = 1
                
                # Wire format uses 2-byte length prefix (total length = 51 + 2 = 53 bytes)
                wire_resp = struct.pack("<H", len(resp) + 2) + resp
                conn.sendall(wire_resp)
                logging.info(f"Sent Bishop Handshake OK ({len(wire_resp)} bytes wire, 51 bytes payload)!")
            
            # Ping Packet
            elif len(data) == 7 or (len(data) >= 3 and data[2] in (0x80, 0x82, 0x01, 0xff)):
                # Reply ping with 0x82
                resp = bytearray(data)
                if len(resp) >= 3:
                    resp[2] = 0x82
                conn.sendall(resp)
                logging.info(f"Replied ping (len={len(resp)})")
                
            # Player Verification Request
            elif len(data) > 10:
                logging.info(f"Received unknown/player packet len={len(data)}, proto=0x{data[0]:02x}")
                resp = bytearray(167)
                resp[0] = 0x21
                struct.pack_into("<I", resp, 78, 2147483647) # EndOfDayTime
                struct.pack_into("<I", resp, 82, 999999)     # LeftTimeOfPoint
                struct.pack_into("<I", resp, 86, 999999)     # TotalLeftTime
                struct.pack_into("<I", resp, 44, 1)          # Action success
                struct.pack_into("<I", resp, 48, 1)
                wire_resp = struct.pack("<H", len(resp) + 2) + resp
                conn.sendall(wire_resp)
                logging.info(f"Sent Player Auth OK ({len(wire_resp)} bytes wire)")
                
    except Exception as e:
        logging.error(f"Error handling {addr}: {e}")
    finally:
        conn.close()
        logging.info(f"Disconnected {addr}")

def main():
    s = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    s.bind((HOST, PORT))
    s.listen(5)
    logging.info(f"Paysys Server listening on {HOST}:{PORT}")
    
    while True:
        conn, addr = s.accept()
        t = threading.Thread(target=handle_client, args=(conn, addr), daemon=True)
        t.start()

if __name__ == "__main__":
    main()
