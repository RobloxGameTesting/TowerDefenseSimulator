local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage.Shared

local React = require(Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local createElement = React.createElement
local useEffect = React.useEffect
local useBinding = React.useBinding
local useSpring = ReactFlow.useSpring

local random = Random.new()

return React.memo(function(p)
	local model = p.Model

	local v, v2 = useBinding(UDim2.fromScale(0.5, 0.5))
	local v3, v4 = useBinding(UDim2.fromScale(0.5, 0.5))
	local scale, v5 = useBinding(1)
	local v6, v7 = useBinding(1)

	local rotation, v8 = useSpring({
		damper = 0.53,
		speed = 11.25,
		start = (math.random(-1, 1) > 0 and 1 or -1) * 85,
		target = 0
	})

	local rotation2, v9 = useSpring({
		damper = 0.6,
		speed = 12,
		start = (math.random(-1, 1) > 0 and 1 or -1) * 340,
		target = 0
	})

	useEffect(function()
		if not (model and model.Parent) then
			return
		end

		v8({ target = 0 })

		v9({ target = 0 })

		local heartbeatConnection = nil

		local total = 0
		local v10 = 0 + random:NextNumber(0, 100)
		local v11 = random:NextNumber(0.4, 0.9)
		local flag = false

		heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
			if model and model.Parent then
				v10 += dt
				total += dt

				local v12 = math.noise(v10 * 0.9, v10 * 0.9)
				local v13 = math.noise(v10 * 0.9, v10 * 0.9 + 100)

				local worldToScreenPoint, v14 = workspace.CurrentCamera:WorldToScreenPoint(model.PrimaryPart.Position)

				if v14 then
					if flag then
						flag = false
						v9({ target = 0 })

						v8({ target = 0 })
					end
				elseif not flag then
					flag = true

					v9({ target = 340 })

					v8({
						target = (math.random(-1, 1) > 0 and 1 or -1) * 85
					})
				end

				v2(UDim2.fromOffset(worldToScreenPoint.X, worldToScreenPoint.Y))
				v4(UDim2.fromOffset(v12 * 10, v13 * 10))

				v5((math.clamp(
					1 / ((workspace.CurrentCamera.CFrame.Position - model.PrimaryPart.Position).Magnitude / 20),
					0.5,
					1
				)))

				if v11 < total then
					v11 = random:NextNumber(0.4, 0.9)
					total = 0

					if v6:getValue() == 1 then
						v7(1.2)
					else
						v7(1)
					end
				end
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
	end, { p.Model })

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = v:map(function(p2)
			return p2
		end),
		Size = UDim2.fromOffset(100, 100)
	}, {
		upper = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = v3:map(function(p2)
				return UDim2.fromScale(0.5, 0.5) + p2
			end),
			Size = UDim2.fromScale(1, 1),
			Rotation = rotation
		}, {
			UIScale = createElement("UIScale", {
				Scale = rotation:map(function(p2)
					return (85 - math.abs(p2)) / 85 + 0
				end)
			}),
			arrowDown = createElement("ImageLabel", {
				Image = "rbxassetid://91086281872591",
				ImageColor3 = Color3.fromRGB(0, 0, 0),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(0, 0, 0),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Position = UDim2.fromScale(0.5, -0.2),
				Size = UDim2.fromOffset(41, 40),
				ZIndex = 4
			}),
			square = createElement("ImageLabel", {
				Image = "rbxassetid://120303840322133",
				ImageColor3 = Color3.fromRGB(0, 0, 0),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(0, 0, 0),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Position = UDim2.fromScale(0.5, -0.5),
				Size = UDim2.fromOffset(50, 50)
			}, {
				uICorner = createElement("UICorner", { CornerRadius = UDim.new(0, 1) }),
				imageLabel = createElement("ImageLabel", {
					Image = "rbxassetid://116776275698123",
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1,
					BorderColor3 = Color3.fromRGB(0, 0, 0),
					BorderSizePixel = 0,
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(0.5, 0.5),
					ZIndex = 999
				}),
				glitch = createElement("ImageLabel", {
					Image = "rbxassetid://78911818841108",
					ImageColor3 = Color3.fromRGB(0, 0, 0),
					ImageTransparency = 1,
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1,
					BorderColor3 = Color3.fromRGB(0, 0, 0),
					BorderSizePixel = 0,
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(1, 1)
				})
			}),
			nameSquare = createElement("Frame", {
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundColor3 = Color3.fromRGB(0, 0, 0),
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Position = UDim2.fromScale(0.49, -0.63),
				Size = UDim2.fromOffset(30, 25)
			}, {
				uIGradient = createElement("UIGradient", {
					Rotation = -45,
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 1),
						NumberSequenceKeypoint.new(0.498, 1),
						NumberSequenceKeypoint.new(0.502, 0),
						NumberSequenceKeypoint.new(1, 0)
					})
				}),
				frameHolder = createElement("Frame", {
					AnchorPoint = Vector2.new(0, 0.5),
					AutomaticSize = Enum.AutomaticSize.X,
					BackgroundColor3 = Color3.fromRGB(0, 0, 0),
					BorderColor3 = Color3.fromRGB(0, 0, 0),
					BorderSizePixel = 0,
					Position = UDim2.fromScale(1, 0.5),
					Size = UDim2.fromOffset(25, 25)
				}, {
					towerName = createElement("TextLabel", {
						FontFace = Font.new("rbxassetid://12187362578", Enum.FontWeight.Medium, Enum.FontStyle.Normal),
						Text = p.DisplayName:lower(),
						TextColor3 = Color3.fromRGB(255, 255, 255),
						TextSize = 19,
						AutomaticSize = Enum.AutomaticSize.X,
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1,
						BorderColor3 = Color3.fromRGB(0, 0, 0),
						BorderSizePixel = 0,
						Size = UDim2.fromOffset(0, 50)
					}),
					uIListLayout = createElement("UIListLayout", {
						Padding = UDim.new(0, 5),
						FillDirection = Enum.FillDirection.Horizontal,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						SortOrder = Enum.SortOrder.LayoutOrder,
						VerticalAlignment = Enum.VerticalAlignment.Center
					}),
					uIPadding = createElement("UIPadding", { PaddingRight = UDim.new(0, 7) })
				})
			})
		}),
		dashedSquare = createElement("ImageLabel", {
			Image = "rbxassetid://134545603939658",
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(68, 68, 68),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(102, 102),
			Rotation = rotation2
		}, {
			UIScale = createElement("UIScale", {
				Scale = React.joinBindings({ v6, rotation2 }):map(function(list)
					return list[1] * (1 - math.abs(list[2]) / 340)
				end)
			}),
			frame = createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(65, 236, 255),
				BackgroundTransparency = 0.75,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Position = UDim2.fromScale(0.5, 0.5),
				Rotation = 45,
				Size = UDim2.fromOffset(65, 65)
			})
		}),
		uIScale = createElement("UIScale", { Scale = scale })
	})
end)