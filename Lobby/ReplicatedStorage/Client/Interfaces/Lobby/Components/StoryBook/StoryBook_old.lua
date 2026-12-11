local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Content = require(ReplicatedStorage.Shared.Modules.Content)
local React = require(ReplicatedStorage.Shared.UI.React)
local StoryModeClient = require(ReplicatedStorage.Client.Modules.StoryModeClient)

local CutSceneController = require(ReplicatedStorage.Client.Controllers.Shared.CutSceneController)
local IconButton = require(ReplicatedStorage.Client.Interfaces.Components.IconButton)

local createElement = React.createElement
local useState = React.useState
local useEffect = React.useEffect

local v = { 1, 2, 3, 4 }

local ChapterCollection = require(script.Parent.ChapterCollection)
local v2 = nil
local v3 = nil

local function getChapters()
	if v2 and v3 then
		return v2, v3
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
			warn(`No chapter num for {moduleScript.Name}`)
		end
	end

	v2 = modules
	v3 = ChapterCollection.getSortedNumericKeys(modules)
	return modules, v3
end

local function getChapterProgress(p, p2: number) -- 5 equivalent calls inferred from this helper
	if p and p.Chapters then
		return p.Chapters[p2]
	end

	return nil
end

local function isMissionCompleted(p, p2: number, p3: number): boolean -- 8 equivalent calls inferred from this helper
	local chapterProgress = getChapterProgress(p, p2) -- inferred equivalent call

	if chapterProgress and chapterProgress.Missions then
		return chapterProgress.Missions[p3] ~= nil
	end

	return false
end

local function getMissionStars(state, state2: number, state3: number) -- 1 equivalent call inferred from this helper
	local chapterProgress = getChapterProgress(state, state2) -- inferred equivalent call

	if not (chapterProgress and chapterProgress.Missions) then
		return 0
	end

	local mission = chapterProgress.Missions[state3]

	if type(mission) == "table" then
		return (math.clamp(tonumber(mission.Stars) or 0, 0, 3))
	end

	return 0
end

local function createStarRating(missionStars: number)
	local children = {
		UIListLayout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0.04, 0),
			SortOrder = Enum.SortOrder.LayoutOrder
		})
	}

	for i = 1, 3 do
		children[`Star{i}`] = createElement("ImageLabel", {
			LayoutOrder = i,
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(0.3, 1),
			Image = "rbxassetid://17368097932",
			ImageColor3 = i <= missionStars and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(60, 60, 60),
			ScaleType = Enum.ScaleType.Fit
		}, {
			UIAspectRatio = createElement("UIAspectRatioConstraint")
		})
	end

	return createElement(
		"Frame",
		{
			AnchorPoint = Vector2.new(1, 0),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(1, 0),
			Size = UDim2.fromScale(0.35, 0.1)
		},
		children
	)
end

