--!strict
-- Services
-- Packages
local Package = require("@game/ReplicatedStorage/Packages/Polytope")
-- Modules
local FaceScene = require("@game/ReplicatedStorage/Shared/Story/FaceScene")
-- Types
-- Constants
-- Variables
-- References
-- Private Functions
-- Class
return FaceScene.newStory({
	Name = "Quad",
	Controls = { Flip = false },
	Points = {
		P1 = Vector3.new(0, 0, 0),
		P2 = Vector3.new(11, 1, 1),
		P3 = Vector3.new(11, 1, 11),
		P4 = Vector3.new(1, 1, 11),
	},
	NewFace = function(values, points)
		local normal = if values.Flip then -Vector3.yAxis else Vector3.yAxis
		return Package.Face.Quad.new(
			Package.Point.Vertex.new(points.P1, normal),
			Package.Point.Basic.new(points.P2),
			Package.Point.Vertex.new(points.P3, normal),
			Package.Point.Basic.new(points.P4)
		)
	end,
})
