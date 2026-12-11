local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ImageCaption = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.News.ImageCaption)

local function imageLabel(text, image) -- 5 equivalent calls inferred from this helper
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
	UpdateName = "Summer Skin Drop",
	ImageId = 115240544384196,
	Sections = {
		{
			Name = "Update Log:",
			Content = {
				{
					Type = "Log",
					Props = {
						HeaderName = "Summer Skin Drop",
						HeaderSubject = "Bask in the Summer glow, and celebrate America's 250th Birthday! Summer has arrived, and with it, three brand new crates for you to enjoy.",
						Points = { imageLabel("New seasonal crates are rolling into the shop.", 115240544384196) } -- inferred equivalent call
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "Beach Crate",
						HeaderSubject = "First up are two Summer themed crates, filled to the brim with skins. Available to you now is the Beach Crate, the perfect way to start off Summer.",
						Points = { imageLabel(nil, 77989388746126) } -- inferred equivalent call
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
							{
								Type = "skin",
								Name = "Ranger",
								Skin = "Aquatic",
								Details = "Aquatic"
							},
							{
								Type = "skin",
								Name = "Ranger",
								Skin = "Axolotl",
								Details = "Axolotl"
							},
							{
								Type = "skin",
								Name = "Slime Trooper",
								Skin = "Anemone",
								Details = "Anemone"
							},
							{
								Type = "skin",
								Name = "Accelerator",
								Skin = "Beach",
								Details = "Beach"
							},
							{
								Type = "skin",
								Name = "Electroshocker",
								Skin = "Beach",
								Details = "Beach"
							},
							{ Type = "skin", Name = "Medic", Skin = "Beach", Details = "Beach" },
							{ Type = "skin", Name = "Ranger", Skin = "Beach", Details = "Beach" },
							{
								Type = "skin",
								Name = "Trapper",
								Skin = "Coconut Lover",
								Details = "Coconut Lover"
							},
							{
								Type = "skin",
								Name = "Saboteur",
								Skin = "Coral Princess",
								Details = "Coral Princess"
							},
							{
								Type = "skin",
								Name = "Military Base",
								Skin = "Ice Cream",
								Details = "Ice Cream"
							},
							{
								Type = "skin",
								Name = "Hacker",
								Skin = "Pool Day",
								Details = "Pool Day"
							},
							{
								Type = "skin",
								Name = "Farm",
								Skin = "Popsicle Vendor",
								Details = "Popsicle Vendor"
							},
							{ Type = "skin", Name = "Commander", Skin = "Seal", Details = "Seal" }
						}
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "Scuba Ops Crate",
						HeaderSubject = "The Beach Crate and Scuba Ops Crate are made by your very own Community Workshop, and we're really pleased with how they turned out.",
						Points = {
							"Available to you now is the Scuba Ops Crate, the perfect way to start off Summer.",
							imageLabel(nil, 136976789609292) -- inferred equivalent call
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
								Name = "Scuba Ops",
								Details = "<font color=\"rgb(80,255,130)\">4,500 Coins or Robux</font>"
							},
							{
								Type = "skin",
								Name = "Hunter",
								Skin = "Scuba Ops",
								Details = "Scuba Ops"
							},
							{
								Type = "skin",
								Name = "Brawler",
								Skin = "Scuba Ops",
								Details = "Scuba Ops"
							},
							{
								Type = "skin",
								Name = "Pyromancer",
								Skin = "Scuba Ops",
								Details = "Scuba Ops"
							},
							{
								Type = "skin",
								Name = "Engineer",
								Skin = "Scuba Ops",
								Details = "Scuba Ops"
							},
							{
								Type = "skin",
								Name = "Shotgunner",
								Skin = "Scuba Ops",
								Details = "Scuba Ops"
							}
						}
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "Patriotic Crate",
						HeaderSubject = "Of course, no summer celebration would be complete without honoring America's 250th Birthday! We're also introducing the Patriotic Crate, filled with festive skins to celebrate the Semiquincentennial.",
						Points = { imageLabel(nil, 72912918006623) } -- inferred equivalent call
					}
				},
				{
					Type = "Items",
					Props = {
						Minimize = 0.6,
						Items = {
							{
								Type = "crate",
								Name = "Patriotic",
								Details = "<font color=\"rgb(80,255,130)\">4,500 Coins or Robux</font>"
							},
							{
								Type = "skin",
								Name = "Warden",
								Skin = "Patriotic",
								Details = "Patriotic"
							},
							{
								Type = "skin",
								Name = "Cowboy",
								Skin = "Patriotic",
								Details = "Patriotic"
							},
							{
								Type = "skin",
								Name = "Soldier",
								Skin = "Patriotic",
								Details = "Patriotic"
							},
							{
								Type = "skin",
								Name = "Pursuit",
								Skin = "Patriotic",
								Details = "Patriotic"
							},
							{
								Type = "skin",
								Name = "Commander",
								Skin = "Patriotic",
								Details = "Patriotic"
							},
							{
								Type = "skin",
								Name = "Military Base",
								Skin = "Base 1776",
								Details = "Base 1776"
							}
						}
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "Hardcore and Survival Rewards",
						HeaderSubject = "All of these crates can be earned through Hardcore and Survival modes.",
						Points = {}
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "Firework Technician Returns",
						HeaderSubject = "Firework Technician is back for a limited time through the \"Rise For The Pledge!\" Mission Quest.",
						Points = { "Complete the mission quest before it leaves to unlock the tower." }
					}
				},
				{
					Type = "Items",
					Props = {
						Items = {
							{
								Type = "tower",
								Name = "Firework Technician",
								Skin = "Default",
								Details = "<font color=\"rgb(250,72,72)\">LIMITED TIME</font>"
							}
						}
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "Limited-Time Tower Returns",
						HeaderSubject = "Commando and Frost Blaster are also back for a limited time through their gamepasses.",
						Points = {}
					}
				},
				{
					Type = "Items",
					Props = {
						Items = {
							{
								Type = "tower",
								Name = "Commando",
								Skin = "Default",
								Details = "<font color=\"rgb(250,72,72)\">LIMITED TIME</font>"
							}
						}
					}
				},
				{
					Type = "GamepassButton",
					Props = { gamepassId = 977109244 }
				},
				{
					Type = "Items",
					Props = {
						Items = {
							{
								Type = "tower",
								Name = "Frost Blaster",
								Skin = "Default",
								Details = "<font color=\"rgb(250,72,72)\">LIMITED TIME</font>"
							}
						}
					}
				},
				{
					Type = "GamepassButton",
					Props = { gamepassId = 7846530 }
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "Looking Ahead",
						HeaderSubject = "You can expect to see one more summer-themed update dropping next update: all new ocean-inspired skins in the Pirate Crate.",
						Points = {}
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "Kingpin",
						HeaderSubject = "And, while we're not quite ready to pull the curtain back yet, Kingpin is getting closer. You'll hear more about him when the time comes.",
						Points = { imageLabel(nil, 85439697891186) } -- inferred equivalent call
					}
				},
				{
					Type = "EventButton",
					Props = { eventId = "1929561047681860258" }
				}
			}
		}
	}
}