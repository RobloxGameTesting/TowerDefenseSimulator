local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Content = require(ReplicatedStorage.Shared.Modules.Content)
local React = require(ReplicatedStorage.Packages.React)
local ReactRoblox = require(ReplicatedStorage.Packages.ReactRoblox)
local SuggestedTower = require(script.Parent.SuggestedTower)
local UILabs = require(ReplicatedStorage.Packages.UILabs)

local createElement = React.createElement

local names = {}

for _, child in Content("Tower"):GetChildren() do
	table.insert(names, child.Name)
end

local function render(p)
	local actionColor

	if p.controls.disabled then
		actionColor = Color3.fromRGB(108, 108, 108)
	else
		actionColor = Color3.fromRGB(80, 255, 86)
	end

	return createElement(SuggestedTower, {
		actionColor = actionColor,
		actionDisabled = p.controls.disabled,
		actionText = p.controls.actionText,
		tower = p.controls.tower,
		onView = function(p2)
			print(`View {p2}`)
		end
	})
end

return {
	react = React,
	reactRoblox = ReactRoblox,
	controls = { actionText = "Purchase", disabled = false, tower = UILabs.Choose(names) },
	story = function(p)
		return createElement(render, p)
	end
}