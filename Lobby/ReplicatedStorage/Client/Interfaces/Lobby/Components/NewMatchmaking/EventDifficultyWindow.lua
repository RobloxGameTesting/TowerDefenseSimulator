local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local ActionButton = require(ReplicatedStorage.Client.Interfaces.Components.ActionButton)
local ClientAtoms = require(ReplicatedStorage.Shared.Modules.ClientAtoms)
local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)
local MatchmakingCard = require(script.Parent.MatchmakingCard)
require(script.Parent.MatchmakingModel)
local MatchmakingStyle = require(script.Parent.MatchmakingStyle)

local RadioCloseButton = require(ReplicatedStorage.Client.Interfaces.Game.Components.Radio.RadioCloseButton)
local ReplayCutscenes = require(ReplicatedStorage.Shared.Data.ReplayCutscenes)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)
local useAtom = require(ReplicatedStorage.Client.Interfaces.Hooks.useAtom)
local useFontScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useFontScale)

local createElement = React.createElement
local memo = React.memo
local useEffect = React.useEffect
local useRef = React.useRef
local useState = React.useState

local udim = UDim2.fromScale(0.5, 0.03)
local udim2 = UDim2.fromScale(0.5, 0.1)
local udim3 = UDim2.fromScale(0.5, 0.17)
local udim4 = UDim2.fromScale(0.5, 0.075)
local udim5 = UDim2.fromScale(0.5, 0.29)
local udim6 = UDim2.fromScale(0.76, 0.55)
local udim7 = UDim2.fromScale(1, 1.025)
local udim8 = UDim2.fromScale(0.3, 0.125)
local udim9 = UDim2.fromScale(0, 1.025)
local udim10 = UDim2.fromScale(0.42, 0.125)

local udim11 = UDim2.fromScale(56 / 155, 0.8)

local success = MatchmakingStyle.colors.success

local function findReplayCutsceneId(entries, replayCutscenesSeen)
	for _, item in entries do
		if
			item.replayCutscene
			and not item.locked
			and ReplayCutscenes.isSeen(replayCutscenesSeen, item.replayCutscene)
		then
			return item.replayCutscene
		end
	end

	return nil
end

local function getCardLayout(p: number)
	local v = p == 1 and 92 / 775 or 0.52

	return UDim2.fromScale(v, 0.09999999999999998), udim11
end

