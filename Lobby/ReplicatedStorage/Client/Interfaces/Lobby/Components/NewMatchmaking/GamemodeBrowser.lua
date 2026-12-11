local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local React = require(ReplicatedStorage.Shared.UI.React)

local ArcadeDocumentSection = require(script.Parent.ArcadeDocumentSection)
local EventDocumentSection = require(script.Parent.EventDocumentSection)
local GamemodeSectionParts = require(script.Parent.GamemodeSectionParts)
local MatchmakingModel = require(script.Parent.MatchmakingModel)
local MatchmakingScroll = require(script.Parent.MatchmakingScroll)
local MatchmakingSections = require(script.Parent.MatchmakingSections)
local MatchmakingStyle = require(script.Parent.MatchmakingStyle)

local NavButton = require(ReplicatedStorage.Client.Interfaces.Universal.Components.Inventory.NavButton)
local PvpDocumentSection = require(script.Parent.PvpDocumentSection)

local RadioCloseButton = require(ReplicatedStorage.Client.Interfaces.Game.Components.Radio.RadioCloseButton)
local SandboxDocumentSection = require(script.Parent.SandboxDocumentSection)
local StoryDocumentSection = require(script.Parent.StoryDocumentSection)
local SurvivalDocumentSection = require(script.Parent.SurvivalDocumentSection)
local useFontScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useFontScale)

local createElement = React.createElement
local memo = React.memo
local useEffect = React.useEffect
local useMemo = React.useMemo
local useRef = React.useRef
local useState = React.useState

local function playStoryCutscene(p: number, p2: number, callback) -- 1 equivalent call inferred from this helper
	local CutSceneController = require(ReplicatedStorage.Client.Controllers.Shared.CutSceneController)

	CutSceneController.PlayStoryLocal(p, p2):finally(callback):catch(warn)
end

local visible = MatchmakingSections.visible
local order = MatchmakingSections.order
local layoutOrder = MatchmakingSections.layoutOrder
local getSandboxSectionHeight = GamemodeSectionParts.getSandboxSectionHeight

local function getAspectFittedSize(viewportSize: Vector2, regular: number)
	if viewportSize.X <= 0 or viewportSize.Y <= 0 then
		return Vector2.zero
	end

	if regular < viewportSize.X / viewportSize.Y then
		return Vector2.new(viewportSize.Y * regular, viewportSize.Y)
	end

	return Vector2.new(viewportSize.X, viewportSize.X / regular)
end

