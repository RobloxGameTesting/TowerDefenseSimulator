local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local TextMarquee = require(ReplicatedStorage.Client.Interfaces.Universal.Components.TextMarquee)

local createElement = React.createElement

local function RewardGameStat(props)
	local v, v2 = ReactFlow.useSpring({ target = 0, start = -2, damper = 0.7, speed = 20 })

	React.useEffect(function()
		local thread = task.spawn(function()
			task.wait(props.index * 0.045)
			v2({ start = -1, target = 0 })
		end)

		return function()
			task.cancel(thread)
		end
	end, { props.visible })

	return createElement(
		"Frame",
		{ BackgroundTransparency = 1, Size = UDim2.fromScale(0.9, 0.064), ClipsDescendants = true },
		{
			textLabel = createElement("TextLabel", {
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundTransparency = 1,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Bold,
					Enum.FontStyle.Normal
				),
				Position = v:map(function(p)
					return UDim2.fromScale(4.66778e-8 + p / 2, 0.5)
				end),
				Size = UDim2.fromScale(1, 1),
				Text = props.leftText or "N/A",
				TextColor3 = Color3.new(1, 1, 1),
				TextScaled = true,
				TextXAlignment = Enum.TextXAlignment.Left
			}),
			textLabel2 = createElement(TextMarquee, {
				AnchorPoint = Vector2.new(1, 0.5),
				BackgroundTransparency = 1,
				alwaysMarquee = true,
				padding = UDim.new(0, 3),
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Bold,
					Enum.FontStyle.Normal
				),
				Position = v:map(function(p)
					return UDim2.fromScale(1 - p / 2, 0.5)
				end),
				Size = UDim2.fromScale(0.5, 1),
				Text = props.rightText or "N/A",
				TextColor3 = Color3.new(1, 1, 1),
				TextScaled = true,
				TextXAlignment = Enum.TextXAlignment.Right
			})
		}
	)
end

return React.memo(RewardGameStat)