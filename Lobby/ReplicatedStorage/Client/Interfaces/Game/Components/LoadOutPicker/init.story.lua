local ReplicatedStorage = game:GetService("ReplicatedStorage")

local parentModule = require(script.Parent)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement
local useMemo = React.useMemo
local useCallback = React.useCallback
local useState = React.useState

return function(p)
	local element = createElement(function()
		local state, setState = useState(true)
		local state2, setState2 = useState(false)

		local state3, setState3 = useState(function()
			return tick()
		end, {})

		local endsAt = useMemo(function()
			return state3 + 10
		end, { state3 })

		local v = useMemo(function()
			return {
				{ tower = "Scout", skin = "Golden" },
				{ tower = "Cowboy", skin = "Golden" },
				{ tower = "Soldier", skin = "Golden" },
				{ tower = "Accelerator", skin = "Vigilante" },
				{ tower = "Farm", skin = "Arcade" }
			}
		end, {})

		return createElement(parentModule, {
			Visible = state and not state2,
			startsAt = state3,
			endsAt = endsAt,
			loadOuts = useMemo(function()
				local result = {}

				for i = 1, 3 do
					table.insert(result, {
						name = `LoadOut {i}`,
						description = "This is a loadout",
						towers = table.clone(v)
					})
				end

				return result
			end, {}),
			timerFinished = useCallback(function()
				setState2(true)
				task.delay(2, function()
					setState3(tick())
					setState2(false)
				end)
			end, {}),
			loadOutPicked = useCallback(function(_, _)
				setState(false)
				task.wait(2)
				setState(true)
			end, {})
		}, {})
	end)

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end