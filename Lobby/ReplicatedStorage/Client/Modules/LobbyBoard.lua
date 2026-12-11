local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Asset = require(ReplicatedStorage.Shared.Modules.Asset)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local FFlagController = require(ReplicatedStorage.Client.Controllers.Shared.FFlagController)
local Icons = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Icons)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local MapRewardPreview = require(ReplicatedStorage.Client.Modules.MapRewardPreview)
local Promise = require(ReplicatedStorage.Shared.Modules.Promise)

local LobbyBoard = {}
LobbyBoard.__index = LobbyBoard

local v = {
	[Enum2.Difficulty.VeryEasy] = 0,
	[Enum2.Difficulty.Easy] = 1,
	[Enum2.Difficulty.Medium] = 2,
	[Enum2.Difficulty.Normal] = 2,
	[Enum2.Difficulty.Hard] = 3,
	[Enum2.Difficulty.Insane] = 4
}

local colors = {
	[Enum2.Difficulty.VeryEasy] = Color3.fromRGB(255, 224, 87),
	[Enum2.Difficulty.Easy] = Color3.fromRGB(0, 255, 127),
	[Enum2.Difficulty.Medium] = Color3.fromRGB(0, 170, 255),
	[Enum2.Difficulty.Normal] = Color3.fromRGB(0, 170, 255),
	[Enum2.Difficulty.Hard] = Color3.fromRGB(255, 56, 56),
	[Enum2.Difficulty.Insane] = Color3.fromRGB(170, 0, 255)
}

local v2 = { Coins = Icons.Coins, Gems = Icons.Gems, Experience = Icons.Experience }

local function setRewardRow(guiObject, p: string, p2): boolean
	if not guiObject then
		return false
	end

	if guiObject:IsA("GuiObject") then
		guiObject.Visible = p2 ~= nil
	end

	if not p2 then
		return false
	end

	local textLabel = guiObject:FindFirstChild("TextLabel", true)

	if textLabel and textLabel:IsA("TextLabel") then
		textLabel.Text = MapRewardPreview.FormatRange(p2)
	end

	local imageLabel = guiObject:FindFirstChildWhichIsA("ImageLabel", true)
	local image = v2[p]

	if imageLabel and image then
		imageLabel.Image = image
	end

	return true
end

local function prepareRewardDisplay(folder)
	folder.Position = UDim2.new(0.5, 0, 0, 64)
	folder.ZIndex = 4

	for _, guiObject in folder:GetDescendants() do
		if guiObject:IsA("GuiObject") then
			guiObject.ZIndex = guiObject.Name == "DropShadow" and 3 or 5
		end
	end
end

local function getDifficultyValue() -- 1 equivalent call inferred from this helper
	local state = ReplicatedStorage:FindFirstChild("State")
	local difficulty = state and state:FindFirstChild("Difficulty")

	if difficulty and difficulty:IsA("StringValue") then
		return difficulty
	end

	return nil
end

local function trySetMap(object, attribute: string?) -- 1 equivalent call inferred from this helper
	if not attribute then
		return
	end

	local success, result = pcall(object.SetMap, object, attribute)

	if not success then
		warn(`Lobby board {object.num} could not show map {attribute}: {result}`)
	end
end

function LobbyBoard.new(instance, num: number)
	local hitboxes = instance:WaitForChild("Hitboxes")

	local object = setmetatable({
		_maid = Maid.new(),
		_voteMaids = {},
		_topUI = hitboxes:WaitForChild("Top"):WaitForChild("MapIcon"),
		_bottomUI = hitboxes:WaitForChild("Bottom"):WaitForChild("MapDisplay"),
		_countUI = hitboxes:WaitForChild("Count"):WaitForChild("Counter"),
		_promptCallbacks = {},
		_mapChangeCallbacks = {},
		_clearVotesCallbacks = {},
		num = num,
		model = instance
	}, LobbyBoard)

	instance.Destroying:Connect(function()
		object:Destroy()
	end)

	local attachment = Instance.new("Attachment")
	attachment.Position = Vector3.new(0, 5, 0)
	attachment.Parent = hitboxes:WaitForChild("VotePlatform")

	local proximityPrompt = Instance.new("ProximityPrompt")
	proximityPrompt.RequiresLineOfSight = false
	proximityPrompt.MaxActivationDistance = 10
	proximityPrompt.HoldDuration = 0.1
	proximityPrompt.ObjectText = "Vote"
	proximityPrompt.Style = Enum.ProximityPromptStyle.Custom
	proximityPrompt.Parent = attachment

	object.Prompt = proximityPrompt
	object._maid:Mark(proximityPrompt)

	local reward = object._topUI:FindFirstChild("Reward")

	if reward and reward:IsA("GuiObject") then
		prepareRewardDisplay(reward)
		reward.Visible = false
	end

	proximityPrompt.Triggered:Connect(function(player)
		if player ~= Players.LocalPlayer then
			return
		end

		for _, promptCallback in object._promptCallbacks do
			promptCallback(object.name, player)
		end
	end)

	task.spawn(trySetMap, object, workspace:GetAttribute("Map" .. num))

	object._maid:Mark(workspace:GetAttributeChangedSignal("Map" .. num):Connect(function()
		trySetMap(object, workspace:GetAttribute("Map" .. num)) -- inferred equivalent call
	end))
	object._maid:Mark(workspace:GetAttributeChangedSignal("GameMode"):Connect(function()
		if object._mapDifficulty then
			object:_UpdateRewardDisplay(object._mapDifficulty)
		end
	end))
	object._maid:Mark(FFlagController.Updated:Connect(function()
		if object._mapDifficulty then
			object:_UpdateRewardDisplay(object._mapDifficulty)
		end
	end))
	local difficultyValue = getDifficultyValue() -- inferred equivalent call

	if difficultyValue then
		object._maid:Mark(difficultyValue.Changed:Connect(function()
			if object._mapDifficulty then
				object:_UpdateRewardDisplay(object._mapDifficulty)
			end
		end))
	end

	return object
