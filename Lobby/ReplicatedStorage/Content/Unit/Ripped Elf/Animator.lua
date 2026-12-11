local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local Elf = ReplicatedStorage.Assets.Effects.Mob:WaitForChild("Elf")

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local animations = self.Model:WaitForChild("Animations")

	local animationController = self.Model:WaitForChild("AnimationController")

	local v = Animation.new({
		Track = animations.Walk,
		Speed = animations.Walk:GetAttribute("Speed"),
		Target = animationController,
		IsPersistent = true,
		Properties = { Priority = Enum.AnimationPriority.Core }
	})

	self.snowballModel = Elf.Snowball
	local child = self.FBXModel and Elf:FindFirstChild(self.Model.Name)

	if child then
		self.snowballModel = child
	end

	function self.DoWalk()
		v:Play()
	end

	self.DoWalk()

	local size = self.Model.Snowball.Size

	self.Executables = {
		Roll = function(p)
			local snowball = self.Model.Snowball
			Animation.new({
				Track = animations.Throw,
				Target = animationController,
				Properties = { Priority = Enum.AnimationPriority.Action }
			}):Play()

			self:Face(p, TweenInfo.new(0.3))

			snowball.Size = Vector3.new(0.2, 0.2, 0.2)
			snowball.Transparency = 0
			snowball.Size = Vector3.new(0.2, 0.2, 0.2)
			snowball.Transparency = 0

			TweenService:Create(
				snowball,
				TweenInfo.new(0.75, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0),
				{ Size = size }
			):Play()
		end,
		Death = function()
			Animation.new({
				Track = animations.Death,
				Target = animationController,
				Properties = { Priority = Enum.AnimationPriority.Action4, Looped = false }
			}):Play()

			local snowball = self.Model:FindFirstChild("Snowball")

			if snowball then
				snowball.Transparency = 1
			end
		end,
		Shoot = function(data)
			local goal = data.goal
			local gravity = data.gravity
			local dtMultiplier = data.dtMultiplier
			local velocity = data.velocity

			local snowball = self.Model.Snowball
			snowball.Transparency = 1

			local clone = self.snowballModel:Clone()
			clone.Parent = workspace:FindFirstChild("Trash")

			local position = snowball.Position

			ItemDrop.Drop(position, goal, clone, dtMultiplier, gravity, velocity, function(p, p2, p3)
				local v2 = CFrame.lookAt(p2, p3) * CFrame.Angles(1.5707963267948966, p, 0)
				return v2 - v2.Position
			end):andThen(function()
				clone:Destroy()
				EmitterManager.Emit("SnowExplosion", CFrame.new(goal))
				Shaker:Shake({ 1.3, 20.5, 0.1, 1 }, 0.3, 0.2)
			end)

			task.delay(0, function()
				clone.Trail.Enabled = true
			end)
		end,
		Face = function(p)
			self:Face(p, TweenInfo.new(0.3))
		end
	}
end

return Animator