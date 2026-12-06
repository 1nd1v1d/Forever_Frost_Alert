# Forever Mage Procs 0.5.1 — Beta

**AI disclosure: All project-specific source code was generated exclusively by AI, following the maintainer's instructions.** Documentation and the project icon were also AI-generated. The addon itself does not run an AI model.

**Forever Frost Alert is now Forever Mage Procs.** Same addon, same `ForeverIcyVeins` folder: your settings carry over.

## What's new

- **Clearer settings window:** one tab each for **Wings**, **Heating Up** and **Arcane Blast**, each with its own **transparency**, **size** and **position** and a short explanation. Charge spacing, blinking and draining only show on the wings tab.
- **Show or hide each display** with a checkbox on its tab, for example to turn off Arcane Blast on a frost mage.
- **Preview** shows the wings and both stack icons together, so you see the whole layout at once. `/fiv test <name>` still previews a single display.
- **Heating Up** and **Arcane Blast** can now be resized and faded individually: `/fiv scale heatingup 1.5`, `/fiv alpha arcaneblast 0.5`. Both start with the transparency you had set before.

## Included since 0.5.0

- Frost wings for **Fingers of Frost** (buff ID 400670): left wing at one charge, both at two.
- Purple arcane wings for **Missile Barrage** (buff IDs 400589 and 1326083).
- Stack icons for **Heating Up** and **Arcane Blast** with stack count and seconds left.
- Expiry warning: accelerating blink in the last five seconds, or a wing that drains over the full 15 seconds.
- Settings save immediately per character; the menu closes when combat starts. Menu and chat follow the client language (German or English).

**Compatibility:** WoW Forever 1.60.1, interface 16001. Extract the `ForeverIcyVeins` folder into `_forever_/Interface/AddOns/` and enable **Forever Mage Procs**. Restart WoW after updating, since the stack icons now use their own native containers.

**Download:** `ForeverMageProcs-0.5.1-forever.zip` is the installable addon. The `.sha256` file is its checksum. GitHub's automatic source archives are for development.

**Beta status:** the new menu and per-icon containers need live-client verification. Automated Lua/API-contract tests do not replace in-game testing.

[Report an issue](https://github.com/1nd1v1d/Forever_Frost_Alert/issues) with your client build, `/fiv status` output and reproduction steps.
