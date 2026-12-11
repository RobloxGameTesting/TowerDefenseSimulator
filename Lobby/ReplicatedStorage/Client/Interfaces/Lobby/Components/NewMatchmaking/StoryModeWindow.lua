local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ClientAtoms = require(ReplicatedStorage.Shared.Modules.ClientAtoms)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local ActionButton = require(ReplicatedStorage.Client.Interfaces.Components.ActionButton)
local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)
local MatchmakingDropShadow = require(script.Parent.MatchmakingDropShadow)
local MatchmakingModel = require(script.Parent.MatchmakingModel)
local MatchmakingStyle = require(script.Parent.MatchmakingStyle)
local StoryModeRewardTile = require(script.Parent.StoryModeRewardTile)
local StoryTile = require(script.Parent.StoryTile)
local SuggestedTower = require(script.Parent.SuggestedTower)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)
local TextMarquee = require(ReplicatedStorage.Client.Interfaces.Universal.Components.TextMarquee)
local Tooltip = require(ReplicatedStorage.Client.Interfaces.Components.Tooltip)
local useAtom = require(ReplicatedStorage.Client.Interfaces.Hooks.useAtom)
local useFontScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useFontScale)
local useOnScreen = require(ReplicatedStorage.Client.Interfaces.Hooks.useOnScreen)

local createElement = React.createElement
local memo = React.memo
local useEffect = React.useEffect
local useRef = React.useRef
local useState = React.useState

local color = Color3.fromRGB(12, 16, 20)
local color2 = Color3.fromRGB(22, 27, 33)
local color3 = Color3.fromRGB(84, 96, 108)
local color4 = Color3.fromRGB(184, 194, 205)

local font = Font.fromName("Montserrat", Enum.FontWeight.Heavy, Enum.FontStyle.Normal)

local font2 = Font.fromName("Montserrat", Enum.FontWeight.Bold, Enum.FontStyle.Normal)

local text = MatchmakingStyle.colors.text
local color5 = Color3.fromRGB(60, 60, 60)

local function panelDecorations()
	return {
		Corner = createElement("UICorner", { CornerRadius = MatchmakingStyle.cornerRadius.card }),
		Stroke = createElement("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = color3,
			Thickness = MatchmakingStyle.strokeThickness.regular,
			Transparency = MatchmakingStyle.transparency.border
		}),
		TopLight = createElement("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(45, 53, 61)),
				ColorSequenceKeypoint.new(1, color2)
			}),
			Rotation = 90
		})
	}
end

local function PanelBackground(props)
	local v = panelDecorations()

	if props.footerColor and props.footerHeight then
		v.Footer = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 1),
			BackgroundColor3 = props.footerColor,
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 1),
			Size = UDim2.new(1, 0, 0, props.footerHeight)
		}, {
			Divider = createElement("Frame", {
				BackgroundColor3 = color3,
				BackgroundTransparency = 0.35,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 1)
			})
		})
	end

	return createElement("CanvasGroup", {
		BackgroundColor3 = color2,
		BackgroundTransparency = props.backgroundTransparency,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		GroupColor3 = Color3.new(1, 1, 1),
		GroupTransparency = 0,
		Name = "Background",
		Size = UDim2.fromScale(1, 1),
		ZIndex = 1
	}, v)
end

local function MissionQueueLock(p)
	local textSize = useFontScale(MatchmakingStyle.getFontSize("body", p.compact))
	local v = p.compact and 54 or 62

	return createElement("Frame", {
		Active = true,
		BackgroundColor3 = MatchmakingStyle.colors.overlay,
		BackgroundTransparency = 0.24,
		BorderSizePixel = 0,
		Selectable = false,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 130
	}, {
		Corner = createElement("UICorner", { CornerRadius = MatchmakingStyle.cornerRadius.card }),
		LockPill = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = MatchmakingStyle.colors.surface,
			BackgroundTransparency = MatchmakingStyle.transparency.surface,
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, p.compact and -24 or -40, 0, v),
			ZIndex = 131
		}, {
			Corner = createElement("UICorner", {
				CornerRadius = MatchmakingStyle.cornerRadius.panel
			}),
			Stroke = createElement("UIStroke", {
				Color = MatchmakingStyle.colors.borderMuted,
				Thickness = MatchmakingStyle.strokeThickness.thin,
				Transparency = MatchmakingStyle.transparency.border
			}),
			Lock = createElement(ImageLabel, {
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundTransparency = 1,
				Image = 137052204118126,
				Position = UDim2.fromOffset(13, v / 2),
				ScaleType = Enum.ScaleType.Fit,
				Size = UDim2.fromOffset(28, 28),
				ZIndex = 132,
				disableSpinner = true
			}),
			Reason = createElement(TextLabel, {
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundTransparency = 1,
				FontWeight = "Bold",
				Position = UDim2.fromOffset(50, v / 2),
				Size = UDim2.new(1, -64, 0, v - 12),
				Text = "Only the party leader can queue.",
				TextColor3 = MatchmakingStyle.colors.textStrong,
				TextScaled = false,
				TextSize = textSize,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 132
			})
		})
	})
