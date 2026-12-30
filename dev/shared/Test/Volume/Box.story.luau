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
-- the direction each face of a part looks in, which is what a box has to agree with
local BOX_CF = CFrame.new(5, 6, 7) * CFrame.Angles(0.3, 0.9, -0.4)
local BOX_SIZE = Vector3.new(3, 5, 8)
-- Class
return Test.newStory({
	["a box is closed + every face points outwards"] = function()
		Expect.solid(Package.Volume.Box.new(BOX_CF, BOX_SIZE), 8, 12, 6)
	end,

	["the faces of a box are named as those of a part are"] = function()
		local box = Package.Volume.Box.new(BOX_CF, BOX_SIZE)
		for normalId, face in box.Faces do
			local direction: Vector3 = Vector3.FromNormalId(normalId)
			Test.nearV3(Package.Face.Rectangle.normal(face), (BOX_CF:VectorToWorldSpace(direction)))
			Test.nearV3(Package.Face.Rectangle.center(face), (BOX_CF:PointToWorldSpace(direction * BOX_SIZE / 2)))
		end
	end,

	["the faces of a box are as large as it is"] = function()
		local area = 0
		for _, face in Package.Volume.Box.faces(Package.Volume.Box.new(BOX_CF, BOX_SIZE)) do
			area += Package.Face.Rectangle.magnitude(face)
			Expect.frame(face)
		end
		Test.near(area, 2 * (3 * 5 + 5 * 8 + 8 * 3))
	end,

	["the walls of a box stay inside of it"] = function()
		local box = Package.Volume.Box.new(BOX_CF, BOX_SIZE)
		local fill = Package.Volume.Any.fill(box, 0.5)
		Test.equal(#fill.Parts, 6)
		for i, part in fill.Parts do
			for x = -1, 1, 2 do
				for y = -1, 1, 2 do
					for z = -1, 1, 2 do
						local corner = fill.CFrames[i]:PointToWorldSpace(part.Size / 2 * Vector3.new(x, y, z))
						local offset = BOX_CF:PointToObjectSpace(corner):Abs() - BOX_SIZE / 2
						assert(math.max(offset.X, offset.Y, offset.Z) < 0.001, `wall {i} sticks out by ({offset})`)
					end
				end
			end
		end
		Package.InstanceCache.clearAll(true)
	end,

	["a solid box is one part"] = function()
		local fill = Package.Volume.Any.fill(Package.Volume.Box.new(BOX_CF, BOX_SIZE))
		Test.equal(#fill.Parts, 1)
		Test.nearV3(fill.Parts[1].Size, BOX_SIZE)
		Test.near(Package.Volume.Any.magnitude(Package.Volume.Box.new(BOX_CF, BOX_SIZE)), 120)
		Package.InstanceCache.clearAll(true)
	end,
})
