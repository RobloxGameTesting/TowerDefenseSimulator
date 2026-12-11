local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local EmoteReplicator = {}
EmoteReplicator.__index = EmoteReplicator
function EmoteReplicator.__tostring(p)
	return "EmoteReplicator_" .. p.Name
end

local TagReplicator = require(ReplicatedStorage.Client.Modules.TagReplicator)
local Asset = require(ReplicatedStorage.Shared.Modules.Asset)
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Network = require(ReplicatedStorage.Shared.Modules.Network)
local Promise = require(ReplicatedStorage.Shared.Modules.Promise)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)

local channel = Network.Channel("Emotes")

local function getServerTimeNow() -- 1 equivalent call inferred from this helper
	if RunService:IsRunning() then
		return workspace:GetServerTimeNow()
	end

	return tick()
end

local function createInteractionPrompt(player, instance, interactionText: string?)
	local parent = Create("Attachment", {
		CFrame = CFrame.new(0, -0.5, 0),
		Name = "InteractPrompt",
		Parent = instance:FindFirstChild("HumanoidRootPart")
	})

	local create = Create("ProximityPrompt", {
		Enabled = player:GetAttribute("ShowPrompts") ~= false and instance:GetAttribute("EmoteInteractable") ~= false,
		RequiresLineOfSight = false,
		MaxActivationDistance = 10,
		HoldDuration = 0.1,
		ObjectText = interactionText or "Interact",
		Parent = parent,
		Style = Enum.ProximityPromptStyle.Custom
	})

	local showPromptsChangedConnection = player:GetAttributeChangedSignal("ShowPrompts"):Connect(function()
		create.Enabled = player:GetAttribute("ShowPrompts") ~= false
			and instance:GetAttribute("EmoteInteractable") ~= false
	end)

	local emoteInteractableChangedConnection = instance:GetAttributeChangedSignal("EmoteInteractable"):Connect(function()
		create.Enabled = player:GetAttribute("ShowPrompts") ~= false
			and instance:GetAttribute("EmoteInteractable") ~= false
	end)

	parent.Destroying:Connect(function()
		showPromptsChangedConnection:Disconnect()
		emoteInteractableChangedConnection:Disconnect()
	end)

	return parent, create.Triggered
end

local function updateInstanceValue(p, p2: string, p3)
	local v = p[p2]
	p[p2] = p3

	return function()
		p[p2] = v
	end
end

local function updateCharacterAccessory(instance, childName: string, flag: boolean)
	local child = instance:FindFirstChild(childName)

	if not child then
		return
	end

	for _, part in child:GetChildren() do
		if part:IsA("BasePart") then
			part.Transparency = flag and 0 or 1
		end
	end
end

local function trackSoundSeek(timePosition: number, p, object): boolean
	object.Looped = p.Looped

	if not object.IsLoaded then
		object.Loaded:Wait()
	end

	if object.Looped then
		object.TimePosition = not (object.TimeLength > 0) and 0 or timePosition % object.TimeLength
		object:Play()

		return true
	elseif timePosition < object.TimeLength then
		object.TimePosition = timePosition
		object:Play()

		return true
	else
		return false
	end
end

local function trackSeek(timePosition: number, object, ...): boolean
	if object.Looped then
		object.TimePosition = timePosition % object.Length
		object:Play(...)

		return true
	elseif timePosition < object.Length then
		object.TimePosition = timePosition
		object:Play(...)

		return true
	else
		return false
	end
end

local function trackLoaded(p, object): boolean
	if p.Length ~= 0 then
		return true
	end

	local flag = false

	object:Mark(function()
		flag = true
	end)

	repeat
		local length = p.Length

		if length == 0 then
			task.wait()
		end
	until length ~= 0 or flag

	return not flag
end

local function trackGet(object, p: string) -- 1 equivalent call inferred from this helper
	for _, v in object:GetPlayingAnimationTracks() do
		if v.Animation.AnimationId == p then
			return v
		end
	end
end

local function trackGetOrAwait(animator, animationId: string, object)
	local v = Promise.new(function(callback, _, callback2)
		local v = trackGet(animator, animationId) -- inferred equivalent call

		if v then
			callback(v)
			return
		end

		local animationPlayedConnection = nil
		animationPlayedConnection = animator.AnimationPlayed:Connect(function(p)
			if p.Animation.AnimationId == animationId then
				animationPlayedConnection:Disconnect()
				animationPlayedConnection = nil
				callback(p)
			end
		end)

		callback2(function()
			if animationPlayedConnection then
				animationPlayedConnection:Disconnect()
				animationPlayedConnection = nil
			end
		end)
	end)
	object:Mark(function()
		v:cancel()
	end)
	return v
