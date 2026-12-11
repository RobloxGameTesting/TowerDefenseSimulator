local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BattlepassProgress = require(script.Parent.BattlepassProgress)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local random = Random.new()

local createElement = React.createElement
local useBinding = React.useBinding
local useEffect = React.useEffect
local useState = React.useState

return function(p)
	local element = createElement(function()
		local state, setState = useState(1)

		local progress, v = useBinding(200)
		local maxProgress = state * 10

		useEffect(function()
			local flag = true

			local thread = task.spawn(function()
				while flag do
					task.wait(random:NextNumber(0.5, 1.5))

					if random:NextNumber() < 0.2 then
						v((math.min(progress, maxProgress)))
					else
						v((math.min(maxProgress, random:NextInteger(0, maxProgress))))
					end

					if random:NextNumber() < 0.5 then
						setState(random:NextInteger(1, 100))
					end
				end
			end)

			return function()
				flag = false
				task.cancel(thread)
			end
		end, { progress, maxProgress })

		return createElement(BattlepassProgress, {
			Size = UDim2.fromOffset(868, 62),
			level = state,
			maxProgress = maxProgress,
			progress = progress
		})
	end)

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end