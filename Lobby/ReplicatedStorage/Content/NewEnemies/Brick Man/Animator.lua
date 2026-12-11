local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	self.deathAnim = self.Model:WaitForChild("AnimationController"):LoadAnimation(self.Model:WaitForChild("Animations"):WaitForChild("Death"))

	self.Executables = {
		Death = function()
			self.deathAnim:Play()

			local head = self.Model:FindFirstChild("Head")

			local rattle = head and head:FindFirstChild("Rattle")

			if rattle then
				rattle:Play()
				rattle.PlaybackSpeed *= Random.new():NextNumber(0.85, 1.1)
			end

			task.defer(function()
				while self.deathAnim.Length == 0 do
					task.wait()
				end

				task.wait(self.deathAnim.Length * 0.95)
				self.deathAnim:AdjustSpeed(0)
			end)
		end
	}
end

return Animator