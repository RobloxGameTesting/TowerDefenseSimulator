local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local SandboxStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.SandboxStore)
local useCharmSelector = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmSelector)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

local createElement = React.createElement

return function(p)
	local v, v2 = useSpring(0, 1, 40, true)
	local v3, v4 = useSpring(0, 1, 40, true)

	local v5 = useCharmSelector(SandboxStore.getState, function(p2)
		return p2[p.id]
	end, { p.id })

	local joinBindings = React.joinBindings({ v, v3 })

	local v6 = useSound("HoverHotbar")
	local v7 = useSound("Click")

	return createElement("TextButton", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(24, 24, 24),
		TextColor3 = Color3.fromRGB(255, 255, 255),
		Text = v5 and "✓" or "",
		Font = Enum.Font.Gotham,
		TextSize = 24,
		Size = UDim2.fromOffset(100, 20),
		[React.Event.MouseEnter] = function()
			v6()
			v2(1)
		end,
		[React.Event.MouseLeave] = function()
			v6()
			v2(0)
		end,
		[React.Event.MouseButton1Down] = function()
			v4(1)
		end,
		[React.Event.MouseButton1Up] = function()
			v4(0)
		end,
		[React.Event.Activated] = function()
			v7()
			p.activate(not v5)
		end
	}, {
		scale = createElement("UIScale", {
			Scale = joinBindings:map(function(list)
				return 1 + list[1] * (1 - list[2]) * 0.1 - list[2] * 0.1
			end)
		}),
		aspectRatio = createElement("UIAspectRatioConstraint"),
		uICorner = createElement("UICorner"),
		uIGradient = createElement("UIGradient", {
			Rotation = 90,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.2, 0),
				NumberSequenceKeypoint.new(1, 0.2)
			})
		}),
		stroke = createElement("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = Color3.fromRGB(115, 116, 128),
			LineJoinMode = Enum.LineJoinMode.Round,
			Transparency = 0
		})
	})
end