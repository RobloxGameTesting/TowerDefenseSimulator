local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local Conserver = ReplicatedStorage.Assets.Effects.Mob.Conserver
local Animator = {}

Animator.__index = Animator

function Animator:Initialize()
	self._animations = {}

	self._animationFunctions = {}

	local animator = self.Model.AnimationController.Animator

	for _, child in self.Model.Animations:GetChildren() do
		self._animations[child.Name] = Animation.new({
			Track = child,
			Target = animator,
			IgnorePriority = true,
			IsPersistent = true,
			Preload = true
		})
	end

	self.Maid:Mark(task.spawn(function()
		while self:IsAlive() do
			self.Model.HumanoidRootPart[`Conserver Noise {math.random(1, 5)}`]:Play()
			task.wait(math.random(10, 20))
		end
	end))

	self.Executables = {
		PlaySound = function(childName)
			if self.Model.HumanoidRootPart:FindFirstChild(childName) then
				self.Model.HumanoidRootPart[childName]:Play()
			end
		end,
		ScreamEffect = function()
			for _, child in self.Model.Head.Scream:GetChildren() do
				child.Enabled = true
				TimescaleUtilities.Delay(1, function()
					child.Enabled = false
				end)
			end
		end,
		Spirit = function(p, p2, position)
			local v = CFrame.new()

			local clone = ReplicatedStorage.Assets.Effects.Mob.Drakobloxxer.Projectile:Clone()
			clone.Parent = workspace
			clone:PivotTo(CFrame.new(Vector3.new(), position))

			local renderSteppedConnection = nil
			local total = 0
			local RunService = game:GetService("RunService")
			renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
				total += dt / p

				if clone and clone.Parent and not (total >= 1) then
					local cframe = CFrame.new(math.noise(total) * 25, math.noise(total * 2) * 12, 0)

					local lerped = p2:Lerp(position, total)

					local v2 = CFrame.new(lerped) * cframe

					local v3 = (v.Position - v2.Position).Unit * 2

					clone:PivotTo(CFrame.new(v2.Position, v2.Position - v3))

					v = v2
				else
					if clone and clone.Parent then
						EmitterManager.Emit("EnemyPurpleImpact", CFrame.new(position), 2.5)

						clone:Destroy()
					end

					renderSteppedConnection:Disconnect()
				end
			end)
		end,
		Thorn = function(_, duration, position, position2, p)
			position -= Vector3.new(0, 1.25, 0)
			position2 -= Vector3.new(0, 1.25, 0)

			local clone = Conserver.VineProjectile:Clone()
			clone.Parent = workspace
			clone:PivotTo(CFrame.new(position2, position))

			clone.Part.Position = position

			TweenService:Create(
				clone.Part,
				TweenInfo.new(duration, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
				{ Position = position2 }
			):Play()

			TimescaleUtilities.CleanUp(clone, duration + 1)

			TimescaleUtilities.Delay(1, function()
				for _, effect in clone:GetDescendants() do
					if effect:IsA("ParticleEmitter") or effect:IsA("Beam") then
						effect.Enabled = false
					end
				end
			end)

			for i = 0, 100, 10 do
				local lerped = position:Lerp(position2, i / 100)

				local lerped2 = Color3.fromRGB(255, 0, 221):Lerp(Color3.fromRGB(0, 0, 0), i / 100)

				local v = {
					radius = 4,
					cframe = CFrame.new(lerped, lerped + p),
					growthTime = 0.25,
					baseColor = lerped2,
					thornsColor = lerped2,
					brightness = (1 - i / 100) * 5,
					material = Enum.Material.Neon
				}

				local folder, v2 = EffectsController.CreateVines(v)

				TimescaleUtilities.Delay(0.5, function()
					for _, part in folder:GetDescendants() do
						if part:IsA("BasePart") then
							TweenService:Create(
								part,
								TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
								{ Transparency = 1 }
							):Play()
						end
					end

					v2(0.25)
					TimescaleUtilities.Wait(0.25)
					folder:Destroy()
				end)

				self:Delay(0.075)
			end
		end,
		HealthGain = function()
			for _, effect in self.Model.HumanoidRootPart.BossHeal:GetDescendants() do
				if not (effect:IsA("Beam") or effect:IsA("ParticleEmitter")) then
					continue
				end

				effect.Enabled = true
				TimescaleUtilities.Delay(3, function()
					effect.Enabled = false
				end)
			end
		end,
		Death = function()
			for _, sound in self.Model.HumanoidRootPart:GetChildren() do
				if sound:IsA("Sound") then
					sound:Stop()
				end
			end

			for _, animation in self._animations do
				animation:Stop()
			end

			self._animations.Death:Play()
		end,
		Face = function(value, p)
			local cframe = CFrame.new(
				self.Model.HumanoidRootPart.Position,
				(Vector3.new(p.X, self.Model.HumanoidRootPart.Position.Y, p.Z))
			)

			TweenService:Create(
				self.Model.HumanoidRootPart,
				TweenInfo.new(value or 1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
				{ CFrame = cframe }
			):Play()
		end,
		Animation = function(p)
			if self._animationFunctions[p] then
				self._animationFunctions[p]()
			else
				self._animations[p]:Play()
			end
		end
	}
end

return Animator