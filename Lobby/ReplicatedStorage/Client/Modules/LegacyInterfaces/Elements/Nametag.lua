local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Client = ReplicatedStorage:WaitForChild("Client")
local ui = Shared.UI

local Charm = require(ReplicatedStorage.Packages.Charm)
local Content = require(ReplicatedStorage.Shared.Modules.Content)
local Flairs = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.Flairs)
local Icons = require(Client.Interfaces.Icons)
local Flair = require(ReplicatedStorage.Client.Interfaces.Universal.Components.Nametag.Flair)
local NametagStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.NametagStore)
local PVPConstants = require(ReplicatedStorage.Shared.Modules.PVPConstants)
local PlayerRegions = require(ReplicatedStorage.Shared.Modules.PlayerRegions)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local RichText = require(ui.Components.RichText)
local SettingsController = require(Client.Controllers.Shared.SettingsController)
local NewTags = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.NewTags)

local createElement = React.createElement
local content = Content("Flair")
local Game = SettingsController.Game

local Nametag = {}
Nametag.Players = {}

local nametags = Instance.new("Folder")
nametags.Name = "Nametags"
nametags.Parent = workspace
Nametag.Container = nametags

local v = {}

NametagStore.setSettingEnabled(Game:Get("Show Nametags") == true)

local function disconnect(cleanup) -- 1 equivalent call inferred from this helper
	if cleanup == nil then
		return
	end

	if typeof(cleanup) == "RBXScriptConnection" then
		cleanup:Disconnect()
	elseif type(cleanup) == "function" then
		cleanup()
	elseif typeof(cleanup) == "Instance" then
		cleanup:Destroy()
	end
end

local function addCleanup(p, p2) -- 4 equivalent calls inferred from this helper
	table.insert(p.cleanups, p2)
	return p2
end

local function flairExists(childName: string): boolean -- 1 equivalent call inferred from this helper
	return content:FindFirstChild(childName, true) ~= nil
end

local function computeStudSize(vector2: Vector2, p: number) -- 1 equivalent call inferred from this helper
	local x = vector2.X
	local y = vector2.Y

	if x == 0 and y == 0 then
		return Vector3.new(10, 0.7, 0.4)
	end

	return (Vector3.new(x / p, y / p, 0.4))
end

local function createUIContainer(name: string, parent, vector3: Vector3?)
	local part = Instance.new("Part")
	part.Name = name
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Transparency = 1
	part.Anchored = true
	part.Size = vector3 or Vector3.new(10, 0.7, 0.4)

	local display = Instance.new("SurfaceGui")
	display.Name = "Display"
	display.CanvasSize = Vector2.new(300, 60)
	display.Brightness = 2
	display.LightInfluence = 0
	display.PixelsPerStud = 100
	display.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	display.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	display.ZOffset = 0.1
	display.Face = Enum.NormalId.Back
	display.AutoLocalize = false
	display.Parent = part

	part.Parent = parent

	return part, display
end

local function createNametagContainer(tagDisplay)
	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	frame.BackgroundTransparency = 1
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.Size = UDim2.fromOffset(1200, 60)
	frame.Parent = tagDisplay

	return frame
end

local function getCustomFlairData(flairValue: string) -- 1 equivalent call inferred from this helper
	if flairValue == "" or not flairExists(flairValue) then -- inferred equivalent call
		return nil
	end

	return Flairs(flairValue)
end

local function getPVPData(p: string) -- 1 equivalent call inferred from this helper
	for _, v2 in PVPConstants.RANK_DATA do
		if v2.Name == p then
			return v2
		end
	end

	return nil
end

local function getFlairIcon(flairValue: string, customFlairData)
	local pvpData = getPVPData(flairValue) -- inferred equivalent call

	if pvpData then
		if typeof(pvpData.Icon) == "number" then
			return `rbxassetid://{pvpData.Icon}`
		end

		return pvpData.Icon
	elseif customFlairData and customFlairData.icon then
		if typeof(customFlairData.icon) == "number" then
			return `rbxassetid://{customFlairData.icon}`
		end

		return customFlairData.icon
	else
		return Icons.Flair[flairValue] or ""
	end
end

local function updateFlairParent(data) -- 2 equivalent calls inferred from this helper
	if not (data.flair and data.tag) then
		return
	end

	local flair = data.flair
	local parent

	if data.flairEnabled == true then
		parent = data.tag
	end

	flair.Parent = parent
end

local function renderFlair(state)
	if not state.flairRoot then
		return
	end

	local flairValue = state.flairValue or ""
	local customFlairData = getCustomFlairData(flairValue) -- inferred equivalent call
	state.flairRoot:render(createElement(Flair, {
		icon = getFlairIcon(flairValue, customFlairData),
		name = flairValue,
		onAbsoluteSizeChanged = function(flairSize)
			state.flairSize = flairSize
		end,
		style = customFlairData,
		visible = NametagStore.getEnabled() and state.flairEnabled == true
	}))
end

function Nametag.setEnabled(flag: boolean)
	NametagStore.setEnabled(flag)
end

