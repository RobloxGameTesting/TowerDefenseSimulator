local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ImageCaption = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.News.ImageCaption)

local function imageLabel(text, image) -- 3 equivalent calls inferred from this helper
	return function(layoutOrder, p)
		return ImageCaption({
			Transparency = p.Transparency,
			LayoutOrder = layoutOrder,
			Image = image,
			Text = text
		})
	end
end

return {
	UpdateName = "Executioner Rework",
	ImageId = 84049518526175,
	Sections = {
		{
			Name = "Update Log:",
			Content = {
				{
					Type = "Log",
					Props = {
						HeaderName = "Executioner Rework",
						HeaderSubject = "Executioner Rework is here!",
						Points = {
							"Executioner’s rework is out now for you all to play! Executioner is a crowd control tower that excels in ramp-up damage output, with a unique “bouncing” functionality to cut through hordes of enemies.",
							imageLabel(nil, 84638451109524), -- inferred equivalent call
							"Enjoy!"
						}
					}
				},
				{
					Type = "Items",
					Props = {
						Items = {
							{ Type = "tower", Name = "Executioner", Skin = "Default" }
						}
					}
				},
				{
					Type = "GamepassButton",
					Props = { gamepassId = 25711202 }
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "Banned Skins",
						HeaderSubject = "Alongside our Admin Abuse, we’re introducing two new skins into the Banned Crate: Banned Ranger and Banned Pyromancer.  ",
						Points = { imageLabel(nil, 120897423762872) } -- inferred equivalent call
					}
				},
				{
					Type = "Items",
					Props = {
						Items = {
							{ Type = "tower", Name = "Ranger", Skin = "Banned", Details = "Banned" },
							{
								Type = "tower",
								Name = "Pyromancer",
								Skin = "Banned",
								Details = "Banned"
							},
							{ Type = "crate", Name = "Banned" }
						}
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "Looking Ahead",
						HeaderSubject = "Our next Admin Abuse will be at our usual update time on October 2nd.",
						Points = { "Sign up so you don’t miss it!", imageLabel(nil, 79487753561262) } -- inferred equivalent call
					}
				},
				{
					Type = "EventButton",
					Props = { eventId = "8943095606650471065" }
				}
			}
		},
		{
			Name = "Bug Fixes and Changes:",
			Content = {
				{
					Type = "Log",
					Props = {
						Points = {
							"Fixed Hacker breaking after using revive tickets",
							"Fixed Pulse Trooper having no DPS counter",
							"Fixed Pulse Trooper having no lead detection at Lvl 2"
						}
					}
				}
			}
		}
	}
}