local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DjMusicPrompt = require(script.Parent.DjMusicPrompt)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement

local function DjMusicPromptStory(p)
	local state, setState = React.useState("")
	local songTitle = p.controls.songTitle

	if songTitle == "" then
		songTitle = nil
	end

	return createElement(DjMusicPrompt, {
		visible = true,
		audioId = state,
		songTitle = songTitle,
		requesting = p.controls.requesting,
		onAudioIdChanged = setState,
		onPlay = function(p2: string)
			print(`[DjMusicPrompt story] play "{p2}"`)
		end,
		onClose = function()
			print("[DjMusicPrompt story] close")
		end
	})
end

return {
	react = React,
	reactRoblox = ReactRoblox,
	controls = { songTitle = "", requesting = false },
	story = DjMusicPromptStory
}