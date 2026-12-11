local ReplicatedStorage = game:GetService("ReplicatedStorage")

local FFlagController = require(ReplicatedStorage.Client.Controllers.Shared.FFlagController)

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local value = Fusion.Value

local v = {}

local function FFlag(p: string, p2)
	if v[p] then
		return v[p]
	end

	local v2 = value(p2)
	local resolved = FFlagController.resolve(p)

	if resolved ~= nil then
		v2:set(resolved)
	end

	FFlagController.Updated:Connect(function()
		local v3 = FFlagController.resolve(p)

		if v3 == nil then
			v3 = p2
		end

		if v3 ~= v2:get(false) then
			v2:set(v3)
		end
	end)

	return v2
end

return FFlag