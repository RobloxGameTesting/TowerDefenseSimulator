local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Content = require(ReplicatedStorage.Shared.Modules.Content)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local React = require(ReplicatedStorage.Shared.UI.React)
local StoryMissionAvailability = require(ReplicatedStorage.Shared.Modules.StoryMissionAvailability)
local StoryModeClient = require(ReplicatedStorage.Client.Modules.StoryModeClient)

local IconButton = require(ReplicatedStorage.Client.Interfaces.Components.IconButton)

local ChapterCollection = require(script.ChapterCollection)
local ChapterList = require(script.Components.ChapterList)
local MissionBoard = require(script.Components.MissionBoard)
local MissionList = require(script.Components.MissionList)
local PartySelector = require(script.Components.PartySelector)
local PlayFooter = require(script.Components.PlayFooter)

local createElement = React.createElement
local useEffect = React.useEffect
local useState = React.useState

local channel = NewNetwork.Channel("Chapters")

local v = { 1, 2, 3, 4 }

local v2 = nil

local v3 = {}

local function getChapters()
	if v2 then
		return v2
	end

	local modules = {}

	for _, moduleScript in Content("Gamemodes"):WaitForChild("StoryMode"):WaitForChild("Chapters"):GetChildren() do
		if not moduleScript:IsA("ModuleScript") then
			continue
		end

		local v4 = tonumber(moduleScript.Name:match("%d+"))

		if v4 then
			local module = require(moduleScript)
			modules[v4] = module
		else
			warn(`[StoryBook] Chapter module "{moduleScript.Name}" has no chapter number`)
		end
	end

	v2 = modules

	return modules
end

