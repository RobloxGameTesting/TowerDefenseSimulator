local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ui = ReplicatedStorage.Shared.UI

local parent = script.Parent
local TowerActiveStats = require(parent.TowerActiveStats)

local React = require(ui.React)
local ReactRoblox = require(ui.ReactRoblox)

local createElement = React.createElement
local useBinding = React.useBinding
local useEffect = React.useEffect

local function story()
	local stats, v = useBinding({ Level = 2, TotalCost = 0, TotalDamage = 0 })

	useEffect(function()
		local flag = true

		task.spawn(function()
			task.wait(1)

			while flag do
				local clone = table.clone(stats:getValue())

				if math.random(1, 3) == 1 then
					clone.Level += 1
					clone.TotalCost += math.random(1, 500)
				end

				clone.TotalDamage += math.random(1, 100)

				v(clone)
				task.wait(0.5)
			end
		end)

		return function()
			flag = false
		end
	end, {})

	return createElement(TowerActiveStats, {
		Size = UDim2.fromOffset(258, 52),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		CornerRadius = 8,
		Stats = stats
	})
end

return function(p)
	local root = ReactRoblox.createRoot(p)
	root:render(createElement(story))

	return function()
		root:unmount()
	end
end