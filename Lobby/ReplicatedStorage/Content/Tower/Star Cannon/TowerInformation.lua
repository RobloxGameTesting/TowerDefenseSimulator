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
	ToolTip = {
		"Charges a celestial cannon. Activate Fire Star Cannon to unleash an area blast; damage increases with the square of the charge percentage.",
		"Collect batteries dropped by defeated enemies to gain charge faster. The cannon reboots after each shot."
	}
}

for _, v in {
	{ Enum2.StatusEffect.FlyingDetection, "flying" },
	{ Enum2.StatusEffect.LeadDetection, "lead" },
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

local clone = table.clone(Default.Defaults)

for i = 0, #Default.Upgrades do
	if i > 0 then
		for k, stat in Default.Upgrades[i].Stats do
			clone[k] = stat
		end
	end

	local ability = clone.Abilities[1]
	local content = {
		{
			Text = `Base Damage: {clone.BaseDamage}`
		},
		{
			Text = `Full-charge Damage: {clone.MaxDamage}`
		},
		{
			Text = `Full-charge Time: {clone.MaxCharge}s`
		},
		{
			Text = `Firing Windup: {clone.WindupTime}s`
		},
		{
			Text = `Base Reboot Time: {clone.RebootTime}s`
		},
		{
			Text = `Blast Radius: {clone.ExplosionRadius} studs`
		},
		{
			Text = `Maximum Enemies Hit: {clone.MaxHits}`
		}
	}

	if clone.StunTime > 0 then
		table.insert(content, {
			Text = `Full-charge Stun: {clone.StunTime}s against non-boss enemies.`
		})
	end

	if clone.BossStunTime and clone.BossStunTime > 0 then
		table.insert(content, {
			Text = `Full-charge Boss Stun: {clone.BossStunTime}s.`
		})
	end

	TowerInformation[i] = {
		["Tower Ability"] = {
			{
				Header = ability.DisplayName,
				Icon = ability.Icon,
				Description = "Activate with any charge above zero and a valid target. Charge is held during windup; the blast spends all charge and starts rebooting. Stuns require a fully charged shot.",
				Content = content
			},
			{
				Header = "Battery Collection",
				Icon = 15163199503,
				Description = "While charging, defeated enemies can drop batteries for the cannon's owner to collect.",
				Content = {
					{
						Text = `Battery Drop Chance: {clone.BatterySpawnRate}% per enemy death.`
					},
					{
						Text = `Charge per Battery: {clone.BatteryTimeBonus}s`
					},
					{
						Text = "Batteries stop dropping and existing pickups disappear when fully charged or rebooting."
					},
					{ Text = "Cloned Star Cannons do not drop batteries." }
				}
			}
		}
	}
end

return TowerInformation