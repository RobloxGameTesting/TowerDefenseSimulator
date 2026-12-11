local ReplicatedStorage = game:GetService("ReplicatedStorage")

local parentModule = require(script.Parent)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement
local useCallback = React.useCallback
local useEffect = React.useEffect
local useState = React.useState

return function(p)
	local element = createElement(function()
		local state, setState = useState(0)
		local state2, setState2 = useState(0)
		local state3, setState3 = useState(true)

		local v = useCallback(function()
			setState3(false)
			task.wait(2)
			setState3(true)
		end, {})

		useEffect(function()
			task.spawn(function()
				task.wait(math.random(0, 1))
				setState2(state2 + math.floor((math.random(10, 50000))))
			end)
		end, { state2 })

		useEffect(function()
			task.spawn(function()
				task.wait(math.random(0, 1))
				setState(state + math.floor((math.random(10, 50000))))
			end)
		end, { state })

		return createElement(parentModule, {
			Visible = state3,
			partyClicked = v,
			buttonClicked = v,
			level = 1,
			exp = 0,
			maxExp = 100,
			coins = state,
			gems = state2
		}, {})
	end)

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end