end

function LobbyBoard:_UpdateRewardDisplay(p)
	local reward = self._topUI:FindFirstChild("Reward")

	if not (reward and reward:IsA("GuiObject")) then
		return
	end

	prepareRewardDisplay(reward)

	local modeRewards = MapRewardPreview.GetModeRewards(p)

	if not modeRewards then
		reward.Visible = false
		return
	end

	local v3 = setRewardRow(reward:FindFirstChild("Currency"), modeRewards.CurrencyLabel, modeRewards.Currency)

	local v4 = setRewardRow(reward:FindFirstChild("Experience"), "Experience", modeRewards.Experience)

	reward.Visible = v3 or v4
end

function LobbyBoard:SetMap(name: string, _)
	self._setMapGeneration = (self._setMapGeneration or 0) + 1
	local setMapGeneration = self._setMapGeneration

	local asset = Asset("NewMaps", name)
	self._mapDifficulty = asset.Difficulty

	self._bottomUI.Title.Text = asset.DisplayName or name

	for _, image in self._bottomUI.Rating:GetChildren() do
		if image:IsA("ImageLabel") then
			image.Visible = tonumber(image.Name) <= v[asset.Difficulty]
		end
	end

	self._topUI.Icon.Image = "rbxassetid://" .. asset.ImageID
	self._topUI.Icon.UIStroke.Color = colors[asset.Difficulty]

	for _, mapChangeCallback in self._mapChangeCallbacks do
		mapChangeCallback(name, self.name)
	end

	self.name = name

	self._topUI.Creator.Visible = false

	self:_UpdateRewardDisplay(asset.Difficulty)

	if asset.Creator then
		local v3 = ""

		for k, v4 in asset.Creator do
			Promise.new(function(callback)
				callback((Players:GetNameFromUserIdAsync(v4)))
			end):andThen(function(p: string)
				v3 ..= p
			end):catch(function()
				v3 ..= "Player#" .. v4
			end):await()

			if k == #asset.Creator - 1 then
				v3 ..= " & "
			elseif k ~= #asset.Creator then
				v3 ..= ", "
			end
		end

		if self._setMapGeneration ~= setMapGeneration then
			return
		end

		self._topUI.Creator.Text = "Created by " .. v3

		self._topUI.Creator.Visible = true
	end

	if player then
		self._topUI.Voter.Text = "🗳️ Voted By: " .. player.Name
	end

	self._topUI.Voter.Visible = player ~= nil
end

function LobbyBoard:RemoveVote(p)
	if self._voteMaids[p] then
		self._voteMaids[p]:Sweep()
	end
end

function LobbyBoard:ClearVotes()
	for k, voteMaid in self._voteMaids do
		voteMaid:Sweep()

		for _, clearVotesCallback in self._clearVotesCallbacks do
			clearVotesCallback(k)
		end
	end

	table.clear(self._voteMaids)
end

function LobbyBoard:AddVote(p)
	if self._voteMaids[p] then
		self._voteMaids[p]:Sweep()
	else
		self._voteMaids[p] = Maid.new()
	end
end

function LobbyBoard:BindPromptTrigger(callback)
	table.insert(self._promptCallbacks, callback)
end

function LobbyBoard:BindToDestroy(callback)
	self._maid:Mark(callback)
end

function LobbyBoard:BindSetMapChange(callback)
	table.insert(self._mapChangeCallbacks, callback)
end

function LobbyBoard:BindClearVotes(callback)
	table.insert(self._clearVotesCallbacks, callback)
end

function LobbyBoard:Destroy()
	if self._maid then
		self._maid:Sweep()
		self._maid = nil
	end
end

return LobbyBoard