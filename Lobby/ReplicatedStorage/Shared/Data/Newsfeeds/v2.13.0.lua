local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ImageCaption = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.News.ImageCaption)

local function imageLabel(image) -- 2 equivalent calls inferred from this helper
	return function(layoutOrder, p)
		return ImageCaption({
			Transparency = p.Transparency,
			LayoutOrder = layoutOrder,
			Image = image
		})
	end
end

return {
	UpdateName = "Admin Abuse Pt. II",
	ImageId = 117378536095594,
	Sections = {
		{
			Name = "Update Log:",
			Content = {
				{
					Type = "Log",
					Props = {
						HeaderName = "Admin Abuse Pt. II",
						HeaderSubject = "Our second (and final) day of Admin Abuse is here! Devs will be running commands and sending live messages for 1 hour after our usual update time. ",
						Points = { imageLabel(133658048898611) } -- inferred equivalent call
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "",
						HeaderSubject = "",
						Points = { "Similar to last week, we'll let the event roll over the weekend, so everyone has plenty of time to claim their Banned Crate." }
					}
				},
				{
					Type = "Items",
					Props = {
						Items = {
							{ Type = "crate", Name = "Banned" }
						}
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "Looking ahead…",
						HeaderSubject = "Night I of our Halloween event will be releasing on October 9th. We'll be taking you through the story of Umbra and Penumbras, and everything in-between. ",
						Points = {
							"In addition, we'll be launching our Halloween battlepass and two Crates full of spooky surprises for you to enjoy.",
							imageLabel(82168624621357), -- inferred equivalent call
							"Sign up for the event below, so you don't miss any of it: "
						}
					}
				},
				{
					Type = "EventButton",
					Props = { eventId = "2108311377549591147" }
				}
			}
		}
	}
}