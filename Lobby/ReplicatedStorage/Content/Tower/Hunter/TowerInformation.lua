local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local Stats = require(script.Parent.Stats)
local Default = Stats.Stats.Default

local v = {}
local TowerInformation = {
	ToolTip = { "A long range slow firing tower that’s proficient in taking down high health enemies." }
}

for _, v2 in {
	{ Enum2.StatusEffect.HiddenDetection, "hidden" },
	{ Enum2.StatusEffect.FlyingDetection, "flying" },
	{ Enum2.StatusEffect.LeadDetection, "lead" }
} do
	for i = 0, #Default.Upgrades do
		local v3

		if i == 0 then
			v3 = Default.Defaults
		else
			v3 = Default.Upgrades[i].Stats
		end

		if v3.Detections and v3.Detections[v2[1]] then
			table.insert(v, v2[2])
			break
		end
	end
end

if #v > 0 then
	local v2 = table.remove(v)

	if #v > 0 then
		v2 = `{table.concat(v, ", ")} and {v2}`
	end

	table.insert(TowerInformation.ToolTip, `Capable of detecting {v2} enemies.`)
end

local icon = Stats.Properties.Preview.Icon
local v2 = nil

for i = 0, #Default.Upgrades do
	local v3

	if i == 0 then
		v3 = Default.Defaults
	else
		v3 = Default.Upgrades[i].Stats
	end

	if v3.Attributes and v3.Attributes.ExtraFlyingDamage ~= nil then
		if i > 0 then
			icon = Default.Upgrades[i].Image
		end

		v2 = i
		break
	end
end

local clone = table.clone(Default.Defaults.Attributes or {})

for i = 0, #Default.Upgrades do
	if i > 0 then
		for k, v3 in Default.Upgrades[i].Stats.Attributes or {} do
			clone[k] = v3
		end
	end

	local towerAbility = {}

	if clone.ExtraFlyingDamage == nil then
		if v2 then
			table.insert(towerAbility, {
				Header = "Flying Damage",
				Icon = icon,
				Description = "Shots deal increased damage to flying enemies after upgrading.",
				Content = {
					{ Text = `Unlocks at level {v2}.` }
				}
			})
		end
	else
		table.insert(towerAbility, {
			Header = "Flying Damage",
			Icon = icon,
			Description = "Shots deal increased damage to flying enemies.",
			Content = {
				{
					Text = `Flying Damage Multiplier: {clone.ExtraFlyingDamage}x`
				}
			}
		})
	end

	TowerInformation[i] = { ["Tower Ability"] = towerAbility }
end

return TowerInformation