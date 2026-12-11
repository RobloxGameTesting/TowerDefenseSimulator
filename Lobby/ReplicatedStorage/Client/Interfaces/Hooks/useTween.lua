local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local TweenService2 = require(ReplicatedStorage.Client.Modules.TweenService)
local LinearValue = require(ReplicatedStorage.Client.Interfaces.Hooks.Utility.LinearValue)
local React = require(ReplicatedStorage.Shared.UI.React)

local useEffect = React.useEffect
local useMemo = React.useMemo

local function makeTween(p, tweenInfo, updateState, flag: boolean?, flag2: boolean?)
	local v = LinearValue.fromValue(p)
	local v2 = v
	local v3 = v

	local tween = {}
	tween.updateState = updateState
	local numberValue = Instance.new("NumberValue")
	local v4

	if flag2 then
		v4 = TweenService2:Create(numberValue, tweenInfo, { Value = 1 })
	else
		v4 = TweenService:Create(numberValue, tweenInfo, { Value = 1 })
	end

	numberValue.Value = 0
	numberValue.Changed:Connect(function(p2)
		v2 = v:Lerp(v3, p2)

		if tween.updateState then
			tween.updateState(v2:ToValue())
		end
	end)

	function tween.play(p2, flag3: boolean?)
		if not flag3 and p2 == v3:ToValue() then
			return
		end

		v4:Cancel()
		v = flag and v2 or LinearValue.fromValue(p)
		v3 = LinearValue.fromValue(p2)
		numberValue.Value = 0
		v4:Play()
	end

	function tween.stop()
		v4:Cancel()
		v = flag and v2 or LinearValue.fromValue(p)
		v3 = v
		numberValue.Value = 0
	end

	function tween.Destroy()
		numberValue:Destroy()
	end

	return tween
end

local function useTween(p, p2, flag: boolean?, flag2: boolean?, flag3: boolean?)
	local v = nil
	local updateState = nil

	if flag2 then
		v, updateState = React.useBinding(p)
	else
		assert(false, "useTween must be used with a binding")
	end

	local v2 = useMemo(function()
		return makeTween(p, p2, updateState, flag, flag3)
	end, {})

	v2.updateState = updateState

	useEffect(function()
		return function()
			v2:Destroy()
		end
	end, {})

	return v, v2.play, v2.stop, v2.Destroy
end

return useTween