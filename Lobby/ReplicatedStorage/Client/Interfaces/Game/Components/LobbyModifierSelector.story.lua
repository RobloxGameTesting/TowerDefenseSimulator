local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LobbyModifierSelector = require(script.Parent.LobbyModifierSelector)
local Tooltip = require(ReplicatedStorage.Client.Interfaces.Components.Tooltip)

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local function render()
	local state, setState = React.useState(false)
	local state2, _ = React.useState("allmods")

	React.useEffect(function()
		local thread = task.delay(0.1, function()
			setState(true)
		end)

		return function()
			task.cancel(thread)
		end
	end, {})

	local state3, setState2 = React.useState({})
	local state4, setState3 = React.useState(nil)

	local modifiers = {
		{
			icon = 16899461518,
			name = "Double Cash",
			description = "Earn double cash from each game.",
			rewardMultiplier = 2,
			selected = state3["Double Cash"] or false,
			disabled = false,
			onSelect = function()
				setState2(function(p)
					local clone = table.clone(p)

					if clone["Double Cash"] then
						clone["Double Cash"] = nil
						return clone
					end

					clone["Double Cash"] = true

					return clone
				end)
			end,
			toolTip = function(p)
				setState3(p)
			end
		},
		{
			icon = 17329762727,
			name = "Something Cool I guess",
			description = "yes",
			rewardMultiplier = 2,
			selected = state3["Something Cool I guess"] or false,
			disabled = true,
			onSelect = function()
				setState2(function(p)
					local clone = table.clone(p)

					if clone["Something Cool I guess"] then
						clone["Something Cool I guess"] = nil
						return clone
					end

					clone["Something Cool I guess"] = true

					return clone
				end)
			end,
			toolTip = function(p)
				setState3(p)
			end
		},
		{
			icon = 17847640366,
			name = "agagaga Cool I guess",
			description = "yes",
			rewardMultiplier = 2,
			selected = state3["agagaga Cool I guess"] or false,
			disabled = false,
			onSelect = function()
				setState2(function(p)
					local clone = table.clone(p)

					if clone["agagaga Cool I guess"] then
						clone["agagaga Cool I guess"] = nil
						return clone
					end

					clone["agagaga Cool I guess"] = true

					return clone
				end)
			end,
			toolTip = function(p)
				setState3(p)
			end
		}
	}
	local total = 0

	for _, v in modifiers do
		if state3[v.name] then
			total += v.rewardMultiplier
		end
	end

	return React.createElement(React.Fragment, nil, {
		ToolTip = state4 and React.createElement(Tooltip, {
			Header = state4 and state4.name or "",
			Subject = `reward: +{state4 and state4.rewardMultiplier or 0}x`,
			Name = "MedicTowerSelectionTooltip"
		}),
		Modifiers = React.createElement(LobbyModifierSelector, {
			visible = state,
			selected = state2,
			onClose = function()
				setState(false)
			end,
			modifiers = modifiers,
			selectedModifiers = state3,
			totalRewards = total,
			toolTip = function(p)
				setState3(p)
			end,
			onApply = function()
				print("APPLY MODIFIERS", state3)
			end
		})
	})
end

return function(p)
	local root = ReactRoblox.createRoot(p)

	root:render(React.createElement(render))

	return function()
		root:unmount()
	end
end