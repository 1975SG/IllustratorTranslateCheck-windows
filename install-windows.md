# Windows install

This extension's code (HTML/CSS/JS/JSX) is the same as the macOS version — CEP panels are cross-platform by design. What differs on Windows is only where the extension gets linked into Adobe's CEP folder, and how `PlayerDebugMode` gets enabled (registry instead of `defaults write`).

1. Copy/clone this folder somewhere permanent.
2. Open an ordinary PowerShell prompt (no admin needed) in that folder and run:

   ```
   powershell -ExecutionPolicy Bypass -File .\install-windows.ps1
   ```

   This creates a directory junction at `%APPDATA%\Adobe\CEP\extensions\com.sgozel.translatecheck` pointing at this folder, and sets `PlayerDebugMode` under `HKCU\Software\Adobe\CSXS.9` through `.12`.
3. Restart Illustrator, then `Window > Extensions > Translate & Check`.

Note: editing `jsx/host.jsx` while the panel is open won't take effect — the ExtendScript engine loads it once at panel startup. Close and reopen the panel (toggle the `Window > Extensions` entry off/on) after any `host.jsx` edit.

**Not tested on an actual Windows machine** — there wasn't one available to verify this against. The junction + registry approach is the standard manual CEP dev-install method, but if it doesn't work, the usual fallback is Adobe's official ZXP packaging + an extension manager (e.g. ExManCmd or the Anastasiy Extension Manager) instead of a manual link.
