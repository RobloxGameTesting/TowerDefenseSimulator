local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local HealthTooltip = require(ReplicatedStorage.Client.Interfaces.Game.Components.HealthTooltip)
local TowerTooltip = require(ReplicatedStorage.Client.Interfaces.Game.Components.TowerTooltip)

local Icons = require(ReplicatedStorage.Client.Interfaces.Icons)

local CrosshairStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.CrosshairStore)
local React = require(ReplicatedStorage.Shared.UI.React)
local TooltipStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.TooltipStore)
local useCharmBinding = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmBinding)
local useCharmSelector = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmSelector)
local createElement = React.createElement

local v = {
	Fire = "Burn",
	HealthRegen = "Health Regen",
	MoltenCorpse = "Corpse",
	Ignore = "No Target",
	HiddenExposed = "Exposed"
}

UserInputService.MouseIconEnabled = true

return function(_)
	local v2 = useCharmSelector(CrosshairStore.getState, function(p)
		return p.enabled
	end)

	local v3 = useCharmSelector(TooltipStore.getState, function(p)
		return p.tooltipType or "None"
	end)

	local v4 = useCharmSelector(TooltipStore.getState, function(p)
		return p.tooltipValue or {}
	end)

	local position = useCharmBinding(TooltipStore.getPosition)

	if v2 and v3 ~= "Health" then
		return nil
	end

	local tooltip = nil

	if v3 == "Health" then
		local detections = v4.Detections or {}
		local extras = {}

		for icon, value in v4.Stats or {} do
			if type(value) == "table" then
				icon = value.Icon or icon
				value = value.Value
			end

			if type(value) ~= "number" or value ~= 0 then
				tbl.insert(extras, {
					Icon = Icons[icon] or 0,
					Text = value
				})
			end
		end

		for k, detection in detections do
			if detection == false then
				continue
			end

			local v5 = k:match("^(.+)Immune$")

			if v5 then
				v5 = "No " .. (v[v5] or v5)
			elseif v[k] then
				v5 = v[k]
			end

			tbl.insert(extras, {
				Icon = Icons[k] or 0,
				Text = v5 or k
			})
		end

		tooltip = createElement(HealthTooltip, {
			Name = v4.Name,
			Health = v4.Health,
			MaxHealth = v4.MaxHealth,
			Shield = v4.Shield,
			TimeLeft = v4.TimeLeft,
			MaxTimeLeft = v4.MaxTimeLeft,
			NoHealth = v4.NoHealth,
			Extras = extras
		})
	elseif v3 == "Tower" then
		tooltip = createElement(TowerTooltip, {
			Name = v4.Name,
			Owner = v4.Owner,
			Level = v4.Level,
			Model = v4.Model,
			MaxAmmo = v4.MaxAmmo,
			Ammo = v4.Ammo
		})
	end

	UserInputService.MouseIcon = v3 == "None" and "" or "rbxasset://textures/Cursors/KeyboardMouse/ArrowCursor.png"

	return createElement(
		"Frame",
		{
			Size = UDim2.fromScale(1, 1),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = position,
			BackgroundTransparency = 1
		},
		{ tooltip = tooltip }
	)
end