local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local useRefPropertyValue = require(ReplicatedStorage.Client.Interfaces.Hooks.useRefPropertyValue)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)
local useTween = require(ReplicatedStorage.Client.Interfaces.Hooks.useTween)
local useViewportSize = require(ReplicatedStorage.Client.Interfaces.Hooks.useViewportSize)

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement
local useEffect = React.useEffect

local color = Color3.fromRGB(0, 0, 0)

return function(p)
	local v = p.visible

	local v2, v3 = useSpring(v and 1 or 0, 1, 8, true)
	local v4 = useViewportSize(true)

	if not p.rootRef.current then
		v = false
	end

	local v5 = useRefPropertyValue(p.rootRef, "AbsolutePosition", Vector2.new())
	local v6 = useRefPropertyValue(p.rootRef, "AbsoluteSize", Vector2.new())

	local v7, v8 = useSpring(v5, 1, 8, true)
	local v9, v10 = useSpring(v6, 1, 8, true)

	local guiInset, v11 = GuiService:GetGuiInset()

	local v12 = guiInset + v11

	useEffect(function()
		v8(v5)
		v10(v6)
	end, { v5, v6 })

	local joinBindings = React.joinBindings({ v2, v4, v9 })

	local joinBindings2 = React.joinBindings({ v7, v9 })

	local mapped = v4:map(function(p2)
		return UDim2.fromOffset(p2.X * 1.5, p2.Y * 1.5)
	end)

	local v13, v14 = useTween(
		0,
		TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		nil,
		true
	)

	v14(1)

	useEffect(function()
		v3(v and 1 or 0)
	end, { v })

	return createElement("CanvasGroup", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		GroupTransparency = v2:map(function(p2)
			return 1 - p2 + 0.2
		end),
		Visible = v2:map(function(p2): boolean
			return p2 > 0.01
		end)
	}, {
		inputSink = createElement("Frame", {
			ZIndex = 0,
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.fromOffset(v6.X + v5.X + v12.X + 10, v6.Y + v5.Y + v12.Y + 10),
			Size = UDim2.fromOffset(v6.X + 20, v6.Y + 20)
		}, {
			top = createElement("Frame", {
				BackgroundColor3 = color,
				BorderSizePixel = 0,
				Position = UDim2.new(0.5, 0, 0, 8),
				Size = mapped,
				AnchorPoint = Vector2.new(0.5, 1),
				Active = true
			}),
			bottom = createElement("Frame", {
				BackgroundColor3 = color,
				BorderSizePixel = 0,
				Position = UDim2.new(0.5, 0, 1, -8),
				Size = mapped,
				AnchorPoint = Vector2.new(0.5, 0),
				Active = true
			}),
			left = createElement("Frame", {
				BackgroundColor3 = color,
				BorderSizePixel = 0,
				Position = UDim2.new(0, 8, 0.5, 0),
				Size = mapped,
				AnchorPoint = Vector2.new(1, 0.5),
				Active = true
			}),
			right = createElement("Frame", {
				BackgroundColor3 = color,
				BorderSizePixel = 0,
				Position = UDim2.new(1, -8, 0.5, 0),
				Size = mapped,
				AnchorPoint = Vector2.new(0, 0.5),
				Active = true
			})
		}),
		overlay = createElement("Frame", {
			ZIndex = 1,
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = joinBindings2:map(function(list)
				local item = list[1]
				local v15 = list[2] * 0.5

				return UDim2.fromOffset(item.X + v15.X + v12.X, item.Y + v15.Y + v12.Y)
			end),
			Size = joinBindings:map(function(list)
				local item = list[1]
				local item2 = list[2]
				local item3 = list[3]

				local v15 = math.max(item3.X, item3.Y) + 20
				local v16 = math.max(item2.X, item2.Y)

				return UDim2.fromOffset(v16, v16):Lerp(UDim2.fromOffset(v15, v15), item)
			end)
		}, {
			cover = createElement("ImageLabel", {
				ImageColor3 = color,
				BackgroundTransparency = 1,
				Image = "rbxassetid://16360469806",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1, 1)
			}),
			clickbait = createElement("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, -5, 1, -5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				ZIndex = 2
			}, {
				UICorner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
				stroke = createElement("UIStroke", {
					Color = v13:map(function(p2)
						return Color3.fromRGB(80, 255, 124):Lerp(Color3.fromRGB(91, 221, 36), p2)
					end),
					Thickness = v13:map(function(p2)
						return 5 + p2 * 5
					end)
				})
			})
		})
	})
end