local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animator = {}
Animator.__index = Animator

local random = Random.new()
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

function Animator:Initialize()
	self.Model:WaitForChild("AnimationController")
	self.Model:WaitForChild("Animations")

	local integer = random:NextInteger(0, 1)
	local v = integer == 0 and -1.5707963267948966 or 1.5707963267948966
	local walk1 = integer == 0 and self.Model.Animations.Walk1 or self.Model.Animations.Walk2

	local cframe = self.Model.Crab.GLOBAL_ROOT.CFrame
	self.Model.Crab.GLOBAL_ROOT.CFrame = cframe * CFrame.Angles(0, 0, v)

	local v2 = Animation.new({ Track = walk1, Target = self.Model.AnimationController })

	v2:Play()

	self.Executables = {
		Death = function(_)
			v2:Stop()
		end
	}
end

return Animator