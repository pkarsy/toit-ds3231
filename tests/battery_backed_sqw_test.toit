// Copyright (C) 2026 Toit contributors.
// Use of this source code is governed by a Zero-Clause BSD license that can
// be found in the LICENSE file.

import serial
import ds3231 show Ds3231
import expect show *

/** In-memory registers, so that the driver can run without hardware. */
class FakeRegisters extends serial.Registers:
  mem/ByteArray := ByteArray 0x20
  read-bytes register/int count/int -> ByteArray: return mem[register .. register + count]
  write-bytes register/int data/ByteArray -> none:
    data.size.repeat: mem[register + it] = data[it]

class FakeDevice implements serial.Device:
  regs/FakeRegisters := FakeRegisters
  registers -> serial.Registers: return regs
  read amount/int -> ByteArray: return #[]
  write bytes/ByteArray -> none:
  transfer bytes/ByteArray --read/bool=false -> ByteArray?: return null
  is-closed -> bool: return false
  close -> none:

CONTROL-REGISTER_ ::= 0x0e
BBSQW-BIT_ ::= 0b0100_0000

main:
  device := FakeDevice
  rtc := Ds3231 device
  // Set an unrelated bit, to check that it isn't touched.
  device.regs.mem[CONTROL-REGISTER_] = 0b0000_0100

  rtc.enable-battery-backed-sqw
  expect-equals 0b0100_0100 device.regs.mem[CONTROL-REGISTER_]

  rtc.disable-battery-backed-sqw
  expect-equals 0b0000_0100 device.regs.mem[CONTROL-REGISTER_]
