local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)

local ViewController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.ViewController)

local LocalPlayer = Players.LocalPlayer
local Level = LocalPlayer:WaitForChild("Level")

local Challenge = {}
Challenge.__index = Challenge

function Challenge.new(instance)
	local displayText = instance:GetAttribute("DisplayText")
	local levelLock = instance:GetAttribute("LevelLock")

	local character = instance:WaitForChild("Character")
	local boundary = instance:WaitForChild("Boundary")

	local object = setmetatable({
		Maid = Maid.new(),
		DisplayText = displayText,
		Model = instance,
		_character = character,
		_boundary = boundary,
		_level = levelLock or 0
	}, Challenge)

	object:init()

	return object
end

function Challenge:Destroy()
	self.Maid:Sweep()
end

function Challenge:init()
	local prompt = Create("ProximityPrompt", {
		Name = "Interaction",
		RequiresLineOfSight = false,
		Style = Enum.ProximityPromptStyle.Custom,
		Exclusivity = Enum.ProximityPromptExclusivity.OneGlobally,
		ObjectText = self.DisplayText or string.format("Play a %s game", self.Model.Name),
		Enabled = self.Disabled ~= false,
		Parent = self.Model
	})

	self._locked = Level.Value < self._level

	local highlight = self._character:FindFirstChildOfClass("Highlight")
	local levelLock = self._boundary:FindFirstChild("LevelLock")
	local billboardGui = self._boundary:FindFirstChild("BillboardGui")

	if highlight then
		highlight.Enabled = self._locked
		self._highlightLocked = highlight
	end

	if billboardGui then
		billboardGui.Enabled = not self._locked
	end

	if levelLock then
		levelLock.Enabled = self._locked
		levelLock.Status.TextLabel.Text = `Lv. {self._level}`
	end

	self.Maid:Mark(ViewController:onViewChange(function(p)
		prompt.Enabled = (p == "Hotbar" or p == "") and not self._locked
	end))

	prompt.Triggered:Connect(function(player)
		if player ~= LocalPlayer or self.Disabled or self._locked then
			return
		end

		local currentView = ViewController:getCurrentView()

		if currentView ~= "Hotbar" and currentView ~= "" then
			return
		end

		ViewController:setView("ChallengeMaps")
	end)

	self.Maid:Mark(Level.Changed:Connect(function(p)
		self._locked = p < self._level

		prompt.Enabled = not self._locked

		if levelLock then
			levelLock.Enabled = self._locked
		end

		if highlight then
			highlight.Enabled = self._locked
		end

		if billboardGui then
			billboardGui.Enabled = not self._locked
		end
	end))

	self._prompt = prompt
	self.Maid:Mark(function()
		if self._prompt then
			self._prompt:Destroy()
			self._prompt = nil
		end
	end)
end

return Challenge