--!strict
-- Services
-- Packages
-- Modules
local Point = require(script.Parent.Point)
local Util = require(script.Parent.Util)
-- Types
export type RectangleFace = {
	Type: "Rectangle",
	Id: number,
	Center: CFrame,
	Height: number,
	Width: number,
}
export type TriangleFace = {
	Type: "Triangle",
	Id: number,
	P1: Point.VertexPoint,
	P2: Point.VertexPoint,
	P3: Point.VertexPoint,
}
export type RegularNGonFace = {
	Type: "RegularNGon",
	Id: number,
	Center: CFrame,
	Diameter: number,
	SideCount: number,
	Triangles: { TriangleFace },
	Vertices: { Point.VertexPoint },
}
export type QuadFace = {
	Type: "Quad",
	Id: number,
	T1: TriangleFace,
	T2: TriangleFace,
	Flat: boolean,
}

export type Face = RectangleFace | TriangleFace | RegularNGonFace | QuadFace
-- a count is how many rows or columns come out of it. a grid keeps only the cells that fit, so where the face narrows
-- there are fewer
export type TileScale =
	{
		Type: "Count",
		Value: number,
	}
	| {
		Type: "Length",
		Value: number,
	}
export type TileFormat =
	{
		Type: "Rows",
		Width: TileScale,
		SnapTo: number?,
		Direction: Enum.FillDirection?,
	}
	| {
		Type: "Grid",
		Width: TileScale,
		Height: TileScale,
	}

export type ContainmentType = "Rectangle"

export type FillResult = {
	Parts: { BasePart },
	CFrames: { CFrame },
}

