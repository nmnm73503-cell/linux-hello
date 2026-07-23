# Linux Hello

**Fingerprint + face login setup for Linux (Windows Hello–style)**

Made by **mohamad443**

Interactive GUI wizard for Ubuntu 24.04 / Linux Mint 22 (noble) and similar desktops. Sets up:

- Fingerprint via `fprintd` / `libfprint` (including Synaptics `06cb:0169` when your distro’s libfprint is too old)
- Face unlock via [Howdy](https://github.com/boltgolt/howdy) (works with a normal RGB webcam; IR is better when available)
- Sensible PAM timeouts and Howdy UI tweaks so notices don’t cover the Login button

## Tested device

- HP 250 15.6 inch G10 Notebook PC  
- Synaptics fingerprint `06cb:0169`  
- HP True Vision FHD Camera (`/dev/video0`, RGB — no separate IR Hello camera)

## Quick start

**Option A — clone with git**

```bash
git clone https://github.com/nmnm73503-cell/linux-hello.git
cd linux-hello
chmod +x linux-hello bin/*
./linux-hello
```

**Option B — download ZIP from GitHub**

1. On the repo page click **Code → Download ZIP**
2. Extract it (folder is usually `linux-hello-main`)
3. In a terminal:

```bash
cd ~/Downloads/linux-hello-main   # adjust path if you extracted elsewhere
chmod +x linux-hello bin/*
./linux-hello
```

Needs a desktop session with **zenity** (`sudo apt install zenity` if missing).  

Run as your **normal user** (not `sudo ./linux-hello`). The wizard will ask for sudo only when installing packages.  
You will be asked for your sudo password (or fingerprint) during those steps.

## What the wizard does

**Setup mode**

1. Welcome  
2. Detect fingerprint USB (`06cb:*`) and webcam  
3. Install/refresh fingerprint stack; build **libfprint ≥ 1.94.10** if `06cb:0169` isn’t seen  
4. Install/configure Howdy (PPA `ubuntuhandbook1/howdy` on noble)  
5. PAM: short timeouts for face + fingerprint  
6. Optional enroll fingerprint + face  
7. Login UX: disable overlapping Howdy notices  

**Remove mode**

- Clear fingerprint enrollments only  
- Disable fingerprint login + remove fingerprint packages  
- Clear face models only  
- Disable face login + remove Howdy  
- Clear both enrollments  
- Remove everything Linux Hello configured  

Password login remains as a fallback. Reboot if login feels odd after a full remove.
## Known limits

- PAM is **sequential** (not true parallel Windows Hello). Face and fingerprint are both enabled with short timeouts.  
- RGB face unlock is less secure than IR Windows Hello.  
- Greeter may still need you to select the user / press Enter once so PAM can start; after that, biometrics can finish login without extra confirmation (`no_confirmation = true`).

## Credits

- **Author:** mohamad443  
- Howdy by boltgolt and contributors  
- libfprint / fprintd by the fprint project  

## License

MIT — see [LICENSE](LICENSE)
