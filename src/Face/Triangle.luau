--!strict
-- Services
-- Packages
-- Modules
local FaceUtil = require(script.Parent.Parent.FaceUtil)
local InstanceCache = require(script.Parent.Parent.InstanceCache)
local Line = require(script.Parent.Parent.Line)
local Point = require(script.Parent.Parent.Point)
local Util = require(script.Parent.Parent.Util)
-- Types
export type TriangleFace = FaceUtil.TriangleFace
-- Constants
local CONSTANTS = require(script.Parent.Parent.CONSTANTS)
-- Variables
-- References
-- Private Functions
-- which side the order of its vertices has in front
local function getWoundNormal(face: TriangleFace): Vector3
	return (face.P2.Position - face.P1.Position):Cross(face.P3.Position - face.P1.Position).Unit
end

-- whether that's the side the normals of its vertices are on
local function isWoundToNormal(face: TriangleFace, woundNormal: Vector3): boolean
	return woundNormal:Dot(face.P1.Normal + face.P2.Normal + face.P3.Normal) > 0
end
-- Class
local Triangle = {}

function Triangle.new(p1: Point.VertexPoint, p2: Point.VertexPoint, p3: Point.VertexPoint): TriangleFace
	local face = {
		Type = "Triangle" :: "Triangle",
		Id = Util.hash3Unordered(p1.Id, p2.Id, p3.Id),
		P1 = p1,
		P2 = p2,
		P3 = p3,
	}
	table.freeze(face)
	return face :: TriangleFace
end

function Triangle.fill(face: TriangleFace, thickness: number?): FaceUtil.FillResult
	local a = InstanceCache.Class.WedgePart:allocate()
	local b = InstanceCache.Class.WedgePart:allocate()
	local aCF, bCF = Util.setTriangle(
		face.P1.Position,
		face.P2.Position,
		face.P3.Position,
		Triangle.normal(face),
		thickness or CONSTANTS.MIN_THICKNESS,
		a,
		b
	)
	return {
		CFrames = { aCF, bCF },
		Parts = {
			a,
			b,
		},
	}
end

function Triangle.normal(face: TriangleFace): Vector3
	local normal = getWoundNormal(face)
	return if isWoundToNormal(face, normal) then normal else -normal
end

function Triangle.up(face: TriangleFace): Vector3
	return FaceUtil.upFromNormal(Triangle.normal(face))
end

function Triangle.right(face: TriangleFace): Vector3
	return FaceUtil.rightFromNormal(Triangle.normal(face))
end

function Triangle.center(face: TriangleFace): Vector3
	return (face.P1.Position + face.P2.Position + face.P3.Position) / 3
end

function Triangle.magnitude(face: TriangleFace): number
	return Util.getTriangleArea(face.P1.Position, face.P2.Position, face.P3.Position)
end

function Triangle.isWithin(face: TriangleFace, point: Vector3): boolean
	local normal = getWoundNormal(face)
	if not (math.abs((point - face.P1.Position):Dot(normal)) <= CONSTANTS.FUZZY_EQ.LENGTH) then
		return false
	end
	local vertices = Triangle.vertices(face)
	for i, vertex in vertices do
		local edge = vertices[i % 3 + 1].Position - vertex.Position
		-- how far it's on the inner side of the edge
		if edge.Unit:Cross(point - vertex.Position):Dot(normal) < -CONSTANTS.FUZZY_EQ.LENGTH then
			return false
		end
	end
	return true
end

function Triangle.fit(
	face: TriangleFace,
	containmentType: FaceUtil.ContainmentType,
	up: Vector3?,
	right: Vector3?
): FaceUtil.Face
	return FaceUtil.fit(Triangle.vertices(face) :: { Point.Point }, Triangle.normal(face), containmentType, up, right)
end

function Triangle.tile(
	face: TriangleFace,
	format: FaceUtil.TileFormat,
	up: Vector3?,
	right: Vector3?
): { FaceUtil.Face }
	return FaceUtil.tile(
			Triangle.vertices(face) :: { Point.Point },
			Triangle.normal(face),
			format,
			up,
			right
		) :: { FaceUtil.Face }
end

function Triangle.edges(face: TriangleFace): { Line.StraightLine }
	return {
		Line.Straight.new(face.P1, face.P2),
		Line.Straight.new(face.P2, face.P3),
		Line.Straight.new(face.P3, face.P1),
	}
end

function Triangle.hash(face: TriangleFace): string
	return `FT{face.Id}`
end

function Triangle.vertices(face: TriangleFace): { Point.VertexPoint }
	return {
		face.P1,
		face.P2,
		face.P3,
	}
end

function Triangle.setMeshFace(
	face: TriangleFace,
	mesh: EditableMesh,
	_origin: CFrame,
	flatShade: boolean,
	fId: number,
	vId1: number,
	vId2: number,
	vId3: number,
	nId1: number,
	nId2: number,
	nId3: number
): number
	if flatShade then
		nId2, nId3 = nId1, nId1
	end
	if isWoundToNormal(face, getWoundNormal(face)) then
		mesh:SetFaceVertices(fId, { vId1, vId2, vId3 })
		mesh:SetFaceNormals(fId, { nId1, nId2, nId3 })
	else
		mesh:SetFaceVertices(fId, { vId1, vId3, vId2 })
		mesh:SetFaceNormals(fId, { nId1, nId3, nId2 })
	end
	return fId
end

function Triangle.addMeshFace(
	face: TriangleFace,
	mesh: EditableMesh,
	origin: CFrame,
	flatShade: boolean
): (number, number, number, number, number, number, number)
	local vId1 = Point.Vertex.addMeshVertex(face.P1, mesh, origin)
	local vId2 = Point.Vertex.addMeshVertex(face.P2, mesh, origin)
	local vId3 = Point.Vertex.addMeshVertex(face.P3, mesh, origin)

	local nId1 = Point.Vertex.addMeshNormal(face.P1, mesh, origin)
	local nId2 = Point.Vertex.addMeshNormal(face.P2, mesh, origin)
	local nId3 = Point.Vertex.addMeshNormal(face.P3, mesh, origin)

	local fId = mesh:AddTriangle(vId1, vId2, vId3)

	Triangle.setMeshFace(face, mesh, origin, flatShade, fId, vId1, vId2, vId3, nId1, nId2, nId3)

	return fId, vId1, vId2, vId3, nId1, nId2, nId3
end

return Triangle
