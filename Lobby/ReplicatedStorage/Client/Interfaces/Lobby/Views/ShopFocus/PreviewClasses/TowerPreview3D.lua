local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Modules = Shared.Modules
local Packages = ReplicatedStorage.Packages

local Animation = require(Modules.Animation)
local Content = require(ReplicatedStorage.Shared.Modules.Content)
local EasySound = require(Modules.EasySound)
local EmitterManager = require(Modules.EmitterManager)
local PreviewBase = require(script.Parent.PreviewBase)
local Promise = require(Packages.Promise)
local Sift = require(Packages.Sift)
local ItemPresentations = require(Shared.UI.ItemPresentations)
local Upgrades = require(Modules.Upgrades)

local object = setmetatable({}, PreviewBase)
object.__index = object

function object.new(instance, p: string?)
	instance:SetAttribute("Level", 0)

	local name = p or instance.Name
	local child = Content("Tower"):FindFirstChild(name)
	local upgrade = child and child:FindFirstChild("Upgrade")
	local legacyUpgrades

	if upgrade and upgrade:IsA("ModuleScript") then
		legacyUpgrades = require(upgrade)
	end

	local joined = Sift.Dictionary.join(PreviewBase.new(instance), {
		baseModel = instance:Clone(),
		destroyed = false,
		legacyUpgrades = legacyUpgrades,
		name = name,
		path = 1,
		pendingOldModel = nil,
		presentationState = nil,
		previewMusic = nil,
		upgradeLevel = 0,
		preparePresentation = object.preparePresentation,
		prepareUpgradePresentation = object.prepareUpgradePresentation,
		setupAnimations = object.setupAnimations,
		playIdleAnimation = object.playIdleAnimation,
		playPreviewMusic = object.playPreviewMusic,
		playUpgradePresentation = object.playUpgradePresentation,
		stopPreviewMusic = object.stopPreviewMusic,
		Spawn = object.Spawn,
		SetUpgrade = object.SetUpgrade,
		StepPresentation = object.StepPresentation
	})

	joined:preparePresentation()

	return (setmetatable(joined, object))
end

local function resolveBone(objectValue) -- 2 equivalent calls inferred from this helper
	if not (objectValue and objectValue:IsA("ObjectValue")) then
		return nil
	end

	local value = objectValue.Value
	return if value and value:IsA("Bone") then value else nil
end

local function prepareWorkspacePhysics(folder, primaryPart)
	local v = { [primaryPart] = true }

	for _, v2 in primaryPart:GetConnectedParts(true) do
		v[v2] = true
	end

	for _, part in folder:GetDescendants() do
		if not part:IsA("BasePart") then
			continue
		end

		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false

		if not v[part] then
			part.Anchored = true
		end
	end

	primaryPart.Anchored = true
end

function object:preparePresentation()
	local model = self.model
	self.presentationState = nil

	if self.name == "Pursuit" then
		local weapon = model:FindFirstChild("Weapon")
		local heli = weapon and weapon:FindFirstChild("Heli")

		if not heli then
			return
		end

		local part = nil

		if heli:IsA("Folder") then
			part = model:FindFirstChild("RootPart")

			if not (part and part:IsA("BasePart")) then
				part = nil
			end
		elseif heli:IsA("Model") then
			part = heli.PrimaryPart
		elseif heli:IsA("BasePart") then
			part = heli
		end

		if not part then
			return
		end

		local scaleMultiplier = 1
		local basePad

		if model.Name == "Dragon" then
			basePad = model:FindFirstChild("BasePad")
			scaleMultiplier = 0.8
		else
			local upgrades = model:FindFirstChild("Upgrades")
			local _0 = upgrades and upgrades:FindFirstChild("0")
			basePad = _0 and _0:FindFirstChild("BasePad")
		end

		if basePad then
			basePad:Destroy()
		end

		local configuration = heli:FindFirstChild("Configuration")
		local bones = configuration and configuration:FindFirstChild("Bones")

		model.PrimaryPart = part
		local presentationState = {
			kind = "Pursuit",
			elapsed = 0,
			propellerMotor = nil,
			propellerRotation = CFrame.identity,
			rotationOffset = CFrame.Angles(0, 0.3490658503988659, 0),
			scaleMultiplier = scaleMultiplier,
			tailRotorBone = 0,
			topRotorBone = 0
		}

		local tailRotor = bones and bones:FindFirstChild("TailRotor")
		presentationState.tailRotorBone = resolveBone(tailRotor) -- inferred equivalent call
		local topRotor = bones and bones:FindFirstChild("TopRotor")
		presentationState.topRotorBone = resolveBone(topRotor) -- inferred equivalent call
		self.presentationState = presentationState
	elseif self.name == "Ace Pilot" then
		local weapon = model:FindFirstChild("Weapon")
		local weaponMain = weapon and weapon:FindFirstChild("Main")

		if not (weaponMain and weaponMain:IsA("BasePart")) then
			return
		end

		local humanoidRootPart = model:FindFirstChild("HumanoidRootPart")

		if humanoidRootPart then
			humanoidRootPart:Destroy()
		end

		local propeller = weapon:FindFirstChild("Propeller")
		local motor = propeller and propeller:FindFirstChild("Motor")

		model.PrimaryPart = weaponMain

		if not (motor and motor:IsA("Motor6D")) then
			motor = nil
		end

		self.presentationState = {
			kind = "Ace Pilot",
			elapsed = 0,
			propellerMotor = motor,
			propellerRotation = CFrame.identity,
			rotationOffset = CFrame.Angles(0, 3.141592653589793, 0):Inverse() * CFrame.Angles(0, -0.3490658503988659, 3.141592653589793),
			scaleMultiplier = 1,
			tailRotorBone = nil,
			topRotorBone = nil
		}
	end
