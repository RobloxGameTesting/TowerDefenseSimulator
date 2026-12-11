local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)

local EnemySelectionCursorController = require(ReplicatedStorage.Client.Controllers.Game.EnemySelectionCursorController)
local KingpinStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.KingpinStore)
local KingpinUtils = require(ReplicatedStorage.Shared.Modules.Utils.KingpinUtils)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)

local MoneyCollectEffect = require(ReplicatedStorage.Client.Modules.VisualEffects.MoneyCollectEffect)
local NPCReplicator = require(ReplicatedStorage.Client.Modules.Replicators.NPCReplicator)

local Notification = require(ReplicatedStorage.Client.Modules.Universal.Interface.Components.Notification)
local ServerTicks = require(ReplicatedStorage.Shared.Modules.ServerTicks)
local Sound = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Components.Sound)
local Sounds = require(script.Sounds)
local spr = require(ReplicatedStorage.Shared.Modules.spr)

local color = Color3.fromRGB(236, 0, 0)

local Animator = {}
Animator.__index = Animator

local function getWeaponConfig(model) -- 3 equivalent calls inferred from this helper
	local weapon = model:FindFirstChild("Weapon")

	if not weapon then
		return nil
	end

	local gun = weapon:FindFirstChild("Gun")

	if gun then
		return gun:FindFirstChildOfClass("Configuration")
	end

	return nil
end

local function destroySounds(sounds)
	if typeof(sounds) == "Instance" then
		EasySound.Destroy(sounds)
	elseif typeof(sounds) == "table" then
		for _, item in sounds do
			destroySounds(item)
		end
	end
end

function Animator:_playAnimation(p: string, priority)
	local v = self:Animate(p)

	if v and priority then
		v.Priority = priority
	end

	return v
end

function Animator:_getWeaponConfigValue(childName: string, flag: boolean?)
	local weaponConfig = getWeaponConfig(self.Model) -- inferred equivalent call

	if not weaponConfig then
		return nil
	end

	local child = weaponConfig:FindFirstChild(childName, flag == true)

	return child and child.Value
end

function Animator:_clearTrackConnections()
	for _, trackConn in self._trackConns do
		for _, connection in trackConn do
			connection:Disconnect()
		end
	end

	table.clear(self._trackConns)
end

