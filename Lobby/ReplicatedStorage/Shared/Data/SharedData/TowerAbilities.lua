local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Content = require(ReplicatedStorage.Shared.Modules.Content)

local TowerAbilities = {}

for _, child in Content("Tower"):GetChildren() do
	local stats = child:FindFirstChild("Stats")

	if not stats then
		continue
	end

	local v

	if stats:IsA("ModuleScript") then
		v = require(stats)
	elseif stats:IsA("Folder") and stats:FindFirstChild("init") then
		v = require(stats.init)
	else
		continue
	end

	for _, stat in v.Stats do
		local abilities = stat.Defaults.Abilities

		if not abilities then
			break
		end

		for _, ability in abilities do
			if not table.find(TowerAbilities, ability.Name) then
				table.insert(TowerAbilities, ability.Name)
			end
		end
	end
end

table.sort(TowerAbilities, function(a, b): boolean
	return a < b
end)

table.freeze(TowerAbilities)
return TowerAbilities