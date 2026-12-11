local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
game:GetService("TweenService")

local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local Sift = require(ReplicatedStorage.Packages.Sift)

local useTransparencyModifier = require(ReplicatedStorage.Client.Interfaces.Hooks.useTransparencyModifier)

local Event = React.Event

local useSpring = ReactFlow.useSpring
local useTween = ReactFlow.useTween

local memo = React.memo
local useMemo = React.useMemo
local useRef = React.useRef
local useState = React.useState
local createElement = React.createElement
local useEffect = React.useEffect
local useBinding = React.useBinding

local color = Color3.fromRGB(16, 85, 0)
local color2 = Color3.fromRGB(43, 235, 0)

local v = memo(function(props)
	local userId = props.userId
	local voted = props.voted == true
	local color3

	if voted then
		color3 = Color3.new(1, 1, 1)
	else
		color3 = Color3.new(0.4, 0.4, 0.4)
	end

	local v = useRef(voted)

	local image = useMemo(function()
		return Players:GetUserThumbnailAsync(
			(not userId or userId < 1) and 16983447 or userId,
			Enum.ThumbnailType.HeadShot,
			Enum.ThumbnailSize.Size48x48
		)
	end, { userId })

	local scale, v2 = useSpring({ start = 1, target = 1, speed = 10, damper = 0.5 })

	local v3, v4 = useSpring({
		start = Vector2.zero,
		target = Vector2.zero,
		speed = 20,
		damper = 0.2
	})

	local imageColor, v5 = useTween({
		info = TweenInfo.new(1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
		start = color3,
		target = color3
	})

	useEffect(function()
		v5({
			info = TweenInfo.new(1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
			target = color3
		})

		if v.current ~= voted then
			if voted then
				v2({ force = 5 })

				v4({ damper = 0.7, speed = 10, force = Vector2.new(0, 200) })
			else
				v4({ damper = 0.2, speed = 20, force = Vector2.new(200, 0) })
			end

			v.current = voted
		end
	end, { color3 })

	return createElement(
		"Frame",
		{
			Position = UDim2.fromScale(0.01, -0.03),
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1)
		},
		{
			uIAspectRatioConstraint = createElement("UIAspectRatioConstraint"),
			icon = createElement(ImageLabel, {
				BackgroundTransparency = 1,
				Image = image,
				ImageColor3 = imageColor,
				ImageTransparency = props.transparency or 0,
				Position = v3:map(function(p)
					return UDim2.new(0.5, p.X, 0.5, -p.Y)
				end),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromScale(1, 1)
			}, {
				uICorner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
				uIScale = createElement("UIScale", { Scale = scale })
			})
		}
	)
end)

return memo(function(props)
	local players = props.players or {}
	local votedPlayers = props.votedPlayers or {}
	local hasVoted = props.hasVoted == true

	local clicked = props.clicked
	local text = props.text or "READY!"
	local v2

	if hasVoted then
		v2 = color
	else
		v2 = color2
	end

	local visible = props.visible ~= false
	local transparency = props.transparency or 0
	local v3 = useTransparencyModifier(transparency)

	local state, setState = useState(false)
	local state2, setState2 = useState(false)

	local thickness, v4 = useBinding(2)
	local scale, v5 = useSpring({ speed = 40, damper = 0.7, start = 1, target = 1 })

	local v6, v7 = useTween({
		info = TweenInfo.new(0.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
		start = v2,
		target = v2
	})

	local transparency2 = v3(0)
	local mapped = Sift.Array.map(players, function(userId)
		return createElement(v, {
			userId = userId,
			transparency = transparency2,
			voted = table.find(votedPlayers, userId) ~= nil
		})
	end)

	useEffect(function()
		if not visible then
			return
		end

		local total = 0
		local renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
			total += dt
			v4(math.abs(math.sin(total * 2.5) * 2.5) + 2)
		end)

		return function()
			renderSteppedConnection:Disconnect()
		end
	end, { visible })

	useEffect(function()
		v7({
			info = TweenInfo.new(0.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
			target = v2
		})
	end, { v2 })

	useEffect(function()
		v5({
			target = state2 and 0.95 or state and 1.1 or 1
		})
	end, { state2, state })

	return createElement("Frame", {
		AnchorPoint = props.anchorPoint or Vector2.new(1, 0.5),
		Position = props.position or UDim2.fromScale(0.964758, 0.380983),
		Size = props.size or UDim2.fromScale(0.475771, 0.497488),
		BackgroundTransparency = 1
	}, {
		container = createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = v3(0),
			BackgroundColor3 = props.color or v6
		}, {
			uiScale = createElement("UIScale", { Scale = scale }),
			uICorner = createElement("UICorner", { CornerRadius = UDim.new(0, 6) }),
			uIStroke = createElement("UIStroke", {
				Color = Color3.new(1, 1, 1),
				Thickness = thickness,
				Transparency = v3(0)
			}),
			text = createElement("TextLabel", {
				AnchorPoint = Vector2.new(0.5, 1),
				BackgroundColor3 = Color3.new(),
				BackgroundTransparency = 0.65,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Heavy,
					Enum.FontStyle.Normal
				),
				Position = UDim2.fromScale(0.5, 0.95),
				Size = UDim2.fromScale(0.960591, 0.4),
				Text = text,
				TextTransparency = v3(0),
				TextColor3 = Color3.new(1, 1, 1),
				TextScaled = true
			}, {
				uICorner = createElement("UICorner", { CornerRadius = UDim.new(0, 6) }),
				uIStroke = createElement("UIStroke", { Thickness = 2, Transparency = v3(0) })
			}),
			button = createElement("TextButton", {
				BackgroundTransparency = 1,
				FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json"),
				Size = UDim2.fromScale(1, 1),
				Text = "",
				TextColor3 = Color3.new(),
				TextScaled = true,
				ZIndex = 4,
				[Event.MouseEnter] = function()
					setState(true)
				end,
				[Event.MouseLeave] = function()
					setState(false)
				end,
				[Event.MouseButton1Down] = function()
					setState2(true)
				end,
				[Event.MouseButton1Up] = function()
					setState2(false)

					if state and clicked then
						clicked()
					end
				end
			}, {
				uITextSizeConstraint = createElement("UITextSizeConstraint", { MaxTextSize = 14 })
			}),
			players = createElement(
				"Frame",
				{
					AnchorPoint = Vector2.new(0.5, 0),
					BackgroundTransparency = 1,
					Position = UDim2.fromScale(0.5, 0.02),
					Size = UDim2.fromScale(0.96, 0.5)
				},
				{
					uIListLayout = createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Horizontal,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						Padding = UDim.new(0.025, 0),
						SortOrder = Enum.SortOrder.LayoutOrder
					})
				},
				mapped
			)
		})
	})
end)