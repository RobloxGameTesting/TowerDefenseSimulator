local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local EventMissionStore = require(ReplicatedStorage.Client.Interfaces.Stores.Lobby.EventMissionStore)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)

local ViewController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.ViewController)

local LocalPlayer = Players.LocalPlayer

local Event = {}
Event.__index = Event

function Event.new(instance)
	local level = LocalPlayer:WaitForChild("Level")
	local mode = instance:GetAttribute("Mode")
	local modes = instance:GetAttribute("Modes") and string.split(instance:GetAttribute("Modes"), ",") or {}
	local disabled = instance:GetAttribute("Disabled")
	local displayText = instance:GetAttribute("DisplayText")
	local challenges = instance:GetAttribute("Challenges") and string.split(instance:GetAttribute("Challenges"), ",")
		or {}

	local gameMode = instance:GetAttribute("GameMode") or "Survival"
	local useMatchmaking = instance:GetAttribute("UseMatchmaking") or false
	local levelLock = instance:GetAttribute("LevelLock")

	local characters = instance:WaitForChild("Characters")
	local boundary = instance:WaitForChild("Boundary")

	local v = {
		Mode = mode,
		Modes = modes,
		Disabled = disabled,
		Challenges = challenges,
		DisplayText = displayText,
		Maid = Maid.new(),
		UseMatchmaking = useMatchmaking,
		GameMode = Enum2.Gamemode[gameMode],
		Model = instance,
		LevelLock = levelLock,
		_playerLevel = level,
		_locked = 0,
		_characters = 0,
		_boundary = 0,
		_level = 0
	}
	local locked

	if levelLock then
		locked = level.Value < levelLock
	else
		locked = false
	end

	v._locked = locked

	v._characters = characters
	v._boundary = boundary
	v._level = levelLock or 0
	local object = setmetatable(v, Event)

	object:init()

	return object
end

function Event:Destroy()
	self.Maid:Sweep()
end

function Event:init()
	local prompt = Create("ProximityPrompt", {
		Name = "Interaction",
		RequiresLineOfSight = false,
		Style = Enum.ProximityPromptStyle.Custom,
		Exclusivity = Enum.ProximityPromptExclusivity.OneGlobally,
		ObjectText = self.DisplayText or string.format("Play a %s game", self.Model.Name),
		Enabled = self.Disabled ~= false,
		Parent = self.Model
	})

	local function updateLockVisuals()
		local highlight = self._characters:FindFirstChildOfClass("Highlight")
		local levelLock = self._boundary:FindFirstChild("LevelLock")
		local billboardGui = self._boundary:FindFirstChild("BillboardGui")

		if highlight then
			highlight.Enabled = self._locked
		end

		if billboardGui and billboardGui:IsA("BillboardGui") then
			billboardGui.Enabled = not self._locked
		end

		if levelLock and levelLock:IsA("BillboardGui") then
			levelLock.Enabled = self._locked
			local status = levelLock:FindFirstChild("Status")
			local textLabel = status and status:FindFirstChild("TextLabel")

			if textLabel and textLabel:IsA("TextLabel") then
				textLabel.Text = `Lv. {self._level}`
			end
		end
	end

	self.Maid:Mark(self._boundary.DescendantAdded:Connect(updateLockVisuals))
	self.Maid:Mark(self._characters.ChildAdded:Connect(updateLockVisuals))
	self._locked = self._playerLevel.Value < self._level
	updateLockVisuals()

	self.Maid:Mark(ViewController:onViewChange(function(p)
		prompt.Enabled = p == "Hotbar" or p == ""
	end))

	prompt.Triggered:Connect(function(player)
		if player ~= LocalPlayer or self.Disabled then
			return
		end

		local currentView = ViewController:getCurrentView()

		if currentView ~= "Hotbar" and currentView ~= "" then
			return
		end

		local add = EventMissionStore.add
		local v = {
			id = HttpService:GenerateGUID(),
			modes = 0,
			gameMode = 0,
			challenges = 0,
			useMatchmaking = 0
		}
		local modes

		if self.Mode then
			modes = { self.Mode }
		else
			modes = self.Modes
		end

		v.modes = modes
		v.gameMode = self.GameMode
		v.challenges = self.Challenges
		v.useMatchmaking = self.UseMatchmaking
		add(v)

		ViewController:queueView("EventMissions")
	end)

	self.Maid:Mark(self._playerLevel.Changed:Connect(function(p)
		self._locked = p < self._level

		updateLockVisuals()
	end))

	self._prompt = prompt
	self.Maid:Mark(function()
		if self._prompt then
			self._prompt:Destroy()
			self._prompt = nil
		end
	end)
end

return Event