local ContentProvider = game:GetService("ContentProvider")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AreaIndicatorStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.AreaIndicatorStore)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local NPCReplicator = require(ReplicatedStorage.Client.Modules.Replicators.NPCReplicator)
local module = require("@self/Sounds")
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local UpgradesStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.UpgradesStore)

local Animator = {}
Animator.__index = Animator

local random = Random.new()

local v = { 84415102435962, 103397705071315, 74590509036111, 134554240135825 }

local v2 = {
	Eyecatcher = {
		{ id = 120516940903121, brightness = 10 },
		{ id = 127734723840046, brightness = 10 },
		{ id = 83027980975079, brightness = 10 },
		{ id = 129345402659876, brightness = 10 }
	},
	["Surfs Up"] = {
		{ id = 86983101196570, brightness = 2 },
		{ id = 103968180857774, brightness = 10 },
		{ id = 92853328536113, brightness = 1 }
	},
	Dragon = {
		{ id = 91071044784519, brightness = 4 },
		{ id = 83377221596550, brightness = 4 },
		{ id = 73702448915053, brightness = 4 },
		{ id = 85582550531367, brightness = 4 }
	}
}

local function normalizeBeamVFXList(items)
	local beamVFXList = {}

	for _, item in items do
		if type(item) == "number" then
			table.insert(beamVFXList, { id = item, brightness = 4 })
		elseif type(item) == "table" and type(item.id) == "number" then
			table.insert(beamVFXList, {
				id = item.id,
				brightness = item.brightness or 4
			})
		end
	end

	return beamVFXList
end

local function getBeamVFXForSkin(name: string) -- 1 equivalent call inferred from this helper
	local v3 = v2[name]

	if v3 and #v3 > 0 then
		local beamVFXList = normalizeBeamVFXList(v3)

		if #beamVFXList > 0 then
			return beamVFXList
		end
	end

	return normalizeBeamVFXList(v)
end

local function findRangedAttackByLevel(vfx, upgrade: number, cachedRangedAttackLevel: number?)
	local rangedAttack = vfx:FindFirstChild("RangedAttack")

	if cachedRangedAttackLevel and cachedRangedAttackLevel <= upgrade then
		local objectValue = vfx:FindFirstChild(`RangedAttack{cachedRangedAttackLevel}`)

		if objectValue and objectValue:IsA("ObjectValue") and objectValue.Value then
			return objectValue, cachedRangedAttackLevel
		end
	end

	for i = upgrade, 0, -1 do
		local objectValue = vfx:FindFirstChild(`RangedAttack{i}`)

		if objectValue and objectValue:IsA("ObjectValue") and objectValue.Value then
			return objectValue, i
		end
	end

	if rangedAttack and rangedAttack:IsA("ObjectValue") and rangedAttack.Value then
		return rangedAttack, nil
	end

	return nil, nil
end

local function getAssetBeams(vfx)
	local beams = vfx:FindFirstChild("Beams")

	if not (beams and beams:IsA("Folder")) then
		return nil
	end

	local beams2 = {}

	for _, beam in beams:GetChildren() do
		if beam:IsA("Beam") then
			table.insert(beams2, beam)
		end
	end

	return if #beams2 > 0 then beams2 else nil
end

local function createAssetBeamVFX(value, primaryPart, assetBeams)
	local attachment = Instance.new("Attachment")
	attachment.Parent = workspace
	attachment.WorldCFrame = value.WorldCFrame

	local clone = table.clone(assetBeams)
	random:Shuffle(clone)

	for k, v3 in clone do
		local clone2 = v3:Clone()
		clone2.Attachment0 = value
		clone2.Attachment1 = attachment
		clone2.Enabled = k == 1
		clone2.Parent = value
		clone[k] = clone2
	end

	clone[1].Destroying:Once(function()
		attachment:Destroy()
	end)

	TweenService:Create(attachment, TweenInfo.new(1 / 12), { WorldCFrame = primaryPart.CFrame }):Play()

	return clone
end

