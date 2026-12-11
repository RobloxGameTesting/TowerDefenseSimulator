local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local createElement = React.createElement

local function ModifierButton(props)
	local v, v2 = ReactFlow.useSpring({ target = 1, start = 1, damper = 0.6, speed = 28 })

	local backgroundColor, v3 = ReactFlow.useSpring({
		target = Color3.fromRGB(0, 0, 0),
		start = Color3.fromRGB(0, 0, 0),
		damper = 0.6,
		speed = 28
	})

	React.useEffect(function()
		if props.disabled then
			v3({ target = Color3.fromRGB(15, 15, 15) })
		else
			v3({
				target = props.selected and Color3.fromRGB(54, 54, 54) or Color3.fromRGB(15, 15, 15)
			})
		end
	end, { props.selected, props.disabled })

	return createElement("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(100, 100) }, {
		frame = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = backgroundColor,
			BackgroundTransparency = 0.3,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.9, 0.9)
		}, {
			UIScale = createElement("UIScale", {
				Scale = React.joinBindings({ v }):map(function(list)
					return list[1]
				end)
			}),
			uICorner = createElement("UICorner", { CornerRadius = UDim.new(0.05, 0) }),
			uIStroke = createElement("UIStroke", {
				Color = Color3.fromRGB(44, 44, 44),
				Thickness = 2
			}),
			icon = createElement("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Image = `rbxassetid://{props.icon or 0}`,
				ScaleType = Enum.ScaleType.Fit,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.8, 0.8),
				ImageTransparency = props.disabled and 0.5 or 0
			}),
			textButton = createElement("TextButton", {
				BackgroundTransparency = 1,
				FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json"),
				Size = UDim2.fromScale(1, 1),
				Text = "",
				TextColor3 = Color3.new(),
				TextSize = 14,
				[React.Event.Activated] = function()
					if props.disabled then
						return
					end

					props.onSelect()
				end,
				[React.Event.MouseButton1Down] = function()
					if props.disabled then
						return
					end

					v2({ target = 0.9 })
				end,
				[React.Event.MouseButton1Up] = function()
					if props.disabled then
						return
					end

					v2({ target = 1.1 })
				end,
				[React.Event.MouseLeave] = function()
					props.toolTip(nil)

					if not props.disabled then
						v2({ target = 1 })
					end
				end,
				[React.Event.MouseEnter] = function()
					props.toolTip(props)

					if not props.disabled then
						v2({ target = 1.1 })
					end
				end
			})
		})
	})
end

return React.memo(ModifierButton)