return function(props)
	local state, setState = useState(1)
	local state2, setState2 = useState(1)
	local state3, setState3 = useState(1)
	local state4, setState4 = useState(nil)
	local state5, setState5 = useState(nil)

	local partySizes = props.PartySizes or v
	local partySize = props.partySize or state3
	local v4

	if props.PartySizes == nil then
		v4 = false
	else
		v4 = props.partySize == nil
	end

	local function onSelectChapter(p: number)
		setState(p)
		setState2(1)
	end

	useEffect(function()
		if props.partySize ~= nil then
			return
		end

		if not table.find(partySizes, state3) then
			setState3(partySizes[1] or 1)
		end
	end, { props.partySize, partySizes, state3 })

	useEffect(function()
		if props.Visible == false then
			return
		end

		local flag = false
		task.spawn(function()
			local success, result = pcall(function()
				return StoryModeClient.getProgress()
			end)

			if flag then
				return
			end

			if success then
				setState4(result)
			else
				warn(`[StoryBook] Failed to load story progress: {result}`)
			end
		end)

		return function()
			flag = true
		end
	end, { props.Visible })

	useEffect(function()
		if props.Visible == false then
			return
		end

		local formatted = `{state}-{state2}`
		local v5 = v3[formatted]

		if v5 then
			setState5(v5)
			return
		end

		setState5(nil)

		local flag = false
		task.spawn(function()
			local success, result = pcall(function()
				return channel:invokeServer("GetMissionRewards", state, state2)
			end)

			if flag then
				return
			end

			if success then
				v3[formatted] = result
				setState5(result)
			elseif not success then
				warn(`[StoryBook] Failed to load mission rewards: {result}`)
			end
		end)

		return function()
			flag = true
		end
	end, { props.Visible, state, state2 })

	local function isMissionCompleted(p: number, p2: number): boolean -- 3 equivalent calls inferred from this helper
		local v5 = state4 and state4.Chapters[p]
		return v5 ~= nil and v5.Missions[p2] ~= nil
	end

	local function getMissionStars(state6: number, state7: number) -- 1 equivalent call inferred from this helper
		local v5 = state4 and state4.Chapters[state6]
		local v6 = v5 and v5.Missions[state7]

		if type(v6) == "table" then
			return (math.clamp(v6.Stars or 0, 0, 3))
		end

		return 0
	end

	local chapters = getChapters()
	local count = ChapterCollection.count(chapters)
	local chapter = chapters[state]
	local v5 = chapter and chapter.Missions[state2]
	local serverTimeNow = workspace:GetServerTimeNow()
	local enabled

	if chapter == nil then
		enabled = false
	else
		enabled = StoryMissionAvailability.isMissionReleased(chapter, state2, serverTimeNow)
	end

	if v5 == nil then
		enabled = false
	elseif enabled then
		if state2 <= 1 then
			enabled = true
		else
			enabled = isMissionCompleted(state, state2 - 1) -- inferred equivalent call
		end
	end

	local totalMissions = chapter and #chapter.Missions or 0
	local count2 = 0

	for i = 1, totalMissions do
		if isMissionCompleted(state, i) then -- inferred equivalent call
			count2 += 1
		end
	end

	local count3 = 0

	for k, chapter2 in chapters do
		local flag = true

		for i = 1, #chapter2.Missions do
			if not isMissionCompleted(k, i) then -- inferred equivalent call
				flag = false
				break
			end
		end

		if flag then
			count3 += 1
		end
	end

	local v6 = { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = props.Visible }

	local v7 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.957, 0.955)
	}
	local children = {
		Header = createElement("Frame", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.fromScale(0.958, 0.089),
			LayoutOrder = 1,
			Visible = false
		}, {
			Label = createElement("TextLabel", {
				AnchorPoint = Vector2.new(0, 1),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Position = UDim2.fromScale(0.005, 1),
				Size = UDim2.fromScale(0.995, 1),
				FontFace = Font.fromName("Montserrat", Enum.FontWeight.Bold),
				Text = "Battle your way through the story of TDS",
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextSize = 24,
				TextXAlignment = Enum.TextXAlignment.Left
			}, {
				UIStroke = createElement("UIStroke", {
					StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
					Thickness = 0.1
				})
			})
		}),
		Body = 0,
		UIAspectRatioConstraint = 0,
		UIListLayout = 0
	}

	local v8 = {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(0.999, 0.91),
		LayoutOrder = 2
	}

	local v9 = {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.227, 0.002),
		Size = UDim2.fromScale(0.773, 0.998)
	}

	local v11 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(18, 18, 18),
		BackgroundTransparency = 0.1,
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1)
	}
	local children2 = {
		MissionList = createElement(MissionList, {
			chapter = state,
			missions = chapter and chapter.Missions,
			chapterDefinition = chapter,
			nowTimestamp = serverTimeNow,
			progress = state4,
			selectedMission = state2,
			onSelect = setState2
		}),
		MissionBoard = 0,
		PartySelector = 0,
		PlayFrame = 0,
		UIAspectRatioConstraint = 0,
		UICorner = 0,
		UIStroke = 0
	}

	local v12 = {
		missionTitle = v5 and v5.Title,
		chapterTitle = chapter and chapter.Title,
		map = v5 and v5.Map,
		completedMissions = count2,
		totalMissions = totalMissions,
		stars = 0,
		rewards = 0
	}
	local stars

	if v5 and v5.StarThresholds then
		stars = getMissionStars(state, state2) -- inferred equivalent call
	end

	v12.stars = stars

	v12.rewards = state5
	children2.MissionBoard = createElement(MissionBoard, v12)

	children2.PartySelector = v4
		and createElement(PartySelector, {
			sizes = partySizes,
			selected = state3,
			onSelect = setState3
		})
		or nil

	children2.PlayFrame = createElement(PlayFooter, {
		enabled = enabled,
		onPlay = function()
			if props.OnReady then
				props.OnReady(state, state2, partySize)
			end
		end
	})

	children2.UIAspectRatioConstraint = createElement("UIAspectRatioConstraint", {
		AspectRatio = 1.45
	})

	children2.UICorner = createElement("UICorner", { CornerRadius = UDim.new(0.018, 0) })

	children2.UIStroke = createElement("UIStroke", {
		Color = Color3.fromRGB(255, 255, 255),
		StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
		Thickness = 0.004,
		Transparency = 0.86
	})
	children.Body = createElement("Frame", v8, {
		ChapterDisplay = createElement("Frame", v9, {
			StoryModeScreen = createElement("Frame", v11, children2),
			ChapterCounter = createElement(
				"Frame",
				{
					BackgroundColor3 = Color3.fromRGB(39, 39, 39),
					BorderSizePixel = 0,
					Position = UDim2.fromScale(-0.294, 0.922),
					Size = UDim2.fromScale(0.272, 0.073)
				},
				{
					Label = createElement("TextLabel", {
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						LayoutOrder = 1,
						Size = UDim2.fromScale(0.646, 0.773),
						FontFace = Font.fromName("Montserrat", Enum.FontWeight.SemiBold),
						Text = "Sections completed",
						TextColor3 = Color3.fromRGB(255, 255, 255),
						TextScaled = true,
						TextWrapped = true
					}, {
						UIStroke = createElement("UIStroke", { Thickness = 2 }),
						UITextSizeConstraint = createElement("UITextSizeConstraint", {
							MaxTextSize = 24
						})
					}),
					Count = createElement("TextLabel", {
						AnchorPoint = Vector2.new(0.5, 0.5),
						AutomaticSize = Enum.AutomaticSize.X,
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						LayoutOrder = 2,
						Size = UDim2.fromScale(0, 0.55),
						FontFace = Font.fromName("Montserrat", Enum.FontWeight.SemiBold),
						Text = `{count3} / {count}`,
						TextColor3 = Color3.fromRGB(255, 255, 255),
						TextScaled = true,
						TextWrapped = false
					}, {
						UIStroke = createElement("UIStroke", { Thickness = 2 }),
						UITextSizeConstraint = createElement("UITextSizeConstraint", {
							MaxTextSize = 24
						})
					}),
					UIListLayout = createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Horizontal,
						HorizontalFlex = Enum.UIFlexAlignment.SpaceEvenly,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						SortOrder = Enum.SortOrder.LayoutOrder
					}),
					UICorner = createElement("UICorner", { CornerRadius = UDim.new(0.15, 0) }),
					InnerStroke = createElement("UIStroke", {
						Color = Color3.fromRGB(109, 109, 109),
						Thickness = 0.05,
						StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
					})
				}
			)
		}),
		ChapterList = createElement(ChapterList, {
			chapters = chapters,
			progress = state4,
			storyMaxChapter = props.StoryMaxChapter,
			selectedChapter = state,
			onSelect = onSelectChapter
		})
	})

	children.UIAspectRatioConstraint = createElement("UIAspectRatioConstraint", {
		AspectRatio = 1.71
	})

	children.UIListLayout = createElement("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder })
	local v10 = {
		window = createElement("Frame", v7, children),
		Close = 0
	}
	local close

	if props.ShowClose ~= false then
		close = createElement(IconButton, {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.fromScale(1.015, 0.024),
			Size = UDim2.fromScale(0.03, 0.05),
			Color = Color3.fromRGB(255, 60, 60),
			ZIndex = 4,
			Clicked = function()
				if props.Close then
					props.Close()
				end
			end
		}) or nil
	end

	v10.Close = close
	return createElement("Frame", v6, v10)
end