local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local RunService = game:GetService("RunService")
local Sound = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Components.Sound)
local UpgradesStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.UpgradesStore)

local ClientAtoms = require(ReplicatedStorage.Shared.Modules.ClientAtoms)
local Cooldown = require(ReplicatedStorage.Client.Modules.Cooldown)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)

local Notification = require(ReplicatedStorage.Client.Modules.Universal.Interface.Components.Notification)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local v = nil

local function watchValue(getState, fn)
	local v2 = nil
	local v3 = false
	local flag = false
	local heartbeatConnection = nil

	local function disconnect()
		flag = true

		if heartbeatConnection then
			heartbeatConnection:Disconnect()
		end
	end

	local function update()
		if flag then
			return
		end

		local v4 = getState()

		if v3 and v4 == v2 then
			return
		end

		v3 = true
		v2 = v4
		fn(v4, disconnect)
	end

	task.defer(update)
	heartbeatConnection = RunService.Heartbeat:Connect(update)

	return disconnect
end

local MedicAssets = ReplicatedStorage.Assets.MedicAssets

local Animator = {}
Animator.__index = Animator

function Animator:_enableSelector(tower)
	ClientAtoms.towerSelectorAtom(function(_)
		return { enabled = true, tower = tower }
	end)
end

function Animator:_disableSelector()
	ClientAtoms.towerSelectorAtom(function(_)
		return { enabled = false, tower = false }
	end)
end

function Animator:_playAnimation(p: string, value)
	return self:Animate(p, nil, { value or 0.1 })
end

function Animator.ToggleSelectedTower(object, p)
	local v2, text = object:InvokeServer("ToggleSelectedTower", p)

	if not v2 then
		Sound("Error"):Play(true)
		Notification.Create({ Text = text, Color = Color3.fromRGB(236, 0, 0) })
	end
end

function Animator:GetSelectedTowers()
	return self.Replicator:Get("TowersSelected")
end

function Animator:NumTowersSelected()
	return tbl.count(self:GetSelectedTowers())
end

function Animator:GetAttachment()
	local child = self.Upgrades:FindFirstChild((tostring(self.Upgrade)))

	return if child then child.Beam.Value else nil
end

function Animator:_handleAnimations(p)
	if self._uberCharge then
		return
	end

	if tbl.count(p) > 0 then
		if not self._healing then
			self._healing = true

			self._fireIntro = self:_playAnimation("FireIntro", 0)
			self._fireLoop = self:_playAnimation("FireLoop")

			TimescaleUtilities.Delay(0.15, function()
				self._canShoot = true
			end)
			self._healingAnimationCoolDown:setTime(2)
		end
	else
		if self._healingAnimationCoolDown:isActive() then
			return
		end

		if self._healing then
			self._healing = false
			self:_playAnimation("FireOutro")

			if self._fireIntro then
				self._fireIntro:Stop()
				self._fireIntro = nil
			end

			if self._fireLoop then
				self._fireLoop:Stop()
				self._fireLoop = nil
			end
		end

		self._canShoot = false
	end
end

