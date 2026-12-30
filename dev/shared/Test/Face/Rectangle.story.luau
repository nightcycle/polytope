--!strict
-- Services
-- Packages
local Package = require("@game/ReplicatedStorage/Packages/Polytope")
-- Modules
local Expect = require("@game/ReplicatedStorage/Shared/Test/Expect")
local Test = require("@game/ReplicatedStorage/Shared/Story/Test")
-- Types
-- Constants
-- Variables
-- References
-- Private Functions
local GRID: Package.TileFormat = {
	Type = "Grid",
	Width = { Type = "Count", Value = 6 },
	Height = { Type = "Count", Value = 4 },
}

local function newRandomRectangle(rng: Random): Package.RectangleFace
	local cf = CFrame.lookAlong(rng:NextUnitVector() * 80, rng:NextUnitVector())
		* CFrame.Angles(0, 0, rng:NextNumber(0, 6))
	return Package.Face.Rectangle.new(cf, rng:NextNumber(3, 20), rng:NextNumber(3, 20))
end
-- Class
return Test.newStory({
	["it looks along its normal"] = function()
		local cf = CFrame.lookAlong(Vector3.one, Vector3.new(1, 2, 3).Unit)
		local face = Package.Face.Rectangle.new(cf, 2, 4)
		Test.nearV3(Package.Face.Any.normal(face), cf.LookVector)
		Test.nearV3(Package.Face.Any.up(face), cf.UpVector)
		Test.nearV3(Package.Face.Any.right(face), cf.RightVector)
		Test.nearV3(Package.Face.Any.center(face), Vector3.one)
		Test.near(Package.Face.Any.magnitude(face), 8)
	end,

	["its vertices face the way it does"] = function()
		local face = newRandomRectangle(Random.new(1))
		for _, vertex in Package.Face.Rectangle.vertices(face) do
			Test.nearV3(vertex.Normal, Package.Face.Any.normal(face))
		end
	end,

	["edges, directions + fill hold for any of them"] = function()
		local rng = Random.new(2)
		for _ = 1, 25 do
			local face = newRandomRectangle(rng)
			Expect.loop(face)
			Expect.frame(face)
			Expect.fill(face, 0.5)
		end
	end,

	["the rectangle around it is itself"] = function()
		local rng = Random.new(3)
		for _ = 1, 25 do
			local face = newRandomRectangle(rng)
			local fit = Package.Face.Any.fit(face, "Rectangle")
			assert(fit.Type == "Rectangle", `it's a {fit.Type}`)
			assert(fit.Center:FuzzyEq(face.Center, 0.001), `({fit.Center}) isn't ({face.Center})`)
			Test.near(fit.Width, face.Width)
			Test.near(fit.Height, face.Height)
		end
	end,

	["a grid has exactly the cells that were asked for + covers it"] = function()
		local rng = Random.new(4)
		for _ = 1, 25 do
			local face = newRandomRectangle(rng)
			local tiles = Package.Face.Any.tile(face, GRID)
			Test.equal(#tiles, 24)
			Expect.tiles(face, tiles)
			local area = 0
			for _, tile in tiles do
				area += Package.Face.Any.magnitude(tile)
			end
			Test.near(area, Package.Face.Any.magnitude(face), 0.05)
		end
	end,

	["as many rows as were asked for, both ways"] = function()
		local rng = Random.new(5)
		for _ = 1, 25 do
			local face = newRandomRectangle(rng)
			for _, direction in { Enum.FillDirection.Vertical, Enum.FillDirection.Horizontal } do
				local tiles = Package.Face.Any.tile(face, {
					Type = "Rows",
					Width = { Type = "Count", Value = 5 },
					Direction = direction,
				})
				Test.equal(#tiles, 5)
				Expect.tiles(face, tiles)
			end
		end
	end,

	["rows can be tiled + drawn like any other face"] = function()
		local face = newRandomRectangle(Random.new(6))
		for _, tile in Package.Face.Any.tile(face, { Type = "Rows", Width = { Type = "Length", Value = 1 } }) do
			assert(tile.Id, `it has no id`)
			Expect.frame(tile)
			Expect.fill(tile, 0.1)
		end
	end,

	["rows snap to a multiple"] = function()
		local face = Package.Face.Rectangle.new(CFrame.identity, 7, 10)
		local tiles = Package.Face.Any.tile(face, { Type = "Rows", Width = { Type = "Length", Value = 2 }, SnapTo = 2 })
		Test.equal(#tiles, 5)
		for _, tile in tiles do
			assert(tile.Type == "Rectangle", `it's a {tile.Type}`)
			-- 3.5 to both sides of the center holds one whole multiple of 2
			Test.near(tile.Height, 4)
		end
	end,

	["something longer than it is doesn't fit once"] = function()
		local face = Package.Face.Rectangle.new(CFrame.identity, 2, 2)
		Test.equal(#Package.Face.Any.tile(face, { Type = "Rows", Width = { Type = "Length", Value = 3 } }), 0)
	end,
})
