local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local spr = require(ReplicatedStorage.Shared.Modules.spr)

local PyromancerSkinConfigs = {
	Plushie = {
		idleEmitters = { Flame = true }
	},
	Banned = {
		idleEmitters = { DarkGlow = true, Fire = true }
	}
}

PyromancerSkinConfigs["Pool Party"] = {
	setEmitterDistance = function(p, p2: number, p3: number)
		local numberRange = NumberRange.new(24, 36)

		local v = p2 / 7 * 1.3
		local v2 = (0.6 / p.Lifetime.Max) ^ 2

		local v3 = p3 / p2 * 50

		p.Speed = NumberRange.new(numberRange.Min * v2 * v, numberRange.Max * v2 * v)

		p.SpreadAngle = Vector2.new(v3, -v3)
	end
}

PyromancerSkinConfigs["Hallow Punk"] = {
	setEmitterDistance = function(p, p2: number, p3: number)
		local v = p3 / p2 * 50
		local v2 = (0.6 / p.Lifetime.Max) ^ 2
		p.Speed = NumberRange.new(p2 * v2 * 2)
		p.SpreadAngle = Vector2.new(v, v)
	end
}

PyromancerSkinConfigs["Scuba Ops"] = {
	setEmitterDistance = PyromancerSkinConfigs["Pool Party"].setEmitterDistance,
	onInit = function(object)
		object._weaponRotateSpeed = { value = 0.15 }

		object._weaponRotateAngle = 0

		local steppedConnection = nil

		local function bindRotateBone()
			if steppedConnection then
				return
			end

			local bone = object:resolveWeaponConfig("Rotate")

			if bone and bone:IsA("Bone") then
				steppedConnection = RunService.Stepped:Connect(function(_, dt)
					object._weaponRotateAngle = (object._weaponRotateAngle + 12.566370614359172 * object._weaponRotateSpeed.value * dt) % 6.283185307179586

					bone.Transform = CFrame.Angles(0, object._weaponRotateAngle, 0)
				end)

				object.Maid:Mark(steppedConnection)
			end
		end

		bindRotateBone()
		object.Maid:Mark(object.OnUpgrade:Connect(bindRotateBone))
		object.Maid:Mark(function()
			spr.stop(object._weaponRotateSpeed)
		end)
	end,
	onFire = function(p)
		if p._weaponRotateSpeed then
			spr.target(p._weaponRotateSpeed, 1, 1.5, { value = 1 })
		end
	end,
	onFiringStopped = function(p)
		if p._weaponRotateSpeed then
			spr.target(p._weaponRotateSpeed, 1, 0.5, { value = 0.15 })
		end
	end
}

return PyromancerSkinConfigs