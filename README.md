<p align="center">
  <img src="assets/branding/icon.png" width="180" alt="Forever Mage Procs emblem with frost and arcane wings around a fire crystal">
</p>

# Forever Mage Procs

**Proc alerts for frost, arcane and fire mages in World of Warcraft: Forever.** Formerly *Forever Frost Alert*.

**AI disclosure: All project-specific source code was generated exclusively by AI, following the maintainer's instructions.** Documentation and the project icon were also AI-generated. The addon itself does not run an AI model. See [AI transparency and scope](docs/publication/AI_TRANSPARENCY.md).

Glowing frost wings show your **Fingers of Frost** charges: one charge lights the left wing, and two charges light both wings. Arcane mages get the same display for **Missile Barrage** in purple arcane art: both wings light up while the proc is active. Two stack icons show **Heating Up** and **Arcane Blast** with stack count and seconds left. An optional accelerating blink, or a draining icon, shows when a proc runs out. Open `/fiv` to adjust every display in a small settings window.

[Download the addon](https://github.com/1nd1v1d/Forever_Frost_Alert/releases) · [Report an issue](https://github.com/1nd1v1d/Forever_Frost_Alert/issues) · [Changelog](CHANGELOG.md)

## Features

- Tracks the **Fingers of Frost** buff, spell ID **400670**, and the arcane **Missile Barrage** buff, spell IDs **400589** and **1326083**.
- Tracks **Heating Up** (400625) and **Arcane Blast** (400573) as stack icons with spell icon, stack count and seconds left.
- Shows the left wing for one charge and adds the right wing for the second charge.
- Optional blinking at five seconds remaining, accelerating from about 1 to 4 flashes per second; enabled by default. Alternatively, the wing drains over the whole 15 seconds.
- Uses a native Blizzard aura container to control visibility.
- Settings window with one tab each for the wings, Heating Up and Arcane Blast: show/hide checkbox, transparency (0–100%), size and position per display, plus blinking, draining and charge spacing for the wings; saved per character.
- Five-second preview: the menu's **Preview** shows the wings and both icons together; `/fiv test [arcane|heatingup|arcaneblast]` shows one display. It ends automatically when combat starts.
- Click-through display with no additional addon dependencies.
- Menu and chat automatically use the WoW client's language: German or English, with English as the fallback for other languages.

Charges are represented by the wings; the wings have no numeric counter or timer, and there is no rotation recommendation.

## Compatibility and release status

Built for **WoW Forever 1.60.1**, interface **16001**. Retail, Classic Era, TBC and MoP clients are not supported.

**Public beta:** the new settings window and native display changes still need live-client verification. Automated tests validate Lua behavior, menu controls, persistence, blink timing and the native API configuration but do not replace an in-game test. Please report any issue with the exact client build and `/fiv status` output.

## Installation

1. Download `ForeverMageProcs-0.5.1-forever.zip` from [Releases](https://github.com/1nd1v1d/Forever_Frost_Alert/releases).
2. Extract the **ForeverIcyVeins** folder into `World of Warcraft/_forever_/Interface/AddOns/`.
3. Check that `AddOns/ForeverIcyVeins/ForeverIcyVeins.toc` exists.
4. Restart WoW if the new addon folder is not detected. Enable **Forever Mage Procs** in the addon list.
5. On a mage, type `/fiv` outside combat to open settings. **Preview** shows all enabled displays at once, with your current settings.

The folder keeps its original internal name for compatibility with earlier versions. Do not rename it. Existing settings and the `/fiv` command are preserved. Use the packaged release ZIP rather than GitHub's automatically generated source archive.

## Commands

| Command | Purpose |
| --- | --- |
| `/fiv` or `/fiv options` | Open the settings window |
| `/fiv help` | Show command help |
| `/fiv test` | Preview the frost wings for five seconds, starting with two charges and then showing one |
| `/fiv test arcane`, `heatingup` or `arcaneblast` | Preview Missile Barrage, Heating Up or Arcane Blast |
| `/fiv blink off` or `/fiv blink on` | Disable or enable the expiry blink |
| `/fiv drain on` or `/fiv drain off` | Enable or disable the draining wing (replaces blinking) |
| `/fiv gap 200` | Spacing between the two wings, from 0 to 600; default 145 |
| `/fiv scale 1.2` | Set the wings' scale, from 0.5 to 2; default 1. Icons scale with the wings. `/fiv scale heatingup 1.5` or `/fiv scale arcaneblast 1.5` resizes a stack icon |
| `/fiv alpha 0.8` | Set the wings' opacity, from 0 (invisible) to 1 (opaque); default 0.9. `/fiv alpha heatingup 0.5` / `/fiv alpha arcaneblast 0.5` sets an icon's opacity |
| `/fiv pos 0 -50` | Move the wings relative to screen center; positive X is right, positive Y is up |
| `/fiv pos heatingup 0 80` | Move a stack icon (`heatingup` or `arcaneblast`) relative to the wings' center |
| `/fiv reset` | Restore the default layout and buff ID |
| `/fiv status` | Print the version, layout and tracked buff ID |
| `/fiv spell ID` | Override the buff ID for troubleshooting |
| `/fiv spell auto` | Restore Fingers of Frost, ID 400670 |

Preview and setting changes are available outside combat. The settings window closes when combat starts; `/fiv status` can also be used in combat. Each menu tab has its own **Transparency** slider, the inverse of opacity: 0% is fully visible, 100% is invisible. Turning blinking off keeps the remaining-charge wings steady until the buff is consumed or expires. Existing layout settings are preserved on update.

## Troubleshooting

**Preview works, but the proc does not show:** use `/fiv spell auto`, then `/reload`, and trigger Fingers of Frost. If it still fails, include your client build, `/fiv status`, any Lua error, and whether the issue happens inside or outside combat in a [bug report](https://github.com/1nd1v1d/Forever_Frost_Alert/issues/new?template=bug_report.yml).

**No preview:** confirm that the addon is enabled on a mage and that you are running the Forever client. The native `Blizzard_AuraContainer` component is provided by the game, not a separate CurseForge dependency.

**Unexpected position:** use `/fiv reset`, then adjust `/fiv scale` and `/fiv pos`.

## Development

The addon has no third-party runtime libraries. One native `CustomAuraContainer` holds the wing slots (two per proc); each stack icon has its own container inside a plain anchor frame, so its opacity, size and position change without touching the protected aura button. Native application bars gate the wings at one and two charges. Native duration text bindings render the built-in frost artwork through static numeric-format rules: steady above five seconds, then increasingly short on/off intervals. Blizzard evaluates the real buff time and charges; Lua never reads or compares secret aura values. There is no addon-side aura polling, combat-log trigger or estimated buff timer.

Use Python 3.11+ and the test-only dependency in `requirements-dev.txt`:

```sh
python -m pip install -r requirements-dev.txt
python scripts/build.py
python tests/run_tests.py
python -m unittest discover -s tests -p 'test_curseforge_upload.py'
```

The build creates an installable ZIP and its SHA-256 checksum in `dist/`. The tests run the addon under Lua 5.1 with a restricted WoW API test double. Publisher tests use mocked HTTP and never need a real token. GitHub Actions runs the same checks.

Publishing a GitHub release triggers the **Publish to CurseForge** workflow. It builds and tests the tagged addon before uploading to CurseForge; pre-releases are uploaded as Beta files. Configure the repository secret `CF_API_TOKEN` once using the [step-by-step API setup guide (German)](docs/publication/CURSEFORGE_API_SETUP_DE.md). A manual dry run is available for existing releases. This automation publishes files and changelogs; project descriptions remain managed in the CurseForge author portal.

[Publishing guide](docs/publication/UPLOAD_GUIDE.md) · [CurseForge description](docs/publication/CURSEFORGE_DESCRIPTION.md) · [Project metadata](docs/publication/project-metadata.json)

## License and credits

Project source is licensed under the [MIT License](LICENSE). The in-game texture comes from the installed WoW client and is not included in the download. The original project icon is separate branding, not a gameplay screenshot. See [NOTICE](NOTICE) for asset and development references.

Independent addon; not affiliated with or endorsed by Blizzard Entertainment.