local function Navigation(props)
	local textSize = useFontScale(MatchmakingStyle.getFontSize("button", props.compact))
	local count = #visible
	local v = props.narrow and 2 or props.compact and 3 or 6
	local v2 = -(v * (count - 1) + 10) / count
	local fillDirection

	if props.compact then
		fillDirection = Enum.FillDirection.Horizontal
	else
		fillDirection = Enum.FillDirection.Vertical
	end

	local children = {
		Layout = createElement("UIListLayout", {
			FillDirection = fillDirection,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0, v),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center
		}),
		Padding = createElement("UIPadding", {
			PaddingBottom = UDim.new(0, props.compact and 4 or 6),
			PaddingLeft = UDim.new(0, props.compact and 5 or 6),
			PaddingRight = UDim.new(0, props.compact and 5 or 6),
			PaddingTop = UDim.new(0, props.compact and 4 or 6)
		})
	}

	for k, v3 in visible do
		local nav = v3.nav
		local formatted = `TabSlot_{v3.id}`
		local size

		if props.compact then
			size = UDim2.new(1 / count, v2, 0, 50)
		else
			size = UDim2.new(1, 0, 0, 74)
		end

		local v4 = {
			buttonSize = props.narrow and 0.64 or props.compact and 0.7 or 0.88,
			enabled = v3.id == props.activeTab,
			flipped = false,
			glow = nav.glow,
			highlightColor = nav.highlightColor,
			icon = nav.icon,
			iconScale = nav.iconScale,
			layoutOrder = k,
			onClick = function()
				props.onActivated()
				props.onTabActivated(v3.id)
			end,
			size = 0,
			textSize = 0,
			title = 0,
			zIndex = 211
		}
		local size2

		if props.compact then
			size2 = UDim2.new(1, 0, 0, 46)
		else
			size2 = UDim2.new(1, -12, 0, 62)
		end

		v4.size = size2
		v4.textSize = textSize
		v4.title = nav.title
		children[formatted] = createElement("Frame", {
			BackgroundTransparency = 1,
			LayoutOrder = k,
			Size = size
		}, {
			Button = createElement(NavButton, v4)
		})
	end

	local anchorPoint

	if props.compact then
		anchorPoint = Vector2.new(0.5, 0)
	else
		anchorPoint = Vector2.zero
	end

	local v3 = {
		AnchorPoint = anchorPoint,
		BackgroundColor3 = Color3.fromRGB(24, 29, 35),
		BackgroundTransparency = MatchmakingStyle.transparency.surface,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		AutomaticSize = 0,
		Position = 0,
		SelectionGroup = true,
		Size = 0,
		ZIndex = 210
	}
	local automaticSize

	if props.compact then
		automaticSize = Enum.AutomaticSize.None
	else
		automaticSize = Enum.AutomaticSize.Y
	end

	v3.AutomaticSize = automaticSize
	local position

	if props.compact then
		position = UDim2.new(0.5, 0, 0, 8)
	else
		position = UDim2.new(0, 12, 0.1, 0)
	end

	v3.Position = position
	local size

	if props.compact then
		size = UDim2.new(1, -48, 0, 58)
	else
		size = UDim2.fromOffset(90, 0)
	end

	v3.Size = size

	local children2 = {
		CompactSize = props.compact and createElement("UISizeConstraint", {
			MaxSize = Vector2.new(430, 58)
		}),
		Corner = 0,
		Stroke = 0,
		Gradient = 0,
		Content = 0
	}
	local cornerRadius

	if props.compact then
		cornerRadius = MatchmakingStyle.cornerRadius.navigationCompact
	else
		cornerRadius = MatchmakingStyle.cornerRadius.navigation
	end

	children2.Corner = createElement("UICorner", { CornerRadius = cornerRadius })

	children2.Stroke = createElement("UIStroke", {
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Color = MatchmakingStyle.colors.border,
		Thickness = MatchmakingStyle.strokeThickness.thick,
		Transparency = MatchmakingStyle.transparency.stroke
	})

	children2.Gradient = createElement("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(45, 47, 50)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(13, 17, 21))
		}),
		Rotation = props.compact and 0 or 90
	})
	local automaticSize2

	if props.compact then
		automaticSize2 = Enum.AutomaticSize.None
	else
		automaticSize2 = Enum.AutomaticSize.Y
	end

	local size2

	if props.compact then
		size2 = UDim2.fromScale(1, 1)
	else
		size2 = UDim2.fromScale(1, 0)
	end

	children2.Content = createElement(
		"Frame",
		{ BackgroundTransparency = 1, AutomaticSize = automaticSize2, Size = size2 },
		children
	)
	return createElement("Frame", v3, children2)
end

local function createSectionRefs()
	local sectionRefs = {}

	for _, allId in MatchmakingSections.allIds do
		sectionRefs[allId] = React.createRef()
	end

	return sectionRefs
end

