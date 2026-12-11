local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
require(ReplicatedStorage.Shared.UI.ReactTypes)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local function isBinding(p): boolean -- 2 equivalent calls inferred from this helper
	return type(p) == "table" and p.getValue ~= nil
end

local ReactUtils = {}
ReactUtils.isBinding = isBinding

function ReactUtils.mapMultiple(list, callback)
	if isBinding(list[1]) then -- inferred equivalent call
		return React.joinBindings(list):map(function(list2)
			return callback(unpack(list2))
		end)
	end

	return callback(unpack(list))
end

function ReactUtils.doesEqual(items, flag: boolean?)
	return function(p, p2)
		for _, item in items do
			local v = p[item]
			local v2 = p2[item]

			local typeName = typeof(v)

			if typeName ~= typeof(v2) then
				return false
			end

			if typeName == "table" then
				if flag then
					return tbl.deepCompare(v, v2)
				end

				return tbl.shallowCompare(v, v2)
			elseif v ~= v2 then
				return false
			end
		end

		return true
	end
end

function ReactUtils:map(callback)
	if isBinding(self) then -- inferred equivalent call
		return (self:map(callback))
	end

	return callback(self)
end

return ReactUtils