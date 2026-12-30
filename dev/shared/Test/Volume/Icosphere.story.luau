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
local CENTER = CFrame.new(-40, 30, 20) * CFrame.Angles(0.5, 1, 1.5)
local DIAMETER = 25

-- what's inside of its faces, one pyramid down to the center at a time
local function getVolume(volume: Package.Volume): number
	local center = Package.Volume.Any.cframe(volume).Position
	local total = 0
	for _, face in Package.Volume.Any.faces(volume) do
		assert(face.Type == "Triangle", `it's a {face.Type}`)
		local a, b, c = face.P1.Position - center, face.P2.Position - center, face.P3.Position - center
		total += math.abs(a:Dot(b:Cross(c))) / 6
	end
	return total
end
-- Class
return Test.newStory({
	["an icosahedron is closed + every face points outwards"] = function()
		Expect.solid(Package.Volume.RegularIcosahedron.new(CENTER, DIAMETER), 12, 30, 20)
	end,

	["an icosahedron's edges are all as long"] = function()
		local edges = Package.Volume.RegularIcosahedron.edges(Package.Volume.RegularIcosahedron.new(CENTER, DIAMETER))
		for _, edge in edges do
			Test.near(Package.Line.Any.magnitude(edge), Package.Line.Any.magnitude(edges[1]))
		end
	end,

	["an icosphere splits every face in four + stays closed"] = function()
		for subdivisions = 0, 2 do
			local faceCount = 20 * 4 ^ subdivisions
			local sphere = Package.Volume.Icosphere.new(CENTER, DIAMETER, subdivisions)
			Expect.solid(sphere, faceCount / 2 + 2, faceCount * 3 / 2, faceCount)
		end
	end,

	["an icosphere's vertices are all on the sphere"] = function()
		for _, vertex in Package.Volume.Any.vertices(Package.Volume.Icosphere.new(CENTER, DIAMETER, 3)) do
			Test.near((vertex.Position - CENTER.Position).Magnitude, DIAMETER / 2)
			Test.nearV3(vertex.Normal, (vertex.Position - CENTER.Position).Unit)
		end
	end,

	["a large one far away is closed too"] = function()
		local sphere = Package.Volume.Icosphere.new(CFrame.new(900, -400, 650), 200, 3)
		Test.equal(#Package.Volume.Any.vertices(sphere), 642)
		Test.equal(#Package.Volume.Any.edges(sphere), 1920)
	end,

	["how much is inside comes out of the faces"] = function()
		local icosahedron = Package.Volume.RegularIcosahedron.new(CENTER, DIAMETER)
		Test.near(Package.Volume.Any.magnitude(icosahedron), getVolume(icosahedron), 1)
		for subdivisions = 0, 3 do
			local sphere = Package.Volume.Icosphere.new(CENTER, DIAMETER, subdivisions)
			Test.near(Package.Volume.Any.magnitude(sphere), getVolume(sphere), 1)
		end
	end,

	["an icosphere isn't mistaken for an icosahedron"] = function()
		local sphere = Package.Volume.Any.hash(Package.Volume.Icosphere.new(CENTER, DIAMETER, 1))
		local icosahedron = Package.Volume.Any.hash(Package.Volume.RegularIcosahedron.new(CENTER, DIAMETER))
		local prefix = string.match(sphere, "^%a+")
		assert(prefix ~= string.match(icosahedron, "^%a+"), `both start with "{prefix}"`)
	end,

	["volumes are frozen"] = function()
		assert(table.isfrozen(Package.Volume.Box.new(CENTER, Vector3.one)), `box isn't`)
		assert(table.isfrozen(Package.Volume.RegularIcosahedron.new(CENTER, 5)), `icosahedron isn't`)
		assert(table.isfrozen(Package.Volume.Icosphere.new(CENTER, 5, 1)), `icosphere isn't`)
	end,

	["a fill has two wedges for each face"] = function()
		local fill = Package.Volume.Any.fill(Package.Volume.Icosphere.new(CENTER, DIAMETER, 1), 0.2)
		Test.equal(#fill.Parts, 160)
		Test.equal(#fill.CFrames, 160)
		Package.InstanceCache.clearAll(true)
	end,
})
