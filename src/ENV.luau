--!strict
-- Services
-- Packages
-- Modules
-- Types
type Env = {
	IS_VERBOSE: boolean,
	DEBUG_SHOW_POINTS: boolean,
	DEBUG_SHOW_LINES: boolean,
	DEBUG_SHOW_NORMALS: boolean,
	DEBUG_SHOW_FACES: boolean,
	[any]: never,
}
-- Constants
local PREFIX = "__POLYTOPE__"
-- Variables
-- References
-- Private Functions
-- Class
local DEFAULT_ENV: Env = {
	IS_VERBOSE = false,
	DEBUG_SHOW_POINTS = true,
	DEBUG_SHOW_LINES = true,
	DEBUG_SHOW_NORMALS = true,
	DEBUG_SHOW_FACES = true,
}
local out: Env = setmetatable({}, {
	__index = function(_, readableKey: string): any?
		local k = PREFIX .. readableKey
		-- _G is how whoever uses the package reaches these from outside of it
		-- selene: allow(global_usage)
		local v = _G[k]
		local dV = rawget(DEFAULT_ENV :: any, readableKey)
		if dV == nil then
			error(`Attempt to access undefined key "{readableKey}" in ENV`)
		end
		if typeof(v) == "string" then
			if typeof(dV) == "boolean" then
				if v == "true" then
					return true
				elseif v == "false" then
					return false
				else
					return dV
				end
			elseif typeof(dV) == "number" then
				local n = tonumber(v)
				if n ~= nil then
					return n
				else
					return dV
				end
			end
		end
		if v == nil then
			return dV
		else
			return v
		end
	end,
	__newindex = function(_, readableKey: string, v)
		local k = PREFIX .. readableKey
		assert(rawget(DEFAULT_ENV :: any, readableKey) ~= nil, `Attempt to set undefined key "{readableKey}" in ENV`)
		-- selene: allow(global_usage)
		_G[k] = v
	end,
}) :: any

return out :: Env
