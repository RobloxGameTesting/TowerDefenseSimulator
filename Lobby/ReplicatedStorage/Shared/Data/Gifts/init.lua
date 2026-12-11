local descendants = script.Templates:GetDescendants()

require(script.Types)

local modulesById = {}
local activeGifts = {}

for _, moduleScript in pairs(descendants) do
	if not moduleScript:IsA("ModuleScript") then
		continue
	end

	local module = require(moduleScript)
	modulesById[module.id] = module
end

for k, v in pairs(modulesById) do
	if not v.disabled then
		activeGifts[k] = v
	end
end

return {
	Gifts = modulesById,
	ActiveGifts = activeGifts,
	getGiftsWithTower = function(p: string)
		local gifts = {}

		for k, v in modulesById do
			local v2 = false

			for _, reward in v.rewards do
				if reward.type == "tower" and reward.tower == p then
					v2 = true
					break
				end
			end

			if not v2 or table.find(gifts, k) then
				continue
			end

			table.insert(gifts, k)
		end

		return gifts
	end
}