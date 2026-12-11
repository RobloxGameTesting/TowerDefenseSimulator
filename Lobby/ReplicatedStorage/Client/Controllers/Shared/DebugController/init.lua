local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Cache = require(ReplicatedStorage.Client.Modules.Cache)
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local FFlagController = require(ReplicatedStorage.Client.Controllers.Shared.FFlagController)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Gizmo = require(ReplicatedStorage.Packages.Gizmo)
local Iris = require(ReplicatedStorage.Packages.Iris)
local ReleaseVersion = require(ReplicatedStorage.Shared.Modules.ReleaseVersion)
local Scheduler = require(ReplicatedStorage.Shared.Modules.Scheduler)
local SharedGameConstants = require(ReplicatedStorage.Shared.Modules.SharedGameConstants)
require(ReplicatedStorage.Client.Controllers.Shared.DebugController.Tools.Types)

local Version = require(ReplicatedStorage.Version)

local v = { "Developer", "Owner" }
local isStudio = RunService:IsStudio()

local DebugController = {}
DebugController.Gizmo = Gizmo
DebugController.Iris = Iris
DebugController._windows = {}
DebugController._gizmos = {}

DebugController._oneShotGizmos = {}
DebugController._gizmosEnabled = {}
DebugController._windowsEnabled = {}
DebugController._enabled = false
DebugController._globallyEnabled = false
DebugController._anyGizmoEnabled = false

local function updateGizmosEnabled() -- 2 equivalent calls inferred from this helper
	local anyGizmoEnabled = false

	for _, v2 in DebugController._gizmosEnabled do
		if v2:get() then
			anyGizmoEnabled = true
			break
		end
	end

	DebugController._anyGizmoEnabled = anyGizmoEnabled
end

function DebugController.canEnable(): boolean
	if RunService:IsStudio() or not SharedGameConstants.IS_PROD and game.GameId ~= 4888175249 then
		return true
	end

	local flair = Players.LocalPlayer:WaitForChild("Flair")
	return table.find(v, flair.Value) ~= nil
end

function DebugController.createWindow(p: string, callback)
	DebugController._windows[p] = callback
	DebugController._windowsEnabled[p] = Iris.State(false)

	return function()
		DebugController._windows[p] = nil
		DebugController._windowsEnabled[p] = nil
	end
end

function DebugController.createOneShotGizmo(p: string, p2: number, callback)
	if not DebugController._oneShotGizmos[p] then
		local state = Iris.State(false)

		DebugController._oneShotGizmos[p] = {}
		DebugController._gizmosEnabled[p] = state

		state:onChange(function()
			updateGizmosEnabled() -- inferred equivalent call
		end)
	end

	if not DebugController._gizmosEnabled[p]:get() then
		return function() end
	end

	DebugController._oneShotGizmos[p][callback] = p2

	return function()
		DebugController._oneShotGizmos[p][callback] = nil
	end
end

function DebugController.createGizmo(p: string, callback)
	local state = Iris.State(false)

	DebugController._gizmosEnabled[p] = state
	DebugController._gizmos[p] = callback

	state:onChange(function()
		updateGizmosEnabled() -- inferred equivalent call
	end)

	return function()
		if DebugController._gizmos[p] == callback then
			DebugController._gizmos[p] = nil
			DebugController._gizmosEnabled[p] = nil
		end
	end
end

local function getPublicVersion() -- 1 equivalent call inferred from this helper
	local resolved = FFlagController.resolve("release.activeVersion")
	return if ReleaseVersion.isValid(resolved) then resolved else nil
end

local function getVersionText(flag: boolean, p: string?) -- 2 equivalent calls inferred from this helper
	local displayVersion = ReleaseVersion.displayVersion(p, Version.tag)

	if flag then
		return displayVersion
	end

	local formatted = `{Version.branch} {Version.hash:upper()}`

	if displayVersion == "" then
		return formatted
	end

	return `{displayVersion} | {formatted}`
end

local updatedConnection = nil

local function bindVersionText(instance, flag: boolean) -- 2 equivalent calls inferred from this helper
	if updatedConnection then
		return
	end

	local function updateVersionText()
		local versionText = getVersionText(flag, getPublicVersion()) -- inferred equivalent call
		local textLabel = instance:FindFirstChildOfClass("TextLabel")

		if textLabel then
			textLabel.Text = versionText
		end
	end

	updatedConnection = FFlagController.Updated:Connect(updateVersionText)
	task.spawn(updateVersionText)
