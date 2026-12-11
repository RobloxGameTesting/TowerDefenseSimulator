local ReplicatedStorage = game:GetService("ReplicatedStorage")

local KingpinBountyCrosshair = require(script.Parent.KingpinBountyCrosshair)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement
local useEffect = React.useEffect
local useState = React.useState

local function Story(p)
	local state, setState = useState(0)

	useEffect(function()
		local flag = true
		local thread = task.spawn(function()
			local count = 0

			while flag do
				task.wait(1.6)
				count += 1
				setState(count)
			end
		end)

		return function()
			flag = false
			task.cancel(thread)
		end
	end, {})

	return createElement(
		"Frame",
		{
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(250, 250)
		},
		{
			crosshair = createElement(KingpinBountyCrosshair, {
				BountyReward = p.controls.rewardAmount,
				ResetKey = state
			})
		}
	)
end

return {
	react = React,
	reactRoblox = ReactRoblox,
	controls = { rewardAmount = 450 },
	story = Story
}