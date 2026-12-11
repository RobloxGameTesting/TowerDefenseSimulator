local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AvatarTowerTrollSpam = require(script.Parent.AvatarTowerTrollSpam)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement

local function Story(p)
	return createElement(AvatarTowerTrollSpam, { message = p.controls.message })
end

return {
	react = React,
	reactRoblox = ReactRoblox,
	controls = {
		message = "CORSO MORTAR IS GETTING NERFED AND NIMOTHY IS THE GOAT ALSO U SMELL ALSO HAHAHAHA U CANT PLACE WAR MACHINE LOL"
	},
	story = Story
}