local function createBeamVFX(value, primaryPart, customBeamColors, beamVFXEntries)
	local attachment = Instance.new("Attachment")
	attachment.Parent = workspace
	attachment.WorldCFrame = value.WorldCFrame

	local clone = table.clone(beamVFXEntries or normalizeBeamVFXList(v))
	random:Shuffle(clone)

	local v3 = {
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 102, 102)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 102, 102))
	}

	if customBeamColors and #customBeamColors:GetChildren() == 2 then
		local color0 = customBeamColors:FindFirstChild("Color0")
		local color1 = customBeamColors:FindFirstChild("Color1")
		v3 = color0
			and color0:IsA("Color3Value")
			and color1
			and color1:IsA("Color3Value")
			and { ColorSequenceKeypoint.new(0, color0.Value), ColorSequenceKeypoint.new(1, color1.Value) }
			or v3
	end

	local swirlies = Instance.new("Beam")
	swirlies.Name = "Swirlies"
	swirlies.Brightness = clone[1].brightness or 4
	swirlies.Color = ColorSequence.new(v3)
	swirlies.FaceCamera = true
	swirlies.Texture = `rbxassetid://{clone[1].id}`
	swirlies.TextureSpeed = 0
	swirlies.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0) })

	swirlies.Attachment0 = value
	swirlies.Attachment1 = attachment
	swirlies.ZOffset = -0.01

	swirlies.Parent = value
	swirlies.Destroying:Once(function()
		attachment:Destroy()
	end)

	TweenService:Create(attachment, TweenInfo.new(1 / 12), { WorldCFrame = primaryPart.CFrame }):Play()

	table.remove(clone, 1)
	return swirlies, clone
end

function Animator:_playAnimation(p: string, value)
	return (self:Animate(p, nil, { value or 0.1 }))
end

function Animator:_playSound(id: number)
	EasySound.Play({
		id = id,
		parent = self.Model.PrimaryPart,
		volume = 0.5,
		playbackSpeed = random:NextNumber(0.9, 1.1),
		audioGroup = "Towers",
		destroyOnEnd = true
	})
end

