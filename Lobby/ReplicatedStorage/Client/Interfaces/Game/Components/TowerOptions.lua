local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local React = require(ReplicatedStorage.Shared.UI.React)
local Tooltip = require(ReplicatedStorage.Client.Interfaces.Components.Tooltip)
local TowerUpgradeUtils = require(ReplicatedStorage.Shared.Modules.TowerUpgradeUtils)
require(ReplicatedStorage.Client.Interfaces.Hooks.useEvent)
local useReactBinding = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBinding)
local Event = React.Event

local createElement = React.createElement
local useBinding = React.useBinding

local useRef = React.useRef
local useEffect = React.useEffect
local useCallback = React.useCallback

local color = Color3.fromRGB(126, 255, 87)

local function TowerOption(props)
	local callback = props.Callback

	return createElement("TextButton", {
		FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json"),
		Text = "",
		TextColor3 = Color3.fromRGB(0, 0, 0),
		TextSize = 14,
		BackgroundColor3 = Color3.fromRGB(29, 29, 29),
		BackgroundTransparency = 0.25,
		LayoutOrder = props.LayoutOrder,
		Size = UDim2.fromOffset(65, 65),
		Visible = props.Visible,
		[Event.MouseButton1Up] = useCallback(function()
			if callback then
				callback()
			end
		end, { callback })
	}, {
		uIStroke = createElement("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = Color3.fromRGB(255, 255, 255)
		}),
		uICorner = createElement("UICorner"),
		tooltip = props.Tooltip and createElement(Tooltip, props.Tooltip),
		icon = createElement("ImageLabel", {
			Image = `rbxassetid://{props.Icon or 0}`,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1)
		}, {
			aspectRatio = createElement("UIAspectRatioConstraint"),
			uICorner = createElement("UICorner")
		}),
		title = createElement("TextLabel", {
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Text = props.DisplayText or props.Name or "",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextSize = 10,
			TextWrapped = true,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 1),
			Size = UDim2.fromScale(1.2, 0.3),
			ZIndex = 2
		}, {
			uIStroke1 = createElement("UIStroke", { Thickness = 3, Transparency = 0.5 })
		}),
		selected = createElement("ImageLabel", {
			Image = props.Selected and "rbxassetid://15303988233" or props.Locked and "rbxassetid://1197061307" or "",
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.new(1, -4, 0, 0),
			Size = UDim2.fromOffset(24, 24),
			ZIndex = 90
		})
	})
end