end

local function getAnimationTarget(model, animations)
	local parent = animations.Parent

	local animationController = parent
		and (parent:FindFirstChild("AnimationController") or parent:FindFirstChildOfClass("Humanoid"))
		or model:FindFirstChild("AnimationController", true)
		or model:FindFirstChildWhichIsA("Humanoid", true)

	if not animationController then
		return nil
	end

	local v = animationController:FindFirstChildOfClass("Animator")

	if not v then
		v = Instance.new("Animator")
		v.Parent = animationController
	end

	return v
end

local function getAnimationKey(animations, animation)
	local v = animation

	while v.Parent and v.Parent ~= animations do
		v = v.Parent
	end

	if v.Parent ~= animations then
		return nil
	end

	if v == animation then
		return animation.Name, "0"
	end

	while animation.Parent and animation.Parent ~= v do
		animation = animation.Parent
	end

	return v.Name, animation.Name
end

function object:setupAnimations()
	return Promise.new(function(callback)
		local animations2 = {}
		local model = self.model
		local animations = model:FindFirstChild("Animations", true)

		if animations then
			local animationTarget = getAnimationTarget(model, animations)

			if animationTarget then
				for _, animation in animations:GetDescendants() do
					if not animation:IsA("Animation") then
						continue
					end

					local animationKey, v = getAnimationKey(animations, animation)

					if not (animationKey and v) then
						continue
					end

					animations2[animationKey] = animations2[animationKey] or {}
					animations2[animationKey][v] = Animation.new({
						Track = animation,
						Target = animationTarget,
						IgnorePriority = true,
						IsPersistent = true,
						Preload = true,
						Entity = self
					})
				end
			end
		end

		self.animations = animations2
		callback()
	end)
end

local function enableContinuousVfx(folder)
	for _, effect in folder:GetDescendants() do
		if effect:GetAttribute("EmitCount") ~= nil then
			continue
		end

		if effect:IsA("ParticleEmitter") then
			effect.Enabled = effect.Rate > 0
		elseif effect:IsA("Beam") or effect:IsA("Trail") then
			effect.Enabled = true
		end
	end
end

local function enableTaggedVfx(folder, attributeName: string)
	for _, effect in folder:GetDescendants() do
		if not (effect:GetAttribute(attributeName) and (effect:IsA("ParticleEmitter") or effect:IsA("Beam") or effect:IsA("Trail"))) then
			continue
		end

		effect.Enabled = true
	end
end

local function disableEffects(folder)
	for _, effect in folder:GetDescendants() do
		if not (effect:IsA("ParticleEmitter") or effect:IsA("Beam") or effect:IsA("Trail")) then
			continue
		end

		effect.Enabled = false
	end
end

local function revealUpgradeFaces(model, name: string, upgradeLevel: number)
	local upgrades = model:FindFirstChild("Upgrades")

	if not upgrades then
		return
	end

	for i = 0, upgradeLevel do
		local folder = upgrades:FindFirstChild((tostring(i)))

		if not folder then
			continue
		end

		for _, descendant in folder:GetDescendants() do
			local v

			if name == "Medic" and i == 5 then
				v = descendant:IsA("Decal") and descendant.Name == "Face"
			else
				v = false
			end

			if not ((descendant:GetAttribute("Face") or v) and (descendant:IsA("BasePart") or descendant:IsA("Decal") or descendant:IsA("Texture"))) then
				continue
			end

			descendant.Transparency = 0
		end
	end
