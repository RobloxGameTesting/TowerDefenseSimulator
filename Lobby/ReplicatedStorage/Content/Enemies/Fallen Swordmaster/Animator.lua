local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Projectile = require(ReplicatedStorage.Shared.Modules.Projectile)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	function self.Face(p)
		local humanoidRootPart = self.Model.HumanoidRootPart

		humanoidRootPart.CFrame = CFrame.new(
			humanoidRootPart.CFrame.Position,
			(Vector3.new(p.X, humanoidRootPart.Position.Y, p.Z))
		)
	end
	self.Executables = {
		Immune = function(enabled)
			self.Model.HumanoidRootPart.Immune.Enabled = enabled
		end,
		Sword = function(transparency)
			self.Model.Weapon1.Sword.Transparency = transparency
			self.Model.Weapon1.Glow.Transparency = transparency
		end,
		Face = function(p)
			self.Face(p)
		end,
		Spin = function()
			Animation.new({
				Track = self.Model.Animations.Combo,
				Target = self.Model.AnimationController
			}):Play()
			self:Delay(0.17)
			self.Model.Head.Slash:Play()
			self:Delay(0.34)
			self.Model.Head.Slash:Play()
			self:Delay(0.57)
			self.Model.Head.SwordLunge:Play()
		end,
		Death = function()
			Animation.new({
				Track = self.Model.Animations.Died,
				Target = self.Model.AnimationController
			}):Play()
			self.Model.Head.Dead:Play()
		end,
		Rage = function()
			Animation.new({
				Track = self.Model.Animations.Rage,
				Target = self.Model.AnimationController
			}):Play()
			self.Model.Head.Scream:Play()
			self.Model.Head.Eye1.Transparency = 0
			self.Model.Head.Eye2.Transparency = 0
		end,
		SpikeAttack = function()
			Animation.new({
				Track = self.Model.Animations.Spikes,
				Target = self.Model.AnimationController
			}):Play()
		end,
		Spike = function(data)
			local clone = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Effects"):WaitForChild("Mob").EvilSpike:Clone()
			clone.CFrame = data.Start
			clone.Parent = workspace.CurrentCamera

			local vector3 = Vector3.new(data.Width, data.Length, data.Width)
			local cframe = data.Start * CFrame.new(0, data.Length / 2, 0)

			TweenService:Create(
				clone,
				TweenInfo.new(data.TotalTime, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out, 0, false, 0),
				{ Size = vector3 }
			):Play()
			TweenService:Create(
				clone,
				TweenInfo.new(data.TotalTime, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out, 0, false, 0),
				{ CFrame = cframe }
			):Play()
			task.wait(data.TotalTime + math.random(75, 200) / 100)
			TweenService:Create(
				clone,
				TweenInfo.new(2, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0),
				{ Transparency = 1 }
			):Play()
			game.Debris:AddItem(clone, 2)
		end,
		Knife = function(p, _)
			self.Model.Dagger.Transparency = 0
			Animation.new({
				Track = self.Model.Animations.Throw,
				Target = self.Model.AnimationController
			}):Play()

			self:Delay(0.33)
			self.Model.Dagger.Transparency = 1
			p.Start = self.Model.Dagger.CFrame
			local calcDuration = Projectile:CalcDuration(p)
			Projectile:Throw(p)
			Create("Sound", {
				SoundId = self.Model.Head.Slash.SoundId,
				PlayOnRemove = true,
				Parent = self.Model.Dagger
			}):Destroy()
			self:Delay(calcDuration)
			local clone = self.Model.HumanoidRootPart.Effects:Clone()
			clone.Parent = workspace.Terrain
			clone.CFrame = CFrame.new(p.End)
			clone.Impact:Emit(1)
			clone.Stomp:Play()

			TimescaleUtilities.Delay(2, function()
				clone:Destroy()
			end)
		end
	}
end

return Animator