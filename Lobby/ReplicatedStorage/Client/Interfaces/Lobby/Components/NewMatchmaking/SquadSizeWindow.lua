local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local ActionButton = require(ReplicatedStorage.Client.Interfaces.Components.ActionButton)
local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)
local MatchmakingCard = require(script.Parent.MatchmakingCard)
local MatchmakingModel = require(script.Parent.MatchmakingModel)
local MatchmakingSquadArtwork = require(script.Parent.MatchmakingSquadArtwork)
local MatchmakingStyle = require(script.Parent.MatchmakingStyle)

local RadioCloseButton = require(ReplicatedStorage.Client.Interfaces.Game.Components.Radio.RadioCloseButton)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)
local useFontScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useFontScale)

local createElement = React.createElement
local memo = React.memo
local useRef = React.useRef

local udim = UDim2.fromScale(0.5, 0.03)
local udim2 = UDim2.fromScale(0.5, 0.1)
local udim3 = UDim2.fromScale(0.5, 0.17)
local udim4 = UDim2.fromScale(0.5, 0.075)
local udim5 = UDim2.fromScale(0.5, 0.29)
local udim6 = UDim2.fromScale(0.76, 0.55)
local udim7 = UDim2.fromScale(0.49, 0.49)
local udim8 = UDim2.fromScale(1, 1.025)
local udim9 = UDim2.fromScale(0.3, 0.125)

local success = MatchmakingStyle.colors.success

local function isPlayerCountAvailable(playerCount: number, p: number, p2: number): boolean -- 1 equivalent call inferred from this helper
	return p <= playerCount and playerCount <= p2
end

local function getCardLayout(playerCount: number, p: number)
	if p == 1 then
		return UDim2.fromScale(0.255, 0.255), udim7
	elseif p == 2 then
		return UDim2.fromScale(playerCount == 1 and 0 or 0.51, 0.255), udim7
	end

	if p == 3 and playerCount == 3 then
		return UDim2.fromScale(0, 0.51), UDim2.fromScale(1, 0.49)
	end

	local v = playerCount - 1

	if p > 4 then
		return UDim2.fromScale(v % 2 * 0.51, math.floor(v / 2) * 0.34), UDim2.fromScale(0.49, 0.32)
	end

	return UDim2.fromScale(v % 2 * 0.51, math.floor(v / 2) * 0.51), udim7
end