end

local function attachAssassinEffects(model, upgradeLevel: number)
	local upgrades = model:FindFirstChild("Upgrades")

	if not upgrades then
		return
	end

	for i = 0, upgradeLevel do
		local child = upgrades:FindFirstChild((tostring(i)))
		local effects = child and child:FindFirstChild("Effects")

		if not effects then
			continue
		end

		for _, child2 in effects:GetChildren() do
			local parentBone = child2:FindFirstChild("ParentBone")
			local attachment = child2:FindFirstChildOfClass("Attachment")
			local parent

			if parentBone and parentBone:IsA("ObjectValue") then
				parent = parentBone.Value
			end

			if not (attachment and parent) then
				continue
			end

			local child3 = parent:FindFirstChild(attachment.Name, true)

			if child3 then
				child3:Destroy()
			end

			local clone = attachment:Clone()
			clone.Parent = parent
			disableEffects(child2)
		end
	end
end

local function createJesterBomb(instance, childName: string, childName2: string)
	local bombs = instance:FindFirstChild("Bombs")
	local weapon = instance:FindFirstChild("Weapon")
	local gunRig = instance:FindFirstChild("GunRig")
	local model = bombs and bombs:FindFirstChild(childName)
	local part = gunRig and gunRig:FindFirstChild(childName2)

	if not (model and model:IsA("Model") and weapon and part and part:IsA("BasePart")) then
		return nil
	end

	local clone = model:Clone()

	if not clone.PrimaryPart then
		clone:Destroy()
		return nil
	end

	clone.Name = `ShopFocus{childName}{childName2}`
	clone.Parent = weapon
	clone:PivotTo(part.CFrame * CFrame.Angles(0, -1.5707963267948966, 0))

	for _, part2 in clone:GetDescendants() do
		if not part2:IsA("BasePart") then
			continue
		end

		part2.Anchored = false
		part2.Transparency = 0
	end

	local weldConstraint = Instance.new("WeldConstraint")
	weldConstraint.Part0 = clone.PrimaryPart
	weldConstraint.Part1 = part
	weldConstraint.Parent = clone.PrimaryPart
	EmitterManager.toggle(clone, true)

	return clone
end

local function showJesterBombs(model, upgradeLevel: number)
	if upgradeLevel < 4 then
		return
	end

	local weapon = model:FindFirstChild("Weapon")

	if not weapon then
		return
	end

	local fire = weapon:FindFirstChild("Fire")

	if fire then
		fire:Destroy()
	end

	createJesterBomb(model, "Fire", "BombRight")
	createJesterBomb(model, "Fire", "BombLeft")
end

function object:prepareUpgradePresentation()
	local model = self.model

	revealUpgradeFaces(model, self.name, self.upgradeLevel)

	if self.name == "Medic" and self.upgradeLevel >= 5 then
		local upgrades = model:FindFirstChild("Upgrades")
		local _5 = upgrades and upgrades:FindFirstChild("5")

		if _5 then
			EmitterManager.toggle(_5, true)
		end
	end

	if self.name == "Brawler" and model.Name == "Blazing" and self.upgradeLevel >= 5 then
		enableTaggedVfx(model, "EFFECT")
	end

	if self.name == "Assassin" then
		attachAssassinEffects(model, self.upgradeLevel)
	elseif self.name == "Jester" then
		showJesterBombs(model, self.upgradeLevel)
	elseif self.name == "Rocketeer" and model.Name == "Tiderunner" then
		local weapon = model:FindFirstChild("Weapon")
		local weapon2 = weapon and weapon:FindFirstChild("Weapon")

		if weapon2 then
			disableEffects(weapon2)
		end
	elseif self.name == "Commando" then
		for _, light in model:GetDescendants() do
			if light:IsA("Light") then
				light.Enabled = false
			end
		end
	end
end

