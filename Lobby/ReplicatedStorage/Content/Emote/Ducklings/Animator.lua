local RunService = game:GetService("RunService")
local Animator = {}
Animator.__index = Animator

local _ = {
	intro = "rbxassetid://94085522019730",
	idle = "rbxassetid://113934130655542",
	walk = "rbxassetid://139563483082193"
}

function Animator:Initialize()
	local instance = self.Character.Instance
	self._humanoid = instance:WaitForChild("Humanoid")
	local duckPart = instance:WaitForChild("Ducklings"):WaitForChild("DuckPart"):WaitForChild("DuckPart")
	duckPart.Part0 = instance:WaitForChild("HumanoidRootPart")

	self:PreloadTrack("rbxassetid://113934130655542")

	if self.Preview then
		self:OnTrackPlayed("rbxassetid://94085522019730", function(object)
			task.wait(1.8)
			object:Stop()
			self:PlayTrack("rbxassetid://113934130655542")
		end)
		return
	end

	self:PreloadTrack("rbxassetid://139563483082193")
	self:OnTrackPlayed("rbxassetid://94085522019730", function(object)
		task.wait(1.8)
		object:Stop()
		self._currentAnim = self:PlayTrack("rbxassetid://113934130655542")

		if not self._connection then
			self._connection = RunService.Heartbeat:Connect(function()
				if self:IsMoving() and self._currentAnim.Animation.AnimationId == "rbxassetid://113934130655542" then
					self._currentAnim:Stop()
					self._currentAnim = self:PlayTrack("rbxassetid://139563483082193")
				elseif
					not self:IsMoving()
					and self._currentAnim.Animation.AnimationId == "rbxassetid://139563483082193"
				then
					self._currentAnim:Stop()
					self._currentAnim = self:PlayTrack("rbxassetid://113934130655542")
				end
			end)
			self.Maid:Mark(self._connection)
		end
	end)
end

function Animator:IsMoving(): boolean
	return self._humanoid.MoveDirection.Magnitude > 0
end

return Animator