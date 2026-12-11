local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Comma = require(ReplicatedStorage.Shared.UI.Comma)
local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)
local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement
local memo = React.memo

local v = memo(function(p)
	return createElement("Frame", {
		BackgroundColor3 = Color3.fromRGB(195, 24, 24),
		BackgroundTransparency = 0.45,
		Position = UDim2.fromScale(0.623333, 0),
		Size = UDim2.fromScale(0.378, 1),
		ZIndex = 0
	}, {
		uIGradient = createElement("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.424419, 1),
				NumberSequenceKeypoint.new(0.588795, 0.7875),
				NumberSequenceKeypoint.new(0.70666, 0.6625),
				NumberSequenceKeypoint.new(1, 0.3)
			})
		}),
		uICorner = createElement("UICorner", { CornerRadius = UDim.new(0.0666667, 0) }),
		rankIcon = createElement(ImageLabel, {
			BackgroundTransparency = 1,
			Image = `rbxassetid://{p.rankIcon or 79552995243967}`,
			Position = UDim2.fromScale(0.6, 0),
			ScaleType = Enum.ScaleType.Fit,
			Size = UDim2.new(0.35, 9, 0.63, 0)
		})
	})
end)

local v2 = memo(function(props)
	return createElement("Frame", {
		BackgroundTransparency = 1,
		Size = props.size or UDim2.fromScale(0.5, 0.8),
		LayoutOrder = props.layoutOrder
	}, {
		list = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalFlex = Enum.UIFlexAlignment.Fill,
			Padding = UDim.new(0.06, 0),
			SortOrder = Enum.SortOrder.LayoutOrder
		}),
		name = createElement("TextLabel", {
			BackgroundTransparency = 1,
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Size = UDim2.fromScale(0.5, 1),
			Text = props.name,
			TextColor3 = Color3.new(1, 1, 1),
			TextScaled = true,
			TextXAlignment = Enum.TextXAlignment.Right,
			LayoutOrder = 1
		}),
		value = createElement("TextLabel", {
			BackgroundTransparency = 1,
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Position = UDim2.fromScale(0.5, 0),
			Size = UDim2.fromScale(0.5, 1),
			Text = props.value,
			TextColor3 = Color3.new(1, 1, 1),
			TextScaled = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			LayoutOrder = 2
		})
	})
end)

local v3 = memo(function(p)
	return createElement(
		"Frame",
		{
			AnchorPoint = Vector2.new(0.5, 1),
			BackgroundColor3 = Color3.fromRGB(26, 26, 26),
			Position = UDim2.fromScale(0.5, 1.05),
			Size = UDim2.fromScale(1, 0.333)
		},
		{
			corner = createElement("UICorner", { CornerRadius = UDim.new(0.2, 0) }),
			stroke = createElement("UIStroke", { Thickness = 2, Transparency = 0.75 }),
			list = createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalFlex = Enum.UIFlexAlignment.Fill,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center
			})
		},
		p.children or {}
	)
end)

return memo(function(props)
	return createElement("Frame", {
		BackgroundColor3 = Color3.fromRGB(38, 38, 38),
		AnchorPoint = props.anchorPoint or Vector2.new(0.5, 0.5),
		Position = props.position or UDim2.fromScale(0.65, 0.5),
		Size = props.size or UDim2.fromScale(0.857143, 0.75)
	}, {
		stroke = createElement("UIStroke", {
			Color = Color3.fromRGB(163, 163, 163),
			Thickness = 2,
			Transparency = 0.8
		}),
		corner = createElement("UICorner", { CornerRadius = UDim.new(0.0667, 0) }),
		stats = createElement(v3, {}, {
			wins = createElement(v2, {
				name = "Wins",
				value = Comma(props.wins or 0),
				layoutOrder = 0
			}),
			losses = createElement(v2, {
				name = "Losses",
				value = Comma(props.losses or 0),
				layoutOrder = 1
			})
		}),
		rank = createElement(v, { rankIcon = props.rankIcon }),
		blur = createElement("ImageLabel", {
			BackgroundTransparency = 1,
			Image = "rbxassetid://96286062923748",
			ImageColor3 = Color3.fromRGB(163, 163, 163),
			Size = UDim2.fromScale(1, 1),
			ZIndex = 0
		}),
		playerBackground = createElement("ImageLabel", {
			BackgroundTransparency = 1,
			Image = "rbxassetid://82300031097737",
			ImageColor3 = Color3.fromRGB(131, 131, 131),
			Position = UDim2.fromOffset(-2, -2),
			Size = UDim2.fromScale(0.228, 1.04),
			ZIndex = 0
		}),
		playerHeadshot = createElement(ImageLabel, {
			BackgroundTransparency = 1,
			Image = `rbxthumb://type=AvatarHeadShot&id={props.userId or 19004289}&w=352&h=352`,
			Position = UDim2.fromScale(0.01, -0.06),
			Size = UDim2.fromScale(0.19, 0.19),
			SizeConstraint = Enum.SizeConstraint.RelativeXX,
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 0
		}),
		displayName = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundTransparency = 1,
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Heavy,
				Enum.FontStyle.Normal
			),
			Position = UDim2.fromScale(0.23, 0.2),
			Size = UDim2.fromScale(0.74, 0.24),
			Text = props.displayName or props.userName or "Player",
			TextColor3 = Color3.new(1, 1, 1),
			TextSize = 18,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left
		}, {
			stroke = createElement("UIStroke", { Thickness = 2 })
		}),
		userName = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundTransparency = 1,
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Medium,
				Enum.FontStyle.Normal
			),
			Position = UDim2.fromScale(0.23, 0.45),
			Size = UDim2.fromScale(0.6, 0.18),
			Text = `@{props.userName or "Player"}`,
			TextColor3 = Color3.new(1, 1, 1),
			TextSize = 14,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left
		}, {
			stroke = createElement("UIStroke", { Thickness = 2 })
		})
	})
end)