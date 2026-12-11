local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("TweenService")

local Animator = {}
Animator.__index = Animator

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

function Animator:Initialize()
	self.Executables = {
		Throw = function()
			local handle = self.Model:WaitForChild("Handle")
			self.Model:WaitForChild("Head").Laugh:Play()

			local v = Animation.new({
				Track = self.Model.Animations.Throw,
				Target = self.Model.AnimationController
			})

			v:Play()

			local connection = nil
			connection = v.Controller:GetMarkerReachedSignal("Action"):Connect(function(p)
				if p == "Throw" then
					handle.Spin:Play()
				elseif p == "Return" then
					handle.Return:Play()
				elseif p == "Walk" then
					connection:Disconnect()
				end
			end)
		end,
		Death = function()
			Animation.new({
				Track = self.Model.Animations.Died,
				Target = self.Model.AnimationController
			}):Play()
			self.Model.Head.Died:Play()
		end
	}
end

return Animator