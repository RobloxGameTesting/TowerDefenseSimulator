local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local SandboxExitButton = require(script.Parent.SandboxExitButton)

local createElement = React.createElement

local function Story(p)
	local state, setState = React.useState(false)

	return createElement(SandboxExitButton, {
		exiting = p.controls.returning or state,
		onExit = function()
			setState(true)
		end
	})
end

return {
	react = React,
	reactRoblox = ReactRoblox,
	controls = { returning = false },
	story = Story
}