end

local function addJobIdLabel(instance)
	local text

	if isStudio then
		local HttpService = game:GetService("HttpService")
		text = HttpService:GenerateGUID(false):lower()
	else
		text = game.JobId
	end

	if text == "" or instance:FindFirstChild("JobId") then
		return
	end

	Create("TextLabel", {
		Name = "JobId",
		FontFace = Font.new("rbxasset://fonts/families/RobotoMono.json"),
		Text = text,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextSize = 16,
		TextTransparency = 0.1,
		TextXAlignment = Enum.TextXAlignment.Right,
		AnchorPoint = Vector2.new(1, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.new(1, 0, 1, -23),
		Size = UDim2.fromOffset(0, 18),
		Parent = instance,
		Create("UIStroke", { Transparency = 0.3 }),
		(Create("UIPadding", { PaddingRight = UDim.new(0, 5) }))
	})
end

function DebugController._createVersionInfo(flag: boolean)
	if not RunService:IsRunning() then
		return
	end

	local versionInfo = Players.LocalPlayer.PlayerGui:FindFirstChild("VersionInfo")

	if versionInfo then
		bindVersionText(versionInfo, flag) -- inferred equivalent call
		addJobIdLabel(versionInfo)
		return versionInfo
	else
		local parent = Create("ScreenGui", {
			Name = "VersionInfo",
			ResetOnSpawn = false,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			(Create("TextLabel", {
				FontFace = Font.new("rbxasset://fonts/families/RobotoMono.json"),
				Text = getVersionText(flag), -- inferred equivalent call
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextSize = 18,
				TextTransparency = 0.1,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Right,
				AnchorPoint = Vector2.new(1, 1),
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				LayoutOrder = 2,
				Position = UDim2.fromScale(1, 1),
				Size = UDim2.fromOffset(0, 25),
				Create("UIStroke", { Transparency = 0.5 }),
				(Create("UIPadding", {
					PaddingBottom = UDim.new(0, 5),
					PaddingRight = UDim.new(0, 5)
				}))
			}))
		})

		parent.Parent = Players.LocalPlayer.PlayerGui
		bindVersionText(parent, flag) -- inferred equivalent call
		addJobIdLabel(parent)
		return parent
	end
end

function DebugController._createRatingInfo()
	if not RunService:IsRunning() then
		return
	end

	if Players.LocalPlayer.PlayerGui:FindFirstChild("RatingInfo") then
		return Players.LocalPlayer.PlayerGui.RatingInfo
	end

	local create = Create("ScreenGui", {
		Name = "RatingInfo",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Enabled = true,
		(Create("TextLabel", {
			FontFace = Font.new("rbxasset://fonts/families/RobotoMono.json"),
			Text = "",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 18,
			TextTransparency = 0.1,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			AnchorPoint = Vector2.new(0, 1),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			LayoutOrder = 2,
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.fromOffset(0, 25),
			Create("UIStroke", { Transparency = 0.5 }),
			(Create("UIPadding", {
				PaddingBottom = UDim.new(0, 5),
				PaddingLeft = UDim.new(0, 5),
				PaddingRight = UDim.new(0, 5)
			}))
		}))
	})

	local function updateRating(p)
		if not p then
			return
		end

		local rating = p.Rating.Rating
		create.TextLabel.Text = rating and `Rating: {math.round(rating)}` or "Rating: Unranked"
	end

	local cache = Cache("RankedPVPRating")

	cache.Updated:Connect(updateRating)
	cache:Get():andThen(updateRating)

	create.Parent = Players.LocalPlayer.PlayerGui
	return create
end

function DebugController.init()
	if not isStudio then
		DebugController._createVersionInfo(game.GameId == 1176784616)
	end

	Iris.Init()
	Gizmo.Init()

	UserInputService.InputEnded:Connect(function(input, _)
		if input.KeyCode ~= Enum.KeyCode.F3 then
			return
		end

		DebugController._globallyEnabled = DebugController.canEnable()

		if not DebugController._globallyEnabled then
			return
		end

		DebugController._enabled = not DebugController._enabled
	end)

	local createWindowsByName = {}
	local v2 = {}

	for _, moduleScript in script.Tools:GetChildren() do
		if moduleScript.Name == "Types" then
			continue
		end

		local module = require(moduleScript)

		if not (not module.canRun or module.canRun() == true) then
			continue
		end

		module.Iris = Iris
		module.Gizmo = Gizmo

		local name = module.Name or moduleScript.Name

		local createGizmos = module.createGizmos

		if createGizmos then
			DebugController.createGizmo(name, function()
				createGizmos(Gizmo)
			end)
		end

		createWindowsByName[name] = module.createWindows

		DebugController._windowsEnabled[name] = Iris.State(false)

		if module.init then
			module.init()
		end
	end

	Scheduler.add("DebugController", RunService.RenderStepped, function(p: number)
		local v3 = p * GameState.TimeScale

		DebugController.Gizmo.Enabled = DebugController._anyGizmoEnabled

		if not DebugController._anyGizmoEnabled then
			return
		end

		for k, gizmo in DebugController._gizmos do
			if not DebugController._gizmosEnabled[k]:get() then
				continue
			end

			Gizmo.SetStyle(nil, nil, false)
			gizmo()
		end

		for k, oneShotGizmo in DebugController._oneShotGizmos do
			if not DebugController._gizmosEnabled[k]:get() then
				continue
			end

			for k2, v4 in oneShotGizmo do
				if v4 - v3 <= 0 then
					oneShotGizmo[k2] = nil
				else
					Gizmo.SetStyle(nil, nil, false)
					k2()
				end
			end
		end

		for _, v4 in v2 do
			Gizmo.SetStyle(nil, nil, false)
			v4(Iris)
		end
	end)

	Iris:Connect(function()
		if not DebugController._globallyEnabled then
			return
		end

		if DebugController._enabled then
			Iris.MenuBar()

			Iris.Menu({ "Gizmos" })

			for k in pairs(DebugController._gizmos) do
				Iris.MenuToggle({ k }, { isChecked = DebugController._gizmosEnabled[k] })
			end

			local v3 = false

			for k in pairs(DebugController._oneShotGizmos) do
				if not v3 and next(DebugController._gizmos) then
					Iris.Separator()
					v3 = true
				end

				Iris.MenuToggle({ k }, { isChecked = DebugController._gizmosEnabled[k] })
			end

			Iris.End()

			Iris.Menu({ "Windows" })

			for k, _ in createWindowsByName do
				Iris.MenuToggle({ k }, { isChecked = DebugController._windowsEnabled[k] })
			end

			local v4 = false

			for k in DebugController._windows do
				if not v4 and next(createWindowsByName) then
					Iris.Separator()
					v4 = true
				end

				Iris.MenuToggle({ k }, { isChecked = DebugController._windowsEnabled[k] })
			end

			Iris.End()

			Iris.End()
		end

		for k, window in DebugController._windows do
			if DebugController._windowsEnabled[k]:get() then
				window()
			end
		end

		for k, v3 in createWindowsByName do
			if DebugController._windowsEnabled[k]:get() then
				v3(Iris)
			end
		end
	end)

	DebugController.createGizmo("Player Hitbox", function()
		for _, v3 in Players:GetPlayers() do
			if not v3.Character then
				continue
			end

			local character = v3.Character
			local boundingBox, v4 = character:GetBoundingBox()
			Gizmo.PushProperty("Color3", Color3.fromRGB(255, 141, 225))
			Gizmo.Box:Draw(boundingBox, v4, false)

			if not (character ~= Players.LocalPlayer.Character and character:FindFirstChild("Camera")) then
				continue
			end

			local position = character.PrimaryPart.CFrame.Position
			local v5 = character.Camera.CFrame.LookVector * 2

			Gizmo.PushProperty("Color3", Color3.fromRGB(247, 49, 194))
			Gizmo.Ray:Draw(position, position + v5)
		end
	end)
end

if not RunService:IsStudio() then
	local formatLocalTime = DateTime.fromUnixTimestamp(Version.time):FormatLocalTime("HH:mm MM/DD", "en-us")

	print(`Git Info: {Version.branch} ({Version.hash}) ({Version.tag})`)
	print(`Git Time: {formatLocalTime}`)
end

task.spawn(DebugController.init)
return DebugController