end

local function countCompletedSections(sections) -- 1 equivalent call inferred from this helper
	local count = 0

	for _, item in sections do
		if item.totalMissions > 0 and item.completedMissions >= item.totalMissions then
			count += 1
		end
	end

	return count
end

local function SelectionRail(props)
	local v = useRef(nil)
	local v2 = useRef(nil)
	local railOnScreen = useOnScreen({
		enabled = props.active,
		targetRef = v,
		viewportRef = props.viewportRef
	})

	local textSize = useFontScale(MatchmakingStyle.getFontSize("body", props.compact))
	local textSize2 = useFontScale(MatchmakingStyle.getFontSize("header3", props.compact))
	local textSize3 = useFontScale(MatchmakingStyle.getFontSize("subheader2", props.compact))
	local v3 = props.compact and 36 or 42
	local footerHeight = props.compact and 32 or 38
	local v4 = props.compact and 6 or 10
	local v5 = props.compact and 6 or 8
	local fillDirection

	if props.horizontal then
		fillDirection = Enum.FillDirection.Horizontal
	else
		fillDirection = Enum.FillDirection.Vertical
	end

	local horizontalAlignment

	if props.horizontal then
		horizontalAlignment = Enum.HorizontalAlignment.Left
	else
		horizontalAlignment = Enum.HorizontalAlignment.Center
	end

	local children = {
		Layout = createElement("UIListLayout", {
			FillDirection = fillDirection,
			HorizontalAlignment = horizontalAlignment,
			Padding = UDim.new(0, v4),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Top
		}),
		Padding = createElement("UIPadding", {
			PaddingBottom = UDim.new(0, v5),
			PaddingLeft = UDim.new(0, v5),
			PaddingRight = UDim.new(0, v5),
			PaddingTop = UDim.new(0, v5)
		})
	}

	for k, entry in props.entries do
		local udim

		if props.horizontal then
			udim = UDim2.fromOffset(props.compact and 204 or 226, props.compact and 68 or 76)
		else
			local v6 = props.compact and 68 or 82

			if entry.condensed then
				v6 *= 0.5
			end

			udim = UDim2.new(1, -4, 0, v6)
		end

		children[`Entry_{entry.id}`] = createElement(StoryTile, {
			compact = props.compact,
			condensed = entry.condensed,
			image = entry.image,
			layoutOrder = k,
			locked = entry.locked,
			lockReason = entry.lockReason,
			unlocksAt = entry.unlocksAt,
			onActivated = function()
				props.onActivated(entry.id)
			end,
			progressText = entry.progressText,
			railOnScreen = railOnScreen,
			revealCycle = props.revealCycle,
			revealKey = entry.id,
			revealOrder = k,
			selected = entry.selected,
			size = udim,
			subtitle = entry.subtitle,
			title = entry.title,
			viewportRef = v2
		})
	end

	if #props.entries == 0 then
		children.Empty = createElement(TextLabel, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			FontWeight = "SemiBold",
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, -24, 0, 50),
			Text = `No {string.lower(props.name)} available.`,
			TextColor3 = color4,
			TextScaled = false,
			TextSize = textSize,
			TextWrapped = true
		})
	end

	local v6 = {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = false,
		LayoutOrder = props.layoutOrder,
		Position = props.position,
		SelectionGroup = true,
		Size = props.size,
		ref = v
	}

	local children2 = {
		DropShadow = createElement(MatchmakingDropShadow, { zIndex = 0 }),
		Background = createElement(PanelBackground, {
			backgroundTransparency = 0.08,
			footerColor = Color3.fromRGB(35, 41, 48),
			footerHeight = footerHeight
		}),
		Header = createElement(TextLabel, {
			AnchorPoint = Vector2.new(0, 0.5),
			FontWeight = "Black",
			Position = UDim2.fromOffset(14, v3 / 2),
			Size = UDim2.new(1, -28, 0, 24),
			Text = props.name,
			TextScaled = false,
			TextSize = textSize2,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 2
		}),
		Scroll = 0,
		FooterLabel = 0
	}
	local automaticCanvasSize

	if props.horizontal then
		automaticCanvasSize = Enum.AutomaticSize.X
	else
		automaticCanvasSize = Enum.AutomaticSize.Y
	end

	local v7 = {
		Active = true,
		AutomaticCanvasSize = automaticCanvasSize,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.fromOffset(0, 0),
		ElasticBehavior = Enum.ElasticBehavior.Never,
		Position = UDim2.fromOffset(0, v3),
		ScrollBarImageColor3 = Color3.fromRGB(177, 188, 199),
		ScrollBarImageTransparency = 0.2,
		ScrollBarThickness = 5,
		ScrollingDirection = 0,
		Selectable = true,
		SelectionGroup = true,
		Size = 0,
		ZIndex = 2,
		ref = 0
	}
	local scrollingDirection

	if props.horizontal then
		scrollingDirection = Enum.ScrollingDirection.X
	else
		scrollingDirection = Enum.ScrollingDirection.Y
	end

	v7.ScrollingDirection = scrollingDirection

	v7.Size = UDim2.new(1, 0, 1, -(v3 + footerHeight + 2))

	v7.ref = v2
	children2.Scroll = createElement("ScrollingFrame", v7, children)

	children2.FooterLabel = createElement(TextLabel, {
		AnchorPoint = Vector2.new(0.5, 1),
		FontWeight = "Bold",
		Position = UDim2.fromScale(0.5, 1),
		Size = UDim2.new(1, -18, 0, footerHeight),
		Text = props.footerText,
		TextColor3 = color4,
		TextScaled = false,
		TextSize = textSize3,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 2
	})
	return createElement("Frame", v6, children2)
