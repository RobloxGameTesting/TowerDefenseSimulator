local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local Laser = require(ReplicatedStorage.Client.Modules.Laser)
local SoundPool = require(ReplicatedStorage.Shared.Modules.SoundPool)
local SpringClass = require(ReplicatedStorage.Shared.Modules.Standalone.SpringClass)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local Animator = {}
Animator.__index = Animator

local _ = { ElevationAngle = 75, DepressionAngle = 60, MaxLeft = 180, MaxRight = 180 }

local random = Random.new()

local v = {
	Fallen = function(start, p)
		Laser:Lightning({
			Color = Color3.fromRGB(0, 225, 255),
			Start = start,
			End = p,
			Lifetime = 0.25,
			Offset = random:NextNumber(0.25, 0.5),
			minWidth = 0.06,
			maxWidth = 0.07,
			Bursts = 2
		})
	end,
	Beach = function(p, worldPosition, p2)
		local clone = p2.Model.Bullet:Clone()
		local v = (p - worldPosition).Magnitude * 0.02

		clone.Front.Beam.Enabled = true

		clone.CFrame = CFrame.new(p, worldPosition) * CFrame.Angles(0, 0, 3.141592653589793)
		TweenService:Create(clone.Front, TweenInfo.new(0.01, Enum.EasingStyle.Linear), {
			WorldPosition = worldPosition
		}):Play()
		TimescaleUtilities.Delay(0.01, function()
			TweenService:Create(clone.Back, TweenInfo.new(v, Enum.EasingStyle.Linear), {
				WorldPosition = worldPosition
			}):Play()
		end)

		TimescaleUtilities.CleanUp(clone, v * 2)

		clone.Parent = workspace:FindFirstChild("Trash") or workspace
	end,
	Bunny = function(p, worldPosition, p2)
		local clone = p2.Model.Bullet:Clone()
		local v = (p - worldPosition).Magnitude * 0.02

		EmitterManager.toggle(clone, true)

		clone.CFrame = CFrame.new(p, worldPosition) * CFrame.Angles(0, 0, 3.141592653589793)
		TweenService:Create(clone.Front, TweenInfo.new(0.01, Enum.EasingStyle.Linear), {
			WorldPosition = worldPosition
		}):Play()
		TimescaleUtilities.Delay(0.01, function()
			TweenService:Create(clone.Back, TweenInfo.new(v, Enum.EasingStyle.Linear), {
				WorldPosition = worldPosition
			}):Play()
		end)

		TimescaleUtilities.CleanUp(clone, v * 2)

		clone.Parent = workspace:FindFirstChild("Trash") or workspace
	end
}

function lookAt(state, p, p2, p3, p4)
	local v2 = state.Part0.CFrame * state.C0

	local eulerAnglesYXZ, v3 = CFrame.new(v2.Position, p2):ToEulerAnglesYXZ()

	local cframe = CFrame.fromEulerAnglesYXZ(
		p4 and math.clamp(eulerAnglesYXZ, -1.0471975511965976, 1.3089969389957472) or 0,
		p3 and math.clamp(v3, -3.141592653589793, 3.141592653589793) or 0,
		0
	)

	state.C0 = CFrame.new(p.p) * cframe
end

function Animator:DecayBar()
	if self.FBXModel then
		return
	end

	local head = self.Model:FindFirstChild("Head")

	if not head then
		return
	end

	local decayTime = head:WaitForChild("DecayTime")
	local bar = decayTime:WaitForChild("Progress"):WaitForChild("Bar")

	decayTime.Enabled = true
	TweenService:Create(
		bar,
		TweenInfo.new(self.Stats.Lifespan, Enum.EasingStyle.Linear, Enum.EasingDirection.In, 0, false, 0),
		{ Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(255, 66, 66) }
	):Play()
end

function Animator:Fire(instance)
	local primaryPart = instance.PrimaryPart

	if not primaryPart then
		return
	end

	local torso = instance:FindFirstChild("Torso") or instance:FindFirstChild("Upper Torso")
	local head = instance:FindFirstChild("Head")

	local position = torso and torso.Position or primaryPart.Position
	local v2

	if head then
		v2 = head.Position or position
	else
		v2 = position
	end

	local head2 = self.Model:FindFirstChild("Head")

	local start = head2
		and (head2:FindFirstChild("Start") or self.right and head2:FindFirstChild("Start1") or head2:FindFirstChild("Start2"))

	self.right = not self.right

	if self.torsoMotor then
		lookAt(self.torsoMotor, self.torsoOrigin, position, true, false)
	end

	if self.neckMotor then
		lookAt(self.neckMotor, self.neckOrigin, v2, false, true)
	end

	if not self.ogPosition and self.FBXModel then
		self.ogPosition = self.Model.NeckBone.Value.WorldPosition
	end

	if self.FBXModel then
		self.Model.NeckBone.Value.WorldCFrame = CFrame.lookAt(self.ogPosition, v2)
		self.animations.Fire["0"]:Play(0)
	end

	if self._fireSoundPool then
		self._fireSoundPool:play()
	end

	if not start then
		self:Delay(self.Cooldown)
		return
	end

	EmitterManager.manualEmit(start)

	if v[self.Model.Name] then
		v[self.Model.Name](start.WorldPosition, position, self)
	else
		self:Bullet({ ["Start"] = start.WorldPosition, End = position, Spread = 50, Speed = 140 })
	end

	self:Delay(self.Cooldown)
end

function Animator:BuildEffects(enabled)
	if self.FBXModel then
		return
	end

	local primaryPart = self.Model.PrimaryPart

	primaryPart.DustEmitter.Enabled = enabled
	primaryPart.SparkEmitter.Enabled = enabled
