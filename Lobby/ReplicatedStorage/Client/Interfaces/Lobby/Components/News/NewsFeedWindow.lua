local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Button = require(ReplicatedStorage.Client.Interfaces.Components.Button)
local IconButton = require(ReplicatedStorage.Client.Interfaces.Components.IconButton)
local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)

local MinimizeContainer = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.News.MinimizeContainer)

local NewsfeedBanner = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.News.NewsfeedBanner)

local PurchasePrompt = require(ReplicatedStorage.Client.Interfaces.Universal.Components.PurchasePrompt)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local SectionDivider = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.News.SectionDivider)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)
local Timestamps = require(ReplicatedStorage.Shared.Modules.Timestamps)
local UltimateList = require(ReplicatedStorage.Packages.UltimateList)

local useMediaQuery = require(ReplicatedStorage.Client.Interfaces.Hooks.useMediaQuery)

local DataSources = UltimateList.DataSources
local Dimensions = UltimateList.Dimensions
local Renderers = UltimateList.Renderers
local ScrollingFrame = UltimateList.Components.ScrollingFrame

local Tween = ReactFlow.Tween
local useGroupAnimation = ReactFlow.useGroupAnimation
local useAnimation = ReactFlow.useAnimation

local Change = React.Change
local createElement = React.createElement
local useState = React.useState
local useEffect = React.useEffect
local useMemo = React.useMemo
local useCallback = React.useCallback
local memo = React.memo

local News = ReplicatedStorage.Client.Interfaces.Lobby.Components.News

local v = utf8.char(127925)

local v2 = {
	Color3.new(253 / 255, 41 / 255, 67 / 255),
	Color3.new(1 / 255, 162 / 255, 1),
	Color3.new(2 / 255, 184 / 255, 87 / 255),
	BrickColor.new("Bright violet").Color,
	BrickColor.new("Bright orange").Color,
	BrickColor.new("Bright yellow").Color,
	BrickColor.new("Light reddish violet").Color,
	BrickColor.new("Brick yellow").Color
}

local function getUpdateValue(value)
	local updateValue = 0

	for i = 1, #value do
		local v3 = string.byte((string.sub(value, i, i)))
		local v4 = #value - i + 1

		if #value % 2 == 1 then
			v4 -= 1
		end

		if v4 % 4 >= 2 then
			v3 = -v3
		end

		updateValue += v3
	end

	return updateValue
end

