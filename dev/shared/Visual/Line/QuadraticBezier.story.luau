--!strict
-- Services
-- Packages
local Package = require("@game/ReplicatedStorage/Packages/Polytope")
local UILabs = require("@game/ReplicatedStorage/DevPackages/UILabs")
-- Modules
local Scene = require("@game/ReplicatedStorage/Shared/Story/Scene")
-- Types
-- Constants
-- Variables
-- References
-- Private Functions
-- Class
return Scene.newStory({
	Name = "QuadraticBezier",
	Controls = { Steps = UILabs.Slider(12, 1, 40, 1), EvenlySpaced = true },
	Points = {
		P1 = Vector3.new(-8, 0, 0),
		P2 = Vector3.new(8, 0, 4),
		Middle = Vector3.new(-5, 10, 0),
	},
	Draw = function(pen, values, points)
		local curve = Package.Line.QuadraticBezier.new(
			Package.Point.Vertex.new(points.P1, Vector3.yAxis),
			Package.Point.Vertex.new(points.P2, Vector3.yAxis),
			Package.Point.Basic.new(points.Middle)
		)
		local length = Package.Line.Any.magnitude(curve)
		pen.line(points.P1, points.Middle, Color3.fromRGB(90, 95, 110))
		pen.line(points.Middle, points.P2, Color3.fromRGB(90, 95, 110))
		local previous = points.P1
		for i = 0, values.Steps do
			local alpha = i / values.Steps
			local position = if values.EvenlySpaced
				then Package.Line.Any.pointAtOffset(curve, length * alpha)
				else Package.Line.Any.pointAt(curve, alpha)
			pen.line(previous, position, Color3.fromRGB(90, 150, 255))
			pen.point(position, Color3.fromRGB(255, 225, 60))
			previous = position
		end
	end,
})
