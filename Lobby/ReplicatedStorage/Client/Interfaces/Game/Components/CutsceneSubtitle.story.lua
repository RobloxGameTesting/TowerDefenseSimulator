local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CutsceneSubtitle = require(script.Parent.CutsceneSubtitle)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement

local v = {
	{
		delay = 1.5,
		text = "Hello, is anyone able to pick up this frequency?",
		speaker = "Dispatcher",
		speakerColor = Color3.fromRGB(0, 174, 255),
		lifetime = 3.8
	},
	{
		delay = 2.87,
		text = "If you can hear this, the portal didn’t seem to have worked intentionally.",
		speaker = "Dispatcher",
		speakerColor = Color3.fromRGB(0, 174, 255),
		lifetime = 3.64
	},
	{
		text = "The good news is that the computer appears to have been sucked in with you guys.",
		speaker = "Dispatcher",
		speakerColor = Color3.fromRGB(0, 174, 255),
		lifetime = 4.1
	},
	{
		delay = 0.1,
		text = "If you can fix it up and find a power source...",
		speaker = "Dispatcher",
		speakerColor = Color3.fromRGB(0, 174, 255),
		lifetime = 2.6
	},
	{
		text = "you can probably get home.",
		speaker = "Dispatcher",
		speakerColor = Color3.fromRGB(0, 174, 255),
		lifetime = 1.61
	},
	{
		delay = 0.21,
		text = "Be careful though...",
		speaker = "Dispatcher",
		speakerColor = Color3.fromRGB(0, 174, 255),
		lifetime = 0.97
	},
	{
		text = "we can’t see what dimension you guys are in and anything could be lurking in there.",
		speaker = "Dispatcher",
		speakerColor = Color3.fromRGB(0, 174, 255),
		lifetime = 4.576
	},
	{
		delay = 1.342,
		text = "Anything?",
		speaker = "???",
		speakerColor = Color3.fromRGB(255, 47, 47),
		lifetime = 1.625
	}
}

return function(p)
	local element = createElement(function()
		local state, setState = React.useState("")
		local state2, setState2 = React.useState("")
		local state3, setState3 = React.useState(Color3.new())
		local state4, setState4 = React.useState(false)

		React.useEffect(function()
			local thread = task.spawn(function()
				while task.wait(1) do
					for _, v2 in v do
						if v2.delay then
							task.wait(v2.delay)
						end

						setState4(true)
						setState(v2.text)
						setState2(v2.speaker)
						setState3(v2.speakerColor)

						task.wait(v2.lifetime)
						setState4(false)
					end

					setState4(false)
				end
			end)

			return function()
				task.cancel(thread)
			end
		end, {})

		return createElement(CutsceneSubtitle, {
			size = UDim2.fromScale(0.9, 0.5),
			position = UDim2.fromScale(0.5, 0.9),
			anchorPoint = Vector2.new(0.5, 1),
			text = state,
			speaker = state2,
			speakerColor = state3,
			visible = state4
		})
	end)

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end