local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	function self.Face(p)
		local humanoidRootPart = self.Model.HumanoidRootPart
		return CFrame.new(humanoidRootPart.CFrame.Position, (Vector3.new(p.X, humanoidRootPart.Position.Y, p.Z)))
	end

	self.Executables = {
		Swing = function(p, p2)
			Animation.new({
				Track = self.Model.Animations.Slash,
				Target = self.Model.AnimationController
			}):Play()

			local face = self.Face(p)
			TweenService:Create(
				self.Model.HumanoidRootPart,
				TweenInfo.new(p2 * 0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.In, 0, false, 0),
				{ CFrame = face }
			):Play()

			self:Delay(p2)
			self.Model.Head.Swing:Play()
		end,
		Summon = function(p)
			Animation.new({
				Track = self.Model.Animations.Summon,
				Target = self.Model.AnimationController
			}):Play()

			self:Delay(p)

			for _, emitter in pairs(self.Model.HumanoidRootPart.SpawnEffect:GetChildren()) do
				if not emitter:IsA("ParticleEmitter") then
					continue
				end

				local emitCount = emitter:GetAttribute("EmitCount")

				if emitCount then
					emitter:Emit(emitCount)
				end
			end
		end,
		Hit = function(items)
			for _, position in pairs(items) do
				EmitterManager.Emit("HitFX", CFrame.new(position), 1.5)
				task.wait(0.05)
			end
		end,
		Death = function(duration: number)
			local v = Animation.new({
				Track = self.Model.Animations.Death,
				Target = self.Model.AnimationController
			})

			v:Play()

			task.defer(function()
				while v.Controller.Length == 0 do
					task.wait()
				end

				self:Delay(v.Controller.Length * 0.95)
				v.Controller:AdjustSpeed(0)

				self.Model:BreakJoints()

				local tweenInfo = TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0)

				for _, part in pairs(self.Model:GetChildren()) do
					if not (part:IsA("MeshPart") and part.Transparency < 1) then
						continue
					end

					part.Anchored = true
					part.TextureID = ""
					part.Color = Color3.new(25 / 255, 2 / 255, 14 / 255)

					part.Color = Color3.new(25 / 255, 2 / 255, 14 / 255)

					part.Material = Enum.Material.Basalt

					local cframe = CFrame.Angles(
						Random.new():NextNumber(0, 6.283185307179586),
						Random.new():NextNumber(0, 6.283185307179586),
						Random.new():NextNumber(0, 6.283185307179586)
					)

					local cframe2 = CFrame.new(
						Random.new():NextNumber(-2, 2),
						Random.new():NextNumber(-2, 2),
						Random.new():NextNumber(-2, 2)
					)

					TweenService:Create(part, tweenInfo, {
						CFrame = part.CFrame * cframe * cframe2,
						Transparency = 1
					}):Play()
				end
			end)
		end
	}
end

return Animator