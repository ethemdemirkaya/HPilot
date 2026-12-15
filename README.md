<img src="assets/icon.png" width="72" alt="">

# HPilot

Fan, temperature, GPU power and keyboard lighting control for HP OMEN and Victus laptops. A small native Windows program written in Rust; no OMEN Gaming Hub required.

[Türkçe](#türkçe)

![Overview](docs/overview.png)

## What it does

- **Fan programs** with a curve editor: drag points, see the live temperature on the chart, set the fan mode and GPU power per program. Switches programs on battery by itself.
- **Automatic, constant, full speed or off**, with safeguards: if the sensors stop answering or the laptop gets too hot, control goes back to the firmware.
- **Taskbar readout** next to the clock, a tray icon that shows the temperature, and a quick panel one click away, with sliders for a constant speed. The readout looks for free space, also on taskbars customised with Windhawk.
- **Quick switching**: scroll over the taskbar readout to change the cooling mode, middle-click for full speed, or use Win+F9 (next mode), Win+F8 (full speed) and Win+F10 (quick panel).
- **GPU power** (base, raised, Dynamic Boost), hybrid/discrete graphics mode, display refresh rate.
- **Keyboard** backlight and four-zone colours with presets.
- **OMEN key**: open HPilot, cycle fan programs or run any command.
- **hpilotctl**, a command-line tool for everything above plus CPU power limits, XMP and raw EC access.
- Imports fan programs, colours and preferences from **OmenMon**.
- English and Turkish, dark and light.

Features the BIOS of your model does not offer are hidden.

| Fans | Keyboard | Quick panel |
|---|---|---|
| ![Fans](docs/fans.png) | ![Keyboard](docs/keyboard.png) | ![Panel](docs/panel.png) |

## Install

Download `HPilot-x64.zip` from the releases, unpack it, right-click `install.ps1` and choose *Run with PowerShell*. It also installs the [PawnIO](https://pawnio.eu) sensor driver if it is missing. HPilot needs administrator rights, because the HP BIOS interface does.

On first start HPilot changes nothing. To run a fan program at every start, turn on *Start with Windows* and *Run the fan program at startup* in the settings.

Do not run HPilot alongside OmenMon or OMEN Gaming Hub's fan control: they would overrule each other. *Settings → OmenMon* imports its settings and closes it.

### Sensor driver

| | With [PawnIO](https://pawnio.eu) | BIOS only |
|---|---|---|
| Fan programs, GPU power, lighting | yes | yes |
| CPU and GPU temperature | yes | yes (ACPI and NVML) |
| Chipset, memory, storage sensors | yes | no |
| Measured fan speed | yes | estimated |
| Stopping the fans | yes | no |

PawnIO is signed, and the module HPilot loads into it can reach the two Embedded Controller ports and nothing else. Install it from the settings or with `winget install namazso.PawnIO`. OmenMon and others use WinRing0, which has a known vulnerability (CVE-2020-14979); HPilot uses that driver only if another program has already loaded it.

## Build

```
cargo build --release
cargo run --release -- --demo    # simulated laptop, no administrator rights
```

## How it stays small

- All hardware access happens on one thread, so a slow BIOS call cannot freeze the interface.
- Windows are created when opened and destroyed when closed. Drawing goes into a plain bitmap in memory: no Direct3D, no GPU driver in the process and no waking of the discrete GPU.
- Fan levels are written when they change and every 30 seconds, not on every tick. Fan speeds come from the Embedded Controller in well under a millisecond; the BIOS call for them took 340 ms on the machine it was measured on.

## Compatibility

Developed on a Victus 15-fa1xxx (board 8BC8). Other boards follow the mode tables of the Linux `hp-wmi` driver and the BIOS's own capability flags, but have not been tested. Please open an issue with the output of `hpilotctl info`. Keyboards with per-key RGB are not supported. Some BIOSes, the 8BC8 among them, accept the backlight command without acting on it; HPilot notices and says so.

Controlling fans by hand can overheat a laptop. Use at your own risk.

## Credits

The BIOS and EC interface was documented by Piotr Szczepański's [OmenMon](https://github.com/OmenMon/OmenMon), which HPilot is a successor to in spirit and whose work it derives from; hence the same licence, [GPL-3.0](LICENSE.md). Board quirks come from the Linux kernel. `assets/pawnio` contains a [PawnIO module](https://github.com/namazso/PawnIO.Modules) by namazso, LGPL-2.1.

HPilot is not affiliated with HP. OMEN and Victus are trademarks of HP.

## Türkçe

HP OMEN ve Victus dizüstüler için fan, sıcaklık, GPU gücü ve klavye ışığı denetimi. Rust ile yazılmış küçük bir Windows uygulaması; OMEN Gaming Hub gerekmez.

**Kurulum:** Sürümler sayfasından `HPilot-x64.zip` dosyasını indirip aç, `install.ps1` dosyasına sağ tıklayıp *PowerShell ile çalıştır* de. HP BIOS arayüzü yönetici yetkisi ister.

HPilot ilk açılışta hiçbir ayarı değiştirmez. Fan programının her açılışta başlaması için Ayarlar'da *Windows ile başlat* ve *Açılışta fan programını başlat* seçeneklerini aç. OmenMon kullanıyorsan *Ayarlar → OmenMon* bölümünden ayarlarını aktarıp onu kapatabilirsin; ikisi aynı anda çalışmamalı.

Kurulum betiği, tüm sensörler ve gerçek fan hızı için PawnIO sürücüsünü de kurar. O olmadan HPilot yalnızca BIOS üzerinden çalışır.
