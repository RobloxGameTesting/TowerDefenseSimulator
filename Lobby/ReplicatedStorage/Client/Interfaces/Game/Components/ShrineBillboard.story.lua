local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local ShrineBillboard = require(script.Parent.ShrineBillboard)

local createElement = React.createElement
local useEffect = React.useEffect
local useState = React.useState

local function Story()
	local state, setState = useState(true)
	local state2, setState2 = useState("Reward")
	local state3, setState3 = useState(0)
	local state4, setState4 = useState(0)

	useEffect(function()
		local flag = true

		task.spawn(function()
			local v = 0

			while flag do
				local v2 = v + 1
				setState2("Reward")
				setState3(0)
				setState(true)
				setState4(v2)
				task.wait(2)

				setState(false)
				task.wait(0.5)

				v = v2 + 1
				setState2("Progress")
				setState(true)
				setState4(v)

				for i = 1, 4 do
					task.wait(0.85)

					if not flag then
						return
					end

					setState3(i)
				end

				setState(false)
				task.wait(1)
			end
		end)

		return function()
			flag = false
		end
	end, {})

	return createElement(ShrineBillboard, {
		AnimationKey = state4,
		CompletedWaves = state3,
		DurationWaves = 4,
		Mode = state2,
		RewardAmount = 10,
		RewardCurrencyType = "Gems",
		RewardLabel = "Gems",
		Visible = state
	})
end

return {
	react = React,
	reactRoblox = ReactRoblox,
	controls = {},
	story = function()
		return createElement(Story)
	end
}