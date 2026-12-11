local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animator = {}
Animator.__index = Animator

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)

local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

function Animator:Initialize()
	self.Executables = {
		Death = function(duration: number)
			local v = Animation.new({
				Track = self.Model.Animations.Death,
				Target = self.Model.AnimationController
			})

			v:Play()

			task.defer(function()
				while v.Controller.Length == 0 do
					self:Delay(0.01)
				end

				self:Delay(v.Controller.Length * 0.95)
				v:AdjustSpeed(0)

				local torso = self.Model:FindFirstChild("Torso")

				if torso then
					EmitterManager.Emit("DemonExplosion", torso.CFrame, 3)
				end

				self.Model:BreakJoints()
				local tweenInfo = TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0)

				for _, part in pairs(self.Model:GetChildren()) do
					if not (part:IsA("MeshPart") and part.Transparency < 1) then
						continue
					end

					part.Anchored = true
					part.TextureID = ""
					part.Color = Color3.new(25 / 255, 2 / 255, 14 / 255)

					part.Material = Enum.Material.Basalt

					local cframe = CFrame.Angles(
						Random.new():NextNumber(0, 6.283185307179586),
						Random.new():NextNumber(0, 6.283185307179586),
						Random.new():NextNumber(0, 6.283185307179586)
					)

					local cframe2 = CFrame.new(
						Random.new():NextNumber(-1, 1),
						Random.new():NextNumber(-1, 1),
						Random.new():NextNumber(-1, 1)
					)

					TweenService:Create(part, tweenInfo, {
						CFrame = part.CFrame * cframe * cframe2,
						Transparency = 1
					}):Play()
				end

				Shaker:Shake({ 1.5, 20, 0.1, 1 }, 0.2, 0.5)
			end)
		end
	}
end

return Animator