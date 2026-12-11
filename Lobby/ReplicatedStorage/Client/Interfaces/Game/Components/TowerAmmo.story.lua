local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local TowerAmmo = require(script.Parent.TowerAmmo)
local createElement = React.createElement
local useState = React.useState
local useEffect = React.useEffect

local function render(_)
	local state, setState = React.useState(100)
	local state2, setState2 = React.useState(false)

	useEffect(function()
		local flag = true

		task.spawn(function()
			local v = state

			while flag do
				v = math.max(0, v - math.random(1, 20))
				setState(v)

				if v < 1 then
					setState2(true)
					break
				end

				task.wait(math.random(0.5, 1))
			end
		end)

		return function()
			flag = false
		end
	end, {})

	return createElement(TowerAmmo, {
		AnchorPoint = Vector2.new(0, 0),
		Position = UDim2.fromOffset(10, 10),
		Size = UDim2.fromOffset(226, 16),
		Ammo = state,
		Reloading = state2,
		MaxAmmo = 100
	})
end

return function(p)
	local root = ReactRoblox.createRoot(p)
	root:render(createElement(render))

	return function()
		root:unmount()
	end
end