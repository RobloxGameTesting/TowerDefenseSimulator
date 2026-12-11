local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local PVPConstants = require(ReplicatedStorage.Shared.Modules.PVPConstants)
local React = require(ReplicatedStorage.Shared.UI.React)

local useRef = React.useRef
local useState = React.useState
local createElement = React.createElement
local memo = React.memo

local Fragment = React.Fragment
local Change = React.Change

local PVPRewards = require(script.PVPRewards)

local v = {
	[PVPConstants.RANK_DIFFICULTIES.PVP_lowRanks.Min] = "rbxassetid://96068039844843",
	[PVPConstants.RANK_DIFFICULTIES.PVP_midRanks.Min] = "rbxassetid://111007445869339",
	[PVPConstants.RANK_DIFFICULTIES.PVP_highRanks.Min] = "rbxassetid://88240765692605"
}

local v2 = {
	[PVPConstants.RANK_DIFFICULTIES.PVP_lowRanks.Min] = "Basic Arena",
	[PVPConstants.RANK_DIFFICULTIES.PVP_midRanks.Min] = "Molten Arena",
	[PVPConstants.RANK_DIFFICULTIES.PVP_highRanks.Min] = "Fallen Arena"
}

local function getArenaData(min: number)
	local image = ""
	local name = ""

	if min <= PVPConstants.RANK_DIFFICULTIES.PVP_lowRanks.Max then
		image = v[PVPConstants.RANK_DIFFICULTIES.PVP_lowRanks.Min]
		name = v2[PVPConstants.RANK_DIFFICULTIES.PVP_lowRanks.Min]
	elseif
		PVPConstants.RANK_DIFFICULTIES.PVP_lowRanks.Min < min
		and min <= PVPConstants.RANK_DIFFICULTIES.PVP_midRanks.Max
	then
		image = v[PVPConstants.RANK_DIFFICULTIES.PVP_midRanks.Min]
		name = v2[PVPConstants.RANK_DIFFICULTIES.PVP_midRanks.Min]
	elseif PVPConstants.RANK_DIFFICULTIES.PVP_midRanks.Min <= min then
		image = v[PVPConstants.RANK_DIFFICULTIES.PVP_highRanks.Min]
		name = v2[PVPConstants.RANK_DIFFICULTIES.PVP_highRanks.Min]
	end

	return { Image = image, Name = name }
end

local function fn(image: string, name: string, layoutOrder: number)
	return createElement(
		"Frame",
		{ Size = UDim2.fromScale(1, 0.015), BackgroundTransparency = 1, LayoutOrder = layoutOrder },
		{
			ArenaImage = createElement("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, 0),
				Size = UDim2.fromScale(2.5, 2.5),
				Image = image,
				ImageTransparency = 0,
				ZIndex = 1
			}, {
				{
					uiAspectRatio = createElement("UIAspectRatioConstraint", {
						AspectRatio = 256 / 97
					})
				}
			}),
			UserRankLabel = React.createElement("TextLabel", {
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.fromScale(0.5, 1),
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 0.5),
				FontFace = Font.fromName("Montserrat", Enum.FontWeight.ExtraBold),
				TextScaled = true,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				ZIndex = 3,
				Text = name
			}, {
				UIStroke = React.createElement("UIStroke", {
					Color = Color3.fromRGB(0, 0, 0),
					Transparency = 0.75,
					Thickness = 2
				}),
				UIGradient = React.createElement("UIGradient", {
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromRGB(144, 220, 255)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255))
					}),
					Rotation = -90
				})
			})
		}
	)
end

local function fn2(layoutOrder: number)
	return createElement("Frame", {
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundTransparency = 1,
		LayoutOrder = layoutOrder
	})
end

local v3 = memo(function(props)
	local visible = props.Visible
	local transparency = props.Transparency

	local rank = tonumber(props.rank or "") or 0
	local scrollRef = props.scrollRef

	local rewards = props.rewards or {}
	local completedRanks = props.completedRanks or {}
	local children = {}
	local count = 0
	local count2 = 0

	for k, v3 in PVPConstants.RANK_DATA do
		local layoutOrder = tonumber(k) * 10

		if k == Enum2.Rank.Unranked then
			continue
		end

		local arenaData = getArenaData(v3.RankRange.Min)

		if arenaData and not children[arenaData.Name] and v2[v3.RankRange.Min] then
			children[arenaData.Name] = fn(arenaData.Image, arenaData.Name, layoutOrder - 1)
		end

		local completed = table.find(completedRanks, k) ~= nil
		local selected = not completed

		if selected then
			local v4 = rank + 1
			selected = layoutOrder / 10 <= v4
		end

		count += 1
		children[v3.Name] = createElement(PVPRewards, {
			LayoutOrder = layoutOrder,
			Transparency = transparency,
			Visible = visible,
			Size = UDim2.fromScale(1, 1),
			selected = selected,
			completed = completed,
			rankRange = v3.RankRange,
			level = v3.Name,
			levelIcon = v3.Icon,
			rewards = rewards[k],
			scrollRef = scrollRef,
			rankMin = v3.RankRange.Min,
			rankMax = v3.RankRange.Max,
			arenaImage = getArenaData(v3.RankRange.Min).Image
		})

		count2 += 1
	end

	table.insert(children, fn2(-2))
	table.insert(children, fn2(100000))

	return createElement(Fragment, nil, children)
end)

local function RankRewards(props)
	local items = props.items or {}
	local rank = props.rank or ""

	local v4 = useRef()
	local state, setState = useState(UDim2.new())

	return createElement(
		"CanvasGroup",
		{
			AnchorPoint = Vector2.new(1, 1),
			Position = props.Position,
			Size = UDim2.fromScale(0.5, 0.7),
			BackgroundTransparency = 1
		},
		{
			uiGradient = createElement("UIGradient", {
				Rotation = 90,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.1, 0),
					NumberSequenceKeypoint.new(0.9, 0),
					NumberSequenceKeypoint.new(1, 1)
				})
			}),
			scrollingFrame = createElement("ScrollingFrame", {
				AutomaticCanvasSize = Enum.AutomaticSize.None,
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				CanvasSize = state,
				ScrollBarImageColor3 = Color3.fromRGB(54, 54, 54),
				ScrollBarImageTransparency = 0,
				ScrollBarThickness = 5,
				Selectable = false,
				ScrollingDirection = Enum.ScrollingDirection.Y,
				Size = UDim2.new(1, 0, 1, 0),
				ZIndex = props.ZIndex or 2,
				ref = v4
			}, {
				uiListLayout = createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Bottom,
					Padding = UDim.new(0.025, 0),
					[Change.AbsoluteContentSize] = function(p)
						local y = p.AbsoluteContentSize.Y
						setState(UDim2.new(0, 0, 0, y))
					end
				}),
				content = createElement(v3, {
					rank = rank,
					items = items,
					scrollRef = v4,
					rewards = props.rewards,
					completedRanks = props.completedRanks or {},
					Transparency = props.Transparency,
					Visible = props.Visible
				})
			})
		}
	)
end

return RankRewards