local function GamemodeBrowser(props)
	local storySections = props.storySections

	local storyEntrySelection, v = MatchmakingModel.resolveStoryEntrySelection(storySections, nil, nil)
	local v2

	if props.initialTab and layoutOrder[props.initialTab] then
		v2 = props.initialTab
	else
		v2 = order[1]
	end

	local state, setState = useState(v2)
	local state2, setState2 = useState(false)
	local state3, setState3 = useState(nil)
	local v3

	if v then
		v3 = v.id
	end

	local state4, setState4 = useState(v3)
	local v4

	if storyEntrySelection then
		v4 = storyEntrySelection.id
	end

	local state5, setState5 = useState(v4)

	local ref = useRef(nil)
	local v5 = useRef(nil)
	local v6 = useRef(nil)
	local v7 = useRef(nil)
	local v8 = useRef(nil)
	local v9 = useRef(true)
	local v10 = useRef({})

	local v11 = useMemo(createSectionRefs, {})

	local compact = props.compact
	local viewportSize = props.viewportSize
	local v12

	if compact then
		v12 = viewportSize
	else
		v12 = getAspectFittedSize(viewportSize, MatchmakingStyle.aspectRatios.regular)
	end

	local narrow = v12.X < 650
	local documentWidth

	if compact then
		documentWidth = math.max(v12.X - 106, 1)
	else
		documentWidth = math.max(v12.X - 154, 320)
	end

	local v13 = math.max(compact and 58 or 30, viewportSize.Y - getSandboxSectionHeight(documentWidth, narrow, compact))

	local function cancelScrollTween() -- 6 equivalent calls inferred from this helper
		local current = v7.current
		v7.current = nil

		if current then
			current:Disconnect()
		end

		local current2 = v8.current
		v8.current = nil

		if current2 then
			current2:Cancel()
		end
	end

	local function activateMode(p, p2) -- 5 equivalent calls inferred from this helper
		cancelScrollTween() -- inferred equivalent call
		local selectedObject = GuiService.SelectedObject
		local current = ref.current

		if not (selectedObject and current and selectedObject:IsDescendantOf(current)) then
			selectedObject = nil
		end

		v5.current = selectedObject

		setState(p)
		props.onModeActivated(p, p2, v5.current ~= nil)
	end

	local function activateEventNight(p: string, p2) -- 1 equivalent call inferred from this helper
		cancelScrollTween() -- inferred equivalent call
		local selectedObject = GuiService.SelectedObject
		local current = ref.current

		if not (selectedObject and current and selectedObject:IsDescendantOf(current)) then
			selectedObject = nil
		end

		v5.current = selectedObject

		setState("Event")
		props.onEventNightActivated(p, p2, v5.current ~= nil)
	end

	local function scrollToSection(p, flag: boolean?): boolean
		local current = v6.current
		local current2 = v11[p].current

		if not (current and current.Parent and current2 and current2.Parent) then
			return false
		end

		local centeredTargetCanvasY = MatchmakingScroll.getCenteredTargetCanvasY(
			current.CanvasPosition.Y,
			current.AbsolutePosition.Y,
			current2.AbsolutePosition.Y,
			current2.AbsoluteSize.Y,
			current.AbsoluteCanvasSize.Y,
			current.AbsoluteWindowSize.Y,
			compact and 78 or 0
		)

		setState(p)
		cancelScrollTween() -- inferred equivalent call
		local vector2 = Vector2.new(current.CanvasPosition.X, centeredTargetCanvasY)

		if not flag or math.abs(current.CanvasPosition.Y - centeredTargetCanvasY) <= 0.5 then
			current.CanvasPosition = vector2
			return true
		end

		local tween = TweenService:Create(
			current,
			TweenInfo.new(
				MatchmakingStyle.motion.navigationScrollDuration,
				Enum.EasingStyle.Exponential,
				Enum.EasingDirection.Out
			),
			{ CanvasPosition = vector2 }
		)

		v8.current = tween
		v7.current = tween.Completed:Connect(function()
			if v8.current ~= tween then
				return
			end

			v8.current = nil
			local current3 = v7.current
			v7.current = nil

			if current3 then
				current3:Disconnect()
			end
		end)
		tween:Play()

		return true
	end

	local function isDocumentLayoutReady(): boolean
		local current = v6.current

		if
			viewportSize.X <= 0
			or viewportSize.Y <= 0
			or not current
			or not current.Parent
			or current.AbsoluteWindowSize.Y <= 0
			or current.AbsoluteCanvasSize.Y <= 0
		then
			return false
		end

		local v14 = nil

		for _, v15 in order do
			local current2 = v11[v15].current

			if not current2 or not current2.Parent or current2.AbsoluteSize.Y <= 0 then
				return false
			end

			local y = current2.AbsolutePosition.Y

			if v14 and y <= v14 then
				return false
			end

			v14 = y
		end

		return true
	end

	local function applyInitialScroll()
		if not (v9.current and isDocumentLayoutReady()) then
			return
		end

		local v14 = v2
		local current = v6.current
		local current2 = v11[v14].current
		local flag

		if current and current.Parent and current2 and current2.Parent then
			local centeredTargetCanvasY = MatchmakingScroll.getCenteredTargetCanvasY(
				current.CanvasPosition.Y,
				current.AbsolutePosition.Y,
				current2.AbsolutePosition.Y,
				current2.AbsoluteSize.Y,
				current.AbsoluteCanvasSize.Y,
				current.AbsoluteWindowSize.Y,
				compact and 78 or 0
			)

			setState(v14)
			cancelScrollTween() -- inferred equivalent call
			current.CanvasPosition = Vector2.new(current.CanvasPosition.X, centeredTargetCanvasY)
			flag = true
		else
			flag = false
		end

		if flag then
			v9.current = false
		end
	end

	local function updateActiveSection(data)
		if v8.current then
			return
		end

		if math.max(data.AbsoluteCanvasSize.Y - data.AbsoluteWindowSize.Y, 0) - data.CanvasPosition.Y <= 2 then
			setState(order[#order])
			return
		end

		local v14 = compact and 78 or 0
		local v15 = data.AbsolutePosition.Y + v14 + (data.AbsoluteWindowSize.Y - v14) / 2
		local v16 = order[1]

		for _, v17 in order do
			local current = v11[v17].current

			if current and current.AbsolutePosition.Y <= v15 then
				v16 = v17
			else
				break
			end
		end

		setState(function(p)
			return if p == v16 then p else v16
		end)
	end

	local function interruptScrollForInput(p, p2)
		local userInputType = p2.UserInputType
		local v14 = string.find(userInputType.Name, "Gamepad", 1, true) ~= nil

		if
			userInputType ~= Enum.UserInputType.Touch
			and userInputType ~= Enum.UserInputType.MouseButton1
			and userInputType ~= Enum.UserInputType.MouseWheel
			and not v14
		then
			return
		end

		cancelScrollTween() -- inferred equivalent call
		updateActiveSection(p)
	end

	useEffect(function()
		local v14 = false
		task.defer(function()
			if not v14 and v9.current then
				if not isDocumentLayoutReady() then
					return
				end

				local v15 = v2
				local current = v6.current
				local current2 = v11[v15].current
				local flag

				if current and current.Parent and current2 and current2.Parent then
					local centeredTargetCanvasY = MatchmakingScroll.getCenteredTargetCanvasY(
						current.CanvasPosition.Y,
						current.AbsolutePosition.Y,
						current2.AbsolutePosition.Y,
						current2.AbsoluteSize.Y,
						current.AbsoluteCanvasSize.Y,
						current.AbsoluteWindowSize.Y,
						compact and 78 or 0
					)

					setState(v15)
					cancelScrollTween() -- inferred equivalent call
					current.CanvasPosition = Vector2.new(current.CanvasPosition.X, centeredTargetCanvasY)
					flag = true
				else
					flag = false
				end

				if flag then
					v9.current = false
				end
			end
		end)

		return function()
			v14 = true
		end
	end, {})

	useEffect(function()
		return cancelScrollTween
	end, {})

	useEffect(function()
		if not props.active then
			return
		end

		local current = v5.current

		if not current then
			return
		end

		local flag = false
		local thread = task.defer(function()
			for _ = 1, 12 do
				if flag then
					break
				end

				local current2 = ref.current

				if current.Parent and current2 and current2.Active and current2.Visible then
					GuiService.SelectedObject = current
					break
				end

				if not current.Parent then
					break
				end

				task.wait()
			end
		end)

		return function()
			flag = true

			if coroutine.status(thread) ~= "dead" then
				task.cancel(thread)
			end
		end
	end, { props.active })

	local function confirmStorySelection()
		local storyEntrySelection2, v14 = MatchmakingModel.resolveStoryEntrySelection(storySections, state5, state4)

		if storyEntrySelection2 and v14 and v14.kind == "Mission" then
			setState2(false)
			setState3(nil)
			activateMode("Story", MatchmakingModel.createStoryModeEntry(storyEntrySelection2, v14)) -- inferred equivalent call
		else
			setState2(true)
			setState3("Choose an unlocked mission before continuing.")
		end
	end

	local v14 = (viewportSize - v12) / 2
	local udim = UDim2.fromOffset(v14.X + (compact and 82 or 116), v14.Y + (compact and 78 or 22))
	local udim2

	if viewportSize.X > 0 and viewportSize.Y > 0 then
		udim2 = UDim2.fromOffset(viewportSize.X, viewportSize.Y)
	else
		udim2 = UDim2.fromScale(1, 1)
	end

	local revealContext = {
		active = props.active,
		cycle = props.revealCycle,
		onActivated = props.onActivated,
		revealedEntries = v10.current,
		viewportRef = v6
	}

	local v15 = {
		compact = compact,
		documentWidth = documentWidth,
		entries = props.modeGroups.Event,
		mostPopularCategory = props.mostPopularCategory,
		narrow = narrow,
		onNightActivated = function(p, p2)
			activateEventNight(p, p2) -- inferred equivalent call
		end,
		playerCount = 0,
		revealContext = 0,
		layoutOrder = 0,
		sectionRef = 0
	}
	local playerCount

	if props.playerCounts then
		playerCount = props.playerCounts.Event
	end

	v15.playerCount = playerCount
	v15.revealContext = revealContext
	v15.layoutOrder = layoutOrder.Event
	v15.sectionRef = v11.Event
	local children = {
		Event = createElement(EventDocumentSection, v15),
		Story = 0,
		Survival = 0,
		PVP = 0,
		Arcade = 0,
		Sandbox = 0
	}

	local v16 = {
		active = props.active,
		compact = compact,
		isPartyLeader = props.isPartyLeader,
		loadMissionRewards = props.loadStoryMissionRewards,
		mostPopularCategory = props.mostPopularCategory,
		onActivated = props.onActivated,
		onCutsceneActivated = function(p, p2, p3)
			setState2(false)
			setState3(nil)
			playStoryCutscene(p, p2, p3) -- inferred equivalent call
		end,
		onEntryActivated = function(p)
			local storyEntrySelection2 = MatchmakingModel.resolveStoryEntrySelection(storySections, state5, nil)
			local v16

			if storyEntrySelection2 then
				v16 = MatchmakingModel.findStoryEntry(storyEntrySelection2, p)
			end

			if v16 and not v16.locked then
				setState4(v16.id)
				setState3(nil)
			end
		end,
		onPlayActivated = confirmStorySelection,
		onSectionActivated = function(p)
			local section = MatchmakingModel.findSection(storySections, p)

			if not section or section.locked then
				return
			end

			local _, v16 = MatchmakingModel.resolveStoryEntrySelection(storySections, section.id, nil)
			setState5(section.id)
			local v17

			if v16 then
				v17 = v16.id
			end

			setState4(v17)
			setState3(nil)
		end,
		playerCount = 0,
		revealCycle = 0,
		layoutOrder = 0,
		sectionRef = 0,
		sections = 0,
		selectedEntryId = 0,
		selectedSectionId = 0,
		getSuggestedTowerActionColor = 0,
		getSuggestedTowerActionText = 0,
		isSuggestedTowerActionDisabled = 0,
		onSuggestedTowerView = 0,
		statusIsError = 0,
		statusText = 0,
		viewportRef = 0,
		viewportHeight = 0
	}
	local playerCount2

	if props.playerCounts then
		playerCount2 = props.playerCounts.Story
	end

	v16.playerCount = playerCount2
	v16.revealCycle = props.revealCycle
	v16.layoutOrder = layoutOrder.Story
	v16.sectionRef = v11.Story
	v16.sections = storySections
	v16.selectedEntryId = state4
	v16.selectedSectionId = state5
	v16.getSuggestedTowerActionColor = props.getSuggestedTowerActionColor
	v16.getSuggestedTowerActionText = props.getSuggestedTowerActionText
	v16.isSuggestedTowerActionDisabled = props.isSuggestedTowerActionDisabled
	v16.onSuggestedTowerView = props.onSuggestedTowerView
	v16.statusIsError = state2
	v16.statusText = state3
	v16.viewportRef = v6
	v16.viewportHeight = viewportSize.Y
	children.Story = createElement(StoryDocumentSection, v16)

	local v17 = {
		compact = compact,
		documentWidth = documentWidth,
		entries = props.modeGroups.Survival,
		mostPopularCategory = props.mostPopularCategory,
		narrow = narrow,
		onModeActivated = function(p)
			activateMode("Survival", p) -- inferred equivalent call
		end,
		playerCount = 0,
		revealContext = 0,
		layoutOrder = 0,
		sectionRef = 0,
		viewportHeight = 0
	}
	local playerCount3

	if props.playerCounts then
		playerCount3 = props.playerCounts.Survival
	end

	v17.playerCount = playerCount3
	v17.revealContext = revealContext
	v17.layoutOrder = layoutOrder.Survival
	v17.sectionRef = v11.Survival
	v17.viewportHeight = viewportSize.Y
	children.Survival = createElement(SurvivalDocumentSection, v17)

	local v18 = {
		compact = compact,
		documentWidth = documentWidth,
		entries = props.modeGroups.PVP,
		mostPopularCategory = props.mostPopularCategory,
		narrow = narrow,
		onModeActivated = function(p)
			activateMode("PVP", p) -- inferred equivalent call
		end,
		playerCount = 0,
		revealContext = 0,
		layoutOrder = 0,
		sectionRef = 0
	}
	local playerCount4

	if props.playerCounts then
		playerCount4 = props.playerCounts.PVP
	end

	v18.playerCount = playerCount4
	v18.revealContext = revealContext
	v18.layoutOrder = layoutOrder.PVP
	v18.sectionRef = v11.PVP
	children.PVP = createElement(PvpDocumentSection, v18)

	local v19 = {
		compact = compact,
		documentWidth = documentWidth,
		entries = props.modeGroups.Arcade,
		hasTrialMode = props.hasTrialMode,
		mostPopularCategory = props.mostPopularCategory,
		narrow = narrow,
		onModeActivated = function(p)
			activateMode("Arcade", p) -- inferred equivalent call
		end,
		playerCount = 0,
		revealContext = 0,
		layoutOrder = 0,
		sectionRef = 0
	}
	local playerCount5

	if props.playerCounts then
		playerCount5 = props.playerCounts.Arcade
	end

	v19.playerCount = playerCount5
	v19.revealContext = revealContext
	v19.layoutOrder = layoutOrder.Arcade
	v19.sectionRef = v11.Arcade
	children.Arcade = createElement(ArcadeDocumentSection, v19)

	local v20 = {
		compact = compact,
		documentWidth = documentWidth,
		entries = props.modeGroups.Sandbox,
		mostPopularCategory = props.mostPopularCategory,
		narrow = narrow,
		onModeActivated = function(p)
			activateMode("Sandbox", p) -- inferred equivalent call
		end,
		playerCount = 0,
		revealContext = 0,
		layoutOrder = 0,
		sectionRef = 0
	}
	local playerCount6

	if props.playerCounts then
		playerCount6 = props.playerCounts.Sandbox
	end

	v20.playerCount = playerCount6
	v20.revealContext = revealContext
	v20.layoutOrder = layoutOrder.Sandbox
	v20.sectionRef = v11.Sandbox
	children.Sandbox = createElement(SandboxDocumentSection, v20)

	local v21 = {
		Layout = createElement("UIListLayout", {
			Padding = UDim.new(0, compact and 20 or 26),
			SortOrder = Enum.SortOrder.LayoutOrder
		}),
		Padding = createElement("UIPadding", { PaddingBottom = UDim.new(0, v13) })
	}

	for _, v22 in order do
		v21[v22] = children[v22]
	end

	local v22 = {
		Active = props.active,
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Name = "GamemodeBrowser",
		Position = UDim2.fromScale(0.5, 0.5),
		Selectable = false,
		Size = udim2,
		Visible = props.active,
		ref = ref
	}

	local children2 = {
		Sections = createElement("ScrollingFrame", {
			Active = true,
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			CanvasSize = UDim2.fromOffset(0, 0),
			ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
			Name = "MatchmakingSections",
			ScrollBarImageColor3 = Color3.fromRGB(184, 195, 206),
			ScrollBarImageTransparency = 0.12,
			ScrollBarThickness = 7,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			Selectable = false,
			SelectionGroup = true,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 1,
			ref = v6,
			[React.Change.AbsoluteCanvasSize] = function()
				task.defer(applyInitialScroll)
			end,
			[React.Change.CanvasPosition] = updateActiveSection,
			[React.Event.InputBegan] = interruptScrollForInput,
			[React.Event.InputChanged] = interruptScrollForInput
		}, {
			Document = createElement("Frame", {
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Position = udim,
				Size = UDim2.fromOffset(documentWidth, 0)
			}, v21)
		}),
		Window = 0
	}

	local v23 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		ZIndex = 200
	}

	local v24 = {
		AspectRatio = not compact and createElement("UIAspectRatioConstraint", {
			AspectRatio = MatchmakingStyle.aspectRatios.regular
		}),
		Navigation = createElement(Navigation, {
			activeTab = state,
			compact = compact,
			narrow = narrow,
			onActivated = props.onActivated,
			onTabActivated = function(p)
				scrollToSection(p, true)
			end
		}),
		Close = 0
	}

	local v25 = {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, compact and 8 or 14),
		Size = 0,
		ZIndex = 220,
		onActivated = 0
	}
	local size

	if compact then
		size = UDim2.fromOffset(44, 44)
	else
		size = UDim2.fromOffset(48, 48)
	end

	v25.Size = size

	function v25.onActivated()
		props.onActivated()
		props.onClose()
	end

	v24.Close = createElement(RadioCloseButton, v25)
	children2.Window = createElement("Frame", v23, v24)
	return createElement("Frame", v22, children2)
end

return memo(GamemodeBrowser)