function object:playUpgradePresentation()
	if self.name ~= "DJ Booth" or self.model.Name ~= "Mako" or not (self.upgradeLevel >= 5) then
		return
	end

	local upgrades = self.model:FindFirstChild("Upgrades")
	local _5 = upgrades and upgrades:FindFirstChild("5")
	local holo = _5 and _5:FindFirstChild("Holo")
	local animationController = holo and holo:FindFirstChild("AnimationController")
	local animation = holo and holo:FindFirstChild("Animation")

	if not (animationController and animation and animation:IsA("Animation")) then
		return
	end

	local target = animationController:FindFirstChildOfClass("Animator")

	if not target then
		target = Instance.new("Animator")
		target.Parent = animationController
	end

	local _5_3 = Animation.new({
		Target = target,
		Track = animation,
		IgnorePriority = true,
		IsPersistent = true,
		Preload = true,
		Entity = self
	})

	self.animations.Hologram = { ["5"] = _5_3 }
	local v = _5_3:Play(0)
	local _5_2 = self.animations.Idle and self.animations.Idle["5"]
	local controller = _5_2 and _5_2.Controller

	if v and controller and controller.Length > 0 and v.Length > 0 then
		v.TimePosition = controller.TimePosition / controller.Length * v.Length
	end
end

function object:playIdleAnimation(p: number)
	local fly = self.animations and (self.name == "Pursuit" and self.animations.Fly or self.animations.Idle)

	if not fly then
		return
	end

	local v = nil
	local v2

	if self.path and self.path > 0 then
		v2 = string.char(96 + self.path)
	end

	for i = 0, p do
		if v2 and fly[`{i}{v2}`] then
			v = fly[`{i}{v2}`]
		elseif fly[tostring(i)] then
			v = fly[tostring(i)]
		end
	end

	if v then
		v:Play()
		return
	end

	local _, v3 = next(fly)

	if v3 then
		v3:Play()
	end
end

function object:playPreviewMusic(parent)
	if self.name ~= "DJ Booth" or self.previewMusic then
		return
	end

	local primaryPart = self.model.PrimaryPart
	local music = primaryPart and primaryPart:FindFirstChild("Music")

	if music and music:IsA("Sound") then
		self.previewMusic = EasySound.Play({
			id = music.SoundId,
			parent = parent,
			name = "ShopFocusDJMusic",
			volume = 0.5,
			looped = true,
			playbackSpeed = music.PlaybackSpeed,
			audioGroup = "DJ",
			timeScaled = false
		})
	end
end

function object:stopPreviewMusic()
	if self.previewMusic then
		EasySound.Destroy(self.previewMusic)
		self.previewMusic = nil
	end
end

function object:Spawn(cframe: CFrame?)
	return Promise.new(function(callback, callback2)
		local lobby = workspace:FindFirstChild("Lobby")
		local shopFocus = lobby and lobby:FindFirstChild("ShopFocus")

		if not shopFocus then
			callback2("'ShopFocus' not found in workspace.Lobby for ShopFocus")
			return false
		end

		local main = shopFocus:FindFirstChild("Main")

		if not main then
			callback2("Spawn part not found in 'ShopFocus' for ShopFocus")
			return false
		end

		local model = self.model
		local primaryPart = model.PrimaryPart

		if not primaryPart then
			callback2("Model has no PrimaryPart for ShopFocus")
			return false
		end

		local heightOffset = model:FindFirstChild("HeightOffset", true)

		if not (heightOffset and heightOffset:IsA("Attachment") or self.presentationState) then
			callback2("PrimaryPart has no HeightOffset for ShopFocus")
			return false
		end

		model:ScaleTo(1.75 * (not self.presentationState and 1 or self.presentationState.scaleMultiplier))

		local v = model:FindFirstChild("FlightPos", true) and 2 or 0

		local v2 = main.Position + Vector3.new(0, main.Size.Y / 2, 0) + Vector3.new(0, v, 0)
		local v3

		if heightOffset and heightOffset:IsA("Attachment") then
			v3 = heightOffset.WorldPosition
		else
			v3 = primaryPart.Position
		end

		local v4 = v2 - v3

		model:PivotTo(model:GetPivot() + v4)
		model.Parent = workspace

		if self.name == "Gatling Gun" then
			local itemPresentations = ItemPresentations("Towers", self.name)

			if itemPresentations and itemPresentations.Init then
				local success, result = pcall(function()
					itemPresentations.Init(model, { Offset = Vector3.new(0, 0, 0) }, false)
				end)

				if not success then
					warn(`Error applying ShopFocus presentation for "{self.name}" "{model.Name}":\n\n{result}`)
				end
			end
		end

		self:prepareUpgradePresentation()
		prepareWorkspacePhysics(model, primaryPart)

		if cframe then
			local pivot = model:GetPivot()
			model:PivotTo(CFrame.new(pivot.Position) * cframe)
		else
			PreviewBase.TurnTowardsCamera(self)

			if self.presentationState then
				model:PivotTo(model:GetPivot() * self.presentationState.rotationOffset)
			end
		end

		self:playPreviewMusic(main)

		callback(model)
	end):andThen(function()
		return self:setupAnimations()
	end):andThen(function()
		if self.destroyed then
			return
		end

		self:playIdleAnimation(self.upgradeLevel)
		self:playUpgradePresentation()
	end)