local function configureSelectionNavigation(p, p2, p3, p4, p5, p6, p7, p8, p9: number, p10: number, focusFirstCard: boolean?)
	local current = p.current
	local current2 = p2.current
	local current3 = p3.current
	local current4 = p4.current
	local current5 = p5.current
	local current6 = p6.current
	local current7 = p7.current
	local current8 = p8.current

	if not current then
		return nil
	end

	local v = {}

	for k, button in { current3, current4, current5, current6, current7, current8 } do
		if button and k <= p10 then
			table.insert(v, { button = button, playerCount = k })
		end
	end

	local buttons = {}
	local buttonsByPlayerCount = {}

	for _, v2 in v do
		if not isPlayerCountAvailable(v2.playerCount, p9, p10) then -- inferred equivalent call
			continue
		end

		table.insert(buttons, v2.button)
		buttonsByPlayerCount[v2.playerCount] = v2.button
	end

	for k, v2 in buttonsByPlayerCount do
		if p10 == 1 then
			v2.NextSelectionUp = current2
			v2.NextSelectionDown = current
		elseif p10 == 2 then
			local v3 = k == 1
			local nextSelectionLeft

			if not v3 then
				nextSelectionLeft = buttonsByPlayerCount[1]
			end

			v2.NextSelectionLeft = nextSelectionLeft
			local nextSelectionRight

			if v3 then
				nextSelectionRight = buttonsByPlayerCount[2]
			end

			v2.NextSelectionRight = nextSelectionRight
			v2.NextSelectionUp = current2
			v2.NextSelectionDown = current
		elseif p10 == 3 and k == 3 then
			v2.NextSelectionUp = buttonsByPlayerCount[1] or buttonsByPlayerCount[2] or current2
			v2.NextSelectionDown = current
		else
			local v3 = k % 2 == 1
			local nextSelectionLeft

			if not v3 then
				nextSelectionLeft = buttonsByPlayerCount[k - 1]
			end

			v2.NextSelectionLeft = nextSelectionLeft
			local nextSelectionRight

			if v3 then
				nextSelectionRight = buttonsByPlayerCount[k + 1]
			end

			v2.NextSelectionRight = nextSelectionRight

			v2.NextSelectionUp = buttonsByPlayerCount[k - 2] or current2
			local nextSelectionDown

			if p10 == 3 and k == 2 then
				nextSelectionDown = buttonsByPlayerCount[3] or current
			else
				nextSelectionDown = buttonsByPlayerCount[k + 2] or current
			end

			v2.NextSelectionDown = nextSelectionDown
		end
	end

	local v2 = { current }

	for _, v3 in v do
		table.insert(v2, v3.button)
	end

	if current2 then
		table.insert(v2, current2)
	end

	local v3 = buttons[1] or current
	current.NextSelectionUp = buttons[#buttons] or current2

	if current2 then
		current2.NextSelectionDown = v3
	end

	local selectedObject = GuiService.SelectedObject
	local v4 = false

	for _, v5 in v do
		if selectedObject == v5.button then
			v4 = table.find(buttons, selectedObject) == nil
			break
		end
	end

	local v5 = false

	if focusFirstCard or v4 then
		task.defer(function()
			if not v5 and v3.Parent then
				GuiService.SelectedObject = v3
			end
		end)
	end

	return function()
		v5 = true

		for _, v6 in v2 do
			v6.NextSelectionUp = nil
			v6.NextSelectionDown = nil
			v6.NextSelectionLeft = nil
			v6.NextSelectionRight = nil
		end
	end
end

local function SquadSizeWindow(props)
	local buttonRef = useRef(nil)
	local buttonRef2 = useRef(nil)
	local v = useRef(nil)
	local v2 = useRef(nil)
	local v3 = useRef(nil)
	local v4 = useRef(nil)
	local v5 = useRef(nil)
	local v6 = useRef(nil)

	local v7 = math.max(math.floor(props.currentPartySize or 1), 1)
	local v8 = math.min(
		math.clamp(math.floor(props.maxPlayers or 4), 1, 6),
		(math.clamp(math.floor(props.modeEntry.maxPlayers or 4), 1, 6))
	)
	local textSize = useFontScale(MatchmakingStyle.getFontSize("header1", false))
	local textSize2 = useFontScale(MatchmakingStyle.getFontSize("subheader1", false))
	local textSize3 = useFontScale(MatchmakingStyle.getFontSize("header3", false))
	local textSize4 = useFontScale(MatchmakingStyle.getFontSize("button", false))

	React.useEffect(function()
		return configureSelectionNavigation(buttonRef, buttonRef2, v, v2, v3, v4, v5, v6, v7, v8, props.focusFirstCard)
	end, { v7, v8, props.focusFirstCard })

	local children = {}

	for k, v9 in MatchmakingModel.SQUAD_SIZE_OPTIONS do
		if v8 < v9.playerCount then
			continue
		end

		local locked = v9.playerCount < v7

		local cardLayout, size = getCardLayout(v9.playerCount, v8)

		local formatted = `SquadSize_{v9.id}`
		local v10 = {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ClipsDescendants = false,
			Name = `SquadSize_{v9.title}`,
			Position = cardLayout,
			Size = size
		}

		local v11 = {
			artwork = createElement(MatchmakingSquadArtwork, {
				backgroundImage = v9.backgroundImage,
				foregroundImage = v9.foregroundImage
			}),
			buttonRef = 0,
			compact = true,
			denseChin = true,
			image = 0,
			locked = 0,
			lockReason = 0,
			onActivated = 0,
			parallaxSensitivity = 0,
			revealOrder = 0,
			revealed = true,
			selected = 0,
			size = 0,
			subtitle = 0,
			title = 0
		}
		local buttonRef3

		if v9.id == "solo" then
			buttonRef3 = v
		elseif v9.id == "duo" then
			buttonRef3 = v2
		elseif v9.id == "trio" then
			buttonRef3 = v3
		elseif v9.id == "quad" then
			buttonRef3 = v4
		else
			buttonRef3 = if v9.id == "five" then v5 else v6
		end

		v11.buttonRef = buttonRef3

		v11.image = v9.backgroundImage
		v11.locked = locked
		v11.lockReason = locked and "Party size too big." or nil
		function v11.onActivated()
			if props.onActivated then
				props.onActivated()
			end

			props.onSquadSizeActivated(v9.id)
		end
		v11.parallaxSensitivity = MatchmakingStyle.motion.parallaxSensitivity
		v11.revealOrder = k

		v11.selected = not locked and props.selectedSizeId == v9.id
		v11.size = UDim2.fromScale(1, 1)
		v11.subtitle = v9.subtitle
		v11.title = v9.title
		children[formatted] = createElement("Frame", v10, {
			Card = createElement(MatchmakingCard, v11)
		})
	end

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Active = true,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Name = "SquadSizeWindow",
		SelectionGroup = true,
		Size = UDim2.fromScale(0.7, 1),
		Position = UDim2.fromScale(0.5, 0.5),
		ZIndex = 4
	}, {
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
				Text = "Choose a Squad Size",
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
				Text = "Select the maximum number of players for this run.",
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
				Text = `Selected Gamemode: {props.modeEntry.title}`,
				TextColor3 = MatchmakingStyle.colors.textStrong,
				TextScaled = false,
				TextSize = textSize3,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 7
			})
		}),
		GridArea = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundTransparency = 1,
			Position = udim5,
			SelectionGroup = true,
			Size = udim6,
			ZIndex = 5
		}, {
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
			Back = createElement(ActionButton, {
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
				Position = udim8,
				Size = udim9,
				StrokeColor = Color3.fromRGB(78, 81, 88),
				TextSize = textSize4,
				TextSizeIsScaled = true,
				ZIndex = 8
			})
		})
	})
end

return memo(SquadSizeWindow)