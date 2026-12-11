local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Log = require(script.Parent.Log)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement

return function(p)
	local element = createElement(Log, {
		Size = UDim2.fromScale(0.5, 0),
		Position = UDim2.fromScale(0.5, 0.1),
		AnchorPoint = Vector2.new(0.5, 0),
		Points = {
			"Only 1 week left until Halloween!",
			"Releases on October 23rd @ 3PM ET",
			"New lobby coming out with the event",
			"New battle pass with exclusive skins",
			"A long point wraps on its own and its next lines start under the text, not under the bullet, so nobody has to add a line break by hand",
			"Are you ready for the spookiest event of the year?"
		},
		SubjectName = "Countdown to Halloween 🎃",
		LayoutOrder = 1
	})

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end