end

function object.StepPresentation(p, p2: number)
	local presentationState = p.presentationState

	if not presentationState then
		return CFrame.identity
	end

	if presentationState.kind == "Pursuit" then
		local v = p2 * 17.453292519943297

		if presentationState.topRotorBone then
			presentationState.topRotorBone.Transform *= CFrame.Angles(0, v, 0)
		end

		if presentationState.tailRotorBone then
			presentationState.tailRotorBone.Transform *= CFrame.Angles(0, v * 1.5, 0)
		end

		return CFrame.identity
	else
		presentationState.elapsed += p2
		local v = math.sin(presentationState.elapsed * 2) * 0.09
		local v2 = math.cos(presentationState.elapsed * 2) * 0.09

		if presentationState.propellerMotor then
			presentationState.propellerRotation *= CFrame.Angles(0, 0, p2 * 31.41592653589793)
			presentationState.propellerMotor.C1 = presentationState.propellerRotation
		end

		return CFrame.new(v, v2, 0) * CFrame.Angles(v / 4, 0, v2 / 4)
	end
end

function object:SetUpgrade(upgradeLevel: number, path: number?)
	return Promise.new(function(callback, callback2)
		if self.destroyed then
			callback2("Cannot upgrade a destroyed ShopFocus tower preview")
			return
		end

		path = path or self.path or 1

		local model = self.model
		local parent = model.Parent
		local animations = self.animations
		local path2 = self.path
		local presentationState = self.presentationState
		local upgradeLevel2 = self.upgradeLevel
		local rotation = model:GetPivot().Rotation
		local clone = self.baseModel:Clone()
		local v = {
			Name = self.name,
			Path = path,
			Model = clone,
			_jointData = {},
			FireAnim = {
				IsPlaying = true,
				Play = function() end,
				Stop = function() end
			},
			CreateProjectile = function() end,
			CreateVisualizer = function() end
		}

		local success, result = pcall(function()
			clone:SetAttribute("Level", 0)

			for i = 1, upgradeLevel do
				if clone:FindFirstChild("UpgradesModule") then
					Upgrades.upgrade(v, i, "tower")
				elseif self.legacyUpgrades and clone:FindFirstChild("Upgrades") then
					local upgrades = clone:FindFirstChild("Upgrades")
					local v2

					if path and path > 0 then
						v2 = string.char(96 + path)
					end

					local v3

					if v2 then
						v3 = upgrades:FindFirstChild(`{i}{v2}`)
					end

					local v4 = v3 or upgrades:FindFirstChild((tostring(i)))
					local legacyUpgrade = self.legacyUpgrades[i]

					if legacyUpgrade then
						legacyUpgrade(clone, v4, v)
					end
				end
			end

			clone:SetAttribute("Level", upgradeLevel)
		end)

		if success then
			if self.destroyed then
				clone:Destroy()
				callback2("ShopFocus tower preview was destroyed during an upgrade")
			else
				self.pendingOldModel = model
				model.Parent = nil
				self.model = clone
				self.path = path
				self.upgradeLevel = upgradeLevel
				self.animations = {}
				self:preparePresentation()

				self:Spawn(rotation):andThen(function()
					if self.destroyed then
						self.pendingOldModel = nil
						model:Destroy()
						clone:Destroy()
						callback2("ShopFocus tower preview was destroyed during an upgrade")
					else
						self.pendingOldModel = nil
						model:Destroy()
						callback()
					end
				end):catch(function(p)
					clone:Destroy()
					self.pendingOldModel = nil

					if self.destroyed then
						model:Destroy()
					else
						self.model = model
						self.animations = animations
						self.path = path2
						self.presentationState = presentationState
						self.upgradeLevel = upgradeLevel2
						model.Parent = parent
					end

					callback2(p)
				end)
			end
		else
			clone:Destroy()
			callback2(result)
		end
	end)
end

function object:Destroy()
	if self.destroyed then
		return
	end

	self.destroyed = true
	self:stopPreviewMusic()

	if self.pendingOldModel then
		self.pendingOldModel:Destroy()
		self.pendingOldModel = nil
	end

	PreviewBase.Destroy(self)

	self.baseModel:Destroy()
end

return object