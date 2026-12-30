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
-- Class
return Test.newStory({
	["ids of a far away lattice are all different"] = function()
		local seen: { [number]: Vector3 } = {}
		for x = 0, 9 do
			for y = 0, 9 do
				for z = 0, 9 do
					local position = Vector3.new(500, 700, 900) + Vector3.new(x, y, z) * 5
					local id = Package.Point.Basic.new(position).Id
					assert(not seen[id], `({position}) has the id of ({seen[id]})`)
					seen[id] = position
				end
			end
		end
	end,

	["ids of a lattice around the origin are all different"] = function()
		local seen: { [number]: Vector3 } = {}
		for x = -5, 5 do
			for y = -5, 5 do
				for z = -5, 5 do
					local position = Vector3.new(x, y, z) * 0.001
					local id = Package.Point.Basic.new(position).Id
					assert(not seen[id], `({position}) has the id of ({seen[id]})`)
					seen[id] = position
				end
			end
		end
	end,

	["an id is a whole number a double holds exactly"] = function()
		local id = Package.Point.Vertex.new(Vector3.new(-1234.5, 678.9, 4321), Vector3.xAxis).Id
		Test.equal(id, math.floor(id))
		assert(id >= 0 and id < 2 ^ 53, `{id} is out of range`)
	end,

	["an id survives float noise"] = function()
		local a = Package.Point.Basic.new(Vector3.new(0.3, 2.5, -7))
		local b = Package.Point.Basic.new(Vector3.new(0.1 + 0.2 - 1e-6, 2.5 - 1e-6, -7 - 1e-6))
		Test.equal(b.Id, a.Id)
	end,

	["a vertex's id depends on its normal"] = function()
		local a = Package.Point.Vertex.new(Vector3.one, Vector3.xAxis)
		local b = Package.Point.Vertex.new(Vector3.one, Vector3.zAxis)
		assert(a.Id ~= b.Id, `two normals share an id`)
	end,

	["a vertex can point straight up + down"] = function()
		local up = Package.Point.Vertex.new(Vector3.one, Vector3.yAxis)
		local down = Package.Point.Vertex.new(Vector3.one, -Vector3.yAxis)
		Test.equal(up.Id, up.Id)
		Test.equal(down.Id, down.Id)
		assert(up.Id ~= down.Id, `up + down share an id`)
	end,

	["one rotation has one id, however it was come by"] = function()
		local a = Package.Point.Rotated.new(CFrame.Angles(0, math.pi, 0))
		local b = Package.Point.Rotated.new(CFrame.Angles(0, -math.pi, 0))
		local c = Package.Point.Rotated.new(CFrame.Angles(math.pi, 0, math.pi))
		Test.equal(b.Id, a.Id)
		Test.equal(c.Id, a.Id)
	end,

	["a hash says what kind of point it is"] = function()
		local hashes = {
			Package.Point.Basic.new(Vector3.zero),
			Package.Point.Vertex.new(Vector3.zero, Vector3.xAxis),
			Package.Point.Rotated.new(CFrame.identity),
		} :: { any }
		local seen: { [string]: boolean } = {}
		for _, point in hashes do
			local prefix = string.match(Package.Point.Any.hash(point), "^%a+")
			assert(prefix and not seen[prefix], `"{prefix}" is used twice`)
			seen[prefix] = true
		end
	end,

	["points are frozen"] = function()
		assert(table.isfrozen(Package.Point.Basic.new(Vector3.zero)), `basic isn't`)
		assert(table.isfrozen(Package.Point.Vertex.new(Vector3.zero, Vector3.xAxis)), `vertex isn't`)
		assert(table.isfrozen(Package.Point.Rotated.new(CFrame.identity)), `rotated isn't`)
	end,

	["a rotated point looks along its normal"] = function()
		local cf = CFrame.lookAlong(Vector3.one, Vector3.new(1, 2, 3).Unit)
		local point = Package.Point.Rotated.new(cf)
		Test.nearV3(point.Normal, cf.LookVector)
		Test.nearV3(point.Up, cf.UpVector)
	end,

	["lerp goes halfway + keeps the kind"] = function()
		local a = Package.Point.Vertex.new(Vector3.zero, Vector3.xAxis)
		local b = Package.Point.Vertex.new(Vector3.one * 2, Vector3.zAxis)
		local middle = Package.Point.Any.lerp(a, b, 0.5)
		assert(middle.Type == "Vertex", `it's a {middle.Type}`)
		Test.nearV3(middle.Position, Vector3.one)
		Test.nearV3(middle.Normal, Vector3.new(1, 0, 1).Unit)
	end,

	["lerp between two kinds falls back to what both have"] = function()
		local basic = Package.Point.Basic.new(Vector3.zero)
		local vertex = Package.Point.Vertex.new(Vector3.one * 2, Vector3.xAxis)
		local rotated = Package.Point.Rotated.new(CFrame.new(4, 4, 4))
		Test.equal(Package.Point.Any.lerp(basic, vertex, 0.5).Type, "Basic")
		Test.equal(Package.Point.Any.lerp(rotated, basic, 0.5).Type, "Basic")
		Test.equal(Package.Point.Any.lerp(vertex, rotated, 0.5).Type, "Vertex")
		Test.nearV3(Package.Point.Any.lerp(vertex, rotated, 0.5).Position, Vector3.one * 3)
	end,

	["a mesh gets positions + normals in the space of its origin"] = function()
		local added: { [string]: Vector3 } = {}
		local mesh: any = {
			AddVertex = function(_, position: Vector3): number
				added.Vertex = position
				return 1
			end,
			AddNormal = function(_, normal: Vector3): number
				added.Normal = normal
				return 2
			end,
		}
		local origin = CFrame.new(10, 0, 0) * CFrame.Angles(0, math.pi / 2, 0)
		local cf = origin * CFrame.new(1, 2, 3)
		for _, point in
			{ Package.Point.Rotated.new(cf), Package.Point.Vertex.new(cf.Position, cf.LookVector) } :: { any }
		do
			Test.equal(Package.Point.Any.addMeshVertex(point, mesh, origin), 1)
			Test.nearV3(added.Vertex, Vector3.new(1, 2, 3))
			Test.equal((Package.Point.Any :: any).addMeshNormal(point, mesh, origin), 2)
			Test.nearV3(added.Normal, -Vector3.zAxis)
		end
		Test.equal((Package.Point.Any :: any).addMeshNormal(Package.Point.Basic.new(Vector3.zero), mesh, origin), nil)
	end,
})
