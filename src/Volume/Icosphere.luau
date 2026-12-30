--!strict
-- Services
-- Packages
-- Modules
local Face = require(script.Parent.Parent.Face)
local Line = require(script.Parent.Parent.Line)
local Point = require(script.Parent.Parent.Point)
local RegularIcosahedron = require(script.Parent.RegularIcosahedron)
local Util = require(script.Parent.Parent.Util)
local VolumeUtil = require(script.Parent.Parent.VolumeUtil)
-- Types
export type IcosphereVolume = VolumeUtil.IcosphereVolume
export type TriangleFace = Face.TriangleFace
-- Constants
local CONSTANTS = require(script.Parent.Parent.CONSTANTS)
-- Variables
-- References
-- Private Functions
local function getMidpoint(
	a: Point.VertexPoint,
	b: Point.VertexPoint,
	center: Vector3,
	radius: number,
	cache: { [number]: Point.VertexPoint }
): Point.VertexPoint
	local key = Util.hashPairUnordered(a.Id, b.Id)
	local cached = cache[key]
	if cached then
		return cached
	end

	-- Lerp to midpoint then project onto sphere
	local midPos = a.Position:Lerp(b.Position, 0.5)
	local direction = (midPos - center).Unit
	local projectedPos = center + direction * radius
	local normal = direction

	local vertex = Point.Vertex.new(projectedPos, normal)
	cache[key] = vertex
	return vertex
end

local function subdivide(faces: { TriangleFace }, center: Vector3, radius: number): { TriangleFace }
	local midpointCache: { [number]: Point.VertexPoint } = {}
	local newFaces: { TriangleFace } = table.create(#faces * 4) :: { TriangleFace }

	for _, face in faces do
		local p1 = face.P1
		local p2 = face.P2
		local p3 = face.P3

		local m12 = getMidpoint(p1, p2, center, radius, midpointCache)
		local m23 = getMidpoint(p2, p3, center, radius, midpointCache)
		local m31 = getMidpoint(p3, p1, center, radius, midpointCache)

		table.insert(newFaces, Face.Triangle.new(p1, m12, m31))
		table.insert(newFaces, Face.Triangle.new(p2, m23, m12))
		table.insert(newFaces, Face.Triangle.new(p3, m31, m23))
		table.insert(newFaces, Face.Triangle.new(m12, m23, m31))
	end

	return newFaces
end

-- Class
local Icosphere = {}

function Icosphere.new(center: CFrame, diameter: number, subdivisions: number): IcosphereVolume
	local radius = diameter / 2

	-- Start with the 20 icosahedron faces, then subdivide to form an icosphere
	local faces: { TriangleFace } = RegularIcosahedron.faces(RegularIcosahedron.new(center, diameter))
	for _ = 1, subdivisions do
		faces = subdivide(faces, center.Position, radius)
	end

	local out: IcosphereVolume = {
		Type = "Icosphere" :: "Icosphere",
		Id = Util.hash3(Util.hashCFrame(center), math.round(diameter / CONSTANTS.FUZZY_EQ.LENGTH), subdivisions),
		Center = center,
		Diameter = diameter,
		Subdivisions = subdivisions,
		Faces = faces,
	}
	table.freeze(out)
	table.freeze(out.Faces)
	return out :: IcosphereVolume
end

function Icosphere.fill(volume: IcosphereVolume, thickness: number?): VolumeUtil.FillResult
	local faces = volume.Faces
	local parts: { BasePart } = table.create(#faces * 2) :: { BasePart }
	local cframes: { CFrame } = table.create(#faces * 2) :: { CFrame }

	for _, face in faces do
		local res = Face.Triangle.fill(face, thickness)
		Util.join(parts, res.Parts)
		Util.join(cframes, res.CFrames)
	end

	return {
		Parts = parts,
		CFrames = cframes,
	}
end

function Icosphere.edges(volume: IcosphereVolume): { Line.StraightLine }
	local edges: { Line.StraightLine } = {}
	local map: { [number]: true? } = {}
	for _, face in volume.Faces do
		for _, edge in Face.Triangle.edges(face) do
			local id = edge.Id
			if map[id] then
				continue
			end
			map[id] = true
			table.insert(edges, edge)
		end
	end
	return edges
end

function Icosphere.vertices(volume: IcosphereVolume): { Point.VertexPoint }
	local vertices: { Point.VertexPoint } = {}
	local map: { [number]: true? } = {}
	for _, face in volume.Faces do
		for _, vertex in Face.Triangle.vertices(face) do
			local id = vertex.Id
			if map[id] then
				continue
			end
			map[id] = true
			table.insert(vertices, vertex)
		end
	end
	return vertices
end

function Icosphere.magnitude(volume: IcosphereVolume): number
	-- the faces aren't all as large, so each has its own pyramid down to the center
	local center = volume.Center.Position
	local total = 0
	for _, face in volume.Faces do
		local a, b, c = face.P1.Position - center, face.P2.Position - center, face.P3.Position - center
		total += math.abs(a:Dot(b:Cross(c))) / 6
	end
	return total
end

function Icosphere.faces(volume: IcosphereVolume): { Face.TriangleFace }
	return table.clone(volume.Faces)
end

function Icosphere.cframe(volume: IcosphereVolume): CFrame
	return volume.Center
end

function Icosphere.hash(volume: IcosphereVolume): string
	return `VI{volume.Id}`
end

return Icosphere
