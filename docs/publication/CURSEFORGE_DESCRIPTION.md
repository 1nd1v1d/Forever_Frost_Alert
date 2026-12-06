# Forever Mage Procs

**Proc alerts for frost, arcane and fire mages in WoW Forever: see Fingers of Frost charges, Missile Barrage, Heating Up and Arcane Blast stacks at a glance.**

*Formerly **Forever Frost Alert**. Same addon, same settings: existing installations keep updating and keep their layout.*

**AI disclosure: All project-specific source code was generated exclusively by AI, following the maintainer's instructions.** Documentation and the project icon were also AI-generated. The addon itself does not run an AI model. Blizzard's client code and artwork are separate from this project's generated code.

## What you see

| Display | Spec | How it looks |
| --- | --- | --- |
| **Fingers of Frost** | Frost | Blue frost wings: left wing at one charge, both wings at two |
| **Missile Barrage** | Arcane | Purple Arcane Missiles wings; both light up while the proc is active |
| **Heating Up** | Fire | Spell icon with stack count and seconds left |
| **Arcane Blast** | Arcane | Spell icon with stack count and seconds left |

The wings use Blizzard's own proc overlay art, so they look like the Retail spell alerts. Spending a frost charge removes the right wing first; the left wing stays until the last charge is used or the buff expires.

## Know when a proc runs out

Choose how the wings show the remaining time:

- **Blinking (default):** steady while more than five seconds remain, then blinking faster and faster, from about one to four flashes per second. A refreshed proc becomes steady again.
- **Draining:** the wing empties from top to bottom over the full 15 seconds, like a loading bar running out.
- **Steady:** no timer effect, only the charges.

## Easy settings menu

Type **`/fiv`** outside combat. The movable window has:

- One tab each for **Wings**, **Heating Up** and **Arcane Blast**, with a checkbox to **show or hide** that display and its own **transparency** (0% fully visible, 100% invisible), **size** and **horizontal/vertical position**.
- On the wings tab: **spacing between the two wings** (for example, one wing on each side of the cooldown manager), **blinking** and **draining**.
- **Preview** shows all enabled displays together for five seconds with your current settings, so you see the whole layout; **Reset** restores the defaults.

Changes are saved immediately per character. The menu closes when combat starts. Updating keeps your existing settings.

The menu and chat messages follow your client's language: **German** on `deDE`, **English** on every other client.

## Good to know

- Standalone: no WeakAuras or other addon required.
- Mouse clicks pass through every display.
- Heating Up and Arcane Blast are placed relative to the wings, so moving or resizing the wings moves everything together. Transparency is set per display.
- No rotation helper, no numeric timer on the wings.

## Compatibility

**WoW Forever 1.60.1 only — interface 16001.**

**Public beta:** please report problems with your exact client build and the output of `/fiv status`.

## Installation

Install the Forever file, enable **Forever Mage Procs**, log in on your mage, type `/fiv` and click **Preview**.

For manual installation, extract the **ForeverIcyVeins** folder into:

```text
World of Warcraft/_forever_/Interface/AddOns/
```

Keep the folder name as it is. Restart WoW if a new folder is not detected; use `/reload` after an update.

## Commands

| Command | What it does |
| --- | --- |
| `/fiv` or `/fiv options` | Open settings |
| `/fiv help` | Show command help |
| `/fiv test` | Preview the frost wings (two charges, then one) |
| `/fiv test arcane` / `heatingup` / `arcaneblast` | Preview Missile Barrage / Heating Up / Arcane Blast |
| `/fiv blink on` / `off` | Enable / disable the expiry blink |
| `/fiv drain on` / `off` | Enable / disable draining (replaces blinking) |
| `/fiv gap 200` | Spacing between the wings; 0–600, default 145 |
| `/fiv scale 1.2` | Wing size, 0.5–2; `/fiv scale heatingup 1.5` or `arcaneblast` resizes an icon |
| `/fiv alpha 0.8` | Wing opacity, 0–1; `/fiv alpha heatingup 0.5` or `arcaneblast` sets an icon's opacity |
| `/fiv pos 0 -50` | Move the wings from screen center (positive X right, positive Y up) |
| `/fiv pos heatingup 0 80` | Move an icon (`heatingup` or `arcaneblast`) relative to the wings |
| `/fiv reset` | Restore defaults |
| `/fiv status` | Show version and settings |

If the preview works but Fingers of Frost never appears, type `/fiv spell auto` and `/reload` to restore the default buff ID (400670). `/fiv spell ID` is available for troubleshooting a different client buff ID.

## Support and source

[Report a bug](https://github.com/1nd1v1d/Forever_Frost_Alert/issues) · [Source code](https://github.com/1nd1v1d/Forever_Frost_Alert) · [Changelog](https://github.com/1nd1v1d/Forever_Frost_Alert/blob/main/CHANGELOG.md)

MIT-licensed project source. The in-game artwork is referenced from the WoW client and is not bundled. The project icon is original AI-generated branding and is not a gameplay screenshot. This independent addon is not affiliated with or endorsed by Blizzard Entertainment.
