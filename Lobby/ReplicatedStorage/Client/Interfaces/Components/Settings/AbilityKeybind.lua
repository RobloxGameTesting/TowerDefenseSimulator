local ReplicatedStorage = game:GetService("ReplicatedStorage")

local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local useSelectionList = require(ReplicatedStorage.Client.Interfaces.Hooks.useSelectionList)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)

local AbilityKeybinds = require(ReplicatedStorage.Shared.Data.SharedData.AbilityKeybinds)
local TowerAbilities = require(ReplicatedStorage.Shared.Data.SharedData.TowerAbilities)

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement
local useRef = React.useRef
local Event = React.Event

local clone = tbl.clone(TowerAbilities)
tbl.insert(clone, 1, AbilityKeybinds.AutomaticPriority)

local Keybind = require(script.Parent.Keybind)

local function hasPriority(p, p2: string)
	for i = 1, AbilityKeybinds.Count do
		if (p[AbilityKeybinds.getPrioritySetting(i)] or AbilityKeybinds.AutomaticPriority) == p2 then
			return true
		end
	end
end

local function getDisabledPriorities(values, p: string)
	local disabledPriorities = {}

	for i = #clone, 2, -1 do
		local v = clone[i]

		if hasPriority(values, v) and p ~= v then
			tbl.insert(disabledPriorities, v)
		end
	end

	return disabledPriorities
end

return function(p)
	local value = p.Value or {}
	local values = value.Values or {}
	local updateSetting = value.UpdateSetting

	local formatted = `{value.Name} Priority`
	local v = value.Values[formatted] or AbilityKeybinds.AutomaticPriority

	local v2 = useSound("Equip")
	local text, v3 = useSelectionList(v, {
		Title = "Set Priority",
		Values = useRef(tbl.clone(clone)).current,
		Highlight = { AbilityKeybinds.AutomaticPriority },
		Disabled = getDisabledPriorities(values, v),
		OnUpdate = function(p2)
			updateSetting(formatted, p2)
			v2()
		end
	})

	return createElement(Keybind, tbl.merge({}, p, { KeybindOffset = UDim2.new(1, -272, 0.5, 0) }), {
		priority = createElement("TextButton", {
			Text = "",
			AnchorPoint = Vector2.new(1, 0.5),
			BackgroundColor3 = Color3.fromRGB(63, 63, 63),
			Position = UDim2.new(1, -16, 0.5, 0),
			Selectable = false,
			Size = UDim2.fromOffset(224, 48),
			[Event.MouseButton1Up] = function()
				v3()
			end
		}, {
			bind = createElement("TextLabel", {
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Heavy,
					Enum.FontStyle.Normal
				),
				Text = text,
				TextColor3 = Color3.fromRGB(185, 185, 185),
				TextSize = 20,
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(27, 42, 53),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.new(1, 0, 0, 32),
				ZIndex = 3
			}),
			uIStroke = createElement("UIStroke", {
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Color = Color3.fromRGB(189, 189, 189),
				LineJoinMode = Enum.LineJoinMode.Bevel,
				Thickness = 2
			})
		})
	})
end