local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ParticleEmitter = require(ReplicatedStorage.Client.Interfaces.Components.ParticleEmitter)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local Sound = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Components.Sound)

local useSpring = ReactFlow.useSpring

local createElement = React.createElement

local function BouncyIcon(props)
	local rotation, v = useSpring({ start = 1, damper = 0.4, speed = 28 })
	local v2, v3 = useSpring({ start = 1, damper = 0.5, speed = 28 })
	local state, setState = React.useState(false)
	local state2, setState2 = React.useState(nil)

	return createElement(
		"Frame",
		{
			AnchorPoint = props.AnchorPoint,
			BackgroundTransparency = 1,
			Position = props.Position,
			Size = props.Size
		},
		{
			image = createElement("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				ZIndex = 2,
				Size = v2:map(function(p)
					return UDim2.fromScale(p, p)
				end),
				BackgroundTransparency = 1,
				Image = props.Image,
				Rotation = rotation,
				[React.Event.MouseEnter] = function()
					v3({ target = 1.1, force = 1 })
				end,
				[React.Event.MouseLeave] = function()
					v({ target = 0 })
					v3({ target = 1, force = -1 })
				end,
				[React.Event.InputBegan] = function(_, p)
					if p.UserInputType == Enum.UserInputType.MouseButton1 then
						v({ target = 10, force = 800 })
						v3({ target = 1.15, force = 10 })

						if state2 then
							state2:Stop()
						end

						setState2((Sound(math.random() > 0.5 and "Crystal Click 1" or "Crystal Click 2", {
							Properties = {
								SoundId = 5054289267,
								Volume = 1,
								PlaybackSpeed = math.random() * 0.2 + 0.9
							}
						})))

						setState(true)
						task.delay(0.07, function()
							setState(false)
						end)
					end
				end,
				[React.Event.InputEnded] = function(_, p)
					if p.UserInputType == Enum.UserInputType.MouseButton1 then
						v({ target = 0 })
						v3({ target = 1.1 })
					end
				end
			}),
			emitterFrame = createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.3),
				Size = UDim2.new(0, 40, 0, 40),
				BackgroundTransparency = 1,
				ZIndex = 3
			}, {
				emitter = createElement(ParticleEmitter, {
					enabled = state,
					lifeTime = NumberRange.new(0.5, 0.8),
					acceleration = Vector2.new(0, -50),
					drag = 2,
					rate = 25,
					speed = NumberRange.new(10, 20),
					spreadAngle = NumberRange.new(-45, 45),
					rotation = NumberRange.new(-180, 180),
					transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0),
						NumberSequenceKeypoint.new(1, 1)
					}),
					color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255))
					}),
					size = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 1, 0.5),
						NumberSequenceKeypoint.new(1, 0.5, 0.5)
					}),
					texture = "rbxassetid://9808478554",
					unitMultiplier = 0.25,
					point = false
				})
			}),
			uiaspectratioconstraint = createElement("UIAspectRatioConstraint"),
			uicorner = createElement("UICorner", { CornerRadius = UDim.new(0, 8) })
		}
	)
end

local function ObjectiveItem(props)
	return createElement("Frame", {
		AnchorPoint = props.AnchorPoint,
		Size = props.Size,
		Position = props.Position,
		BackgroundTransparency = 0.8,
		BackgroundColor3 = Color3.fromRGB(124, 124, 124),
		LayoutOrder = props.LayoutOrder
	}, {
		uicorner = createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
		uistroke = createElement("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Thickness = 1,
			Transparency = 0.5,
			Color = Color3.fromRGB(0, 0, 0)
		}),
		uilistlayout = createElement("UIListLayout", {
			Padding = UDim.new(0, 8),
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			FillDirection = Enum.FillDirection.Horizontal
		}),
		imageLabel = createElement(BouncyIcon, {
			AnchorPoint = Vector2.new(0, 0),
			Position = UDim2.new(0, 0, 0, 12),
			Size = UDim2.fromScale(0.8, 0.8),
			Image = props.Icon
		}),
		textLabel = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 1),
			BackgroundTransparency = 1,
			Position = UDim2.new(0.5, 0, 1, -14),
			Size = UDim2.new(0.85, 0, 0.5, 0),
			ZIndex = 2,
			Text = props.RewardText,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			FontFace = Font.fromEnum(Enum.Font.GothamBlack),
			RichText = true,
			TextXAlignment = Enum.TextXAlignment.Left
		}, {
			uistroke = createElement("UIStroke", {
				ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
				Color = Color3.fromRGB(0, 0, 0),
				LineJoinMode = Enum.LineJoinMode.Round,
				Thickness = 2,
				Transparency = 0
			})
		})
	})
end

return function(props)
	local children = {}

	for _, objective in props.Objectives do
		table.insert(
			children,
			createElement(ObjectiveItem, {
				Size = UDim2.new(1, 0, 0, 120),
				Icon = objective.Icon,
				RewardText = objective.Text
			})
		)
	end

	return createElement("Frame", {
		LayoutOrder = props.LayoutOrder or 1,
		AnchorPoint = props.AnchorPoint,
		Size = props.Size,
		Position = props.Position,
		BackgroundTransparency = 1
	}, {
		listLayout = createElement("UIListLayout", {
			Padding = UDim.new(0, 16),
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			FillDirection = Enum.FillDirection.Vertical
		}),
		createElement(React.Fragment, {}, children)
	})
end