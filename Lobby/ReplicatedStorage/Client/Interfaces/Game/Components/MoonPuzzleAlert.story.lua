local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MoonPuzzleAlert = require(script.Parent.MoonPuzzleAlert)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement
local useCallback = React.useCallback
local useEffect = React.useEffect
local useRef = React.useRef
local useState = React.useState

local function Story(p)
	local replay = p.controls.replay
	local state, setState = useState(0)
	local v = useRef(nil)

	local onHidden = useCallback(function()
		if not replay then
			return
		end

		v.current = task.delay(1, function()
			v.current = nil
			setState(function(p2)
				return p2 + 1
			end)
		end)
	end, { replay })

	useEffect(function()
		return function()
			if v.current then
				task.cancel(v.current)
				v.current = nil
			end
		end
	end, {})

	return createElement(MoonPuzzleAlert, {
		key = tostring(state),
		visible = p.controls.visible,
		passes = p.controls.passes,
		onHidden = onHidden
	})
end

return {
	react = React,
	reactRoblox = ReactRoblox,
	controls = { visible = true, passes = 2, replay = true },
	story = function(p)
		return createElement(Story, p)
	end
}