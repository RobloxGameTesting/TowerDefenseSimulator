local Stats = require(script.Parent.Stats)
local Default = Stats.Stats.Default

local count = #Default.Upgrades

local clone = table.clone(Default.Defaults.Attributes)
local Abilities = Default.Defaults.Abilities
local v = {}
local v2 = {
	{
		label = "Ability Cooldowns",
		isOn = function(p): boolean
			return p.AffectsAbilities == true
		end
	},
	{
		label = "Unit Spawn Cooldowns",
		isOn = function(p): boolean
			return p.AffectsUnitCooldowns ~= false
		end
	},
	{
		label = "Consumable Cooldowns",
		isOn = function(p): boolean
			return p.AffectsConsumables == true
		end
	}
}

for i = 0, count do
	if i > 0 then
		local stats = Default.Upgrades[i].Stats
		clone = table.clone(clone)

		for k, v3 in stats.Attributes or {} do
			clone[k] = v3
		end

		Abilities = stats.Abilities or Abilities
	end

	v[i] = { attributes = clone, abilities = Abilities }
end

local function getTimeWarp(abilities) -- 1 equivalent call inferred from this helper
	for _, item in abilities do
		if item.Name == "Time Warp" then
			return item
		end
	end

	return nil
end

local function getFlagText(p, i: number)
	for j = i, count do
		if p.isOn(v[j].attributes) then
			if j == i then
				return `{p.label}: Affected`
			end

			return `{p.label}: Unlocks at Level {j}`
		end
	end

	return nil
end

local TowerInformation = {
	ToolTip = {
		"A ranged AOE utility tower that adjusts the speed of everything inside its field, enemies and friendly towers alike.",
		"Switch between Slow and Fast modes. Multiple Time Dilators do not stack: the highest level wins."
	}
}

for i = 0, count do
	local attributes = v[i].attributes

	local content = {
		{
			Text = `Slow Scale: {attributes.SlowScale}`
		},
		{
			Text = `Fast Scale: {attributes.FastScale}`
		},
		{ Text = "Bosses ignore Slow mode; Fast mode still speeds them up." }
	}

	local shieldRechargeTime = attributes.ShieldRechargeTime

	if type(shieldRechargeTime) == "number" and shieldRechargeTime > 0 and shieldRechargeTime < 1e999 then
		table.insert(content, {
			Text = `Shield Recharge Time: {shieldRechargeTime}s`
		})
	end

	local content2 = {}

	for _, v3 in v2 do
		local flagText = getFlagText(v3, i)

		if flagText then
			table.insert(content2, { Text = flagText })
		end
	end

	local towerAbility = {
		{
			Header = "Time Field",
			Icon = 0,
			Description = "Everything inside the bubble is time-scaled, in Slow or Fast mode. Does not stack with other Time Dilators, the highest level and first placed takes priority. Stuns, freezes and jails break the field until the tower recovers and its shield recharges.",
			Content = content
		},
		{
			Header = "Dilated Cooldowns",
			Icon = 0,
			Description = "Tower attack cooldowns inside the field always follow its time scale. The cooldowns below follow it once unlocked; consumables count while the player's character stands inside.",
			Content = content2
		}
	}

	local timeWarp = getTimeWarp(v[i].abilities) -- inferred equivalent call

	if timeWarp then
		table.insert(towerAbility, {
			Header = timeWarp.Name,
			Icon = timeWarp.Icon,
			Description = timeWarp.Description,
			Content = {
				{
					Text = `Cooldown: {timeWarp.Debounce}s`
				}
			}
		})
	end

	TowerInformation[i] = { ["Tower Ability"] = towerAbility }
end

return TowerInformation