local function isChapterUnlocked(p, p2, p3: number) -- 11 equivalent calls inferred from this helper
	if p3 <= 1 then
		return true
	end

	local v4 = p3 - 1
	local v5 = p[v4]

	if not (v5 and v5.Missions) then
		return false
	end

	return isMissionCompleted(p2, v4, #v5.Missions) -- inferred equivalent call
end

local function isMissionUnlocked(p, p2, p3: number, p4: number)
	if not isChapterUnlocked(p, p2, p3) then -- inferred equivalent call
		return false
	end

	if p4 <= 1 then
		return true
	end

	return isMissionCompleted(p2, p3, p4 - 1) -- inferred equivalent call
end

local function StoryBookOld(props)
	local state, setState = useState(1)
	local state2, setState2 = useState(1)
	local state3, setState3 = useState(nil)
	local state4, setState4 = useState(1)
	local state5, setState5 = useState(nil)
	local partySizes = props.PartySizes or v
	local storyMaxChapter = props.StoryMaxChapter

	useEffect(function()
		if not table.find(partySizes, state4) then
			setState4(partySizes[1] or 1)
		end
	end, { partySizes, state4 })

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
				setState5(result)
			else
				warn(`Failed to load story progress: {result}`)
			end
		end)

		return function()
			flag = true
		end
	end, { props.Visible })

	local chapters, v4 = getChapters()

	local function isChapterAvailable(p: number): boolean -- 4 equivalent calls inferred from this helper
		local _

		if storyMaxChapter and not (p <= storyMaxChapter) then
			_ = false
			return false
		end

		if p <= 1 then
			return true
		end

		local v5 = p - 1
		local chapter = chapters[v5]

		if not (chapter and chapter.Missions) then
			return false
		end

		local v6 = #chapter.Missions
		local chapterProgress = getChapterProgress(state5, v5) -- inferred equivalent call

		if chapterProgress and chapterProgress.Missions then
			return chapterProgress.Missions[v6] ~= nil
		end

		return false
	end

	local function isCutsceneAvailable(p: number, p2)
		local v5 = isChapterAvailable(p) -- inferred equivalent call

		if not v5 then
			return v5
		end

		if p2.AfterMission == 0 then
			v5 = true
			return true
		end

		local afterMission = p2.AfterMission
		local chapterProgress = getChapterProgress(state5, p) -- inferred equivalent call

		if chapterProgress and chapterProgress.Missions then
			return chapterProgress.Missions[afterMission] ~= nil
		end

		return false
	end

	local function isMissionAvailable(p: number, p2: number)
		local v5 = isChapterAvailable(p) -- inferred equivalent call

		if not v5 then
			return v5
		end

		local v6 = state5

		if not isChapterUnlocked(chapters, v6, p) then -- inferred equivalent call
			return false
		end

		if p2 <= 1 then
			return true
		end

		local v7 = p2 - 1
		local chapterProgress = getChapterProgress(v6, p) -- inferred equivalent call

		if chapterProgress and chapterProgress.Missions then
			return chapterProgress.Missions[v7] ~= nil
		end

		return false
	end

	local function validateSelectedChapter()
		if isChapterAvailable(state) then -- inferred equivalent call
			return
		end

		for _, v5 in v4 do
			if isChapterAvailable(v5) then -- inferred equivalent call
				setState(v5)
				setState2(1)
				setState3(nil)
				return
			end
		end

		setState(1)
		setState2(1)
		setState3(nil)
	end

	useEffect(validateSelectedChapter, { state5, state, storyMaxChapter, v4 })

	useEffect(function()
		local v5 = state5
		local v6 = state
		local v7 = state2
		local chapterUnlocked = isChapterUnlocked(chapters, v5, v6) -- inferred equivalent call
		local v8

		if chapterUnlocked then
			if v7 <= 1 then
				v8 = true
			else
				v8 = isMissionCompleted(v5, v6, v7 - 1) -- inferred equivalent call
			end
		else
			v8 = false
		end

		if v8 then
			return
		end

		local chapter = chapters[state]

		if not (chapter and chapter.Missions) then
			return
		end

		for k in chapter.Missions do
			local v9 = state5
			local v10 = state
			local chapterUnlocked2 = isChapterUnlocked(chapters, v9, v10) -- inferred equivalent call
			local v11

			if chapterUnlocked2 then
				if k <= 1 then
					v11 = true
				else
					v11 = isMissionCompleted(v9, v10, k - 1) -- inferred equivalent call
				end
			else
				v11 = false
			end

			if v11 then
				setState2(k)
				return
			end
		end

		setState2(1)
	end, { state5, state, state2 })

	local children = {
		UIListLayout = createElement("UIListLayout", { Padding = UDim.new(0, 2) }),
		UIPadding = createElement("UIPadding", {
			PaddingLeft = UDim.new(0, 10),
			PaddingRight = UDim.new(0, 0),
			PaddingTop = UDim.new(0.02, 0),
			PaddingBottom = UDim.new(0.02, 0)
		})
	}

	for _, layoutOrder in v4 do
		local chapter = chapters[layoutOrder]

		if storyMaxChapter and storyMaxChapter < layoutOrder then
			continue
		end

		local v5 = not ((not storyMaxChapter or layoutOrder <= storyMaxChapter) and isChapterUnlocked(chapters, state5, layoutOrder)) -- inferred equivalent call

		local formatted = `Chapter_{layoutOrder}`
		children[formatted] = createElement("ImageButton", {
			BackgroundColor3 = state == layoutOrder and not v5 and Color3.fromRGB(50, 50, 50) or Color3.fromRGB(25, 25, 25),
			BackgroundTransparency = 0,
			Size = UDim2.fromScale(1, 0.25),
			LayoutOrder = layoutOrder,
			BorderSizePixel = 0,
			AutoButtonColor = not v5,
			Active = not v5,
			Selectable = not v5,
			[React.Event.Activated] = function()
				if v5 then
					return
				end

				setState(layoutOrder)
				setState2(1)
				setState3(nil)
			end
		}, {
			UICorner = createElement("UICorner", { CornerRadius = UDim.new(0.1, 0) }),
			ChapterName = createElement("TextLabel", {
				Text = chapter.Title,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				FontFace = Font.new("Montserrat", Enum.FontWeight.Heavy),
				TextScaled = true,
				Size = UDim2.fromScale(1, 0.5),
				Position = UDim2.fromScale(0, 0.25),
				BackgroundTransparency = 1
			}),
			LockedFrame = v5 and createElement("Frame", {
				BackgroundTransparency = 0.25,
				Size = UDim2.fromScale(1, 1),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				BorderSizePixel = 0,
				BackgroundColor3 = Color3.fromRGB(0, 0, 0),
				ZIndex = 2
			}, {
				LockIcon = createElement("ImageLabel", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(0.4, 0.5),
					BackgroundTransparency = 1,
					Image = "rbxassetid://15117261700",
					ScaleType = Enum.ScaleType.Fit
				})
			})
		})
	end

	local children2 = {
		UIListLayout = createElement("UIListLayout", {
			Padding = UDim.new(0, 2),
			SortOrder = Enum.SortOrder.LayoutOrder
		}),
		UIPadding = createElement("UIPadding", {
			PaddingLeft = UDim.new(0, 10),
			PaddingRight = UDim.new(0, 0),
			PaddingTop = UDim.new(0.02, 0),
			PaddingBottom = UDim.new(0.02, 0)
		})
	}

	local chapter = chapters[state]

	if chapter then
		for k, mission in chapter.Missions do
			local v5

			if storyMaxChapter and not (state <= storyMaxChapter) then
				v5 = false
			else
				v5 = isChapterUnlocked(chapters, state5, state) -- inferred equivalent call
			end

			if v5 then
				if isChapterUnlocked(chapters, state5, state) then -- inferred equivalent call
					if k <= 1 then
						v5 = true
					else
						v5 = isMissionCompleted(state5, state, k - 1) -- inferred equivalent call
					end
				else
					v5 = false
				end
			end

			local v6 = not v5

			local formatted = `mission_{k}`
			local backgroundColor

			if state3 == nil and state2 == k then
				backgroundColor = Color3.fromRGB(0, 100, 160)
			else
				backgroundColor = Color3.fromRGB(0, 73, 122)
			end

			children2[formatted] = createElement("ImageButton", {
				BackgroundColor3 = backgroundColor,
				BackgroundTransparency = 0,
				Size = UDim2.fromScale(1, 0.125),
				LayoutOrder = k * 100,
				BorderSizePixel = 0,
				AutoButtonColor = not v6,
				Active = not v6,
				Selectable = not v6,
				[React.Event.Activated] = function()
					if v6 then
						return
					end

					setState2(k)
					setState3(nil)
				end
			}, {
				UICorner = createElement("UICorner", { CornerRadius = UDim.new(0.1, 0) }),
				MissionName = createElement("TextLabel", {
					Text = `Mission {k}`,
					TextColor3 = Color3.fromRGB(255, 255, 255),
					FontFace = Font.new("Montserrat", Enum.FontWeight.Heavy),
					TextScaled = true,
					Size = UDim2.fromScale(0.5, 0.4),
					Position = UDim2.fromScale(0, 0),
					BackgroundTransparency = 1
				}),
				MissionTitle = createElement("TextLabel", {
					Text = mission.Title,
					TextColor3 = Color3.fromRGB(255, 255, 255),
					FontFace = Font.new("Montserrat", Enum.FontWeight.Heavy),
					TextScaled = true,
					Size = UDim2.fromScale(0.5, 0.4),
					AnchorPoint = Vector2.new(1, 1),
					Position = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1
				}),
				LockedFrame = v6 and createElement("Frame", {
					BackgroundTransparency = 0.25,
					Size = UDim2.fromScale(1, 1),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					BorderSizePixel = 0,
					BackgroundColor3 = Color3.fromRGB(0, 0, 0),
					ZIndex = 2
				}, {
					LockIcon = createElement("ImageLabel", {
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
						Size = UDim2.fromScale(0.5, 0.8),
						BackgroundTransparency = 1,
						Image = "rbxassetid://15117261700",
						ScaleType = Enum.ScaleType.Fit
					})
				})
			})
		end

		for k, v5 in chapter.Cutscenes or {} do
			if v5.Hidden then
				continue
			end

			local v6

			if storyMaxChapter and not (state <= storyMaxChapter) then
				v6 = false
			else
				v6 = isChapterUnlocked(chapters, state5, state) -- inferred equivalent call
			end

			if v6 then
				if v5.AfterMission == 0 then
					v6 = true
				else
					v6 = isMissionCompleted(state5, state, v5.AfterMission) -- inferred equivalent call
				end
			end

			local v7 = not v6

			local formatted = `cutscene_{k}`
			local backgroundColor

			if state3 == k then
				backgroundColor = Color3.fromRGB(120, 82, 35)
			else
				backgroundColor = Color3.fromRGB(76, 52, 28)
			end

			children2[formatted] = createElement("ImageButton", {
				BackgroundColor3 = backgroundColor,
				BackgroundTransparency = 0,
				Size = UDim2.fromScale(1, 0.09),
				LayoutOrder = v5.AfterMission * 100 + k,
				BorderSizePixel = 0,
				AutoButtonColor = not v7,
				Active = not v7,
				Selectable = not v7,
				[React.Event.Activated] = function()
					if v7 then
						return
					end

					setState3(k)
				end
			}, {
				UICorner = createElement("UICorner", { CornerRadius = UDim.new(0.1, 0) }),
				PlayIcon = createElement("TextLabel", {
					Text = ">",
					TextColor3 = Color3.fromRGB(255, 210, 105),
					FontFace = Font.new("Montserrat", Enum.FontWeight.Heavy),
					TextScaled = true,
					Size = UDim2.fromScale(0.18, 0.7),
					Position = UDim2.fromScale(0.02, 0.15),
					BackgroundTransparency = 1
				}),
				CutsceneTitle = createElement("TextLabel", {
					Text = v5.Title or "Cinematic",
					TextColor3 = Color3.fromRGB(255, 255, 255),
					FontFace = Font.new("Montserrat", Enum.FontWeight.Heavy),
					TextScaled = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					Size = UDim2.fromScale(0.72, 0.45),
					Position = UDim2.fromScale(0.2, 0.275),
					BackgroundTransparency = 1
				}),
				LockedFrame = v7 and createElement("Frame", {
					BackgroundTransparency = 0.25,
					Size = UDim2.fromScale(1, 1),
					BorderSizePixel = 0,
					BackgroundColor3 = Color3.fromRGB(0, 0, 0),
					ZIndex = 2
				}, {
					LockIcon = createElement("ImageLabel", {
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
						Size = UDim2.fromScale(0.35, 0.7),
						BackgroundTransparency = 1,
						Image = "rbxassetid://15117261700",
						ScaleType = Enum.ScaleType.Fit
					})
				})
			})
		end
	end

	local v5

	if state3 then
		local cutscene = chapter.Cutscenes[state3]
		v5 = {
			Kind = "Cutscene",
			Title = cutscene.Title or "Cinematic",
			Unlocked = 0
		}
		local unlocked

		if storyMaxChapter and not (state <= storyMaxChapter) then
			unlocked = false
		else
			unlocked = isChapterUnlocked(chapters, state5, state) -- inferred equivalent call
		end

		if unlocked then
			if cutscene.AfterMission == 0 then
				unlocked = true
			else
				unlocked = isMissionCompleted(state5, state, cutscene.AfterMission) -- inferred equivalent call
			end
		end

		v5.Unlocked = unlocked
	else
		v5 = {
			Kind = "Mission",
			Title = `Mission {state2}: {chapter.Missions[state2].Title}`,
			Unlocked = 0
		}
		local unlocked

		if storyMaxChapter and not (state <= storyMaxChapter) then
			unlocked = false
		else
			unlocked = isChapterUnlocked(chapters, state5, state) -- inferred equivalent call
		end

		if unlocked then
			if isChapterUnlocked(chapters, state5, state) then -- inferred equivalent call
				if state2 <= 1 then
					unlocked = true
				else
					unlocked = isMissionCompleted(state5, state, state2 - 1) -- inferred equivalent call
				end
			else
				unlocked = false
			end
		end

		v5.Unlocked = unlocked
	end

	local v6 = v5.Kind == "Cutscene"
	local unlocked = v5.Unlocked
	local missionStars = getMissionStars(state5, state, state2) -- inferred equivalent call
	local children3 = {
		UIListLayout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0.02, 0)
		})
	}

	for _, partySiz in partySizes do
		local formatted = `SIZE_BUTTON_{partySiz}`
		children3[formatted] = createElement("ImageButton", {
			BackgroundColor3 = state4 == partySiz and Color3.fromRGB(0, 255, 150) or Color3.fromRGB(90, 90, 90),
			BorderSizePixel = 0,
			Size = UDim2.fromScale(0.24, 0.8),
			AnchorPoint = Vector2.new(0.5, 0.5),
			[React.Event.Activated] = function()
				setState4(partySiz)
			end
		}, {
			UIAspectRatioConstraint = createElement("UIAspectRatioConstraint", { AspectRatio = 1 }),
			Label = createElement("TextLabel", {
				Text = tostring(partySiz),
				TextColor3 = Color3.fromRGB(255, 255, 255),
				FontFace = Font.new("Montserrat", Enum.FontWeight.Heavy),
				TextScaled = true,
				Size = UDim2.fromScale(0.8, 0.8),
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				TextXAlignment = Enum.TextXAlignment.Center
			}, {
				UIStroke = createElement("UIStroke", {
					StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
					Thickness = 0.05
				})
			})
		})
	end

	return createElement(
		"Frame",
		{ BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = props.Visible },
		{
			window = createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 0,
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BorderSizePixel = 0,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.8, 0.8)
			}, {
				ChapterList = createElement("ScrollingFrame", {
					AnchorPoint = Vector2.new(0, 0.5),
					BackgroundTransparency = 0.5,
					BackgroundColor3 = Color3.fromRGB(0, 0, 0),
					Position = UDim2.fromScale(0, 0.5),
					Size = UDim2.fromScale(0.3, 1),
					BorderSizePixel = 0,
					CanvasSize = UDim2.fromScale(0, 1),
					VerticalScrollBarInset = Enum.ScrollBarInset.Always
				}, children),
				TimelineList = createElement("ScrollingFrame", {
					AnchorPoint = Vector2.new(0, 0.5),
					BackgroundTransparency = 0.5,
					BackgroundColor3 = Color3.fromRGB(0, 0, 0),
					Position = UDim2.fromScale(0.3, 0.5),
					Size = UDim2.fromScale(0.25, 1),
					BorderSizePixel = 0,
					AutomaticCanvasSize = Enum.AutomaticSize.Y,
					CanvasSize = UDim2.fromScale(0, 0),
					VerticalScrollBarInset = Enum.ScrollBarInset.Always
				}, children2),
				MissionFrame = createElement("Frame", {
					AnchorPoint = Vector2.new(1, 0.5),
					BackgroundTransparency = 0.5,
					BackgroundColor3 = Color3.fromRGB(0, 0, 0),
					Position = UDim2.fromScale(1, 0.5),
					Size = UDim2.fromScale(0.45, 1),
					BorderSizePixel = 0
				}, {
					UIPadding = createElement("UIPadding", {
						PaddingLeft = UDim.new(0.01, 0),
						PaddingRight = UDim.new(0.01, 0),
						PaddingTop = UDim.new(0.01, 0),
						PaddingBottom = UDim.new(0, 0)
					}),
					MainWindow = createElement("Frame", {
						AnchorPoint = Vector2.new(0.5, 0),
						Position = UDim2.fromScale(0.5, 0),
						BackgroundColor3 = Color3.fromRGB(25, 25, 25),
						BackgroundTransparency = 0,
						Size = UDim2.fromScale(1, 0.6),
						BorderSizePixel = 0
					}, {
						UICorner = createElement("UICorner", { CornerRadius = UDim.new(0.02, 0) }),
						UIPadding = createElement("UIPadding", {
							PaddingLeft = UDim.new(0.03, 0),
							PaddingRight = UDim.new(0.03, 0),
							PaddingTop = UDim.new(0.03, 0),
							PaddingBottom = UDim.new(0.03, 0)
						}),
						MissionName = createElement("TextLabel", {
							Text = v5.Title,
							TextColor3 = Color3.fromRGB(255, 255, 255),
							FontFace = Font.new("Montserrat", Enum.FontWeight.Heavy),
							TextScaled = true,
							Size = UDim2.fromScale(0.5, 0.1),
							Position = UDim2.fromScale(0, 0),
							BackgroundTransparency = 1,
							TextXAlignment = Enum.TextXAlignment.Left
						}),
						StarRating = not v6 and createStarRating(missionStars),
						PartySizeFrame = not v6 and createElement("Frame", {
							BackgroundColor3 = Color3.fromRGB(0, 170, 50),
							BackgroundTransparency = 1,
							BorderSizePixel = 0,
							AnchorPoint = Vector2.new(0, 1),
							Position = UDim2.fromScale(0, 1),
							Size = UDim2.fromScale(0.55, 0.2)
						}, {
							PartySizeLabel = createElement("TextLabel", {
								Text = "Party Size:",
								TextColor3 = Color3.fromRGB(255, 255, 255),
								FontFace = Font.new("Montserrat", Enum.FontWeight.Heavy),
								TextScaled = true,
								Size = UDim2.fromScale(1, 0.5),
								Position = UDim2.fromScale(0.5, 0),
								AnchorPoint = Vector2.new(0.5, 1),
								BackgroundTransparency = 1,
								TextXAlignment = Enum.TextXAlignment.Center
							}),
							SizeList = createElement(
								"Frame",
								{
									BackgroundTransparency = 1,
									BorderSizePixel = 0,
									Size = UDim2.fromScale(1, 1)
								},
								children3
							)
						})
					}),
					RewardFrame = not v6 and createElement("Frame", {
						BackgroundColor3 = Color3.fromRGB(50, 50, 50),
						BackgroundTransparency = 0,
						BorderSizePixel = 0,
						AnchorPoint = Vector2.new(0.5, 0),
						Position = UDim2.fromScale(0.5, 0.62),
						Size = UDim2.fromScale(1, 0.2)
					}, {
						UICorner = createElement("UICorner", { CornerRadius = UDim.new(0.02, 0) }),
						UIPadding = createElement("UIPadding", {
							PaddingLeft = UDim.new(0.03, 0),
							PaddingRight = UDim.new(0.03, 0),
							PaddingTop = UDim.new(0.03, 0),
							PaddingBottom = UDim.new(0, 0)
						}),
						UIListLayout = createElement("UIListLayout", {
							FillDirection = Enum.FillDirection.Horizontal,
							HorizontalAlignment = Enum.HorizontalAlignment.Center,
							VerticalAlignment = Enum.VerticalAlignment.Center
						}),
						TEMPLATE = createElement(
							"Frame",
							{
								BackgroundColor3 = Color3.fromRGB(0, 100, 150),
								BackgroundTransparency = 0,
								Size = UDim2.fromScale(0.25, 0.85),
								BorderSizePixel = 0
							},
							{
								UIAspectRatioConstraint = createElement("UIAspectRatioConstraint")
							}
						)
					}),
					ReadyButton = createElement("ImageButton", {
						BackgroundColor3 = unlocked and Color3.fromRGB(0, 255, 150) or Color3.fromRGB(90, 90, 90),
						BorderSizePixel = 0,
						Size = UDim2.fromScale(0.5, 0.1),
						AnchorPoint = Vector2.new(0.5, 0),
						Position = UDim2.fromScale(0.5, 0.85),
						AutoButtonColor = unlocked,
						Active = unlocked,
						Selectable = unlocked,
						[React.Event.Activated] = function()
							if not unlocked then
								return
							end

							if v6 then
								CutSceneController.PlayStoryLocal(state, state3):catch(warn)
							elseif props.OnReady then
								props.OnReady(state, state2, state4)
							end
						end
					}, {
						UICorner = createElement("UICorner", { CornerRadius = UDim.new(0.1, 0) }),
						Label = createElement("TextLabel", {
							AnchorPoint = Vector2.new(0.5, 0.5),
							BackgroundTransparency = 1,
							BorderSizePixel = 0,
							Position = UDim2.fromScale(0.5, 0.5),
							Size = UDim2.fromScale(1, 0.7),
							FontFace = Font.new("Montserrat", Enum.FontWeight.Heavy),
							TextScaled = true,
							TextColor3 = Color3.fromRGB(255, 255, 255),
							Text = unlocked and (v6 and "Play" or "Ready") or "Locked"
						}, {
							UIStroke = createElement("UIStroke", {
								StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
								Thickness = 0.05
							})
						})
					})
				}),
				close = createElement(IconButton, {
					AnchorPoint = Vector2.new(0.5, 0),
					Size = UDim2.fromScale(0.044, 0.069),
					Position = UDim2.fromScale(0.5, 1.025),
					Color = Color3.fromRGB(255, 60, 60),
					ZIndex = 4,
					Clicked = function()
						if props.Close then
							props.Close()
						end
					end
				})
			})
		}
	)
end

return StoryBookOld