function Animator:UpdateBeams()
	local beamSelected = self.Replicator:Get("BeamSelected")

	if beamSelected == nil then
		return
	end

	local attachment = self:GetAttachment()
	local towersSelected = self.Replicator:Get("TowersSelected")

	self:_handleAnimations(towersSelected)

	if beamSelected ~= "Ubercharge" then
		for k, uberChargeEffect in self._uberChargeEffects do
			if not uberChargeEffect then
				continue
			end

			uberChargeEffect:Destroy()
			self._uberChargeEffects[k] = nil
		end
	end

	if self._currentSelected ~= beamSelected then
		self._currentSelected = beamSelected

		for _, beam in self._beams do
			for _, v2 in beam do
				v2:Destroy()
			end
		end

		self._beams = {}

		for _, effect in self._effects do
			effect:Destroy()
		end

		self._effects = {}

		for _, emitter in self._assets[beamSelected].Effects:GetChildren() do
			if not emitter:IsA("ParticleEmitter") then
				continue
			end

			local clone = emitter:Clone()
			clone.Parent = attachment
			tbl.insert(self._effects, clone)
		end
	end

	for _, effect in self._effects do
		effect.Enabled = tbl.count(towersSelected) > 0 and self._canShoot
	end

	for k, beam in self._beams do
		local towerByModel = v.getTowerByModel(k)

		if not towerByModel or towersSelected[towerByModel.UID] then
			continue
		end

		for _, v2 in beam do
			v2:Destroy()
		end

		self._beams[k] = nil
	end

	for k in towersSelected do
		local towerByUID = v.getTowerByUID(k)

		if not towerByUID then
			continue
		end

		local model = towerByUID.Model

		if beamSelected == "Ubercharge" and not self._uberChargeEffects[model] then
			local clone = self.assetFolder.UberchargeEffect:Clone()
			self._uberChargeEffects[model] = clone

			clone.CFrame = model.PrimaryPart.CFrame
			local weldConstraint = Instance.new("WeldConstraint")
			weldConstraint.Part0 = clone
			weldConstraint.Part1 = model.PrimaryPart
			weldConstraint.Parent = clone

			clone.Parent = model
		end

		if self._beams[model] then
			continue
		end

		local v2 = {}
		local children = self._assets[beamSelected].Beams:GetChildren()

		if not model.PrimaryPart:FindFirstChild("CenterAttachment") then
			local centerAttachment = Instance.new("Attachment")
			centerAttachment.Name = "CenterAttachment"
			centerAttachment.Parent = model.PrimaryPart
		end

		for _, beam in children do
			if not beam:IsA("Beam") then
				continue
			end

			local clone = beam:Clone()
			clone.Parent = attachment
			clone.Attachment0 = attachment
			clone.Attachment1 = model.PrimaryPart.CenterAttachment
			tbl.insert(v2, clone)
		end

		self._beams[model] = v2
	end

	for _, beam in self._beams do
		for _, v2 in beam do
			v2.Enabled = tbl.count(towersSelected) > 0 and self._canShoot
		end
	end

	if tbl.count(self._beams) == 0 then
		return
	end

	local total = Vector3.new(0, 0, 0)

	for k in self._beams do
		total += k:GetPivot().Position * Vector3.new(1, 0, 1)
	end

	local v2 = total / tbl.count(self._beams)
	self.Model.PrimaryPart.CFrame = CFrame.new(self.CFrame.Position, (Vector3.new(v2.X, self.CFrame.Position.Y, v2.Z)))
end

function Animator:_handleTowers(items)
	for k, attachedTower in self._attachedTowers do
		if items[k] then
			continue
		end

		attachedTower:Sweep()
		self._attachedTowers[k] = nil

		local towerByUID = v.getTowerByUID(k)

		if not towerByUID then
			continue
		end

		local medicShield = towerByUID.Model.PrimaryPart:FindFirstChild("MedicShield")

		if medicShield then
			medicShield:Destroy()
		end
	end

	for k in items do
		local towerByUID = v.getTowerByUID(k)

		if not towerByUID or self._attachedTowers[k] then
			continue
		end

		local statusEffectRenderer = towerByUID.StatusEffectRenderer

		if not statusEffectRenderer then
			continue
		end

		local v2 = Maid.new()

		self._attachedTowers[k] = v2

		local function giveShield()
			if towerByUID.Model:FindFirstChild("MedicShield") then
				return
			end

			local part = towerByUID.Model.PrimaryPart

			if towerByUID.Model:FindFirstChild("FlightPos") then
				part = towerByUID.Model.FlightPos
			end

			local medicShield = self.assetFolder.Shield:Clone()
			medicShield.Name = "MedicShield"
			medicShield.CFrame = part.CFrame
			medicShield.Parent = towerByUID.Model.PrimaryPart

			local weldConstraint = Instance.new("WeldConstraint")
			weldConstraint.Part0 = medicShield
			weldConstraint.Part1 = part
			weldConstraint.Parent = medicShield
		end

		v2:Mark(statusEffectRenderer.Changed:Connect(function(p, p2)
			if p ~= Enum2.StatusEffect.Shield then
				return
			end

			if p2 then
				giveShield()
				return
			end

			local medicShield = towerByUID.Model.PrimaryPart:FindFirstChild("MedicShield")

			if medicShield then
				medicShield:Destroy()
			end
		end))

		if statusEffectRenderer:has(Enum2.StatusEffect.Shield) then
			giveShield()
		end
	end
end