end

function EmoteReplicator.new(character, name: string)
	local object = setmetatable({}, EmoteReplicator)
	local asset = Asset("NewEmotes", name)

	if not asset then
		error(`Emote "{name}" does not exist!`)
		return
	end

	if not asset.Track then
		error(`Attempting to play animation "{asset.Name}" but animation has no track!`)
		return
	end

	object.Interacted = Signal.new()
	object.Playing = nil
	object.Outro = Maid.new()
	object.Preview = false
	object.PlaySoundInPreview = false

	object.Humanoid = character.Humanoid
	object.Player = character.Player

	object.Character = character
	object.Name = name

	object.Local = Players.LocalPlayer.UserId == character.Player.UserId
	object.Track = asset.Track
	object.Sound = asset.Sound
	object.Looped = asset.Looped == true

	object.InteractionText = asset.InteractionText
	object.Interaction = asset.Interaction
	object.Accessories = asset.Accessories

	object.WalkSpeed = asset.WalkSpeed or 0
	object.JumpPower = asset.JumpPower or 0

	object.Animator = asset.Animator
	object.Effects = asset.Effects
	object.Fade = 0.1

	return object
end

function EmoteReplicator:IsPlaying(): boolean
	return self.Playing ~= nil
end

function EmoteReplicator:Play(started: number, target, clientState, flag: boolean?)
	if self:IsPlaying() then
		self:Stop()
	end

	self.Outro:Sweep()

	local v = Maid.new()
	self.Outro = v
	local v2 = Maid.new()
	local v3 = {}
	self.Playing = v2

	local function isPlaying(): boolean -- 11 equivalent calls inferred from this helper
		return self.Playing == v2
	end

	local function stopPlaying() -- 5 equivalent calls inferred from this helper
		if isPlaying() then -- inferred equivalent call
			self:Stop()
		end
	end

	v2:Mark(function()
		for k in v3 do
			if k ~= coroutine.running() then
				pcall(task.cancel, k)
			end
		end

		table.clear(v3)
	end)

	local player = self.Player
	local instance = self.Character.Instance
	local animator = self.Character.Animator

	local v4 = true

	local sound = nil
	local timePosition = math.clamp(getServerTimeNow() - started, 0, 1e999) -- inferred equivalent call
	local track2

	if self.Local then
		if not clientState and self.Animator and self.Animator.GetState then
			clientState = self.Animator.GetState()
		end

		if not isPlaying() then -- inferred equivalent call
			return
		end

		if not self.Preview then
			player:SetAttribute("ShowPrompts", false)
			player:SetAttribute("SprintEnabled", false)

			v2:Mark(function()
				player:SetAttribute("ShowPrompts", true)
				player:SetAttribute("SprintEnabled", true)
			end)
		end

		local animationId = self.Track.AnimationId

		for _, v5 in animator:GetPlayingAnimationTracks() do
			if v5.Animation.AnimationId == animationId then
				track2 = v5
				break
			end
		end

		if not track2 then
			track2 = animator:LoadAnimation(self.Track)

			if flag ~= nil or self.Preview then
				track2.Looped = flag or self.Preview
			end
		end

		v2:Mark(function()
			track2:Stop()
		end)

		local v5 = trackLoaded(track2, v2) and isPlaying() -- inferred equivalent call

		if v5 then
			local v6 = track2
			v5 = trackSeek(timePosition, v6, self.Fade)
		end

		if not v5 then
			stopPlaying() -- inferred equivalent call
			return
		end
	else
		local v5
		v5, track2 = trackGetOrAwait(animator, self.Track.AnimationId, v2):await()

		if v5 and track2 and isPlaying() then -- inferred equivalent call
			if not trackLoaded(track2, v2) then
				stopPlaying() -- inferred equivalent call
				return
			end
		else
			stopPlaying() -- inferred equivalent call
			return
		end
	end

	if track2.IsPlaying then
		if not isPlaying() then -- inferred equivalent call
			return
		end

		self._track = track2
		instance:SetAttribute("Emoting", true)

		v2:Mark(function()
			instance:SetAttribute("Emoting", nil)
			instance:SetAttribute("EmoteInteractable", nil)
		end)

		if not (self.Preview or self.Local) then
			v4 = self.Animator == nil

			if self.Interaction ~= Enum2.EmoteInteractType.None then
				local interactionPrompt, triggered = createInteractionPrompt(player, instance, self.InteractionText)
				triggered:Connect(function(p)
					if p.UserId ~= player.UserId then
						self.Interacted:Fire(p)
					end
				end)

				v2:Mark(interactionPrompt)
			end
		end

		if not track2.Looped then
			v2:Mark(track2.Stopped:Connect(stopPlaying))
		end

		local humanoid = self.Humanoid
		local walkSpeed = self.WalkSpeed
		local walkSpeed2 = humanoid.WalkSpeed
		humanoid.WalkSpeed = walkSpeed

		local v5 = "WalkSpeed"
		local function fn()
			humanoid[v5] = walkSpeed2
		end

		local humanoid2 = self.Humanoid
		local jumpPower = self.JumpPower
		local jumpPower2 = humanoid2.JumpPower
		humanoid2.JumpPower = jumpPower

		local v6 = "JumpPower"
		local function fn2()
			humanoid2[v6] = jumpPower2
		end

		if #self.Accessories > 0 then
			v2:Mark(self.Character:AddAccessories(self.Accessories))
		end

		v2:Mark(fn)
		v2:Mark(fn2)

		if v4 and self.Sound and (not self.Preview or self.PlaySoundInPreview) then
			local emotes = SoundService:WaitForChild("Emotes")

			if not isPlaying() then -- inferred equivalent call
				return
			end

			sound = Create("Sound", {
				SoundId = `rbxassetid://{self.Sound}`,
				SoundGroup = emotes,
				Parent = self.Character.Root
			})

			v2:Mark(sound)

			local thread = nil
			thread = coroutine.create(function()
				trackSoundSeek(timePosition, track2, sound)
				v3[thread] = nil
			end)
			v3[thread] = true
			task.spawn(thread)
		end

		if self.Animator then
			local targetUpdated = Signal.new()
			local clientStateUpdated = Signal.new()

			local tracksByAnimationId = {}
			local v7 = {}

			self._tracks = tracksByAnimationId

			v2:Mark(function()
				for _, connection in v7 do
					if connection.Connected then
						connection:Disconnect()
					end
				end

				table.clear(v7)
			end)

			v2:Mark(function()
				for _, v8 in tracksByAnimationId do
					if v8.IsPlaying then
						v8:Stop(0)
					end
				end

				table.clear(tracksByAnimationId)
			end)

			local function runCallback(callback, ...)
				if not (callback and isPlaying()) then -- inferred equivalent call
					return
				end

				local v8 = table.pack(...)
				local thread = nil
				thread = coroutine.create(function()
					local success, result = xpcall(function()
						callback(table.unpack(v8, 1, v8.n))
					end, debug.traceback)
					v3[thread] = nil

					if not success then
						warn(`Emote "{self.Name}" failed: {result}`)
						stopPlaying() -- inferred equivalent call
					end
				end)

				v3[thread] = true
				task.spawn(thread)
			end

			local tagReplicator = nil

			local object = setmetatable({
				Replicator = self,
				TagReplicator = tagReplicator,
				Local = self.Local,
				Preview = self.Preview,
				Player = self.Player,
				Character = self.Character,
				Name = self.Name,
				Sound = sound,
				Looped = track2.Looped,
				Track = track2,
				Animator = animator,
				TargetUpdated = targetUpdated,
				Target = target,
				Maid = v2,
				OutroMaid = v,
				ClientState = clientState,
				ClientStateUpdated = clientStateUpdated,
				IsPlaying = isPlaying,
				Delay = function(_, duration: number, callback)
					runCallback(function()
						task.wait(duration)

						if isPlaying() then -- inferred equivalent call
							callback()
						end
					end)
				end,
				FinishAfter = function(_, duration: number)
					local thread = nil
					thread = task.delay(duration, function()
						thread = nil
						v:Sweep()
					end)
					v:Mark(function()
						if thread then
							task.cancel(thread)
							thread = nil
						end
					end)
				end,
				LoadAnimation = function(self, animationId: string, flag2: boolean?)
					local v8 = if flag2 then v else v2
					local create = Create("Animation", { AnimationId = animationId })
					v8:Mark(create)
					local track = animator:LoadAnimation(create)
					track.Priority = Enum.AnimationPriority.Action
					v8:Mark(function()
						track:Stop(0)
						track:Destroy()
					end)
					return track
				end,
				ReplicateAction = function(_, p: string, ...)
					channel:FireServer("Execute", self.Name, p, ...)
				end,
				GetReplicator = function(_)
					if tagReplicator then
						return tagReplicator
					end

					local child = self.Character.Instance:WaitForChild(`EmoteReplicator_{self.Name}`)

					if not isPlaying() then -- inferred equivalent call
						return nil
					end

					tagReplicator = TagReplicator.getReplicatorEntityFromFolder(child, "Emote")
					v2:Mark(tagReplicator)

					return tagReplicator
				end,
				Started = started,
				Stop = function()
					if self.Local and isPlaying() then -- inferred equivalent call
						self.Character:StopEmoting()
					end
				end,
				PreloadTrack = function(_, animationId: string, p)
					if not self.Local then
						return trackGetOrAwait(animator, animationId, v2):expect()
					end

					if tracksByAnimationId[animationId] then
						return tracksByAnimationId[animationId]
					end

					local animator2 = p or animator
					local create = Create("Animation")
					create.Name = `preloading_{animationId:match("%d+")}`
					create.AnimationId = animationId

					local track = animator2:LoadAnimation(create)
					tracksByAnimationId[animationId] = track

					return track
				end,
				PlayTrack = function(_, animationId: string, p: number?, p2: number?, p3: number?, p4)
					if not self.Local then
						return trackGetOrAwait(animator, animationId, v2):expect()
					end

					if tracksByAnimationId[animationId] then
						tracksByAnimationId[animationId]:Play(p, p2, p3)
						return tracksByAnimationId[animationId]
					end

					local create = Create("Animation")
					create.Name = `playing_{animationId:match("%d+")}`
					create.AnimationId = animationId

					local track = (p4 or animator):LoadAnimation(create)
					track:Play(p, p2, p3)
					tracksByAnimationId[animationId] = track

					return track
				end,
				OnTrackPlayed = function(_, value: string, callback)
					assert(value and type(value) == "string", "Argument #2: TrackId must be a string")

					local animationPlayedConnection = animator.AnimationPlayed:Connect(function(p)
						if p.Animation.AnimationId ~= value then
							return
						end

						runCallback(callback, p)
					end)

					v7[callback] = animationPlayedConnection

					for _, v8 in animator:GetPlayingAnimationTracks() do
						if v8.Animation.AnimationId == value then
							runCallback(callback, v8)
						end
					end

					return function()
						v7[callback] = nil

						if animationPlayedConnection.Connected then
							animationPlayedConnection:Disconnect()
						end
					end
				end
			}, { __index = self.Animator })

			local flag2 = false

			if object.Destroy then
				v2:Mark(function()
					if self.CurrentAnimator == object then
						self.CurrentAnimator = nil
					end

					if flag2 then
						local success, result = xpcall(function()
							object:Destroy()
						end, debug.traceback)

						if not success then
							warn(`Emote "{self.Name}" cleanup failed: {result}`)
							v:Sweep()
						end
					end
				end)
			end

			v2:Mark(targetUpdated)
			v2:Mark(clientStateUpdated)

			self.CurrentAnimator = object

			if object.Initialize then
				runCallback(function()
					flag2 = true
					object:Initialize()
				end)
			end
		end

		if not isPlaying() then -- inferred equivalent call
			return
		end

		for k, v7 in {
			Appear = function(p)
				updateCharacterAccessory(instance, p, true)
			end,
			Disappear = function(p)
				updateCharacterAccessory(instance, p, false)
			end,
			Hide = function(p)
				updateCharacterAccessory(instance, p, false)
			end,
			Event = self.Effects and function(p)
				if self.Effects[p] then
					self.Effects[p](v2, instance, track2)
				end
			end
		} do
			v2:Mark((track2:GetMarkerReachedSignal(k):Connect(v7)))
		end

		return clientState
	end

	stopPlaying() -- inferred equivalent call
end

function EmoteReplicator:Stop()
	local playing = self.Playing

	if playing then
		self.Playing = nil
		self._track = nil
		self._tracks = nil
		self.CurrentAnimator = nil
		playing:Sweep()
	end
end

function EmoteReplicator:Destroy()
	if self.Interacted then
		self.Interacted:Destroy()
		self.Interacted = nil
	end

	self:Stop()
	self.Outro:Sweep()
end

return EmoteReplicator