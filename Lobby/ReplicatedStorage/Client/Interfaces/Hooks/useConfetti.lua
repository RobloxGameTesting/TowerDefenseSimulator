local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Confetti = require(ReplicatedStorage.Shared.UI.Components.Confetti)
local React = require(ReplicatedStorage.Shared.UI.React)

local useEffect = React.useEffect
local useRef = React.useRef
local useMemo = React.useMemo

return function(emitters)
	local v = useRef(Instance.new("BindableEvent"))

	local confettiEmitter = useMemo(function()
		return Confetti({ Event = v.current, AlwaysOnTop = true, Emitters = emitters })
	end, emitters)

	local v2 = useRef()

	useEffect(function()
		if v2.current then
			v2.current = confettiEmitter
		end
	end, { v2 })

	useEffect(function()
		confettiEmitter.Name = "ConfettiEmitter"

		return function()
			confettiEmitter:Destroy()
		end
	end, { confettiEmitter })

	return useRef(confettiEmitter), React.useCallback(function()
		if v.current then
			v.current:Fire()
		end
	end)
end