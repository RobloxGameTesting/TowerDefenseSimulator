local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local UILabs = require(ReplicatedStorage.Packages.UILabs)

local PartyBar = require(script.Parent.PartyBar)

local createElement = React.createElement

local v = {
	{ Name = "Test Player 69492859", UserId = 69492859 },
	{ Name = "Test Player 16983447", UserId = 16983447 },
	{ Name = "Test Player 11643", UserId = 11643 },
	{ Name = "Test Player 49601674", UserId = 49601674 }
}

local function PartyBarStory(p)
	local members = {}

	for i = 1, p.controls.MemberCount do
		members[i] = v[i]
	end

	return createElement(
		"Frame",
		{
			BackgroundColor3 = Color3.fromRGB(7, 13, 18),
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1)
		},
		{
			PartyBar = createElement(PartyBar, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Visible = p.controls.Visible,
				clicked = function() end,
				layout = p.controls.Layout,
				leader = members[1],
				members = members,
				phone = p.controls.Phone,
				showAddButton = #members < 4
			})
		}
	)
end

return {
	react = React,
	reactRoblox = ReactRoblox,
	controls = {
		Layout = UILabs.Choose({ "horizontal", "vertical" }),
		MemberCount = UILabs.Slider(2, 1, 4, 1),
		Phone = UILabs.Boolean(false),
		Visible = UILabs.Boolean(true)
	},
	story = PartyBarStory
}