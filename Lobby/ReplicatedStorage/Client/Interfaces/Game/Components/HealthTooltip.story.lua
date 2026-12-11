local ReplicatedStorage = game:GetService("ReplicatedStorage")

local HealthTooltip = require(script.Parent.HealthTooltip)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local useState = React.useState
local useEffect = React.useEffect
local createElement = React.createElement

local function Tooltip(_)
	local state, setState = useState(1000)

	useEffect(function()
		task.spawn(function()
			local v = state

			while true do
				v -= math.random(50, 150)

				if v < 0 then
					break
				end

				setState(v)

				task.wait(math.random(0.5, 1))
			end

			setState(0)
		end)

		return function() end
	end, {})

	return createElement(HealthTooltip, {
		Extras = {
			{ Name = "Lead", Icon = 12270724694 },
			{ Name = "Hidden", Icon = 12270723919 },
			{ Name = "Flying", Icon = 12270724272 }
		},
		Name = "Amalgamation",
		MaxHealth = 1000,
		TimeLeft = 30,
		MaxTimeLeft = 30,
		Health = state,
		Shield = 0
	})
end

return function(p)
	local element = createElement(Tooltip)
	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end