function Nametag:Create(player)
	if not player.Character then
		player.CharacterAdded:Wait()
	end

	local tag = player:WaitForChild("Tag", 60)

	if not tag then
		return
	end

	local flair = player:WaitForChild("Flair")
	local v2 = {
		cleanups = {},
		currentTag = nil,
		flairEnabled = flair:GetAttribute("Enabled") == true,
		flairSize = Vector2.new(0, 0),
		flairValue = flair.Value
	}

	local function computeSize(p: number, p2: number)
		if v2.tag then
			local tag2 = v2.tag
			tag2.Size = computeStudSize(Vector2.new(p, p2), 100) -- inferred equivalent call
		end
	end

	local function loadNametag(value)
		local currentTag = v2.currentTag
		local tag2 = v2.tag

		if currentTag then
			currentTag:Destroy()
			v2.currentTag = nil
		end

		if not value or value == "" or not tag2 then
			return
		end

		local newTags = NewTags(value, false)
		value = newTags and newTags.Effect or value
		local v3 = value:lower()

		local v4 = v[v3]

		if v4 then
			v3 = v4:lower()
		end

		v2.currentTag = RichText({
			textScale = 1,
			textSettings = { Font = "GothamBold" },
			text = string.format("<%s>%s</%s>", v3, player.DisplayName, v3),
			onSize = computeSize,
			adornee = tag2,
			Parent = v2.container
		})
	end

	local uiContainer, tagDisplay = createUIContainer(player.Name, nil, nil)
	v2.tag = uiContainer
	v2.tagDisplay = tagDisplay
	v2.container = createNametagContainer(v2.tagDisplay)

	local uiContainer2, flairDisplay = createUIContainer("Flair", nil, Vector3.new(5, 0.7, 0.4))
	v2.flair = uiContainer2
	v2.flairDisplay = flairDisplay
	v2.flairRoot = ReactRoblox.createRoot(v2.flairDisplay)
	updateFlairParent(v2) -- inferred equivalent call
	renderFlair(v2)

	loadNametag(tag.Value)

	addCleanup(v2, tag:GetPropertyChangedSignal("Value"):Connect(function() -- inferred equivalent call
		loadNametag(tag.Value)
	end))

	addCleanup(v2, flair:GetPropertyChangedSignal("Value"):Connect(function() -- inferred equivalent call
		v2.flairValue = flair.Value
		renderFlair(v2)
	end))

	addCleanup(v2, flair:GetAttributeChangedSignal("Enabled"):Connect(function() -- inferred equivalent call
		v2.flairEnabled = flair:GetAttribute("Enabled") == true
		updateFlairParent(v2) -- inferred equivalent call
		renderFlair(v2)
	end))

	addCleanup(v2, Charm.subscribe(NametagStore.getEnabled, function() -- inferred equivalent call
		renderFlair(v2)
	end))

	function v2:Destroy()
		for _, cleanup in self.cleanups do
			disconnect(cleanup) -- inferred equivalent call
		end

		table.clear(self.cleanups)

		if self.flairRoot then
			self.flairRoot:unmount()
			self.flairRoot = nil
		end

		if self.currentTag then
			self.currentTag:Destroy()
			self.currentTag = nil
		end

		if self.tag then
			self.tag:Destroy()
			self.tag = nil
		end

		if self.flair then
			self.flair:Destroy()
			self.flair = nil
		end

		if self.container then
			self.container:Destroy()
			self.container = nil
		end
	end

	self.Players[player] = v2
end

function Nametag:enabled()
	return NametagStore.getVisible()
end

function Nametag:init()
	Game:On("Show Nametags", function(p)
		NametagStore.setSettingEnabled(p == true)
	end)

	task.spawn(function()
		for _, v2 in pairs(Players:GetPlayers()) do
			Nametag:Create(v2)
		end
	end)

	Players.PlayerAdded:Connect(function(player)
		Nametag:Create(player)
	end)

	Players.PlayerRemoving:Connect(function(player)
		local player2 = self.Players[player]
		self.Players[player] = nil

		if player2 then
			player2:Destroy()
		end
	end)

	local localPlayer = Players.LocalPlayer
	local v2 = {}

	task.spawn(function()
		while task.wait(0.1) do
			local character = localPlayer.Character

			if not (character and character.PrimaryPart) then
				continue
			end

			local set = {}
			local localPlayers

			if NametagStore.getVisible() then
				localPlayers = PlayerRegions.findPlayersNearPlayer(localPlayer, 40, 15)
				table.insert(localPlayers, localPlayer)
			else
				localPlayers = {}
			end

			for _, v3 in ipairs(localPlayers) do
				local player = self.Players[v3]
				local tag = player and player.tag

				if not (v3 and tag) then
					continue
				end

				set[v3] = true

				if not tag.Parent then
					tag.Parent = self.Container
				end
			end

			for k in pairs(v2) do
				if set[k] then
					continue
				end

				local player = self.Players[k]

				if player and player.tag then
					player.tag.Parent = nil
				end
			end

			v2 = set
		end
	end)

	RunService:UnbindFromRenderStep("UPDATE_NAMETAGS")
	RunService:BindToRenderStep("UPDATE_NAMETAGS", Enum.RenderPriority.Camera.Value, function(p: number)
		if not self:enabled() then
			return
		end

		local currentCamera = workspace.CurrentCamera

		debug.profilebegin("updateNametags")
		local v3 = {}
		local v4 = {}

		for k in v2 do
			local player = self.Players[k]

			if not player then
				continue
			end

			local tag = player.tag
			local currentTag = player.currentTag
			local flair = player.flair

			if not (tag and tag.Parent) then
				continue
			end

			local character = k.Character
			local primaryPart = character and character.PrimaryPart

			if not primaryPart then
				continue
			end

			local v5 = CFrame.new(primaryPart.Position + Vector3.new(0, 3.5, 0)) * currentCamera.CFrame.Rotation

			if flair and flair.Parent == tag then
				table.insert(v3, v5)
				table.insert(v4, flair)
			end

			table.insert(v3, v5)
			table.insert(v4, tag)

			if not currentTag then
				continue
			end

			debug.profilebegin("stepNametag")
			currentTag:Step(p)
			debug.profileend()
		end

		debug.profileend()

		debug.profilebegin("moveNametags")
		workspace:BulkMoveTo(v4, v3, Enum.BulkMoveMode.FireCFrameChanged)
		debug.profileend()
	end)
end

Nametag:init()

return Nametag