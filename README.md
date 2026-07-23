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

```bash
cd linux-hello
chmod +x linux-hello bin/*
./linux-hello
```

You will be asked for your sudo password (or fingerprint) during install steps.

## What the wizard does

1. Welcome  
2. Detect fingerprint USB (`06cb:*`) and webcam  
3. Install/refresh fingerprint stack; build **libfprint ≥ 1.94.10** if `06cb:0169` isn’t seen  
4. Install/configure Howdy (PPA `ubuntuhandbook1/howdy` on noble)  
5. PAM: short timeouts for face + fingerprint  
6. Optional enroll fingerprint + face  
7. Login UX: disable overlapping Howdy notices  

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
