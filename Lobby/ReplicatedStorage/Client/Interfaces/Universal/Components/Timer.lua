local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local React = require(ReplicatedStorage.Shared.UI.React)
local usePooledEvent = require(ReplicatedStorage.Client.Interfaces.Hooks.usePooledEvent)

local createElement = React.createElement
local useEffect = React.useEffect
local useBinding = React.useBinding

local function convertTime(p: number)
	local v = math.floor(p / 86400)
	local v2 = math.floor(p / 3600) % 24
	local v3 = math.floor(p / 60) % 60
	local v4 = math.floor(p % 60)

	local v5 = {}

	local function fn(p2) -- 7 equivalent calls inferred from this helper
		return p2 < 10 and "0" .. p2 or tostring(p2)
	end

	if v > 0 then
		table.insert(v5, fn(v)) -- inferred equivalent call
		table.insert(v5, fn(v2)) -- inferred equivalent call
		table.insert(v5, fn(v3)) -- inferred equivalent call
	elseif v2 > 0 then
		table.insert(v5, fn(v2)) -- inferred equivalent call
		table.insert(v5, fn(v3)) -- inferred equivalent call
	elseif v3 > 0 then
		table.insert(v5, fn(v3)) -- inferred equivalent call
	end

	table.insert(v5, fn(v4)) -- inferred equivalent call
	return table.concat(v5, ":")
end

return function(props)
	local v, v2 = useBinding(props.TimeLeft or 0)

	useEffect(function()
		if props.TimeLeft ~= v:getValue() then
			v2(props.TimeLeft)
		end
	end, { props.TimeLeft })

	usePooledEvent(RunService.Stepped, function(_, p)
		if v:getValue() <= 0 then
			return
		end

		v2((math.max(0, v:getValue() - p)))
	end, {})
	local text

	if props.TimerTemplate then
		text = v:map(function(p)
			return string.format(props.TimerTemplate, convertTime(p))
		end)
	else
		text = v:map(function(p)
			return convertTime(p)
		end)
	end

	local v3 = {
		AnchorPoint = props.AnchorPoint or Vector2.new(1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.4,
		Position = props.Position or UDim2.new(1, 0, 0, 0),
		Size = props.Size or UDim2.fromScale(0, 1)
	}
	local v4 = {
		corner = createElement("UICorner", {
			CornerRadius = props.CornerRadius or UDim.new(0, 8)
		}),
		listLayout = createElement("UIListLayout", {
			Padding = UDim.new(0, 0),
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center
		}),
		timerIcon = createElement("ImageLabel", {
			Image = props.TimerIcon or "rbxassetid://14907861175",
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.new(0.1, 0, 0.5, 0),
			Size = UDim2.fromScale(1, 1),
			LayoutOrder = 0
		}, {
			UIAspectRatioConstraint = createElement("UIAspectRatioConstraint"),
			UIScale = createElement("UIScale", {
				Scale = props.IconScale or 0.9
			})
		}),
		middleFillFrame = createElement("Frame", {
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(0.04, 1),
			LayoutOrder = 1
		}),
		label = createElement("TextLabel", {
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Text = text,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = props.TextSize or 24,
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(0, 1),
			LayoutOrder = 2
		}, { createElement("UITextSizeConstraint", {
				MaxTextSize = props.MaxTextSize or 24
			}) }),
		stroke = 0
	}
	local stroke

	if not props.HasNoStroke then
		stroke = createElement("UIStroke", {
				Color = Color3.fromRGB(125, 125, 125),
				Thickness = 0.075,
				Transparency = 0.5,
				StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
			})
			or nil
	end

	v4.stroke = stroke
	return createElement("Frame", v3, v4)
end