--!strict
-- Services
-- Packages
-- Modules
-- Types
export type CacheHandler<V> = {
	create: (self: CacheHandler<V>) -> V,
	allocate: (self: CacheHandler<V>) -> V,
	store: (self: CacheHandler<V>, v: V) -> (),
	remove: (self: CacheHandler<V>, v: V) -> (),
	clear: (self: CacheHandler<V>, includeBorrowed: boolean) -> (),
	process: (self: CacheHandler<V>, hideLocation: CFrame) -> (),
	borrowed: (self: CacheHandler<V>) -> { V },
	cached: (self: CacheHandler<V>) -> { V },
	size: (self: CacheHandler<V>) -> number,
	[any]: never,
}
-- Constants
-- Variables
-- References
-- Private Functions
local function destroyAll(instances: { Instance })
	for _, instance in instances do
		instance:Destroy()
	end
end

local function newCache<V>(constructor: () -> V & Instance): CacheHandler<V>
	-- ready to be handed out
	local cache: { V } = {}
	-- handed back, but still where it was last used until process() moves it out of sight
	local stored: { V } = {}
	-- by itself, so giving one back doesn't search through all of them
	local borrowed: { [V]: true } = {}

	local function listBorrowed(): { V }
		local out: { V } = {}
		for v in borrowed do
			table.insert(out, v)
		end
		return out
	end

	local out = {
		create = function(_self: CacheHandler<V>): V
			return constructor()
		end,
		allocate = function(_self: CacheHandler<V>): V
			local v: V = table.remove(cache) or constructor()
			borrowed[v] = true
			return v
		end,
		store = function(_self: CacheHandler<V>, v: V)
			borrowed[v] = nil
			table.insert(stored, v)
		end,
		remove = function(_self: CacheHandler<V>, v: V)
			borrowed[v] = nil
			destroyAll({ v } :: { any })
		end,
		borrowed = function(_self: CacheHandler<V>): { V }
			return listBorrowed()
		end,
		cached = function(_self: CacheHandler<V>): { V }
			return table.clone(cache)
		end,
		process = function(_self: CacheHandler<V>, hideLocation: CFrame)
			local parts = stored
			stored = {}
			workspace:BulkMoveTo(
				parts :: { any },
				table.create(#parts, hideLocation),
				Enum.BulkMoveMode.FireCFrameChanged
			)
			table.move(parts, 1, #parts, #cache + 1, cache)
		end,
		clear = function(_self: CacheHandler<V>, includeBorrowed: boolean)
			destroyAll(cache :: { any })
			destroyAll(stored :: { any })
			cache, stored = {}, {}
			if includeBorrowed then
				destroyAll(listBorrowed() :: { any })
				borrowed = {}
			end
		end,
		size = function(_self: CacheHandler<V>): number
			return #cache
		end,
	}
	return out :: any
end
-- Class
local Module = {}

Module.Class = {}
Module.Class.WedgePart = newCache(function(): WedgePart
	return Instance.new("WedgePart")
end)
Module.Class.Part = newCache(function(): Part
	return Instance.new("Part")
end)

function Module.clearAll(includeBorrowed: boolean)
	for _, handler: CacheHandler<any> in Module.Class :: any do
		handler:clear(includeBorrowed)
	end
end

function Module.processAll(hideLocation: CFrame)
	for _, handler: CacheHandler<any> in Module.Class :: any do
		handler:process(hideLocation)
	end
end

return Module
