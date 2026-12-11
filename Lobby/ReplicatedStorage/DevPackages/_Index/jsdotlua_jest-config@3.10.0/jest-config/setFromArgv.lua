local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local object = luaupolyfill.Object

require(script.Parent.Parent:WaitForChild("jest-types"))

local utils = require(script.Parent:WaitForChild("utils"))
local isJSONString = utils.isJSONString

local jestrobloxshared = require(script.Parent.Parent:WaitForChild("jest-roblox-shared"))
local json = jestrobloxshared.nodeUtils.JSON

local v = { "_", "$0", "h", "help", "config" }

local function setFromArgv(p, p2)
	local reduced = array.reduce(array.filter(object.keys(p2), function(p3): boolean
		return p2[p3] ~= nil and array.indexOf(v, p3) == -1
	end), function(p3, p4)
		if p4 == "json" then
			p3.useStderr = p2.json
			return p3
		elseif p4 == "config" then
			return p3
		end

		if p4 == "globals" then
			local globals = p2.globals

			if isJSONString(globals) then
				p3.globals = json.parse(globals)
				return p3
			end
		else
			p3[p4] = p2[p4]
		end

		return p3
	end, {})

	local assign = object.assign
	local v2

	if isJSONString(p2.config) then
		v2 = json.parse(p2.config)
	end

	return assign({}, p, v2, reduced)
end

return { default = setFromArgv }