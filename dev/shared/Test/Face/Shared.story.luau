--!strict
-- Services
-- Packages
local Package = require("@game/ReplicatedStorage/Packages/Polytope")
-- Modules
local Test = require("@game/ReplicatedStorage/Shared/Story/Test")
-- Types
-- Constants
-- Variables
-- References
-- Private Functions
local function newTriangle(a: Vector3, b: Vector3, c: Vector3, normal: Vector3): Package.TriangleFace
	return Package.Face.Triangle.new(
		Package.Point.Vertex.new(a, normal),
		Package.Point.Vertex.new(b, normal),
		Package.Point.Vertex.new(c, normal)
	)
end

local function count(items: { [any]: any }): number
	local total = 0
	for _ in items do
		total += 1
	end
	return total
end

local A, B, C, D = Vector3.zero, Vector3.new(4, 0, 0), Vector3.new(0, 0, 4), Vector3.new(4, 0, 4)
-- Class
return Test.newStory({
	["neighbours share an edge + both of its ends"] = function()
		local left, right = newTriangle(A, B, C, Vector3.yAxis), newTriangle(D, C, B, Vector3.yAxis)
		Test.equal(#Package.Face.Any.sharedEdges(left, right), 1)
		Test.equal(count(Package.Face.Any.sharedVertices(left, right)), 2)
		Test.equal(count(Package.Face.Any.sharedVertices(left, right, true)), 2)
	end,

	["with normals only what faces the same way is shared"] = function()
		local left, right = newTriangle(A, B, C, Vector3.yAxis), newTriangle(D, C, B, -Vector3.yAxis)
		Test.equal(count(Package.Face.Any.sharedVertices(left, right)), 2)
		Test.equal(count(Package.Face.Any.sharedVertices(left, right, true)), 0)
	end,

	["strangers share nothing"] = function()
		local far = Vector3.new(100, 0, 0)
		local left, right = newTriangle(A, B, C, Vector3.yAxis), newTriangle(A + far, B + far, C + far, Vector3.yAxis)
		Test.equal(#Package.Face.Any.sharedEdges(left, right), 0)
		Test.equal(count(Package.Face.Any.sharedVertices(left, right)), 0)
	end,
})