local function computeUpdateColor(updateTitle) -- 1 equivalent call inferred from this helper
	return v2[(getUpdateValue(updateTitle) + 0) % #v2 + 1]
end

local function getContentItemCount(p) -- 1 equivalent call inferred from this helper
	local contentItemCount = 0

	if not p then
		return contentItemCount
	end

	for _, section in p.Sections do
		contentItemCount += #section.Content
	end

	return contentItemCount
end

local function createNewsContentElement(p, layoutOrder: number, transparency, purchasePrompt)
	local child = News:FindFirstChild(p.Type)

	if not child then
		return nil
	end

	local module = require(child)
	local clone = table.clone(p.Props or {})
	local minimize = clone.Minimize
	clone.Minimize = nil
	clone.LayoutOrder = layoutOrder
	clone.Transparency = transparency

	if p.Type == "ShopPurchaseButton" then
		clone.purchasePrompt = purchasePrompt
	end

	local v3

	if p.Type == "Commerce" then
		v3 = {}

		for k, v4 in clone.Content or {} do
			v3[`content{k}`] = createNewsContentElement(v4, k, transparency, purchasePrompt)
		end

		clone.Content = nil
	end

	local content = createElement(module, clone, v3)

	if typeof(minimize) == "number" and minimize > 0 and minimize < 1 then
		return (createElement(MinimizeContainer, { LayoutOrder = layoutOrder, Minimize = minimize }, {
			content = content
		}))
	end

	return content
end

local v3 = memo(function(props)
	local backgroundColor = computeUpdateColor(props.updateTitle) -- inferred equivalent call

	return createElement("Frame", {
		BackgroundColor3 = backgroundColor,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		BackgroundTransparency = props.transparency,
		LayoutOrder = props.layoutOrder,
		Position = props.position,
		Size = props.size or UDim2.new(1, 0, 0, 80)
	}, {
		button = createElement(Button, {
			Size = UDim2.fromScale(1, 1),
			BackgroundIcon = "",
			Clicked = function()
				if props.clicked then
					props.clicked(props.version)
				end
			end
		}),
		title = createElement(TextLabel, {
			AnchorPoint = Vector2.new(1, 0.5),
			FontWeight = "Bold",
			Position = UDim2.fromScale(0.974, 0.3),
			Size = UDim2.fromScale(0.9, 0.4),
			Text = props.updateTitle or `{v} DJ Rework {v}`,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextXAlignment = Enum.TextXAlignment.Right,
			TextTransparency = props.transparency,
			StrokeThickness = 2,
			StrokeTransparency = props.transparency
		}, {
			textSizeConstraint = createElement("UITextSizeConstraint", { MaxTextSize = 27 })
		}),
		frame = createElement(ImageLabel, {
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Image = props.imageId or "rbxassetid://138924286251630",
			ScaleType = Enum.ScaleType.Crop,
			Size = UDim2.fromScale(0.7, 1),
			ZIndex = 0,
			BackgroundTransparency = 1,
			ImageTransparency = props.transparency
		}, {
			gradient = createElement("UIGradient", {
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.35, 0),
					NumberSequenceKeypoint.new(1, 1)
				})
			}),
			corner = createElement("UICorner")
		}),
		version = createElement(TextLabel, {
			AnchorPoint = Vector2.new(1, 0.5),
			FontWeight = "SemiBold",
			Position = UDim2.fromScale(0.974, 0.7),
			Size = UDim2.fromScale(0.9, 0.3),
			Text = props.version or "v1.25.0",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextTransparency = props.transparency,
			TextXAlignment = Enum.TextXAlignment.Right,
			StrokeThickness = 2,
			StrokeTransparency = props.transparency
		}),
		corner = createElement("UICorner"),
		stroke = createElement("UIStroke", {
			Color = backgroundColor:Lerp(Color3.new(0), 0.6),
			Thickness = 2,
			Transparency = props.transparency
		})
	})
end)

local function useResolvedTimestamps(sections, visible: boolean)
	local state, setState = useState(Timestamps.now)

	local v4 = useMemo(function()
		local v4 = math.max(state, Timestamps.now())
		local content, hasRelative = Timestamps.resolveContent(sections, v4)

		return { sections = content, hasRelative = hasRelative }
	end, { sections, state })

	local hasRelative = visible and v4.hasRelative

	useEffect(function()
		if not hasRelative then
			return
		end

		setState(Timestamps.now())

		local thread = task.spawn(function()
			while true do
				task.wait(30)
				setState(Timestamps.now())
			end
		end)

		return function()
			task.cancel(thread)
		end
	end, { hasRelative })

	return v4.sections
end

