local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local parent = script.Parent

local React = require(Shared.UI.React)

local StatsPanel = require(parent.StatsPanel)

local createElement = React.createElement

return function(props)
	return createElement(StatsPanel, {
		Size = props.Size,
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		LayoutOrder = props.LayoutOrder,
		Stats = props.Stats,
		Transparency = props.Transparency,
		Visible = props.Visible,
		ShowTooltips = true,
		TooltipsEnabled = props.TooltipsEnabled,
		TooltipName = props.TooltipName or "DPSPanel",
		Title = "DPS",
		TitleHeight = 24,
		TitleTextSize = UDim2.fromScale(0.9, 0.8),
		ShowUnderline = false
	})
end