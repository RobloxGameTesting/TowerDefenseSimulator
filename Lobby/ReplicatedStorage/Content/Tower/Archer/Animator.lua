local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local Cooldown = require(ReplicatedStorage.Client.Modules.Cooldown)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local NewTween = require(ReplicatedStorage.Shared.Modules.NewTween)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local function _findAnimation(animations, childName, value)
	local instance = animations:FindFirstChild(childName)

	if not instance then
		return nil
	end

	local v = instance:IsA("Animation") and instance
	local v2 = instance:IsA("Folder") and instance

	if v then
		return v
	end

	if not v2 then
		return nil
	end

	local instance2 = v2:FindFirstChild((tostring(value or 0)))

	if not instance2 then
		return nil
	end

	local v3 = instance2:IsA("Animation") and instance2
	local v4 = instance2:IsA("Folder") and instance2

	if v3 then
		return v3
	end

	if v4 then
		return v4:FindFirstChildOfClass("Animation")
	end

	return nil
end

local function _getTravelTime(p, p2, p3) -- 2 equivalent calls inferred from this helper
	return (p2 - p).Magnitude / p3
end

local function _getSound(sound)
	if sound:IsA("Sound") then
		return sound
	end

	local children = not sound:IsA("Sound") and sound:GetChildren()
	local sound2 = children[math.random(1, #children)]
	return if sound2:IsA("Sound") then sound2 else nil
end

local Animator = {}
Animator.__index = Animator

function Animator:PlayHitEffect(position)
	local effects = self.Model:FindFirstChild("Effects")
	local v = self.ArrowType == "Explosive"
	local v2

	if self.ArrowType == "Normal" then
		v2 = effects:FindFirstChild(`Hit{self.ArrowType}{self.Upgrade}`)
			or effects:FindFirstChild(`Hit{self.ArrowType}0`)
	end

	if self.ArrowType == "Flame" or self.ArrowType == "Shock" or v then
		v2 = effects:FindFirstChild(`Hit{self.ArrowType}`)
	end

	local clone

	if v then
		clone = v2:FindFirstChild("explosion"):Clone()
		clone:ScaleTo(self.Stats.Attributes.ExplosiveRadius * 2)
		clone:PivotTo(CFrame.new(position))
	else
		clone = v2:FindFirstChild("root"):Clone()
		clone.Position = position
	end

	clone.Parent = workspace.Terrain

	local sound = _getSound(clone:FindFirstChild("HitSound", true))

	if sound then
		EasySound.Play({
			id = sound.SoundId,
			parent = clone,
			audioGroup = "Towers",
			playbackSpeed = sound.PlaybackSpeed or 1,
			destroyOnEnd = true,
			timeScaled = true
		})
	end

	EmitterManager.manualEmit(clone)

	task.defer(function()
		TimescaleUtilities.Wait(2)
		clone:Destroy()
	end)
end

function Animator:LaunchArrows(instance, list)
	if not instance then
		return
	end

	local position = instance.Position
	local clone = instance:Clone()
	local motor6D = clone:FindFirstChildOfClass("Motor6D")

	if motor6D then
		motor6D:Destroy()
	end

	clone.Parent = workspace.Terrain
	self:SetArrowParticle(true, clone)

	local function _launchArrow(clone2, p, p2, travelTime) -- 2 equivalent calls inferred from this helper
		NewTween(clone2, TweenInfo.new(travelTime, Enum.EasingStyle.Linear, Enum.EasingDirection.In), function(p3)
			local lerped = p:Lerp(p2, p3)
			clone2.CFrame = CFrame.new(lerped, p2)
		end)
	end

	task.defer(function()
		if #list > 1 then
			for k, item in list do
				local v = k == 1
				local v2 = k == #list
				local item2 = list[k - 1]
				local v3

				if v then
					v3 = position or item2
				else
					v3 = item2
				end

				local v4

				if v2 then
					v4 = (CFrame.new(item2, item) * CFrame.new(0, 0, -self.Stats.Range)).Position or item
				else
					v4 = item
				end

				local travelTime = _getTravelTime(v4, v3, 100) -- inferred equivalent call
				_launchArrow(clone, v3, v4, travelTime) -- inferred equivalent call
				TimescaleUtilities.Wait(travelTime)
				self:PlayHitEffect(item)
			end
		else
			local item = list[1]

			if not item then
				return
			end

			local v = CFrame.new(position, item) * CFrame.new(0, 0, -self.Stats.Range).Position
			local travelTime = _getTravelTime(v, position, 100) -- inferred equivalent call
			_launchArrow(clone, position, v, travelTime) -- inferred equivalent call
			TimescaleUtilities.Wait(travelTime)

			self:PlayHitEffect(item)
		end

		TimescaleUtilities.Wait(1)
		clone:Destroy()
	end)
end

function Animator:SetArrowParticle(p, p2)
	local effects = self.Model:FindFirstChild("Effects")
	local parent = p2 or self.Model.Weapon:FindFirstChild("Arrow")

	local function _cleanup()
		for _, child in parent:GetChildren() do
			if child:IsA("ParticleEmitter") or child:IsA("Attachment") then
				child:Destroy()
			end
		end
	end

	local function _setEffect(p3) -- 1 equivalent call inferred from this helper
		for _, child in p3.root:GetChildren() do
			local clone = child:Clone()
			clone.Parent = parent
		end
	end

	if effects and parent then
		_cleanup()

		if not p then
			return
		end

		local upgrade = self.Upgrade or 0
		local v = effects:FindFirstChild(self.ArrowType)
			or effects:FindFirstChild((tostring(upgrade)))
			or effects:FindFirstChild("0")

		if v then
			_setEffect(v) -- inferred equivalent call
		end

		EmitterManager.toggle(parent, p)
	end
end

function Animator:Initialize()
	local _ = self.FBXModel == nil

	self.ArrowType = "Normal"
	self.Aiming = false
	self.ChargedDebounce = nil
	self._cachedArrowTemplate = nil

	local v = Animation.new({
		Track = _findAnimation(self.Model.Animations, "Fire", 0),
		Target = self.Model.AnimationController
	})

	local function getArrow()
		local weapon = self.Model:FindFirstChild("Weapon")
		local arrow = weapon and weapon:FindFirstChild("Arrow", true)

		if arrow and arrow:IsA("BasePart") then
			self._cachedArrowTemplate = arrow:Clone()
			return arrow
		end

		if not (self._cachedArrowTemplate and self._cachedArrowTemplate:IsA("BasePart")) then
			return nil
		end

		local clone = self._cachedArrowTemplate:Clone()
		local arrowStart = self.Model.PrimaryPart:FindFirstChild("ArrowStart", true)

		if arrowStart and arrowStart:IsA("BasePart") then
			clone.CFrame = arrowStart.CFrame
			return clone
		end

		clone.CFrame = self.Model.PrimaryPart.CFrame

		return clone
	end

	local function Fire(p)
		local arrow = self.Model.Weapon:FindFirstChild("Arrow")
		local onFire = self.Model.PrimaryPart:FindFirstChild("OnFire", true)
		local sound = _getSound(self.Model.PrimaryPart:FindFirstChild("Fire"))
		local flag = false

		local function launchProjectile() -- 2 equivalent calls inferred from this helper
			if flag then
				return
			end

			flag = true
			self:LaunchArrows(getArrow(), p)
		end

		self.Aiming = false

		local cooldown = self.Cooldown
		local v2 = v.Controller.Length / cooldown

		v.Controller:AdjustSpeed(v2 * GameState.TimeScale)

		v.Controller:GetMarkerReachedSignal("Show"):Once(function()
			if arrow then
				arrow.Transparency = 0
			end
		end)

		v.Controller:GetMarkerReachedSignal("Hide"):Once(function()
			if arrow then
				arrow.Transparency = 1
			end
		end)

		v.Controller:GetMarkerReachedSignal("Fire"):Once(function()
			launchProjectile() -- inferred equivalent call

			if onFire then
				EmitterManager.manualEmit(onFire)
			end

			if sound then
				EasySound.Play({
					id = sound.SoundId,
					parent = self.Model.PrimaryPart,
					audioGroup = "Towers",
					playbackSpeed = sound.PlaybackSpeed or 1,
					destroyOnEnd = true,
					timeScaled = true
				})
			end
		end)

		TimescaleUtilities.Delay(0.2, function()
			launchProjectile() -- inferred equivalent call
		end)
	end

	local function AimToggle(p, target)
		if p then
			local primaryPart = target and target.PrimaryPart

			if primaryPart then
				if self.Aiming == false and not (v.Controller and v.Controller.IsPlaying) then
					self.Aiming = true
					v:Play()

					local cooldown = self.Cooldown
					local v2 = v.Controller.Length / cooldown

					v.Controller:AdjustSpeed(v2 * GameState.TimeScale)

					task.defer(function()
						v.Controller:GetMarkerReachedSignal("Aiming"):Once(function()
							if self.Aiming then
								v.Controller:AdjustSpeed(0)
							end
						end)
					end)
				end

				self.ChargedDebounce = Cooldown.new(self.Cooldown + 0.5)
				self:Face(primaryPart.Position)
			end
		elseif self.Aiming == true then
			if self.ChargedDebounce and self.ChargedDebounce:isActive() then
				return
			end

			self.Aiming = false
			v.Controller:AdjustSpeed(-1)
		end
	end

	self.OnUpgrade:Connect(function(p)
		if self.Model.Name == "Spooky" then
			local v2 = p - 1
			self.Upgrades[v2]:ClearAllChildren()
		end

		local effects = self.Upgrades[p]:FindFirstChild("Effects")

		if effects then
			for _, child in effects:GetChildren() do
				local parentBone = child:FindFirstChild("ParentBone")

				if not parentBone then
					continue
				end

				local clone = child:Clone()
				clone.Parent = parentBone.Value
			end
		end

		local v2, timePosition, v3

		if v.Controller then
			v2 = v.Controller.IsPlaying
			timePosition = v.Controller.TimePosition
			v3 = v.Controller.Speed
		else
			v2 = false
			timePosition = 0
			v3 = 1
		end

		local animation = _findAnimation(self.Model.Animations, "Fire", p)

		if animation then
			v:Stop(0)
			v = nil

			v = Animation.new({ Track = animation, Target = self.Model.AnimationController })

			if v2 then
				v:Play()
				v.Controller.TimePosition = timePosition
				v.Controller:AdjustSpeed(v3)
			end
		end
	end)

	self:Thread(function()
		local target = self:FindTarget()

		AimToggle(target ~= nil, target)
	end)

	self.Executables = {
		Projectile = function(p)
			Fire(p)
		end,
		UpdateArrow = function(value)
			self.ArrowType = value or "Normal"
		end
	}
end

return Animator