local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)
local React = require(ReplicatedStorage.Shared.UI.React)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)
local Timestamps = require(ReplicatedStorage.Shared.Modules.Timestamps)
local useReactBindings = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBindings)

local createElement = React.createElement
local useRef = React.useRef
local useBinding = React.useBinding

local function map(p: number, p2: number, p3: number, p4: number, p5: number) -- 2 equivalent calls inferred from this helper
	return (p - p2) / (p3 - p2) * (p5 - p4) + p4
end

return function(props)
	local ref = useRef(nil)
	local v, v2 = useBinding(false)

	useReactBindings(function(p)
		if ref.current then
			if p then
				ref.current:Play()
			else
				ref.current:Pause()
			end
		end
	end, { v }, { ref, props.Video })

	useReactBindings(function(p)
		v2(p and p == 0)
	end, { props.Transparency }, { ref, props.Video })

	local v3 = {
		Size = props.Size or UDim2.fromScale(0.919, 0),
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 1,
		LayoutOrder = props.LayoutOrder,
		AutomaticSize = Enum.AutomaticSize.Y
	}
	local children = {
		uiList = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 8)
		}),
		text = props.Text and createElement(TextLabel, {
			Size = UDim2.fromScale(1, 0),
			Text = Timestamps.resolve(props.Text, Timestamps.now()),
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 20,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Top,
			TextWrapped = true,
			TextScaled = false,
			TextTransparency = props.Transparency,
			FontWeight = "SemiBold",
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = 1,
			RichText = true
		}, {
			uiPadding = createElement("UIPadding", {
				PaddingLeft = UDim.new(0, 8),
				PaddingRight = UDim.new(0, 8)
			})
		}),
		holder = not props.Text and createElement("Frame", {
			BorderSizePixel = 0,
			BackgroundTransparency = 1,
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 1)
		}),
		icon = 0,
		divider = 0
	}

	local v4 = {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 242),
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.fromScale(1, 0.5),
		Video = "rbxassetid://" .. props.Video,
		LayoutOrder = 0,
		Looped = true,
		Volume = 0,
		ref = ref
	}

	local children2 = {
		uiCorner = createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
		gradient = 0,
		dropShadow = 0
	}
	local transparency

	if props.Transparency then
		transparency = props.Transparency:map(function(p)
			return NumberSequence.new(p)
		end)
	else
		transparency = NumberSequence.new(0)
	end

	children2.gradient = createElement("UIGradient", { Transparency = transparency })

	children2.dropShadow = createElement(ImageLabel, {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 14, 1, 14),
		Image = "rbxassetid://9239716855",
		ImageTransparency = not props.Transparency and 0.2 or props.Transparency:map(function(p)
			return map(p, 0, 1, 0.2, 1) -- inferred equivalent call
		end),
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(14, 14, 64, 24)
	})
	children.icon = createElement("VideoFrame", v4, children2)

	children.divider = createElement("Frame", {
		BackgroundTransparency = not props.Transparency and 0.4 or props.Transparency:map(function(p)
			return map(p, 0, 1, 0.4, 1) -- inferred equivalent call
		end),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		Size = UDim2.new(1, 0, 0, 1),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 2
	}, {
		gradient = createElement("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.2, 0),
				NumberSequenceKeypoint.new(0.8, 0),
				NumberSequenceKeypoint.new(1, 1)
			})
		})
	})
	return createElement("Frame", v3, children)
end