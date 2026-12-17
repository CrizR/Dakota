# Dakota

A tiny, foul-mouthed philosopher builds a home on your Mac’s Dock.

![Dakota’s finished homestead, with a clock tower, orchard and windmill](docs/valley.png)

Dakota starts with an empty meadow. He hauls stone, cuts timber and builds a cabin while you work. Leave him to it and a family moves in. A greenhouse, a schoolhouse and an observatory follow. Then lightning hits the roof.

> “A man needs very little. I’ve built a shed to keep it all in.”

The valley sits behind your windows and uses your wallpaper as its sky. A day passes in five minutes. Seasons turn every half hour. A lucky build takes about eight hours of active play, with 16 projects and 864 deliveries after the cabin. Storms, wildfires and wolves can cost him part of what he’s built. If he finishes, the next generation gets a turn.

![Hover Zoom over Dakota at work, and the northern lights above a winter cabin](docs/close-up-and-night.png)

## Build and run

Use a Mac running macOS 13 or later with a **bottom Dock**, a signed-in graphical desktop and a recent Swift toolchain. The build uses Apple’s Command Line Tools and system frameworks. Install the tools with `xcode-select --install` if needed.

```sh
git clone https://github.com/CrizR/Dakota.git
cd Dakota
./build.sh
open .build/Dakota.app
```

The script runs the checks, draws the icon and signs the app locally. Look for the small pine tree icon in the menu bar. Dakota has no Dock icon of his own. If the meadow is hidden, move a window away from the bottom of the screen.

To start Dakota at login, quit the running copy, move `.build/Dakota.app` into Applications, then open it there and choose **Preferences → Open at Login**.

## Spend a minute in the valley

| Try this | What happens |
| --- | --- |
| Hover over the meadow | A live magnifier follows your pointer. **Hover Zoom** changes the scale or switches it off. |
| Click Dakota or his speech bubble | He talks to you. When he asks a question, click again for the punchline. |
| Click the ground or drag Dakota | He walks over, or lands where you drop him. |
| Click the dog or a grown fruit tree | Pet the dog or shake the branches. |
| Right-click the meadow | Open the menu to read **Dakota’s Journal**, pick an activity or trigger an event. |

**Sky & Seasons** lets you stay in one season while the day keeps moving. **Ambience** is off by default. Choose **Soft** or **Normal** for wind, water, birds, rain and crickets. Want to see the whole settlement? Choose **Preferences → Let Dakota finish this build**.

## Privacy and saves

**Preferences → App and activity jokes** is on by default. Dakota can react to the frontmost app’s name, app switches, idle time and aggregate counts of keystrokes, clicks and scrolling. He cannot see what you typed. He checks the type of a dropped file without opening it.

The app runs locally and makes no network requests. App names and raw activity samples stay in memory. The journal can remember general habits and fixed jokes. Progress and preferences live in macOS user defaults under `local.desktop.Mort`, the original identifier retained for save compatibility.

Accessibility access is optional. It lets Dakota read the Dock’s bounds directly. Without it, he measures the visible Dock and falls back to an estimate when it is obscured.

## Working on the code

- [Sources/App](Sources/App) handles the menu bar, Dock placement, interactions and sound.
- [Sources/Simulation](Sources/Simulation) tracks construction, setbacks, family and the journal.
- [Sources/Rendering](Sources/Rendering) draws the landscape, characters, lighting and weather with Core Graphics.
- [Tests](Tests) exercises the simulation and UI, renders snapshots and generates the app icon. Run `./build.sh` to check a change. The snapshots stay in `.build/`.

The field recordings come from the U.S. National Park Service. [Recording credits and edits](Resources/Ambience/CREDITS.txt) list the parks and sources.
