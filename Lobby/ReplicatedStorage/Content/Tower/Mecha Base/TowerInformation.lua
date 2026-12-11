local function content(list)
	local result = {}

	for i, item in ipairs(list) do
		result[i] = { Text = item }
	end

	return result
end

local function mechaInfo(p, p2)
	return {
		["Tower Ability"] = {
			{
				Header = "Mechanized Assault",
				Icon = 6883292239,
				Description = `Periodically spawns a {p} to walk down the path and attack enemies.`,
				Content = content(p2)
			}
		}
	}
end

return {
	ToolTip = {
		"A unit-summoning tower that sends durable Mechas down the path.",
		"Mechas can detect hidden enemies, and the final Mark V also detects flying enemies.",
		"Rocket variants add explosive damage to their gunfire."
	},
	[0] = mechaInfo("Mark I Mecha", {
		"Spawn Time: 45s",
		"Health: 500",
		"Damage: 10",
		"Range: 30",
		"Cooldown: 0.2s",
		"Speed: 2",
		"Detections: Hidden"
	}),
	[1] = mechaInfo("Mark I Rocket Mecha", {
		"Spawn Time: 30s",
		"Health: 500",
		"Damage: 10",
		"Range: 30",
		"Cooldown: 0.2s",
		"Rocket Damage: 25",
		"Rocket Cooldown: 7s",
		"Explosion Radius: 5",
		"Speed: 2",
		"Detections: Hidden"
	}),
	[2] = mechaInfo("Mark II Mecha", {
		"Spawn Time: 30s",
		"Health: 1000",
		"Damage: 12",
		"Range: 35",
		"Cooldown: 0.15s",
		"Rocket Damage: 40",
		"Rocket Cooldown: 7s",
		"Explosion Radius: 5",
		"Speed: 2",
		"Detections: Hidden"
	}),
	[3] = mechaInfo("Mark III Mecha", {
		"Spawn Time: 30s",
		"Health: 1500",
		"Damage: 10",
		"Range: 35",
		"Cooldown: 0.1s",
		"Rocket Damage: 60",
		"Rocket Cooldown: 3.5s",
		"Explosion Radius: 5",
		"Speed: 2",
		"Detections: Hidden"
	}),
	[4] = mechaInfo("Mark IV Mecha", {
		"Spawn Time: 30s",
		"Health: 2500",
		"Damage: 22",
		"Range: 50",
		"Cooldown: 0.1s",
		"Rocket Barrage: 4 x 60 damage",
		"Rocket Cooldown: 5s",
		"Explosion Radius: 5",
		"Speed: 2",
		"Detections: Hidden"
	}),
	[5] = mechaInfo("Mark V Mecha", {
		"Spawn Time: 30s",
		"Health: 10000",
		"Defense: 30",
		"Damage: 34",
		"Range: 50",
		"Cooldown: 0.1s",
		"Rocket Barrage: 4 x 50 damage",
		"Rocket Cooldown: 2s",
		"Explosion Radius: 5",
		"Speed: 2",
		"Detections: Hidden, Flying"
	})
}