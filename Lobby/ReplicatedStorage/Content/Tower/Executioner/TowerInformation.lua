local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local Stats = require(script.Parent.Stats)
local Default = Stats.Stats.Default

local function getDetectionText(p, p2)
	for i = 0, #Default.Upgrades do
		local v

		if i == 0 then
			v = Default.Defaults
		else
			v = Default.Upgrades[i].Stats
		end

		if v.Detections and v.Detections[p] then
			if i == 0 then
				return `Detects {p2} enemies.`
			end

			return `Gains {p2} detection at level {i}.`
		end
	end

	return nil
end

local detectionTexts = {}
local TowerInformation = {
	ToolTip = { "Throws an axe back and forth through a cache of enemies, gaining damage on each contact." }
}

for _, v in {
	{ Enum2.StatusEffect.FlyingDetection, "flying" },
	{ Enum2.StatusEffect.HiddenDetection, "hidden" }
} do
	local detectionText = getDetectionText(v[1], v[2])

	if detectionText then
		table.insert(detectionTexts, detectionText)
	end
end

if #detectionTexts > 0 then
	table.insert(TowerInformation.ToolTip, table.concat(detectionTexts, " "))
end

local clone = table.clone(Default.Defaults.Attributes)

for i = 0, #Default.Upgrades do
	if i > 0 then
		for k, v in Default.Upgrades[i].Stats.Attributes or {} do
			clone[k] = v
		end
	end

	TowerInformation[i] = {
		["Tower Ability"] = {
			{
				Header = "Bouncing Axe",
				Icon = 129697807,
				Description = `{clone.MaxTargets} cached targets. Up to {clone.MaxBounces} enemy contacts, including the first hit.`,
				Content = {
					{
						Text = `+{clone.BounceDamage} damage per previous contact. Cooldown begins after the catch.`
					}
				}
			}
		}
	}
end

return TowerInformation