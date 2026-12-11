local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GlowIconButton = require(ReplicatedStorage.Client.Interfaces.Components.GlowIconButton)
local IntermissionStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.IntermissionStore)
local Skills = require(ReplicatedStorage.Shared.Data.Skills)
local Tooltip = require(ReplicatedStorage.Client.Interfaces.Components.Tooltip)

local ViewController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.ViewController)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)
local useCharmSelector = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmSelector)
local useGameRule = require(ReplicatedStorage.Client.Interfaces.Hooks.useGameRule)
local useGameStateValue = require(ReplicatedStorage.Client.Interfaces.Hooks.useGameStateValue)
local useGlobalModifiers = require(ReplicatedStorage.Client.Interfaces.Hooks.useGlobalModifiers)
local useIsTutorialMatch = require(ReplicatedStorage.Client.Interfaces.Hooks.useIsTutorialMatch)

local useModifierVoteLocked = require(ReplicatedStorage.Client.Interfaces.Hooks.useModifierVoteLocked)
local useScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useScale)
local useViewEnabled = require(ReplicatedStorage.Client.Interfaces.Hooks.useViewEnabled)
local Modifier = require(ReplicatedStorage.Client.Interfaces.Universal.Components.Modifier)
local modifier = Modifier.Modifier
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local Icons = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Icons)
local React = require(ReplicatedStorage.Shared.UI.React)

local LocalPlayer = Players.LocalPlayer
local createElement = React.createElement
local useMemo = React.useMemo

local v = {
	[Enum2.SkillTreeCategory.Defense] = {
		name = "Defense",
		icon = Icons.DefenseSkill,
		layoutOrder = -1
	},
	[Enum2.SkillTreeCategory.Offense] = {
		name = "Offense",
		icon = Icons.OffenseSkill,
		layoutOrder = -2
	},
	[Enum2.SkillTreeCategory.Economy] = {
		name = "Economy",
		icon = Icons.EconomySkill,
		layoutOrder = -3
	},
	[Enum2.SkillTreeCategory.Strategy] = {
		name = "Strategy",
		icon = Icons.StrategySkill,
		layoutOrder = -4
	}
}

local v2 = { LegacyVIP = true, VIPPlus = true }

local function getGroupedSkills(p)
	local v3 = p[tostring(LocalPlayer.UserId)] or p[LocalPlayer.UserId] or {}
	local groupedSkills = {}

	for _, v4 in Enum2.SkillTreeCategory do
		local v5 = {}

		for k, node in Skills.nodes do
			if node.category ~= v4 then
				continue
			end

			local str = Enum2.SkillTreeNode.ToString(k)
			local v6 = v3[str] or 0

			if not (v6 <= 0) then
				v5[str] = v6
			end
		end

		if next(v5) then
			groupedSkills[v4] = v5
		end
	end

	return groupedSkills
end

local function modifyForVIPPlus(merged)
	local v3 = false
	local v4 = false

	for k in pairs(merged) do
		v4 = k == "LegacyVIP" or v4

		if k == "VIPPlus" then
			v3 = true
		end
	end

	if v3 and v4 then
		merged.LegacyVIP = nil
	end
end

