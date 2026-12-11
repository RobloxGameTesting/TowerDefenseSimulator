local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local React = require(ReplicatedStorage.Shared.UI.React)
local useState = React.useState
local useEffect = React.useEffect
local useMemo = React.useMemo
local useRef = React.useRef

local LinearValue = require(ReplicatedStorage.Client.Interfaces.Hooks.Utility.LinearValue)

return function(p, p2, tweenInfo, p3, flag: boolean?)
	local v = nil
	local v2 = nil

	if flag then
		v, v2 = React.useBinding(p3 or p)
	else
		assert(false, "useOneShot must be used with a binding")
	end

	local v3 = useMemo(function()
		return Instance.new("NumberValue")
	end, {})

	local v4 = useRef(TweenService:Create(v3, tweenInfo, { Value = 1 }))
	local v5 = useRef({})

	local current = LinearValue.fromValue(p)
	local current2 = LinearValue.fromValue(p2)

	local v6 = useRef(current)
	local v7 = useRef(current2)

	useEffect(function()
		local valueChangedConnection = v3:GetPropertyChangedSignal("Value"):Connect(function()
			v2(v6.current:Lerp(v7.current, v3.Value):ToValue())
		end)

		v4.current.Completed:Connect(function()
			v6.current = v7.current
		end)

		return function()
			valueChangedConnection:Disconnect()

			for _, connection in ipairs(v5.current) do
				connection:Disconnect()
			end

			table.clear(v5.current)
			v5.current = nil

			v3:Destroy()
		end
	end, {})

	return v, React.useCallback(function()
		v4.current:Cancel()
		v3.Value = 0

		v6.current = current
		v7.current = current2

		v4.current:Play()
	end, {})
end