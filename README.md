![Preview](https://cdn.jsdelivr.net/gh/Jaliborc/CustomTutorials-2.1@d7d5ffb774c16e3c6ab933bec243265cbc137a01/nightbloom-apothecary.webp)

[![Patreon](http://img.shields.io/badge/news%20&%20rewards-patreon-ff4d42)](https://www.patreon.com/jaliborc)
[![Paypal](http://img.shields.io/badge/donate-paypal-1d3fe5)](https://www.paypal.me/jaliborc)
[![Discord](http://img.shields.io/badge/discuss-discord-5865F2)](https://bit.ly/discord-jaliborc)

# CustomTutorials-2.1 🎓

**A library that makes creating interactive tutorials for World of Warcraft addons extremely simple.**

Each page supports arbitrary content, with built-in options for text, images, or a pulsing highlight around a target UI element.
Your addon controls when each page unlocks, and the library can save the player's progress between sessions.

The library adapts the window and navigation controls to the game version, such as showing a modern panel in Forever, or the traditional portrait frame and arrow buttons in Classic.

<p align="center"><br><img src="https://cdn.jsdelivr.net/gh/Jaliborc/CustomTutorials-2.1@web/pettracker-mists.webp">
<br><em><a href="https://github.com/Jaliborc/PetTracker">PetTracker</a> in Mists of Pandaria Classic</em></p>
<p align="center"><img src="https://cdn.jsdelivr.net/gh/Jaliborc/CustomTutorials-2.1@0eeb3f174f8c7a1ee54f62b510d836f094ae8956/scrap2.webp">
<br><em><a href="https://github.com/Jaliborc/Scrap">Scrap2</a> in WoW Forever</em></p>

## Getting Started

To embed the library, copy the `LibStub` and `CustomTutorials-2.1` folders into your addon's folder. Add these entries to your addon's TOC before the Lua files that use the library, so LibStub loads first.

```text
LibStub\LibStub.lua
CustomTutorials-2.1\CustomTutorials-2.1.lua
```

Here is an example that immediately shows a simple tutorial window with the given text:

```lua
local Tutorials = LibStub('CustomTutorials-2.1')

Tutorials.RegisterTutorials('MyAddon', {
  title = 'My Addon',
  { text = 'Welcome to My Addon!' },
})

Tutorials.TriggerTutorial('MyAddon', 1)
```

## API

| Method | Description |
| :-- | :-- |
| `.RegisterTutorials(id, data)` | Registers or replaces the tutorial data for `id`. Put pages in consecutive numeric entries starting at 1. |
| `.TriggerTutorial(id, index, maxAdvance)` | When `index` exceeds saved progress, unlocks navigation through that page. With progress tracking enabled, opens the last saved page plus `maxAdvance` pages (default 1). Pass `true` to open `index` directly. Without progress tracking, opens `index` directly. |
| `.ResetTutorials(id)` | Clears saved progress, resets the window position for the next display, and hides the tutorial. |
| `.GetTutorials(id)` | Returns the registered data table, or `nil` if the ID has no tutorial. |
| `:Embed(object)` | Adds the four methods above to `object`. Call them with colon syntax, such as `object:RegisterTutorials(data)`, to use the object itself as the ID. |

Use the same ID for all calls concerning a tutorial. Any value can serve as an ID. For example, you can just call `MyObject:RegisterTutorials` after embedding CustomTutorials into it.

## Parameters

### Tutorials
| Field | Description |
| :-- | :-- |
| `title` | Default window title. |
| `savedvariable` | A global SavedVariables name as a string, or a SavedVariables table paired with `key`. Progress records the highest page shown. Omit this field for a tutorial that can be triggered repeatedly. |
| `key` | Entry to store progress in when `savedvariable` is a table. |
| `font` | Default font object for page text. Defaults to `GameFontHighlight`. |
| `flat` | Set to `true` to hide the inset and adjust footer spacing on modern clients. Classic uses its usual layout. |
| `onShow` | Callback called as `onShow(data, index)` before rendering a page, including when navigating between pages. |

### Pages
| Field | Description |
| :-- | :-- |
| `title`, `text`, `font` | Window title override, body text, and body font override. |
| `textX`, `textY` | Horizontal padding on each side and vertical offset above the footer. Defaults are 30 and 20. |
| `image`, `imageW`, `imageH` | Texture path or file ID and its displayed width and height. Supply both dimensions when using an image. |
| `imageX`, `imageY` | Horizontal offset from the top center and downward offset from the top. Defaults are 0 and 40. When the page has only a custom frame, `imageY` sets its top offset too. |
| `frame` | Custom UI frame mounted inside the page. The library reparents and anchors it below the image when present, or at the page's top offset otherwise. |
| `size`, `height` | Explicit `{width, height}` or a base height for automatic sizing. Automatic height accounts for text and custom frame height, with a larger default base for pages with images. |
| `point`, `anchor`, `relPoint`, `x`, `y` | Window anchor point, relative frame, relative point, and offsets. Defaults to centering on `UIParent` with zero offsets. If omitted, `relPoint` follows `point`. |
| `shine` | UI frame to surround with a pulsing highlight. |
| `shineLeft`, `shineTop`, `shineRight`, `shineBottom` | Offsets for the corresponding edges of the highlight. Defaults to zero. |

### Example

This two-page tutorial highlights a button, then shows players what they can change in Settings. It saves their progress so they can pick up where they left off and see the tutorial only until they've finished it.

```lua
local Tutorials = LibStub("CustomTutorials-2.1")
local optionsButton = MyButton
local options = MyOptionsFrame

Tutorials.RegisterTutorials('MyAddon', {
  title = 'Getting Started',
  savedvariable = MySavedVars,
  key = 'gettingStarted',
  font = GameFontHighlight,
  flat = true,

  {
    text = 'Use this button to open My Addon's settings.',
    shine = optionsButton, -- highlights the button while in the page
    anchor = optionsButton,
    point = 'LEFT',
    relPoint = 'RIGHT',
    x = 16,
  },
  {
    title = 'Settings',
    text = 'Choose which notifications you want to see.',
    frame = options,
    size = { 360, 180 },
    textX = 24,
  },
})

Tutorials.TriggerTutorial('MyAddon', 2) -- Unlock both pages so the player can use Next to continue
```

The example assumes that `## SavedVariables: MySavedVars` is a table in your addon's TOC, while `MyButton` and `MyOptions` are frames you've created.  The library will store user progress in `MySavedVars.gettingStarted`.

## 🙏 Reminder
If you use CustomTutorials in your addon, please list it as a dependency on CurseForge. It's a big help! 👍
