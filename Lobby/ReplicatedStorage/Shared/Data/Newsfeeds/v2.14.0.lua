local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ImageCaption = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.News.ImageCaption)

local function imageLabel(image) -- 3 equivalent calls inferred from this helper
	return function(layoutOrder, p)
		return ImageCaption({
			Transparency = p.Transparency,
			LayoutOrder = layoutOrder,
			Image = image
		})
	end
end

return {
	UpdateName = "Solar Requiem - Night I",
	ImageId = 92351470256781,
	Sections = {
		{
			Name = "Solar Requiem - Night I",
			Content = {
				{
					Type = "Log",
					Props = {
						HeaderName = "Solar Requiem - Night I has arrived",
						HeaderSubject = "Explore the story of Umbra and Penumbras, including everything in-between… The Solar Requiem event is now live!",
						Points = {
							"As threats both old and new close in, delve into the past and uncover the truth behind Umbra and Penumbras' forbidden love. Fight through four cinematic nights and uncover what led up to The Umbra's corruption, where Penumbras went, and what really happened to Dispatcher. Do you have what it takes to save the world?",
							imageLabel(105328516433627), -- inferred equivalent call
							"Kick off Night I with new skins, emotes, stickers and charms in this year's Battlepass."
						}
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "Solar Requiem Battlepass",
						HeaderSubject = "",
						Points = { imageLabel(118233101577055) } -- inferred equivalent call
					}
				},
				{
					Type = "Log",
					Props = { HeaderName = "New Skins", Points = {} }
				},
				{
					Type = "Items",
					Props = {
						Minimize = 0.6,
						Items = {
							{
								Type = "tower",
								Name = "Soldier",
								Skin = "Eclipse",
								Details = "Eclipse"
							},
							{
								Type = "tower",
								Name = "Pyromancer",
								Skin = "Demon",
								Details = "Demon"
							},
							{ Type = "tower", Name = "Boomerang", Skin = "Moon", Details = "Moon" },
							{
								Type = "tower",
								Name = "Crook Boss",
								Skin = "Eclipse",
								Details = "Eclipse"
							},
							{ Type = "tower", Name = "Trapper", Skin = "Clown", Details = "Clown" },
							{
								Type = "tower",
								Name = "Engineer",
								Skin = "Eclipse",
								Details = "Eclipse"
							},
							{
								Type = "tower",
								Name = "Assassin",
								Skin = "Butcher",
								Details = "Butcher"
							},
							{
								Type = "tower",
								Name = "EvolvedOperator",
								Skin = "Sun",
								Details = "Sun"
							},
							{
								Type = "tower",
								Name = "Cowboy",
								Skin = "Eclipse",
								Details = "Eclipse"
							},
							{
								Type = "tower",
								Name = "EvolvedJuggernaut",
								Skin = "Eclipse",
								Details = "Eclipse"
							},
							{
								Type = "tower",
								Name = "Demoman",
								Skin = "Celestial",
								Details = "Celestial"
							},
							{
								Type = "tower",
								Name = "Necromancer",
								Skin = "Lunar",
								Details = "Moon"
							},
							{ Type = "tower", Name = "Mortar", Skin = "Solar", Details = "Sun" },
							{ Type = "tower", Name = "Ace Pilot", Skin = "Moon", Details = "Moon" }
						}
					}
				},
				{
					Type = "Log",
					Props = { HeaderName = "New Emotes", Points = {} }
				},
				{
					Type = "Items",
					Props = {
						Minimize = 0.6,
						Items = {
							{ Type = "emote", Name = "Eclipse Viewing" },
							{ Type = "emote", Name = "Zero Gravity" },
							{ Type = "emote", Name = "Constellations" },
							{ Type = "emote", Name = "Sun Swing" },
							{ Type = "emote", Name = "Moon Spell" },
							{ Type = "emote", Name = "Pocket Eclipse" }
						}
					}
				},
				{
					Type = "Log",
					Props = { HeaderName = "New Nametags", Points = {} }
				},
				{
					Type = "Items",
					Props = {
						Minimize = 0.6,
						Items = {
							{ Type = "nametag", Name = "Comet" },
							{ Type = "nametag", Name = "Space Debris" },
							{ Type = "nametag", Name = "Eclipse" },
							{ Type = "nametag", Name = "Lunar Eclipse" },
							{ Type = "nametag", Name = "Super Nova" },
							{ Type = "nametag", Name = "Solar" },
							{ Type = "nametag", Name = "Stardust" }
						}
					}
				},
				{
					Type = "Log",
					Props = { HeaderName = "New Stickers", Points = {} }
				},
				{
					Type = "Items",
					Props = {
						Minimize = 0.8,
						Items = {
							{ Type = "sticker", Name = "Penumbra Think" },
							{ Type = "sticker", Name = "Lunar Servant Meditate" },
							{ Type = "sticker", Name = "Umbra" },
							{ Type = "sticker", Name = "MY EYES" },
							{ Type = "sticker", Name = "Calm" },
							{ Type = "sticker", Name = "Umbra Penumbra Bonk" }
						}
					}
				},
				{
					Type = "Log",
					Props = { HeaderName = "New Charms", Points = {} }
				},
				{
					Type = "Items",
					Props = {
						Minimize = 0.8,
						Items = {
							{ Type = "charm", Name = "Penumbras" },
							{ Type = "charm", Name = "Lunar Knight" },
							{ Type = "charm", Name = "Solar Knight" },
							{ Type = "charm", Name = "Solar Mortar" },
							{ Type = "charm", Name = "Dispatcher" },
							{ Type = "charm", Name = "Umbra" }
						}
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "Sun & Moon Crate",
						HeaderSubject = "We'll be releasing a Sun and Moon themed crate for you, as well. Six brand new skins for you to enjoy as this event rolls throughout the month.",
						Points = {}
					}
				},
				{
					Type = "Items",
					Props = {
						Items = {
							{ Type = "tower", Name = "Rocketeer", Skin = "Solar", Details = "Sun" },
							{
								Type = "tower",
								Name = "Spotlight Tech",
								Skin = "Solar",
								Details = "Sun"
							},
							{
								Type = "tower",
								Name = "Accelerator",
								Skin = "Solar",
								Details = "Sun"
							},
							{ Type = "tower", Name = "Brawler", Skin = "Solar", Details = "Sun" },
							{
								Type = "tower",
								Name = "Gladiator",
								Skin = "Eclipse",
								Details = "Eclipse"
							},
							{
								Type = "tower",
								Name = "Frost Blaster",
								Skin = "Lunar",
								Details = "Moon"
							}
						}
					}
				},
				{
					Type = "Items",
					Props = {
						Items = {
							{ Type = "crate", Name = "Sun Moon" }
						}
					}
				},
				{
					Type = "CratePurchaseButton",
					Props = { crateName = "Sun Moon", productId = 3717388263 }
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "Looking ahead…",
						HeaderSubject = "And who… are you?",
						Points = {
							"Night II of our Solar Requiem update releases on the 16th of October. Continue through Umbra and Penumbras' journey together, featuring a brand new map and bespoke scoring.",
							imageLabel(115526853795086), -- inferred equivalent call
							"Sign up below so you don't miss the event!"
						}
					}
				},
				{
					Type = "EventButton",
					Props = { eventId = "3284799497951117946" }
				}
			}
		},
		{
			Name = "Game Changes and Fixes",
			Content = {
				{
					Type = "Log",
					Props = {
						Points = { "Fixed tower placements near paths", "Fixed tower pets" }
					}
				}
			}
		}
	}
}