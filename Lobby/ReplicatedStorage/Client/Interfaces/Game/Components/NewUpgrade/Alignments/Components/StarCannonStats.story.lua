local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Content = require(ReplicatedStorage.Shared.Modules.Content)
local DPSPanel = require(script.Parent.DPSPanel)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local StarCannonStats = require(script.Parent.Parent.Parent.StarCannonStats)
local StatsPanel = require(script.Parent.StatsPanel)
local Stats = require(Content("Tower")["Star Cannon"].Stats)

local function StarCannonStatsStory(p)
	local controls = p.controls
	local state, setState = React.useState(0)
	local default = Stats.Stats.Default
	local clone = table.clone(default.Defaults)

	if controls.upgraded then
		for k, stat in default.Upgrades[#default.Upgrades].Stats do
			clone[k] = stat
		end
	end

	React.useEffect(function()
		if not controls.charging then
			return
		end

		local thread = task.spawn(function()
			while true do
				local v = task.wait(0.1)
				setState(function(p2)
					return (p2 + v) % (clone.MaxCharge + 2)
				end)
			end
		end)
		return function()
			task.cancel(thread)
		end
	end, { controls.charging, clone.MaxCharge })

	local get = StarCannonStats.get

	if not controls.charging then
		state = controls.charge
	end

	local stats = get(clone, state, controls.damageBuff)

	table.insert(stats, { Name = "Range", Value = 90, Icon = 5577896808 })
	local fullchargeDPSest = Stats.Properties.DPS_Display["Full-charge DPS (est.)"]
	local v = { DamageBuff = controls.damageBuff }
	local calculated = fullchargeDPSest.Calculate(clone, v)

	return React.createElement("Frame", {
		Size = UDim2.fromOffset(95, 0),
		Position = UDim2.fromScale(0.5, 0.25),
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.Y
	}, {
		layout = React.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 8)
		}),
		stats = React.createElement(StatsPanel, {
			Size = UDim2.fromScale(1, 0),
			Position = UDim2.new(),
			LayoutOrder = 1,
			IsVertical = controls.vertical,
			ShowTooltips = true,
			Stats = stats
		}),
		dps = React.createElement(DPSPanel, {
			Size = UDim2.fromScale(1, 0),
			Position = UDim2.new(),
			LayoutOrder = 2,
			TooltipsEnabled = true,
			TooltipName = "StarCannonDPSStory",
			Stats = {
				{
					Name = "Full-charge DPS (est.)",
					Icon = 77594082345021,
					Value = math.floor(calculated * 100 + 0.5) / 100,
					Tooltip = fullchargeDPSest.Tooltip(clone, v)
				}
			}
		})
	})
end

return {
	react = React,
	reactRoblox = ReactRoblox,
	controls = {
		charging = true,
		charge = 0,
		upgraded = false,
		damageBuff = 0,
		vertical = true
	},
	story = StarCannonStatsStory
}