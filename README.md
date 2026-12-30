# Polytope

Points, lines, faces and volumes for Roblox, for procedural generation and placing things in 3D. A face can be filled with
parts, tiled with rectangles, fitted into one, or written to an `EditableMesh`.

```toml
[dependencies]
Polytope = "nightcycle/polytope@0.2.0"
```

```lua
local Polytope = require(ReplicatedStorage.Packages.Polytope)

local face = Polytope.Face.RegularNGon.new(CFrame.new(0, 10, 0), 20, 6)
local tiles = Polytope.Face.Any.tile(face, {
	Type = "Grid",
	Width = { Type = "Length", Value = 2 },
	Height = { Type = "Length", Value = 2 },
})
```

- Every face looks along its normal: `CFrame.LookVector` is the normal, `right = normal:Cross(up)`. A fill lies behind it.
- The faces of a `Box` are named as those of a part are, `Enum.NormalId.Front` is -Z.
- `Type = "Count"` cuts a face into as many rows or columns as it says, `Type = "Length"` into as many as fit. A grid keeps
  the cells that are on the face whole.

## Stories

Everything under `dev/shared` that ends in `.story.luau` is a [UI Labs](https://ui-labs.luau.page) story:

- `Test` has the unit tests. Opening one runs it.
- `Visual` has something to look at for each kind of line, face and volume. Turn it, zoom, drag its points around.

**To play with them without installing anything**, open the latest run of
[ci](https://github.com/nightcycle/polytope/actions/workflows/ci.yml), download `play-stories-<your system>` at the bottom
(GitHub wants you signed in for that), unzip it, and run `play.cmd` on Windows or `sh play.sh` on Linux and macOS.
[r-interface](https://github.com/Anime-Vanguards/r-interface) draws them, it comes along under its own license.

In Studio, open `build.rbxl` with the UI Labs plugin.

## Working on it

With [rokit](https://github.com/rojo-rbx/rokit) installed, and node 22 for the last one:

```sh
sh scripts/build/init.sh        # installs the tools + packages, builds build.rbxl
r-interface --rojo dev.project.json  # the stories, live
sh scripts/ci/lint.sh
sh scripts/ci/analyze.sh
node scripts/ci/stories.mjs     # runs the tests + draws every story into build/stories
```

A test is a story that returns `Test.newStory({ ["what has to hold"] = function() ... end })`, CI finds it by its name.
