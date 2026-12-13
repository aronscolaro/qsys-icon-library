# Icon Library for Q-SYS

<!-- current-main-package -->
**Developed by Aron Scolaro** · [GPLv3](LICENSE) · Version 1.0.1

[Download the current Q-SYS package](https://github.com/aronscolaro/qsys-icon-library/raw/refs/heads/main/downloads/qsys-icon-library.zip) · [SHA-256](downloads/SHA256SUMS.txt)

Install the files in `Plugins/`. The archive includes the corresponding editable code in `Source/`. Install only one format for each plugin ID.

Designer can request the property list before creating the component. The library supplies an empty list and preserves its original component ID and four pages.

One component contains 2,275 Lucide icons, 12 animated AV presets, and 12 independently configurable icon controls. The preset controls start with Blinds, Lighting, Loading, Volume, Microphone, Fan, Projector, Playback, Retractable Screen, Progress, Network, and Power.

## Install and copy into a UCI

1. Open `Plugins/Icon-Library.qplugx` on the Windows PC running Q-SYS Designer and accept the installation prompt. You can also copy it to `Documents\QSC\Q-SYS Designer\Plugins` and restart Designer. Add **Icon Library** from **Schematic Elements → Plugins**. [Q-SYS custom plugin installation](https://support.qsys.com/application-notes/how-to-%7C-installing-custom-plugins-to-q-sys-designer)
2. Open the component. In **Emulate (F6)**, use **Source**, **Search** and **Icon** to choose artwork. Select a **Target Slot**, click **Apply to Slot**, and save the design to retain the settings. The **Slots** tabs provide animation, color, stroke, and duration settings for each icon. [Q-SYS Designer modes](https://help.qsys.com/q-sys_10.0/Content/Q-Sys_Designer/002_Getting_Started.htm)
3. Return to **Design mode (F7)**. From the **Library** tab, select the numbered icon buttons you want, then copy and paste them into the UCI. Each pasted button stays linked to its numbered slot. Use a different slot for each icon that needs independent feedback, and add another component when the design needs more slots. [Q-SYS UCI control placement](https://help.qsys.com/q-sys_10.1/content/Schematic_Library/uci_customization.htm)

The **Selection preview** is for browsing. The numbered buttons under **Copy to UCI** are the controls to place on the interface.

## Feedback and animation

Expose the pins through **Control Pins** in the plugin's schematic properties and connect signals for the same slot number.

| Input | Role |
| --- | --- |
| **Level** | A 0–1 position. For Blinds, 0 is closed and 1 is open. For Lighting, 0 is off and 1 is full brightness. For Retractable Screen, 0 is retracted and 1 is extended. |
| **Active** | Starts and stops a loop. Automatic mode uses it for Loading and Fan. Loading draws a transparent frame when inactive. |
| **Primary**, **Accent** | Hex colors as `#RRGGBB`. The Accent color applies to artwork that uses a second color. |

**Automatic** displays Lucide icons as still artwork, follows Level for position-based AV presets, and runs Loading and Fan while Active. **Follow Level** selects an AV frame or changes the opacity of Lucide artwork. **Transition to Level** interpolates to a new visual value using the configured duration. Use direct position feedback to show physical progress when it is available. **Cycle**, **Rotate**, **Pulse**, and **Slide** while Active provide additional motion. Cycle plays the AV frames or pulses a Lucide icon.

**Duration** is the length of a full 0–1 transition, a rotation, a pulse, a slide, or one leg of a back-and-forth AV animation. The displayed controls read feedback. Wire equipment commands through the design's existing device controls.

## Build and verify

Run `npm ci` and `npm run build` from this repository to generate [Icon Library.qplug](dist/Icon%20Library.qplug). The build includes the icon catalog, the AV frames, and the license notices. Q-SYS renders the SVG using its dynamic button legend. [Q-SYS EzSVG](https://help.qsys.com/Content/Control_Scripting/Using_Lua_in_Q-Sys/EzSVG.htm)

Local checks exercised all four layout pages, catalog pagination, persisted assignments, levels, palette changes, motion, and timer start/stop in Lua with simulated Q-SYS APIs. The SVG check parsed 2,275 Lucide artworks and 252 AV frames.

Native validation in Q-SYS Designer and on a Core and touch panel is pending. The acceptance check is to install the plugin, assign an icon in Emulate, copy two numbered controls into a UCI, and check independent feedback, colors, and animation on the panel.

## License

The plugin code is GPLv3 only. The preset artwork and build helpers derive from Q-SYS Icons. Preserve the development attribution and copyright notices described in NOTICE. [GPLv3 license](LICENSE) · [Development attribution](NOTICE) · [Q-SYS Icons](https://github.com/aronscolaro/qsys-icons)

The bundled Lucide artwork and Feather-derived icons retain their ISC and MIT notices. [Artwork license notices](LUCIDE-LICENSE.txt)
