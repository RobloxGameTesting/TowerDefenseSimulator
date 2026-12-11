local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local Animator = {}
Animator.__index = Animator

local mob = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Effects"):WaitForChild("Mob")

function Animator:Initialize()
	self.Bruh = false
	self.StunConnection = nil

	local umbraProp = workspace:WaitForChild("Map"):WaitForChild("Environment"):FindFirstChild("UmbraProp")

	if umbraProp then
		umbraProp:Destroy()
	end

	self.Executables = {
		ShootBase = function(position, p, duration)
			local v = Animation.new({
				Track = self.Model.Animations.fShoot,
				Target = self.Model.AnimationController
			})

			v:Play()
			self.Model.Head.Draw:Play()

			local arrow = self.Model:WaitForChild("Arrow")
			arrow.Transparency = 0

			local clone = nil

			v.Controller:GetMarkerReachedSignal("Action"):Connect(function(p2)
				if p2 == "Freeze" then
					v.Controller:AdjustSpeed(0)
					self.Model.Head.Warning:Play()

					for _, emitter in pairs(arrow.Effect:GetChildren()) do
						if emitter:IsA("ParticleEmitter") then
							emitter.Enabled = true
						end
					end
				elseif p2 == "Fire" then
					arrow.Transparency = 1

					self.Model.Head.Fire:Play()

					for _, emitter in pairs(arrow.Effect:GetChildren()) do
						if not emitter:IsA("ParticleEmitter") then
							continue
						end

						emitter.Enabled = false
						emitter:Clear()
					end

					clone = arrow:Clone()
					clone.Effect:Destroy()

					for _, attachment in pairs(clone:GetChildren()) do
						if not attachment:IsA("Attachment") then
							attachment:Destroy()
						end
					end

					for _, emitter in pairs(clone.Flame:GetChildren()) do
						if emitter:IsA("ParticleEmitter") then
							emitter.Enabled = true
						end
					end

					clone.Anchored = true
					clone.Parent = workspace.CurrentCamera
					clone.Transparency = 0

					local _ = CFrame.new(clone.Position, position) * CFrame.Angles(1.5707963267948966, 0, 0)
					local cframe = CFrame.new(clone.Position, position) * CFrame.Angles(1.5707963267948966, 0, 0)
					clone.CFrame = cframe

					local v2 = cframe - clone.Position

					TweenService:Create(
						clone,
						TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.In, 0, false, 0),
						{
							CFrame = CFrame.new(position) * v2
						}
					):Play()

					game.Debris:AddItem(clone, duration)
					TimescaleUtilities.Delay(duration, function()
						Shaker:Shake({ 2, 5, 0.25, 0.5 }, 1.25, 0.5)

						EffectsController.Explosion({
							["Position"] = position,
							Radius = 30,
							Color = BrickColor.new("Bright orange"),
							Sound = 560084389,
							Material = Enum.Material.Neon,
							Particles = true,
							Visible = true
						})
					end)
				end
			end)

			self:Delay(p)

			if self.Bruh then
				v:Stop(0.5)

				if clone then
					clone:Destroy()
				end

				for _, emitter in pairs(arrow.Effect:GetChildren()) do
					if emitter:IsA("ParticleEmitter") then
						emitter.Enabled = false
					end
				end
			else
				v.Controller:AdjustSpeed(1)
			end
		end,
		ShootUp = function(p)
			local v = Animation.new({
				Track = self.Model.Animations.uShoot,
				Target = self.Model.AnimationController
			})

			v:Play()

			self.Model.Head.Draw:Play()

			local arrow = self.Model:WaitForChild("Arrow")
			arrow.Transparency = 0

			v.Controller:GetMarkerReachedSignal("Action"):Connect(function(p2)
				if p2 == "Freeze" then
					v.Controller:AdjustSpeed(0)

					for _, emitter in pairs(arrow.Effect:GetChildren()) do
						if emitter:IsA("ParticleEmitter") then
							emitter.Enabled = true
						end
					end
				elseif p2 == "Fire" then
					arrow.Transparency = 1
					self.Model.Head.Fire:Play()

					for _, emitter in pairs(arrow.Effect:GetChildren()) do
						if emitter:IsA("ParticleEmitter") then
							emitter.Enabled = false
						end
					end
				end
			end)

			self:Delay(p)

			if self.Bruh then
				v:Stop(0.5)

				for _, emitter in pairs(arrow.Effect:GetChildren()) do
					if not emitter:IsA("ParticleEmitter") then
						continue
					end

					emitter.Enabled = false
					emitter:Clear()
				end
			else
				v.Controller:AdjustSpeed(1)

				TimescaleUtilities.Delay(1.5, function()
					v:Stop()
				end)
			end
		end,
		Impact = function(position, p, duration)
			local clone = mob:WaitForChild("ArrowRain"):Clone()
			local arrow = clone:WaitForChild("Arrow")
			local spike = clone:WaitForChild("Spike")
			local Warn = clone:WaitForChild("Warn")
			local sonicBoom = clone:WaitForChild("SonicBoom")

			for _, child in pairs(clone:GetChildren()) do
				if not (child.Name == "SonicBoom" or child.Name == "Spike" or child.Name == "Warn") then
					continue
				end

				child.Size = Vector3.new(0, 0, 0)
				child.Transparency = 1
			end

			clone:SetPrimaryPartCFrame(CFrame.new(position) * CFrame.Angles(
				0,
				math.rad((Random.new():NextNumber(0, 360))),
				0
			))

			clone:SetPrimaryPartCFrame(CFrame.new(position) * CFrame.Angles(
				0,
				math.rad((Random.new():NextNumber(0, 360))),
				0
			))

			clone.Parent = workspace.CurrentCamera

			local v = p * 1.75
			spike.CFrame = CFrame.new(position)
			sonicBoom.CFrame = CFrame.new(position) + Vector3.new(0, v / 3, 0)
			sonicBoom.Orientation = Vector3.new(90, -90, 0)

			arrow.CFrame += Vector3.new(0, 200, 0)
			TweenService:Create(
				arrow,
				TweenInfo.new(duration, Enum.EasingStyle.Cubic, Enum.EasingDirection.In, 0, false, 0),
				{ CFrame = CFrame.new(position) }
			):Play()

			Warn.Transparency = 0
			TweenService:Create(
				Warn,
				TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.In, 0, false, 0),
				{
					Size = Vector3.new(p * 2, p * 2, p * 2)
				}
			):Play()

			TimescaleUtilities.Delay(duration, function()
				Warn:Destroy()
			end)

			TimescaleUtilities.Delay(duration, function()
				spike.Transparency = 0
				TweenService:Create(
					spike,
					TweenInfo.new(0.35, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out, 0, false, 0),
					{
						Size = Vector3.new(p * 2, v, p * 2),
						CFrame = spike.CFrame + Vector3.new(0, v / 2, 0),
						Transparency = 1
					}
				):Play()

				sonicBoom.Transparency = 0

				TweenService:Create(
					sonicBoom,
					TweenInfo.new(0.4, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out, 0, false, 0),
					{
						Size = Vector3.new(p * 2.35, p * 2.35, 0.4),
						Transparency = 1
					}
				):Play()

				TweenService:Create(
					arrow,
					TweenInfo.new(6, Enum.EasingStyle.Cubic, Enum.EasingDirection.In, 0, false, 0),
					{ Transparency = 1 }
				):Play()

				arrow.Hit:Play()

				TimescaleUtilities.Delay(duration + 6, function()
					clone:Destroy()
				end)
			end)
		end,
		Stun = function(p)
			self.Bruh = true

			local v = Animation.new({
				Track = self.Model.Animations.Stun,
				Target = self.Model.AnimationController
			})

			v:Play()

			self.Model.Head.Stun:Play()

			self.Model.Head.Sparks.Enabled = true
			self.Model.Head.Stars.Enabled = true

			v.Controller:GetMarkerReachedSignal("Action"):Connect(function(p2)
				if p2 == "Freeze" then
					v.Controller:AdjustSpeed(0)
				end
			end)

			self:Delay(p)

			v:Stop(0.5)
			self.Model.Head.Sparks.Enabled = false
			self.Model.Head.Stars.Enabled = false

			self.Bruh = false
		end,
		Rage = function()
			Animation.new({
				Track = self.Model.Animations.Rage,
				Target = self.Model.AnimationController
			}):Play()

			for _, emitter in pairs(self.Model:GetDescendants()) do
				if emitter.Name == "Rage" and emitter:IsA("ParticleEmitter") then
					emitter.Enabled = true
				end
			end
		end,
		Death = function()
			if game.ReplicatedStorage.State.Health.Current.Value <= 0 then
				print("is below 0")
				return
			end

			local v = Animation.new({
				Track = self.Model.Animations.Stun,
				Target = self.Model.AnimationController
			})

			v:Play()

			v.Controller:GetMarkerReachedSignal("Action"):Connect(function(p)
				if p == "Freeze" then
					v.Controller:AdjustSpeed(0)
				end
			end)

			for _, emitter in pairs(self.Model:GetDescendants()) do
				if emitter.Name == "Glitch" and emitter:IsA("ParticleEmitter") then
					emitter.Enabled = true
				elseif emitter.Name == "Rage" and emitter:IsA("ParticleEmitter") then
					emitter.Enabled = false
				end
			end

			local abyss = workspace:WaitForChild("Map"):WaitForChild("Environment"):FindFirstChild("Abyss")

			if abyss then
				TimescaleUtilities.Delay(8, function()
					abyss.Size = Vector3.new(200, 400, 200)
					abyss.Transparency = 1

					TweenService:Create(
						abyss,
						TweenInfo.new(1, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out, 0, false, 0),
						{ Transparency = 0 }
					):Play()

					self:Delay(1)

					Lighting.Sky:Destroy()
					Lighting.ClockTime = 14

					self:Delay(2)

					TweenService:Create(
						abyss,
						TweenInfo.new(10, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0),
						{ Transparency = 1 }
					):Play()

					for _, part in pairs(self.Model:GetDescendants()) do
						if not part:IsA("BasePart") then
							continue
						end

						part.Anchored = true

						TweenService:Create(
							part,
							TweenInfo.new(10, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0),
							{
								Transparency = 1,
								CFrame = part.CFrame * CFrame.new(
									Random.new():NextNumber(-3, 3),
									Random.new():NextNumber(-3, 3),
									Random.new():NextNumber(-3, 3)
								) * CFrame.Angles(
									math.rad((Random.new():NextNumber(-25, 25))),
									math.rad((Random.new():NextNumber(-25, 25))),
									(math.rad((Random.new():NextNumber(-25, 25))))
								)
							}
						):Play()

						TweenService:Create(
							part,
							TweenInfo.new(10, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0),
							{
								Transparency = 1,
								CFrame = part.CFrame * CFrame.new(
									Random.new():NextNumber(-3, 3),
									Random.new():NextNumber(-3, 3),
									Random.new():NextNumber(-3, 3)
								) * CFrame.Angles(
									math.rad((Random.new():NextNumber(-25, 25))),
									math.rad((Random.new():NextNumber(-25, 25))),
									(math.rad((Random.new():NextNumber(-25, 25))))
								)
							}
						):Play()
					end

					self:Delay(10)

					for _, emitter in pairs(self.Model:GetDescendants()) do
						if emitter.Name == "Glitch" and emitter:IsA("ParticleEmitter") then
							emitter.Enabled = false
						end
					end
				end)
			end
		end
	}
end

return Animator