--!strict
-- Services
-- Packages
-- Modules
local FaceUtil = require(script.Parent.Parent.FaceUtil)
local InstanceCache = require(script.Parent.Parent.InstanceCache)
local Line = require(script.Parent.Parent.Line)
local Point = require(script.Parent.Parent.Point)
-- Types
export type RectangleFace = FaceUtil.RectangleFace
-- Constants
local CONSTANTS = require(script.Parent.Parent.CONSTANTS)
-- Variables
-- References
-- Private Functions
-- it's turned some way already, which holds unless it's told otherwise
local function getUp(face: RectangleFace, up: Vector3?, right: Vector3?): Vector3?
	return up or (if right then nil else face.Center.UpVector)
end
-- Class
local Rectangle = {}

-- it looks along its normal
function Rectangle.new(center: CFrame, height: number, width: number): RectangleFace
	return FaceUtil.newRectangle(center, height, width)
end

function Rectangle.normal(face: RectangleFace): Vector3
	return face.Center.LookVector
end

function Rectangle.up(face: RectangleFace): Vector3
	return face.Center.UpVector
end

function Rectangle.right(face: RectangleFace): Vector3
	return face.Center.RightVector
end

function Rectangle.center(face: RectangleFace): Vector3
	return face.Center.Position
end

function Rectangle.fit(
	face: RectangleFace,
	containmentType: FaceUtil.ContainmentType,
	up: Vector3?,
	right: Vector3?
): FaceUtil.Face
	return FaceUtil.fit(
		Rectangle.vertices(face) :: { Point.Point },
		Rectangle.normal(face),
		containmentType,
		getUp(face, up, right),
		right
	)
end

function Rectangle.tile(
	face: RectangleFace,
	format: FaceUtil.TileFormat,
	up: Vector3?,
	right: Vector3?
): { FaceUtil.Face }
	return FaceUtil.tile(
		Rectangle.vertices(face) :: { Point.Point },
		Rectangle.normal(face),
		format,
		getUp(face, up, right),
		right
	) :: { FaceUtil.Face }
end

function Rectangle.fill(face: RectangleFace, thickness: number?): FaceUtil.FillResult
	local part = InstanceCache.Class.Part:allocate()
	local depth = thickness or CONSTANTS.MIN_THICKNESS
	part.Size = Vector3.new(face.Width, face.Height, depth)
	return {
		Parts = { part },
		-- behind the face, as those of a triangle are
		CFrames = { face.Center * CFrame.new(0, 0, depth / 2) },
	}
end

function Rectangle.magnitude(face: RectangleFace): number
	return face.Width * face.Height
end

function Rectangle.isWithin(face: RectangleFace, point: Vector3): boolean
	local offset = face.Center:PointToObjectSpace(point):Abs()
	return offset.X <= face.Width / 2 + CONSTANTS.FUZZY_EQ.LENGTH
		and offset.Y <= face.Height / 2 + CONSTANTS.FUZZY_EQ.LENGTH
		and offset.Z <= CONSTANTS.FUZZY_EQ.LENGTH
end

function Rectangle.vertices(face: RectangleFace): { Point.RotatedPoint }
	local x, y = face.Width / 2, face.Height / 2
	return {
		Point.Rotated.new(face.Center * CFrame.new(-x, -y, 0)),
		Point.Rotated.new(face.Center * CFrame.new(x, -y, 0)),
		Point.Rotated.new(face.Center * CFrame.new(x, y, 0)),
		Point.Rotated.new(face.Center * CFrame.new(-x, y, 0)),
	}
end

function Rectangle.edges(face: RectangleFace): { Line.StraightLine }
	local vertices: { Point.VertexPoint } = {}
	for i, point in Rectangle.vertices(face) do
		vertices[i] = Point.Vertex.new(point.Position, point.Normal)
	end
	return {
		Line.Straight.new(vertices[1], vertices[2]),
		Line.Straight.new(vertices[2], vertices[3]),
		Line.Straight.new(vertices[3], vertices[4]),
		Line.Straight.new(vertices[4], vertices[1]),
	}
end

function Rectangle.hash(face: RectangleFace): string
	return `FR{face.Id}`
end

return Rectangle
