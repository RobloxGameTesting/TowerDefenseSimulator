local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CurseCard = require(script.Parent.CurseCard)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local createElement = React.createElement

local function CurseUI(props)
	local children = {}

	for k, card in props.cards do
		children[k] = createElement(CurseCard, {
			modifiers = card.data.modifiers,
			title = card.data.title,
			icon = card.data.icon,
			index = k,
			selected = props.selected,
			clickedOn = props.clickedOn,
			enabled = props.enabled,
			votedFor = card.data.votedFor or {},
			onHover = function()
				props.onHover(card.data.title)
			end,
			onUnhover = function()
				props.onUnhover()
			end,
			selectCurse = function(p: string)
				props.selectCurse(p)
			end
		})
	end

	local rotation, v = React.useBinding(0)
	local rotation2, v2 = React.useBinding(0)

	React.useEffect(function()
		local RunService = game:GetService("RunService")
		local heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
			v(rotation:getValue() + dt * 10)
			v2(rotation2:getValue() - dt * 15)
		end)

		return function()
			heartbeatConnection:Disconnect()
		end
	end, {})

	local v3, v4 = ReactFlow.useSpring({ start = 1, target = 1, speed = 5, damper = 0.6 })

	local v5, v6 = ReactFlow.useSpring({ start = -1, target = -1, speed = 12, damper = 0.6 })

	React.useEffect(function()
		if props.enabled then
			v6({ target = 0 })

			v4({ target = 0.22 })
		else
			v6({ target = -1 })

			v4({ target = 1 })
		end
	end, { props.enabled })

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = v3,
		BorderColor3 = Color3.new(),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1)
	}, {
		content = createElement(
			"Frame",
			{
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.6375, 0.923077)
			},
			{
				VotingText = createElement("TextLabel", {
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamBlack,
					Position = v5:map(function(p)
						return UDim2.fromScale(0.5, 0.95 - p)
					end),
					Size = UDim2.fromScale(0.5, 0.05),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Text = props.votingText,
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextScaled = true
				}, {
					uIStroke = createElement("UIStroke", {
						Color = Color3.fromRGB(0, 0, 0),
						Thickness = 4,
						Transparency = 0.6
					})
				}),
				titleContainer = createElement("Frame", {
					BackgroundTransparency = 1,
					Position = v5:map(function(p)
						return UDim2.fromScale(0.5, p)
					end),
					Size = UDim2.fromScale(0.559641, 0.178715),
					AnchorPoint = Vector2.new(0.5, 0)
				}, {
					header = createElement("TextLabel", {
						BackgroundTransparency = 1,
						FontFace = Font.new(
							"rbxasset://fonts/families/GothamSSm.json",
							Enum.FontWeight.Heavy,
							Enum.FontStyle.Normal
						),
						Position = UDim2.fromScale(0.124088, 0.011236),
						Size = UDim2.fromScale(0.750365, 0.438202),
						Text = "Select A Curse!",
						TextColor3 = Color3.new(1, 1, 1),
						TextScaled = true
					}, {
						uIGradient = createElement("UIGradient", {
							Color = ColorSequence.new({
								ColorSequenceKeypoint.new(0, Color3.fromRGB(166, 255, 221)),
								ColorSequenceKeypoint.new(1, Color3.fromRGB(139, 231, 186))
							}),
							Rotation = 90
						}),
						uIStroke = createElement("UIStroke", {
							Color = Color3.fromRGB(3, 41, 15),
							Thickness = 4
						})
					}),
					underline = createElement("ImageLabel", {
						BackgroundTransparency = 1,
						Image = "rbxassetid://99580245617140",
						Position = UDim2.fromScale(0.0248175, 0.449438),
						Size = UDim2.fromScale(0.944526, 0.483146)
					})
				}),
				cardContainer = createElement(
					"Frame",
					{
						BackgroundTransparency = 1,
						Position = UDim2.fromScale(0.0343137, 0.220884),
						Size = UDim2.fromScale(0.910131, 0.587349)
					},
					children
				),
				placeholderForVFX = createElement("ImageLabel", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					Image = "rbxassetid://90410060406573",
					ImageColor3 = Color3.fromRGB(237, 38, 255),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(2, 2),
					ZIndex = -1,
					ImageTransparency = v3,
					Rotation = rotation
				}),
				uIAspectRatioConstraint = createElement("UIAspectRatioConstraint", {
					AspectRatio = 1.23
				}),
				placeholderForVFX2 = createElement("ImageLabel", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					Image = "rbxassetid://90410060406573",
					ImageColor3 = Color3.fromRGB(0, 28, 152),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(1.2, 1.2),
					ZIndex = -1,
					Rotation = rotation2,
					ImageTransparency = v3
				})
			}
		)
	})
end

return React.memo(CurseUI)