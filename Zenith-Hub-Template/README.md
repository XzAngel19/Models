# Zenith Hub GUI Template

A single-file, client-sided Roblox executor GUI modeled after the supplied dark **Kali Hub | Ilegal Soccer** reference, rebranded as **Zenith Hub**.

## Deliverables

- `ZenithHubTemplate.lua` — complete code-built GUI with no `require` or server dependency.
- `loader.lua` — remote executor loader for this branch.
- `assets/zenith-menu-emblem.png` — transparent 223×189 white star-and-orbit emblem cleaned from the separately supplied source.
- `assets/zenith-menu-wordmark.png` — transparent 291×234 lower Zenith Hub sticker isolated from the mockup.

Both PNGs are base64-bundled into `ZenithHubTemplate.lua`. Compatible executors write and register them automatically. No external image host is required.

## Visual layout

The fixed design canvas uses the mockup's native `1097×960` coordinate system and scales uniformly to the viewport:

- Main window: `661×831` at `(401, 65)`.
- Search: `150×33` at `(455, 1)` relative to the window.
- Tab strip: `631×38` at `(15, 39)` relative to the window.
- Main section bounds: `310` pixels on the left and `309` pixels on the right with the measured seven-pixel center gap.
- Keybinds overlay: `274×363` at `(31, 326)`, with a translucent dark fill and 28-pixel row cadence.
- Upper emblem: `(88, 47)`, `290×260`; lower extracted sticker: `(72, 690)`, native `291×234`.
- The main content uses two independently scrolling columns and visible, translucent emblem/title watermarks.
- Navigation is exactly `Main`, `Visuals`, and `Config`.
- The reference canvas remains at true 1:1 size on large displays and only scales down automatically when the viewport is smaller than `1097×960`.

## Functional behavior

- Drag the main window by its title and drag the Keybinds overlay by its header.
- Minimize with `—`; unload with `×` or **Unload GUI**.
- `RightShift` shows/hides the main menu by default while leaving enabled keybind hints visible.
- Click any displayed key label, then press a replacement key. `Escape` clears it.
- Toggle controls respond to assigned keys; disabled controls keep their bright-white labels exactly like the mockup, including the complete `Template3 (%)` text.
- Sliders use the measured 18-pixel tracks and support mouse/touch dragging; cycle selectors use the measured compact field cadence.
- Search filters controls and section visibility on all tabs.
- The overlay displays `Template1` through `Template11` in the exact reference order while remaining connected to real toggle bindings.
- **Show Keybinds Overlay** actually controls the separate translucent overlay.
- Decorative stickers, control key labels, notifications, UI scale, and menu key are configurable.
- Save, load, reset, and debounced auto-save use executor file APIs when available.
- Re-execution removes the previous copy and all global input connections are cleaned on unload.
- Main and Visuals options are intentionally UI-only placeholders.

## Run in an executor

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/XzAngel19/Models/arena/cbc36148-models/Zenith-Hub-Template/ZenithHubTemplate.lua", true))()
```

Or execute `loader.lua`.

## Run in Roblox Studio

1. Create a `LocalScript` under `StarterPlayer > StarterPlayerScripts` or `StarterGui`.
2. Paste all of `ZenithHubTemplate.lua`.
3. Start **Play Solo**.

Studio does not expose `writefile`/`getcustomasset`. The GUI keeps its full layout and uses code-drawn branding fallbacks. To show the exact PNGs in Studio, upload the two files and set their IDs in `Config.Assets` near the top of the script:

```lua
Assets = {
    Emblem = "rbxassetid://YOUR_EMBLEM_ID",
    Wordmark = "rbxassetid://YOUR_WORDMARK_ID",
},
```

## API

The returned table is also exposed as `getgenv().ZenithHubTemplate` in compatible executors.

```lua
local hub = getgenv().ZenithHubTemplate
hub:SetTab("Visuals")
hub:SetValue("Template27", true)
hub:SetMenuVisible(true)
hub:Save()
```

Available methods include `SetTab`, `GetValue`, `SetValue`, `SetMenuVisible`, `ToggleMenu`, `SetMinimized`, `ResetWindow`, `Save`, `Load`, `Reset`, `Notify`, `UpdateScale`, and `Destroy`.
