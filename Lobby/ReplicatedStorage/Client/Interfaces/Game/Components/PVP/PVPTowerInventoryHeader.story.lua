local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PVPTowerInventoryHeader = require(script.Parent.PVPTowerInventoryHeader)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement
local useBinding = React.useBinding
local useEffect = React.useEffect
local useState = React.useState

return function(p)
	local element = createElement(function()
		local timer, v = useBinding(7)
		local state, setState = useState("BAN YOUR TOWERS!")

		useEffect(function()
			local flag = true
			local thread = nil
			thread = task.spawn(function()
				local value = timer:getValue()
				local total = 0

				while flag do
					total += task.wait()
					v((math.max(0, value - total)))

					if value - total <= 0 then
						break
					end
				end

				setState("WAIT TO BAN TOWERS!")

				flag = false
				thread = nil
			end)

			return function()
				flag = false

				if thread then
					task.cancel(thread)
				end
			end
		end, {})

		return createElement(PVPTowerInventoryHeader, {
			Size = UDim2.fromOffset(1054, 80),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			timer = timer,
			title = state
		}, {})
	end)

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end