function Animator:_updateSounds(p)
	local count = tbl.count(self.Replicator:Get("TowersSelected"))
	local beamSelected = self.Replicator:Get("BeamSelected")
	local v2 = self._canShoot and count > 0

	local function getLoop(p2: string)
		if self._loopPlayers[p2] then
			return self._loopPlayers[p2]
		end

		local soundDef = self._soundDefs[p2]

		if soundDef and soundDef.looped then
			local v3 = EasySound.Create({
				id = soundDef.id,
				parent = self.Model.PrimaryPart,
				audioGroup = soundDef.audioGroup,
				volume = 0,
				looped = true
			})

			self._loopPlayers[p2] = v3
			return v3
		end

		return nil
	end

	local loop = getLoop("BeamNormal")
	local loop2 = getLoop("BeamUbercharge")

	local volume = beamSelected == "Normal"
		and v2
		and (self._soundDefs.BeamNormal and self._soundDefs.BeamNormal.volume or 0.3)
		or 0

	local volume2 = beamSelected == "Ubercharge"
		and v2
		and (self._soundDefs.BeamUbercharge and self._soundDefs.BeamUbercharge.volume or 0.3)
		or 0

	local v3 = beamSelected == "Normal" and v2 and 1 or 0.2
	local v4 = beamSelected == "Ubercharge" and v2 and 1 or 0.2

	if loop then
		if v2 and beamSelected == "Normal" and not loop.IsPlaying then
			loop:Play()
		end

		loop.Volume = math.lerp(loop.Volume, volume, p * 2)
		loop.PlaybackSpeed = math.lerp(loop.PlaybackSpeed, v3, p * 5)

		if volume == 0 and loop.IsPlaying and loop.Volume < 0.01 then
			loop:Stop()
		end
	end

	if loop2 then
		if v2 and beamSelected == "Ubercharge" and not loop2.IsPlaying then
			loop2:Play()
		end

		loop2.Volume = math.lerp(loop2.Volume, volume2, p * 2)
		loop2.PlaybackSpeed = math.lerp(loop2.PlaybackSpeed, v4, p * 5)

		if volume2 == 0 and loop2.IsPlaying and loop2.Volume < 0.01 then
			loop2:Stop()
		end
	end
end