return function(_)
	local v3 = useGameStateValue("GameMode")
	local v4 = useIsTutorialMatch()
	local v5 = useGameStateValue("GlobalModifiersEnabled", {})
	local v6 = useGameStateValue("ClientModifiers", {})
	local v7 = useGameStateValue("ShrineModifiers", {})

	local v8 = useGameStateValue("Skills", {})

	local v9 = v8[tostring(LocalPlayer.UserId)] or v8[LocalPlayer.UserId] or {}
	local v10 = useGlobalModifiers(true)

	local v11 = useGameRule("SkillsEnabled", false)
	local v12 = useGameRule("Skills", {})

	local v13 = useCharmSelector(IntermissionStore.getState, function(p)
		return p.visible
	end)

	local v14 = useViewEnabled("GameModifiers")
	local v15 = useGameStateValue("CanVoteForModifiers")
	local v16 = useModifierVoteLocked()
	local v17 = v15 and v16 ~= true
	local v18 = v3 == "Sandbox"
	local v19 = v3 == "Special"
	local v20 = useScale(1.8, UDim2.fromOffset(60, 60))
	local udim = UDim2.new(0.2, 0, 0, (math.min(v20.Y.Offset, 60)))

	local v21 = useMemo(function()
		local merged = tbl.merge(v5, v6)
		modifyForVIPPlus(merged)
		local children = {}

		for k, v21 in merged do
			if not v21 or v2[k] and v18 then
				continue
			end

			local v22 = v10[k]

			if not (v22 and v22.icon) then
				continue
			end

			local v23 = v22.rewardMultiplier

			if typeof(v23) == "function" then
				v23 = v23()
			end

			if v23 == 0 or v19 then
				v23 = nil
			end

			local additionalText

			if v22.flavorText then
				if typeof(v22.flavorText) == "function" then
					additionalText = v22.flavorText()
				else
					additionalText = v22.flavorText
				end
			end

			local displayName = v22.displayName
			local v24 = {
				key = v22.displayName,
				Name = v22.displayName,
				Type = v22.displayName,
				Icon = v22.icon,
				Title = v22.displayName,
				Description = v22.description,
				AdditionalText = 0,
				BackgroundTransparency = 1,
				Scale = 1.2
			}

			if v18 then
				additionalText = nil
			elseif not additionalText then
				if v23 then
					additionalText = `x{1 + v23}`
				else
					additionalText = nil
				end
			end

			v24.AdditionalText = additionalText
			children[displayName] = createElement(modifier, v24)
		end

		for k, v21 in v7 do
			if typeof(v21) ~= "table" then
				continue
			end

			local icon = v21.icon or v21.Icon
			local displayName = v21.displayName or v21.DisplayName or k

			if icon and typeof(displayName) == "string" and displayName ~= "" then
				children[k] = createElement(modifier, {
					key = k,
					Name = k,
					Type = displayName,
					Icon = icon,
					Title = displayName,
					Subject = v21.subject or v21.Subject,
					Description = v21.description or v21.Description,
					TooltipContent = v21.tooltipContent or v21.TooltipContent,
					LayoutOrder = v21.layoutOrder or v21.LayoutOrder,
					BackgroundTransparency = 1,
					Scale = 1.2
				})
			end
		end

		for k, v21 in getGroupedSkills(v8) do
			if not v11 then
				continue
			end

			local v22 = v[k]

			if not v22 then
				continue
			end

			local tooltipContent = {}

			for k2, v23 in v21 do
				if not v12[k2] then
					continue
				end

				local node = Skills.nodes[Enum2.SkillTreeNode[k2]]

				if not node then
					continue
				end

				local valuePerLevel = node.valuePerLevel(v23)
				local displayName = node.displayName or k2
				local displayText = node.displayText(valuePerLevel)

				tbl.insert(tooltipContent, { Text = `{displayName}: {displayText}` })
			end

			children[v22.name] = createElement(modifier, {
				key = v22.name,
				Name = v22.name,
				Type = v22.name,
				Icon = not v22.icon and 0 or v22.icon:match("(%d+)$"),
				Title = v22.name,
				Subject = `Active {v22.name} Skills`,
				Description = "",
				TooltipContent = tooltipContent,
				LayoutOrder = v22.layoutOrder,
				BackgroundTransparency = 1,
				Scale = 1.2
			})
		end

		return children
	end, {
		v5,
		v6,
		v7,
		v10,
		v6.VIPPlus,
		v6.LegacyVIP,
		v9,
		v11,
		v12,
		v18
	})

	if v4 or v13 and v14 then
		return nil
	end

	local v22 = {
		AnchorPoint = Vector2.new(0, 1),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 10, 1, -10),
		Size = udim
	}

	local v23 = {
		uIListLayout = createElement("UIListLayout", {
			Padding = UDim.new(0, -5),
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Bottom,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			Wraps = true
		}),
		content = 0,
		intermission = 0
	}
	local content

	if not v17 then
		content = React.createElement(React.Fragment, {}, v21)
	end

	v23.content = content
	local intermission

	if v17 then
		intermission = React.createElement(React.Fragment, nil, {
			addModifier = createElement(GlowIconButton, {
				Size = UDim2.fromOffset(100, 100),
				color = Color3.fromRGB(0, 0, 0),
				icon = 133222778627608,
				iconSize = UDim2.fromScale(0.5, 0.5),
				clicked = function()
					ViewController:setView("GameModifiers")
				end
			}, {
				tooltip = createElement(Tooltip, {
					key = "AddModifierTooltip",
					Name = "AddModifier",
					Header = "Add Modifier",
					Subject = "Vote for a modifier"
				})
			})
		})
	end

	v23.intermission = intermission
	return createElement("Frame", v22, v23)
end