local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local SpringClass = require(ReplicatedStorage.Shared.Modules.Standalone.SpringClass)

local Animator = {}
Animator.__index = Animator

local v = {
	FireMax1 = function(p)
		return CFrame.Angles(-math.rad(p), 0, 0)
	end,
	FireMax2 = function(p)
		return CFrame.Angles(-math.rad(p), math.rad(p), 0)
	end,
	FireMax3 = function(p)
		return CFrame.Angles(-math.rad(p), math.rad(p), 0)
	end
}

function Animator:_faceTarget(vector3: Vector3)
	local children = {}

	for _, child in self.Model.HumanoidRootPart:GetChildren() do
		if child.Name == "LookAt" then
			table.insert(children, child)
		end
	end

	for _, v2 in children do
		local unit = (self.Model.HumanoidRootPart.Position - vector3).Unit
		local v3 = math.atan2(unit.X, unit.Z)
		v2.C1 = CFrame.Angles(0, -v3, 0)
	end

	local orientation, _, _ = CFrame.lookAt(self.Model.Weapon.Rotate.Position, vector3):ToOrientation()

	self.Model.Weapon.LookAt.Rotate.C1 = CFrame.Angles(-orientation, 0, 0)
end

function Animator:_fireTarget(instance)
	local muzzle = self.Model.Weapon.Fire.Muzzle

	EmitterManager.manualEmit(muzzle)
	self.Model.HumanoidRootPart.Shoot:Play()

	self:Bullet({
		["Start"] = muzzle.WorldPosition,
		End = instance.PrimaryPart.Position,
		Color = Color3.fromRGB(0, 255, 255),
		Spread = 50,
		Speed = 140
	})
end

function Animator:Initialize()
	local v2 = SpringClass.new(0, 0.55, 16)

	local c0 = self.Model.Weapon.LookAt.Rotate.C0

	function self.OnStepFunction()
		local p = v2.p

		self.Model.Weapon.LookAt.Rotate.C0 = c0 * CFrame.new(0, 0, p) * CFrame.Angles(math.rad(p) * 70, 0, 0)

		if self.Upgrade > 1 then
			for _, motor6D in self.Model.Weapon.Rotate:GetChildren() do
				if not (motor6D:IsA("Motor6D") and v[motor6D.Name]) then
					continue
				end

				local v3 = v[motor6D.Name]

				if v3 then
					motor6D.C1 = v3((math.abs(p * 120)))
				end
			end
		end
	end

	self.Executables = {}

	self:Thread(function()
		local target = self:FindTarget()

		if target then
			self:_fireTarget(target)
			self:_faceTarget(target.PrimaryPart.Position)

			v2.v += 4

			self:Delay(self.Cooldown)
		end
	end)
end

return Animator