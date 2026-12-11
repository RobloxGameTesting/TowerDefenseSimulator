local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
require(ReplicatedStorage.Client.Modules.Shaker)

local Animator = {}
Animator.__index = Animator

local _ = { throwTime = 0.5, length = 1.6 }

local _ = { dtMultiplier = 6, gravity = -1.5, velocity = 4 }

function Animator:Initialize()
	self.deathAnim = self.Model:WaitForChild("AnimationController"):LoadAnimation(self.Model:WaitForChild("Animations"):WaitForChild("Death"))

	local ball = self.Model.HumanoidRootPart:WaitForChild("Ball")
	ball.MaxVelocity = 1 / self.Speed

	function self.HideBomb(flag: boolean)
		local bomb = self.Model:FindFirstChild("Bomb")

		if bomb then
			bomb.Transparency = flag and 1 or 0
		end
	end

	self.Executables = {
		Attack = function(p, p2, p3)
			Animation.new({
				Track = self.Model.Animations.Throw,
				Target = self.Model.AnimationController
			}):Play()

			self:Delay(0.5)

			local clone = self.Model.Bomb:Clone()
			clone.Anchored = true
			clone.Parent = workspace.CurrentCamera

			self.HideBomb(true)

			local cframe = self.Model.Bomb.CFrame
			local number = Random.new():NextNumber()

			ItemDrop.Drop(cframe, p, clone, 6, -1.5, 4, function(p4, p5, p6)
				local v = CFrame.lookAt(p5, p6) * CFrame.Angles(number + p4, 0, 0)
				return v - v.Position
			end):andThen(function(p4)
				clone:Destroy()

				EmitterManager.Emit("PoisonExplosion", CFrame.new(p4 or p), p2)
			end)

			self:Delay(p3 / 2)
			self.HideBomb(false)
		end,
		Death = function()
			self.deathAnim:Play()

			task.defer(function()
				while self.deathAnim.Length == 0 do
					task.wait()
				end

				task.wait(self.deathAnim.Length * 0.95)
				self.deathAnim:AdjustSpeed(0)
			end)

			TweenService:Create(ball, TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.In, 0, false, 0), {
				MaxVelocity = 0
			}):Play()
		end
	}
end

return Animator