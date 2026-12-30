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
local function newTriangle(a: Vector3, b: Vector3, c: Vector3, normal: Vector3?): Package.TriangleFace
	local facing = normal or Vector3.yAxis
	return Package.Face.Triangle.new(
		Package.Point.Vertex.new(a, facing),
		Package.Point.Vertex.new(b, facing),
		Package.Point.Vertex.new(c, facing)
	)
end

local function newRandomTriangle(rng: Random): Package.TriangleFace
	local function nextPosition(): Vector3
		return rng:NextUnitVector() * rng:NextNumber(8, 30) + Vector3.new(100, 20, -50)
	end
	while true do
		local face = newTriangle(nextPosition(), nextPosition(), nextPosition(), rng:NextUnitVector())
		if Package.Face.Triangle.magnitude(face) > 40 then
			return face
		end
	end
	error("unreachable")
end
-- Class
return Test.newStory({
	["area, center + normal of a right triangle"] = function()
		local face = newTriangle(Vector3.zero, Vector3.new(3, 0, 0), Vector3.new(0, 0, 4))
		Test.near(Package.Face.Any.magnitude(face), 6)
		Test.nearV3(Package.Face.Any.center(face), Vector3.new(1, 0, 4 / 3))
		Test.nearV3(Package.Face.Any.normal(face), Vector3.yAxis)
	end,

	["the normals of its vertices pick the side, their order doesn't"] = function()
		local a, b, c = Vector3.zero, Vector3.new(3, 0, 0), Vector3.new(0, 0, 4)
		Test.nearV3(Package.Face.Triangle.normal(newTriangle(a, c, b)), Vector3.yAxis)
		Test.nearV3(Package.Face.Triangle.normal(newTriangle(a, b, c, -Vector3.yAxis)), -Vector3.yAxis)
	end,

	["a sliver has no area instead of a nan"] = function()
		local face = newTriangle(Vector3.zero, Vector3.new(0.1, 0, 0), Vector3.new(0.3, 0, 0))
		Test.near(Package.Face.Triangle.magnitude(face), 0)
	end,

	["one id whichever vertex comes first"] = function()
		local a, b, c = Vector3.new(1, 2, 3), Vector3.new(4, -5, 6), Vector3.new(-7, 8, 9)
		local id = newTriangle(a, b, c).Id
		Test.equal(newTriangle(b, c, a).Id, id)
		Test.equal(newTriangle(c, b, a).Id, id)
	end,

	["points on it are within, points off it aren't"] = function()
		local rng = Random.new(1)
		for _ = 1, 50 do
			local face = newRandomTriangle(rng)
			local a, b, c = face.P1.Position, face.P2.Position, face.P3.Position
			for _ = 1, 10 do
				local u, v = rng:NextNumber(), rng:NextNumber()
				if u + v > 1 then
					u, v = 1 - u, 1 - v
				end
				local point = a + (b - a) * u + (c - a) * v
				assert(Package.Face.Any.isWithin(face, point), `({point}) is on it`)
				local above = point + Package.Face.Triangle.normal(face) * 0.1
				assert(not Package.Face.Any.isWithin(face, above), `({above}) is above it`)
			end
			local outside = a + (b - a) * 0.5 - (c - a) * 0.05
			assert(not Package.Face.Any.isWithin(face, outside), `({outside}) is next to it`)
		end
	end,

	["edges, directions + fill hold for any of them"] = function()
		local rng = Random.new(2)
		for _ = 1, 25 do
			local face = newRandomTriangle(rng)
			Expect.loop(face)
			Expect.frame(face)
			Expect.fill(face, 0.5)
		end
	end,

	["flat on the ground it has directions too"] = function()
		Expect.frame(newTriangle(Vector3.zero, Vector3.new(3, 0, 0), Vector3.new(0, 0, 4)))
		Expect.frame(newTriangle(Vector3.zero, Vector3.new(3, 0, 0), Vector3.new(0, 0, 4), -Vector3.yAxis))
	end,

	["the rectangle around it holds all of it"] = function()
		local rng = Random.new(3)
		for _ = 1, 25 do
			local face = newRandomTriangle(rng)
			local fit = Package.Face.Any.fit(face, "Rectangle")
			Expect.sameDirection(Package.Face.Any.normal(fit), Package.Face.Any.normal(face))
			Expect.sameDirection(Package.Face.Any.up(fit), Package.Face.Any.up(face))
			for _, vertex in Package.Face.Any.vertices(face) do
				assert(Package.Face.Any.isWithin(fit, vertex.Position), `({vertex.Position}) sticks out`)
			end
		end
	end,

	["the rectangle around it can be turned"] = function()
		local face = newTriangle(Vector3.zero, Vector3.new(3, 0, 0), Vector3.new(0, 0, 4))
		local up = Vector3.new(3, 0, 4).Unit
		Expect.sameDirection(Package.Face.Any.up(Package.Face.Any.fit(face, "Rectangle", up)), up)
		local right = Vector3.new(4, 0, 3).Unit
		Expect.sameDirection(Package.Face.Any.right(Package.Face.Any.fit(face, "Rectangle", nil, right)), right)
	end,

	["grids of a length stay inside"] = function()
		local rng = Random.new(4)
		for _ = 1, 15 do
			local face = newRandomTriangle(rng)
			local size: Package.TileScale = { Type = "Length", Value = 1.5 }
			local tiles = Package.Face.Any.tile(face, { Type = "Grid", Width = size, Height = size })
			assert(#tiles > 0, `there are none`)
			Expect.tiles(face, tiles)
		end
	end,

	["as many rows as were asked for"] = function()
		local rng = Random.new(5)
		for _ = 1, 15 do
			local face = newRandomTriangle(rng)
			for _, direction in { Enum.FillDirection.Vertical, Enum.FillDirection.Horizontal } do
				local tiles = Package.Face.Any.tile(face, {
					Type = "Rows",
					Width = { Type = "Count", Value = 6 },
					Direction = direction,
				})
				Test.equal(#tiles, 6)
				Expect.tiles(face, tiles)
			end
		end
	end,

	["nothing asked for is nothing made"] = function()
		local face = newTriangle(Vector3.zero, Vector3.new(3, 0, 0), Vector3.new(0, 0, 4))
		local none: Package.TileScale = { Type = "Count", Value = 0 }
		Test.equal(#Package.Face.Any.tile(face, { Type = "Grid", Width = none, Height = none }), 0)
		Test.equal(#Package.Face.Any.tile(face, { Type = "Rows", Width = none }), 0)
	end,

	["a mesh gets all three corners, wound to face the normal"] = function()
		local positions: { Vector3 }, normals: { Vector3 } = {}, {}
		local faceVertices: { number }, faceNormals: { number } = {}, {}
		local mesh: any = {
			AddVertex = function(_, position: Vector3): number
				table.insert(positions, position)
				return #positions
			end,
			AddNormal = function(_, normal: Vector3): number
				table.insert(normals, normal)
				return #normals
			end,
			AddTriangle = function(_, a: number, b: number, c: number): number
				faceVertices = { a, b, c }
				return 1
			end,
			SetFaceVertices = function(_, _id: number, ids: { number })
				faceVertices = ids
			end,
			SetFaceNormals = function(_, _id: number, ids: { number })
				faceNormals = ids
			end,
		}
		for _, normal in { Vector3.yAxis, -Vector3.yAxis } do
			table.clear(positions)
			table.clear(normals)
			local face = newTriangle(Vector3.zero, Vector3.new(3, 0, 0), Vector3.new(0, 0, 4), normal)
			Package.Face.Triangle.addMeshFace(face, mesh, CFrame.identity, false)
			local a, b, c = positions[faceVertices[1]], positions[faceVertices[2]], positions[faceVertices[3]]
			Test.near((b - a):Cross(c - a).Magnitude / 2, 6)
			Expect.sameDirection((b - a):Cross(c - a), normal)
			for i = 1, 3 do
				-- each corner has the normal that was made for it
				Test.equal(faceNormals[i], faceVertices[i])
			end
			Package.Face.Triangle.addMeshFace(face, mesh, CFrame.identity, true)
			Test.equal(faceNormals[2], faceNormals[1])
			Test.equal(faceNormals[3], faceNormals[1])
		end
	end,
})
