local RunService = game:GetService("RunService")
local Animator = {}
Animator.__index = Animator

local _ = {
	sneeze = "rbxassetid://95224892288486",
	idle = "rbxassetid://73433508214504",
	walk = "rbxassetid://78530838255581"
}

function Animator:Initialize()
	local rightHand = self.Character.Instance:WaitForChild("RightHand")
	local tissueMotor = self.Character.Instance:WaitForChild("Tissues"):WaitForChild("TissueMotor")
	tissueMotor.Part0 = rightHand

	if self.Preview then
		return
	end

	self._humanoid = self.Character.Instance:WaitForChild("Humanoid")
	self._humanoid.WalkSpeed = 0
	local preloadTrack = self:PreloadTrack("rbxassetid://73433508214504")
	local preloadTrack2 = self:PreloadTrack("rbxassetid://78530838255581")
	local v = nil
	local flag = false
	self.Maid:Mark(function()
		flag = true
		task.wait(0.1)
		preloadTrack:Stop()
		preloadTrack2:Stop()

		if v then
			v:Stop()
		end
	end)
	self:OnTrackPlayed("rbxassetid://95224892288486", function(object)
		v = object
		self.Maid:Mark(object.DidLoop:Once(function()
			object:Stop()
			preloadTrack:Play()
			self._humanoid.WalkSpeed = 5
			local v2 = workspace:GetServerTimeNow() + 10
			self.Maid:Mark(RunService.Heartbeat:Connect(function()
				if self:IsMoving() and preloadTrack.IsPlaying then
					preloadTrack:Stop()
					preloadTrack2:Play()
				elseif not self:IsMoving() and preloadTrack2.IsPlaying then
					preloadTrack2:Stop()
					preloadTrack:Play()
				end

				local serverTimeNow = workspace:GetServerTimeNow()

				if v2 <= serverTimeNow then
					v2 = workspace:GetServerTimeNow() + 10 + 6.82
					preloadTrack:Stop()
					self._humanoid.WalkSpeed = 0
					object:Play()
					task.wait(6.82)

					if flag then
						return
					end

					object:Stop()
					self._humanoid.WalkSpeed = 5
					preloadTrack:Play()
				end
			end))
		end))
	end)
end

function Animator:IsMoving(): boolean
	return self._humanoid.MoveDirection.Magnitude > 0
end

return Animator