local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PlayerHoverHint = require(script.Parent.PlayerHoverHint)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement

local function PlayerHoverHintStory(p)
	return createElement(PlayerHoverHint, {
		visible = p.controls.visible,
		position = Vector2.new(p.controls.x, p.controls.y)
	})
end

return {
	react = React,
	reactRoblox = ReactRoblox,
	controls = { visible = true, x = 200, y = 200 },
	story = PlayerHoverHintStory
}