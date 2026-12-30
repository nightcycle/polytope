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
local function newCurve(a: Vector3, middle: Vector3, b: Vector3): Package.QuadraticBezierLine
	return Package.Line.QuadraticBezier.new(
		Package.Point.Vertex.new(a, Vector3.yAxis),
		Package.Point.Vertex.new(b, Vector3.yAxis),
		Package.Point.Basic.new(middle)
	)
end

local function measure(curve: Package.QuadraticBezierLine, steps: number): number
	local length = 0
	for i = 1, steps do
		length += (Package.Line.QuadraticBezier.pointAt(curve, i / steps) - Package.Line.QuadraticBezier.pointAt(
			curve,
			(i - 1) / steps
		)).Magnitude
	end
	return length
end
-- Class
return Test.newStory({
	["it starts + ends at its ends"] = function()
		local curve = newCurve(Vector3.zero, Vector3.new(5, 10, 0), Vector3.new(10, 0, 0))
		Test.nearV3(Package.Line.Any.pointAt(curve, 0), Vector3.zero)
		Test.nearV3(Package.Line.Any.pointAt(curve, 0.5), Vector3.new(5, 5, 0))
		Test.nearV3(Package.Line.Any.pointAt(curve, 1), Vector3.new(10, 0, 0))
	end,

	["points along it are kept between its ends"] = function()
		local curve = newCurve(Vector3.zero, Vector3.new(5, 10, 0), Vector3.new(10, 0, 0))
		Test.nearV3(Package.Line.Any.pointAt(curve, 2), Vector3.new(10, 0, 0))
		Test.nearV3(Package.Line.Any.pointAt(curve, -1), Vector3.zero)
	end,

	["it's as long as many short steps along it"] = function()
		local curve = newCurve(Vector3.zero, Vector3.new(2, 10, 3), Vector3.new(10, 0, -4))
		Test.near(Package.Line.Any.magnitude(curve), measure(curve, 500), 0.01)
	end,

	["a straight one has a length too"] = function()
		local even = newCurve(Vector3.zero, Vector3.new(5, 0, 0), Vector3.new(10, 0, 0))
		Test.near(Package.Line.Any.magnitude(even), 10)
		local uneven = newCurve(Vector3.zero, Vector3.new(2, 0, 0), Vector3.new(10, 0, 0))
		Test.near(Package.Line.Any.magnitude(uneven), 10)
		-- it goes past its end + comes back
		local back = newCurve(Vector3.zero, Vector3.new(20, 0, 0), Vector3.new(10, 0, 0))
		Test.near(Package.Line.Any.magnitude(back), measure(back, 500), 0.01)
	end,

	["an offset is a distance along the curve"] = function()
		local curve = newCurve(Vector3.zero, Vector3.new(1, 0, 0), Vector3.new(10, 10, 0))
		local length = Package.Line.Any.magnitude(curve)
		local previous = Package.Line.Any.pointAtOffset(curve, 0)
		for i = 1, 20 do
			local point = Package.Line.Any.pointAtOffset(curve, length * i / 20)
			Test.near((point - previous).Magnitude, length / 20, 0.02)
			previous = point
		end
		Test.nearV3(previous, Vector3.new(10, 10, 0))
	end,
})
