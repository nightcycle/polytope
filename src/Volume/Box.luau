--!strict
-- Services
-- Packages
-- Modules
local Face = require(script.Parent.Parent.Face)
local InstanceCache = require(script.Parent.Parent.InstanceCache)
local Line = require(script.Parent.Parent.Line)
local Point = require(script.Parent.Parent.Point)
local Util = require(script.Parent.Parent.Util)
local VolumeUtil = require(script.Parent.Parent.VolumeUtil)
-- Types
export type BoxVolume = VolumeUtil.BoxVolume
-- Constants
local CONSTANTS = require(script.Parent.Parent.CONSTANTS)
-- where the corners are, in halves of its size
local CORNERS = {
	Vector3.new(1, 1, 1),
	Vector3.new(-1, 1, 1),
	Vector3.new(-1, -1, 1),
	Vector3.new(-1, -1, -1),
	Vector3.new(1, -1, -1),
	Vector3.new(1, 1, -1),
	Vector3.new(1, -1, 1),
	Vector3.new(-1, 1, -1),
}
-- which corners have an edge between them: those that differ along one axis
local EDGES = {
	-- along z
	{ 1, 6 },
	{ 7, 5 },
	{ 2, 8 },
	{ 3, 4 },
	-- along x
	{ 1, 2 },
	{ 6, 8 },
	{ 7, 3 },
	{ 5, 4 },
	-- along y
	{ 1, 7 },
	{ 6, 5 },
	{ 2, 3 },
	{ 8, 4 },
}
-- Variables
-- References
-- Private Functions
-- named + turned as a part has them, with the normal outwards
local function newFace(cf: CFrame, size: Vector3, normalId: Enum.NormalId): Face.RectangleFace
	local normal = Vector3.FromNormalId(normalId)
	local up = if normal.Y == 0 then Vector3.yAxis else Vector3.zAxis
	local right = normal:Cross(up)
	return Face.Rectangle.new(
		cf * CFrame.lookAlong(normal * size / 2, normal, up),
		math.abs(size:Dot(up)),
		math.abs(size:Dot(right))
	)
end
-- Class
local Box = {}

function Box.new(cf: CFrame, size: Vector3): BoxVolume
	local vertices: { Point.VertexPoint } = {}
	for i, corner in CORNERS do
		local position = cf:PointToWorldSpace(corner * size / 2)
		vertices[i] = Point.Vertex.new(position, (position - cf.Position).Unit)
	end

	local edges: { Line.StraightLine } = {}
	for i, edge in EDGES do
		edges[i] = Line.Straight.new(vertices[edge[1]], vertices[edge[2]])
	end

	local faces: { [Enum.NormalId]: Face.RectangleFace } = {}
	for _, normalId in Enum.NormalId:GetEnumItems() do
		faces[normalId] = newFace(cf, size, normalId)
	end

	local out: BoxVolume = {
		Type = "Box" :: "Box",
		Id = Util.hashPair(Util.hashCFrame(cf), Util.hashV3(size, CONSTANTS.FUZZY_EQ.LENGTH)),
		Center = cf,
		Size = size,
		Vertices = vertices,
		Edges = edges,
		Faces = faces,
	}
	table.freeze(out)
	table.freeze(out.Vertices)
	table.freeze(out.Edges)
	table.freeze(out.Faces)
	return out :: BoxVolume
end

function Box.vertices(volume: BoxVolume): { Point.VertexPoint }
	return table.clone(volume.Vertices)
end

function Box.edges(volume: BoxVolume): { Line.StraightLine }
	return table.clone(volume.Edges)
end

function Box.faces(volume: BoxVolume): { Face.RectangleFace }
	local out = table.create(6) :: { Face.RectangleFace }
	for _, v in volume.Faces do
		table.insert(out, v)
	end
	return out
end

function Box.fill(volume: BoxVolume, thickness: number?): VolumeUtil.FillResult
	if thickness then
		local parts: { BasePart } = table.create(6) :: { BasePart }
		local cfs: { CFrame } = table.create(6) :: { CFrame }
		for _, v in volume.Faces do
			local res = Face.Rectangle.fill(v, thickness)
			Util.join(parts, res.Parts)
			Util.join(cfs, res.CFrames)
		end
		return {
			Parts = parts,
			CFrames = cfs,
		}
	else
		local part = InstanceCache.Class.Part:allocate()
		part.Size = volume.Size
		return {
			Parts = { part },
			CFrames = { volume.Center },
		}
	end
end

function Box.cframe(volume: BoxVolume): CFrame
	return volume.Center
end

function Box.hash(volume: BoxVolume): string
	return `VB{volume.Id}`
end

function Box.magnitude(volume: BoxVolume): number
	return volume.Size.X * volume.Size.Y * volume.Size.Z
end

function Box.debug(volume: BoxVolume): { Instance }
	local out: { Instance } = {}

	for _, face in Box.faces(volume) do
		Util.join(out, Face.Any.debug(face))
	end

	return out
end

return Box
