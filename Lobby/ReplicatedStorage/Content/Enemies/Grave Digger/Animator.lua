local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animator = {}
Animator.__index = Animator

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

function Animator:Initialize()
	local v = {
		self.Model.HumanoidRootPart.MobSpawn1,
		self.Model.HumanoidRootPart.MobSpawn2,
		self.Model.HumanoidRootPart.MobSpawn3,
		self.Model.HumanoidRootPart.MobSpawn4,
		self.Model.HumanoidRootPart.MobSpawn5,
		self.Model.HumanoidRootPart.MobSpawn6
	}

	self.Executables = {
		SpawnTroops = function(_, _)
			Animation.new({
				Track = self.Model.Animations.Dig,
				Target = self.Model.AnimationController
			}):Play()
			self:Delay(0.75)
			self.Model.Head.Dig:Play()

			for _, v2 in pairs(v) do
				v2.Dirt:Emit(10)
			end
		end,
		Death = function()
			Animation.new({
				Track = self.Model.Animations.Died,
				Target = self.Model.AnimationController
			}):Play()
			self.Model.Head.Dead:Play()
		end,
		Stomp = function(duration, p)
			local clone = ReplicatedStorage.Assets.Effects.Mob.SonicBoom:Clone()
			clone.CFrame = CFrame.new(self.Model.HumanoidRootPart.Node.WorldPosition)
			clone.Orientation = Vector3.new(90, -90, 0)
			self.Model.Head.Scream:Play()

			Animation.new({
				Track = self.Model.Animations.Stomp,
				Target = self.Model.AnimationController
			}):Play()
			self:Delay(0.8)
			self.Model.Head.Stomp:Play()
			clone.Parent = workspace.CurrentCamera
			local vector3 = Vector3.new(p * duration, p * duration, 0.1)
			TweenService:Create(
				clone,
				TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0),
				{ Size = vector3, Transparency = 1 }
			):Play()
			TimescaleUtilities.Delay(duration, function()
				clone:Destroy()
			end)

			Shaker:Shake({ 2, 5, 0.25, 0.5 }, 1.25, 0.5)
		end
	}
end

return Animator