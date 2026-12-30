--!strict
-- Services
-- Packages
local UILabs = require("@game/ReplicatedStorage/DevPackages/UILabs")
-- Modules
-- Types
-- Constants
-- Variables
-- References
-- Private Functions
-- Class
-- sliders for a story about something that can be turned
local Rotation = {}

function Rotation.newControls(): { [string]: any }
	return {
		Pitch = UILabs.Slider(0, -180, 180, 5),
		Yaw = UILabs.Slider(0, -180, 180, 5),
		Roll = UILabs.Slider(0, -180, 180, 5),
	}
end

function Rotation.toCFrame(values: { [string]: any }): CFrame
	return CFrame.fromEulerAnglesYXZ(math.rad(values.Pitch), math.rad(values.Yaw), math.rad(values.Roll))
end

return Rotation
