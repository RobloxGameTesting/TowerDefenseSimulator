local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animator = {}
Animator.__index = Animator

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

function Animator:Fire(p)
	local lastSwingAnim

	if self.Model.Animations:FindFirstChild("Attack2") then
		if self.left then
			lastSwingAnim = Animation.new({
				Track = self.Model.Animations.Attack2,
				Target = self.Model.AnimationController
			})
		else
			lastSwingAnim = Animation.new({
				Track = self.Model.Animations.Attack1,
				Target = self.Model.AnimationController
			})
		end
	else
		lastSwingAnim = Animation.new({
			Track = self.Model.Animations.Attack1,
			Target = self.Model.AnimationController
		})
	end

	self.left = not self.left

	lastSwingAnim:Play()

	if self.lastSwingAnim and self.lastSwingAnim.Controller.IsPlaying then
		self.lastSwingAnim:Stop()
		self.lastSwingAnim = nil
	end

	self.lastSwingAnim = lastSwingAnim

	local face = self.Face(p)
	TweenService:Create(
		self.Model.PrimaryPart,
		TweenInfo.new(0.1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0),
		{ CFrame = face }
	):Play()

	if self.Model:FindFirstChild("Head") then
		local swing = self.Model.Head:FindFirstChild("Swing")

		if swing then
			local clone = swing:Clone()
			clone.Parent = self.Model:WaitForChild("Head")
			clone.PlaybackSpeed = Random.new():NextNumber(0.8, 1.1)
			clone:Play()
			game.Debris:AddItem(clone, clone.TimeLength)
		end
	else
		local swing = self.Model.PrimaryPart:FindFirstChild("Swing")

		if swing then
			local clone = swing:Clone()
			clone.Parent = self.Model.PrimaryPart
			clone.PlaybackSpeed = Random.new():NextNumber(0.8, 1.1)
			clone:Play()
			game.Debris:AddItem(clone, clone.TimeLength)
		end
	end

	self:Delay(self.Cooldown)
end

function Animator:Initialize()
	self.left = false

	self.lastSwingAnim = nil

	function self.Face(p)
		local primaryPart = self.Model.PrimaryPart

		return CFrame.new(primaryPart.CFrame.Position, (Vector3.new(p.X, primaryPart.Position.Y, p.Z)))
	end

	self.walk = Animation.new({
		Track = self.Model.Animations:WaitForChild("Walk"),
		Target = self.Model.AnimationController,
		IgnorePriority = true
	})

	self.aimIdle = Animation.new({
		Track = self.Model.Animations:WaitForChild("AimIdle"),
		Target = self.Model.AnimationController,
		IgnorePriority = true
	})

	self.walk:Play()

	self.Executables = {
		Death = function(_)
			if self.Model.Animations:FindFirstChild("Death") then
				Animation.new({
					Track = self.Model.Animations.Death,
					Target = self.Model.AnimationController
				}):Play()
			end

			local head = self.Model:FindFirstChild("Head") or self.Model.PrimaryPart

			if head:FindFirstChild("Rattle") then
				head.Rattle:Play()
			end

			self.walk:Stop()
			self.aimIdle:Stop()

			if self.lastSwingAnim and self.lastSwingAnim.IsPlaying then
				self.lastSwingAnim:Stop()
			end
		end,
		ShootState = function(p)
			if p then
				self.walk:Stop()
				self.aimIdle:Play()
			else
				self.walk:Play()
				self.aimIdle:Stop()
			end
		end,
		Attack = function(instance)
			if instance.PrimaryPart then
				self:Fire(instance.PrimaryPart.Position)
			end
		end
	}
end

return Animator