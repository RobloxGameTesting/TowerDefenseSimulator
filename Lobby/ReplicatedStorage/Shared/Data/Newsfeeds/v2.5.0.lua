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
	UpdateName = "Story Mode Missions 5-8",
	ImageId = 117972040657204,
	Sections = {
		{
			Name = "Update Log:",
			Content = {
				{
					Type = "Log",
					Props = {
						HeaderName = "Story Mode Missions 5-8 Debut",
						HeaderSubject = "Continue your journey through Story Mode with the second installment of Chapter 1.",
						Points = {
							"Missions 5 - 8 are now available for you and your friends to enjoy, including a brand new map on Mission 7.",
							imageLabel(nil, 139996713941189), -- inferred equivalent call
							"We hope you’ve enjoyed the story so far, and are excited to let you all know that Chapter 2 will come after Halloween. You can expect more news about that in the future."
						}
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "New Summer Skins",
						HeaderSubject = "As summer comes to a close, we’re rounding it out with three new summer-themed skins.",
						Points = {
							"Enjoy the Beach Soldier, Beach Rocketeer and Beach Brawler skins. You’ll find these in the Beach Crate.",
							imageLabel(nil, 114575671044573) -- inferred equivalent call
						}
					}
				},
				{
					Type = "Items",
					Props = {
						Minimize = 0.6,
						Items = {
							{
								Type = "crate",
								Name = "Beach26",
								Details = "<font color=\"rgb(80,255,130)\">4,500 Coins or Robux</font>"
							},
							{ Type = "skin", Name = "Soldier", Skin = "Beach", Details = "Beach" },
							{ Type = "skin", Name = "Rocketeer", Skin = "Beach", Details = "Beach" },
							{ Type = "skin", Name = "Brawler", Skin = "Beach", Details = "Beach" }
						}
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "Looking ahead to Enforcer",
						HeaderSubject = "Here’s a sneak peak of our next Evolved Tower, Enforcer, for you all. We’re really eager to see how player’s approach Enforcer’s unique skillset. Enforcer is an all-arounder: He has a shotgun with spread, is capable of bringing vehicles onto the battlefield, and is able to flashbang enemies to efficiently stun enemies.",
						Points = {
							imageLabel(nil, 102027570233297), -- inferred equivalent call
							"You’ll get your hands on him this time exactly 1 week from today."
						}
					}
				}
			}
		},
		{
			Name = "Bug Fixes:",
			Content = {
				{
					Type = "Log",
					Props = {
						Points = {
							"Polished up Story Mode dialog characters.",
							"Fixed avatars glitching during cutscenes.",
							"Fixed Sentry audio bugs.",
							"Added Vote Skip to cutscenes.",
							"Added health scaling to story mode waves.",
							"Revive ticket hotfix."
						}
					}
				}
			}
		}
	}
}