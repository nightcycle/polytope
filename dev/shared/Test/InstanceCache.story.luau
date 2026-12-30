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
	["what's handed out isn't handed out twice"] = function()
		local cache = Package.InstanceCache.Class.Part
		local a, b = cache:allocate(), cache:allocate()
		assert(a ~= b, `both got the same part`)
		cache:clear(true)
	end,

	["what's stored comes back once it's processed"] = function()
		local cache = Package.InstanceCache.Class.Part
		cache:clear(true)
		local part = cache:allocate()
		cache:store(part)
		Test.equal(cache:size(), 0)
		cache:process(CFrame.new(0, 1000, 0))
		Test.equal(cache:size(), 1)
		Test.equal(cache:allocate(), part)
		Test.equal(cache:size(), 0)
		cache:clear(true)
	end,

	["what's stored isn't borrowed anymore"] = function()
		local cache = Package.InstanceCache.Class.Part
		cache:clear(true)
		local part = cache:allocate()
		Test.equal(#cache:borrowed(), 1)
		cache:store(part)
		Test.equal(#cache:borrowed(), 0)
		cache:process(CFrame.identity)
		cache:allocate()
		Test.equal(#cache:borrowed(), 1)
		cache:clear(true)
	end,

	["what's removed is forgotten"] = function()
		local cache = Package.InstanceCache.Class.Part
		cache:clear(true)
		cache:remove(cache:allocate())
		Test.equal(#cache:borrowed(), 0)
	end,

	["clearing leaves what's borrowed alone unless it's told to"] = function()
		local cache = Package.InstanceCache.Class.WedgePart
		cache:clear(true)
		cache:allocate()
		Package.InstanceCache.clearAll(false)
		Test.equal(#cache:borrowed(), 1)
		Package.InstanceCache.clearAll(true)
		Test.equal(#cache:borrowed(), 0)
	end,

	["clearing covers what's stored but not processed yet"] = function()
		local cache = Package.InstanceCache.Class.Part
		cache:clear(true)
		cache:store(cache:allocate())
		cache:clear(false)
		cache:process(CFrame.identity)
		Test.equal(cache:size(), 0)
	end,
})
