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
controls.Sides = UILabs.Slider(6, 3, 32, 1)
controls.Diameter = UILabs.Slider(50, 1, 100, 1)
-- Class
return FaceScene.newStory({
	Name = "RegularNGon",
	Controls = controls,
	Points = {},
	NewFace = function(values)
		return Package.Face.RegularNGon.new(Rotation.toCFrame(values), values.Diameter, values.Sides)
	end,
})
