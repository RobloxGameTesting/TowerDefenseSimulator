local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BattlepassItem = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.Battlepass.BattlepassItem)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local useMediaQuery = require(ReplicatedStorage.Client.Interfaces.Hooks.useMediaQuery)

local createElement = React.createElement

local function RewardIcon(p)
	local scale, v = ReactFlow.useSpring({ start = 0, target = 1, damper = 0.5, speed = 17 })

	local v2 = useMediaQuery("large") and 130 or 50

	React.useEffect(function()
		local thread = task.delay(p.index / 10, function()
			v({ target = 1 })
		end)

		return function()
			task.cancel(thread)
		end
	end, {})

	p.Position = UDim2.fromScale(0.5, 0.5)
	p.AnchorPoint = Vector2.new(0.5, 0.5)
	p.Size = UDim2.fromScale(1, 1)

	return createElement("Frame", { Size = UDim2.fromOffset(v2, v2), BackgroundTransparency = 1 }, {
		icon = createElement("Frame", {
			BackgroundColor3 = Color3.fromRGB(18, 18, 18),
			BackgroundTransparency = 0.1,
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(v2, v2)
		}, {
			UIScale = createElement("UIScale", { Scale = scale }),
			icon = createElement(BattlepassItem, p),
			uIStroke = createElement("UIStroke", {
				Color = Color3.new(1, 1, 1),
				Thickness = 2,
				Transparency = 0.8
			}),
			uICorner = createElement("UICorner", { CornerRadius = UDim.new(0.0409836, 0) }),
			uIAspectRatioConstraint = createElement("UIAspectRatioConstraint")
		})
	})
end

return React.memo(RewardIcon)