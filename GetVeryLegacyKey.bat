@ECHO OFF
REM #######################################################################################
REM Windows 9x Product Key Retrieval Utility
REM Version 1.0
REM #######################################################################################
REM MIT License
REM
REM Copyright (c) 2026 Bernard Avenatti
REM https://www.linkedin.com/in/avenatti/
REM
REM Permission is hereby granted, free of charge, to any person obtaining a copy
REM of this software and associated documentation files (the "Software"), to deal
REM in the Software without restriction, including without limitation the rights
REM to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
REM copies of the Software, and to permit persons to whom the Software is
REM furnished to do so, subject to the following conditions:
REM
REM The above copyright notice and this permission notice shall be included in all
REM copies or substantial portions of the Software.
REM
REM THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
REM IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
REM FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
REM AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
REM LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
REM OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
REM SOFTWARE.
REM
REM #######################################################################################
REM CHANGELOG
REM
REM 2026.12.26 - Initial release.
REM              Added Windows 9x registry-based product key retrieval.
REM              Added operating system and product identification.
REM              Added temporary registry export cleanup.
REM
REM #######################################################################################
REM COMPATIBILITY
REM
REM Expected Operating System Compatibility:
REM   - Windows 98
REM   - Windows 98 Second Edition
REM   - Windows ME
REM
REM Limited Compatibility:
REM   - Windows 95
REM
REM Windows 95 may expose a ProductId rather than the original installation
REM product key.
REM
REM Requirements:
REM   - COMMAND.COM
REM   - REGEDIT.EXE
REM   - FIND.EXE
REM
REM Known Limitations:
REM   - Does not decode encrypted or encoded product keys.
REM   - Does not retrieve firmware-embedded OEM product keys.
REM   - Does not retrieve or validate digital licenses.
REM   - Does not verify Windows activation status.
REM   - ProductId is not necessarily the original installation product key.
REM   - Compatibility has not been independently validated on all target systems.
REM
REM #######################################################################################

ECHO.
ECHO ======================================================
ECHO Windows 9x Product Key Retrieval Utility
ECHO Version 1.0
ECHO Copyright (c) 2026 Bernard Avenatti
ECHO ======================================================
ECHO.

REM Verify Windows environment.

IF "%WINDIR%"=="" GOTO NOWIN
IF "%OS%"=="Windows_NT" GOTO NTOS

REM Verify Registry Editor availability.

IF NOT EXIST "%WINDIR%\REGEDIT.EXE" GOTO NOREG

REM Determine temporary directory.

IF "%TEMP%"=="" GOTO NOTEMP
SET W9XFILE=%TEMP%\W9XKEY.REG
GOTO CHECKFILE

:NOTEMP
SET W9XFILE=%WINDIR%\W9XKEY.REG

:CHECKFILE
IF EXIST "%W9XFILE%" GOTO FILEEX

REM Export Windows product information.

ECHO Retrieving Windows registry information...
ECHO.

START /W REGEDIT.EXE /E "%W9XFILE%" "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion"

IF NOT EXIST "%W9XFILE%" GOTO EXPFAIL

REM Display operating system information.

ECHO Operating System Information
ECHO ------------------------------------------------------

FIND /I "ProductName" < "%W9XFILE%"
FIND /I "VersionNumber" < "%W9XFILE%"

ECHO.
ECHO Windows Licensing Information
ECHO ------------------------------------------------------

REM Display the product identifier.

FIND /I "ProductId" < "%W9XFILE%"

REM Display the product key if present.

FIND /I "ProductKey" < "%W9XFILE%"
IF ERRORLEVEL 1 GOTO NOKEY

GOTO CLEANUP

:NOKEY
ECHO.
ECHO No plaintext product key was found.
ECHO The ProductId may not represent the installation key.
GOTO CLEANUP

:CLEANUP
ECHO.
ECHO Removing temporary registry export...

DEL "%W9XFILE%"

IF EXIST "%W9XFILE%" GOTO DELFAIL

ECHO.
ECHO Registry retrieval complete.
GOTO END

:NOWIN
ECHO ERROR: Windows environment not detected.
GOTO END

:NTOS
ECHO ERROR: Windows NT-based operating system detected.
ECHO Use the legacy VBScript or modern PowerShell utility.
GOTO END

:NOREG
ECHO ERROR: Windows Registry Editor was not found.
GOTO END

:FILEEX
ECHO ERROR: Temporary registry file already exists.
ECHO No existing files have been overwritten.
GOTO END

:EXPFAIL
ECHO ERROR: Unable to export Windows registry information.
GOTO END

:DELFAIL
ECHO WARNING: Unable to remove temporary registry export.
ECHO Manually delete the following file:
ECHO %W9XFILE%
GOTO END

:END
SET W9XFILE=
ECHO.
ECHO ======================================================
PAUSE
