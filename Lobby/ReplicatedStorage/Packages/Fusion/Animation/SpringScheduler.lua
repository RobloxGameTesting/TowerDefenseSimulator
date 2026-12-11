local RunService = game:GetService("RunService")

local parent = script.Parent.Parent
require(parent.Types)
local packType = require(parent.Animation.packType)
local springCoefficients = require(parent.Animation.springCoefficients)
local updateAll = require(parent.Dependencies.updateAll)

local v = {}
local now = os.clock()
local SpringScheduler = {
	add = function(self)
		self._lastSchedule = now
		self._startDisplacements = {}
		self._startVelocities = {}

		for i, springGoal in ipairs(self._springGoals) do
			self._startDisplacements[i] = self._springPositions[i] - springGoal
			self._startVelocities[i] = self._springVelocities[i]
		end

		v[self] = true
	end,
	remove = function(p)
		v[p] = nil
	end
}

local function updateAllSprings()
	local set = {}
	now = os.clock()

	for k in pairs(v) do
		local v2, v3, v4, v5 = springCoefficients(now - k._lastSchedule, k._currentDamping, k._currentSpeed)

		local springPositions = k._springPositions
		local springVelocities = k._springVelocities
		local startDisplacements = k._startDisplacements
		local startVelocities = k._startVelocities
		local v6 = false

		for i, springGoal in ipairs(k._springGoals) do
			local startDisplacement = startDisplacements[i]
			local startVelocity = startVelocities[i]
			local v7 = startDisplacement * v2 + startVelocity * v3
			local v8 = startDisplacement * v4 + startVelocity * v5

			v6 = math.abs(v7) > 0.0001 or math.abs(v8) > 0.0001 or v6

			springPositions[i] = v7 + springGoal
			springVelocities[i] = v8
		end

		if not v6 then
			set[k] = true
		end
	end

	for k in pairs(v) do
		k._currentValue = packType(k._springPositions, k._currentType)
		updateAll(k)
	end

	for k in pairs(set) do
		v[k] = nil
	end
end

RunService:BindToRenderStep("__FusionSpringScheduler", Enum.RenderPriority.First.Value, updateAllSprings)

return SpringScheduler