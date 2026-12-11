local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local RejoinPrompt = require(script.Parent.RejoinPrompt)

local createElement = React.createElement

local function RejoinPromptStory(p)
	return createElement(RejoinPrompt, {
		visible = p.controls.visible,
		onRejoin = function()
			print("[RejoinPrompt story] rejoin")
		end,
		onCancel = function()
			print("[RejoinPrompt story] cancel")
		end
	})
end

return {
	react = React,
	reactRoblox = ReactRoblox,
	controls = { visible = true },
	story = RejoinPromptStory
}