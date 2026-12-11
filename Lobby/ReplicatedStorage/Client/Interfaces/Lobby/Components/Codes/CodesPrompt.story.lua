local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CodesPrompt = require(script.Parent.CodesPrompt)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement

local function CodesPromptStory(p)
	local state, setState = React.useState(p.controls.code)
	local state2, setState2 = React.useState(true)

	local v = { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }
	local v2 = {
		Prompt = createElement(CodesPrompt, {
			visible = state2,
			code = state,
			redeeming = p.controls.redeeming,
			onCodeChanged = setState,
			onRedeem = function(p2: string)
				print(`[CodesPrompt story] redeem "{p2}"`)
			end,
			onClose = function()
				setState2(false)
			end
		}),
		Reopen = 0
	}

	local reopen = not state2

	if reopen then
		reopen = createElement("TextButton", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(160, 44),
			Text = "Reopen",
			[React.Event.Activated] = function()
				setState2(true)
			end
		})
	end

	v2.Reopen = reopen
	return createElement("Frame", v, v2)
end

return {
	react = React,
	reactRoblox = ReactRoblox,
	controls = { code = "", redeeming = false },
	story = CodesPromptStory
}