type Range = { Min: number, Max: number }
-- Constants
local CONSTANTS = require(script.Parent.CONSTANTS)
-- Variables
-- References
-- Private Functions
-- where an outline is crossed at x. nil where it's missed or only touched, + where it isn't convex + is crossed twice
local function getRange(outline: { Vector2 }, x: number): Range?
	local hits: { number } = {}
	local function addHit(y: number)
		for _, hit in hits do
			if math.abs(hit - y) < CONSTANTS.FUZZY_EQ.LENGTH then
				return
			end
		end
		table.insert(hits, y)
	end
	for i, b in outline do
		local a = outline[if i > 1 then i - 1 else #outline]
		if x < math.min(a.X, b.X) - CONSTANTS.FUZZY_EQ.LENGTH or x > math.max(a.X, b.X) + CONSTANTS.FUZZY_EQ.LENGTH then
			continue
		end
		if math.abs(b.X - a.X) < CONSTANTS.FUZZY_EQ.LENGTH then
			addHit(a.Y)
			addHit(b.Y)
		else
			addHit(a.Y + (b.Y - a.Y) * math.clamp((x - a.X) / (b.X - a.X), 0, 1))
		end
	end
	if #hits ~= 2 then
		return nil
	end
	return { Min = math.min(hits[1], hits[2]), Max = math.max(hits[1], hits[2]) }
end

-- the outline's range at each of the lines that cut its width in as many columns
local function getRanges(outline: { Vector2 }, width: number, count: number): { Range | false }
	local ranges: { Range | false } = {}
	for i = 0, count do
		ranges[i + 1] = getRange(outline, (i / count - 0.5) * width) or false
	end
	return ranges
end

-- what's inside along the whole of a column: a convex outline can't leave it between its two sides
local function getColumn(ranges: { Range | false }, index: number): Range?
	local left, right = ranges[index], ranges[index + 1]
	if not left or not right then
		return nil
	end
	local min, max = math.max(left.Min, right.Min), math.min(left.Max, right.Max)
	return if max - min >= CONSTANTS.FUZZY_EQ.LENGTH then { Min = min, Max = max } else nil
end

-- how many columns the width has to be cut in. a corner holds none, so a count can take a few more than it asks for
local function solveCount(outline: { Vector2 }, width: number, scale: TileScale): number
	if scale.Value <= 0 then
		return 0
	end
	if scale.Type == "Length" then
		return math.floor(width / scale.Value + CONSTANTS.FUZZY_EQ.EPSILON)
	end
	local wanted = math.floor(scale.Value)
	local best, bestFilled = 0, 0
	for count = wanted, wanted * 2 + 2 do
		local ranges = getRanges(outline, width, count)
		local filled = 0
		for i = 1, count do
			if getColumn(ranges, i) then
				filled += 1
			end
		end
		if filled > bestFilled and filled <= wanted then
			best, bestFilled = count, filled
		end
		if filled >= wanted then
			break
		end
	end
	return best
end

-- Class
local FaceUtil = {}

-- it looks along its normal, as every other face does
function FaceUtil.newRectangle(center: CFrame, height: number, width: number): RectangleFace
	local out: RectangleFace = {
		Type = "Rectangle" :: "Rectangle",
		Id = Util.hash3(
			Util.hashCFrame(center),
			math.round(width / CONSTANTS.FUZZY_EQ.LENGTH),
			math.round(height / CONSTANTS.FUZZY_EQ.LENGTH)
		),
		Center = center,
		Height = height,
		Width = width,
	}
	table.freeze(out)
	return out :: RectangleFace
end

function FaceUtil.rightFromNormal(normal: Vector3): Vector3
	local right = normal:Cross(Vector3.yAxis)
	-- straight up or down, where every direction is as good
	if right.Magnitude < CONSTANTS.FUZZY_EQ.EPSILON then
		right = normal:Cross(Vector3.zAxis)
	end
	return right.Unit
end

function FaceUtil.upFromNormal(normal: Vector3, right: Vector3?): Vector3
	return (right or FaceUtil.rightFromNormal(normal)):Cross(normal).Unit
end

-- a right angle between all three, in the order a cframe that looks along the normal has them. right wins if both are given
function FaceUtil.fixAdjNormals(normal: Vector3, up: Vector3?, right: Vector3?): (Vector3, Vector3)
	if up and not right then
		right = normal:Cross(up)
	end
	local fixedUp = FaceUtil.upFromNormal(normal, right)
	return fixedUp, normal:Cross(fixedUp).Unit
end

-- the smallest rectangle around the points that's turned like the origin: its center, width + height
function FaceUtil.getMaxRect(origin: CFrame, points: { Point.Point }): (CFrame, number, number)
	local min: Vector3, max: Vector3 = Vector3.one * math.huge, Vector3.one * -math.huge
	for _, point in points do
		local offset = origin:PointToObjectSpace(point.Position)
		min = min:Min(offset)
		max = max:Max(offset)
	end
	local size = max - min
	return origin * CFrame.new((min + max) / 2), size.X, size.Y
end

function FaceUtil.fit(
	points: { Point.Point },
	normal: Vector3,
	containmentType: ContainmentType,
	up: Vector3?,
	right: Vector3?
): RectangleFace
	if containmentType ~= "Rectangle" then
		error(`unsupported containment type: "{containmentType}"`)
	end
	local fixedUp = FaceUtil.fixAdjNormals(normal, up, right)
	local cf, width, height = FaceUtil.getMaxRect(CFrame.lookAlong(points[1].Position, normal, fixedUp), points)
	return FaceUtil.newRectangle(cf, height, width)
end

-- fills a flat, convex outline with rectangles, none of which sticks out. the points go around it in order
function FaceUtil.tile(
	points: { Point.Point },
	normal: Vector3,
	format: TileFormat,
	up: Vector3?,
	right: Vector3?
): { RectangleFace }
	up, right = FaceUtil.fixAdjNormals(normal, up, right)
	if format.Type == "Rows" and format.Direction == Enum.FillDirection.Horizontal then
		-- a row is a column of the same outline turned on its side
		up, right = right, nil
	end
	local bounds = FaceUtil.fit(points, normal, "Rectangle", up, right)
	local center, width, height = bounds.Center, bounds.Width, bounds.Height

	local outline: { Vector2 } = {}
	for i, point in points do
		local offset = center:PointToObjectSpace(point.Position)
		outline[i] = Vector2.new(offset.X, offset.Y)
	end

	local out: { RectangleFace } = {}
	local columnCount = solveCount(outline, width, format.Width)
	if columnCount <= 0 then
		return out
	end
	local columnWidth = width / columnCount
	local ranges = getRanges(outline, width, columnCount)

	if format.Type == "Rows" then
		local snapTo = format.SnapTo
		for i = 1, columnCount do
			local column = getColumn(ranges, i)
			if not column then
				continue
			end
			local min, max = column.Min, column.Max
			if snapTo then
				-- a multiple it only misses by the noise of floats still counts
				min = math.ceil(min / snapTo - CONSTANTS.FUZZY_EQ.EPSILON) * snapTo
				max = math.floor(max / snapTo + CONSTANTS.FUZZY_EQ.EPSILON) * snapTo
			end
			if max - min < CONSTANTS.FUZZY_EQ.LENGTH then
				continue
			end
			local offset = CFrame.new((i - 0.5) * columnWidth - width / 2, (min + max) / 2, 0)
			table.insert(out, FaceUtil.newRectangle(center * offset, max - min, columnWidth))
		end
	elseif format.Type == "Grid" then
		local side: { Vector2 } = {}
		for i, point in outline do
			side[i] = Vector2.new(point.Y, point.X)
		end
		local rowCount = solveCount(side, height, format.Height)
		local rowHeight = height / rowCount
		for i = 1, columnCount do
			local column = getColumn(ranges, i)
			if not column then
				continue
			end
			for j = 1, rowCount do
				local min = (j - 1) * rowHeight - height / 2
				if
					min < column.Min - CONSTANTS.FUZZY_EQ.LENGTH
					or min + rowHeight > column.Max + CONSTANTS.FUZZY_EQ.LENGTH
				then
					continue
				end
				local offset = CFrame.new((i - 0.5) * columnWidth - width / 2, min + rowHeight / 2, 0)
				table.insert(out, FaceUtil.newRectangle(center * offset, rowHeight, columnWidth))
			end
		end
	else
		error(`unsupported format: "{format.Type}"`)
	end
	return out
end

return FaceUtil
