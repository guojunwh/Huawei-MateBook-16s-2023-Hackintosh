DefinitionBlock ("", "SSDT", 2, "HACK", "BAT0", 0x00000000)
{
    External (_SB_.PC00.LPCB.HWEC, DeviceObj)
    External (_SB_.PC00.LPCB.HWEC.ECAV, IntObj)
    External (_SB_.PC00.LPCB.HWEC.ECMT, MutexObj)
    External (_SB_.PC00.LPCB.HWEC.BAT0, DeviceObj)
    External (_SB_.PC00.LPCB.HWEC.BAT0.XBIX, MethodObj)
    External (_SB_.PC00.LPCB.HWEC.BAT0.XBST, MethodObj)

    Method (B1B2, 2, NotSerialized)
    {
        Return ((Arg0 | (Arg1 << 0x08)))
    }

    Scope (\_SB.PC00.LPCB.HWEC)
    {
        OperationRegion (ECRB, EmbeddedControl, 0x80, 0x30)
        Field (ECRB, ByteAcc, NoLock, Preserve)
        {
            Offset (0x01),
            EPW8,   8,
            EB08,   8,
            Offset (0x12),
            VL00,   8,
            VL01,   8,
            RC00,   8,
            RC01,   8,
            FC00,   8,
            FC01,   8,
            ST00,   8,
            ST01,   8,
            CC00,   8,
            CC01,   8,
            Offset (0x22),
            DC00,   8,
            DC01,   8,
            DV00,   8,
            DV01,   8,
            Offset (0x2A),
            CT00,   8,
            CT01,   8
        }

        Method (R8B, 1, Serialized)
        {
            Local0 = Acquire (ECMT, 0x03E8)
            If ((Local0 == Zero))
            {
                If (ECAV)
                {
                    Local1 = DerefOf (Arg0)
                    Release (ECMT)
                    Return (Local1)
                }
                Release (ECMT)
            }
            Return (Zero)
        }
    }

    Scope (\_SB.PC00.LPCB.HWEC.BAT0)
    {
        Name (BPK1, Package (0x15)
        {
            One,
            Zero,
            0xFFFFFFFF,
            0xFFFFFFFF,
            One,
            0xFFFFFFFF,
            Zero,
            Zero,
            0x64,
            0x00017318,
            Zero,
            Zero,
            Zero,
            Zero,
            0x0100,
            0x40,
            "MATEBOOK",
            "123456789",
            "LION",
            "Simplo",
            Zero
        })

        Name (PKG1, Package (0x04)
        {
            0xFFFFFFFF,
            0xFFFFFFFF,
            0xFFFFFFFF,
            0xFFFFFFFF
        })

        Method (_BIX, 0, Serialized)
        {
            If (!(_OSI ("Darwin")))
            {
                Return (XBIX ())
            }

            If (\_SB.PC00.LPCB.HWEC.ECAV)
            {
                Local7 = Acquire (\_SB.PC00.LPCB.HWEC.ECMT, 0x03E8)
                If ((Local7 == Zero))
                {
                    Local0 = B1B2 (\_SB.PC00.LPCB.HWEC.DV00, \_SB.PC00.LPCB.HWEC.DV01)
                    Local1 = B1B2 (\_SB.PC00.LPCB.HWEC.DC00, \_SB.PC00.LPCB.HWEC.DC01)
                    Local2 = B1B2 (\_SB.PC00.LPCB.HWEC.FC00, \_SB.PC00.LPCB.HWEC.FC01)
                    Local4 = B1B2 (\_SB.PC00.LPCB.HWEC.CT00, \_SB.PC00.LPCB.HWEC.CT01)
                    Release (\_SB.PC00.LPCB.HWEC.ECMT)

                    If ((Local0 && (Local1 && Local2)))
                    {
                        Local3 = ((Local2 * Local0) / 0x03E8)
                        BPK1 [0x02] = ((Local1 * Local0) / 0x03E8)
                        BPK1 [0x03] = Local3
                        BPK1 [0x05] = Local0
                        BPK1 [0x06] = ((Local3 * 0x0A) / 0x64)
                        BPK1 [0x07] = ((Local3 * 0x02) / 0x64)
                        BPK1 [0x08] = Local4
                        BPK1 [0x0B] = 0x0320
                        BPK1 [0x0A] = 0x251C
                    }
                }
            }

            Return (BPK1)
        }

        Method (_BST, 0, Serialized)
        {
            If (!(_OSI ("Darwin")))
            {
                Return (XBST ())
            }

            If (\_SB.PC00.LPCB.HWEC.ECAV)
            {
                Local7 = Acquire (\_SB.PC00.LPCB.HWEC.ECMT, 0x03E8)
                If ((Local7 == Zero))
                {
                    Local0 = B1B2 (\_SB.PC00.LPCB.HWEC.ST00, \_SB.PC00.LPCB.HWEC.ST01)
                    Local1 = B1B2 (\_SB.PC00.LPCB.HWEC.CC00, \_SB.PC00.LPCB.HWEC.CC01)
                    Local2 = B1B2 (\_SB.PC00.LPCB.HWEC.RC00, \_SB.PC00.LPCB.HWEC.RC01)
                    Local3 = B1B2 (\_SB.PC00.LPCB.HWEC.VL00, \_SB.PC00.LPCB.HWEC.VL01)
                    Local4 = \_SB.PC00.LPCB.HWEC.EB08
                    Local6 = \_SB.PC00.LPCB.HWEC.EPW8
                    Local7 = B1B2 (\_SB.PC00.LPCB.HWEC.DV00, \_SB.PC00.LPCB.HWEC.DV01)
                    Release (\_SB.PC00.LPCB.HWEC.ECMT)

                    Local5 = Zero
                    If ((Local6 & One))
                    {
                        If (((Local4 & 0x02) && ((0x40 & Local0) == Zero)))
                        {
                            Local5 |= 0x02
                        }
                        ElseIf (((0x40 & Local0) && (0x8000 & Local1)))
                        {
                            Local5 |= One
                        }
                    }
                    Else
                    {
                        Local5 |= One
                    }

                    If ((0x0300 & Local0))
                    {
                        Local5 |= 0x04
                    }

                    If ((Local1 >= 0x8000))
                    {
                        Local1 = (0xFFFF - Local1)
                        Local1 += One
                    }

                    If ((Local7 == Zero))
                    {
                        Local7 = 0x36B0
                    }

                    PKG1 [Zero] = Local5
                    PKG1 [One] = ((Local1 * Local7) / 0x03E8)
                    PKG1 [0x02] = ((Local2 * Local7) / 0x03E8)
                    PKG1 [0x03] = Local3
                }
            }

            Return (PKG1)
        }
    }
}
