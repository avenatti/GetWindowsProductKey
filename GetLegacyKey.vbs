' Fetch current windows product key from the registry utilizing VB Script
'
' MIT License
'
' Copyright (c) 2018 Bernard Avenatti
' https://www.linkedin.com/in/avenatti/
'
' Permission is hereby granted, free of charge, to any person obtaining a copy
' of this software and associated documentation files (the "Software"), to deal
' in the Software without restriction, including without limitation the rights
' to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
' copies of the Software, and to permit persons to whom the Software is
' furnished to do so, subject to the following conditions:
'
' The above copyright notice and this permission notice shall be included in all
' copies or substantial portions of the Software.
'
' THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
' IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
' FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
' AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
' LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
' OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
' SOFTWARE.

' #######################################################################################
' Compatibility
' #######################################################################################
'
' This legacy VBScript is designed to retrieve and decode Windows product keys
' using the traditional DigitalProductId registry encoding mechanism.
'
' Expected Client Operating System Compatibility:
'   - Windows 2000
'   - Windows XP
'   - Windows Vista
'   - Windows 7
'
' Expected Server Operating System Compatibility:
'   - Windows 2000 Server
'   - Windows Server 2003
'   - Windows Server 2008
'   - Windows Server 2008 R2
'
' Limited or Unreliable Compatibility:
'   - Windows 8
'   - Windows 8.1
'   - Windows 10
'   - Windows 11
'   - Windows Server 2012 and later
'
' Beginning with Windows 8, Microsoft introduced changes to product key encoding
' and activation mechanisms. This script may execute successfully on newer
' operating systems while returning inaccurate or generic product keys.
'
' Known Limitations:
'   - Does not retrieve firmware-embedded OEM product keys.
'   - Does not retrieve or validate digital licenses.
'   - Does not verify Windows activation status.
'   - Does not distinguish generic installation keys from purchased keys.
'   - Requires Windows Script Host and access to the Windows registry.
'   - VBScript is deprecated on modern Windows operating systems.
'
' Validation:
'   Compatibility is based on the underlying implementation and has not been
'   independently validated across all listed operating systems.
'
' #######################################################################################

Set shell = CreateObject("WScript.Shell")

MsgBox ConvertToKey(shell.RegRead("HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\DigitalProductId"))

Function ConvertToKey(Key)

Const offset = 52

i = 28
Chars = "BCDFGHJKMPQRTVWXY2346789"
Do
Cur = 0
x = 14
Do
Cur = Cur * 256
Cur = Key(x + offset) + Cur
Key(x + offset) = (Cur \ 24) And 255
Cur = Cur Mod 24

x = x - 1

Loop While x >= 0
i = i - 1
KeyOutput = Mid(Chars, Cur + 1, 1) & KeyOutput

If (((29 - i) Mod 6) = 0) And (i <> -1) Then
i = i - 1
KeyOutput = "-" & KeyOutput
End If

Loop While i >= 0
ConvertToKey = KeyOutput

End Function
