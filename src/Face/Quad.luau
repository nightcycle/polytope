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
export type QuadFace = FaceUtil.QuadFace
-- Constants
local CONSTANTS = require(script.Parent.Parent.CONSTANTS)
-- Variables
-- References
-- Private Functions
-- a count is split by how large each half is, a length is the same on both
local function splitScale(scale: FaceUtil.TileScale, share: number): (FaceUtil.TileScale, FaceUtil.TileScale)
	if scale.Type ~= "Count" then
		return scale, scale
	end
	local count = math.round(scale.Value * share)
	return { Type = "Count", Value = count }, { Type = "Count", Value = scale.Value - count }
end
-- Class
local Quad = {}

function Quad.new(q1: Point.VertexPoint, q2: Point.BasicPoint, q3: Point.VertexPoint, q4: Point.BasicPoint): QuadFace
	local face = {
		Type = "Quad" :: "Quad",
		Id = Util.hashPairUnordered(Util.hashPair(q1.Id, q2.Id), Util.hashPair(q3.Id, q4.Id)),
		T1 = Triangle.new(q1, Point.Vertex.new(q2.Position, q1.Normal), Point.Vertex.new(q4.Position, q1.Normal)),
		T2 = Triangle.new(q3, Point.Vertex.new(q4.Position, q3.Normal), Point.Vertex.new(q2.Position, q3.Normal)),
		Flat = false,
	}
	face.Flat = Triangle.normal(face.T1):FuzzyEq(Triangle.normal(face.T2), CONSTANTS.FUZZY_EQ.EPSILON)
	table.freeze(face)
	return face :: QuadFace
end

function Quad.normal(face: QuadFace): Vector3
	return (Triangle.normal(face.T1) + Triangle.normal(face.T2)).Unit
end

function Quad.up(face: QuadFace): Vector3
	return FaceUtil.upFromNormal(Quad.normal(face))
end

function Quad.right(face: QuadFace): Vector3
	return FaceUtil.rightFromNormal(Quad.normal(face))
end

function Quad.center(face: QuadFace): Vector3
	return face.T1.P2.Position:Lerp(face.T2.P2.Position, 0.5)
end

function Quad.fill(face: QuadFace, thickness: number?): FaceUtil.FillResult
	local t1Result = Triangle.fill(face.T1, thickness)
	local t2Result = Triangle.fill(face.T2, thickness)
	local cfs = table.create(#t1Result.Parts * 2) :: { CFrame }
	Util.join(cfs, t1Result.CFrames)
	Util.join(cfs, t2Result.CFrames)

	local parts = table.create(#t1Result.Parts * 2) :: { BasePart }
	Util.join(parts, t1Result.Parts)
	Util.join(parts, t2Result.Parts)
	return {
		CFrames = cfs,
		Parts = parts,
	}
end

function Quad.magnitude(face: QuadFace): number
	return Triangle.magnitude(face.T1) + Triangle.magnitude(face.T2)
end

function Quad.isWithin(face: QuadFace, point: Vector3): boolean
	return Triangle.isWithin(face.T1, point) or Triangle.isWithin(face.T2, point)
end

function Quad.fit(
	face: QuadFace,
	containmentType: FaceUtil.ContainmentType,
	up: Vector3?,
	right: Vector3?
): FaceUtil.Face
	return FaceUtil.fit(Quad.vertices(face) :: { Point.Point }, Quad.normal(face), containmentType, up, right)
end

function Quad.tile(face: QuadFace, format: FaceUtil.TileFormat, up: Vector3?, right: Vector3?): { FaceUtil.Face }
	local normal = Quad.normal(face)
	if face.Flat then
		return FaceUtil.tile(Quad.vertices(face) :: { Point.Point }, normal, format, up, right) :: { FaceUtil.Face }
	end
	-- a folded one is tiled a half at a time, both turned the same way
	up, right = FaceUtil.fixAdjNormals(normal, up, right)
	local share = Triangle.magnitude(face.T1) / Quad.magnitude(face)
	local format1, format2 = table.clone(format), table.clone(format)
	format1.Width, format2.Width = splitScale(format.Width, share)
	if format.Type == "Grid" and format1.Type == "Grid" and format2.Type == "Grid" then
		format1.Height, format2.Height = splitScale(format.Height, share)
	end
	local out = Triangle.tile(face.T1, format1, up, right)
	Util.join(out, Triangle.tile(face.T2, format2, up, right))
	return out
end

function Quad.vertices(face: QuadFace): { Point.VertexPoint }
	return {
		face.T1.P1,
		face.T1.P2,
		face.T2.P1,
		face.T2.P2,
	}
end

function Quad.hash(face: QuadFace): string
	return `FQ{face.Id}`
end

function Quad.edges(face: QuadFace): { Line.StraightLine }
	local points = Quad.vertices(face)
	return {
		Line.Straight.new(points[1], points[2]),
		Line.Straight.new(points[2], points[3]),
		Line.Straight.new(points[3], points[4]),
		Line.Straight.new(points[4], points[1]),
	}
end

return Quad
