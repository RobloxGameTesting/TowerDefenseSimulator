local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local PlayerCharacterReplicator = {}
PlayerCharacterReplicator.__index = PlayerCharacterReplicator
function PlayerCharacterReplicator.__tostring(p)
	return string.format("CharacterReplicator_%s", p.Player.Name)
end

local LocalPlayer = Players.LocalPlayer

local CustomAccessories = require(ReplicatedStorage.Shared.Modules.CustomAccessories)
local Scheduler = require(ReplicatedStorage.Shared.Modules.Scheduler)
local EmoteReplicator = require(ReplicatedStorage.Client.Modules.Replicators.EmoteReplicator)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Network = require(ReplicatedStorage.Shared.Modules.Network)
local Promise = require(ReplicatedStorage.Shared.Modules.Promise)
local channel = Network.Channel("Emotes")

local v = {}
local v2 = {}
local v3 = false
local bindableEvent = Instance.new("BindableEvent")

function PlayerCharacterReplicator.new(playerReplicator, instance)
	local player = playerReplicator.Player
	assert(player, "PlayerEntity has no player instance")

	local object = setmetatable({}, PlayerCharacterReplicator)

	object.Maid = Maid.new()

	object.Emote = nil
	object.EmoteStarted = nil
	object.StoppedEmote = nil

	object.Instance = instance

	object.Root = instance:WaitForChild("HumanoidRootPart", 5)
	object.Humanoid = instance:WaitForChild("Humanoid", 5)

	if not (object.Root and object.Humanoid) then
		warn(`Skipping character entity for {player.Name}: missing humanoid or root part`)
		return nil
	end

	object.Animator = object.Humanoid:WaitForChild("Animator", 5)

	if not object.Animator then
		warn(`Skipping character entity for {player.Name}: missing Animator`)
		return nil
	end

	task.spawn(function()
		object.Camera = instance:WaitForChild("Camera", 5)
	end)

	object.Replicator = playerReplicator.Replicator
	object.PlayerReplicator = playerReplicator
	object.Player = player

	v2[player] = object
	v[instance] = object

	object.Maid:Mark(object.Humanoid.Died:Connect(function()
		object:StopEmotingLocally()
	end))

	object.Maid:Mark(object.Replicator:GetStateChangedSignal("Emote"):Connect(function(data)
		if data == nil then
			object:StopEmotingLocally()
		elseif data and data.Name and data.Started then
			object:StartEmotingLocally(data.Name, data.Started, data.Target, data.ClientState)
		end
	end))

	object.Maid:Mark(function()
		if v2[player] == object then
			v2[player] = nil
		end

		if v[instance] == object then
			v[instance] = nil
		end
	end)

	object:UpdateCharacterHidden()
	bindableEvent:Fire(instance)

	return object
end

local function setModelHidden(folder, flag: boolean)
	for _, descendant in folder:GetDescendants() do
		if descendant:IsA("BasePart") or descendant:IsA("Decal") then
			descendant.LocalTransparencyModifier = flag and 1 or 0
		elseif
			descendant:IsA("ParticleEmitter")
			or descendant:IsA("Trail")
			or descendant:IsA("Beam")
			or descendant:IsA("Fire")
			or descendant:IsA("Smoke")
			or descendant:IsA("Sparkles")
		then
			if flag then
				descendant:SetAttribute("WasEnabled", descendant.Enabled)
				descendant.Enabled = false
			else
				local wasEnabled = descendant:GetAttribute("WasEnabled")

				if wasEnabled ~= nil then
					descendant.Enabled = wasEnabled
				end
			end
		end
	end
end

function PlayerCharacterReplicator:UpdateCharacterHidden()
	if not self.Instance then
		return
	end

	setModelHidden(self.Instance, v3)

	for _, v4 in CollectionService:GetTagged("EmoteCharacterClone") do
		if v4:GetAttribute("OwnerUserId") == self.Player.UserId then
			setModelHidden(v4, v3)
		end
	end
end

function PlayerCharacterReplicator.AddAccessories(p, p2)
	return CustomAccessories.AddAccessories(p.Instance, p2)
end

function PlayerCharacterReplicator.RemoveAccessories(p, flag: boolean?)
	if flag then
		CustomAccessories.RemoveAccessories(p.Instance)
		return
	end

	for _, accessory in p.Instance:GetChildren() do
		if accessory:IsA("Accessory") then
			accessory:Destroy()
		end
	end
end

function PlayerCharacterReplicator:StartEmoting(p: string, p2, p3)
	assert(self.Player == LocalPlayer, "You must run this locally")

	local serverTimeNow = workspace:GetServerTimeNow()
	local v4, v5 = self:StartEmotingLocally(p, serverTimeNow, p2, p3)

	if not v4 or self.EmoteStarted ~= serverTimeNow then
		return
	end

	task.spawn(function()
		if not channel:InvokeServer("Play", p, serverTimeNow, p2, v5) and self.EmoteStarted == serverTimeNow then
			self:StopEmotingLocally()
		end
	end)
end

function PlayerCharacterReplicator:StopEmoting(): boolean
	assert(self.Player == LocalPlayer, "You must run this locally")

	if self.Emote or self.EmoteStarted then
		channel:FireServer("Stop")
		self:StopEmotingLocally()

		return true
	end

	return false
