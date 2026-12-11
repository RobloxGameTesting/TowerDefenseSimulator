local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local NewTween = require(ReplicatedStorage.Shared.Modules.NewTween)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local part = Instance.new("Part")
part.Size = Vector3.new(1, 1, 1)
part.Anchored = true
part.CanCollide = false
part.CanTouch = false
part.Transparency = 1

local crit = Instance.new("Model")
crit.Name = "Crit"
part.Parent = crit

local random = Random.new()

local Animator = {}

Animator.__index = Animator

local function _getTravelTime(p, position, p2) -- 1 equivalent call inferred from this helper
	return (position - p).Magnitude / p2
end

local function _launchKnife(clone, position, p, travelTime) -- 1 equivalent call inferred from this helper
	NewTween(clone, TweenInfo.new(travelTime, Enum.EasingStyle.Linear, Enum.EasingDirection.In), function(p2)
		local lerped = position:Lerp(p, p2)
		clone.CFrame = CFrame.new(lerped, p)
	end)
end

function Animator:_setupEffectsInBones(p)
	local effects = self.Upgrades[p]:FindFirstChild("Effects")

	if effects then
		for _, child in effects:GetChildren() do
			local parentBone = child:FindFirstChild("ParentBone")

			if not parentBone then
				continue
			end

			local attachment = child:FindFirstChildOfClass("Attachment")
			local child2 = parentBone.Value:FindFirstChild(attachment.Name, true)

			if child2 then
				child2:Destroy()
			end

			local clone = attachment:Clone()
			clone.Parent = parentBone.Value
		end
	end
end

function Animator:_loadAnimations(p: number)
	for _, animation in pairs(self._animations) do
		animation:Stop(0)
	end

	table.clear(self._animations)
	local v = 0

	for i = 1, p do
		if self._animationFolder:WaitForChild("Fire"):FindFirstChild(i) then
			v = i
		end
	end

	for _, child in self._animationFolder:WaitForChild("Fire")[v]:GetChildren() do
		self._animations[child.Name] = Animation.new({
			Target = self._animator,
			Track = child,
			Preload = true,
			IgnorePriority = true,
			IsPersistent = true,
			Speed = 1.8
		})
	end

	local track = self._animationFolder:WaitForChild("Idle")[v]
	self._animations.Idle = Animation.new({
		Target = self._animator,
		Track = track,
		IgnorePriority = true,
		IsPersistent = true
	}):Play(0)
end

