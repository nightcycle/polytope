--!strict
-- Services
-- Packages
-- Modules
-- Types
-- Constants
local CONSTANTS = require(script.Parent.CONSTANTS)
local TWO_32 = 2 ^ 32
-- how often the search for a distance along a curve is halved, which leaves less than a millionth of it
local OFFSET_ITERATIONS = 20
-- Variables
-- References
-- Private Functions
-- the last step of bob jenkins' lookup3. it can be undone, so nothing is lost until the result is cut down to an id. bit32
-- wraps whatever it's handed to 32 bits, negative numbers included
local function mix(a: number, b: number, c: number): (number, number, number)
	c = bit32.bxor(c, b) - bit32.lrotate(b, 14)
	a = bit32.bxor(a, c) - bit32.lrotate(c, 11)
	b = bit32.bxor(b, a) - bit32.lrotate(a, 25)
	c = bit32.bxor(c, b) - bit32.lrotate(b, 16)
	a = bit32.bxor(a, c) - bit32.lrotate(c, 4)
	b = bit32.bxor(b, a) - bit32.lrotate(a, 14)
	c = bit32.bxor(c, b) - bit32.lrotate(b, 24)
	return a, b, c
end
-- Class
local Util = {}

-- ids are 53 bits, the most a double holds exactly: two different things share one about as often as two random numbers
-- of that size do. takes whole numbers, other ids included
function Util.hash3(a: number, b: number, c: number): number
	local x, y, z = mix(a, b, c)
	-- an id is wider than the 32 bits that went in so far
	x, y, z = mix(x + a // TWO_32, y + b // TWO_32, z + c // TWO_32)
	return bit32.band(bit32.bxor(x, y), 0x1FFFFF) * TWO_32 + bit32.band(z, 0xFFFFFFFF)
end

function Util.hashPair(a: number, b: number): number
	return Util.hash3(a, b, 0)
end

function Util.hashPairUnordered(a: number, b: number): number
	return Util.hash3(math.min(a, b), math.max(a, b), 0)
end

function Util.hash3Unordered(a: number, b: number, c: number): number
	local min, max = math.min(a, b, c), math.max(a, b, c)
	local middle = if a ~= min and a ~= max then a elseif b ~= min and b ~= max then b else c
	-- with two alike the one in the middle is one of them
	if a == b or b == c then
		middle = b
	elseif a == c then
		middle = a
	end
	return Util.hash3(min, middle, max)
end

-- rounded to the closest step, so what's equal but for the noise of floats gets the same id nearly always. only what sits
-- halfway between two steps can still fall to either side
function Util.hashV3(v: Vector3, step: number): number
	return Util.hash3(math.round(v.X / step), math.round(v.Y / step), math.round(v.Z / step))
end

-- by its axes, there's more than one way to put the same rotation in angles
function Util.hashCFrame(cf: CFrame): number
	return Util.hash3(
		Util.hashV3(cf.Position, CONSTANTS.FUZZY_EQ.LENGTH),
		Util.hashV3(cf.RightVector, CONSTANTS.FUZZY_EQ.EPSILON),
		Util.hashV3(cf.UpVector, CONSTANTS.FUZZY_EQ.EPSILON)
	)
end

function Util.getTriangleArea(a: Vector3, b: Vector3, c: Vector3): number
	return (b - a):Cross(c - a).Magnitude / 2
end

function Util.setTriangle(
	a: Vector3,
	b: Vector3,
	c: Vector3,
	normal: Vector3,
	thickness: number,
	w1: WedgePart,
	w2: WedgePart
): (CFrame, CFrame)
	-- Render the 3D triangle
	local ab, ac, bc = b - a, c - a, c - b
	local abd, acd, bcd = ab:Dot(ab), ac:Dot(ac), bc:Dot(bc)

	if abd > acd and abd > bcd then
		c, a = a, c
	elseif acd > bcd and acd > abd then
		a, b = b, a
	end

	ab, ac, bc = b - a, c - a, c - b

	local right = ac:Cross(ab).Unit
	local up = bc:Cross(right).Unit
	local back = bc.Unit

	local height = math.abs(ab:Dot(up))

	w1.Size = Vector3.new(thickness, height, math.abs(ab:Dot(back)))
	w2.Size = Vector3.new(thickness, height, math.abs(ac:Dot(back)))

	return CFrame.fromMatrix((a + b) / 2, right, up, back) + normal * (-thickness / 2),
		CFrame.fromMatrix((a + c) / 2, -right, up, -back) + normal * (-thickness / 2)
end

function Util.join<V>(bin: { V }, newItems: { V })
	table.move(newItems, 1, #newItems, #bin + 1, bin)
end

function Util.parent(inst: Instance, children: { Instance })
	for _, child in children do
		child.Parent = inst
	end
end

function Util.positionEq(a: Vector3, b: Vector3): boolean
	return math.abs(a.X - b.X) <= CONSTANTS.FUZZY_EQ.LENGTH
		and math.abs(a.Y - b.Y) <= CONSTANTS.FUZZY_EQ.LENGTH
		and math.abs(a.Z - b.Z) <= CONSTANTS.FUZZY_EQ.LENGTH
end

-- inspired from https://stackoverflow.com/questions/11854907/calculate-the-length-of-a-segment-of-a-quadratic-bezier
function Util.getBezierLength(p0: Vector3, p1: Vector3, p2: Vector3, t: number): number
	local a = p0 - p1 - p1 + p2
	local b = p1 + p1 - p0 - p0

	local A = 4.0 * a:Dot(a)
	local B = 4.0 * a:Dot(b)
	local C = b:Dot(b)

	-- with p1 right between the others it's a line that's walked at an even speed
	if A < CONSTANTS.FUZZY_EQ.LENGTH ^ 2 then
		return math.sqrt(C) * t
	end

	local bb = B / (2.0 * A)
	local c = C / A
	local u = t + bb
	-- never below 0 but for the noise of floats
	local k = math.max(0, c - (bb * bb))

	local uRoot = math.sqrt(u * u + k)
	local bbRoot = math.sqrt(bb * bb + k)
	local L = u * uRoot - bb * bbRoot
	-- all three on one line leave nothing to bend, the logarithm would be one of 0
	if k > CONSTANTS.FUZZY_EQ.EPSILON ^ 2 then
		L += k * math.log(math.abs((u + uRoot) / (bb + bbRoot)))
	end
	return 0.5 * math.sqrt(A) * L
end

-- how far into the curve it has gone on for that long
function Util.getBezierAlpha(p0: Vector3, p1: Vector3, p2: Vector3, offset: number): number
	local min, max = 0, 1
	for _ = 1, OFFSET_ITERATIONS do
		local middle = (min + max) / 2
		if Util.getBezierLength(p0, p1, p2, middle) < offset then
			min = middle
		else
			max = middle
		end
	end
	return (min + max) / 2
end

return Util
