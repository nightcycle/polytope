--!strict
-- Services
-- Packages
local Package = require("@game/ReplicatedStorage/Packages/Polytope")
local UILabs = require("@game/ReplicatedStorage/DevPackages/UILabs")
-- Modules
local Scene = require("@game/ReplicatedStorage/Shared/Story/Scene")
-- Types
type Values = { [string]: any }
-- Constants
local FACE_COLOR = Color3.fromRGB(0, 128, 255)
local EDGE_COLOR = Color3.fromRGB(150, 200, 255)
local TILE_COLOR = Color3.fromRGB(255, 140, 20)
local TILE_EDGE_COLOR = Color3.fromRGB(255, 225, 60)
-- a tile + the face it's on would flicker into each other, so the face is drawn right behind where a tile ends
local FACE_DEPTH = Package.CONSTANTS.MIN_THICKNESS * 1.2
-- Variables
-- References
-- Private Functions
local function getFormat(values: Values): Package.TileFormat?
	local count: Package.TileScale = { Type = "Count", Value = values.Count }
	if values.Tiles == "Grid" then
		return { Type = "Grid", Width = count, Height = count }
	elseif values.Tiles == "Columns" then
		return { Type = "Rows", Width = count }
	elseif values.Tiles == "Rows" then
		return { Type = "Rows", Width = count, Direction = Enum.FillDirection.Horizontal }
	else
		return nil
	end
end
-- Class
-- a face with the tiles on it, which is the same for every kind of face
local FaceScene = {}

function FaceScene.newStory(info: {
	Name: string,
	Controls: Values,
	Points: { [string]: Vector3 },
	NewFace: (values: Values, points: { [string]: Vector3 }) -> Package.Face,
})
	local controls: Values = table.clone(info.Controls)
	controls.Tiles = UILabs.Choose({ "Grid", "Columns", "Rows", "None" })
	controls.Count = UILabs.Slider(6, 1, 24, 1)
	controls.Bounds = false

	return Scene.newStory({
		Name = info.Name,
		Controls = controls,
		Points = info.Points,
		Draw = function(pen, values, points)
			local Face = Package.Face.Any
			local face = info.NewFace(values, points)
			local fill = Face.fill(face, 0.1)
			for i, cf in fill.CFrames do
				fill.CFrames[i] = cf - Face.normal(face) * FACE_DEPTH
			end
			pen.fill(fill, FACE_COLOR, 0.5)
			pen.edges(Face.edges(face), EDGE_COLOR)
			pen.directions(Face.center(face), Face.normal(face), Face.up(face), Face.right(face))
			if values.Bounds then
				pen.edges(Face.edges(Face.fit(face, "Rectangle")), Color3.new(1, 1, 1))
			end

			local format = getFormat(values)
			for _, tile in if format then Face.tile(face, format) else {} do
				pen.fill(Face.fill(tile), TILE_COLOR)
				pen.edges(Face.edges(tile), TILE_EDGE_COLOR)
			end
		end,
	})
end

return FaceScene
