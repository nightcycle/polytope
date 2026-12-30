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
	Name = "Icosphere",
	Controls = { Diameter = UILabs.Slider(25, 1, 100, 1), Subdivisions = UILabs.Slider(1, 0, 3, 1) },
	NewVolume = function(cf, values)
		return Package.Volume.Icosphere.new(cf, values.Diameter, values.Subdivisions)
	end,
})
