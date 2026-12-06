DefinitionBlock ("", "SSDT", 2, "HACK", "FNKEYS", 0x00000000)
{
    External (_SB_.PC00.LPCB.HWEC, DeviceObj)
    External (_SB_.PC00.LPCB.PS2K, DeviceObj)
    External (_SB_.PC00.LPCB.HWEC.XQ0D, MethodObj)
    External (_SB_.PC00.LPCB.HWEC.XQ10, MethodObj)
    External (_SB_.PC00.LPCB.HWEC.XQ12, MethodObj)
    External (_SB_.PC00.LPCB.HWEC.XQ13, MethodObj)

    Scope (\_SB.PC00.LPCB.HWEC)
    {
        // F4: Mute -> PS/2 e0 20 (ADB 0x4a, macOS Mute)
        Method (_Q0D, 0, NotSerialized)
        {
            If (_OSI ("Darwin"))
            {
                Notify (\_SB.PC00.LPCB.PS2K, 0x0420)
            }
            Else
            {
                XQ0D ()
            }
        }

        // F7: Mic Mute -> PS/2 0x68 (ADB 0x40, F17) for future mic driver / Shortcuts binding
        Method (_Q10, 0, NotSerialized)
        {
            If (_OSI ("Darwin"))
            {
                Notify (\_SB.PC00.LPCB.PS2K, 0x0368)
            }
            Else
            {
                XQ10 ()
            }
        }

        // F9: Wi-Fi -> PS/2 0x67 (ADB 0x6a, F16) for macOS Shortcuts Wi-Fi toggle binding
        Method (_Q12, 0, NotSerialized)
        {
            If (_OSI ("Darwin"))
            {
                Notify (\_SB.PC00.LPCB.PS2K, 0x0367)
            }
            Else
            {
                XQ12 ()
            }
        }

        // F10: |M| -> PS/2 e0 09 (ADB 0x83, Launchpad)
        Method (_Q13, 0, NotSerialized)
        {
            If (_OSI ("Darwin"))
            {
                Notify (\_SB.PC00.LPCB.PS2K, 0x0409)
            }
            Else
            {
                XQ13 ()
            }
        }
    }
}
