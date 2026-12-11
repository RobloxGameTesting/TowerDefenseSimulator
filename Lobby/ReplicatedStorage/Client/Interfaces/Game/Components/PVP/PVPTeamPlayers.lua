local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local Loader = require(ReplicatedStorage.Client.Interfaces.Components.Loader)
local Player = require(ReplicatedStorage.Client.Interfaces.Components.Player)

local Change = React.Change
local createElement = React.createElement
local useState = React.useState
local useEffect = React.useEffect
local useRef = React.useRef
local useBinding = React.useBinding
local memo = React.memo
local useGroupAnimation = ReactFlow.useGroupAnimation
local useAnimation = ReactFlow.useAnimation
local Tween = ReactFlow.Tween

local v = memo(function(props)
	local userId = props.userId
	local team = props.team

	local bansPerPlayer = props.bansPerPlayer

	local v = useRef()
	local state, setState = useState()
	local state2, setState2 = useState(true)
	local state3, setState3 = useState(true)
	local state4, setState4 = useState(true)
	local textSize, v2 = useBinding(12)
	local image = team == "Red" and "rbxassetid://91688211474848" or "rbxassetid://133744961973438"

	local state5, setState5 = useState(true)
	local visible = state5 or not state
	local v3, v4 = useGroupAnimation({
		enabled = useAnimation({
			scale = Tween({
				target = 1.1,
				info = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			}),
			glow = Tween({
				target = 0,
				info = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			}),
			transparency = Tween({
				target = 0,
				info = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			}),
			position = Tween({
				target = 0,
				info = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			})
		}),
		disabled = useAnimation({
			scale = Tween({
				target = 1,
				info = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			}),
			glow = Tween({
				target = 1,
				info = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			}),
			transparency = Tween({
				target = 1,
				info = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			}),
			position = Tween({
				target = 10,
				info = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			})
		})
	}, { glow = 1, scale = 1, transparency = 1, position = 10 })

	useEffect(function()
		v4((visible or not state2) and "disabled" or "enabled")
	end, { visible, state2 })

	useEffect(function()
		setState()

		local thread = nil
		thread = task.spawn(function()
			local nameFromUserIdAsync = Players:GetNameFromUserIdAsync((math.max(1, userId)))
			thread = nil
			setState(nameFromUserIdAsync)
		end)

		return function()
			if thread then
				task.cancel(thread)
			end
		end
	end, { userId })

	useEffect(function()
		local v5 = bansPerPlayer[tostring(userId)]

		if v5 == nil then
			setState3(false)
			setState4(false)
			setState2(false)
		else
			setState3(v5 >= 1)
			setState4(v5 >= 2)
			setState2(v5 > 0)
		end
	end, { bansPerPlayer })

	return createElement("Frame", {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Size = v3.scale:map(function(p)
			return UDim2.fromScale(p, p)
		end)
	}, {
		uIAspectRatioConstraint = createElement("UIAspectRatioConstraint", {
			AspectType = Enum.AspectType.FitWithinMaxSize,
			DominantAxis = Enum.DominantAxis.Width
		}),
		flex = createElement("UIFlexItem", { FlexMode = Enum.UIFlexMode.Grow }),
		loader = visible and createElement(Loader, {
			AnchorPoint = Vector2.new(0.5, 1),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Image = "rbxassetid://13602640868",
			Position = UDim2.fromScale(0.5, 0.9),
			Size = UDim2.fromScale(0.8, 0.8),
			ZIndex = 2,
			Visible = visible
		}),
		viewport = createElement("ViewportFrame", {
			AnchorPoint = Vector2.new(0.5, 1),
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 1),
			Size = UDim2.fromScale(1.25, 1.25),
			CurrentCamera = v,
			Visible = not visible
		}, {
			camera = createElement("Camera", {
				CFrame = CFrame.new(0, 0.5, 30),
				FieldOfView = 10,
				ref = v
			}),
			player = createElement(Player, {
				origin = CFrame.new(0, 0, 2) * CFrame.Angles(0, -2.792526803190927, 0),
				userId = props.userId,
				onPlayerCharacter = function()
					setState5(false)
				end
			})
		}),
		glow = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Image = "rbxassetid://6288018083",
			ImageColor3 = Color3.fromRGB(0, 0, 0),
			ImageTransparency = v3.glow,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(2, 2),
			ZIndex = -1
		}),
		banAmountFrame = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = v3.position:map(function(p)
				return UDim2.new(0.5, 0, 1, p)
			end),
			Size = UDim2.fromScale(2, 0.4)
		}, {
			createElement("UIListLayout", {
				Padding = UDim.new(-0.025, 0),
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center
			}),
			createElement("ImageLabel", {
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
				Image = image,
				ImageColor3 = Color3.fromRGB(255, 255, 255),
				ImageTransparency = 0,
				Visible = state3
			}, { createElement("UIAspectRatioConstraint", { AspectRatio = 1 }) }),
			createElement("ImageLabel", {
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
				Image = image,
				ImageColor3 = Color3.fromRGB(255, 255, 255),
				ImageTransparency = 0,
				Visible = state4
			}, { createElement("UIAspectRatioConstraint", { AspectRatio = 1 }) })
		}),
		textLabel = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 1),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Position = UDim2.fromScale(0.5, 1),
			Size = UDim2.fromScale(1.5, 1),
			Text = state or "...",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = false,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Bottom,
			TextSize = textSize,
			Visible = not visible,
			ZIndex = 2,
			[Change.AbsoluteSize] = function(p)
				v2((math.clamp(math.round(p.AbsoluteSize.Y * 0.2), 14, 100)))
			end
		}, {
			uIStroke = createElement("UIStroke", {
				Color = Color3.fromRGB(30, 30, 30),
				Thickness = 4
			})
		})
	})
end)

return (memo(function(props)
	local player1 = props.player1
	local player2 = props.player2
	local team = props.team
	local bansPerPlayer = props.bansPerPlayer

	return createElement("Frame", {
		Size = props.Size or UDim2.fromScale(0.3, 1),
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0
	}, {
		uIListLayout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0.2, 0),
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Bottom
		}),
		player1 = player1 and createElement(v, {
			LayoutOrder = 1,
			userId = player1,
			team = team,
			bansPerPlayer = bansPerPlayer
		}),
		player2 = player2 and createElement(v, {
			LayoutOrder = 2,
			userId = player2,
			team = team,
			bansPerPlayer = bansPerPlayer
		})
	})
end))