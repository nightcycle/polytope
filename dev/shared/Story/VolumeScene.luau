--!strict
-- Services
-- Packages
local Package = require("@game/ReplicatedStorage/Packages/Polytope")
-- Modules
local Rotation = require("@game/ReplicatedStorage/Shared/Story/Rotation")
local Scene = require("@game/ReplicatedStorage/Shared/Story/Scene")
-- Types
type Values = { [string]: any }
-- Constants
local FACE_COLOR = Color3.fromRGB(0, 128, 255)
local EDGE_COLOR = Color3.fromRGB(150, 200, 255)
local NORMAL_COLOR = Color3.new(1, 1, 0)
-- a normal, compared to how large its face is
local NORMAL_LENGTH = 0.3
-- Variables
-- References
-- Private Functions
-- Class
-- a volume with the normals of its faces, which is the same for every kind of volume
local VolumeScene = {}

function VolumeScene.newStory(info: {
	Name: string,
	Controls: Values,
	NewVolume: (cf: CFrame, values: Values) -> Package.Volume,
})
	local controls: Values = Rotation.newControls()
	for name, control in info.Controls do
		controls[name] = control
	end
	controls.Normals = true
	controls.SeeThrough = false

	return Scene.newStory({
		Name = info.Name,
		Controls = controls,
		Points = {},
		Draw = function(pen, values)
			local volume = info.NewVolume(Rotation.toCFrame(values), values)
			pen.fill(Package.Volume.Any.fill(volume, 0.05), FACE_COLOR, if values.SeeThrough then 0.6 else 0)
			pen.edges(Package.Volume.Any.edges(volume), EDGE_COLOR)
			for _, face in if values.Normals then Package.Volume.Any.faces(volume) else {} do
				local center = Package.Face.Any.center(face)
				local length = math.sqrt(Package.Face.Any.magnitude(face)) * NORMAL_LENGTH
				pen.line(center, center + Package.Face.Any.normal(face) * length, NORMAL_COLOR)
			end
		end,
	})
end

return VolumeScene
