local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	self.Model.HumanoidRootPart.Dash.Enabled = true

	self.Executables = {
		Normal = function()
			self.Model.Shield.Transparency = 1
			self.Model.Shield.Emitter:Emit(40)
			self.Model.Head.Break:Play()
			self.Model.HumanoidRootPart.Dash.Enabled = false

			task.defer(function()
				local walk2 = self.Model.Animations.Walk2
				local track = self.Model.AnimationController:LoadAnimation(walk2)

				self.WalkTrack:Stop()
				self.WalkTrack = track

				while self.WalkTrack.Length == 0 do
					self:Delay(0.001)
				end

				self:AdjustWalkSpeed()
			end)
		end
	}
end

return Animator