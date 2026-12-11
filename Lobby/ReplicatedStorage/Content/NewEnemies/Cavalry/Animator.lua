local Animator = {}
Animator.__index = Animator

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local Laser = require(ReplicatedStorage.Client.Modules.Laser)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

function Animator:Initialize()
	function self.Face(p)
		local humanoidRootPart = self.Model.HumanoidRootPart

		return CFrame.new(humanoidRootPart.CFrame.Position, (Vector3.new(p.X, humanoidRootPart.Position.Y, p.Z)))
	end

	self.Executables = {
		Stab = function(pos)
			Animation.new({
				Track = self.Model.Animations.Shoot,
				Target = self.Model.AnimationController
			}):Play()

			local face = self.Face(pos)

			TweenService:Create(
				self.Model.HumanoidRootPart,
				TweenInfo.new(0.25, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0),
				{ CFrame = face }
			):Play()

			self:Delay(0.65)

			local handle = self.Model.Handle

			for _, emitter in pairs(handle.Start:GetChildren()) do
				if not emitter:IsA("ParticleEmitter") then
					continue
				end

				local emitCount = emitter:GetAttribute("EmitCount")

				if emitCount then
					emitter:Emit(emitCount)
				end
			end

			local fireSound = handle.Fire:Clone()
			fireSound.Name = "FireSound"
			fireSound.PlaybackSpeed = Random.new():NextNumber(0.8, 1.2)
			fireSound.Parent = handle
			fireSound:Play()
			game.Debris:AddItem(fireSound, fireSound.TimeLength)

			Laser:Cast({
				["Start"] = handle.Start.WorldPosition,
				Pos = pos,
				Color = BrickColor.new("Cork"),
				Transparency = 0.1,
				Size = 0.1,
				Fade = 90,
				Type = "Bullet",
				Bullet = "Normal"
			})
		end,
		Death = function()
			local v = Animation.new({
				Track = self.Model.Animations.Death,
				Target = self.Model.AnimationController
			})

			v:Play()

			task.defer(function()
				while v.Controller.Length == 0 do
					task.wait()
				end

				self:Delay(v.Controller.Length * 0.9)
				v.Controller:AdjustSpeed(0)
			end)
		end
	}
end

return Animator