function Animator:Initialize()
	self:_setupEffectsInBones(self:GetLevel())

	self._animator = self.Model:WaitForChild("AnimationController"):WaitForChild("Animator")
	self._animationFolder = self.Model:WaitForChild("Animations")

	self._animations = {}
	self:_loadAnimations(self:GetLevel())
	self.Maid:Mark(self.OnUpgrade:Connect(function()
		self:_loadAnimations(self:GetLevel())
	end))

	local hit = self.Model.Effects:WaitForChild("Hit")
	local useRandom = hit:GetAttribute("UseRandom")
	local function getSlashVFX() -- 1 equivalent call inferred from this helper
		if useRandom then
			local children = hit:GetChildren()
			return children[Random.new():NextInteger(1, #children)]
		end

		hit.PrimaryPart.Anchored = true
		return hit
	end

	local v = Animation.new({
		Target = self._animator,
		Track = self._animationFolder:WaitForChild("Throw")[0],
		Preload = true,
		IgnorePriority = true,
		IsPersistent = true,
		Speed = 1.4
	})

	local function hitVFX(instance)
		if not instance then
			return
		end

		local hitSFX = self.Model.Weapon:FindFirstChild("HitSFX", true)

		if hitSFX and hitSFX:IsA("Sound") then
			EasySound.Play({
				id = hitSFX.SoundId,
				parent = hitSFX.Parent,
				audioGroup = "Towers",
				playbackSpeed = hitSFX.PlaybackSpeed,
				destroyOnEnd = true,
				timeScaled = true
			})
		end

		local number = random:NextNumber(-0.5, 0.5)
		local number2 = random:NextNumber(-0.5, 0.5)
		local number3 = random:NextNumber(-0.5, 0.5)
		local number4 = random:NextNumber(-45, 45)

		local v2 = CFrame.new(number, number2, number3) * CFrame.Angles(
			math.rad(number4),
			math.rad(number4),
			(math.rad(number4))
		)

		local clone = getSlashVFX():Clone() -- inferred equivalent call
		clone:ScaleTo(instance.Hitbox.Size.Y / 2)
		clone:PivotTo(instance.PrimaryPart.CFrame * v2)

		EmitterManager.manualEmit(clone)

		clone.Parent = workspace
		Debris:AddItem(clone, 2)
	end

	local function swingVFX(p)
		local sound = self.Model.Weapon:FindFirstChild("Swing" .. p, true)
		local v2 = p < 3 and self.Model.PrimaryPart:FindFirstChild("SwingTrail", true)
			or self.Model.Effects:FindFirstChild(`Slash{self:GetLevel() == 4 and 4 or 2}`)

		if p == 3 and v2 and v2:GetAttribute("UseRandom") then
			local children = v2:GetChildren()
			v2 = children[Random.new():NextInteger(1, #children)]
		end

		if sound and sound:IsA("Sound") then
			EasySound.Play({
				id = sound.SoundId,
				parent = sound.Parent,
				audioGroup = "Towers",
				playbackSpeed = sound.PlaybackSpeed,
				destroyOnEnd = true,
				timeScaled = true
			})
		end

		if p == 3 then
			self._swingAnim.Controller:GetMarkerReachedSignal("Effect"):Once(function()
				EmitterManager.manualEmit(v2)
			end)
		end

		if self._swingThread then
			task.cancel(self._swingThread)
		end

		self._swingAnim.Controller:GetMarkerReachedSignal("Trail"):Once(function()
			EmitterManager.toggle(v2, true)
		end)

		self._swingThread = task.spawn(function()
			TimescaleUtilities.Wait(0.2)
			EmitterManager.toggle(v2, false)
		end)
	end

	self.Executables = {
		Hit = function(items)
			if typeof(items) ~= "table" then
				hitVFX(items)

				return
			end

			for _, item in items do
				hitVFX(item)
			end
		end,
		Attack = function(p)
			if self._swingAnim then
				self._swingAnim:Stop(0)
			end

			self._swingAnim = self._animations["Swing" .. p]
			self._swingAnim:Play(1 / 15)

			swingVFX(p)
		end,
		KnifeFan = function()
			local throw = self.Model.PrimaryPart:FindFirstChild("Throw")

			if throw and throw:IsA("Sound") then
				EasySound.Play({
					id = throw.SoundId,
					parent = self.Model.PrimaryPart,
					audioGroup = "Towers",
					playbackSpeed = throw.PlaybackSpeed,
					destroyOnEnd = true,
					timeScaled = true
				})
			end

			v:Play()

			v.Controller:GetMarkerReachedSignal("Show"):Once(function()
				for i = 1, 3 do
					local findFirstChild = self.Model.Weapon:FindFirstChild(`ThrowingKnife{i}`)
					findFirstChild.Transparency = 0
				end
			end)

			v.Controller:GetMarkerReachedSignal("Throw"):Once(function()
				for i = 1, 3 do
					local findFirstChild = self.Model.Weapon:FindFirstChild(`ThrowingKnife{i}`)
					findFirstChild.Transparency = 1
				end

				for i = -1, 1 do
					local v2 = math.rad(i * 15)
					local cframe = self.Model.PrimaryPart.CFrame
					local v3 = cframe * CFrame.Angles(0, v2, 0)
					local v4 = v3.LookVector * self.Stats.Attributes.KnifeFanRange
					local position = cframe.Position
					local v5 = v3.Position + v4
					local travelTime = _getTravelTime(v5, position, 75) -- inferred equivalent call
					local throwingKnife1 = self.Model.Weapon:FindFirstChild("ThrowingKnife1", true)

					if not throwingKnife1 then
						break
					end

					local clone = throwingKnife1:Clone()
					clone.Transparency = 0
					clone.Parent = workspace.Terrain

					local motor6D = clone:FindFirstChildOfClass("Motor6D", true)
						or clone:FindFirstChildOfClass("RigidConstraint", true)

					if motor6D then
						motor6D:Destroy()
					end

					EmitterManager.toggle(clone, true)
					_launchKnife(clone, position, v5, travelTime) -- inferred equivalent call
					task.defer(function()
						task.wait(travelTime + 1)
						clone:Destroy()
					end)
				end
			end)
		end
	}

	self.OnUpgrade:Connect(function(childName)
		self:_setupEffectsInBones(childName)

		if not self.Model.Upgrades:FindFirstChild(childName) then
			return
		end

		for _, descendant in self.Model.Upgrades[childName]:GetDescendants() do
			if descendant:GetAttribute("Face") then
				descendant.Transparency = 0
			end
		end
	end)
end

return Animator