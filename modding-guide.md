# Modding guide

This guide covers what is the same in every game that uses Sidecar. The functions and events of a particular game are in
its modding reference, which follows this guide on the game's modding website.

## Your first mod

A mod is a folder in the game's mods folder. Its name doesn't matter. It contains `mod.json`:

```json
{
  "id": "crate-rain",
  "name": "Crate Rain",
  "description": "It rains crates.",
  "version": "1.0.0",
  "entry": "main.lua",
  "capabilities": ["world.spawn"]
}
```

and the script named in `entry`:

```lua
sidecar.on("tick", function(delta_seconds)
  world.spawn("crate")
end)
```

| Field | Needed | Meaning |
| --- | --- | --- |
| `id` | yes | Lowercase letters, digits and dashes. Never change it: settings and savegames depend on it. |
| `version` | yes | Three numbers, such as `1.2.0` |
| `entry` | yes, except in content packs | The script that runs when the mod starts |
| `name`, `description` | no | Shown in the mod menu |
| `capabilities` | no | The game functions your mod uses. Others don't exist for it. |
| `settings` | no | What players can change, see [Settings](#settings) |
| `dependencies`, `conflicts` | no | See [Building on other mods](#building-on-other-mods) |
| `content_for` | no | See [Content packs](#content-packs) |

If something goes wrong, the mod menu and the game's log name the file and line.

## Lua in Sidecar

Mods use Lua 5.2 with `math`, `table`, `coroutine` and most of `string`. `print` writes to the game's log,
up to about a million characters per match. After that, the rest is left out.

Files, the network and `load` are not available. `string.find`, `match`, `gmatch` and `gsub` are missing as well, because
one bad pattern can freeze the game. For data, use JSON files and `sidecar.read_json` instead of taking text apart.

A mod that takes too long at once, or uses too much memory, is switched off. Spread heavy work over several frames.
It can hold on to about 128 MB in total, so remove what you no longer need from your tables.
`#list` counts the whole list each time. With thousands of entries, keep the count in a variable of your own.
`table.insert`, `remove`, `sort` and `concat` refuse tables with their own `__len`.
One call to the game can pass about a million characters of text at most.

## Settings

```json
"settings": [
  { "name": "amount", "label": "Number of crates", "type": "number", "min": 1, "max": 10, "default": 3 },
  { "name": "color", "type": "choice", "options": ["red", "blue"], "default": "red" },
  { "name": "loud", "type": "toggle", "default": false }
]
```

```lua
local amount = sidecar.setting("amount")
```

## Saving data

Everything in the global table `storage` comes back when the player loads the game again:

```lua
storage.crates = (storage.crates or 0) + 1
```

It can hold numbers, text, true, false, and tables of those. A table is either a list without gaps or has names as keys,
not both. A mod can keep up to 1 MB. If something else is in there, the log says so and the previous data stays.

After an update of your mod, `storage` still has what the old version wrote. Keep your own version number in it if you
plan to change its structure.

## Several scripts

```lua
local shapes = require("lib.shapes")   -- runs lib/shapes.lua once and returns what it returns
```

Names start at the mod's folder, with dots between folders, no matter which script asks.

## Building on other mods

```json
"dependencies": [
  { "id": "shape-library", "version": "1.2.0" },
  { "id": "weather", "optional": true }
],
"conflicts": ["other-crate-mod"]
```

`version` is the oldest version that works. Dependencies start first. If a needed one is missing, too old or broken, your
mod doesn't start, and the menu tells the player why.

```lua
local shapes = require("__shape-library__.shapes")   -- a script of the other mod

if sidecar.mod_version("weather") then               -- nil if it isn't running
  -- ...
end
```

Write the other mod's id between two pairs of underscores. The same works for files: `"__shape-library__/art/box.png"`.

Your mod gets its own copy of the library. The two mods share no variables, and the library's code can only do what
*your* `capabilities` allow.

If you write a library, refer to your own scripts by your id as well, for example `require("__shape-library__.helper")`.
Otherwise the name is looked up in the mod that uses the library.

## Content packs

A content pack only contains files for another mod, so anybody can make one without writing code:

```json
{ "id": "toy-weapons", "version": "1.0.0", "content_for": "more-weapons" }
```

The other mod finds its packs like this and decides what their files look like:

```lua
for _, pack in ipairs(sidecar.packs()) do
  for _, weapon in ipairs(sidecar.read_json(pack.path .. "weapons.json")) do
    weapons.add(weapon)
  end
end
```

Each pack has `id`, `name`, `version` and `path`.

## Multiplayer

If your mod uses functions that change gameplay, all players of a match need the same version of it, the same settings, and
the same version of every library and content pack it uses. Files whose names start with a dot, such as `.git`, aren't part of the mod and don't count.

In games that support it, players who join get missing mods from the host. That works for mods up to 32 MB that contain
only `.lua`, `.json`, `.png`, `.jpg`, `.txt` and `.md` files. File and folder names must also work on Windows: no dot or
space at the end, and no reserved names such as `con` or `nul`.

## When the game changes

A function that will be removed one day keeps working for a while. The log, your editor and `sidecar-mod check` then say
what to use instead.

## Checking a mod

`sidecar-mod new game.json Mods my-mod` starts a mod and sets up autocomplete in VS Code.
`sidecar-mod check game.json Mods` finds many mistakes without starting the game. The game's developers publish
`game.json`.
