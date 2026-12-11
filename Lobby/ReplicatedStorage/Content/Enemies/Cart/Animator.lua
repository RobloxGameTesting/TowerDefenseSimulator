local Animator = {}
Animator.__index = Animator

local random = Random.new()

function Animator:Initialize()
	self._random = random:NextNumber()
	local c1 = self.Model.HumanoidRootPart.Base.C1
	local total = 0
	function self.OnStepFunction(p)
		total += p * 5
		local cframe = CFrame.Angles(p * (self.Speed * 2), 0, 0)
		self.Model.Torso.LeftWheel.C1 *= cframe
		self.Model.Torso.RightWheel.C1 *= cframe
		self.Model.HumanoidRootPart.Base.C1 = c1 * CFrame.new(
			0,
			-math.abs((math.noise(total + self._random, total * 0.5))) * 0.1,
			0
		) * CFrame.Angles(0, 0, math.noise(total + self._random, total * 0.5) * 0.2)
	end
end

return Animator