local function NewsFeedWindow(props)
	local visible = props.visible ~= false

	local state, setState = useState(UDim2.new())
	local state2, setState2 = useState({
		Count = 3,
		Visible = visible,
		Version = props.selectedVersion
	})

	local v4 = not useMediaQuery("xxlarge")
	local v5 = not useMediaQuery("large")
	local udim

	if v5 then
		udim = UDim2.fromScale(1, 1)
	elseif v4 then
		udim = UDim2.fromScale(0.7, 0.7)
	else
		udim = UDim2.fromScale(0.65, 0.65)
	end

	local v6, v7 = useGroupAnimation({
		enable = useAnimation({
			transparency = Tween({ target = 0, info = TweenInfo.new(0.2) }),
			position = Tween({ target = UDim2.fromScale(0.5, 0.5), info = TweenInfo.new(0.2) })
		}),
		disable = useAnimation({
			transparency = Tween({ target = 1, info = TweenInfo.new(0.2) }),
			position = Tween({ target = UDim2.fromScale(0.5, 0.6), info = TweenInfo.new(0.2) })
		})
	}, { transparency = 1, position = UDim2.fromScale(0.5, 0.6) })

	local v8 = props.useLatest == nil or props.useLatest
	local v9 = nil

	for _, v10 in props.newsFeed do
		if v10.Version == props.selectedVersion then
			v9 = v10
			break
		end
	end

	local v10 = v9 or props.newsFeed[1]

	local sections = useResolvedTimestamps(v10.Sections, visible)
	local contentItemCount = getContentItemCount(v10) -- inferred equivalent call
	local v11

	if state2.Version == props.selectedVersion and state2.Visible == visible then
		v11 = state2.Count
	else
		v11 = math.min(3, contentItemCount)
	end

	local v12 = useMemo(function()
		local result = {}

		for k, v12 in props.newsFeed do
			if k ~= 1 or v8 then
				table.insert(result, {
					ImageId = v12.ImageId,
					Index = k,
					Key = v12.Version,
					Title = v12.Title,
					Version = v12.Version
				})
			end
		end

		return result
	end, { props.newsFeed, v8 })

	local dataSource = useMemo(function()
		return DataSources.array(v12)
	end, { v12 })

	local dimensions = useMemo(function()
		return Dimensions.getter(function(_, p)
			return {
				size = UDim2.new(1, 0, 0, 88),
				position = UDim2.fromOffset(0, 8 + (p - 1) * 88)
			}
		end)
	end, {})

	local renderer = useMemo(function()
		return Renderers.byState(function(props2)
			return createElement(v3, {
				clicked = props.onSectionClicked,
				imageId = "rbxassetid://" .. props2.ImageId,
				layoutOrder = props2.Index,
				position = UDim2.fromOffset(8, 0),
				size = UDim2.new(1, -16, 0, 80),
				transparency = v6.transparency,
				updateTitle = props2.Title,
				version = props2.Version
			})
		end)
	end, { props.onSectionClicked, v6.transparency })

	local getKey = useCallback(function(p)
		return p.Key
	end, {})

	local v13 = {}

	for k, v14 in sections do
		if v11 <= 0 then
			break
		end

		local count = 0
		local newsContentElements = {}

		for _, v15 in v14.Content do
			if v11 <= 0 then
				break
			end

			if not (v15.Type ~= "Commerce" or props.commerceEnabled) then
				continue
			end

			local newsContentElement = createNewsContentElement(v15, count, v6.transparency, props.purchasePrompt)

			if not newsContentElement then
				continue
			end

			table.insert(newsContentElements, newsContentElement)
			count += 1
			v11 -= 1
		end

		if not (#newsContentElements > 0) then
			continue
		end

		local content = createElement(SectionDivider, {
			SectionName = v14.Name,
			LayoutOrder = k,
			Content = newsContentElements,
			Transparency = v6.transparency
		})

		local minimize = v14.Minimize

		if typeof(minimize) == "number" and minimize > 0 and minimize < 1 then
			content = createElement(MinimizeContainer, { LayoutOrder = k, Minimize = minimize }, {
				content = content
			})
		end

		table.insert(v13, content)
	end

	useEffect(function()
		v7(visible and "enable" or "disable")
	end, { visible })

	useEffect(function()
		if not visible then
			setState2({ Count = 3, Visible = false, Version = props.selectedVersion })

			return
		end

		local count = math.min(3, contentItemCount)
		setState2({ Count = count, Visible = true, Version = props.selectedVersion })

		if contentItemCount <= count then
			return
		end

		local flag = false
		local thread = task.spawn(function()
			while not flag and count < contentItemCount do
				RunService.Heartbeat:Wait()

				if flag then
					break
				end

				count = math.min(count + 1, contentItemCount)
				setState2({ Count = count, Visible = true, Version = props.selectedVersion })
			end
		end)

		return function()
			flag = true

			if thread then
				task.cancel(thread)
			end
		end
	end, { props.selectedVersion, visible, contentItemCount })

	local v14 = {
		Size = udim,
		Position = props.position or UDim2.fromScale(0.5, 0.5),
		AnchorPoint = props.anchorPoint or Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(8, 8, 8),
		BorderSizePixel = 0,
		BackgroundTransparency = v6.transparency:map(function(p)
			return math.map(p, 0, 1, 0.2, 1)
		end),
		Visible = v6.transparency:map(function(p): boolean
			return p < 1
		end)
	}

	local children = {
		aspectRatio = not v5 and createElement("UIAspectRatioConstraint", { AspectRatio = 1.44 }),
		maxSize = not v5 and createElement("UISizeConstraint", { MaxSize = Vector2.new(932, 639) }),
		scale = createElement("UIScale", {
			Scale = props.scale or 1
		}),
		corner = not v5 and createElement("UICorner"),
		closeButton = 0,
		dropShadow = 0,
		updateTitle = 0,
		updateContainer = 0,
		container = 0
	}
	local v15 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json"),
		Position = 0,
		Size = 0,
		Color = 0,
		Transparency = 0,
		Clicked = 0
	}
	local position

	if v5 then
		position = UDim2.fromScale(0.93, 0.045)
	else
		position = UDim2.fromScale(1.04, 0.045)
	end

	v15.Position = position

	v15.Size = UDim2.fromScale(0.07, 0.09)
	v15.Color = Color3.fromRGB(255, 60, 60)
	v15.Transparency = v6.transparency
	v15.Clicked = props.closed
	children.closeButton = createElement(IconButton, v15, {
		aspectRatio = createElement("UIAspectRatioConstraint", { AspectRatio = 1 })
	})

	children.dropShadow = createElement(ImageLabel, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(27, 42, 53),
		Image = "rbxassetid://9239716855",
		ImageTransparency = v6.transparency:map(function(p)
			return math.map(p, 0, 1, 0.2, 1)
		end),
		Position = UDim2.fromScale(0.5, 0.5),
		ScaleType = Enum.ScaleType.Slice,
		Size = UDim2.new(1, 14, 1, 14),
		SliceCenter = Rect.new(14, 14, 64, 24),
		ZIndex = -1
	})

	children.updateTitle = createElement("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(0.343, 0.1)
	}, {
		textLabel = createElement(TextLabel, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			FontWeight = "Bold",
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.9, 0.6),
			Text = "All Updates",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextSize = 14,
			TextWrapped = true,
			TextTransparency = v6.transparency,
			StrokeThickness = 2,
			StrokeTransparency = v6.transparency
		})
	})

	children.updateContainer = createElement(
		"Frame",
		{
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(0.343, 0.9),
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromScale(0, 1)
		},
		{
			list = createElement(ScrollingFrame, {
				dataSource = dataSource,
				dimensions = dimensions,
				direction = "y",
				getKey = getKey,
				renderer = renderer,
				native = {
					BackgroundTransparency = v6.transparency:map(function(p)
						return math.map(p, 0, 1, 0.95, 1)
					end),
					BorderSizePixel = 0,
					BackgroundColor3 = Color3.new(1, 1, 1),
					ScrollBarThickness = 0,
					ScrollBarImageTransparency = v6.transparency,
					ScrollingDirection = Enum.ScrollingDirection.Y
				}
			})
		}
	)

	children.container = createElement("ScrollingFrame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(0.647, 1),
		Position = UDim2.fromScale(0.343, 0),
		BottomImage = "",
		ScrollBarImageColor3 = Color3.fromRGB(202, 202, 202),
		ScrollBarThickness = 8,
		ZIndex = 0,
		BorderSizePixel = 0,
		ScrollBarImageTransparency = v6.transparency,
		TopImage = "",
		CanvasSize = state
	}, {
		listLayout = createElement("UIListLayout", {
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			[Change.AbsoluteContentSize] = function(p)
				local y = p.AbsoluteContentSize.Y
				setState(UDim2.fromOffset(0, y))
			end
		}),
		padding = createElement("UIPadding", {
			PaddingRight = UDim.new(0.05, 0),
			PaddingLeft = UDim.new(0.025, 0)
		}),
		mainBanner = createElement(NewsfeedBanner, {
			Size = UDim2.new(0.923, 0, 0, 161),
			Title = v10.Title,
			Version = v10.Version,
			ImageId = v10.ImageId,
			Transparency = v6.transparency
		}),
		bin = createElement(
			"Frame",
			{
				LayoutOrder = 1,
				BackgroundTransparency = 1,
				AutomaticSize = Enum.AutomaticSize.Y,
				Size = UDim2.fromScale(1, 0)
			},
			{
				listLayout = createElement("UIListLayout", {
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					Padding = UDim.new(0, 16),
					SortOrder = Enum.SortOrder.LayoutOrder
				}),
				createElement(React.Fragment, nil, v13)
			}
		)
	})
	return createElement("Frame", v14, children)
end

return function(p)
	return createElement(PurchasePrompt, {
		enabled = p.visible ~= false,
		render = function(purchasePrompt)
			local clone = table.clone(p)
			clone.purchasePrompt = purchasePrompt
			return createElement(NewsFeedWindow, clone)
		end
	})
end