local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Content = require(ReplicatedStorage.Shared.Modules.Content)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local StoryModeClient = require(ReplicatedStorage.Client.Modules.StoryModeClient)
local useTagged = require(ReplicatedStorage.Client.Interfaces.Hooks.useTagged)

local createElement = React.createElement
local createPortal = ReactRoblox.createPortal
local useEffect = React.useEffect
local useState = React.useState

local modules = {}

for _, moduleScript in Content("Gamemodes"):WaitForChild("StoryMode"):WaitForChild("Chapters"):GetChildren() do
	if not moduleScript:IsA("ModuleScript") then
		continue
	end

	local v = tonumber(moduleScript.Name:match("%d+"))

	if not v then
		continue
	end

	local module = require(moduleScript)
	modules[v] = module
end

local function getMissionsCompleted(p, p2: number)
	local v = p and p.Chapters and p.Chapters[p2]

	if not (v and v.Missions) then
		return 0
	end

	local count = 0

	for _ in v.Missions do
		count += 1
	end

	return count
end

local function getChapterMissionCount(p: number) -- 1 equivalent call inferred from this helper
	local v = modules[p]

	if v and v.Missions then
		return #v.Missions
	end

	return 0
end

local function getChapterGateProgress(storyProgress, requiredChapter: number) -- 1 equivalent call inferred from this helper
	local chapterMissionCount = getChapterMissionCount(requiredChapter) -- inferred equivalent call

	if chapterMissionCount <= 0 then
		return 0, false
	end

	local v = storyProgress and storyProgress.Chapters and storyProgress.Chapters[requiredChapter]
	local count

	if v and v.Missions then
		count = 0

		for _ in v.Missions do
			count += 1
		end
	else
		count = 0
	end

	return math.clamp(count / chapterMissionCount, 0, 1), chapterMissionCount <= count
end

local function ChapterGateSurface(p)
	return createElement("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, {
		Label = createElement("TextLabel", {
			Text = `BEAT CHAPTER {p.requiredChapter}`,
			BackgroundTransparency = 1,
			TextScaled = true,
			FontFace = Font.new(
				"rbxasset://fonts/families/SourceSansPro.json",
				Enum.FontWeight.Regular,
				Enum.FontStyle.Normal
			),
			Position = UDim2.fromScale(0.5, 0.4),
			Size = UDim2.fromScale(1, 0.2),
			AnchorPoint = Vector2.new(0.5, 0.5),
			TextColor3 = Color3.fromRGB(255, 255, 255)
		}, {
			UIStroke = createElement("UIStroke", { Thickness = 4 })
		}),
		Bar = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(26, 26, 26),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 0.7),
			Size = UDim2.fromScale(0.8, 0.1)
		}, {
			Fill = createElement("Frame", {
				BackgroundColor3 = Color3.fromRGB(80, 255, 86),
				BorderSizePixel = 0,
				Size = UDim2.fromScale(p.progress, 1)
			})
		})
	})
end

local function ChapterGatePortal(p)
	local gatePart = p.gatePart

	local ui = gatePart:FindFirstChild("UI")

	if not ui then
		warn(`ChapterGate {gatePart:GetFullName()} is missing SurfaceGui "UI"`)
		return nil
	end

	local requiredChapter = gatePart:GetAttribute("RequiredChapter")

	if not requiredChapter then
		warn(`ChapterGate {gatePart:GetFullName()} is missing <RequiredChapter> attribute`)
		return nil
	end

	local main = ui:FindFirstChild("Main")

	if main then
		main:Destroy()
	end

	local chapterGateProgress, v = getChapterGateProgress(p.storyProgress, requiredChapter) -- inferred equivalent call

	useEffect(function()
		gatePart.CanCollide = not v
		gatePart.Transparency = v and 1 or 0.5
		ui.Enabled = not v
	end, { v, gatePart, ui })

	return createPortal(
		createElement(ChapterGateSurface, {
			requiredChapter = requiredChapter,
			progress = chapterGateProgress
		}),
		ui
	)
end

return function()
	local v = useTagged("ChapterGate")
	local state, setState = useState(nil)

	useEffect(function()
		if #v <= 0 then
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
				setState(result)
			else
				warn(`Failed to load chapter gate progress: {result}`)
			end
		end)

		return function()
			flag = true
		end
	end, { v })

	local children = {}

	for _, part in v do
		if part:IsA("BasePart") then
			children[part] = createElement(ChapterGatePortal, {
				gatePart = part,
				storyProgress = state
			})
		end
	end

	return createElement(React.Fragment, nil, children)
end