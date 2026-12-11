local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)
local Loader = require(ReplicatedStorage.Client.Interfaces.Components.Loader)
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

return (memo(function(props)
	local _status = props.status
	local counter = props.counter

	local loading = props.loading == true

	local size, v = ReactFlow.useTween({
		start = UDim2.fromScale(0.1, 0.1),
		target = UDim2.fromScale(0.5, 0.5),
		info = TweenInfo.new(1.2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
	})

	local scale, v2 = ReactFlow.useTween({
		start = 6,
		target = 3,
		info = TweenInfo.new(0.8, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
	})

	React.useEffect(function()
		v({ start = UDim2.fromScale(0.1, 0.1), target = UDim2.fromScale(0.5, 0.5) })

		v2({ start = 6, target = 3 })
	end, { loading, counter })

	return createElement("Frame", {
		AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = props.Position or UDim2.fromScale(0.5, 0.5),
		Size = props.Size or UDim2.fromScale(1, 1)
	}, {
		glow = createElement(ImageLabel, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Image = "rbxassetid://11999950713",
			ImageTransparency = 0.19,
			Position = props.glowPosition or UDim2.fromScale(0.5, 0.5),
			Size = size
		}, {
			uIAspectRatioConstraint1 = createElement("UIAspectRatioConstraint")
		}),
		status = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Position = UDim2.fromScale(0.5, 0.15),
			Size = UDim2.fromScale(0.4, 0.1),
			Text = props.status or "Waiting for Players...",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextSize = 27,
			TextWrapped = true,
			TextYAlignment = Enum.TextYAlignment.Top,
			ZIndex = 2
		}, {
			uIAspectRatioConstraint2 = createElement("UIAspectRatioConstraint", { AspectRatio = 8 }),
			uIStroke1 = createElement("UIStroke", { Thickness = 4, Transparency = 0.6 })
		}),
		timer = not loading and createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.2, 0.2),
			Text = props.counter,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 100,
			TextWrapped = true,
			ZIndex = 2
		}, {
			uIStroke = createElement("UIStroke"),
			uIScale = createElement("UIScale", { Scale = scale }),
			uIAspectRatioConstraint = createElement("UIAspectRatioConstraint")
		}),
		loader = loading and createElement(Loader, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.4, 0.4),
			BackgroundTransparency = 1,
			ZIndex = 3
		})
	})
end))