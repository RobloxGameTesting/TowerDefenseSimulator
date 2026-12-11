local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local HuntInput = require(script.Parent.HuntInput)

local createElement = React.createElement
local useState = React.useState

return function(p)
	local element = createElement(function()
		local state, setState = useState(true)
		local state2, setState2 = useState(false)
		local state3, setState3 = useState("")

		return createElement(HuntInput, {
			uiVisible = state,
			complete = state2,
			successText = state3,
			closed = function()
				setState(false)
			end,
			entered = function(value: string): boolean
				if string.upper(value) ~= "PASSWORD" then
					return false
				end

				setState2(true)
				setState3("The Deathwalker awaits...")
				return true
			end
		})
	end)

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end