function Animator:Initialize()
	local TowerReplicator = require(ReplicatedStorage.Client.Modules.Replicators.TowerReplicator)
	v = TowerReplicator

	local assetFolder = MedicAssets:FindFirstChild(self.Model.Name) or MedicAssets.Default

	self._colorPartEffects = {}

	self._effects = {}
	self._beams = {}
	self._assets = {}
	self._uberChargeEffects = {}

	self._soundDefs = {}

	self._loopPlayers = {}

	self._attachedTowers = {}

	self.assetFolder = assetFolder
	self._currentSelected = nil
	self._healing = false
	self._healingAnimationCoolDown = Cooldown.new()

	local function updateBeamAnimation(p, p2)
		for _, colorPartEffect in self._colorPartEffects do
			TweenService:Create(colorPartEffect, TweenInfo.new(0.35), {
				Color = colorPartEffect:GetAttribute(p == "Ubercharge" and "UberColor" or "NormalColor")
			}):Play()
		end

		if p == "Ubercharge" then
			if self._playOneShot then
				self:_playOneShot("ActivateUbercharge")
			end

			self._uberCharge = true
			self._healing = false
			self._canShoot = false

			if self._fireIntro then
				self._fireIntro:Stop()
				self._fireIntro = nil
			end

			if self._fireLoop then
				self._fireLoop:Stop()
				self._fireLoop = nil
			end

			self._uberIntro = self:_playAnimation("UberIntro", 0)
			self._uberLoop = self:_playAnimation("UberLoop")

			TimescaleUtilities.Delay(0.3, function()
				self._canShoot = true
			end)
		else
			if p2 then
				return
			end

			self._canShoot = false

			if self._uberIntro then
				self._uberIntro:Stop()
				self._uberIntro = nil
			end

			if self._uberLoop then
				self._uberLoop:Stop()
				self._uberLoop = nil
			end

			self:_playAnimation("UberOutro", 0)

			TimescaleUtilities.Delay(2, function()
				self._uberCharge = false
			end)
		end
	end

	self.Replicator:GetStateChangedSignal("BeamSelected"):Connect(function(p)
		updateBeamAnimation(p, false)
	end)
	updateBeamAnimation(self.Replicator:Get("BeamSelected"), true)

	self.Executables = {
		BaseHeal = function()
			if self._playOneShot then
				self:_playOneShot("Cleanse")
			end

			local clone = self.assetFolder.HealEffect:Clone()
			clone.CFrame = self.Model.PrimaryPart.CFrame
			clone.Parent = self.Model.PrimaryPart
			EmitterManager.manualEmit(clone)
			TimescaleUtilities.CleanUp(clone, 3)
		end
	}

	self.OnUpgrade:Connect(function()
		if self:GetLevel() == 5 then
			local decal = self.Model.Upgrades["5"]:FindFirstChildWhichIsA("Decal", true)

			if decal and decal.Name == "Face" and decal.Transparency == 1 then
				decal.Transparency = 0
			end

			EmitterManager.toggle(self.Model.Upgrades["5"], true)
		end
	end)

	self.Maid:Mark(watchValue(UpgradesStore.getState, function(p)
		local v2

		if p.model == self.Model then
			v2 = p.enabled and self.Replicator:Get("OwnerId") == Players.LocalPlayer.UserId
		else
			v2 = false
		end

		local towerByModel = v.getTowerByModel(p.model)

		if v2 then
			self:_enableSelector(towerByModel)
		elseif not towerByModel or towerByModel and towerByModel.Name ~= "Medic" then
			self:_disableSelector()
		end
	end))

	local function getAssetsByPathAndLevel(upgrade, path)
		local assets = {}

		for _, child in assetFolder:GetChildren() do
			local v2 = nil
			local v3

			if path and path > 0 then
				v3 = string.char(96 + path)
			end

			for i = 0, upgrade do
				if v3 and child:FindFirstChild(`{i}{v3}`) then
					v2 = child[`{i}{v3}`]
				elseif child:FindFirstChild((tostring(i))) then
					v2 = child[tostring(i)]
				end
			end

			if v2 then
				assets[child.Name] = v2
			end
		end

		return assets
	end

	local function updateModelAssets()
		local assets = self._assets

		self._assets = getAssetsByPathAndLevel(self.Upgrade, self.Path)

		if assets ~= self._assets then
			if self._fireIntro then
				self._fireIntro:Stop()
				self._fireIntro = nil
			end

			if self._fireLoop then
				self._fireLoop:Stop()
				self._fireLoop = nil
			end

			self._currentSelected = nil

			self._healing = false

			for _, effect in self._effects do
				effect:Destroy()
			end

			self._effects = {}

			for _, beam in self._beams do
				for _, v2 in beam do
					v2:Destroy()
				end
			end

			self._beams = {}

			for k, loopPlayer in self._loopPlayers do
				if loopPlayer then
					EasySound.Destroy(loopPlayer)
				end

				self._loopPlayers[k] = nil
			end
		end
	end

	self.OnUpgrade:Connect(function()
		updateModelAssets()
	end)
	updateModelAssets()

	self.Maid:Mark(self.Replicator:GetStateChangedSignal("TowersSelected"):Connect(function(p)
		self:_handleTowers(p)
	end))

	local v2 = script.Parent.Sounds:FindFirstChild(self.Model.Name) or script.Parent.Sounds.Default

	self._soundDefs = require(v2)

	function self:_playOneShot(p: string)
		local soundDef = self._soundDefs[p]

		if soundDef and not soundDef.looped then
			EasySound.Play({
				id = soundDef.id,
				parent = self.Model.PrimaryPart,
				audioGroup = soundDef.audioGroup,
				volume = soundDef.volume,
				destroyOnEnd = true
			})
		end
	end

	self.Maid:Mark(RunService.Heartbeat:Connect(function(dt)
		self:_updateSounds(dt * GameState.TimeScale)
	end))

	self:Thread(function()
		self:UpdateBeams()
	end)

	self.Maid:Mark(function()
		self:_disableSelector()

		for k, _ in self._attachedTowers do
			self._attachedTowers[k] = nil

			local towerByUID = v.getTowerByUID(k)

			if not towerByUID then
				continue
			end

			local medicShield = towerByUID.Model.PrimaryPart:FindFirstChild("MedicShield")

			if medicShield then
				medicShield:Destroy()
			end

			local uberChargeEffect = self._uberChargeEffects[towerByUID.Model]

			if not uberChargeEffect then
				continue
			end

			uberChargeEffect:Destroy()
			self._uberChargeEffects[towerByUID.Model] = nil
		end

		for k, loopPlayer in self._loopPlayers do
			if loopPlayer then
				EasySound.Destroy(loopPlayer)
			end

			self._loopPlayers[k] = nil
		end
	end)

	for _, part in self.Model:GetDescendants() do
		if part:IsA("BasePart") and part:GetAttribute("UberColor") then
			self._colorPartEffects[part] = part
		end
	end
end

return Animator