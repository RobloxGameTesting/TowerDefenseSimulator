local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Content = require(ReplicatedStorage.Shared.Modules.Content)

local LobbyModifierSelector = require(ReplicatedStorage.Client.Interfaces.Game.Components.LobbyModifierSelector)
local React = require(ReplicatedStorage.Shared.UI.React)
local Tooltip = require(ReplicatedStorage.Client.Interfaces.Components.Tooltip)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local useCache = require(ReplicatedStorage.Client.Interfaces.Hooks.useCache)
local useModifierVote = require(ReplicatedStorage.Client.Interfaces.Hooks.useModifierVote)
local useViewEnabled = require(ReplicatedStorage.Client.Interfaces.Hooks.useViewEnabled)

local createElement = React.createElement
local useEffect = React.useEffect
local useState = React.useState
local useMemo = React.useMemo

local v = {}

for _, moduleScript in Content("GlobalModifiers"):GetChildren() do
	if not moduleScript:IsA("ModuleScript") then
		continue
	end

	local success, result = pcall(require, moduleScript)

	if success and result and result.canToggle then
		v[moduleScript.Name] = result
	end
end

local function render()
	local visible, v2 = useViewEnabled("GameModifiers")
	local v3 = useCache("Inventory.Modifiers", {})

	local state, setState = useState({})
	local state2, setState2 = useState(nil)

	local _, v4, v5 = useModifierVote()

	local v6 = useMemo(function()
		local set = {}
		local total = 1
		local modifiers = {}

		for _, v6 in v3 do
			set[v6] = true
		end

		for k, v6 in v do
			local selected = state[k] or false
			local rewardMultiplier = v6.rewardMultiplier or 0
			local disabled = set[k] ~= true

			if typeof(rewardMultiplier) == "function" then
				rewardMultiplier = rewardMultiplier()
			end

			if selected then
				total += rewardMultiplier
			end

			tbl.insert(modifiers, {
				icon = v6.icon or 0,
				name = k,
				displayName = v6.displayName or k,
				rewardMultiplier = rewardMultiplier,
				description = v6.description or "",
				selected = selected,
				disabled = disabled,
				toolTip = setState2,
				onSelect = function()
					if disabled then
						return
					end

					setState(function(p)
						local clone = tbl.clone(p)

						if clone[k] then
							clone[k] = nil
							return clone
						end

						clone[k] = true

						return clone
					end)
				end
			})
		end

		tbl.sort(modifiers, function(p, p2): boolean
			return p.name < p2.name
		end)

		return {
			modifiers = modifiers,
			multiplier = math.round(total * 10000) / 10000
		}
	end, { state, v3 })

	useEffect(function()
		setState(v4)
	end, { visible })

	return React.createElement(React.Fragment, nil, {
		ToolTip = state2 and React.createElement(Tooltip, {
			Header = state2 and state2.displayName or state2.name or "",
			Subject = `reward: +{state2 and state2.rewardMultiplier or 0}x`,
			Name = "GameModifiersTooltip"
		}),
		Modifiers = React.createElement(LobbyModifierSelector, {
			visible = visible,
			selected = nil,
			onClose = function()
				v2("Hotbar")
			end,
			modifiers = v6.modifiers,
			totalRewards = v6.multiplier,
			selectedModifiers = state,
			onApply = function()
				task.spawn(v5, state)
				v2("Hotbar")
			end
		})
	})
end

return function(p)
	p.setDisplayOrder(9999)

	return createElement(render)
end