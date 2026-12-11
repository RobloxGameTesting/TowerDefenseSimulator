local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Modules = ReplicatedStorage.Shared.Modules
local Packages = ReplicatedStorage.Packages
local Handlers = Modules.Asset.Handlers

local CustomAccessories = require(Modules.CustomAccessories)
local NewEmotes = require(Handlers.NewEmotes)
local EmoteReplicator = require(ReplicatedStorage.Client.Modules.Replicators.EmoteReplicator)
local PreviewBase = require(script.Parent.PreviewBase)
local Promise = require(Packages.Promise)
local Sift = require(Packages.Sift)

local object = setmetatable({}, PreviewBase)
object.__index = object

function object.new(p)
	return (setmetatable(Sift.Dictionary.join(PreviewBase.new(p), {
		Spawn = object.Spawn,
		PlayEmote = object.PlayEmote,
		StopEmote = object.StopEmote,
		Animator = nil,
		CurrentEmote = nil
	}), object))
end

function object:Spawn()
	return Promise.new(function(callback, callback2)
		local v = nil

		self:InitializeHumanoidModel():timeout(3):andThen(function(p)
			v = p
		end):catch(warn):await()

		if not v then
			callback2("Failed to initialize humanoid model for EmotePreview3D")
			return
		end

		local humanoid = v:FindFirstChildOfClass("Humanoid")

		if humanoid then
			local animator = humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator")

			animator.Parent = humanoid
			self.Animator = animator
		end

		PreviewBase.TurnTowardsCamera(self)

		callback(v)
	end)
end

function object:PlayEmote(p: string, flag: boolean?)
	if not self.Animator then
		warn("Preview animator has not been initialized")
		return
	end

	if not NewEmotes(p) then
		warn(`Emote "{p}" does not exist`)
		return
	end

	self:StopEmote()

	local model = self.model
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	local primaryPart = model.PrimaryPart or model:FindFirstChild("HumanoidRootPart")
	local localPlayer = Players.LocalPlayer
	local v = {}

	if not (humanoid and primaryPart and localPlayer) then
		warn("Preview emote rig is missing required humanoid/root/player data")
		return
	end

	local v2 = {
		Humanoid = humanoid,
		Animator = self.Animator,
		Root = primaryPart,
		Instance = model,
		Player = {
			Character = model,
			UserId = localPlayer.UserId,
			SetAttribute = function(_, p2, p3)
				v[p2] = p3
			end,
			GetAttribute = function(_, p2)
				return v[p2]
			end
		},
		StopEmoting = function() end,
		AddAccessories = function(_, p2)
			return CustomAccessories.AddAccessories(model, p2)
		end
	}

	local currentEmote = EmoteReplicator.new(v2, p)
	currentEmote.Preview = true
	currentEmote.PlaySoundInPreview = true
	currentEmote.Fade = 0
	currentEmote:Play(0, nil, nil, flag)

	self.CurrentEmote = currentEmote
end

function object:StopEmote()
	if self.CurrentEmote then
		self.CurrentEmote:Destroy()
		self.CurrentEmote = nil
	end
end

function object:Destroy()
	self:StopEmote()

	PreviewBase.Destroy(self)
end

return object