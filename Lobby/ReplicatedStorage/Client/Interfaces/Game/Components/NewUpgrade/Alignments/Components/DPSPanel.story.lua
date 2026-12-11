local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ui = ReplicatedStorage.Shared.UI

local parent = script.Parent
local DPSPanel = require(parent.DPSPanel)

local React = require(ui.React)
local ReactRoblox = require(ui.ReactRoblox)

local Icons = require(ReplicatedStorage.Client.Interfaces.Icons)

local createElement = React.createElement
local useEffect = React.useEffect
local useState = React.useState

local function story()
	local state, setState = useState({
		{ Icon = Icons.Attack, Tooltip = "Default DPS", Value = 43.75 },
		{ Icon = Icons.FireImmune, Tooltip = "Burn DPS", Value = 7.5 },
		{
			Icon = Icons.ExplosionDamage,
			PulseColor3 = Color3.fromRGB(255, 85, 85),
			TextColor3 = Color3.fromRGB(255, 85, 85),
			Tooltip = "Total DPS",
			Value = 51.25
		}
	})

	useEffect(function()
		local flag = true

		task.spawn(function()
			task.wait(1)

			while flag do
				setState(function(p)
					local clone = table.clone(p)
					local v = math.random(1, #clone)
					clone[v] = table.clone(clone[v])
					clone[v].Value = math.round(math.random(25, 900) / 10 * 100) / 100
					return clone
				end)

				task.wait(1)
			end
		end)

		return function()
			flag = false
		end
	end, {})

	return createElement(DPSPanel, {
		Size = UDim2.fromOffset(95, 0),
		Position = UDim2.fromScale(0.5, 0.4),
		AnchorPoint = Vector2.new(0.5, 0),
		Stats = state,
		TooltipsEnabled = true
	})
end

return function(p)
	local root = ReactRoblox.createRoot(p)
	root:render(createElement(story))

	return function()
		root:unmount()
	end
end