local function configureSelectionNavigation(p, p2, p3, p4, p5, focusFirstCard: boolean?)
	local current = p.current
	local current2 = p5.current
	local current3 = p2.current
	local current4 = p3.current
	local current5 = p4.current

	if not current then
		return nil
	end

	local currents = {}

	if current4 then
		table.insert(currents, current4)
	end

	if current5 then
		table.insert(currents, current5)
	end

	for k, v in currents do
		local nextSelectionLeft

		if k ~= 1 then
			nextSelectionLeft = currents[k - 1]
		end

		v.NextSelectionLeft = nextSelectionLeft
		v.NextSelectionRight = currents[k + 1]
		v.NextSelectionUp = current3
		local nextSelectionDown

		if current2 then
			nextSelectionDown = if k == 1 then current2 else current
		else
			nextSelectionDown = current
		end

		v.NextSelectionDown = nextSelectionDown
	end

	current.NextSelectionUp = currents[#currents] or current3
	current.NextSelectionLeft = current2

	if current2 then
		current2.NextSelectionUp = currents[1] or current3
		current2.NextSelectionRight = current
	end

	if current3 then
		current3.NextSelectionDown = currents[1] or current
	end

	local v = false

	if focusFirstCard and currents[1] then
		task.defer(function()
			if not v and currents[1].Parent then
				GuiService.SelectedObject = currents[1]
			end
		end)
	end

	return function()
		v = true
		local v2 = { current }

		if current2 then
			table.insert(v2, current2)
		end

		for _, v3 in currents do
			table.insert(v2, v3)
		end

		if current3 then
			table.insert(v2, current3)
		end

		for _, v3 in v2 do
			v3.NextSelectionUp = nil
			v3.NextSelectionDown = nil
			v3.NextSelectionLeft = nil
			v3.NextSelectionRight = nil
		end
	end
end

local function EventDifficultyWindow(props)
	local buttonRef = useRef(nil)
	local buttonRef2 = useRef(nil)
	local v = useRef(nil)
	local v2 = useRef(nil)
	local buttonRef3 = useRef(nil)
	local v3 = useRef(false)
	local v4 = useRef(true)
	local state, setState = useState(false)
	local v5 = useAtom(ClientAtoms.elevatorAtom) ~= nil
	local replayCutsceneId = findReplayCutsceneId(props.entries, props.replayCutscenesSeen)
	local v6

	if replayCutsceneId == nil then
		v6 = false
	else
		v6 = props.onReplayCutscene ~= nil
	end

	local textSize = useFontScale(MatchmakingStyle.getFontSize("header1", false))
	local textSize2 = useFontScale(MatchmakingStyle.getFontSize("subheader1", false))
	local textSize3 = useFontScale(MatchmakingStyle.getFontSize("header3", false))
	local textSize4 = useFontScale(MatchmakingStyle.getFontSize("button", false))

	useEffect(function()
		v4.current = true
		return function()
			v4.current = false
		end
	end, {})

	useEffect(function()
		return configureSelectionNavigation(buttonRef, buttonRef2, v, v2, buttonRef3, props.focusFirstCard)
	end, { props.focusFirstCard, v6 })

	local function onReplayActivated()
		local onReplayCutscene = props.onReplayCutscene

		if not replayCutsceneId or not onReplayCutscene or v5 or v3.current then
			return
		end

		v3.current = true
		setState(true)
		onReplayCutscene(replayCutsceneId, function()
			v3.current = false

			if v4.current then
				setState(false)
			end
		end)
	end

	local children = {}

	for k, entry in props.entries do
		local v7 = k == 1 and 92 / 775 or 0.52

		local udim12 = UDim2.fromScale(v7, 0.09999999999999998)

		local formatted = `Difficulty_{entry.id}`
		local v8 = {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ClipsDescendants = false,
			Name = `Difficulty_{entry.title}`,
			Position = udim12,
			Size = udim11
		}

		local buttonRef4 = if k == 1 then v else v2
		children[formatted] = createElement("Frame", v8, {
			Card = createElement(MatchmakingCard, {
				buttonRef = buttonRef4,
				compact = true,
				denseChin = true,
				image = entry.image,
				imageOffset = entry.imageOffset,
				imageScale = entry.imageScale,
				difficultyArtwork = entry.difficultyArtwork,
				locked = entry.locked,
				lockReason = entry.lockReason,
				onActivated = function()
					if props.onActivated then
						props.onActivated()
					end

					props.onModeActivated(entry)
				end,
				parallaxSensitivity = MatchmakingStyle.motion.parallaxSensitivity,
				revealOrder = k,
				revealed = true,
				selected = false,
				size = UDim2.fromScale(1, 1),
				subtitle = entry.subtitle,
				tag = entry.tag,
				timerEndsAt = entry.timerEndsAt,
				title = entry.title,
				scaleType = entry.scaleType
			})
		})
	end

	local v7 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Active = true,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Name = "EventDifficultyWindow",
		Position = UDim2.fromScale(0.5, 0.5),
		SelectionGroup = true,
		Size = UDim2.fromScale(0.7, 1),
		ZIndex = 4
	}

	local v8 = {
		Close = props.onClose and createElement(RadioCloseButton, {
			AnchorPoint = Vector2.new(1, 0),
			ButtonRef = buttonRef2,
			Position = UDim2.fromScale(0.9, 0.025),
			Size = UDim2.fromOffset(44, 44),
			ZIndex = 30,
			onActivated = function()
				if props.onActivated then
					props.onActivated()
				end

				if props.onClose then
					props.onClose()
				end
			end
		}),
		Header = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundTransparency = 1,
			Position = udim,
			Size = udim2,
			ZIndex = 5
		}, {
			Title = createElement(TextLabel, {
				AnchorPoint = Vector2.new(0.5, 0),
				BackgroundTransparency = 1,
				FontWeight = "Black",
				Position = UDim2.fromScale(0.5, 0),
				Size = UDim2.fromScale(0.84, 0.62),
				Text = "Choose a Difficulty",
				TextScaled = false,
				TextSize = textSize,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 6
			}),
			Subtitle = createElement(TextLabel, {
				AnchorPoint = Vector2.new(0.5, 0),
				BackgroundTransparency = 1,
				FontWeight = "SemiBold",
				Position = UDim2.fromScale(0.5, 0.64),
				Size = UDim2.fromScale(0.84, 0.28),
				Text = "Select a difficulty",
				TextColor3 = MatchmakingStyle.colors.textMuted,
				TextScaled = false,
				TextSize = textSize2,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 6
			})
		}),
		SelectedMode = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundColor3 = MatchmakingStyle.colors.surface,
			BackgroundTransparency = MatchmakingStyle.transparency.surface,
			BorderSizePixel = 0,
			Position = udim3,
			Size = udim4,
			ZIndex = 5
		}, {
			Corner = createElement("UICorner", {
				CornerRadius = MatchmakingStyle.cornerRadius.panel
			}),
			Stroke = createElement("UIStroke", {
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Color = MatchmakingStyle.colors.borderMuted,
				Thickness = MatchmakingStyle.strokeThickness.thin,
				Transparency = MatchmakingStyle.transparency.border
			}),
			Icon = createElement(ImageLabel, {
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundTransparency = 1,
				Image = 17275148743,
				ImageColor3 = success,
				Position = UDim2.new(0, 18, 0.5, 0),
				ScaleType = Enum.ScaleType.Fit,
				Size = UDim2.fromOffset(28, 28),
				ZIndex = 6,
				disableSpinner = true
			}),
			SelectedModeLabel = createElement(TextLabel, {
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundTransparency = 1,
				FontWeight = "Bold",
				Position = UDim2.new(0, 58, 0.5, 0),
				Size = UDim2.new(1, -76, 0.55, 0),
				Text = `Selected Night: {props.title}`,
				TextColor3 = MatchmakingStyle.colors.textStrong,
				TextScaled = false,
				TextSize = textSize3,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 7
			})
		}),
		GridArea = 0
	}

	local v9 = {
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundTransparency = 1,
		Position = udim5,
		SelectionGroup = true,
		Size = udim6,
		ZIndex = 5
	}

	local v10 = {
		AspectRatio = createElement("UIAspectRatioConstraint", {
			AspectRatio = 1.55,
			AspectType = Enum.AspectType.FitWithinMaxSize
		}),
		Cards = createElement(
			"Frame",
			{
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 5
			},
			children
		),
		Replay = 0,
		Back = 0
	}
	local replay

	if v6 then
		replay = createElement(ActionButton, {
			AnchorPoint = Vector2.zero,
			ButtonRef = buttonRef3,
			Disabled = state or v5,
			Label = "Replay Cutscene",
			OnActivated = function()
				if props.onActivated then
					props.onActivated()
				end

				local onReplayCutscene = props.onReplayCutscene

				if replayCutsceneId and onReplayCutscene and not v5 then
					if v3.current then
						return
					end

					v3.current = true
					setState(true)
					onReplayCutscene(replayCutsceneId, function()
						v3.current = false

						if v4.current then
							setState(false)
						end
					end)
				end
			end,
			Position = udim9,
			Size = udim10,
			TextSize = textSize4,
			TextSizeIsScaled = true,
			ZIndex = 8
		})
	end

	v10.Replay = replay

	v10.Back = createElement(ActionButton, {
		AnchorPoint = Vector2.new(1, 0),
		BackgroundColor3 = Color3.fromRGB(116, 120, 128),
		ButtonRef = buttonRef,
		Label = "Back",
		OnActivated = function()
			if props.onActivated then
				props.onActivated()
			end

			props.onBack()
		end,
		Position = udim7,
		Size = udim8,
		StrokeColor = Color3.fromRGB(78, 81, 88),
		TextSize = textSize4,
		TextSizeIsScaled = true,
		ZIndex = 8
	})
	v8.GridArea = createElement("Frame", v9, v10)
	return createElement("Frame", v7, v8)
end

return memo(EventDifficultyWindow)