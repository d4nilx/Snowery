<p align="center">
  <img src="docs/images/banner.png" alt="Snowery: five pixel-art penguins in hats and scarves standing in the snow">
</p>

<p align="center">
  <b>Snow piles up on your real Mac windows. Penguins live on your Dock.</b><br>
  Close a window while one of them is on it, and down it goes.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/macOS-27.3%2B-1E2742" alt="macOS 27.3 or later">
  <img src="https://img.shields.io/badge/Swift-AppKit%20%2B%20SpriteKit-F7A325" alt="Swift, AppKit and SpriteKit">
  <img src="https://img.shields.io/badge/dependencies-none-4DB66A" alt="No dependencies">
  <img src="https://img.shields.io/badge/built%20with-Claude-9B6BDF" alt="Built with Claude">
</p>

<p align="center">
  <a href="https://github.com/d4nilx/Snowery/releases/latest"><b>Download</b></a> · <a href="#install">Install</a> · <a href="#meet-the-gang">Meet the gang</a> · <a href="#things-to-try">Things to try</a> · <a href="#how-it-works">How it works</a>
</p>

<p align="center">
  <img src="docs/images/demo.gif" width="720" alt="A penguin shovels snow off a window while the others run from the cursor on the Dock. The window closes, the penguin falls, and fireworks go off over a Christmas tree.">
</p>
<p align="center"><sub>Drawn by the game's own code on a sample desktop.</sub></p>

## Meet the gang

| <img src="docs/images/foreman.png" width="110" alt="Penguin in a red hat with a shovel"> | <img src="docs/images/sleeper.png" width="110" alt="Sleeping penguin in a blue hat"> | <img src="docs/images/prankster.png" width="110" alt="Winking penguin in a green hat"> | <img src="docs/images/skater.png" width="110" alt="Penguin with purple earmuffs on skates"> | <img src="docs/images/kid.png" width="110" alt="Small penguin in a big yellow hat"> |
|:---:|:---:|:---:|:---:|:---:|
| **The Foreman** | **The Sleeper** | **The Prankster** | **The Skater** | **The Kid** |
| Climbs up every few minutes to shovel your windows | Walks a little, naps a lot | Throws snowballs at everyone else | The fastest one on the Dock | Steals presents, then feels bad and returns them |

## Things to try

- ❄️ **Leave a window alone** and watch the snow build up on it.
- 💨 **Drag a window fast** to shake the snow off.
- ☃️ **Drag through the snow** to roll a snowball, then let go to throw it.
- 🎯 **Hit a penguin.** It gets back up. Eventually.
- 🖱️ **Chase the gang** along the Dock with your cursor.
- 🐧 **Close the window** the Foreman is cleaning.
- 🎁 **Catch the thief.** Hit the Kid with a snowball while it runs off with a present.

The snowflake in the menu bar sets the snowfall from **Off** to **Blizzard**, clears all the snow, and sends the penguins away if you need to focus.

## Happy holidays 🎄

From December 1 to January 14, a Christmas tree stands in the corner of your screen. Three chicks hop around it, and every 10 to 15 minutes fireworks go off above.

Can't wait? **Launch Fireworks** in the menu bar works all year. You can turn the tree on or off there too.

## Install

You need macOS 27.3 or later and a Mac with Apple Silicon.

1. Download [Snowery.dmg](https://github.com/d4nilx/Snowery/releases/latest/download/Snowery.dmg) and open it.
2. Drag Snowery to Applications and open it.
3. macOS will block the first launch, because the app is not notarized by Apple. Click **Done**, go to **System Settings → Privacy & Security** and click **Open Anyway**. You only do this once.

Snowery has no main window and no Dock icon. Look for the snowflake in the menu bar, which is also where you quit.

### Build it yourself

You need a version of Xcode that supports macOS 27.3.

**With Xcode:** clone the repository, open `Snowery.xcodeproj` and press **⌘R**.

**With Terminal:** this builds Snowery and puts it in your Applications folder.

```bash
git clone https://github.com/d4nilx/Snowery.git
cd Snowery
xcodebuild -scheme Snowery -configuration Release -derivedDataPath build
cp -R build/Build/Products/Release/Snowery.app /Applications/
open /Applications/Snowery.app
```

## Made to stay out of your way

- **Clicks go through.** Snowery only catches the mouse when it is right over snow.
- **Light on the battery.** In normal snowfall it uses about 7% of one CPU core on an M4. It draws fewer frames in Low Power Mode.
- **Private.** It asks for no permissions. It looks at where windows are, not at what is in them.

It snows on your main display. If the Dock is hidden or on the side, the penguins live at the bottom edge of the screen instead.

## How it works

Snowery lays a transparent window over the desktop, asks macOS where the other windows are, and simulates the snow and the penguins around them.

| Folder | What it does |
|---|---|
| `App` | Starts the app and connects the parts |
| `Core` | Decides what the snow and penguins do |
| `System` | Finds the windows, the Dock and the cursor |
| `Rendering` | Draws the result |

`Core` knows nothing about AppKit or SpriteKit, so the logic can be tested without a screen. Apart from the icon, there are no image files in the app either: every penguin is drawn letter by letter in [`PenguinArt.swift`](Snowery/Rendering/PenguinArt.swift), one letter per pixel. Change a letter and you change a hat.

## Built with Claude

I mostly write C#, and Snowery is how I'm learning Swift. I built it together with [Claude](https://claude.com/claude-code), Anthropic's AI assistant.

- **Me:** the idea, the design decisions, and much of the game logic: how snow settles, how snowballs roll, fly and find their target, how penguins walk, fall and get scared, and how fireworks burst.
- **Claude:** the macOS integration, the rendering, the pixel art, the rest of the game logic, and code reviews.

## Personal conclusions

After writing most of my projects in C#, I decided to try something new. I can't say that I know Swift now, because I have only learned the very basics. But writing in a new language is always an interesting experience, and it's always worth trying.

I really liked writing in Swift, and you will probably see more Swift projects from me. Huge thanks to Claude Code: this was my first time writing Swift, and it helped me a lot with the logic and with explaining how macOS is built and how it works.

Thank you for your interest in this repo!

## License

You can use, change and share Snowery, even in your own projects. Just credit the author where people can see it, not in the fine print:

> Based on [Snowery](https://github.com/d4nilx/Snowery) by Daniil Zhdanov

The same goes for videos and posts that show it.

The exact terms are in [LICENSE](LICENSE).
