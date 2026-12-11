local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local AbilityAmmo = require(ReplicatedStorage.Client.Interfaces.Game.Components.NewUpgrade.Alignments.Components.AbilityAmmo)

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement
local useBinding = React.useBinding
local useSpring = ReactFlow.useSpring
local useEffect = React.useEffect

local function render()
	local progressPercent, v = useSpring({ start = 0, speed = 15, damper = 0.7 })
	local bounceSpring, v2 = useSpring({ start = 0, speed = 20, damping = 0.6 })

	local durationBounceSpring, v3 = useSpring({ start = 0, speed = 25, damping = 0.7 })

	local v4, v5 = useBinding(0)
	local timeLeft, v6 = useBinding(-1)
	local ammo, v7 = useBinding(0)
	local maxAmmo, _ = useBinding(4)

	useEffect(function()
		local v8 = 0

		local renderSteppedConnection = RunService.RenderStepped:Connect(function(dt: number)
			if ammo:getValue() >= maxAmmo:getValue() then
				return
			end

			local v9 = v4:getValue() + dt * 3

			local v10 = (1 - (v9 - 0) / 5 % 1) * 5

			local v11 = math.floor(v10)
			local target = 1 - v11 / 5

			if timeLeft:getValue() ~= v11 then
				v3({ force = 8 })
				v({ target = target })

				v8 = target
			end

			if v10 < 0.6 and v8 ~= 0 then
				v2({ force = 8 })
				v({ target = 0 })
				v7(ammo:getValue() + 1)
				v8 = 0
			end

			v5(v9)
			v6(v11)
		end)

		return function()
			v6(-1)
			v({ target = 0 })
			renderSteppedConnection:Disconnect()
		end
	end, {})

	return createElement(AbilityAmmo, {
		Ammo = ammo,
		MaxAmmo = maxAmmo,
		ProgressPercent = progressPercent,
		TimeLeft = timeLeft,
		Icon = 5430597512,
		bounceSpring = bounceSpring,
		durationBounceSpring = durationBounceSpring
	})
end

return function(p)
	local root = ReactRoblox.createRoot(p)

	root:render(createElement(render))

	return function()
		root:unmount()
	end
end