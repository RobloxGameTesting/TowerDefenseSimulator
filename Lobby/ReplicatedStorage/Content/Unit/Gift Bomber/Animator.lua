local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
require(ReplicatedStorage.Client.Modules.TweenService)

local Animator = {}
Animator.__index = Animator

local random = Random.new()

local bombs = ReplicatedStorage.Assets.Effects.Mob:WaitForChild("Elf"):WaitForChild("Bombs")

function Animator:Initialize()
	local animations = self.Model:WaitForChild("Animations")

	local animationController = self.Model:WaitForChild("AnimationController")

	function self.Face(p)
		local primaryPart = self.Model.PrimaryPart

		return CFrame.new(primaryPart.CFrame.Position, (Vector3.new(p.X, primaryPart.Position.Y, p.Z)))
	end

	Animation.new({
		Track = animations.Walk,
		Speed = animations.Walk:GetAttribute("Speed"),
		Target = animationController,
		IsPersistent = true,
		Properties = { Priority = Enum.AnimationPriority.Core }
	}):Play()

	local v = Animation.new({
		Track = animations.Throw,
		Target = animationController,
		Properties = { Priority = Enum.AnimationPriority.Action }
	})

	self.Executables = {
		ShootAnim = function()
			self.Model.Bomb.Transparency = 0
			v:Play()
		end,
		Death = function(_)
			local death = animations:FindFirstChild("Death")

			if death then
				Animation.new({
					Track = death,
					Target = animationController,
					Properties = { Priority = Enum.AnimationPriority.Action4, Looped = false }
				}):Play()
			end
		end,
		Shoot = function(position2, radius)
			local clone = (bombs:FindFirstChild(self.Model.Name) or bombs.Default):Clone()
			clone.Anchored = true
			clone.CanCollide = false
			clone.CanTouch = false
			clone.CanQuery = false
			clone.Parent = workspace:FindFirstChild("Trash")

			local m6d = clone:FindFirstChild("M6D")

			if m6d then
				m6d:Destroy()
			end

			local position = self.Model.Bomb.Position
			self.Model.Bomb.Transparency = 1

			local number = random:NextNumber()
			ItemDrop.Drop(position, position2, clone, 7, -0.9, 2, function(p, p2, p3)
				local v2 = CFrame.lookAt(p2, p3) * CFrame.Angles(number + p, 0, 0)
				return v2 - v2.Position
			end):andThen(function()
				clone:Destroy()

				EffectsController.Explosion({
					["Position"] = position2,
					Radius = radius,
					Color = BrickColor.new("Br. yellowish orange"),
					Sound = 4725504496,
					Material = Enum.Material.Neon,
					Particles = false,
					Visible = true
				})
			end)
		end
	}
end

return Animator