function Animator:_getVoiceline(p: string, p2: number?)
	local v = self._sounds.Voicelines and self._sounds.Voicelines[p]

	if not v or #v <= 0 then
		return nil
	end

	local v2

	if p2 then
		v2 = Random.new(p2)
	else
		v2 = self._voicelineRandom
	end

	return v[v2:NextInteger(1, #v)]
end

function Animator:_playVoiceline(p: string, p2: number?)
	local voiceline = self:_getVoiceline(p, p2)

	if not voiceline then
		return nil
	end

	if self._currentVoiceline and self._currentVoiceline.IsPlaying then
		self._currentVoiceline:Stop()
	end

	voiceline.TimePosition = 0
	voiceline:Play()
	self._currentVoiceline = voiceline

	return voiceline
end

function Animator:Initialize()
	self._currentBounty = nil
	self._fireRight = true
	self._lastShotTime = 0
	self._adsTrack = nil
	self._sounds = {}
	self._currentVoiceline = nil
	self._voicelineRandom = Random.new()
	self._trackConns = {}

	local primaryPart = self.Model.PrimaryPart
	local name = self.Model.Name

	if primaryPart then
		for k, v in Sounds.Fire do
			local id = v[name] or v.Default

			if id then
				self._sounds[k] = EasySound.Create({
					id = id,
					parent = primaryPart,
					audioGroup = "Towers",
					timeScaled = true
				})
			end
		end

		self._sounds.Voicelines = {}

		for k, voiceline in Sounds.Voicelines do
			local v = voiceline[name] or voiceline.Default

			if not v then
				continue
			end

			self._sounds.Voicelines[k] = {}

			for _, id in v do
				table.insert(
					self._sounds.Voicelines[k],
					EasySound.Create({
						id = id,
						parent = primaryPart,
						audioGroup = "Towers",
						timeScaled = true
					})
				)
			end
		end
	end

	local function updateBounty(p)
		if self._currentBounty then
			self:_clearBounty()
		end

		if not (p and (self.OwnerId or self.Replicator:Get("OwnerId")) == Players.LocalPlayer.UserId) then
			return
		end

		local replicatorFolder = p.ReplicatorFolder
		local npc = NPCReplicator.GetNPCFromFolder(replicatorFolder)

		if not npc then
			return
		end

		local v = self:_playAnimation("Bounty", Enum.AnimationPriority.Action2)

		if v and not self._trackConns[v] then
			local value = self.Model.Phone.Value
			local weaponConfigValue = self:_getWeaponConfigValue("Handle")
			self._trackConns[v] = {
				v:GetMarkerReachedSignal("Show"):Connect(function()
					value.Transparency = 0

					if weaponConfigValue then
						weaponConfigValue.Transparency = 1
					end
				end),
				v:GetMarkerReachedSignal("Hide"):Connect(function()
					value.Transparency = 1

					if weaponConfigValue then
						weaponConfigValue.Transparency = 0
					end
				end)
			}
		end

		self:_setBounty(npc, p.Amount)
	end

	self.Replicator:GetStateChangedSignal("Bounty"):Connect(updateBounty)

	self.OnUpgrade:Connect(function(p: number)
		if not self._adsTrack then
			return
		end

		self._adsTrack:Stop()
		self._adsTrack = nil

		if p < 6 then
			self._adsTrack = self:_playAnimation("ADS", Enum.AnimationPriority.Idle)
		end
	end)

	self.Maid:Mark(function()
		destroySounds(self._sounds)

		self:_clearTrackConnections()
		self:_clearBounty()
	end)

	self.Executables = {
		Voiceline = function(p: string, p2: number?)
			self:_playVoiceline(p, p2)
		end,
		ClaimBounty = function(vector3: Vector3?)
			local currentBounty = self._currentBounty
			local target = currentBounty and currentBounty.Target

			if not vector3 and target then
				if target.Part then
					vector3 = target.Part.Position
				else
					vector3 = target.Position
				end
			end

			if not vector3 then
				return
			end

			local ownerId = self.OwnerId or self.Replicator:Get("OwnerId")

			if not ownerId then
				return
			end

			local playerByUserId = Players:GetPlayerByUserId(ownerId)

			if not playerByUserId then
				return
			end

			local character = playerByUserId.Character

			if not character then
				return
			end

			local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")

			if not humanoidRootPart then
				return
			end

			local clone = ReplicatedStorage.Assets.Effects.Client.Cash:Clone()
			EmitterManager.toggle(clone, true)

			local v = vector3 + Vector3.new(
				Random.new():NextNumber(-20, 20),
				Random.new():NextNumber(10, 25),
				Random.new():NextNumber(-20, 20)
			)

			local position = humanoidRootPart.Position

			MoneyCollectEffect.createHandler({
				part = clone,
				duration = 1,
				onUpdate = function(_, _, p, _)
					return CFrame.Angles(-math.rad(p * 270), math.rad(p * 360), (math.rad(p * 180)))
				end,
				onFinished = function(_, position2: Vector3)
					EmitterManager.Emit("KingpinBountyClaim", CFrame.new(position2), 2)

					local id = Sounds.BountyClaim[name] or Sounds.BountyClaim.Default

					if id then
						EasySound.Play({
							id = id,
							position = position2,
							destroyOnEnd = true,
							audioGroup = "Towers",
							timeScaled = true
						})
					end

					EmitterManager.toggle(clone, false)
					clone.Transparency = 1

					task.wait(2)
				end
			}).play(vector3, v, position)
		end
	}

	self.AbilityCallbacks = {
		Bounty = function()
			self:DeselectTowers()

			local v = Maid.new()
			local range = self:GetRange()
			local clone = ReplicatedStorage.Assets.Effects.Client.Circle:Clone()
			clone.Size = Vector3.new(0, 0, 0)
			spr.target(clone, 0.6, 4, {
				Size = Vector3.new(range * 2, 0, range * 2)
			})

			clone.Position = self.BottomPosition
			clone.Parent = workspace:FindFirstChild("Trash") or workspace
			v:Mark(clone)

			local v2 = EnemySelectionCursorController.start(function(_, p): boolean
				Sound("New Click"):Play(true)

				local bountySelectionError = self:_getBountySelectionError(NPCReplicator.GetNPCFromFolder(p), p)

				if not bountySelectionError then
					return true
				end

				Notification.Create({ Text = bountySelectionError, Color = color })

				return false
			end)

			ContextActionService:BindAction("CancelBounty" .. self.UID, function()
				EnemySelectionCursorController.stop()
			end, false, Enum.KeyCode.Q, Enum.KeyCode.ButtonB)
			v:Mark(function()
				ContextActionService:UnbindAction("CancelBounty" .. self.UID)
				KingpinStore.clearBountySelection()
			end)

			local name2 = nil
			local reward = nil
			local canSelect = false
			local v3 = nil
			v:Mark((RunService.RenderStepped:Connect(function()
				local currentSelection = EnemySelectionCursorController.getCurrentSelection()

				local selected = currentSelection
					and currentSelection:FindFirstChild("RootPointer")
					and currentSelection:FindFirstChild("RootPointer").Value

				if selected and selected ~= v3 then
					Sound("HoverHotbar"):Play(true)
				end

				v3 = selected
				name2 = nil
				reward = nil
				canSelect = false

				local v4 = selected and NPCReplicator.GetNPCFromFolder(selected)

				if v4 then
					name2 = v4.Name
					local bounty = KingpinStore.getBounty(selected)
					local v5 = KingpinUtils.hasOwner(v4) and 0 or self:_getBountyRewardFromTarget(v4)
					canSelect = self:_canBountyTarget(v4, selected)

					if bounty then
						v5 = bounty.amount
					end

					reward = v5
				end

				KingpinStore.setBountySelection({
					enabled = true,
					selected = selected,
					enemyName = name2,
					reward = reward,
					canSelect = canSelect
				})
			end)))

			local v4, replicatorFolder = v2:await()

			v:Sweep()

			if not v4 then
				return false
			end

			local npc = NPCReplicator.GetNPCFromFolder(replicatorFolder)

			if self:_getBountySelectionError(npc, replicatorFolder) then
				return false
			end

			Notification.Create({ Text = `Bounty placed on {npc.Name}` })

			return { ReplicatorFolder = replicatorFolder }
		end
	}

	self:Thread(function()
		local v

		if self.Replicator:Get("CanFire") ~= false then
			v = self:FindTarget()
		end

		if v then
			self:_fireAt(v)
		elseif self._adsTrack and ServerTicks.getTime() - self._lastShotTime >= 3 then
			self._adsTrack:Stop()
			self._adsTrack = nil
			self:_playAnimation("Unholster", Enum.AnimationPriority.Movement)
		end
	end)
end

function Animator:_getBountyRewardFromTarget(p)
	return KingpinUtils.getBountyRewardFromTarget(p, self.Stats.Attributes)
end

function Animator:_isTargetInRange(p)
	return KingpinUtils.isTargetInRange(p, self, self:GetRange())
end

function Animator:_canBountyTarget(object, p)
	return (not object.IsAlive or object:IsAlive())
		and not KingpinUtils.hasOwner(object)
		and not self:_hasLocalBountyOnTarget(p)
		and self:_isTargetInRange(object)
end

function Animator:_getBountySelectionError(object, p): nil | string
	if not object then
		return "Select Enemy"
	end

	if object.IsAlive and not object:IsAlive() then
		return "Enemy is already dead!"
	end

	if KingpinUtils.hasOwner(object) then
		return "Can't select summoned enemy"
	end

	if self:_hasLocalBountyOnTarget(p) then
		return "You already have a bounty on this enemy!"
	end

	if self:_isTargetInRange(object) then
		return nil
	end

	return "Enemy out of range!"
end

function Animator:_hasLocalBountyOnTarget(p)
	if (self._currentBounty and KingpinUtils.getReplicatorFolder(self._currentBounty.Target)) == p then
		return true
	end

	return KingpinStore.hasBounty(p)
end

function Animator:_clearBounty()
	local currentBounty = self._currentBounty
	self._currentBounty = nil

	if not currentBounty then
		return
	end

	local replicatorFolder = KingpinUtils.getReplicatorFolder(currentBounty.Target)

	if not replicatorFolder then
		return
	end

	KingpinStore.removeBounty(replicatorFolder)
end

function Animator:_setBounty(target, amount: number)
	local replicatorFolder = KingpinUtils.getReplicatorFolder(target)

	if not replicatorFolder then
		return
	end

	self._currentBounty = {
		Target = target,
		Amount = amount,
		UserId = self.OwnerId or self.Replicator:Get("OwnerId")
	}

	KingpinStore.createBounty(replicatorFolder, amount)
end

function Animator._resolveBone(p, childName: string)
	local weaponConfig = getWeaponConfig(p.Model) -- inferred equivalent call

	if not weaponConfig then
		return nil
	end

	local bones = weaponConfig:FindFirstChild("Bones")

	if not bones then
		return nil
	end

	local child = bones:FindFirstChild(childName, true)

	return child and child.Value
end

function Animator:_fireAt(instance)
	local torso = instance:FindFirstChild("Torso")
	local position = torso and torso.Position or instance:GetPivot().Position
	local weaponConfig = getWeaponConfig(self.Model) -- inferred equivalent call

	local v = weaponConfig and weaponConfig:GetAttribute("DualWield") == true
	local fireRight = self._fireRight

	if v then
		self:_playAnimation(fireRight and "FireRight" or "FireLeft", Enum.AnimationPriority.Action)
	else
		if self.Upgrade < 6 and not self._adsTrack then
			self._adsTrack = self:_playAnimation("ADS", Enum.AnimationPriority.Idle)
		end

		self:_playAnimation("Fire", Enum.AnimationPriority.Action)
	end

	self._lastShotTime = ServerTicks.getTime()

	self:Face(position)

	local gunType = weaponConfig and weaponConfig:GetAttribute("GunType")
	local v2 = gunType and self._sounds[gunType]

	if v2 then
		v2.TimePosition = 0
		v2.PlaybackSpeed = Random.new():NextNumber(0.85, 1.15)
		v2:Play()
	end

	local v3

	if v then
		v3 = self:_getWeaponConfigValue(`Start{fireRight and 1 or 2}`, true)
		self._fireRight = not fireRight
	else
		v3 = self:_getWeaponConfigValue("Start", true)
	end

	if v3 then
		EmitterManager.manualEmit(v3)
		self:Bullet({ ["Start"] = v3.WorldPosition, End = position, Spread = 30, Speed = 100 })
	end

	self:Delay(self:GetCooldown())
end

return Animator