end

local function RewardSection(props)
	local textSize = useFontScale(MatchmakingStyle.getFontSize("header2", props.compact))
	local v = props.compact and 22 or 26
	local v2 = v + MatchmakingStyle.spacing.small
	local v3 = props.compact and 82 or 90
	local children = {
		Layout = createElement("UIGridLayout", {
			CellPadding = UDim2.fromOffset(MatchmakingStyle.spacing.small, MatchmakingStyle.spacing.small),
			CellSize = UDim2.fromOffset(v3, v3),
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Top
		}),
		Padding = createElement("UIPadding", {
			PaddingLeft = UDim.new(0, 3),
			PaddingRight = UDim.new(0, 3)
		})
	}

	for k, entry in props.entries do
		children[`Reward_{entry.id}`] = createElement(StoryModeRewardTile, {
			compact = props.compact,
			entry = entry,
			layoutOrder = k
		})
	end

	return createElement(
		"Frame",
		{
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			LayoutOrder = props.layoutOrder,
			Size = UDim2.new(1, 0, 0, v2)
		},
		{
			Header = createElement("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, v)
			}, {
				Label = createElement(TextLabel, {
					AnchorPoint = Vector2.new(0.5, 0.5),
					FontWeight = "Black",
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(1, 1),
					Text = props.title,
					TextScaled = false,
					TextSize = textSize,
					TextXAlignment = Enum.TextXAlignment.Left
				})
			}),
			Grid = createElement("Frame", {
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Position = UDim2.fromOffset(0, v2),
				Size = UDim2.fromScale(1, 0)
			}, children)
		}
	)
end

local function DetailStatus(props)
	local textSize = useFontScale(MatchmakingStyle.getFontSize("bodySmall", props.compact))

	return createElement(TextLabel, {
		FontWeight = "SemiBold",
		LayoutOrder = props.layoutOrder,
		Size = UDim2.new(1, 0, 0, 54),
		Text = props.text,
		TextColor3 = color4,
		TextScaled = false,
		TextSize = textSize,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left
	})
end

