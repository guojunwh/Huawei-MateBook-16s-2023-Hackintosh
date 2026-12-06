DefinitionBlock ("", "SSDT", 2, "HACK", "TPD0", 0x00000000)
{
    External (_SB_.PC00, DeviceObj)
    External (_SB_.PC00.I2C0, DeviceObj)
    External (_SB_.PC00.TPD0, DeviceObj)
    External (_SB_.PC00.TPD0.XSTA, MethodObj)
    External (_SB_.PC00.HIDG, BuffObj)
    External (_SB_.PC00.HIDD, MethodObj)
    External (GNUM, MethodObj)
    External (SHPO, MethodObj)
    External (TPDM, FieldUnitObj)
    External (TPDT, FieldUnitObj)

    Scope (\_SB.PC00.TPD0)
    {
        Method (_STA, 0, NotSerialized)
        {
            If (_OSI ("Darwin"))
            {
                Return (Zero)
            }
            Return (XSTA ())
        }
    }

    Scope (\_SB.PC00.I2C0)
    {
        Device (TPD0)
        {
            Name (_HID, "GXTP7863")
            Name (_CID, "PNP0C50")
            Name (_S0W, 0x03)
            Name (HID2, One)

            Name (SBFB, ResourceTemplate ()
            {
                I2cSerialBusV2 (0x005D, ControllerInitiated, 0x00061A80,
                    AddressingMode7Bit, "\\_SB.PC00.I2C0",
                    0x00, ResourceConsumer, , Exclusive,
                    )
            })

            Name (SBFG, ResourceTemplate ()
            {
                GpioInt (Level, ActiveLow, ExclusiveAndWake, PullDefault, 0x0000,
                    "\\_SB.GPI0", 0x00, ResourceConsumer, ,
                    )
                    {   // Pin list
                        0x0000
                    }
            })

            CreateWordField (SBFG, 0x17, INT1)

            Method (_INI, 0, NotSerialized)
            {
                If (_OSI ("Darwin"))
                {
                    INT1 = GNUM (0x0908000D)
                    If ((TPDM == Zero))
                    {
                        SHPO (0x0908000D, One)
                    }
                }
            }

            Method (_DSM, 4, Serialized)
            {
                If ((Arg0 == \_SB.PC00.HIDG))
                {
                    Return (\_SB.PC00.HIDD (Arg0, Arg1, Arg2, Arg3, HID2))
                }
                Return (Buffer (One) { 0x00 })
            }

            Method (_STA, 0, NotSerialized)
            {
                If (_OSI ("Darwin"))
                {
                    If ((TPDT != Zero))
                    {
                        Return (0x0F)
                    }
                }
                Return (Zero)
            }

            Method (_CRS, 0, NotSerialized)
            {
                Return (ConcatenateResTemplate (SBFB, SBFG))
            }
        }
    }
}
