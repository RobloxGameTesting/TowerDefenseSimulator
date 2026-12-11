local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Content = require(ReplicatedStorage.Shared.Modules.Content)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local StarCannonStats = require(script.Parent.Parent.NewUpgrade.StarCannonStats)
local parentModule = require(script.Parent)
local starCannon = Content("Tower")["Star Cannon"]
local TowerInformation = require(starCannon.TowerInformation)
local Stats = require(starCannon.Stats)

local function StarCannonInformationStory(p)
	local controls = p.controls
	local default = Stats.Stats.Default
	local level = math.clamp(math.floor(controls.level), 0, #default.Upgrades)
	local towerInformationEnabled, v = React.useBinding(controls.enabled)
	React.useEffect(function()
		v(controls.enabled)
	end, { controls.enabled, v })

	local towerStats = React.useMemo(function()
		local clone = table.clone(default.Defaults)
		clone.Detections = table.clone(default.Defaults.Detections)

		for i = 1, level do
			for k, stat in default.Upgrades[i].Stats do
				if k == "Detections" then
					for k2, v2 in stat do
						clone.Detections[k2] = v2
					end
				else
					clone[k] = stat
				end
			end
		end

		return clone
	end, { default, level })

	local state, setState = React.useState(0)
	React.useEffect(function()
		if not controls.charging then
			return
		end

		local thread = task.spawn(function()
			while true do
				local v2 = task.wait(0.1)
				setState(function(p2)
					return (p2 + v2) % (towerStats.MaxCharge + 2)
				end)
			end
		end)
		return function()
			task.cancel(thread)
		end
	end, { controls.charging, towerStats.MaxCharge })

	local createElement = React.createElement
	local v2 = {
		plotData = TowerInformation[level],
		towerAsset = Stats,
		towerIcon = Stats.Properties.Preview.Icon,
		towerName = "Star Cannon",
		towerRole = "Offense",
		towerStats = towerStats,
		damageStats = 0,
		towerInformationEnabled = 0,
		level = 0,
		onClose = 0
	}

	local get = StarCannonStats.get

	if not controls.charging then
		state = controls.charge
	end

	v2.damageStats = get(towerStats, state, controls.damageBuff)

	v2.towerInformationEnabled = towerInformationEnabled
	v2.level = level
	function v2.onClose()
		v(false)
	end

	return createElement(parentModule, v2)
end

return {
	react = React,
	reactRoblox = ReactRoblox,
	controls = {
		enabled = true,
		level = 4,
		charge = 35,
		charging = true,
		damageBuff = 0
	},
	story = StarCannonInformationStory
}