local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)
require(ReplicatedStorage.Client.Interfaces.Components.Loader)
require(script.Parent.PVPTeamDevision)
require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)

local createElement = React.createElement
local useBinding = React.useBinding
local useEffect = React.useEffect
local memo = React.memo

local Tween = ReactFlow.Tween
local useGroupAnimation = ReactFlow.useGroupAnimation
local useSequenceAnimation = ReactFlow.useSequenceAnimation
local useTween = ReactFlow.useTween

local v = memo(function(props)
	local player = props.player or Players.LocalPlayer
	local formatted = `rbxthumb://type=AvatarHeadShot&id={player.UserId}&w=420&h=420`

	return createElement(ImageLabel, {
		AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Image = formatted,
		ImageColor3 = Color3.fromRGB(0, 0, 0),
		Position = props.Position or UDim2.fromScale(0.5, 0.5),
		Size = props.Size or UDim2.fromScale(0.8, 0.8)
	}, {
		uIAspectRatioConstraint = createElement("UIAspectRatioConstraint"),
		imageLabel = createElement("ImageLabel", {
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Image = formatted,
			Position = UDim2.fromScale(-0.05, 0),
			Size = UDim2.fromScale(1, 1)
		}, {
			frame = createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Position = UDim2.new(0.5, -5, 1, 0),
				Size = UDim2.new(1, 10, 0.13, 0)
			}, {
				uIListLayout = createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					Padding = UDim.new(0, 10),
					SortOrder = Enum.SortOrder.LayoutOrder
				}),
				imageLabel1 = createElement("ImageLabel", {
					BackgroundColor3 = Color3.fromRGB(80, 80, 80),
					BorderColor3 = Color3.fromRGB(0, 0, 0),
					BorderSizePixel = 0,
					Image = formatted,
					ScaleType = Enum.ScaleType.Crop,
					Size = UDim2.fromScale(1, 1),
					SizeConstraint = Enum.SizeConstraint.RelativeYY
				}, {
					uICorner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
					uIStroke = createElement("UIStroke", {
						Color = Color3.fromRGB(13, 13, 13),
						Thickness = 3
					})
				}),
				imageLabel2 = createElement("ImageLabel", {
					BackgroundColor3 = Color3.fromRGB(80, 80, 80),
					BorderColor3 = Color3.fromRGB(0, 0, 0),
					BorderSizePixel = 0,
					Image = formatted,
					ScaleType = Enum.ScaleType.Crop,
					Size = UDim2.fromScale(1, 1),
					SizeConstraint = Enum.SizeConstraint.RelativeYY
				}, {
					uICorner1 = createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
					uIStroke1 = createElement("UIStroke", {
						Color = Color3.fromRGB(13, 13, 13),
						Thickness = 3
					})
				}),
				imageLabel3 = createElement("ImageLabel", {
					BackgroundColor3 = Color3.fromRGB(80, 80, 80),
					BorderColor3 = Color3.fromRGB(0, 0, 0),
					BorderSizePixel = 0,
					Image = formatted,
					ScaleType = Enum.ScaleType.Crop,
					Size = UDim2.fromScale(1, 1),
					SizeConstraint = Enum.SizeConstraint.RelativeYY
				}, {
					uICorner2 = createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
					uIStroke2 = createElement("UIStroke", {
						Color = Color3.fromRGB(13, 13, 13),
						Thickness = 3
					})
				}),
				imageLabel4 = createElement("ImageLabel", {
					BackgroundColor3 = Color3.fromRGB(80, 80, 80),
					BorderColor3 = Color3.fromRGB(0, 0, 0),
					BorderSizePixel = 0,
					Image = formatted,
					ScaleType = Enum.ScaleType.Crop,
					Size = UDim2.fromScale(1, 1),
					SizeConstraint = Enum.SizeConstraint.RelativeYY
				}, {
					uICorner3 = createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
					uIStroke3 = createElement("UIStroke", {
						Color = Color3.fromRGB(13, 13, 13),
						Thickness = 3
					})
				})
			})
		}),
		textLabel = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Position = UDim2.fromScale(0.5, 0),
			Size = UDim2.fromScale(1, 0.12),
			Text = `@{player.Name}`,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextSize = 14,
			TextWrapped = true
		}, {
			uIStroke4 = createElement("UIStroke", { Thickness = 2, Transparency = 0.5 })
		}),
		uISizeConstraint = createElement("UISizeConstraint", { MaxSize = Vector2.new(240, 240) })
	})
end)

local v2 = memo(function(_)
	return createElement("Frame", {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		LayoutOrder = 1,
		Size = UDim2.fromScale(0, 1)
	}, {
		uIFlexItem = createElement("UIFlexItem", { FlexMode = Enum.UIFlexMode.Grow }),
		imageLabel = createElement(v, { Position = UDim2.fromScale(0.5, 0) }),
		imageLabel6 = createElement(v, { Position = UDim2.fromScale(0.5, 0.5) })
	})
end)

local v3 = memo(function(_)
	return createElement("Frame", {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		LayoutOrder = 3,
		Size = UDim2.fromScale(0, 1)
	}, {
		uIFlexItem = createElement("UIFlexItem", { FlexMode = Enum.UIFlexMode.Grow }),
		imageLabel = createElement(v, { Position = UDim2.fromScale(0.5, 0) }),
		imageLabel6 = createElement(v, { Position = UDim2.fromScale(0.5, 0.5) })
	})
end)

return (memo(function(_)
	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 1),
		Size = UDim2.new(1, 0, 0.75, 5)
	}, {
		uIListLayout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder
		}),
		leftPlayers = createElement(v2, {}),
		rightPlayers = createElement(v3, {})
	})
end))