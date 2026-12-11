local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Prompts = require(ReplicatedStorage.Shared.UI.Components.Prompts)
local React = require(ReplicatedStorage.Shared.UI.React)

local RangeRing = require(ReplicatedStorage.Client.Interfaces.Game.Components.RangeRing)
local LowQualityRangeRing = require(script.Parent.LowQualityRangeRing)

local createElement = React.createElement

return (React.memo(function(props)
	local zIndex = props.ZIndex or Prompts.zIndex or 1

	if props.isLowQuality then
		return createElement(LowQualityRangeRing, {
			BaseRadius = props.BaseRadius,
			Color = props.Color,
			DisableFill = props.DisableFill,
			FillTransparency = props.FillTransparency,
			LineTransparency = props.LineTransparency,
			Radius = props.Radius,
			ZIndex = zIndex
		})
	end

	return createElement(RangeRing, {
		Radius = props.Radius,
		Color = props.Color,
		DisableFill = props.DisableFill,
		FillTransparency = props.FillTransparency,
		LineOffset = props.LineOffset,
		LineSize = props.LineSize,
		LineTransparency = props.LineTransparency,
		Offset = Vector3.new(0, 0.01 * zIndex, 0),
		ParentRef = props.ParentRef
	})
end))