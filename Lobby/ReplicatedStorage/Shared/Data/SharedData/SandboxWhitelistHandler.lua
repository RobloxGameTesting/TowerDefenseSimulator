local ReplicatedStorage = game:GetService("ReplicatedStorage")

local FFlagAtoms = require(script.Parent.FFlagAtoms)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local modulesByName = {}

for _, moduleScript in ReplicatedStorage.Shared.Data.SharedData.SandboxWhitelists:GetChildren() do
	local name = moduleScript.Name
	local module = require(moduleScript)
	modulesByName[name] = module
end

return function(value: string)
	local fFlagAtoms = FFlagAtoms(`sandbox.whitelist_{string.lower(value)}`, {})

	local v = modulesByName[value]
	local v2

	if v then
		v2 = v()
	else
		v2 = nil
	end

	return function()
		local mergeList = tbl.mergeList
		local v3 = fFlagAtoms()
		local v4

		if v2 then
			v4 = v2()
		end

		return mergeList(v3, v4)
	end
end