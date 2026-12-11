local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("TweenService")

local Animator = {}
Animator.__index = Animator

require(ReplicatedStorage.Shared.Modules.Animation)
require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
require(ReplicatedStorage.Shared.Modules.Projectile)

function Animator.Initialize(object)
	while object:IsAlive() do
		for _, part in pairs(object.Model:GetDescendants()) do
			if part:IsA("MeshPart") or part:IsA("Part") then
				part.BrickColor = BrickColor.Random()
			end
		end

		wait(Random.new():NextNumber(0.2, 1))
	end
end

return Animator