local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ImageCaption = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.News.ImageCaption)

return {
	UpdateName = "🔴 Mako DJ 🔵",
	ImageId = 83513859685698,
	Sections = {
		{
			Name = "📜 Update Log:",
			Content = {
				{
					Type = "Log",
					Props = {
						SubjectName = "✨ Mako DJ finally makes her debut! ✨ ",
						Points = {
							[[
The Mako DJ is the first of the new <font color="rgb(255,67,174)"><b><u>Ultimate</u></b></font> skin rarity. Ultimate skins
separate themselves from the rest of the rarities with their quality and unique
interactions with towers, enemies, or their environment! As we explore
with more Ultimate skin rarities, we'll find even more ways to make these
skins cooler!]],
							"The skin will be available for purchase for <font color=\"rgb(255,255,255)\">749</font> in the Inventory Menu",
							function(layoutOrder, p)
								return ImageCaption({
									Transparency = p.Transparency,
									LayoutOrder = layoutOrder,
									Image = 91017686313133,
									Text = "Mako DJ Skin"
								})
							end,
							function(layoutOrder, p)
								return ImageCaption({
									Transparency = p.Transparency,
									LayoutOrder = layoutOrder,
									Image = 90062602903096,
									Text = "Towers placed in Mako DJ's range will have a custom aura 🎶"
								})
							end
						}
					}
				},
				{
					Type = "Log",
					Props = {
						SubjectName = "🤠 Plushie Cowboy Skin!",
						Points = { function(layoutOrder, p)
								return ImageCaption({
									Transparency = p.Transparency,
									LayoutOrder = layoutOrder,
									Image = 108943414070457,
									Text = "Plushie"
								})
							end }
					}
				},
				{
					Type = "Log",
					Props = {
						SubjectName = "🐛 Bug Fixes",
						Points = {
							"Fixed DJ not accounting for towers sold",
							"Fixed DJ's slowness debuff applying to Boss enemies",
							"Fixed options cooldown when reselecting the current track",
							"Fixed wave timer not scaling correctly with timescale",
							"Fixed projectile towers doing damage to units"
						}
					}
				},
				{
					Type = "Log",
					Props = {
						SubjectName = "🔥 Next Week 🔥",
						Points = { "4 new skins 👀", "...keep an eye on our socials for more info! 📢" }
					}
				}
			}
		}
	}
}