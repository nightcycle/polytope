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
	["an unset key is its default"] = function()
		Test.equal(Package.ENV.IS_VERBOSE, false)
		Test.equal(Package.ENV.DEBUG_SHOW_FACES, true)
	end,

	["a key that's set stays set"] = function()
		Package.ENV.DEBUG_SHOW_FACES = false
		local value = Package.ENV.DEBUG_SHOW_FACES
		Package.ENV.DEBUG_SHOW_FACES = true
		Test.equal(value, false)
	end,

	["text from outside is read as what the default is"] = function()
		_G["__POLYTOPE__IS_VERBOSE"] = "true"
		local isOn = Package.ENV.IS_VERBOSE
		_G["__POLYTOPE__IS_VERBOSE"] = "nonsense"
		local isNonsense = Package.ENV.IS_VERBOSE
		_G["__POLYTOPE__IS_VERBOSE"] = nil
		Test.equal(isOn, true)
		Test.equal(isNonsense, false)
	end,

	["a key nobody declared throws"] = function()
		local env = Package.ENV :: any
		assert(not pcall(function()
			return env.NOPE
		end), `it could be read`)
		assert(not pcall(function()
			env.NOPE = true
		end), `it could be set`)
	end,

	["what debug draws can be turned off"] = function()
		local face = Package.Face.Rectangle.new(CFrame.identity, 2, 3)
		local function count(): number
			local instances = Package.Face.Any.debug(face)
			for _, instance in instances do
				instance:Destroy()
			end
			return #instances
		end
		assert(count() > 0, `nothing was drawn`)
		local env = Package.ENV
		env.DEBUG_SHOW_POINTS, env.DEBUG_SHOW_LINES, env.DEBUG_SHOW_NORMALS, env.DEBUG_SHOW_FACES =
			false, false, false, false
		local drawn = count()
		env.DEBUG_SHOW_POINTS, env.DEBUG_SHOW_LINES, env.DEBUG_SHOW_NORMALS, env.DEBUG_SHOW_FACES =
			true, true, true, true
		Package.InstanceCache.clearAll(true)
		Test.equal(drawn, 0)
	end,
})
