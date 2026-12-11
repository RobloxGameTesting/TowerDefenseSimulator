local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local useTransparencyModifier = require(Hooks.useTransparencyModifier)

local LoadOut = require(script.LoadOut)
local LoadOutTimer = require(script.LoadOutTimer)

local Fragment = React.Fragment
local Tween = ReactFlow.Tween
local useAnimation = ReactFlow.useAnimation
local useGroupAnimation = ReactFlow.useGroupAnimation
local createElement = React.createElement
local useEffect = React.useEffect
local useMemo = React.useMemo
local memo = React.memo

local v = memo(function(props)
	local loadOuts = props.loadOuts or {}
	local loadOutPicked = props.loadOutPicked
	local layoutOrder = props.LayoutOrder or 0
	local visible = props.Visible
	local user = props.user

	return createElement(Fragment, {}, (tbl.reduce(loadOuts, function(p, p2, p3: number)
		if p2.name and p2.towers and next(p2.towers) then
			p[p2.name] = createElement(LoadOut, tbl.merge({}, p2, {
				Visible = visible,
				LayoutOrder = layoutOrder + p3,
				user = user,
				clicked = function()
					if loadOutPicked then
						loadOutPicked(p2.name, p2.towers)
					end
				end
			}))
		end

		return p
	end, {})))
end)

local function LoadOutPicker(props)
	local visible = props.Visible ~= false

	local loadOuts = props.loadOuts or {}
	local loadOutPicked = props.loadOutPicked

	local userLoadout = props.userLoadout or {}
	local userLoadoutPicked = props.userLoadoutPicked

	local startsAt = props.startsAt
	local endsAt = props.endsAt
	local timerFinished = props.timerFinished

	local tweenInfo = TweenInfo.new(0.4, Enum.EasingStyle.Sine)
	local v2, v3 = useGroupAnimation({
		default = useAnimation({
			transparency = Tween({ target = 0, info = tweenInfo }),
			position = Tween({ target = UDim2.fromScale(0.5, 0.5), info = tweenInfo })
		}),
		disable = useAnimation({
			transparency = Tween({ target = 1, info = tweenInfo }),
			position = Tween({ target = UDim2.fromScale(0.5, 2), info = tweenInfo })
		})
	}, { position = UDim2.fromScale(0.5, 2), transparency = 1 })

	local loadOuts2 = useMemo(function()
		return {
			{ name = "Your Loadout", description = "Your current loadout", towers = userLoadout }
		}
	end, { userLoadout })

	local v4 = useTransparencyModifier(v2.transparency)

	useEffect(function()
		v3(visible and "default" or "disable")
	end, { visible })

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.488, 0.521),
		Visible = v2.transparency:map(function(p): boolean
			return p < 1
		end)
	}, {
		timer = endsAt and createElement(LoadOutTimer, {
			Visible = visible,
			startsAt = startsAt,
			endsAt = endsAt,
			timerFinished = timerFinished
		}),
		textLabel = createElement(TextLabel, {
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			FontWeight = "SemiBold",
			Position = UDim2.fromScale(0.5, 0.024),
			Size = UDim2.fromScale(1, 0.096),
			Text = "Choose Your Loadout",
			TextTransparency = v2.transparency,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextSize = 14,
			TextWrapped = true,
			StrokeTransparency = v2.transparency,
			StrokeThickness = 4,
			StrokeColor = Color3.new(1, 1, 1),
			StrokeGradientColor = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(59, 59, 59)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(26, 26, 26))
			}),
			StrokeGradientRotation = 90
		}, {
			uiTextSizeConstraint = createElement("UITextSizeConstraint", { MaxTextSize = 48 }),
			frame = createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0),
				BackgroundTransparency = v2.transparency,
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Position = UDim2.fromScale(0.5, 1.05),
				Size = UDim2.new(0.8, 0, 0, 2)
			}, {
				gradient = createElement("UIGradient", {
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 1),
						NumberSequenceKeypoint.new(0.5, 0),
						NumberSequenceKeypoint.new(1, 1)
					})
				})
			})
		}),
		background = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = v4(0.6),
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1.3, 1),
			ZIndex = -1
		}, {
			gradient = createElement("UIGradient", {
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.2, 0.25),
					NumberSequenceKeypoint.new(0.5, 0),
					NumberSequenceKeypoint.new(0.8, 0.25),
					NumberSequenceKeypoint.new(1, 1)
				})
			})
		}),
		loadouts = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 0.6)
		}, {
			uIAspectRatioConstraint1 = createElement("UIAspectRatioConstraint", {
				AspectRatio = 3,
				AspectType = Enum.AspectType.FitWithinMaxSize
			}),
			listLayout = createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				HorizontalFlex = Enum.UIFlexAlignment.SpaceEvenly,
				Padding = UDim.new(0.1, 0),
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				VerticalFlex = Enum.UIFlexAlignment.Fill,
				Wraps = true
			}),
			content = createElement(v, {
				Visible = visible,
				loadOuts = loadOuts,
				loadOutPicked = loadOutPicked
			}),
			userSelection = props.allowUserLoadout ~= false and createElement(v, {
				Visible = visible,
				LayoutOrder = -1,
				user = true,
				loadOuts = loadOuts2,
				loadOutPicked = userLoadoutPicked
			})
		})
	})
end

return memo(LoadOutPicker)