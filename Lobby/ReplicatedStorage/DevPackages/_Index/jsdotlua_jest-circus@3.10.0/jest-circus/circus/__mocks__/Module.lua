local v = {}
local v2 = {}
local v3 = {}

if _G.__NO_LOADMODULE__ then
	warn("debug.loadmodule not enabled. Test plans relying on resetModules will not work properly.")

	return {
		requireOverride = require,
		resetModules = function() end,
		mock = function(moduleScript, callback)
			local v4 = callback()
			local module = require(moduleScript)

			for k, v5 in pairs(v4) do
				module[k] = v5
			end

			for k, _ in pairs(module) do
				if v4[k] == nil then
					module[k] = nil
				end
			end
		end,
		unmock = function(_) end
	}
end

local function requireOverride(moduleScript)
	if
		moduleScript == script
		or moduleScript == script.Parent
		or moduleScript.Name == "jest-roblox"
		or moduleScript.Name == "DeveloperTools"
	then
		local module = require(moduleScript)
		return module
	end

	if moduleScript.Name == "RegExp" or moduleScript.Name == "luau-regexp" then
		local module = require(moduleScript)
		return module
	end

	if v[moduleScript] ~= nil then
		return v[moduleScript]
	end

	local v4

	if typeof(v3[moduleScript]) == "function" then
		v4 = v3[moduleScript]()

		if v4 == nil then
			error(string.format(
				"[Mock Error]: %s did not return a valid result\n\tmocks must return a non-nil value",
				(tostring(moduleScript))
			))
		end
	else
		local v5, v6, v7 = debug.loadmodule(moduleScript)
		assert(v5 ~= nil, v6)

		local getfenv = getfenv(v5)
		getfenv.require = requireOverride

		v4 = v5()

		if v4 == nil then
			error(string.format(
				"[Module Error]: %s did not return a valid result\n\tModuleScripts must return a non-nil value",
				(tostring(moduleScript))
			))
		end

		v2[moduleScript] = v7
	end

	v[moduleScript] = v4

	return v4
end

local function resetModules()
	v = {}

	for _, v4 in pairs(v2) do
		v4()
	end

	v2 = {}
end

local function mock(p, callback)
	if v[p] ~= nil then
		v[p] = nil
		local v4 = v2[p]

		if v4 then
			v4()
			v2[p] = nil
		end
	end

	local getfenv = getfenv(callback)
	getfenv.require = requireOverride

	v3[p] = callback
end

local function unmock(p)
	if v[p] ~= nil then
		v[p] = nil
		local v4 = v2[p]

		if v4 then
			v4()
			v2[p] = nil
		end
	end

	v3[p] = nil
end

return {
	requireOverride = requireOverride,
	resetModules = resetModules,
	mock = mock,
	unmock = unmock
}