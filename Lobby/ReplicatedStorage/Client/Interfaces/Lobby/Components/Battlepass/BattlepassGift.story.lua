local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BattlepassGift = require(script.Parent.BattlepassGift)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement

return function(p)
	local element = createElement(function()
		local state, setState = React.useState(true)
		local state2, setState2 = React.useState({})

		React.useEffect(function()
			local thread = task.spawn(function()
				while true do
					task.wait(2)

					for i = 1, 20 do
						local v = i
						setState2(function(list)
							table.insert(list, {
								UserId = 19004289 - v + 1,
								Name = "Player " .. v
							})

							return table.clone(list)
						end)

						task.wait(0.25)
					end

					task.wait(4)

					for _ = 1, 20 do
						setState2(function(list)
							table.remove(list, 1)
							return table.clone(list)
						end)

						task.wait(0.25)
					end
				end
			end)

			return function()
				task.cancel(thread)
			end
		end, {})

		return createElement(BattlepassGift, {
			Size = UDim2.fromScale(0.2759, 0.475),
			Visible = state,
			players = state2,
			closed = function()
				setState(false)
				task.wait(2)
				setState(true)
			end
		})
	end)

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end