local function MissionStar(props)
	local index = props.index
	local revealKey = props.revealKey
	local visible = props.visible
	local v, v2, v3 = ReactFlow.useSpring({ damper = 0.6, speed = 22, start = 0, target = 0 })

	local v4 = useRef(nil)

	useEffect(function()
		v3()

		if not visible then
			return
		end

		if v4.current == revealKey then
			v2({ start = 1, target = 1 }, true)

			return
		end

		v4.current = revealKey
		v2({ start = 0, target = 0 }, true)

		local thread = task.delay((index - 1) * 0.07 + 0.22, function()
			v2({ force = 125, target = 1 })
		end)

		return function()
			task.cancel(thread)
			v3()
		end
	end, { index, revealKey, visible })

	local v5 = {
		Active = true,
		BackgroundTransparency = 1,
		Transparency = 1,
		LayoutOrder = index,
		Size = UDim2.fromOffset(props.size, props.size),
		ZIndex = 4
	}

	local v6 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Image = 17368097932,
		ImageColor3 = 0,
		Position = 0,
		ScaleType = 0,
		Size = 0,
		ZIndex = 4,
		disableSpinner = true
	}

	local imageColor = if props.earned then text else color5
	v6.ImageColor3 = imageColor
	v6.Position = v:map(function(p)
		return UDim2.new(0.5, 0, 0.5, (math.round(10 * (1 - p))))
	end)

	v6.ScaleType = Enum.ScaleType.Fit
	v6.Size = v:map(function(p)
		local v7 = 0.82 + 0.18 * p
		return UDim2.fromScale(v7, v7)
	end)
	return createElement("Frame", v5, {
		Star = createElement(ImageLabel, v6),
		Tooltip = createElement(Tooltip, {
			Disabled = not visible,
			Header = `Star {index} Requirement`,
			Name = `StoryMissionStar:{revealKey}:{index}`,
			Subject = props.requirement
		})
	})
end

local function MissionStarRating(props)
	if props.maxStars <= 0 then
		return nil
	end

	local v = props.compact and 2 or 3
	local size = props.compact and 30 or 38
	local v2 = props.maxStars * size + math.max(props.maxStars - 1, 0) * v
	local v3 = math.clamp(math.floor(props.stars), 0, props.maxStars)
	local children = {
		Layout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			Padding = UDim.new(0, v),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center
		})
	}

	for i = 1, props.maxStars do
		children[`Star_{i}`] = createElement(MissionStar, {
			earned = i <= v3,
			index = i,
			requirement = props.starRequirements[i] or "Requirement unavailable.",
			revealKey = props.revealKey,
			size = size,
			visible = props.visible
		})
	end

	return createElement("Frame", {
		AnchorPoint = Vector2.new(1, 1),
		BackgroundTransparency = 1,
		Position = UDim2.new(1, -18, 1, -14),
		Size = UDim2.fromOffset(v2, size),
		ZIndex = 4
	}, children)
end

