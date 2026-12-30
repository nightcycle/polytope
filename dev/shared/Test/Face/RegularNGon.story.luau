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
local function newRandomNGon(rng: Random, sideCount: number): Package.RegularNGonFace
	local cf = CFrame.lookAlong(rng:NextUnitVector() * 40, rng:NextUnitVector())
		* CFrame.Angles(0, 0, rng:NextNumber(0, 6))
	return Package.Face.RegularNGon.new(cf, rng:NextNumber(10, 25), sideCount)
end
-- Class
return Test.newStory({
	["four sides are a square"] = function()
		local face = Package.Face.RegularNGon.new(CFrame.identity, 2, 4)
		Test.near(Package.Face.Any.magnitude(face), 2)
		Test.equal(#Package.Face.Any.vertices(face), 4)
	end,

	["it looks along its normal + so do its triangles"] = function()
		local cf = CFrame.lookAlong(Vector3.one, Vector3.new(3, 2, 1).Unit)
		local face = Package.Face.RegularNGon.new(cf, 5, 7)
		Test.nearV3(Package.Face.Any.normal(face), cf.LookVector)
		for _, triangle in face.Triangles do
			Test.nearV3(Package.Face.Triangle.normal(triangle), cf.LookVector)
		end
	end,

	["its triangles are as large as it is"] = function()
		local rng = Random.new(1)
		for sideCount = 3, 20 do
			local face = newRandomNGon(rng, sideCount)
			local area = 0
			for _, triangle in face.Triangles do
				area += Package.Face.Triangle.magnitude(triangle)
			end
			Test.near(area, Package.Face.Any.magnitude(face), 0.01)
		end
	end,

	["edges, directions + fill hold for any of them"] = function()
		local rng = Random.new(2)
		for sideCount = 3, 20 do
			local face = newRandomNGon(rng, sideCount)
			Expect.loop(face)
			Expect.frame(face)
			Expect.fill(face, 0.5)
		end
	end,

	["the rectangle around it holds all of it + no more"] = function()
		local square = Package.Face.Any.fit(Package.Face.RegularNGon.new(CFrame.identity, 2, 4), "Rectangle")
		Test.near(Package.Face.Any.magnitude(square), 4)
		local rng = Random.new(3)
		for sideCount = 3, 20 do
			local face = newRandomNGon(rng, sideCount)
			local fit = Package.Face.Any.fit(face, "Rectangle")
			for _, vertex in Package.Face.Any.vertices(face) do
				assert(Package.Face.Any.isWithin(fit, vertex.Position), `({vertex.Position}) sticks out`)
			end
		end
	end,

	["the rectangle around it is turned the way it is, unless it's told otherwise"] = function()
		local face = newRandomNGon(Random.new(5), 6)
		Expect.sameDirection(Package.Face.Any.up(Package.Face.Any.fit(face, "Rectangle")), face.Center.UpVector)
		local right = face.Center.UpVector
		Expect.sameDirection(Package.Face.Any.right(Package.Face.Any.fit(face, "Rectangle", nil, right)), right)
	end,

	["tiles stay inside, few sides or many"] = function()
		local rng = Random.new(4)
		local size: Package.TileScale = { Type = "Count", Value = 6 }
		for _, sideCount in { 3, 4, 5, 6, 12, 13, 32 } do
			local face = newRandomNGon(rng, sideCount)
			local rows = Package.Face.Any.tile(face, { Type = "Rows", Width = size })
			Test.equal(#rows, 6)
			Expect.tiles(face, rows)
			local cells = Package.Face.Any.tile(face, { Type = "Grid", Width = size, Height = size })
			assert(#cells >= 9, `{sideCount} sides hold only {#cells}`)
			Expect.tiles(face, cells)
		end
	end,
})
