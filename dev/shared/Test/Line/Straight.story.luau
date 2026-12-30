--!strict
-- Services
-- Packages
local Package = require("@game/ReplicatedStorage/Packages/Polytope")
-- Modules
local Test = require("@game/ReplicatedStorage/Shared/Story/Test")
-- Types
-- Constants
-- Variables
-- References
-- Private Functions
local function newLine(a: Vector3, b: Vector3): Package.StraightLine
	return Package.Line.Straight.new(
		Package.Point.Vertex.new(a, Vector3.yAxis),
		Package.Point.Vertex.new(b, Vector3.yAxis)
	)
end
-- Class
return Test.newStory({
	["a line is as long as its ends are apart"] = function()
		Test.near(Package.Line.Any.magnitude(newLine(Vector3.zero, Vector3.new(3, 4, 0))), 5)
	end,

	["a line has one id in both directions"] = function()
		local a, b = Vector3.new(1, 2, 3), Vector3.new(-4, 5, -6)
		Test.equal(newLine(b, a).Id, newLine(a, b).Id)
	end,

	["points along it are kept between its ends"] = function()
		local line = newLine(Vector3.zero, Vector3.new(10, 0, 0))
		Test.nearV3(Package.Line.Any.pointAt(line, 0.25), Vector3.new(2.5, 0, 0))
		Test.nearV3(Package.Line.Any.pointAt(line, 2), Vector3.new(10, 0, 0))
		Test.nearV3(Package.Line.Any.pointAtOffset(line, 3), Vector3.new(3, 0, 0))
		Test.nearV3(Package.Line.Any.pointAtOffset(line, -3), Vector3.zero)
	end,

	["a line with no length still has a point"] = function()
		local line = newLine(Vector3.one, Vector3.one)
		Test.nearV3(Package.Line.Straight.pointAtOffset(line, 1), Vector3.one)
	end,

	["lines that cross meet where they cross"] = function()
		local a = newLine(Vector3.new(-5, 1, 0), Vector3.new(5, 1, 0))
		local b = newLine(Vector3.new(2, 1, -5), Vector3.new(2, 1, 5))
		local hit = Package.Line.Any.intersection(a, b)
		assert(hit, `they never met`)
		Test.nearV3(hit, Vector3.new(2, 1, 0))
	end,

	["lines that pass each other don't meet"] = function()
		local a = newLine(Vector3.new(-5, 0, 0), Vector3.new(5, 0, 0))
		Test.equal(Package.Line.Straight.intersection(a, newLine(Vector3.new(0, 1, -5), Vector3.new(0, 1, 5))), nil)
		-- it would cross if it went on for longer
		Test.equal(Package.Line.Straight.intersection(a, newLine(Vector3.new(0, 0, 1), Vector3.new(0, 0, 5))), nil)
	end,

	["the closest points of parallel lines are across from each other"] = function()
		local a = newLine(Vector3.zero, Vector3.new(10, 0, 0))
		local b = newLine(Vector3.new(4, 3, 0), Vector3.new(14, 3, 0))
		local closest = Package.Line.Straight.closestPoints(a, b)
		Test.near(closest.Distance, 3)
		Test.near(closest.A.Position.X, closest.B.Position.X)
	end,

	["the normal between two ends turns evenly, however long the line is"] = function()
		local a = Package.Line.Straight.new(
			Package.Point.Vertex.new(Vector3.new(-5, 0, 0), Vector3.xAxis),
			Package.Point.Vertex.new(Vector3.new(5, 0, 0), Vector3.yAxis)
		)
		local b = newLine(Vector3.new(0, 0, -5), Vector3.new(0, 0, 5))
		local closest = Package.Line.Straight.closestPoints(a, b)
		Test.nearV3(closest.A.Normal, Vector3.new(1, 1, 0).Unit)
	end,
})
