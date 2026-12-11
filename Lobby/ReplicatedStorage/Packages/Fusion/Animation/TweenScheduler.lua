local RunService = game:GetService("RunService")

local parent = script.Parent.Parent
require(parent.Types)
local lerpType = require(parent.Animation.lerpType)
local getTweenRatio = require(parent.Animation.getTweenRatio)
local updateAll = require(parent.Dependencies.updateAll)

local TweenScheduler = {}

local v = {}
setmetatable(v, { __mode = "k" })

function TweenScheduler.add(p)
	v[p] = true
end

function TweenScheduler.remove(p)
	v[p] = nil
end

local function updateAllTweens()
	local now = os.clock()

	for k in pairs(v) do
		local v2 = now - k._currentTweenStartTime

		if k._currentTweenDuration < v2 then
			if k._currentTweenInfo.Reverses then
				k._currentValue = k._prevValue
			else
				k._currentValue = k._nextValue
			end

			k._currentlyAnimating = false
			updateAll(k)
			TweenScheduler.remove(k)
		else
			local tweenRatio = getTweenRatio(k._currentTweenInfo, v2)
			k._currentValue = lerpType(k._prevValue, k._nextValue, tweenRatio)
			k._currentlyAnimating = true
			updateAll(k)
		end
	end
end

RunService:BindToRenderStep("__FusionTweenScheduler", Enum.RenderPriority.First.Value, updateAllTweens)

return TweenScheduler