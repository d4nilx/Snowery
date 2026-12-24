# Snowery ❄️🐧

Snow that piles up on your Mac's open windows, and pixel-art penguins that live on top of it.

> **Status:** early days. The project structure is in place; the snow and the penguins are not there yet.

## The idea

Snowery draws a transparent layer over your desktop. Snow falls and settles on the top edges of your real windows, and penguins in hats and scarves walk along them. Close a window and its penguins tumble down to the Dock.

It should feel alive without getting in the way: clicks pass straight through, and battery life matters more than extra effects.

## Roadmap

- [x] Project structure
- [ ] Transparent, click-through overlay
- [ ] Tracking the position of open windows
- [ ] Snow that falls and piles up
- [ ] A penguin that walks and falls
- [ ] Penguins that run away from the cursor
- [ ] Snow shovels, snowball fights and ice skating

## Built with

Swift, AppKit and SpriteKit, plus a little SwiftUI for the menu bar. No third-party dependencies.

## Running it

You need macOS 27.3 or later and a version of Xcode that supports it.

1. Clone the repository.
2. Open `Snowery.xcodeproj`.
3. Press **⌘R**.

Snowery has no main window. Look for the snowflake in the menu bar, which is also where you quit.

## How the code is organized

| Folder | What it does |
|---|---|
| `App` | Starts the app and connects the parts |
| `Core` | Decides what the snow and penguins do |
| `System` | Finds out where the open windows are |
| `Rendering` | Draws the result |

`Core` never imports AppKit or SpriteKit, so the logic can be tested without a screen. All its coordinates have Y pointing up.

## Why Swift?

I mostly write C#. Snowery is how I'm learning Swift.