local function StoryEntryDetail(props)
	local v = useAtom(ClientAtoms.elevatorAtom) ~= nil
	local v2 = useRef(nil)
	local v3 = useRef(false)
	local v4 = useRef(false)
	local state, setState = useState(false)

	local textSize = useFontScale(MatchmakingStyle.getFontSize("header3", props.compact))
	local textSize2 = useFontScale(MatchmakingStyle.getFontSize("header1", props.compact))
	local textSize3 = useFontScale(MatchmakingStyle.getFontSize("subheader1", props.compact))
	useFontScale(MatchmakingStyle.getFontSize("header2", props.compact))
	local textSize4 = useFontScale(MatchmakingStyle.getFontSize("button", props.compact))

	local enabled = props.active

	if enabled then
		if props.entry == nil then
			enabled = false
		else
			enabled = props.section ~= nil
		end
	end

	local v5 = useOnScreen({ enabled = enabled, targetRef = v2, viewportRef = props.viewportRef })

	local v6, v7, v8 = ReactFlow.useSpring({ damper = 0.6, speed = 22, start = 0, target = 0 })

	local v9, v10, v11 = ReactFlow.useSpring({ damper = 0.6, speed = 22, start = 0, target = 0 })

	local v12 = not props.entry and "" or props.entry.id
	local visible = props.active and v5 and v12 ~= ""
	local formatted = `{props.revealCycle}:{v12}`
	local v13 = useRef(nil)

	useEffect(function()
		v4.current = true

		return function()
			v4.current = false
		end
	end, {})

	useEffect(function()
		v8()
		v11()

		if not visible then
			return
		end

		if v13.current == formatted then
			v7({ start = 1, target = 1 }, true)

			v10({ start = 1, target = 1 }, true)
		else
			v13.current = formatted
			v7({ start = 0, target = 0 }, true)

			v10({ start = 0, target = 0 }, true)

			local thread = task.defer(function()
				v7({ force = 125, target = 1 })
			end)
			local thread2 = task.delay(0.1, function()
				v10({ force = 125, target = 1 })
			end)

			return function()
				task.cancel(thread)
				task.cancel(thread2)
				v8()
				v11()
			end
		end
	end, { formatted, visible })

	if props.entry and props.section then
		local entry = props.entry
		local section = props.section
		local v14

		if entry.kind == "Mission" then
			v14 = entry
		end

		local v15

		if entry.kind == "Cutscene" then
			v15 = entry
		else
			v15 = nil
		end

		local disabled = entry.locked or not props.isPartyLeader

		if not disabled then
			if v15 == nil then
				disabled = false
			else
				disabled = state or v
			end
		end

		local function onPlayActivated()
			if not v15 then
				props.onPlayActivated()
				return
			end

			if v or v3.current then
				return
			end

			v3.current = true
			setState(true)
			props.onCutsceneActivated(v15.chapterNumber, v15.cutsceneNumber, function()
				v3.current = false

				if v4.current then
					setState(false)
				end
			end)
		end

		local entries = {}
		local entries2 = {}

		for _, v16 in not v14 and {} or props.rewards do
			if v16.guaranteed then
				table.insert(entries, v16)
			else
				table.insert(entries2, v16)
			end
		end

		local v16 = props.compact and 100 or 230

		local v17 = v16 + 14 + MatchmakingStyle.spacing.medium
		local v18 = props.compact and 10 or 14
		local tower

		if v14 and v14.suggestedTowers then
			tower = v14.suggestedTowers[1]
		end

		local udim

		if props.compact then
			udim = UDim2.fromOffset(220, 118)
		else
			udim = UDim2.fromOffset(278, 150)
		end

		local children = {
			Layout = createElement("UIListLayout", {
				Padding = UDim.new(0, MatchmakingStyle.spacing.medium),
				SortOrder = Enum.SortOrder.LayoutOrder
			}),
			Padding = createElement("UIPadding", {
				PaddingLeft = UDim.new(0, 24),
				PaddingRight = UDim.new(0, 24)
			})
		}

		if v14 and props.rewardsLoading then
			children.RewardsStatus = createElement(DetailStatus, {
				compact = props.compact,
				layoutOrder = 2,
				text = "Loading mission rewards..."
			})
		elseif v14 and props.rewardsFailed then
			children.RewardsStatus = createElement(DetailStatus, {
				compact = props.compact,
				layoutOrder = 2,
				text = "Mission rewards are unavailable."
			})
		elseif v14 then
			if #entries > 0 then
				children.GuaranteedRewards = createElement(RewardSection, {
					compact = props.compact,
					entries = entries,
					layoutOrder = 2,
					title = "Guaranteed Rewards"
				})
			end

			if #entries2 > 0 then
				children.PotentialRewards = createElement(RewardSection, {
					compact = props.compact,
					entries = entries2,
					layoutOrder = 3,
					title = "Potential Rewards"
				})
			end

			if #entries == 0 and #entries2 == 0 then
				children.RewardsStatus = createElement(DetailStatus, {
					compact = props.compact,
					layoutOrder = 2,
					text = "No mission rewards are available."
				})
			end
		end

		if tower then
			children.SuggestedTower = createElement(
				"Frame",
				{
					BackgroundTransparency = 1,
					LayoutOrder = 1,
					Size = UDim2.new(1, 0, 0, udim.Y.Offset)
				},
				{
					Card = createElement(SuggestedTower, {
						anchorPoint = Vector2.new(0, 0.5),
						actionColor = props.getSuggestedTowerActionColor(tower),
						actionDisabled = props.isSuggestedTowerActionDisabled(tower),
						actionText = props.getSuggestedTowerActionText(tower),
						onView = props.onSuggestedTowerView,
						position = UDim2.fromScale(0, 0.5),
						size = udim,
						tower = tower
					})
				}
			)
		end

		local v19 = {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ClipsDescendants = false,
			Position = props.position,
			Size = props.size,
			ref = v2
		}

		local v20 = {
			DropShadow = createElement(MatchmakingDropShadow, { zIndex = 0 }),
			Background = createElement(PanelBackground, {
				backgroundTransparency = 0.04,
				footerColor = Color3.fromRGB(18, 22, 27),
				footerHeight = 72
			}),
			MissionBanner = createElement("Frame", {
				BackgroundColor3 = color,
				BorderSizePixel = 0,
				ClipsDescendants = true,
				Position = UDim2.fromOffset(14, 14),
				Size = UDim2.new(1, -28, 0, v16),
				ZIndex = 2
			}, {
				Corner = createElement("UICorner", {
					CornerRadius = MatchmakingStyle.cornerRadius.panel
				}),
				ChapterImage = createElement(ImageLabel, {
					BackgroundColor3 = color,
					BackgroundTransparency = 1,
					Image = section.image,
					ScaleType = Enum.ScaleType.Crop,
					Size = UDim2.fromScale(0.58, 1),
					ZIndex = 1
				}, {
					Blend = createElement("UIGradient", {
						Rotation = 6,
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 0),
							NumberSequenceKeypoint.new(0.62, 0),
							NumberSequenceKeypoint.new(1, 1)
						})
					})
				}),
				MapImage = createElement(ImageLabel, {
					AnchorPoint = Vector2.new(1, 0),
					BackgroundColor3 = color,
					BackgroundTransparency = 1,
					Image = entry.mapImage,
					Position = UDim2.fromScale(1, 0),
					ScaleType = Enum.ScaleType.Crop,
					Size = UDim2.fromScale(0.58, 1),
					ZIndex = 1
				}, {
					Blend = createElement("UIGradient", {
						Rotation = 6,
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 1),
							NumberSequenceKeypoint.new(0.38, 0),
							NumberSequenceKeypoint.new(1, 0)
						})
					})
				}),
				Shade = createElement("Frame", {
					BackgroundColor3 = Color3.new(0, 0, 0),
					BackgroundTransparency = 0.15,
					BorderSizePixel = 0,
					Size = UDim2.fromScale(1, 1),
					ZIndex = 2
				}, {
					Gradient = createElement("UIGradient", {
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 0.12),
							NumberSequenceKeypoint.new(0.55, 0.65),
							NumberSequenceKeypoint.new(1, 0.08)
						}),
						Rotation = 90
					})
				}),
				Title = createElement(TextMarquee, {
					AnchorPoint = Vector2.new(0, 1),
					alwaysMarquee = true,
					BackgroundTransparency = 1,
					FontFace = font,
					Position = v6:map(function(p)
						return UDim2.new(0, 18, 1, math.round(10 * (1 - p)) + -42)
					end),
					Size = UDim2.new(0.58, -18, 0, 42),
					Text = entry.title,
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextScaled = false,
					TextSize = textSize2,
					TextTransparency = v6:map(function(value)
						return 1 - math.clamp(value, 0, 1)
					end),
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 3
				}, {
					Stroke = createElement("UIStroke", {
						LineJoinMode = Enum.LineJoinMode.Bevel,
						Thickness = MatchmakingStyle.strokeThickness.thick,
						Transparency = v6:map(function(value)
							return 1 - math.clamp(value, 0, 1)
						end)
					})
				}),
				Subtitle = createElement(TextMarquee, {
					AnchorPoint = Vector2.new(0, 1),
					alwaysMarquee = true,
					BackgroundTransparency = 1,
					FontFace = font2,
					Position = v9:map(function(p)
						return UDim2.new(0, 18, 1, math.round(10 * (1 - p)) + -12)
					end),
					Size = UDim2.new(0.58, -18, 0, 28),
					Text = `{section.title} · {entry.subtitle}`,
					TextColor3 = color4,
					TextScaled = false,
					TextSize = textSize3,
					TextTransparency = v9:map(function(value)
						return 1 - math.clamp(value, 0, 1)
					end),
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 3
				}, {
					Stroke = createElement("UIStroke", {
						LineJoinMode = Enum.LineJoinMode.Bevel,
						Thickness = MatchmakingStyle.strokeThickness.regular,
						Transparency = v9:map(function(value)
							return 1 - math.clamp(value, 0, 1)
						end)
					})
				}),
				Stars = v14 and v14.starRequirements and createElement(MissionStarRating, {
					compact = props.compact,
					maxStars = props.maxStars,
					revealKey = formatted,
					starRequirements = v14.starRequirements,
					stars = v14.stars or 0,
					visible = visible
				})
			}),
			Content = createElement("ScrollingFrame", {
				Active = true,
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				CanvasSize = UDim2.fromOffset(0, 0),
				ElasticBehavior = Enum.ElasticBehavior.Never,
				Position = UDim2.fromOffset(v18, v17),
				ScrollBarImageColor3 = Color3.fromRGB(177, 188, 199),
				ScrollBarThickness = 5,
				ScrollingDirection = Enum.ScrollingDirection.Y,
				Selectable = true,
				SelectionGroup = true,
				Size = UDim2.new(1, -v18 * 2, 1, -(72 + v17)),
				ZIndex = 2
			}, children),
			Play = createElement(ActionButton, {
				AnchorPoint = Vector2.new(1, 0.5),
				Disabled = disabled,
				Label = v15 and "Play Cutscene" or "Play Level",
				OnActivated = function()
					if props.onActivated then
						props.onActivated()
					end

					onPlayActivated()
				end,
				Position = UDim2.new(1, -14, 1, -36),
				Size = UDim2.new(0.38, 0, 0, 44),
				TextSize = textSize4,
				TextSizeIsScaled = true,
				ZIndex = 2
			}),
			PartyLeaderQueueLock = 0
		}
		local partyLeaderQueueLock

		if not props.isPartyLeader then
			partyLeaderQueueLock = createElement(MissionQueueLock, { compact = props.compact })
		end

		v20.PartyLeaderQueueLock = partyLeaderQueueLock
		return createElement("Frame", v19, v20)
	else
		local v14 = {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = props.position,
			Size = props.size,
			ref = v2
		}

		local v15 = {
			DropShadow = createElement(MatchmakingDropShadow, { zIndex = 0 }),
			Background = createElement(PanelBackground, { backgroundTransparency = 0.08 }),
			Empty = createElement(TextLabel, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				FontWeight = "Bold",
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.new(1, -40, 0, 70),
				Text = "Select an unlocked mission or cutscene to continue.",
				TextColor3 = color4,
				TextScaled = false,
				TextSize = textSize,
				TextWrapped = true,
				ZIndex = 2
			}),
			PartyLeaderQueueLock = 0
		}
		local partyLeaderQueueLock

		if not props.isPartyLeader then
			partyLeaderQueueLock = createElement(MissionQueueLock, { compact = props.compact })
		end

		v15.PartyLeaderQueueLock = partyLeaderQueueLock
		return createElement("Frame", v14, v15)
	end
