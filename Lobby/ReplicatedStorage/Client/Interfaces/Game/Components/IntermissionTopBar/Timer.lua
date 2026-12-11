local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement
local useState = React.useState
local useBinding = React.useBinding
local useEffect = React.useEffect
local joinBindings = React.joinBindings

local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local useBindings = ReactFlow.useBindings
local useFlashingColor = require(ReplicatedStorage.Client.Interfaces.Hooks.useFlashingColor)
local useTween = require(ReplicatedStorage.Client.Interfaces.Hooks.useTween)

local tweenInfo = TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
local tweenInfo2 = TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)

return function(p)
	local v, v2 = useTween(UDim2.new(0.5, 0, 1, -5), tweenInfo2, nil, true)

	local v3, v4 = useBinding(0)

	local textColor, v5 = useFlashingColor(Color3.new(1, 1, 1), Color3.new(1, 0, 0), tweenInfo)

	useBindings(function(p2)
		if v3:getValue() ~= p2 and p2 then
			v4(p2)

			if p2 > 5940 then
				v5(true)
			elseif p2 <= 10 then
				v5(true)
				v2(UDim2.new(0.5, 0, 1, 0), true)
			else
				v5(false)
			end
		end
	end, { p.TimeLeft }, {})

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		BackgroundColor3 = Color3.fromRGB(22, 22, 22),
		BackgroundTransparency = 1,
		Position = joinBindings({ p.TimeLeft, v }):map(function(list)
			if list[1] and list[1] <= 10 then
				return list[2]
			end

			return (UDim2.fromScale(0.5, 1))
		end),
		Size = UDim2.fromOffset(100, 60)
	}, {
		timerTitle = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0),
			Size = UDim2.fromOffset(60, 20),
			ZIndex = 2
		}, {
			icon = createElement("ImageLabel", {
				Image = "rbxassetid://5577896365",
				ScaleType = Enum.ScaleType.Fit,
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0, 0.5),
				Size = UDim2.fromOffset(24, 24)
			}),
			title = createElement("TextLabel", {
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Heavy,
					Enum.FontStyle.Normal
				),
				Text = "Time Left:",
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextSize = 20,
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(0, 20)
			}, {
				stroke = createElement("UIStroke", { Thickness = 2, Transparency = 0.5 }),
				padding = createElement("UIPadding", { PaddingLeft = UDim.new(0, 26) })
			})
		}),
		time = createElement("TextLabel", {
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Heavy,
				Enum.FontStyle.Normal
			),
			LineHeight = 1.1,
			Text = p.TimeLeftConverted,
			TextColor3 = textColor,
			TextScaled = true,
			TextSize = 36,
			TextWrapped = true,
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.new(0.5, 0, 0, 20),
			Size = UDim2.new(8, 0, 0, 40),
			ZIndex = 2
		}, {
			stroke = createElement("UIStroke", { Thickness = 2.5, Transparency = 0.5 }),
			gradient = createElement("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
					ColorSequenceKeypoint.new(0.6, Color3.fromRGB(255, 255, 255)),
					ColorSequenceKeypoint.new(0.601, Color3.fromRGB(235, 235, 235)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(235, 235, 235))
				}),
				Rotation = 90
			})
		})
	})
end