function Animator:Initialize()
	local name = self.Model.Name
	local v3 = module[name] or module.Default
	self._beamVFXEntries = getBeamVFXForSkin(name) -- inferred equivalent call
	task.spawn(function()
		local v4 = {}

		for _, beamVFXEntry in self._beamVFXEntries do
			local decal = Instance.new("Decal")
			decal.Texture = `rbxassetid://{beamVFXEntry.id}`
			table.insert(v4, decal)
		end

		local vfx = self.Model:FindFirstChild("VFX")
		local v5

		if vfx then
			v5 = getAssetBeams(vfx)
		end

		if v5 then
			for _, v6 in v5 do
				table.insert(v4, v6)
			end
		end

		ContentProvider:PreloadAsync(v4)
	end)

	self.OnUpgrade:Connect(function(p)
		if p ~= 5 then
			return
		end

		local vfx = self.Model:FindFirstChild("VFX")

		if not vfx then
			return
		end

		local swordTrail = vfx:FindFirstChild("SwordTrail")

		if swordTrail and swordTrail.Value then
			EmitterManager.toggle(swordTrail.Value, true)
		end
	end)

	self.Executables = {
		Face = function(vector3: Vector3)
			self:_faceTarget(vector3, 0.2)
		end,
		AreaIndicator = function(desiredAngle: number, radius: number, lifeTime: number)
			if UpgradesStore.getState().model ~= self.Model then
				return
			end

			local guid = HttpService:GenerateGUID(false)
			AreaIndicatorStore.create(guid, {
				type = "normal",
				radius = radius,
				initialAngle = 0,
				desiredAngle = desiredAngle,
				color3 = Color3.fromRGB(255, 255, 255),
				cframe = CFrame.new(-self.Model.PrimaryPart.HeightOffset.Position),
				tweenInfo = TweenInfo.new(0.25),
				lifeTime = lifeTime,
				basePart = self.Model.PrimaryPart
			})

			self:Wait(lifeTime * 2)
			AreaIndicatorStore.remove(guid)
		end,
		SwitchMode = function()
			self._serverCombo = nil
			self._playingCombo = nil
			self._currentMode = "ranged"

			if not (self._adsTrack and self._adsTrack.IsPlaying) then
				local adsTrack = self:_playAnimation("ADSIdle")
				adsTrack.Looped = true
				self._adsTrack = adsTrack
			end

			if self._currentTrack and self._currentTrack ~= self._adsTrack and self._currentTrack.IsPlaying then
				self._currentTrack:Stop()
			end

			local switchToRanged = self.Model:FindFirstChild("SwitchToRanged", true)

			if not switchToRanged then
				return
			end

			EmitterManager.manualEmit(switchToRanged)
		end,
		FireRanged = function()
			if not (self._adsTrack and self._adsTrack.IsPlaying) and self._currentMode == "ranged" then
				local adsTrack = self:_playAnimation("ADSIdle")
				adsTrack.Looped = true
				self._adsTrack = adsTrack
			end

			local v4 = v3.beamShoot

			if self.Upgrade == 5 then
				v4 = v3.maxBeamShoot
			end

			local v5 = self.Target and self.Target.Value and NPCReplicator.GetNPCFromFolder(self.Target.Value)

			if v5 then
				local primaryPart = v5.Model.PrimaryPart

				local vfx = self.Model:FindFirstChild("VFX")

				if not vfx then
					return
				end

				local rangedHit = vfx:FindFirstChild("RangedHit")

				if rangedHit then
					local clone = rangedHit:Clone()
					clone.Parent = workspace:FindFirstChild("Trash")
					clone.WorldCFrame = primaryPart.CFrame
					EmitterManager.manualEmit(clone)

					self:Delay(2, function()
						clone:Destroy()
					end)
				end

				local rangedAttackByLevel, cachedRangedAttackLevel = findRangedAttackByLevel(
					vfx,
					self.Upgrade or 0,
					self._cachedRangedAttackLevel
				)

				self._cachedRangedAttackLevel = cachedRangedAttackLevel

				if rangedAttackByLevel and rangedAttackByLevel.Value then
					local customBeamColors = vfx:FindFirstChild("CustomBeamColors")
					local assetBeams = getAssetBeams(vfx)

					EmitterManager.manualEmit(rangedAttackByLevel.Value)

					if assetBeams then
						local assetBeamVFX = createAssetBeamVFX(rangedAttackByLevel.Value, primaryPart, assetBeams)

						self:Delay(1 / 15, function()
							for i = 2, #assetBeamVFX do
								assetBeamVFX[i - 1].Enabled = false
								self:Wait(1 / 60)
								assetBeamVFX[i].Enabled = true
								self:Wait(1 / 60)
							end

							TweenService:Create(assetBeamVFX[#assetBeamVFX], TweenInfo.new(1 / 12), {
								Width0 = 0.5,
								Width1 = 0.5
							}):Play()

							self:Wait(1 / 12)

							for _, v6 in assetBeamVFX do
								v6:Destroy()
							end
						end)
					else
						local beamVFX, v6 = createBeamVFX(
							rangedAttackByLevel.Value,
							primaryPart,
							customBeamColors,
							self._beamVFXEntries
						)

						self:Delay(1 / 15, function()
							for i = 1, #v6 do
								beamVFX.Transparency = NumberSequence.new(1)
								self:Wait(1 / 60)
								beamVFX.Transparency = NumberSequence.new({
									NumberSequenceKeypoint.new(0, 0),
									NumberSequenceKeypoint.new(1, 0)
								})

								beamVFX.Texture = `rbxassetid://{v6[i].id}`
								beamVFX.Brightness = v6[i].brightness or 4

								self:Wait(1 / 60)
							end

							TweenService:Create(beamVFX, TweenInfo.new(1 / 12), {
								Width0 = 0.5,
								Width1 = 0.5
							}):Play()

							self:Wait(1 / 12)
							beamVFX:Destroy()
						end)
					end
				end
			end

			self:_playSound(v4)
			self:_playAnimation("Fire").Stopped:Once(function()
				if self._currentMode == "ranged" and self._adsTrack and not self._adsTrack.IsPlaying then
					self._adsTrack:Play()
				end
			end)
		end,
		RangedOutro = function()
			if self._currentMode ~= "ranged" then
				return
			end

			self._currentMode = "melee"

			if self._adsTrack and self._adsTrack.IsPlaying then
				self._adsTrack:Stop()
			end

			self:_playAnimation("FireOutro").Stopped:Once(function()
				if self._currentMode ~= "ranged" then
					self._adsTrack = nil
				end
			end)
		end,
		SwingCombo = function(serverCombo: number)
			if self._currentMode == "ranged" then
				return
			end

			self._serverCombo = serverCombo

			local function startTrack(playingCombo: number, _: boolean)
				self._playingCombo = playingCombo
				self._pendingCombo = nil

				local v4 = v3.meleeComboSwings[playingCombo] or v3.meleeComboSwings[1]

				if self.Upgrade == 5 then
					v4 = v3.maxMeleeComboSwings[playingCombo] or v3.maxMeleeComboSwings[1]
				end

				self:_playSound(v4)
				self:_playAnimation(`Swing{playingCombo}`).Stopped:Once(function()
					if self._playingCombo == 3 then
						self._playingCombo = nil
						self._currentTrack = nil
					end
				end)
			end

			startTrack(serverCombo, false)

			if self.Upgrade == 5 then
				self:Delay(self.Stats.MeleeWindup or self.Stats.Attributes.MeleeWindup or 0, function()
					if self.Model and self.Model.PrimaryPart then
						EmitterManager.manualEmit(self.Model.PrimaryPart:FindFirstChild(`Attack{serverCombo}`))
					end
				end)
			end
		end
	}
end

function Animator:_faceTarget(vector3: Vector3, duration: number)
	local primaryPart = self.Model.PrimaryPart

	local cframe = CFrame.new(primaryPart.CFrame.Position, (Vector3.new(vector3.X, primaryPart.Position.Y, vector3.Z)))

	TweenService:Create(primaryPart, TweenInfo.new(duration), { CFrame = cframe }):Play()

	return cframe
end

return Animator