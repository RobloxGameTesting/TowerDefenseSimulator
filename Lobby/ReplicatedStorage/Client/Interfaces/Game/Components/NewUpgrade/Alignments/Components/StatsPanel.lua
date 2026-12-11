local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Packages = ReplicatedStorage.Packages

local BaseComponents = script.Parent.Parent.BaseComponents

local React = require(Shared.UI.React)
local ReactFlow = require(Packages.ReactFlow)

local tbl = require(Shared.Modules.Utils.table)
local StatValueFormatter = require(ReplicatedStorage.Client.Interfaces.Game.Utility.StatValueFormatter)

local Container = require(BaseComponents.Container)
local ImageLabel = require(BaseComponents.ImageLabel)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)
local Tooltip = require(ReplicatedStorage.Client.Interfaces.Components.Tooltip)

local createElement = React.createElement
local useEffect = React.useEffect
local useRef = React.useRef
local useBinding = React.useBinding
local joinBindings = React.joinBindings

local useSpring = ReactFlow.useSpring

local color = Color3.new(1, 1, 1)
local color2 = Color3.new(0, 1, 0)

local function getAnimationSnapshot(stats)
	local clones = {}

	for k, item in stats do
		local clone = table.clone(item)

		if item.Continuous then
			clone.Value = nil
			clone.BuffText = nil
		end

		clones[k] = clone
	end

	return clones
end

local function updateBindingIfChanged(object, callback, p: number, value: number?) -- 1 equivalent call inferred from this helper
	if (value or 0) < math.abs(object:getValue() - p) then
		callback(p)
	end
end

local memo = React.memo(function(props)
	local textColor3 = props.TextColor3 or color
	local pulseColor3 = props.PulseColor3 or color2
	local isVertical = props.IsVertical ~= false

	local v, v2 = useSpring({ start = 0, speed = 20, damper = 0.7 })

	local v3 = useRef(0)

	useEffect(function()
		if props.Continuous then
			return
		end

		v3.current += 1
		local current = v3.current

		local thread = task.delay(0.02 * (props.LayoutOrder - 1), function()
			if v3.current ~= current then
				return
			end

			v2({ start = 8, target = 0 })
		end)

		return function()
			v3.current += 1

			if coroutine.status(thread) ~= "dead" then
				task.cancel(thread)
			end
		end
	end, { props.Value, props.BuffText, props.Continuous, props.LayoutOrder, v2 })

	local v4 = {
		Size = UDim2.new(1, 0, 0, 24),
		LayoutOrder = props.LayoutOrder,
		Active = props.Tooltip ~= nil and props.Value ~= 0,
		Visible = props.Value ~= 0
	}
	local v5 = {
		iconImage = createElement(ImageLabel, {
			Size = UDim2.fromOffset(22, 22),
			Position = v:map(function(p)
				return UDim2.new(-p / 150, 15, 0.5, 0)
			end),
			Image = typeof(props.Icon) == "number" and `rbxassetid://{props.Icon}` or props.Icon,
			ScaleType = Enum.ScaleType.Fit,
			Transparency = props.Transparency
		}),
		textLabel = createElement(TextLabel, {
			Size = UDim2.new(1, -37, 0, 20),
			Position = v:map(function(p)
				return UDim2.new(1 - p / 100, -8, 0.5, 0)
			end),
			AnchorPoint = Vector2.new(1, 0.5),
			Text = StatValueFormatter(props.Value),
			TextColor3 = v:map(function(p)
				return textColor3:Lerp(pulseColor3, p / 10)
			end),
			FontWeight = "Bold",
			TextXAlignment = Enum.TextXAlignment.Right,
			StrokeColor = Color3.fromRGB(0, 0, 0),
			StrokeThickness = 2,
			Transparency = props.Transparency
		}),
		buffLabel = 0,
		tooltip = 0
	}

	local v6 = {
		Size = UDim2.new(1, 0, 0, 20),
		Position = v:map(function(p)
			if isVertical then
				return UDim2.new(1 - p / 100, 16, 0.5, 0)
			end

			return UDim2.new(-p / 100, -8, 0.5, 0)
		end),
		AnchorPoint = 0,
		Text = 0,
		TextColor3 = 0,
		Visible = 0,
		FontWeight = "Bold",
		TextXAlignment = 0,
		StrokeColor = 0,
		StrokeThickness = 2,
		Transparency = 0
	}
	local anchorPoint

	if isVertical then
		anchorPoint = Vector2.new(0, 0.5)
	else
		anchorPoint = Vector2.new(1, 0.5)
	end

	v6.AnchorPoint = anchorPoint

	v6.Text = props.BuffText or ""
	v6.TextColor3 = props.BuffColor or Color3.fromRGB(255, 255, 255)
	v6.Visible = props.BuffText ~= nil
	local textXAlignment

	if isVertical then
		textXAlignment = Enum.TextXAlignment.Left
	else
		textXAlignment = Enum.TextXAlignment.Right
	end

	v6.TextXAlignment = textXAlignment

	v6.StrokeColor = Color3.fromRGB(0, 0, 0)

	v6.Transparency = props.Transparency
	v5.buffLabel = createElement(TextLabel, v6)

	local tooltip = props.Tooltip

	if tooltip then
		if props.Value == 0 then
			tooltip = false
		else
			tooltip = createElement(Tooltip, {
				Name = props.Tooltip.Name,
				Header = props.Tooltip.Header,
				Subject = props.Tooltip.Subject,
				Content = props.Tooltip.Content,
				Disabled = props.Tooltip.Disabled,
				Bullets = props.Tooltip.Bullets
			})
		end
	end

	v5.tooltip = tooltip
	return createElement(Container, v4, v5)
end, function(data, data2)
	if
		data.Icon == data2.Icon
		and data.Value == data2.Value
		and data.LayoutOrder == data2.LayoutOrder
		and data.Transparency == data2.Transparency
		and data.BuffText == data2.BuffText
		and data.BuffColor == data2.BuffColor
		and data.TextColor3 == data2.TextColor3
		and data.PulseColor3 == data2.PulseColor3
		and data.IsVertical == data2.IsVertical
		and data.Continuous == data2.Continuous
	then
		return (tbl.deepCompare(data.Tooltip, data2.Tooltip))
	end

	return false
end)

