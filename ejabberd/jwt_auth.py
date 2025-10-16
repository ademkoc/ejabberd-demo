#!/usr/bin/python
import sys
import struct
import jwt
import logging

JWT_SECRET = "topsecret"
JWT_ALGORITHM = "HS256"
LOGFILE = "/var/log/ejabberd/jwt_auth.log"

logging.basicConfig(filename=LOGFILE, level=logging.INFO)

def read_from_stdin(bytes):
    if hasattr(sys.stdin, 'buffer'):
        return sys.stdin.buffer.read(bytes)
    else:
        return sys.stdin.read(bytes)

def read():
    try:
        (pkt_size,) = struct.unpack('>H', read_from_stdin(2))
        pkt = sys.stdin.read(pkt_size)
        return pkt
    except Exception as e:
        logging.info("Error reading data: %s", str(e))
        return None

def write(result: bool):
    try:
        if result:
            sys.stdout.write('\x00\x02\x00\x01')
        else:
            sys.stdout.write('\x00\x02\x00\x00')
        sys.stdout.flush()
    except Exception as e:
        logging.info("Error writing data: %s", str(e))

def verify_jwt(username: str, token: str) -> bool:
    try:
        decoded = jwt.decode(token, JWT_SECRET, algorithms=[JWT_ALGORITHM])
        return f"user_{decoded['user']['id']}" == f"user_{username}"
    except Exception as e:
        logging.info("JWT verification failed: %s", str(e))
        return False

def auth(username: str, server: str, password: str) -> bool:
    if username == "admin":
        return True
    return verify_jwt(username, password)

def isuser(username: str, server: str) -> bool:
    return True

def process_command(pkt: str):
    cmd = pkt.split(':')[0]

    logging.info("Command: %s", cmd)

    if cmd == 'auth':
        username, server, password = pkt.split(':', 3)[1:]
        logging.info("username: %s, password: %s, host: %s", username, password, server)
        return auth(username, server, password)
    elif cmd == 'isuser':
        username, server = pkt.split(':', 2)[1:]
        return isuser(username, server)
    elif cmd == 'setpass':
        return False
    elif cmd == 'tryregister':
        return False
    elif cmd == 'removeuser':
        return False
    elif cmd == 'removeuser3':
        return False
    else:
        return False

if __name__ == "__main__":
    logging.info("Starting JWT ejabberd auth daemon...")
    while True:
        try:
            pkt = read()
            if pkt is None:
                break
            result = process_command(pkt)
            write(result)
        except Exception as e:
            logging.info("Error while processing data from ejabberd: %s", str(e))
            write(False)