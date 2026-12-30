--!strict
-- Services
-- Packages
local Package = require("@game/ReplicatedStorage/Packages/Polytope")
local UILabs = require("@game/ReplicatedStorage/DevPackages/UILabs")
-- Modules
local FaceScene = require("@game/ReplicatedStorage/Shared/Story/FaceScene")
local Rotation = require("@game/ReplicatedStorage/Shared/Story/Rotation")
-- Types
-- Constants
-- Variables
-- References
-- Private Functions
local controls = Rotation.newControls()
controls.Width = UILabs.Slider(3, 0.5, 30, 0.5)
controls.Height = UILabs.Slider(3, 0.5, 30, 0.5)
-- Class
return FaceScene.newStory({
	Name = "Rectangle",
	Controls = controls,
	Points = {},
	NewFace = function(values)
		return Package.Face.Rectangle.new(Rotation.toCFrame(values), values.Height, values.Width)
	end,
})