end

function PlayerCharacterReplicator:StartEmotingLocally(p: string, emoteStarted: number, target, clientState)
	if self.Destroyed then
		return false
	end

	local emote2 = self.Emote
	local v4 = not emote2 or emote2.Name ~= p or self.EmoteStarted ~= emoteStarted

	if v4 then
		local emote = self.Emote
		local stoppedEmote = self.StoppedEmote
		self.Emote = nil
		self.StoppedEmote = nil
		self.EmoteStarted = emoteStarted

		if emote then
			emote:Destroy()
		end

		if stoppedEmote then
			stoppedEmote:Destroy()
		end

		if self.EmoteStarted ~= emoteStarted then
			return false
		end

		emote2 = nil
	end

	if not emote2 then
		emote2 = EmoteReplicator.new(self, p)

		if self.Destroyed or self.EmoteStarted ~= emoteStarted then
			emote2:Destroy()
			return false
		end

		emote2.Interacted:Connect(function()
			local PlayerReplicator = require(ReplicatedStorage.Client.Modules.Replicators.PlayerReplicator)
			require(ReplicatedStorage.Shared.Modules.CustomAccessories)
			local entity = PlayerReplicator.GetEntityFromPlayer(LocalPlayer)

			if not entity then
				return
			end

			local character = entity.Character

			if not character then
				return
			end

			character:StartEmoting(p, self.Player, clientState)
		end)

		self.Emote = emote2
	end

	if emote2.Interaction == Enum2.EmoteInteractType.Single and target then
		self.Instance:SetAttribute("EmoteInteractable", false)

		if target.Character then
			target.Character:SetAttribute("EmoteInteractable", false)
		end
	end

	if v4 then
		clientState = emote2:Play(emoteStarted, target, clientState)
	elseif emote2:IsPlaying() and emote2.CurrentAnimator then
		if target then
			emote2.CurrentAnimator.Target = target
			emote2.CurrentAnimator.TargetUpdated:Fire(target)
		end

		if clientState then
			emote2.CurrentAnimator.ClientState = clientState
			emote2.CurrentAnimator.ClientStateUpdated:Fire(clientState)
		end
	end

	return self.Emote == emote2 and emote2:IsPlaying(), clientState
end

function PlayerCharacterReplicator:StopEmotingLocally()
	local emote = self.Emote
	self.Emote = nil
	self.EmoteStarted = nil

	local stoppedEmote = self.StoppedEmote

	if emote then
		self.StoppedEmote = emote
	end

	self.Replicator:Set("Emote", nil)

	if emote then
		if stoppedEmote then
			stoppedEmote:Destroy()
		end

		emote:Stop()
	end
end

function PlayerCharacterReplicator:Step(_: number)
	local currentCamera = workspace.CurrentCamera
	local camera = self.Camera

	if self.Player == LocalPlayer and currentCamera and camera then
		camera.CFrame = CFrame.new(self.Root.Position) * currentCamera.CFrame.Rotation
	end
end

CollectionService:GetInstanceAddedSignal("EmoteCharacterClone"):Connect(function(p)
	if v3 then
		setModelHidden(p, true)
	end
end)

function PlayerCharacterReplicator.HideCharacters(flag: boolean)
	v3 = flag

	for _, v4 in v do
		v4:UpdateCharacterHidden()
	end

	if not flag then
		for _, v4 in CollectionService:GetTagged("EmoteCharacterClone") do
			setModelHidden(v4, false)
		end
	end
end

function PlayerCharacterReplicator.GetEntityFromPlayer(p)
	return v2[p]
end

function PlayerCharacterReplicator.GetEntityFromModel(p)
	return v[p]
end

function PlayerCharacterReplicator.WaitForReplicator(p)
	if v[p] then
		return Promise.resolve(v[p])
	end

	return Promise.new(function(callback, _, callback2)
		local eventConnection = nil
		eventConnection = bindableEvent.Event:Connect(function(p2)
			if p2 ~= p then
				return
			end

			eventConnection:Disconnect()
			callback(v[p2])
		end)

		callback2(function()
			eventConnection:Disconnect()
		end)
	end)
end

function PlayerCharacterReplicator:Destroy()
	self.Destroyed = true

	if self.Maid then
		self.Maid:Sweep()
		self.Maid = nil
	end

	self.EmoteStarted = nil

	if self.Emote then
		local emote = self.Emote
		self.Emote = nil
		emote:Destroy()
	end

	if self.StoppedEmote then
		local stoppedEmote = self.StoppedEmote
		self.StoppedEmote = nil
		stoppedEmote:Destroy()
	end
end

if RunService:IsRunning() then
	channel:On("Execute", function(p, p2: string, p3: string, ...)
		local entity = PlayerCharacterReplicator.GetEntityFromPlayer(p)

		local currentAnimator = entity and entity.Emote and entity.Emote.CurrentAnimator

		if currentAnimator and currentAnimator.Name == p2 then
			local executables = currentAnimator.Executables

			if executables and executables[p3] then
				executables[p3](...)
			end
		end
	end)

	Scheduler.add("CharacterReplicator", RunService.Heartbeat, function(p)
		for _, v4 in v do
			v4:Step(p)
		end
	end)
end

return PlayerCharacterReplicator