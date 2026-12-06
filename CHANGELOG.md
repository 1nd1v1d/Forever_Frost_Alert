# Changelog

All project-specific source code was generated exclusively by AI, following the maintainer's instructions.

## 0.5.1 - 2026-12-06

- Renamed from **Forever Frost Alert** to **Forever Mage Procs**, since it now covers frost, arcane and fire. The addon folder stays `ForeverIcyVeins`, so settings carry over.
- Clearer settings window: one tab each for **Wings** (Fingers of Frost and Missile Barrage), **Heating Up** and **Arcane Blast**. Each tab has its own transparency, size and horizontal/vertical position plus a short explanation; charge spacing, blinking and draining only show on the wings tab.
- **Preview** in the settings window now shows the wings, Heating Up and Arcane Blast together, so you see the whole layout. `/fiv test <name>` still previews one display.
- Each display can be switched off with the **Show this display** checkbox on its tab: wings, Heating Up and Arcane Blast. Hidden displays are skipped in the preview too.
- **Heating Up** and **Arcane Blast** now have their own transparency, in the menu or with `/fiv alpha heatingup 0.5` / `/fiv alpha arcaneblast 0.5`. They start with the transparency you set before. Each icon now runs in its own native aura container.
- **Heating Up** and **Arcane Blast** stack icons can now be resized (50–200%), in the menu or with `/fiv scale heatingup 1.5` / `/fiv scale arcaneblast 1.5`.

## 0.5.0 - 2026-12-05

- Adds arcane support: the **Missile Barrage** proc (buff IDs 400589 and 1326083) now shows both wings in Blizzard's purple Arcane Missiles overlay art. It does not stack, so both wings light up together; blinking, drain mode, spacing and all layout settings apply as for Fingers of Frost.
- Adds `/fiv test arcane`. `/fiv spell` still overrides only the Fingers of Frost buff ID.
- Adds **Heating Up** and **Arcane Blast** stack icons (spell icon, stack count, seconds left), each with its own position and a preview (`/fiv test heatingup`, `/fiv test arcaneblast`; `/fiv pos heatingup X Y`, `/fiv pos arcaneblast X Y`).
- The settings window now has one element picker: horizontal/vertical position and the **Preview** button apply to the chosen element (Fingers of Frost, Missile Barrage, Heating Up or Arcane Blast). Both wing procs share one position.

## 0.4.1 - 2026-12-02

- Drain mode now empties the frost icon over the whole 15-second buff duration instead of only the last five seconds. The preview still runs five seconds.

## 0.4.0 - 2026-12-02

- Adds a charge-spacing slider (0-600, default 145) and `/fiv gap 0-600`, so each wing can sit on either side of the cooldown manager.
- Adds an optional drain mode: the frost icon empties step by step over the last five seconds instead of blinking. Toggle it with the menu checkbox or `/fiv drain on|off`; it replaces blinking while enabled.
- Existing settings are preserved; spacing keeps its previous value and drain is off by default.

## 0.3.1 - 2026-11-13

- Adds explicit AI-code provenance to public descriptions, release notes and the English/German addon-list descriptions.
- Includes the AI disclosure in the packaged NOTICE file and documents the scope of the EU AI Act assessment.
- Documents automatic German/English language selection with English fallback.
- Changes release metadata and provenance notices; gameplay behavior is unchanged from 0.3.0.

## 0.3.0 - 2026-11-13

- Adds a small, movable settings window opened with `/fiv` or `/fiv options`.
- Adds a checkbox to disable the five-second expiry blink. Charge indicators remain active when blinking is off.
- Adds transparency (0–100%), size and horizontal/vertical position sliders, with preview and reset buttons.
- Saves all settings per character; preserves existing layouts and enables blinking by default for upgrades.
- Adds `/fiv blink on`, `/fiv blink off` and `/fiv help`; expands `/fiv alpha` to the full 0–1 opacity range.
- Closes the menu at combat start and prevents settings changes in combat.
- Adds automated coverage for menu interaction, persistent blink preferences, full transparency and combat protection.

The menu and native binding changes need live-client verification.

## 0.2.0 - 2026-11-12

- Shows the left frost wing for the first Fingers of Frost charge and the right wing for the second.
- Blinks the visible wings during the last five seconds, accelerating from approximately 1 to 4 flashes per second.
- Uses native application and duration bindings, so refreshes and charge consumption follow the actual buff.
- Updates `/fiv test` to demonstrate two charges, one charge and the accelerating expiry warning.
- Adds regression coverage for charge consumption, expiration, refreshes, blink timing and preview cancellation.

The new native rendering path is a beta and still needs live-client verification.

## 0.1.2 - 2026-11-10

Initial public beta of **Forever Frost Alert**.

- Displays two mirrored frost arcs while Fingers of Frost (buff ID 400670) is active on the player.
- Adds English chat feedback while retaining German messages for German clients.
- Preserves the original addon folder, saved settings and `/fiv` command.
- Adds an original project icon, English documentation, MIT license and distribution notices.
- Packages the addon with license and notice files plus a separate SHA-256 checksum.

The visual preview has been confirmed in game. Corrected proc detection is pending in-game confirmation.

## 0.1.1 - 2026-11-10

- Corrected the tracked buff from Icy Veins to Fingers of Frost.
- Migrated legacy Icy Veins overrides without resetting the layout.

## 0.1.0 - 2026-11-10

- Initial local version with frost artwork, preview, saved layout and native aura integration.
