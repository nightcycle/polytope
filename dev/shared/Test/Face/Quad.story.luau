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
local function newQuad(a: Vector3, b: Vector3, c: Vector3, d: Vector3): Package.QuadFace
	return Package.Face.Quad.new(
		Package.Point.Vertex.new(a, Vector3.yAxis),
		Package.Point.Basic.new(b),
		Package.Point.Vertex.new(c, Vector3.yAxis),
		Package.Point.Basic.new(d)
	)
end

local function newFlat(): Package.QuadFace
	return newQuad(Vector3.zero, Vector3.new(12, 0, 1), Vector3.new(10, 0, 11), Vector3.new(-1, 0, 9))
end

local function newFolded(): Package.QuadFace
	return newQuad(Vector3.zero, Vector3.new(12, 4, 1), Vector3.new(10, 0, 11), Vector3.new(-1, 4, 9))
end
-- Class
return Test.newStory({
	["it knows if it's flat"] = function()
		assert(newFlat().Flat, `it's flat`)
		assert(not newFolded().Flat, `it's folded`)
	end,

	["area, center + normal of a square"] = function()
		local face = newQuad(Vector3.zero, Vector3.new(4, 0, 0), Vector3.new(4, 0, 4), Vector3.new(0, 0, 4))
		Test.near(Package.Face.Any.magnitude(face), 16)
		Test.nearV3(Package.Face.Any.center(face), Vector3.new(2, 0, 2))
		Test.nearV3(Package.Face.Any.normal(face), Vector3.yAxis)
	end,

	["one id for both halves it can start from"] = function()
		local a, b, c, d = Vector3.zero, Vector3.new(12, 4, 1), Vector3.new(10, 0, 11), Vector3.new(-1, 4, 9)
		Test.equal(newQuad(c, d, a, b).Id, newQuad(a, b, c, d).Id)
	end,

	["directions are one long, folded or not"] = function()
		Expect.frame(newFlat())
		Expect.frame(newFolded())
	end,

	["edges go around it"] = function()
		Expect.loop(newFlat())
		Expect.loop(newFolded())
	end,

	["a flat one is filled whole"] = function()
		Expect.fill(newFlat(), 0.5)
	end,

	["a grid stays inside"] = function()
		local face = newFlat()
		local size: Package.TileScale = { Type = "Count", Value = 8 }
		local tiles = Package.Face.Any.tile(face, { Type = "Grid", Width = size, Height = size })
		assert(#tiles > 30, `there are only {#tiles}`)
		Expect.tiles(face, tiles)
	end,

	["as many rows as were asked for, folded or not"] = function()
		for _, face in { newFlat(), newFolded() } do
			local tiles = Package.Face.Any.tile(face, { Type = "Rows", Width = { Type = "Count", Value = 6 } })
			Test.equal(#tiles, 6)
		end
	end,

	["tiles of a folded one lie on its halves"] = function()
		local face = newFolded()
		local size: Package.TileScale = { Type = "Length", Value = 1 }
		local tiles = Package.Face.Any.tile(face, { Type = "Grid", Width = size, Height = size })
		assert(#tiles > 30, `there are only {#tiles}`)
		for _, tile in tiles do
			for _, vertex in Package.Face.Any.vertices(tile) do
				assert(Package.Face.Any.isWithin(face, vertex.Position), `one sticks out at ({vertex.Position})`)
			end
		end
	end,
})
