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
					self:Delay(0.01)
				until self.WalkAnimation.Length ~= 0

				self:UpdateWalkAnim()
			end)
		end,
		Charge = function(p)
			self.Model.Head.Horn:Play()

			self.Model.Head.Scream.Effect.Enabled = true
			self.Model.HumanoidRootPart.Dash.Enabled = true

			self:Delay(p)

			self.Model.Head.Scream.Effect.Enabled = false
			self.Model.HumanoidRootPart.Dash.Enabled = false
		end
	}
end

return Animator