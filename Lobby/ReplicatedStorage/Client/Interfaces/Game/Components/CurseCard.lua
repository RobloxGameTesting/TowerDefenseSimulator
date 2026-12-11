local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local PlayerVote = require(script.Parent.PlayerVote)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)

local createElement = React.createElement
local memo = React.memo

local v = {
	{ color = Color3.fromRGB(255, 42, 46) },
	{ color = Color3.fromRGB(153, 214, 68) },
	{ color = Color3.fromRGB(0, 255, 255) }
}

local useEffect = React.useEffect

local function CurseCard(props)
	local color = v[props.index].color

	local udim = UDim2.fromScale(props.index / 3 + -0.156194, 0.5)

	local rotation, v2 = React.useBinding(0)
	local v3, v4 = React.useBinding(udim)

	local textSize, v5 = React.useBinding(1)

	local children = {}

	for _, userId in props.votedFor do
		children[userId] = createElement(PlayerVote, { userId = userId })
	end

	local imageTransparency, v6 = ReactFlow.useSpring({
		start = 1,
		target = 1,
		speed = 15,
		damper = 0.6
	})

	local imageTransparency2, v7 = ReactFlow.useSpring({
		start = 1,
		target = 1,
		speed = 15,
		damper = 0.6
	})

	local v8, v9 = ReactFlow.useSpring({ start = 1, target = 1, speed = 15, damper = 0.6 })

	local v10, v11 = ReactFlow.useSpring({ start = 0, target = 0, speed = 25, damper = 0.6 })

	local v12, v13 = ReactFlow.useSpring({ start = 0, target = 0, speed = 15, damper = 0.4 })

	local v14, v15 = ReactFlow.useSpring({ start = 1.5, target = 0, speed = 12, damper = 0.5 })

	local v16 = useSound("CurseUIHover")
	local v17 = useSound("CurseUIClick")

	local v18 = props.selected == props.title

	useEffect(function()
		local v19 = Maid.new()

		if props.enabled then
			v19:Mark(task.delay(props.index / 20, function()
				v15({ target = 0 })

				v13({ target = 0 })
			end))
		else
			v15({ target = 1.5 })

			v13({ target = -1 })
		end

		return function()
			v19:Sweep()
		end
	end, { props.enabled })

	useEffect(function()
		if v18 then
			v16()
		end
	end, { v18 })

	useEffect(function()
		if props.clickedOn == props.title then
			v17()
		end
	end, { props.clickedOn })

	useEffect(function()
		v6({
			target = v18 and 0 or 1
		})

		if props.selected == "" then
			v9({ target = 0.93 })

			v7({ target = 1 })

			if props.clickedOn ~= "" then
				v7({
					target = props.clickedOn == props.title and 1 or 0.5
				})
			end

			if props.clickedOn == props.title then
				v9({ target = 1.05 })

				v6({ target = 0 })
			end
		else
			v9({
				target = v18 and 1.1 or 0.8
			})

			v7({
				target = v18 and 1 or 0.5
			})
		end
	end, { props.selected, v18, props.clickedOn })

	useEffect(function()
		local v19 = 1

		local heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
			if v18 then
				v19 = math.lerp(v19, 0.1, dt)
			else
				v19 = math.lerp(v19, 1, dt)
			end

			v5(workspace.CurrentCamera.ViewportSize.Y / 50)

			local v20 = math.sin(tick() * 2 + props.index) * 0.02
			local udim2 = UDim2.fromScale(udim.X.Scale, v20 * v19 + 0.5)
			v2(math.cos(tick() * 2 + props.index) * 2 * v19)
			v4(udim2)
		end)

		return function()
			heartbeatConnection:Disconnect()
			heartbeatConnection = nil
		end
	end, { props.index, v18 })

	local children2 = {}

	for k, modifier in props.modifiers do
		children2[k] = createElement("TextLabel", {
			AutomaticSize = Enum.AutomaticSize.XY,
			BackgroundTransparency = 1,
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.SemiBold,
				Enum.FontStyle.Normal
			),
			RichText = true,
			Text = modifier,
			TextColor3 = Color3.new(1, 1, 1),
			TextSize = textSize,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left
		}, {
			uIStroke = createElement("UIStroke", { Thickness = 2, Transparency = 0.71 })
		})
	end

	return createElement("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(0.312388, 1),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = React.joinBindings({ v3, v14 }):map(function(list)
			return list[1] + UDim2.fromScale(0, list[2])
		end),
		Rotation = rotation
	}, {
		votes = createElement(React.Fragment, nil, children),
		UIScale = createElement("UIScale", {
			Scale = React.joinBindings({ v8, v10, v12 }):map(function(list)
				return list[1] + list[2] + list[3]
			end)
		}),
		button = createElement("TextButton", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			AutoButtonColor = false,
			[React.Event.MouseEnter] = function()
				props.onHover()
			end,
			[React.Event.MouseLeave] = function()
				v11({ target = 0 })

				props.onUnhover()
			end,
			[React.Event.MouseButton1Down] = function()
				v11({ target = -0.3 })
			end,
			[React.Event.MouseButton1Up] = function()
				v11({ target = 0 })
			end,
			[React.Event.Activated] = function()
				props.selectCurse(props.title)
			end,
			Text = ""
		}),
		backing = createElement(
			"ImageLabel",
			{
				BackgroundTransparency = 1,
				Image = "rbxassetid://122955988788088",
				Size = UDim2.fromScale(1, 1),
				ZIndex = -2
			},
			{
				gradiant = createElement("ImageLabel", {
					BackgroundTransparency = 1,
					Image = "rbxassetid://105843825030665",
					ImageColor3 = color,
					Position = UDim2.fromScale(0.0402299, 0.0205128),
					Size = UDim2.fromScale(0.922414, 0.929915),
					ZIndex = -1
				}),
				imageLabel = createElement("ImageLabel", {
					BackgroundTransparency = 1,
					Image = "rbxassetid://121295436435723",
					Position = UDim2.fromScale(0.0402299, 0.397686),
					Size = UDim2.fromScale(0.922414, 0.553846)
				})
			}
		),
		cardName = createElement("TextLabel", {
			BackgroundTransparency = 1,
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Heavy,
				Enum.FontStyle.Normal
			),
			Position = UDim2.fromScale(-0.212644, 0.034188),
			Size = UDim2.fromScale(1.42715, 0.0666667),
			Text = props.title,
			TextColor3 = Color3.new(1, 1, 1),
			TextScaled = true
		}),
		veryGlow = createElement("ImageLabel", {
			BackgroundTransparency = 1,
			Image = "rbxassetid://122817672965182",
			ImageColor3 = color,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1.8, 1.5),
			ZIndex = -2,
			ImageTransparency = props.clickedOn == props.title and 0 or 1
		}),
		glow = createElement("ImageLabel", {
			BackgroundTransparency = 1,
			Image = "rbxassetid://133001133840826",
			ImageColor3 = color,
			Position = UDim2.fromScale(-0.0497233, -0.0324863),
			Size = UDim2.fromScale(1.0977, 1.06667),
			ZIndex = -1,
			ImageTransparency = imageTransparency
		}),
		curseIcon = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = props.icon,
			Position = UDim2.fromScale(0.5, 0.372688),
			ScaleType = Enum.ScaleType.Fit,
			Size = UDim2.fromScale(0.76, 0.491862)
		}),
		modifiers = createElement(
			"Frame",
			{
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.100575, 0.649573),
				Size = UDim2.fromScale(0.826238, 0.299107)
			},
			{
				uIListLayout = createElement("UIListLayout", {
					Padding = UDim.new(0, 5),
					SortOrder = Enum.SortOrder.LayoutOrder
				})
			},
			children2
		),
		fade = createElement("ImageLabel", {
			BackgroundTransparency = 1,
			Image = "rbxassetid://99416141286514",
			ImageTransparency = imageTransparency2,
			Size = UDim2.fromScale(1, 1)
		})
	})
end

return memo(CurseCard)