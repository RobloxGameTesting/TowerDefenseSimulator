local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Components = ReplicatedStorage.Client.Interfaces.Components
local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local useMediaQuery = require(Hooks.useMediaQuery)

local ImageLabel = require(Components.ImageLabel)
local MiniObjective = require(script.MiniObjective)

local Tween = ReactFlow.Tween
local Fragment = React.Fragment
local useAnimation = ReactFlow.useAnimation
local useGroupAnimation = ReactFlow.useGroupAnimation
local createElement = React.createElement
local useEffect = React.useEffect
local useState = React.useState

local function Objective(props)
	local visible = props.Visible ~= false

	local completed = props.completed
	local v = props.icon
	local title = props.title
	local collectText = props.collectText or title

	local state, setState = useState(false)
	local v2 = useMediaQuery("large", true)

	local v3, v4 = useGroupAnimation({
		enabled = useAnimation({
			circleTransparency = Tween({
				start = 0.2,
				target = 1,
				info = TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
			}),
			circleSize = Tween({
				start = UDim2.fromScale(0, 0),
				target = UDim2.fromScale(1, 1.3),
				info = TweenInfo.new(0.5)
			}),
			divider = Tween({ target = UDim2.fromScale(0.7, 0.0204), info = TweenInfo.new(0.5) }),
			title = Tween({
				target = UDim2.fromScale(0.5, 0.8),
				info = TweenInfo.new(0.8),
				delay = 0.05
			}),
			objective = Tween({
				target = UDim2.fromScale(0.5, 0.85),
				info = TweenInfo.new(0.8),
				delay = 0.05
			})
		}),
		disabled = useAnimation({
			divider = Tween({
				target = UDim2.fromScale(0, 0.0204),
				info = TweenInfo.new(0.6),
				delay = 0.05
			}),
			title = Tween({ target = UDim2.fromScale(0.5, 2), info = TweenInfo.new(0.8) }),
			objective = Tween({ target = UDim2.fromScale(0.5, 0), info = TweenInfo.new(0.8) })
		})
	}, {
		circleTransparency = 1,
		circleSize = UDim2.fromScale(0, 0),
		divider = UDim2.fromScale(0, 0.0204),
		title = UDim2.fromScale(0.5, 2),
		objective = UDim2.fromScale(0.5, 0)
	})

	useEffect(function()
		local flag = true
		local thread = task.spawn(function()
			if visible then
				if completed then
					setState(false)
					v4("enabled")

					task.wait(3)

					if not flag then
						return
					end

					v4("disabled")
				else
					v4("enabled")
					task.wait(1)

					if not flag then
						return
					end

					setState(true)
					task.delay(4, function()
						if flag then
							v4("disabled")
						end
					end)
				end
			else
				setState(false)
				task.wait(0.1)

				if flag then
					v4("disabled")
				end
			end
		end)

		return function()
			flag = true
			task.cancel(thread)
		end
	end, { visible, completed })

	local v5 = {
		miniObjective = createElement(MiniObjective, {
			Visible = visible and state and collectText ~= nil,
			text = collectText,
			icon = v
		}),
		objective = 0
	}

	local v6 = {
		Position = props.Position or v2:map(function(_)
			return UDim2.fromScale(0.5, 0.1)
		end),
		Size = props.Size or v2:map(function(p)
			return p and UDim2.fromScale(0.332, 0.0952) or UDim2.fromScale(0.498, 0.1904)
		end),
		AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0
	}

	local children = {
		circle = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = v3.circleSize,
			BackgroundTransparency = 1,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			ImageTransparency = v3.circleTransparency,
			Image = "rbxassetid://11999950713"
		}, {
			corner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) })
		}),
		titleContainer = 0,
		contentContainer = 0,
		frame1 = 0,
		uIAspectRatioConstraint1 = 0
	}

	local v7 = {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0.095),
		Size = UDim2.fromScale(1, 0.408),
		BackgroundTransparency = 1,
		ClipsDescendants = true
	}

	local v8 = {
		Size = UDim2.fromScale(1, 1),
		AnchorPoint = Vector2.new(0.5, 1),
		Position = v3.title,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0
	}

	local v9 = {
		uIListLayout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0, 0),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center
		}),
		imageLabel = 0,
		textLabel = 0
	}

	if v then
		local v10 = {
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Image = 0,
			Size = 0
		}

		v = typeof(v) == "number" and `rbxassetid://{v}` or v
		v10.Image = v
		v10.Size = UDim2.fromScale(0.08, 1)
		v = createElement(ImageLabel, v10, {
			uIAspectRatioConstraint = createElement("UIAspectRatioConstraint")
		})
	end

	v9.imageLabel = v

	v9.textLabel = createElement("TextLabel", {
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		FontFace = Font.new("rbxasset://fonts/families/TitilliumWeb.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
		LayoutOrder = 1,
		Size = UDim2.fromScale(0.294, 1),
		Text = props.subText or completed and "OBJECTIVE COMPLETE" or "NEW OBJECTIVE",
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextScaled = true,
		TextSize = 14,
		TextWrapped = true
	}, {
		uITextSizeConstraint = createElement("UITextSizeConstraint", { MaxTextSize = 40 })
	})
	children.titleContainer = createElement("Frame", v7, { title = createElement("Frame", v8, v9) })

	children.contentContainer = createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Size = UDim2.fromScale(1, 0.592),
		Position = UDim2.fromScale(0.5, 1.1),
		BackgroundTransparency = 1,
		ClipsDescendants = true
	}, {
		text = createElement("TextLabel", {
			Size = UDim2.fromScale(1, 1),
			AnchorPoint = Vector2.new(0.5, 1),
			Position = v3.objective,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			FontFace = Font.new(
				"rbxasset://fonts/families/TitilliumWeb.json",
				Enum.FontWeight.Bold,
				Enum.FontStyle.Normal
			),
			LayoutOrder = 1,
			Text = title,
			TextColor3 = Color3.fromRGB(255, 182, 92),
			TextScaled = true,
			TextSize = 14,
			TextWrapped = true
		}, {
			uITextSizeConstraint1 = createElement("UITextSizeConstraint", { MaxTextSize = 48 })
		})
	})

	children.frame1 = createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = v3.divider
	}, {
		uIGradient = createElement("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.5, 0),
				NumberSequenceKeypoint.new(1, 1)
			})
		})
	})

	children.uIAspectRatioConstraint1 = createElement("UIAspectRatioConstraint", { AspectRatio = 7 })
	v5.objective = createElement("Frame", v6, children)
	return createElement(Fragment, nil, v5)
end

return React.memo(Objective)