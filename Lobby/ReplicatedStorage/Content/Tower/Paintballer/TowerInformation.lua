local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local Stats = require(script.Parent.Stats)
local Default = Stats.Stats.Default

local count = #Default.Upgrades

local image = Default.Upgrades[1].Image
local image2 = Default.Upgrades[2].Image
local image3 = Default.Upgrades[3].Image
local v = {
	{ Enum2.StatusEffect.HiddenDetection, "hidden" },
	{ Enum2.StatusEffect.LeadDetection, "lead" },
	{ Enum2.StatusEffect.FlyingDetection, "flying" }
}

local function getLevelStats(i: number) -- 3 equivalent calls inferred from this helper
	if i == 0 then
		return Default.Defaults
	end

	return Default.Upgrades[i].Stats
end

local function getAttributeLevel(p: string)
	for i = 0, count do
		local attributes = getLevelStats(i).Attributes -- inferred equivalent call

		if attributes and attributes[p] ~= nil then
			return i
		end
	end

	return nil
end

local function getDetectionLevel(p: string) -- 1 equivalent call inferred from this helper
	for i = 0, count do
		local detections = getLevelStats(i).Detections -- inferred equivalent call

		if detections and detections[p] then
			return i
		end
	end

	return nil
end

local toolTip = {}

local attributeLevel = getAttributeLevel("ExplosionRadius")

if attributeLevel then
	table.insert(
		toolTip,
		`A cheap hitscan tower with a fast rate of fire that gains splash damage at level {attributeLevel}.`
	)
end

local attributeLevel2 = getAttributeLevel("DefenseMelt")

if attributeLevel2 then
	table.insert(toolTip, `At level {attributeLevel2}, its paint melts enemy defense and exposes hidden enemies.`)
end

local v2 = {}

for _, v3 in v do
	local detectionLevel = getDetectionLevel(v3[1]) -- inferred equivalent call

	if detectionLevel == 0 then
		table.insert(v2, `{v3[2]} enemies`)
	elseif detectionLevel then
		table.insert(v2, `{v3[2]} enemies from level {detectionLevel}`)
	end
end

if #v2 > 0 then
	table.insert(toolTip, `Capable of detecting {table.concat(v2, ", and ")}.`)
end

local attributes = {}
local TowerInformation = { ToolTip = toolTip }

for i = 0, count do
	local attributes2 = getLevelStats(i).Attributes -- inferred equivalent call

	if attributes2 then
		for k, attribute in attributes2 do
			attributes[k] = attribute
		end
	end

	local towerAbility = {}

	if attributes.ExplosionRadius then
		table.insert(towerAbility, {
			Header = "Splattering Paintballs",
			Icon = image2,
			Description = "Paintballs explode on impact, dealing damage to every enemy in the splash.",
			Content = {
				{
					Text = `Explosion Radius: {attributes.ExplosionRadius}`
				}
			}
		})
	else
		table.insert(towerAbility, {
			Header = "Paintballs",
			Icon = image,
			Description = "Fires hitscan paintballs that splat enemies with paint.",
			Content = {}
		})
	end

	if attributes.DefenseMelt then
		table.insert(towerAbility, {
			Header = "Revealing Paintballs",
			Icon = image3,
			Description = "Paint melts enemy defense and exposes hidden enemies to every tower.",
			Content = {
				{
					Text = `Defense Melt: {attributes.DefenseMelt}% per hit`
				},
				{
					Text = `Max Defense Melt: {attributes.MaxDefenseMelt}%`
				},
				{
					Text = `Exposed Duration: {attributes.RevealDuration}s`
				}
			}
		})
	end

	TowerInformation[i] = { ["Tower Ability"] = towerAbility }
end

return TowerInformation