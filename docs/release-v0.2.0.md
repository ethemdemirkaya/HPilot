### HPilot speaks your language

HPilot now comes in **12 languages**: English, Türkçe, Deutsch, Français, Español, Italiano, Português, Polski, Русский, Українська, 中文 and 日本語. It follows the language of Windows; *Settings → Language* picks another one.

### Also new

- **Off** and **MAX** in the quick panel, and constant-speed sliders that work in every language.
- Full speed stays below the lock-up point on boards known to freeze at full duty (list from OmenMon-Reborn).
- Every hardware change is logged to `%APPDATA%\HPilot\hpilot.log` for troubleshooting.
- The installer no longer hangs on the driver download and has a dark, branded look.

### Downloads

| File | |
|---|---|
| `HPilot-0.2.0-setup.exe` | Installer with optional start with Windows and the signed PawnIO sensor driver. |
| `HPilot-0.2.0-portable-x64.zip` | Unpack and run `hpilot.exe`; settings stay next to it. |
| `SHA256SUMS.txt` | Checksums. |

The setup is not code-signed yet, so SmartScreen may warn the first time: *More info → Run anyway*.

Translations are in [`lang/`](../lang); corrections are welcome as pull requests.
