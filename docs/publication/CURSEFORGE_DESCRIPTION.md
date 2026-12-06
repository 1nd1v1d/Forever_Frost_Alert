# Forever Frost Alert

**Track your Fingers of Frost charges and Missile Barrage procs at a glance.**

**AI disclosure: All project-specific source code was generated exclusively by AI, following the maintainer's instructions.** Documentation and the project icon were also AI-generated. The addon itself does not run an AI model. Blizzard's client code and artwork are separate from this project's generated code.

Forever Frost Alert gives your mage a clear, Retail-style visual cue for **Fingers of Frost** in **World of Warcraft: Forever**. Glowing frost wings show how many charges remain. Open **`/fiv`** to adjust transparency, size and position, and choose how the buff's remaining time is shown: blinking before expiry, or the icon draining over the whole duration.

## Charge display

| Fingers of Frost charges | Visible wings |
| --- | --- |
| No active buff | Neither wing |
| One charge | Left wing |
| Two charges | Left and right wings |

When you spend a charge, the right wing disappears first. The left wing stays until you spend the last charge or the buff expires.

## Arcane: Missile Barrage

Arcane mages get the same alert for **Missile Barrage** (buff IDs 400589 and 1326083), drawn in Blizzard's purple **Arcane Missiles** overlay art. The proc does not stack, so both wings light up together while it is active. Blinking, draining, spacing, size, transparency and position work exactly as for Fingers of Frost. Pick **Missile Barrage** in `/fiv` and click **Preview**, or type `/fiv test arcane`.

## Stack icons: Heating Up and Arcane Blast

Two small icons show the spell icon, current stack count and seconds left for **Heating Up** and **Arcane Blast**. Each has its own size and position: pick it in `/fiv`, adjust it with the sliders and click **Preview** (or use `/fiv test heatingup` / `/fiv test arcaneblast`).

## Expiry warning

With blinking enabled, the wings remain steady while more than five seconds remain. During the **last five seconds**, the visible wings begin blinking, accelerating from approximately **one to four flashes per second** as time runs out.

The warning follows the buff's actual remaining duration. If a new proc refreshes the buff to more than five seconds, the wings become steady again. Consuming the buff or letting it expire clears the alert.

**Prefer a draining icon?** Check **Icon drains over the whole duration** in `/fiv` (or use `/fiv drain on`). Instead of blinking, each frost icon empties step by step from top to bottom over the buff's full 15 seconds, like a loading bar running out. It replaces blinking while enabled, and the preview shows the effect in five seconds.

**Prefer a steady display?** Open `/fiv` and uncheck **Blink during the last 5 seconds**. The wings will still show your remaining charges, without blinking. The preference is saved per character.

## Settings menu

Type **`/fiv`** or **`/fiv options`** outside combat to open the movable settings window:

- Enable or disable the expiry blink, or switch to the draining icon.
- Set **transparency from 0% to 100%**: 0% is fully visible, 100% is invisible.
- Pick the **Wings**, **Heating Up** or **Arcane Blast** tab, then adjust its size and horizontal/vertical position with sliders. For the wings you also set the **spacing between the two charges**, for example to place one charge on each side of the built-in cooldown manager.
- Preview your current settings or restore defaults.

Changes are saved immediately per character. The menu closes when combat starts. Existing layout settings are preserved on update; blinking remains enabled by default and draining is off until you turn it on.

## Automatic language selection

The settings menu and chat messages automatically follow your **WoW client's language**:

- **German** on German clients (`deDE`).
- **English** on English clients (`enUS` / `enGB`).
- **English fallback** for other client languages.

No language setting is needed in the addon. The slash commands remain the same in every language.

## What it does

- Includes an in-game menu for blinking or draining, transparency, size, position and charge spacing.
- Saves your settings per character.
- Includes a five-second preview that demonstrates two charges, then one, using your current display and blink settings. The preview ends when combat begins.
- Allows mouse clicks through the display.
- Works as a standalone addon, with no aura framework or other separately installed addon required.
- Automatically uses German or English for the menu and chat messages, based on the client language.

## Compatibility

**WoW Forever 1.60.1 only — interface 16001.**

This addon tracks the **Fingers of Frost proc and its remaining charges** on your mage. The wings indicate charges, with an optional expiry warning. There is no timer, numeric counter or rotation helper.

**Public beta:** the settings window, charge spacing, draining icon and native display changes still need live-client verification. Please report problems with your exact client build and the output of `/fiv status`.

## Getting started

Install the Forever file, enable **Forever Frost Alert** and log in on your mage. Type `/fiv` outside combat to open settings, then click **Preview**.

For manual installation, extract the **ForeverIcyVeins** folder into:

```text
World of Warcraft/_forever_/Interface/AddOns/
```

The folder keeps its original name for compatibility. Do not rename it. Restart WoW if a newly installed folder is not detected; use `/reload` when updating an existing installation.

## Commands

| Command | What it does |
| --- | --- |
| `/fiv` or `/fiv options` | Open settings |
| `/fiv help` | Show command help |
| `/fiv test` | Preview two charges, then one, using your current settings |
| `/fiv test arcane` | Preview the Missile Barrage wings |
| `/fiv test heatingup` / `/fiv test arcaneblast` | Preview the Heating Up / Arcane Blast stack icon |
| `/fiv blink off` / `/fiv blink on` | Disable / enable the expiry blink |
| `/fiv drain on` / `/fiv drain off` | Enable / disable the draining icon (replaces blinking) |
| `/fiv gap 200` | Change the spacing between the two charges; range 0–600, default 145 |
| `/fiv scale 1.2` | Change the wings' size; range 0.5–2. `/fiv scale heatingup 1.5` / `/fiv scale arcaneblast 1.5` resizes a stack icon |
| `/fiv alpha 0.8` | Change opacity; range 0–1 |
| `/fiv pos 0 -50` | Move the wings relative to screen center; positive X moves right, positive Y moves up |
| `/fiv pos heatingup 0 80` | Move a stack icon (`heatingup` or `arcaneblast`) relative to the wings' center |
| `/fiv reset` | Restore defaults |
| `/fiv status` | Show the installed version and settings |

Change settings outside combat. The default layout is centered, at scale 1 and opacity 0.9.

If preview works but the proc does not appear, use `/fiv spell auto` to restore the default Fingers of Frost buff ID (400670), then `/reload`. The advanced `/fiv spell ID` command is available for troubleshooting a different client buff ID.

## Support and source

[Report a bug](https://github.com/1nd1v1d/Forever_Frost_Alert/issues) · [Source code](https://github.com/1nd1v1d/Forever_Frost_Alert) · [Changelog](https://github.com/1nd1v1d/Forever_Frost_Alert/blob/main/CHANGELOG.md)

MIT-licensed project source. The in-game artwork is referenced from the WoW client and is not bundled. The project icon is original AI-generated branding and is not a gameplay screenshot. This independent addon is not affiliated with or endorsed by Blizzard Entertainment.