end

function Animator:BuildUp()
	if self.FBXModel then
		task.defer(function()
			EmitterManager.manualEmit(self.Model.Build)
		end)
		return
	end

	local primaryPart = self.Model.PrimaryPart
	local build = primaryPart:FindFirstChild("Build")

	if build and build:IsA("Sound") then
		EasySound.Play({
			id = build.SoundId,
			parent = primaryPart,
			volume = build.Volume,
			destroyOnEnd = true,
			audioGroup = "Towers"
		})
	end

	self:BuildEffects(true)
end

function Animator:Initialize()
	self.Replicator:Set("DisplayName", "Sentry")

	if script.Parent.CustomLogicAnimator:FindFirstChild(self.Model.Name) then
		self.CustomLogicAnimator = require(script.Parent.CustomLogicAnimator:FindFirstChild(self.Model.Name))
		self.CustomLogicAnimator:Initialize(self)
	else
		local fire = self.Model.Head:FindFirstChild("Fire")

		if fire and fire:IsA("Sound") then
			self._fireSoundPool = SoundPool.new({
				id = fire.SoundId,
				parent = self.Model.Head,
				volume = fire.Volume,
				audioGroup = "Towers"
			})

			self.Maid:Mark(self._fireSoundPool)
		end

		if self.FBXModel then
			self.animations = {}

			for _, child in self.Model.Animations:GetChildren() do
				if not self.animations[child.Name] then
					self.animations[child.Name] = {}
				end

				for _, child2 in child:GetChildren() do
					self.animations[child.Name][child2.Name] = Animation.new({
						Track = child2,
						Target = self.Model:WaitForChild("AnimationController"):WaitForChild("Animator"),
						IgnorePriority = true
					})
				end
			end
		else
			self.neckMotor = self.Model.Torso:WaitForChild("Neck")
			self.neckOrigin = self.neckMotor.C0

			self.torsoMotor = self.Model.PrimaryPart:WaitForChild("Torso")
			self.torsoOrigin = self.torsoMotor.C0
		end

		local v2 = SpringClass.new(0, 0.5, 20)
		local v3 = SpringClass.new(0, 0.5, 15)
		local v4 = 0
		local v5 = 0
		local v6 = 0
		local barrel, c1, torso, c1_2

		if self.FBXModel then
			barrel = nil
			c1 = nil
			torso = nil
			c1_2 = nil
		else
			barrel = self.Model.Head.Barrel
			c1 = barrel.C1

			torso = self.Model.PrimaryPart.Torso
			c1_2 = torso.C1
		end

		function self.OnStepFunction(p)
			if self.FBXModel then
				return
			end

			if v4 > 0 then
				v4 -= p

				if v4 <= 0 then
					v3.p = -0.3
				end
			end

			local p2 = v2.p

			if math.abs(p2) > 0.001 or math.abs(v5) > 0.001 then
				local v7 = math.abs(p2) <= 0.001 and 0 or p2

				if math.abs(v7 - v5) > 0.001 then
					barrel.C1 = c1 * CFrame.new(0, 0, v7)
					v5 = v7
				end
			end

			local p3 = v3.p

			if math.abs(p3) > 0.001 or math.abs(v6) > 0.001 then
				local v7 = math.abs(p3) <= 0.001 and 0 or p3

				if math.abs(v7 - v6) > 0.001 then
					torso.C1 = c1_2 * CFrame.new(0, 0, v7)
					v6 = v7
				end
			end
		end

		self.Executables = {
			Shield = function(p)
				local shield = self.Model:WaitForChild("Shield")
				local mesh = shield:FindFirstChild("Mesh")
				local decal = shield:FindFirstChild("Decal")
				local effect = shield:FindFirstChild("Effect")
				local vfx = shield:FindFirstChild("VFX")

				if not p then
					local pop = shield:FindFirstChild("Pop")

					if pop and pop:IsA("Sound") then
						EasySound.Play({
							id = pop.SoundId,
							parent = shield,
							volume = pop.Volume,
							destroyOnEnd = true,
							audioGroup = "Towers"
						})
					end

					if effect then
						for _, emitter in pairs(effect:GetChildren()) do
							if not emitter:IsA("ParticleEmitter") then
								continue
							end

							local emitCount = emitter:GetAttribute("EmitCount")

							if emitCount then
								emitter:Emit(emitCount)
							end
						end
					end
				end

				if vfx then
					EmitterManager.toggle(vfx, p == true)
				end

				if mesh then
					local scale = mesh and mesh.Scale

					TweenService:Create(
						mesh,
						TweenInfo.new(1.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0, false, 0),
						{
							Scale = p and scale or Vector3.new(0, 0, 0)
						}
					):Play()
				end

				TweenService:Create(
					decal or shield,
					TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.In, 0, false, 0),
					{
						Transparency = p and 0.8 or 1
					}
				):Play()
			end
		}

		local shield = self.Model:WaitForChild("Shield")
		local mesh = shield:FindFirstChild("Mesh")
		local decal = shield:FindFirstChild("Decal")

		if decal then
			decal.Transparency = 1
		else
			shield.Transparency = 1
		end

		if mesh then
			mesh.Scale = Vector3.new(0, 0, 0)
		end

		self:BuildUp()
		self:Delay(self.Stats.Attributes.SendTime)

		if self.Maid then
			self:BuildEffects(false)
			self:DecayBar()

			self:Thread(function()
				local target = self:FindTarget()

				if target and self.Dead == false then
					v2.p = -0.6
					v4 = 0.05

					self:Fire(target)
				end
			end)
		end
	end
end

return Animator