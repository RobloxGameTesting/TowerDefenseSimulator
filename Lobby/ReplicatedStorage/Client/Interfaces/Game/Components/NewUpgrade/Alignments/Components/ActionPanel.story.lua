local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ui = ReplicatedStorage.Shared.UI

local parent = script.Parent
local ActionPanel = require(parent.ActionPanel)

local React = require(ui.React)
local ReactRoblox = require(ui.ReactRoblox)

local createElement = React.createElement
local useState = React.useState

local function ActionPanelStory(p)
	local controls = p.controls

	local unitIndicators = {}
	local clones = {}

	local v = {}
	local v2 = {}
	local towerActions = {
		["Powers"] = controls.showSelectors and v or {},
		Abilities = clones,
		UnitIndicators = unitIndicators,
		UnitSelectors = controls.showSelectors and v2 or {}
	}

	local v3 = { "Rifleman", "Grenadier", "Riot Guard" }

	for i = 1, math.clamp(math.floor(controls.queueCount), 0, #v3) do
		table.insert(unitIndicators, {
			Name = v3[i],
			Interval = (i - 1) * 5 + 15,
			StartTick = 0,
			LayoutOrder = i
		})
	end

	local state, setState = useState(1)

	local v4 = {
		LayoutOrder = 1,
		Price = 1000,
		Icon = 17846960799,
		CoolDown = 10,
		Level = 5,
		Selected = state,
		OnSelected = function(p2, p3)
			print("Selected Ability", p3.Name)
			setState(p2)
		end,
		OnActivated = function()
			print("Activated Ability")
		end,
		Options = {
			{ Name = "Default", Icon = 17832548233, Level = 0 },
			{ Name = "Figure8", Icon = 17858292405, Level = 2 }
		}
	}

	local v5 = { "Flight Pattern", "Emergency Order", "Bliss of Finality" }
	local v6 = { 17846960799, 138882912216221, 85900402513558 }

	for i = 1, math.clamp(math.floor(controls.abilityCount), 0, #v5) do
		local clone = table.clone(v4)
		clone.Name = v5[i]
		clone.Icon = v6[i]
		clone.LayoutOrder = i

		if i > 1 then
			clone.Options = nil
		end

		table.insert(clones, clone)
	end

	local state2, setState2 = useState(1)

	table.insert(v, {
		LayoutOrder = 3,
		Level = 3,
		Selected = state2,
		OnSelected = function(p2, p3)
			print("Selected Power", p3.Name)
			setState2(p2)
		end,
		Options = {
			{ Name = "Fire", Icon = 15332760498, Level = 0, Value = 1 },
			{ Name = "Ice", Icon = 15332760300, Level = 2, Value = 2 },
			{ Name = "Poison", Icon = 15332760148, Level = 3, Value = 3 },
			{ Name = "Confuse", Icon = 15332760639, Level = 4, Value = 4 }
		}
	})

	local state3, setState3 = useState(3)
	local state4, setState4 = useState(1)

	table.insert(v2, {
		LayoutOrder = 4,
		Level = state3,
		Selected = state4,
		OnSelected = function(p2, p3)
			print("Selected Unit", p3.Name)
			setState4(p2)
			setState3(state3 + 1)
		end,
		HideSelectedName = true,
		HideOptionNames = true,
		Options = {
			{
				Name = "Rifleman",
				Icon = 17190812977,
				Level = 0,
				Value = "Rifleman",
				Tooltip = {
					Header = "Rifleman",
					Subject = "Unit",
					Content = {
						{ Text = "Shoot at enemies in bursts of rounds!" }
					}
				}
			},
			{ Name = "Grenadier", Icon = 17190813281, Level = 2, Value = "Grenadier" },
			{ Name = "Riot Guard", Icon = 17190812760, Level = 4, Value = "Riot Guard" },
			{ Name = "Field Medic", Icon = 17190813144, Level = 5, Value = "Field Medic" }
		},
		Interval = 15,
		StartTick = 0
	})

	return createElement(ActionPanel, {
		Size = UDim2.new(0, math.max(64, controls.panelWidth), 0.3, -32),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		TowerActions = towerActions
	})
end

return {
	react = React,
	reactRoblox = ReactRoblox,
	controls = { abilityCount = 3, queueCount = 3, panelWidth = 64, showSelectors = false },
	story = ActionPanelStory
}