end

local function StoryModeWindow(props)
	local active = props.active ~= false
	local compact = props.compact == true
	local isPartyLeader = props.isPartyLeader ~= false
	local maxStars = math.max(math.floor(props.maxStars or 3), 0)
	local revealCycle = props.revealCycle or 0
	local storyEntrySelection, entry2 = MatchmakingModel.resolveStoryEntrySelection(
		props.sections,
		props.selectedSectionId,
		props.selectedEntryId
	)
	local v

	if entry2 and entry2.kind == "Mission" then
		v = entry2
	end

	local state, setState = useState(nil)
	local v2

	if v then
		v2 = `{v.chapterNumber}:{v.missionNumber}`
	else
		v2 = nil
	end

	local chapterNumber

	if v then
		chapterNumber = v.chapterNumber
	else
		chapterNumber = nil
	end

	local missionNumber

	if v then
		missionNumber = v.missionNumber
	else
		missionNumber = nil
	end

	useEffect(function()
		local loadMissionRewards = props.loadMissionRewards

		if loadMissionRewards and v2 and chapterNumber and missionNumber then
			local flag = false
			local thread = task.spawn(function()
				local success, result = pcall(loadMissionRewards, chapterNumber, missionNumber)

				if flag then
					return
				end

				if success then
					setState({ failed = false, key = v2, rewards = result })

					return
				end

				warn(`[NewMatchmaking] Failed to load Story Mode rewards for {v2}: {result}`)

				setState({ failed = true, key = v2, rewards = {} })
			end)

			return function()
				flag = true

				if coroutine.status(thread) ~= "dead" then
					task.cancel(thread)
				end
			end
		end
	end, { props.loadMissionRewards, chapterNumber, missionNumber, v2 })

	local rewards = not v and {} or v.rewards
	local rewardsFailed = false
	local rewardsLoading = false

	if v2 and state and state.key == v2 then
		rewards = state.rewards
		rewardsFailed = state.failed
	elseif v2 and props.loadMissionRewards then
		rewardsLoading = #rewards == 0
	end

	local entries = {}

	for _, section in props.sections do
		local v3 = {
			id = section.id,
			image = section.image,
			locked = section.locked,
			lockReason = section.lockReason,
			progressText = `{section.completedMissions}/{section.totalMissions}`,
			selected = storyEntrySelection ~= nil and storyEntrySelection.id == section.id,
			subtitle = "Missions cleared",
			title = section.title
		}
		table.insert(entries, v3)
	end

	local entries2 = {}

	if storyEntrySelection then
		for _, entry in storyEntrySelection.entries do
			local v3 = {
				condensed = entry.kind == "Cutscene",
				id = entry.id,
				image = entry.mapImage,
				locked = entry.locked,
				lockReason = entry.lockReason,
				unlocksAt = 0,
				selected = 0,
				subtitle = 0,
				title = 0
			}
			local unlocksAt

			if entry.kind == "Mission" then
				unlocksAt = entry.unlocksAt
			end

			v3.unlocksAt = unlocksAt
			v3.selected = entry2 ~= nil and entry2.id == entry.id
			local subtitle

			if entry.kind == "Mission" then
				subtitle = entry.mapDisplayName
			end

			v3.subtitle = subtitle
			v3.title = entry.title
			table.insert(entries2, v3)
		end
	end

	local footerText
	local count = countCompletedSections(props.sections) -- inferred equivalent call

	if compact then
		footerText = `Completed {count}/{#props.sections}`
	else
		footerText = `Chapters completed  {count}/{#props.sections}`
	end

	local footerText2

	if storyEntrySelection then
		if compact then
			footerText2 = `Completed {storyEntrySelection.completedMissions}/{storyEntrySelection.totalMissions}`
		else
			footerText2 = `Missions completed  {storyEntrySelection.completedMissions}/{storyEntrySelection.totalMissions}`
		end
	else
		footerText2 = compact and "Completed  0/0" or "Missions completed  0/0"
	end

	local udim = UDim2.fromScale(0, 0)
	local v3 = compact and 0.2 or 0.225
	local udim2 = UDim2.fromScale(v3, 1)
	local udim3 = UDim2.fromScale(compact and 0.21 or 0.235, 0)
	local udim4 = UDim2.fromScale(v3, 1)
	local udim5 = UDim2.fromScale(compact and 0.42 or 0.47, 0)
	local udim6 = UDim2.fromScale(compact and 0.58 or 0.53, 1)
	local onSuggestedTowerView = props.onSuggestedTowerView or function(_: string) end
	local getSuggestedTowerActionColor = props.getSuggestedTowerActionColor or function(_: string)
		return Color3.fromRGB(80, 255, 86)
	end

	local getSuggestedTowerActionText = props.getSuggestedTowerActionText or function(_: string): string
		return "View"
	end

	local isSuggestedTowerActionDisabled = props.isSuggestedTowerActionDisabled or function(_: string): boolean
		return false
	end

	return createElement(
		"Frame",
		{
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ClipsDescendants = false,
			Size = UDim2.fromScale(1, 1)
		},
		{
			Sections = createElement(SelectionRail, {
				active = active,
				compact = compact,
				entries = entries,
				footerText = footerText,
				horizontal = false,
				name = "Chapters",
				onActivated = function(p)
					if props.onActivated then
						props.onActivated()
					end

					props.onSectionActivated(p)
				end,
				position = udim,
				revealCycle = revealCycle,
				size = udim2,
				viewportRef = props.viewportRef
			}),
			Missions = createElement(SelectionRail, {
				active = active,
				compact = compact,
				entries = entries2,
				footerText = footerText2,
				horizontal = false,
				name = "Missions",
				onActivated = function(p)
					if props.onActivated then
						props.onActivated()
					end

					props.onEntryActivated(p)
				end,
				position = udim3,
				revealCycle = revealCycle,
				size = udim4,
				viewportRef = props.viewportRef
			}),
			Detail = createElement(StoryEntryDetail, {
				active = active,
				compact = compact,
				getSuggestedTowerActionColor = getSuggestedTowerActionColor,
				getSuggestedTowerActionText = getSuggestedTowerActionText,
				isSuggestedTowerActionDisabled = isSuggestedTowerActionDisabled,
				isPartyLeader = isPartyLeader,
				entry = entry2,
				maxStars = maxStars,
				onCutsceneActivated = props.onCutsceneActivated,
				onActivated = props.onActivated,
				onPlayActivated = props.onPlayActivated,
				onSuggestedTowerView = onSuggestedTowerView,
				position = udim5,
				rewards = rewards,
				rewardsFailed = rewardsFailed,
				rewardsLoading = rewardsLoading,
				revealCycle = revealCycle,
				section = storyEntrySelection,
				size = udim6,
				viewportRef = props.viewportRef
			})
		}
	)
end

return memo(StoryModeWindow)