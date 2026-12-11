local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("TweenService")

local Animator = {}
Animator.__index = Animator

require(ReplicatedStorage.Shared.Modules.Animation)

function Animator:Initialize()
	self.Executables = {
		Normal = function()
			self.Model.Shield.Emitter:Emit(35)
			self.Model.Shield.Size = Vector3.new(0, 0, 0)
			self.Model.Shield.Transparency = 1
			self.Model.Head.Break:Play()

			self:UpdateWalkAnim("Run")

			task.spawn(function()
				repeat
					self:Delay(0.1)
				until self.WalkAnimation.Length ~= 0

				self:UpdateWalkAnim()
			end)
		end
	}
end

return Animator