local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

return function(props)
	local progressBarColor = props.ProgressBarColor or Color3.fromRGB(255, 255, 255)

	local v = {
		AnchorPoint = props.AnchorPoint,
		BackgroundColor3 = progressBarColor,
		Position = props.Position or UDim2.fromOffset(0, 26),
		Size = props.Size or UDim2.new(1, 0, 0, 10),
		LayoutOrder = props.LayoutOrder
	}

	local element = createElement("UIStroke", { Color = progressBarColor })
	local colorSequence

	if props.Value >= 0.999 then
		colorSequence = ColorSequence.new(progressBarColor)
	elseif props.Value <= 0 then
		colorSequence = ColorSequence.new(Color3.fromRGB(0, 0, 0))
	else
		colorSequence = ColorSequence.new({
			ColorSequenceKeypoint.new(0, progressBarColor),
			ColorSequenceKeypoint.new(props.Value, progressBarColor),
			ColorSequenceKeypoint.new(props.Value + 0.001, Color3.fromRGB(0, 0, 0)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0))
		})
	end

	local numberSequence

	if props.Value >= 0.999 then
		numberSequence = NumberSequence.new(0)
	elseif props.Value <= 0 then
		numberSequence = NumberSequence.new(1)
	else
		numberSequence = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.2),
			NumberSequenceKeypoint.new(props.Value, 0.2),
			NumberSequenceKeypoint.new(props.Value + 0.001, 0.5),
			NumberSequenceKeypoint.new(1, 0.5)
		})
	end

	return createElement("Frame", v, {
		element,
		createElement("UIGradient", { Color = colorSequence, Transparency = numberSequence })
	})
end