local function getTooltipData(stat, i: number, props)
	if not (props.ShowTooltips and stat.Tooltip) then
		return nil
	end

	local tooltip = stat.Tooltip

	local subject = stat.TooltipSubject
	local content = stat.TooltipContent
	local bullets = stat.TooltipBullets
	local header

	if type(tooltip) == "table" then
		header = tooltip.Header or tooltip.Name or stat.Name
		subject = tooltip.Subject
		content = tooltip.Content
		bullets = tooltip.Bullets
	else
		header = tooltip
	end

	if type(header) ~= "string" or header == "" then
		header = stat.Name
	end

	if type(header) == "string" and header ~= "" then
		return {
			Name = `{props.TooltipName or props.Title or "Stats"}_{i}_{header}`,
			Header = header,
			Subject = subject,
			Content = content,
			Bullets = bullets,
			Disabled = props.TooltipsEnabled == false
		}
	end

	return nil
end

return React.memo(function(props)
	local children = {}

	for i, stat in ipairs(props.Stats) do
		children[stat.Name or i] = createElement(memo, {
			Icon = stat.Icon,
			Value = stat.Value,
			BuffText = stat.BuffText,
			BuffColor = stat.BuffColor,
			TextColor3 = stat.TextColor3,
			PulseColor3 = stat.PulseColor3,
			Tooltip = getTooltipData(stat, i, props),
			IsVertical = props.IsVertical,
			Continuous = stat.Continuous,
			LayoutOrder = i,
			Transparency = props.Transparency
		})
	end

	local current = useRef({ stats = nil, token = 0 }).current
	local animationSnapshot = getAnimationSnapshot(props.Stats or {})

	if current.stats == nil or not tbl.deepCompare(current.stats, animationSnapshot) then
		current.stats = tbl.deepClone(animationSnapshot)
		current.token += 1
	end

	local v, v2 = useSpring({
		start = #props.Stats * 24 + 46,
		speed = 25,
		damper = 0.8
	})

	local v3, v4 = useSpring({ start = 0, speed = 20, damper = 0.7 })

	useEffect(function()
		v4({ force = 1 })
	end, { current.token })

	local v5, v6 = useBinding(1)
	local v7 = useRef(nil)

	return createElement(Container, {
		Size = joinBindings({ v, v5 }):map(function(list)
			local item = list[1]
			local item2 = list[2]
			local v8 = (item2 <= 0 or item2 ~= item2) and 1 or item2

			return UDim2.new(props.Size.X.Scale, props.Size.X.Offset, 0, item / v8 + 10)
		end),
		Position = v3:map(function(p)
			return props.Position + UDim2.fromOffset(0, 500 * (p * 2))
		end),
		AnchorPoint = props.AnchorPoint,
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.2,
		LayoutOrder = props.LayoutOrder,
		Visible = props.Visible == nil or props.Visible,
		Transparency = props.Transparency,
		CornerRadius = 4,
		StrokeColor = Color3.fromRGB(90, 90, 90),
		StrokeThickness = 2,
		[React.Change.AbsoluteSize] = function(p)
			local offset = p.Size.Y.Offset

			if offset <= 0 then
				return
			end

			local v8 = p.AbsoluteSize.Y / offset
			updateBindingIfChanged(v5, v6, (v8 <= 0 or v8 ~= v8) and 1 or v8, 0.001) -- inferred equivalent call
		end
	}, {
		uiListLayout = createElement("UIListLayout", {
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 3),
			[React.Change.AbsoluteContentSize] = function(p)
				local y = p.AbsoluteContentSize.Y

				if v7.current and math.abs(v7.current - y) <= 0.5 then
					return
				end

				v7.current = y
				v2({ target = y })
			end
		}),
		uiPadding = createElement("UIPadding", {
			PaddingTop = UDim.new(0, 4),
			PaddingBottom = UDim.new(0, 4),
			PaddingLeft = UDim.new(0, 4),
			PaddingRight = UDim.new(0, 4)
		}),
		titleText = createElement(Container, {
			Size = UDim2.new(0.7, 0, 0, props.TitleHeight or 28),
			LayoutOrder = 1
		}, {
			statsText = createElement(TextLabel, {
				Size = props.TitleTextSize or UDim2.fromScale(0.9, 0.625),
				Position = UDim2.fromScale(0.5, 0.05),
				AnchorPoint = Vector2.new(0.5, 0),
				Text = props.Title or "STATS",
				FontWeight = "Bold",
				StrokeColor = Color3.fromRGB(0, 0, 0),
				StrokeThickness = 2,
				Transparency = props.Transparency
			}),
			underscoreFrame = props.ShowUnderline ~= false and createElement(Container, {
				Size = UDim2.new(1.2, 0, 0, 2),
				Position = UDim2.fromScale(0.5, 0.85),
				AnchorPoint = Vector2.new(0.5, 1),
				BackgroundColor3 = Color3.fromRGB(109, 109, 109),
				BackgroundTransparency = 0,
				Transparency = props.Transparency
			})
		}),
		statEntries = createElement(React.Fragment, {}, children)
	})
end, function(data, data2)
	local v = tbl.deepCompare(data.Stats, data2.Stats)

	if v then
		if
			data.Visible == data2.Visible
			and data.Title == data2.Title
			and data.TitleHeight == data2.TitleHeight
			and data.TitleTextSize == data2.TitleTextSize
			and data.ShowUnderline == data2.ShowUnderline
			and data.ShowTooltips == data2.ShowTooltips
			and data.TooltipsEnabled == data2.TooltipsEnabled
			and data.TooltipName == data2.TooltipName
		then
			return data.IsVertical == data2.IsVertical
		end

		return false
	end

	return v
end)