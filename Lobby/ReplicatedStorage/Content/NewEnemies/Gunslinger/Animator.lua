local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Laser = require(ReplicatedStorage.Client.Modules.Laser)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local Animator = {}
Animator.__index = Animator

local GunSlinger = ReplicatedStorage.Assets.Effects.Mob:WaitForChild("GunSlinger")

function Animator:Initialize()
	self.Shooting = false

	local v = Animation.new({
		Track = self.Model.Animations.RevolverIntro,
		Target = self.Model.AnimationController
	})

	local v2 = Animation.new({
		Track = self.Model.Animations.MinigunIntro,
		Target = self.Model.AnimationController
	})

	local v3 = Animation.new({
		Track = self.Model.Animations.MinigunLoop,
		Target = self.Model.AnimationController
	})

	function self.Face(p)
		local humanoidRootPart = self.Model.HumanoidRootPart

		return CFrame.new(humanoidRootPart.CFrame.Position, (Vector3.new(p.X, humanoidRootPart.Position.Y, p.Z)))
	end

	function self.IgnoreList()
		local characters = {
			self.Model,
			workspace.Map.Boundaries,
			workspace.Towers,
			workspace.ClientUnits,
			workspace.CurrentCamera,
			workspace.Replicate
		}

		for _, child in pairs(game.Players:GetChildren()) do
			table.insert(characters, child.Character)
		end

		return characters
	end

	function self.EnabledRageEffect(enabled)
		for _, emitter in pairs(self.Model:GetDescendants()) do
			if emitter.Name == "Rage" and emitter:IsA("ParticleEmitter") then
				emitter.Enabled = enabled
			end
		end
	end

	self.Executables = {
		Barrage = function(shooting, p)
			self.Shooting = shooting

			if shooting and p then
				self.StartFireTime = os.clock() + p
			end

			local handle3 = self.Model:WaitForChild("Handle3")
			local barrel = self.Model:WaitForChild("Barrel")

			if shooting then
				v2:Play()
				handle3.Open:Play()

				local connection = nil

				local _, _ = pcall(function()
					connection = v2.Controller:GetMarkerReachedSignal("Event"):Connect(function(p2)
						if p2 == "Freeze" then
							v2.Controller:AdjustSpeed(0)
						elseif p2 == "Appear" then
							handle3.Transparency = 0
							barrel.Transparency = 0
						elseif p2 == "Hide" then
							handle3.Transparency = 1
							barrel.Transparency = 1
						end
					end)
				end)

				self:Delay(p)
				v3:Play()
				handle3.Fire:Play()

				v2.Controller.Stopped:Wait()
				connection:Disconnect()
			else
				v3:Stop()
				v2.Controller:AdjustSpeed(1)
				handle3.Fire:Stop()
			end
		end,
		BeamPosition = function(items)
			local handle3 = self.Model.Handle3

			for _, emitter in pairs(handle3.Start:GetChildren()) do
				if not emitter:IsA("ParticleEmitter") then
					continue
				end

				local emitCount = emitter:GetAttribute("EmitCount")

				if emitCount then
					emitter:Emit(emitCount)
				end
			end

			for _, item in pairs(items) do
				Laser:Cast({
					["Start"] = handle3.Start.WorldPosition,
					Pos = item,
					Color = BrickColor.new("Cork").Color,
					Transparency = 0.1,
					Size = 0.04,
					Fade = 90,
					Type = "Bullet",
					Bullet = "Normal"
				})
			end
		end,
		Rage = function(p)
			Animation.new({
				Track = self.Model.Animations.Rage,
				Target = self.Model.AnimationController
			}):Play()

			task.defer(function()
				local clone = GunSlinger:WaitForChild("Sandstorm"):Clone()
				clone.Parent = workspace.CurrentCamera

				TimescaleUtilities.Delay(p + 5, function()
					clone:Destroy()
				end)

				self:Delay(p)

				for _, emitter in pairs(clone:GetChildren()) do
					if emitter:IsA("ParticleEmitter") then
						emitter.Enabled = false
					end
				end
			end)
		end,
		Shoot = function(position, duration, duration2, _)
			local handle = self.Model:WaitForChild("Handle")

			local face = self.Face(position)

			TweenService:Create(
				self.Model.HumanoidRootPart,
				TweenInfo.new(duration2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0),
				{ CFrame = face }
			):Play()

			local clone = GunSlinger:WaitForChild("Bullet"):Clone()
			local v4 = CFrame.new(handle.Start.WorldPosition, position) - handle.Start.WorldPosition
			local cframe = CFrame.new(position) * v4

			clone.CFrame = CFrame.new(handle.Start.WorldPosition, position)
			clone.Parent = workspace.CurrentCamera

			TweenService:Create(
				clone,
				TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0),
				{ CFrame = cframe }
			):Play()

			Animation.new({
				Track = self.Model.Animations.RevolverFire,
				Target = self.Model.AnimationController
			}):Play()

			local fireSound = handle.Fire:Clone()
			fireSound.Name = "FireSound"
			fireSound.PlaybackSpeed = Random.new():NextNumber(0.8, 1.2) * GameState.TimeScale
			fireSound.Parent = handle
			fireSound:Play()
			game.Debris:AddItem(fireSound, fireSound.TimeLength)

			for _, emitter in pairs(handle.Start:GetChildren()) do
				if not emitter:IsA("ParticleEmitter") then
					continue
				end

				local emitCount = emitter:GetAttribute("EmitCount")

				if emitCount then
					emitter:Emit(emitCount)
				end
			end

			TimescaleUtilities.Delay(duration * 2, function()
				clone:Destroy()
			end)

			coroutine.wrap(function(object)
				object:Delay(duration)

				clone.Transparency = 1

				for _, emitter in pairs(clone.Effect:GetChildren()) do
					if emitter:IsA("ParticleEmitter") then
						emitter.Enabled = false
					end
				end

				local clone2 = GunSlinger:WaitForChild("BulletDirt"):Clone()
				clone2.CFrame = cframe * CFrame.Angles(0, 3.141592653589793, 0)
				clone2.Parent = workspace.CurrentCamera

				for _, emitter in pairs(clone2.Effect:GetChildren()) do
					if not emitter:IsA("ParticleEmitter") then
						continue
					end

					local emitCount = emitter:GetAttribute("EmitCount")

					if emitCount then
						emitter:Emit(emitCount)
					end
				end

				for _, emitter in pairs(clone2.Effect:GetChildren()) do
					if not emitter:IsA("ParticleEmitter") then
						continue
					end

					local emitCount = emitter:GetAttribute("EmitCount")

					if emitCount then
						emitter:Emit(emitCount)
					end
				end

				TimescaleUtilities.Delay(4, function()
					clone2:Destroy()
				end)
			end)(self)
		end,
		Revolver = function(p)
			if not p then
				v.Controller:AdjustSpeed(1)

				return
			end

			v:Play()

			local connection = nil

			local _, _ = pcall(function()
				connection = v.Controller:GetMarkerReachedSignal("Freeze"):Connect(function(_)
					v.Controller:AdjustSpeed(0)
				end)

				v.Controller.Stopped:Wait()
				connection:Disconnect()
			end)
		end,
		BulletRain = function(duration, p, p2, items)
			local handle2 = self.Model:WaitForChild("Handle2")

			Animation.new({
				Track = self.Model.Animations.SkyShoot,
				Target = self.Model.AnimationController
			}):Play()

			local fireSound = handle2.Fire:Clone()
			fireSound.Name = "FireSound"
			fireSound.PlaybackSpeed = Random.new():NextNumber(0.8, 1.2)
			fireSound.Parent = handle2
			fireSound:Play()
			game.Debris:AddItem(fireSound, fireSound.TimeLength)

			for _, emitter in pairs(handle2.Start:GetChildren()) do
				if not emitter:IsA("ParticleEmitter") then
					continue
				end

				local emitCount = emitter:GetAttribute("EmitCount")

				if emitCount then
					emitter:Emit(emitCount)
				end
			end

			self:Delay(p)

			local clone = GunSlinger:WaitForChild("Bullet"):Clone()
			clone.CFrame = CFrame.new(
				handle2.Start.WorldPosition,
				handle2.Start.WorldPosition + Vector3.new(0, 80 * duration, 0)
			)

			clone.Parent = workspace.CurrentCamera
			TweenService:Create(
				clone,
				TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0),
				{
					CFrame = clone.CFrame + Vector3.new(0, 80 * duration, 0)
				}
			):Play()

			TimescaleUtilities.Delay(duration, function()
				clone:Destroy()
			end)

			for _, item in pairs(items) do
				local v4 = item[1]
				local v5 = item[2]

				local clone2 = GunSlinger:WaitForChild("BulletRain"):Clone()
				clone2:SetPrimaryPartCFrame(CFrame.new(v4))

				local bullet = clone2:WaitForChild("Bullet")
				local Warn = clone2:WaitForChild("Warn")

				local cframe = bullet.CFrame
				bullet.CFrame += Vector3.new(0, 80 * (duration * v5), 0)

				local v6 = duration * v5

				clone2.Parent = workspace.CurrentCamera

				Warn.Size = Vector3.new(0, 0, 0)
				Warn.Transparency = 0
				TweenService:Create(
					Warn,
					TweenInfo.new(v6, Enum.EasingStyle.Linear, Enum.EasingDirection.In, 0, false, 0),
					{
						Size = Vector3.new(p2 * 2, p2 * 2, p2 * 2)
					}
				):Play()

				TweenService:Create(
					bullet,
					TweenInfo.new(v6, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0),
					{ CFrame = cframe }
				):Play()

				TimescaleUtilities.Delay(v6, function()
					Warn.Transparency = 1
					bullet.Transparency = 1
					bullet.Hit:Play()

					for _, emitter in pairs(bullet.Effect:GetChildren()) do
						if emitter:IsA("ParticleEmitter") then
							emitter.Enabled = false
						end
					end

					for _, emitter in pairs(Warn.Effect:GetChildren()) do
						if not emitter:IsA("ParticleEmitter") then
							continue
						end

						local emitCount = emitter:GetAttribute("EmitCount")

						if emitCount then
							emitter:Emit(emitCount)
						end
					end

					game.Debris:AddItem(clone2, 4)
				end)
			end
		end,
		Death = function()
			local v4 = Animation.new({
				Track = self.Model.Animations.Death,
				Target = self.Model.AnimationController
			})

			v4:Play()
			task.defer(function()
				while v4.Controller.Length == 0 do
					self:Delay(0.01)
				end

				self:Delay(v4.Controller.Length * 0.9)
				v4.Controller:AdjustSpeed(0)
			end)

			local deathEffects = self.Model.HumanoidRootPart:WaitForChild("DeathEffects")

			local clones = {}

			for _, childName in pairs({
				"Waist",
				"Torso",
				"Head",
				"Left Hand",
				"Right Hand",
				"Left Leg",
				"Right Leg"
			}) do
				local child = self.Model:FindFirstChild(childName)

				if not child then
					continue
				end

				for _, child2 in pairs(deathEffects:GetChildren()) do
					local clone = child2:Clone()
					clone.Parent = child
					clone.Enabled = true
					table.insert(clones, clone)
				end
			end

			self:Delay(6)

			for _, part in pairs(self.Model:GetDescendants()) do
				if not part:IsA("MeshPart") then
					continue
				end

				part.TextureID = ""
				part.Color = Color3.new(0.313725, 0.313725, 0.313725)

				TweenService:Create(
					part,
					TweenInfo.new(2, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0),
					{
						Color = Color3.new(0.0862745, 0.0862745, 0.0862745)
					}
				):Play()
			end

			self:Delay(2)

			for _, v5 in pairs(clones) do
				v5.Enabled = false
			end
		end
	}

	function self.OnStepFunction(p)
		if self.Shooting then
			local humanoidRootPart = self.Model.HumanoidRootPart
			local position = humanoidRootPart.Position

			local v4 = math.cos(os.clock() - self.StartFireTime) * 0.15
			local v5 = math.sin(os.clock() - self.StartFireTime) * 0.15

			local cframe = CFrame.new(position, position + Vector3.new(v4, 0, v5))

			humanoidRootPart.CFrame = humanoidRootPart.CFrame:Lerp(cframe, p * 5)
		end
	end
end

return Animator