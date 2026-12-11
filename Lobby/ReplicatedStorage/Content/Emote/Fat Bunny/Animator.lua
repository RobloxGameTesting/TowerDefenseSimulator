local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RunService = game:GetService("RunService")

local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local Animator = {}
Animator.__index = Animator

local _ = {
	intro = "rbxassetid://107756830005878",
	idle = "rbxassetid://92407475182769",
	walk = "rbxassetid://75777586920117"
}

function Animator:Initialize()
	local instance = self.Character.Instance
	self._humanoid = instance:WaitForChild("Humanoid")
	local fatBunny = instance:WaitForChild("FatBunny")
	local bodyMotor = fatBunny:WaitForChild("BodyMotor")
	bodyMotor.Part0 = instance:WaitForChild("HumanoidRootPart")

	self:PreloadTrack("rbxassetid://92407475182769")

	if self.Preview then
		self:OnTrackPlayed("rbxassetid://107756830005878", function(object)
			task.wait(1.2)
			object:Stop()
			self:PlayTrack("rbxassetid://92407475182769")
		end)
		return
	end

	self:PreloadTrack("rbxassetid://75777586920117")
	self:OnTrackPlayed("rbxassetid://107756830005878", function(object)
		task.wait(1.2)
		object:Stop()
		self._currentAnim = self:PlayTrack("rbxassetid://92407475182769")

		if not self._connection then
			self._connection = RunService.Heartbeat:Connect(function()
				if self:IsMoving() and self._currentAnim.Animation.AnimationId == "rbxassetid://92407475182769" then
					self._currentAnim:Stop()
					self._currentAnim = self:PlayTrack("rbxassetid://75777586920117")
				elseif
					not self:IsMoving()
					and self._currentAnim.Animation.AnimationId == "rbxassetid://75777586920117"
				then
					self._currentAnim:Stop()
					self._currentAnim = self:PlayTrack("rbxassetid://92407475182769")
				end
			end)
			self.Maid:Mark(self._connection)
		end
	end)
	EasySound.Play({
		id = 124926274559975,
		parent = fatBunny,
		audioGroup = "Emotes",
		timeScaled = false,
		destroyOnEnd = true,
		volume = 0.5
	})
end

function Animator:IsMoving(): boolean
	return self._humanoid.MoveDirection.Magnitude > 0
end

return Animator