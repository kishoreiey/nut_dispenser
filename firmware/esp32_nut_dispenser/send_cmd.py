#!/usr/bin/env python3
"""Send a single test command (d, f, b, t <ms>, x) to ESP32 over /dev/ttyUSB0."""
import sys, time
import serial

cmd = " ".join(sys.argv[1:]) if len(sys.argv) > 1 else "f"
ser = serial.Serial()
ser.port = "/dev/ttyUSB0"
ser.baudrate = 115200
ser.timeout = 0.5
# Keep DTR/RTS low so opening the port does not hard-reset the ESP32
ser.dtr = False
ser.rts = False
ser.open()

time.sleep(0.2)
ser.reset_input_buffer()
print(f">>> Sending: {cmd}")
ser.write((cmd + "\n").encode())
ser.flush()

deadline = time.time() + 3.0
while time.time() < deadline:
    line = ser.readline().decode(errors="replace").strip()
    if line:
        print(f"<<< {line}")
ser.close()
