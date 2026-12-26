<p align="center">
  <img src="banner-key.png" width="800" alt="windows key grabber banner">
</p>

# Windows Product Key Retrieval

![Version](https://img.shields.io/badge/version-2.0-blue)
![Platform](https://img.shields.io/badge/Windows-95%20through%2011-0078D4)
![License](https://img.shields.io/badge/license-MIT-green)

A lightweight collection of Windows product key and licensing utilities spanning three generations of Windows operating systems. Originally developed in 2018, the project was expanded in 2026 to support historical and modern Windows licensing mechanisms.

---

## Author & License

**Bernard Avenatti**  
LinkedIn: https://www.linkedin.com/in/avenatti/

Provided under the **MIT License**. Copyright (c) 2022–2026 Bernard Avenatti.

---

## Available Scripts

| Script | Language | Retrieval Method |
|---|---|---|
| `GetVeryLegacyKey.bat` | Batch | Plaintext registry retrieval |
| `GetLegacyKey.vbs` | VBScript | Registry product key decoding |
| `GetModernKey.ps1` | PowerShell | Native CIM/WMI licensing interfaces |

## Compatibility Matrix

| Operating System | Batch | VBScript | PowerShell |
|---|:---:|:---:|:---:|
| Windows 95 | ⚠️ | ❌ | ❌ |
| Windows 98 / SE | ✅ | ❌ | ❌ |
| Windows ME | ✅ | ❌ | ❌ |
| Windows 2000 | ❌ | ✅ | ❌ |
| Windows XP | ❌ | ✅ | ❌ |
| Windows Vista | ❌ | ✅ | ❌ |
| Windows 7 | ❌ | ✅ | ⚠️ |
| Windows 8 | ❌ | ⚠️ | ❌ |
| Windows 8.1 | ❌ | ⚠️ | ⚠️ |
| Windows 10 | ❌ | ⚠️ | ✅ |
| Windows 11 | ❌ | ⚠️ | ✅ |
| Windows 2000 Server | ❌ | ✅ | ❌ |
| Windows Server 2003 | ❌ | ✅ | ❌ |
| Windows Server 2008 | ❌ | ✅ | ❌ |
| Windows Server 2008 R2 | ❌ | ✅ | ⚠️ |
| Windows Server 2012 / R2 | ❌ | ⚠️ | ⚠️ |
| Windows Server 2016 | ❌ | ⚠️ | ✅ |
| Windows Server 2019 | ❌ | ⚠️ | ✅ |
| Windows Server 2022 | ❌ | ⚠️ | ✅ |
| Windows Server 2025 | ❌ | ⚠️ | ✅ |

**Legend:** ✅ Expected compatibility · ⚠️ Limited or conditional compatibility · ❌ Unsupported

Compatibility ratings are based on implementation characteristics and have not been independently validated across all operating systems.

## Feature Comparison

| Feature | Batch | VBScript | PowerShell |
|---|:---:|:---:|:---:|
| Plaintext product key retrieval | ✅ | ❌ | ❌ |
| Encoded registry product key retrieval | ❌ | ✅ | ❌ |
| Firmware OEM product key retrieval | ❌ | ❌ | ✅ |
| Operating system information | ✅ | ❌ | ✅ |
| Activation and license status | ❌ | ❌ | ✅ |
| License channel identification | ❌ | ❌ | ✅ |
| Product key masking | ❌ | ❌ | ✅ |
| JSON output | ❌ | ❌ | ✅ |

## Quick Start

**Windows 98/ME — Batch**

```bat
GetVeryLegacyKey.bat
```

**Legacy Windows — VBScript**

```cmd
wscript GetLegacyKey.vbs
```

**Modern Windows — PowerShell 5.1+**

```powershell
.\GetModernKey.ps1
```

## PowerShell Options

| Argument | Description |
|---|---|
| `-ShowKey` | Display the complete firmware OEM key. |
| `-OEMOnly` | Display firmware licensing information only. |
| `-ActivationOnly` | Display activation information only. |
| `-Json` | Return structured JSON output. |
| `-Version` | Display utility version. |
| `-Help` | Display usage instructions. |

**Example:**

```powershell
.\GetModernKey.ps1 -ShowKey
```

## Known Limitations

- Windows 95 may return a product identifier rather than an installation key.
- Legacy VBScript decoding may return inaccurate or generic keys on Windows 8 and later.
- Modern digital licenses may not have a recoverable product key.
- Firmware OEM keys may differ from installed product keys.
- Interrupted Batch execution may leave a temporary registry export.

## Security and Privacy

All utilities perform read-only licensing queries and do not transmit information externally. PowerShell masks product keys by default. Avoid sharing unmasked keys or registry exports.

## Version History

| Version | Year | Description |
|---|---|---|
| 2.0 | 2026 | Added Batch and PowerShell implementations. |
| 1.0 | 2018 | Original VBScript implementation. |

## License

MIT License — Copyright © 2018–2026 Bernard Avenatti.

