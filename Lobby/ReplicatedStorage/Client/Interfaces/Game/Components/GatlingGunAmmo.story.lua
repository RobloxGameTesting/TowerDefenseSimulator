local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ui = ReplicatedStorage.Shared.UI

local parent = script.Parent
local GatlingGunAmmo = require(parent.GatlingGunAmmo)

local React = require(ui.React)
local ReactRoblox = require(ui.ReactRoblox)

local createElement = React.createElement
local useState = React.useState
local useBinding = React.useBinding
local useEffect = React.useEffect

local function story()
	local ammo, v = useBinding(15)
	local maxAmmo, _ = useBinding(100)
	local state, _ = useState(true)
	local reloading, v2 = useBinding(false)

	useEffect(function()
		local flag = true

		task.spawn(function()
			while task.wait(0.3) do
				if not flag then
					continue
				end

				local value = ammo:getValue()

				local v3 = value - 5

				if v3 == 0 or value == 0 then
					v(0)
					v2(true)
					task.wait(3)
					v(maxAmmo:getValue())
					v2(false)
				else
					v(v3)
				end
			end
		end)

		return function()
			flag = false
		end
	end, {})

	return createElement(GatlingGunAmmo, {
		Size = UDim2.fromOffset(230, 16),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Visible = state,
		Ammo = ammo,
		MaxAmmo = maxAmmo,
		Reloading = reloading
	})
end

return function(p)
	local root = ReactRoblox.createRoot(p)
	root:render(createElement(story))

	return function()
		root:unmount()
	end
end