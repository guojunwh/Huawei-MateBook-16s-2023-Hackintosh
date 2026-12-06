DefinitionBlock ("", "SSDT", 2, "HACK", "HWECQ", 0x00000000)
{
    External (XPNT, MethodObj)
    External (_SB_.PC00.LPCB.HWEC, DeviceObj)
    External (_SB_.PC00.LPCB.HWEC.XQB1, MethodObj)
    External (_SB_.PC00.LPCB.HWEC.XQA0, MethodObj)
    External (_SB_.PC00.LPCB.HWEC.XQA1, MethodObj)
    External (_SB_.PC00.LPCB.HWEC.XQA2, MethodObj)
    External (_SB_.PC00.LPCB.HWEC.XQA3, MethodObj)

    Method (BPNT, 0, NotSerialized)
    {
        If (!(_OSI ("Darwin")))
        {
            XPNT ()
        }
    }

    Scope (\_SB.PC00.LPCB.HWEC)
    {
        Method (_QB1, 0, NotSerialized)
        {
            If (!(_OSI ("Darwin")))
            {
                XQB1 ()
            }
        }

        Method (_QA0, 0, NotSerialized)
        {
            If (!(_OSI ("Darwin")))
            {
                XQA0 ()
            }
        }

        Method (_QA1, 0, NotSerialized)
        {
            If (!(_OSI ("Darwin")))
            {
                XQA1 ()
            }
        }

        Method (_QA2, 0, NotSerialized)
        {
            If (!(_OSI ("Darwin")))
            {
                XQA2 ()
            }
        }

        Method (_QA3, 0, NotSerialized)
        {
            If (!(_OSI ("Darwin")))
            {
                XQA3 ()
            }
        }
    }
}
