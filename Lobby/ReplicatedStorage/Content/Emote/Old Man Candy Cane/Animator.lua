game:GetService("ReplicatedStorage")

local RunService = game:GetService("RunService")

local _ = {
	equip = "rbxassetid://137868160486363",
	loop = "rbxassetid://127522533083274",
	walk = "rbxassetid://82632451581293"
}

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local humanoid = self.Character.Instance:WaitForChild("Humanoid")

	if self.Preview or not self.Local then
		return
	end

	local v = nil
	local v2 = nil

	self.Maid:Mark(RunService.Heartbeat:Connect(function(_)
		if humanoid.MoveDirection.Magnitude > 0 then
			if not self._walkTrack then
				self._walkTrack = self:PlayTrack("rbxassetid://82632451581293")
				v:Stop()
			end
		elseif self._walkTrack then
			v = self:PlayTrack("rbxassetid://127522533083274")
			self._walkTrack:Stop()
			self._walkTrack = nil
		end
	end))

	self:PreloadTrack("rbxassetid://127522533083274")
	self:PreloadTrack("rbxassetid://82632451581293")

	self:OnTrackPlayed("rbxassetid://127522533083274", function(p)
		v2:Stop()
		v = p
	end)

	self:OnTrackPlayed("rbxassetid://137868160486363", function(object)
		v2 = object

		task.wait(0.74)
		object:AdjustSpeed(0)
		self:PlayTrack("rbxassetid://127522533083274")
	end)
end

function Animator:Destroy()
	if self._walkTrack then
		self._walkTrack:Stop()
	end
end

return Animator