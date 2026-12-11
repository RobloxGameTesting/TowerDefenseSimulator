local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement

local Objective = require(script.Objective)

return function(props)
	local children = {}

	for _, v in props.Objectives or {} do
		table.insert(children, createElement(Objective, {
			GoalDescription = not (v.Progress < 1) and "Claim your reward in the lobby!" or v.GoalDescription,
			GoalDescriptionTextSize = v.GoalDescriptionTextSize,
			Title = v.Title,
			Progress = v.Progress,
			LayoutOrder = v.LayoutOrder,
			ObjectiveColor = v.ObjectiveColor
		}))
	end

	return createElement("Frame", {
		AnchorPoint = props.AnchorPoint or Vector2.xAxis,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		Size = props.Size,
		Position = props.Position or UDim2.new(1, -32, 0, 16),
		AutomaticSize = Enum.AutomaticSize.Y,
		[React.Change.AbsoluteSize] = function(p)
			if props.SetWindowSize then
				props.SetWindowSize(p.AbsoluteSize)
			end
		end
	}, {
		title = createElement(
			"Frame",
			{
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(0, 30)
			},
			{
				title = createElement("TextLabel", {
					FontFace = Font.new(
						"rbxasset://fonts/families/SourceSansPro.json",
						Enum.FontWeight.Bold,
						Enum.FontStyle.Normal
					),
					Text = props.Title or "Quests",
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextSize = 30,
					AnchorPoint = Vector2.new(0, 0.5),
					AutomaticSize = Enum.AutomaticSize.X,
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1,
					Position = UDim2.fromScale(0, 0.5),
					Size = UDim2.fromOffset(0, 40)
				}, {
					stroke = createElement("UIStroke", { Thickness = 2, Transparency = 0.5 }),
					padding = createElement("UIPadding", {
						PaddingLeft = UDim.new(0, 30),
						PaddingRight = UDim.new(0, 30)
					})
				}),
				banner = createElement("Frame", {
					AnchorPoint = Vector2.new(0, 0.5),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 0.4,
					BorderColor3 = Color3.fromRGB(27, 42, 53),
					BorderSizePixel = 0,
					Position = UDim2.fromScale(0, 0.5),
					Size = UDim2.new(1, 0, 0, 25),
					ZIndex = 0
				}, {
					gradient = createElement("UIGradient", {
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 1),
							NumberSequenceKeypoint.new(0.05, 0.5),
							NumberSequenceKeypoint.new(0.2, 0.2),
							NumberSequenceKeypoint.new(0.8, 0.2),
							NumberSequenceKeypoint.new(0.95, 0.5),
							NumberSequenceKeypoint.new(1, 1)
						})
					})
				})
			}
		),
		scale = createElement("UIScale", {
			Scale = props.Scale or 1
		}),
		listLayout = createElement("UIListLayout", {
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 18)
		}),
		React.createElement(React.Fragment, {}, children)
	})
end