local function TowerOptions(props)
	local level = props.Level or 0
	local icon = props.Icon or 28591139
	local tooltipKey = props.TooltipKey or "1"

	local children = {}
	local count = 0

	local cooldownStart = props.CooldownStart
	local cooldownInterval = props.CooldownInterval
	local cooldownSync = props.CooldownSync or workspace:GetServerTimeNow()
	local v

	if cooldownStart == nil then
		v = false
	else
		v = cooldownInterval ~= nil
	end

	local v2, v3 = useReactBinding(cooldownSync)
	local v4 = useRef(0)
	local mapped = v2:map(function(p)
		local v5 = cooldownInterval or 0.01
		return 1 - p % v5 / v5
	end)

	useEffect(function()
		if not v then
			return
		end

		v3(cooldownSync - cooldownStart)
		v4.current = 0

		local heartbeatConnection = RunService.Heartbeat:Connect(function(dt: number)
			v4.current += dt * GameState.TimeScale

			if v4.current < 1 / 30 then
				return
			end

			local current = v4.current
			v4.current = 0
			v3(v2:getValue() + current)
		end)

		return function()
			if heartbeatConnection.Connected then
				heartbeatConnection:Disconnect()
			end
		end
	end, { v, cooldownStart, cooldownInterval, v3 })

	for k, v5 in props.Values or {} do
		local locked = level < (v5.Level or 0) or not TowerUpgradeUtils.matchesPath(v5, props.Path)
		local selected = props.Selected == v5.Value
		local displayText = v5.DisplayText or v5.Name

		if selected and v5.Icon then
			icon = v5.Icon
		end

		if v5.Tooltip and not v5.Tooltip.Name then
			v5.Tooltip.Name = `{v5.Name}TowerOption{tooltipKey}`
		end

		local displayText2 = v5.Tooltip and not v5.DisplayText and "" or displayText

		children[k] = createElement(TowerOption, {
			Locked = locked,
			LayoutOrder = count,
			Name = v5.Name,
			DisplayText = displayText2,
			Icon = v5.Icon,
			Level = v5.Level,
			Value = v5.Value,
			Tooltip = v5.Tooltip,
			Selected = selected,
			Callback = function()
				if locked then
					return
				end

				if props.Callback then
					props.Callback(v5)
				end
			end
		})

		count += 1
	end

	local v5 = {
		Size = UDim2.fromOffset(0, 80),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		LayoutOrder = props.LayoutOrder,
		Visible = props.Selected ~= nil
	}

	local v6 = {
		BackgroundColor3 = Color3.fromRGB(39, 39, 39),
		BackgroundTransparency = 0.5,
		LayoutOrder = 10,
		Size = UDim2.fromOffset(78, 78)
	}

	local v7 = {
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Transparency = v and 0 or 0.5,
		Thickness = v and 3 or nil,
		Color = 0
	}
	local color2

	if v then
		color2 = color
	end

	v7.Color = color2
	local gradient

	if v then
		gradient = createElement("UIGradient", {
			Color = mapped:map(function(p)
				local colorSequenceKeypoint = ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255))
				local colorSequenceKeypoint2

				if p + 0.005 < 1 then
					colorSequenceKeypoint2 = ColorSequenceKeypoint.new(p, Color3.fromRGB(255, 255, 255))
				else
					colorSequenceKeypoint2 = ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255))
				end

				local colorSequenceKeypoint3

				if p + 0.005 < 1 then
					colorSequenceKeypoint3 = ColorSequenceKeypoint.new(p + 0.005, Color3.fromRGB(0, 0, 0))
				end

				local v8

				if p + 0.005 < 1 then
					v8 = ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0))
				end

				return ColorSequence.new({
					colorSequenceKeypoint,
					colorSequenceKeypoint2,
					colorSequenceKeypoint3,
					v8
				})
			end),
			Offset = Vector2.new(0, -0.01),
			Rotation = 90
		})
	end

	local children2 = {
		uIStroke = createElement("UIStroke", v7, { gradient = gradient }),
		uICorner = createElement("UICorner"),
		icon = createElement("ImageLabel", {
			Image = `rbxassetid://{icon}`,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1)
		}, {
			aspectRatio = createElement("UIAspectRatioConstraint"),
			uICorner = createElement("UICorner")
		}),
		title = 0
	}

	local v8 = {
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
		Text = 0,
		TextColor3 = 0,
		TextScaled = true,
		TextSize = 10,
		TextWrapped = true,
		AnchorPoint = 0,
		BackgroundColor3 = 0,
		BackgroundTransparency = 1,
		Position = 0,
		Size = 0,
		ZIndex = 2
	}
	local text

	if v then
		text = mapped:map(function(p)
			return (tostring((math.ceil(p * cooldownInterval))))
		end)
	else
		text = props.Name or ""
	end

	v8.Text = text

	v8.TextColor3 = Color3.fromRGB(255, 255, 255)

	v8.AnchorPoint = Vector2.new(0.5, 0.5)
	v8.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

	v8.Position = UDim2.fromScale(0.5, 1)
	v8.Size = UDim2.fromScale(1.2, 0.3)
	children2.title = createElement("TextLabel", v8, {
		uIStroke1 = createElement("UIStroke", { Thickness = 3, Transparency = 0.5 })
	})
	return createElement("Frame", v5, {
		header = createElement("Frame", v6, children2),
		content = createElement("Frame", {
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.new(0, 88, 0, 0),
			Size = UDim2.fromScale(0, 1)
		}, {
			uIListLayout = createElement("UIListLayout", {
				Padding = UDim.new(0, 8),
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Top,
				HorizontalAlignment = Enum.HorizontalAlignment.Center
			}),
			buttons = React.createElement(React.Fragment, {}, children)
		})
	})
end

return TowerOptions