--!strict
-- Services
-- Packages
local Package = require("@game/ReplicatedStorage/Packages/Polytope")
-- Modules
local Scene = require("@game/ReplicatedStorage/Shared/Story/Scene")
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
return Scene.newStory({
	Name = "Intersection",
	Controls = {},
	Points = {
		A1 = Vector3.new(11, 1, 1),
		A2 = Vector3.new(1, 1, 7),
		B1 = Vector3.new(1, 6, 1),
		B2 = Vector3.new(9, 0, 10),
	},
	Draw = function(pen, _values, points)
		local a, b = newLine(points.A1, points.A2), newLine(points.B1, points.B2)
		pen.edges({ a }, Color3.fromRGB(255, 90, 90))
		pen.edges({ b }, Color3.fromRGB(90, 150, 255))
		-- green once they meet
		local isHit = Package.Line.Any.intersection(a, b) ~= nil
		local color = if isHit then Color3.fromRGB(80, 230, 120) else Color3.fromRGB(255, 225, 60)
		local closest = Package.Line.Straight.closestPoints(a, b)
		pen.point(closest.A.Position, color)
		pen.point(closest.B.Position, color)
		pen.line(closest.A.Position, closest.B.Position, color)
	end,
})
