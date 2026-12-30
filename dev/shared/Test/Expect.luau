--!strict
-- Services
-- Packages
local Package = require("@game/ReplicatedStorage/Packages/Polytope")
-- Modules
local Test = require("@game/ReplicatedStorage/Shared/Story/Test")
-- Types
type Face = Package.Face
type Volume = Package.Volume
-- Constants
-- how much of a part may stick out of what it fills
local TOLERANCE = 0.01
-- Variables
-- References
-- Private Functions
local function getCorners(part: BasePart, cf: CFrame): { Vector3 }
	local corners: { Vector3 } = {}
	for x = -1, 1, 2 do
		for y = -1, 1, 2 do
			for z = -1, 1, 2 do
				-- a wedge has nothing at the top of its front
				if part:IsA("WedgePart") and y == 1 and z == -1 then
					continue
				end
				table.insert(corners, (cf:PointToWorldSpace(part.Size / 2 * Vector3.new(x, y, z))))
			end
		end
	end
	return corners
end
-- Class
-- what has to be true of any face or volume, whichever kind it is
local Expect = {}

function Expect.sameDirection(value: Vector3, expected: Vector3)
	Test.nearV3(value.Unit, expected.Unit)
end

-- its directions are a frame that looks along the normal
function Expect.frame(face: Face)
	local normal, up, right = Package.Face.Any.normal(face), Package.Face.Any.up(face), Package.Face.Any.right(face)
	Test.near(normal.Magnitude, 1)
	Test.near(up.Magnitude, 1)
	Test.near(right.Magnitude, 1)
	Test.near(normal:Dot(up), 0)
	Test.nearV3(right, normal:Cross(up))
end

-- a fill lies behind the face, is as thick as it was asked to be + covers exactly the face
function Expect.fill(face: Face, thickness: number)
	local fill = Package.Face.Any.fill(face, thickness)
	Test.equal(#fill.Parts, #fill.CFrames)
	local normal, center = Package.Face.Any.normal(face), Package.Face.Any.center(face)
	local volume = 0
	for i, part in fill.Parts do
		local size = part.Size
		volume += size.X * size.Y * size.Z * (if part:IsA("WedgePart") then 0.5 else 1)
		for _, corner in getCorners(part, fill.CFrames[i]) do
			local depth = (corner - center):Dot(normal)
			assert(depth <= TOLERANCE and depth >= -thickness - TOLERANCE, `a corner is {depth} in front of the face`)
			local onFace = corner - normal * depth
			assert(
				Package.Face.Any.isWithin(face, onFace + (center - onFace) * 0.001),
				`a corner sticks out of the face at ({corner})`
			)
		end
	end
	Test.near(volume, Package.Face.Any.magnitude(face) * thickness, Package.Face.Any.magnitude(face) * 0.001)
	Package.InstanceCache.clearAll(true)
end

-- none of them sticks out of the face, faces another way or lies on top of another
function Expect.tiles(face: Face, tiles: { Face })
	local normal = Package.Face.Any.normal(face)
	local area = 0
	for i, tile in tiles do
		assert(tile.Type == "Rectangle", `tile {i} is a {tile.Type}`)
		assert(typeof(tile.Center) == "CFrame", `the center of tile {i} is a {typeof(tile.Center)}`)
		Expect.sameDirection(Package.Face.Any.normal(tile), normal)
		area += tile.Width * tile.Height
		for _, vertex in Package.Face.Any.vertices(tile) do
			assert(Package.Face.Any.isWithin(face, vertex.Position), `tile {i} sticks out at ({vertex.Position})`)
		end
		for j = i + 1, #tiles do
			local other = tiles[j]
			assert(other.Type == "Rectangle", `tile {j} is a {other.Type}`)
			local offset = tile.Center:PointToObjectSpace(other.Center.Position)
			assert(
				math.abs(offset.X) >= (tile.Width + other.Width) / 2 - TOLERANCE
					or math.abs(offset.Y) >= (tile.Height + other.Height) / 2 - TOLERANCE,
				`tile {i} lies on tile {j}`
			)
		end
	end
	assert(area <= Package.Face.Any.magnitude(face) + TOLERANCE, `the tiles are larger than the face`)
end

-- edges that go around in one loop, one for each vertex
function Expect.loop(face: Face)
	local edges, vertices = Package.Face.Any.edges(face), Package.Face.Any.vertices(face)
	Test.equal(#edges, #vertices)
	for i, edge in edges do
		Test.nearV3(edges[i % #edges + 1].P1.Position, edge.P2.Position)
	end
end

-- closed, every face outwards, + V - E + F = 2
function Expect.solid(volume: Volume, vertexCount: number, edgeCount: number, faceCount: number)
	local vertices = Package.Volume.Any.vertices(volume)
	local edges = Package.Volume.Any.edges(volume)
	local faces = Package.Volume.Any.faces(volume)
	Test.equal(#vertices, vertexCount)
	Test.equal(#edges, edgeCount)
	Test.equal(#faces, faceCount)
	Test.equal(#vertices - #edges + #faces, 2)

	local center = Package.Volume.Any.cframe(volume).Position
	local sideCount = 0
	for i, face in faces do
		local outwards = Package.Face.Any.center(face) - center
		assert(Package.Face.Any.normal(face):Dot(outwards) > 0, `face {i} points inwards`)
		for _, side in Package.Face.Any.edges(face) do
			sideCount += 1
			local isFound = false
			for _, edge in edges do
				local a, b, c, d = edge.P1.Position, edge.P2.Position, side.P1.Position, side.P2.Position
				if (a:FuzzyEq(c) and b:FuzzyEq(d)) or (a:FuzzyEq(d) and b:FuzzyEq(c)) then
					isFound = true
					break
				end
			end
			assert(isFound, `a side of face {i} isn't among the edges`)
		end
	end
	Test.equal(sideCount, 2 * #edges)
end

return Expect
