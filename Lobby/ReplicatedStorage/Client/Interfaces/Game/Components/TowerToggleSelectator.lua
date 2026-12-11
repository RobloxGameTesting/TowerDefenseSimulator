local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local useMouse = require(ReplicatedStorage.Client.Interfaces.Hooks.useMouse)

local createElement = React.createElement
local useEffect = React.useEffect
local useBinding = React.useBinding
local memo = React.memo

local useSpring = ReactFlow.useSpring
local random = Random.new()

local v = {
	disabled = { arrow = Color3.new(1, 1, 1), background = Color3.fromRGB(30, 30, 30) },
	enabled = { arrow = Color3.fromRGB(36, 215, 255), background = Color3.fromRGB(0, 59, 80) }
}

return (memo(function(props)
	local position, v2 = useBinding(UDim2.fromScale(0.5, 0.5))
	local v3, v4 = useBinding(1)
	local v5, v6 = useBinding(1)
	local v7, v8 = useMouse()

	local v9, v10 = useSpring({ damper = 0.53, speed = 23, start = 0, target = 0 })

	local v11, v12 = useSpring({ damper = 0.28, speed = 14, start = 0, target = 0 })

	local mapped = v9:map(function(p)
		return v.disabled.arrow:Lerp(v.enabled.arrow, p)
	end)

	local mapped2 = v9:map(function(p)
		return v.disabled.background:Lerp(v.enabled.background, p)
	end)

	useEffect(function()
		v10({
			target = props.selected and 1 or 0
		})

		v12({
			force = props.selected and 120 or -120
		})
	end, { props.selected })

	local v13, v14 = useSpring({ damper = 0.53, speed = 25, start = -85, target = 0 })

	local v15, v16 = useSpring({ damper = 0.6, speed = 25, start = 0, target = 0 })

	useEffect(function()
		local model = props.model

		if not (model and model.Parent) then
			return
		end

		if not props.enabled then
			v14({ target = -85 })

			return
		end

		v14({ target = 0 })

		local heartbeatConnection = nil

		local total = 0
		local v17 = 0 + random:NextNumber(0, 100)
		local flag = false

		heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
			if model and model.Parent then
				v17 += dt
				total += dt

				local worldToScreenPoint, v18 = workspace.CurrentCamera:WorldToScreenPoint(model.PrimaryPart.Position + Vector3.new(0, 1, 0) * model:GetExtentsSize().Y / 2)

				if v18 then
					if flag then
						flag = false

						v14({ target = 0 })
					end
				elseif not flag then
					flag = true

					v14({ target = -85 })
				end

				if not props.enabled then
					v14({ target = 0 })
				end

				local value = v7:getValue()
				local value2 = v8:getValue()

				local v19 = math.clamp(
					Vector2.new(value - worldToScreenPoint.X, value2 - worldToScreenPoint.Y).Magnitude / 2000,
					0.1,
					1e999
				)

				v6(1.3 - math.clamp(v19, 0, 0.5))

				v2(UDim2.fromOffset(worldToScreenPoint.X, worldToScreenPoint.Y))

				v4((math.clamp(
					1 / ((workspace.CurrentCamera.CFrame.Position - model.PrimaryPart.Position).Magnitude / 15),
					0.1,
					1
				)))
			else
				heartbeatConnection:Disconnect()
				heartbeatConnection = nil
			end
		end)

		return function()
			if heartbeatConnection then
				heartbeatConnection:Disconnect()
				heartbeatConnection = nil
			end
		end
	end, { props.model, props.enabled })

	local enabled = props.enabled

	if not enabled then
		return enabled
	end

	return (createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = position,
		Size = UDim2.fromOffset(100, 100),
		Rotation = React.joinBindings({ v13, v11 }):map(function(list)
			return list[1] + list[2]
		end)
	}, {
		UIScale = createElement("UIScale", {
			Scale = React.joinBindings({ v3, v5, v13, v15 }):map(function(list)
				return list[1] * list[2] + list[3] / 85 + list[4] / 50
			end)
		}),
		arrow = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = "rbxassetid://122709324750902",
			Position = UDim2.fromScale(0.5, 0.035),
			Size = UDim2.fromOffset(100, 116),
			ZIndex = -10,
			ImageColor3 = mapped
		}),
		iconCircle = createElement(
			"CanvasGroup",
			{
				AnchorPoint = Vector2.new(0.5, 0),
				BackgroundColor3 = mapped2,
				Position = UDim2.fromScale(0.5, -0.74),
				Size = UDim2.fromOffset(83, 83)
			},
			{
				uICorner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
				uIStroke = createElement("UIStroke", {
					Color = mapped,
					Thickness = v15:map(function(p)
						return 2 + p / 2
					end)
				}),
				towerIcon = createElement("ImageLabel", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					Image = props.towerIcon,
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(1.2, 1.2),
					ZIndex = 2
				})
			}
		),
		button = createElement("TextButton", {
			BackgroundTransparency = 1,
			FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json"),
			Position = UDim2.fromScale(0.0839563, -0.74),
			Size = UDim2.fromOffset(91, 83),
			Text = "",
			TextColor3 = Color3.new(),
			TextSize = 14,
			ZIndex = 999,
			[React.Event.MouseButton1Down] = function()
				v16({ target = -2 })
			end,
			[React.Event.MouseButton1Up] = function()
				v16({ target = 4 })
			end,
			[React.Event.MouseEnter] = function()
				v16({ target = 4 })
			end,
			[React.Event.MouseLeave] = function()
				v16({ target = 0 })
			end,
			[React.Event.Activated] = function()
				if props.onSelected then
					props.onSelected()
				end
			end
		})
	}))
end))