--!strict
-- Services
-- Packages
local Package = require("@game/ReplicatedStorage/Packages/Polytope")
local UILabs = require("@game/ReplicatedStorage/DevPackages/UILabs")
-- Modules
local VolumeScene = require("@game/ReplicatedStorage/Shared/Story/VolumeScene")
-- Types
-- Constants
-- Variables
-- References
-- Private Functions
-- Class
return VolumeScene.newStory({
	Name = "Box",
	Controls = {
		X = UILabs.Slider(5, 0.5, 30, 0.5),
		Y = UILabs.Slider(5, 0.5, 30, 0.5),
		Z = UILabs.Slider(5, 0.5, 30, 0.5),
	},
	NewVolume = function(cf, values)
		return Package.Volume.Box.new(cf, Vector3.new(values.X, values.Y, values.Z))
	end,
})
