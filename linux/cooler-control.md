Here are the steps to set up CoolerControl on Debian.

**1. Get your sensors working first**
```bash
sudo apt update
sudo apt install lm-sensors
sudo sensors-detect          # press Enter to accept the defaults
sudo modprobe nct6775        # the usual driver for ASUS boards
echo nct6775 | sudo tee -a /etc/modules
sensors                      # check that fan RPMs show up
```
CoolerControl can only control the fans the kernel driver exposes.

**2. Add the CoolerControl repository and install it**

The project provides an official apt repository with .deb packages for Debian 12 (Bookworm) and Debian 13 (Trixie). The commands are:
```bash
sudo apt install curl apt-transport-https
curl -1sLf 'https://dl.cloudsmith.io/public/coolercontrol/coolercontrol/setup.deb.sh' | sudo -E bash
sudo apt update
sudo apt install coolercontrol
```
The commands above are the same ones described in the ubunlog guide. Piping a script into `sudo bash` runs it with full privileges. If you'd rather read it first, download it and open it before running it.

**3. Start the background service**
```bash
sudo systemctl enable --now coolercontrold
```
The `coolercontrold` daemon does the actual fan control. The GUI is only a front end for it.

**4. Open the app**

Launch **CoolerControl** from your application menu. You can also open `http://localhost:11987` in a browser, because the daemon serves the same interface. Then:
- Your motherboard fan channels appear as devices, for example `nct6798` with `fan1`, `fan2` and so on.
- Create a **Profile** (a fixed speed or a temperature-based curve).
- Assign that profile to each fan under its device.

**If something doesn't work**
- **No fan channels listed:** the driver isn't loaded (`sensors` shows nothing) or the BIOS header is in DC mode. Set it to PWM or Auto in the BIOS.
- **A fan ignores your changes:** turn off Q-Fan control for that header in the BIOS, because the firmware can override the OS.
- **Setup script fails on a Debian derivative:** the script reads `/etc/os-release`. If it fails, use the AppImage from the project's GitLab releases page instead, which needs no repository.

If any step errors out, paste the output and I'll help sort it out.

Sources:
- [CoolerControl on Debian (ubunlog)](https://en.ubunlog.com/coolercontrol/)
- [Control GPU/CPU Fan Speed with CoolerControl (UbuntuHandbook)](https://ubuntuhandbook.org/index.php/2024/10/gpu-fan-speed-coolercontrol/)
