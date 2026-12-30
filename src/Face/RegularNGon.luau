--!strict
-- Services
-- Packages
-- Modules
local FaceUtil = require(script.Parent.Parent.FaceUtil)
local Line = require(script.Parent.Parent.Line)
local Point = require(script.Parent.Parent.Point)
local Triangle = require(script.Parent.Triangle)
local Util = require(script.Parent.Parent.Util)
-- Types
export type RegularNGonFace = FaceUtil.RegularNGonFace
-- Constants
local CONSTANTS = require(script.Parent.Parent.CONSTANTS)
-- Variables
-- References
-- Private Functions
-- it's turned some way already, which holds unless it's told otherwise
local function getUp(face: RegularNGonFace, up: Vector3?, right: Vector3?): Vector3?
	return up or (if right then nil else face.Center.UpVector)
end
-- Class
local RegularNGon = {}

function RegularNGon.new(center: CFrame, diameter: number, sideCount: number): RegularNGonFace
	assert(sideCount >= 3, `{sideCount} sides don't make a face`)
	local vertices = {}
	for i = 1, sideCount do
		local angle = math.rad((i - 1) * 360 / sideCount)
		vertices[i] = Point.Vertex.new(
			(center * CFrame.new(math.sin(angle) * diameter / 2, math.cos(angle) * diameter / 2, 0)).Position,
			center.LookVector
		)
	end

	local face = {
		Type = "RegularNGon" :: "RegularNGon",
		Id = Util.hash3(Util.hashCFrame(center), sideCount, math.round(diameter / CONSTANTS.FUZZY_EQ.LENGTH)),
		Triangles = {},
		Center = center,
		Vertices = vertices,
		SideCount = sideCount,
		Diameter = diameter,
	}

	local centerV = Point.Vertex.new(center.Position, center.LookVector)
	for i, vertex in vertices do
		table.insert(face.Triangles, Triangle.new(vertex, vertices[i % #vertices + 1], centerV))
	end

	table.freeze(face.Vertices)
	table.freeze(face.Triangles)
	table.freeze(face)
	return face :: RegularNGonFace
end

function RegularNGon.fill(face: RegularNGonFace, thickness: number?): FaceUtil.FillResult
	local cfList: { CFrame } = {}
	local partList: { BasePart } = {}
	for _, tri in face.Triangles do
		local tResult = Triangle.fill(tri, thickness)
		Util.join(cfList, tResult.CFrames)
		Util.join(partList, tResult.Parts)
	end
	return {
		CFrames = cfList,
		Parts = partList,
	}
end

function RegularNGon.normal(face: RegularNGonFace): Vector3
	return face.Center.LookVector
end

function RegularNGon.up(face: RegularNGonFace): Vector3
	return face.Center.UpVector
end

function RegularNGon.right(face: RegularNGonFace): Vector3
	return face.Center.RightVector
end

function RegularNGon.center(face: RegularNGonFace): Vector3
	return face.Center.Position
end

function RegularNGon.magnitude(face: RegularNGonFace): number
	return 0.5 * face.SideCount * (face.Diameter / 2) ^ 2 * math.sin(2 * math.pi / face.SideCount)
end

function RegularNGon.isWithin(face: RegularNGonFace, point: Vector3): boolean
	for _, tri in face.Triangles do
		if Triangle.isWithin(tri, point) then
			return true
		end
	end
	return false
end

function RegularNGon.fit(
	face: RegularNGonFace,
	containmentType: FaceUtil.ContainmentType,
	up: Vector3?,
	right: Vector3?
): FaceUtil.Face
	return FaceUtil.fit(
		RegularNGon.vertices(face) :: { Point.Point },
		RegularNGon.normal(face),
		containmentType,
		getUp(face, up, right),
		right
	)
end

function RegularNGon.tile(
	face: RegularNGonFace,
	format: FaceUtil.TileFormat,
	up: Vector3?,
	right: Vector3?
): { FaceUtil.Face }
	return FaceUtil.tile(
		RegularNGon.vertices(face) :: { Point.Point },
		RegularNGon.normal(face),
		format,
		getUp(face, up, right),
		right
	) :: { FaceUtil.Face }
end

function RegularNGon.vertices(face: RegularNGonFace): { Point.VertexPoint }
	return table.clone(face.Vertices)
end

function RegularNGon.edges(face: RegularNGonFace): { Line.StraightLine }
	local priorI = #face.Vertices
	local out = {}
	for i = 1, #face.Vertices do
		local priorVert = face.Vertices[priorI]
		local nextVert = face.Vertices[i]
		priorI = i
		table.insert(out, Line.Straight.new(priorVert, nextVert))
	end
	return out
end

function RegularNGon.hash(face: RegularNGonFace): string
	return `FRN{face.Id}`
end

return RegularNGon
