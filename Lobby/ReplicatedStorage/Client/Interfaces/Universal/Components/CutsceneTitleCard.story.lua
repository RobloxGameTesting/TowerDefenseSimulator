local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CutsceneTitleCard = require(script.Parent.CutsceneTitleCard)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement
local useEffect = React.useEffect
local useState = React.useState

local function Story(p)
	local state, setState = useState(true)
	local loop = p.controls.loop
	local shownSeconds = p.controls.shownSeconds
	local hiddenSeconds = p.controls.hiddenSeconds

	useEffect(function()
		if loop then
			local thread = task.spawn(function()
				while true do
					setState(true)
					task.wait(shownSeconds)
					setState(false)
					task.wait(hiddenSeconds)
				end
			end)

			return function()
				task.cancel(thread)
			end
		end

		setState(true)
	end, { loop, shownSeconds, hiddenSeconds })

	return createElement(CutsceneTitleCard, {
		title = p.controls.title,
		caption = p.controls.caption,
		visible = state
	})
end

return {
	react = React,
	reactRoblox = ReactRoblox,
	controls = {
		title = "COMMANDER WILL RETURN",
		caption = "DECEMBER 18",
		loop = true,
		shownSeconds = 9.5,
		hiddenSeconds = 3
	},
	story = Story
}