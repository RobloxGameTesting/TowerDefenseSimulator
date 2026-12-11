local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ImageCaption = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.News.ImageCaption)

local function imageLabel(text, image) -- 1 equivalent call inferred from this helper
	return function(layoutOrder, p)
		return ImageCaption({
			Transparency = p.Transparency,
			LayoutOrder = layoutOrder,
			Image = image,
			Text = text
		})
	end
end

local function changeLine(p, p2, p3, p4)
	return `<b>{p}:</b> <font color="{p4}">{p2} -> {p3}</font>`
end

local function addedLine(p, p2)
	return `<b>{p}:</b> <font color="rgb(80,255,130)">Added {p2}</font>`
end

local function itemChange(name, displayName, changes)
	return {
		Type = "ItemChange",
		Props = {
			Item = { Type = "tower", Name = name, DisplayName = displayName },
			Changes = changes
		}
	}
end

return {
	UpdateName = "Frost Champion Arrival",
	ImageId = 97240495943805,
	Sections = {
		{
			Name = "Update Log:",
			Content = {
				{
					Type = "Log",
					Props = {
						HeaderName = "Frost Champion Arrival",
						HeaderSubject = "Feeling frosty? Good news — Frost Champion has arrived. You'll find Frost Champion in Frost Mode for you all to conquer, spawning at wave 33.",
						Points = {
							imageLabel(nil, 125233079373984), -- inferred equivalent call
							"In addition, Frost Mode itself received some changes to make it stand out from other Survival modes. Here's what changed:",
							"While Frost Mode remains 40 waves, early waves are now shorter while mid/late checkpoints are longer. Regular enemies within Frost Mode have received an update, as well, to provide more of a challenge and dynamic gameplay experience.",
							"You'll also find that the multiplayer difficulty for this mode has increased, as well, to prove a true challenge."
						}
					}
				}
			}
		},
		{
			Name = "Game Changes:",
			Content = {
				{
					Type = "Log",
					Props = {
						Points = {
							"Added 'Preview' button to inventory items.",
							"Refactored item preview camera for better control."
						}
					}
				}
			}
		},
		{
			Name = "Balance Changes:",
			Content = {
				{
					Type = "Log",
					Props = {
						HeaderSubject = "Balance changes have been made to Assassin and Sledger.",
						Points = {}
					}
				},
				itemChange("Assassin", nil, {
					{
						Title = "Level 2 Changes",
						Lines = {
							"<b>Cost:</b> <font color=\"rgb(80,255,130)\">$750 -> $625</font>",
							"<b>Damage:</b> <font color=\"rgb(80,255,130)\">6 -> 9</font>",
							"<b>Whirlwind Damage:</b> <font color=\"rgb(255,100,100)\">12 -> 9</font>",
							"<b>Detection:</b> <font color=\"rgb(80,255,130)\">Added Lead</font>"
						}
					},
					{
						Title = "Level 3-4 Changes",
						Lines = {
							"<b>Level 3 Cost:</b> <font color=\"rgb(80,255,130)\">$2,400 -> $2,000</font>",
							"<b>Level 3 Damage:</b> <font color=\"rgb(80,255,130)\">14 -> 16</font>",
							"<b>Level 3 Whirlwind Damage:</b> <font color=\"rgb(255,100,100)\">21 -> 16</font>",
							"<b>Level 4 Cost:</b> <font color=\"rgb(255,100,100)\">$6,350 -> $6,800</font>"
						}
					}
				}),
				itemChange("Sledger", nil, {
					{
						Title = "Level 0-2 Changes",
						Lines = {
							"<b>Level 0 Range:</b> <font color=\"rgb(80,255,130)\">6.5 -> 7</font>",
							"<b>Level 0 Slow:</b> <font color=\"rgb(80,255,130)\">10% -> 15%</font>",
							"<b>Level 2 Freeze Duration:</b> <font color=\"rgb(80,255,130)\">0.75s -> 1.5s</font>"
						}
					},
					{
						Title = "Level 3-4 Changes",
						Lines = {
							"<b>Level 3 Damage:</b> <font color=\"rgb(80,255,130)\">50 -> 55</font>",
							"<b>Level 3 Slow:</b> <font color=\"rgb(80,255,130)\">17.5% -> 35%</font>",
							"<b>Level 3 Freeze Duration:</b> <font color=\"rgb(80,255,130)\">0.75s -> 0.85s</font>",
							"<b>Level 4 Damage:</b> <font color=\"rgb(80,255,130)\">100 -> 105</font>",
							"<b>Level 4 Slow:</b> <font color=\"rgb(80,255,130)\">17.5% -> 35%</font>",
							"<b>Level 4 Freeze Duration:</b> <font color=\"rgb(80,255,130)\">0.75s -> 0.85s</font>"
						}
					},
					{
						Title = "Level 5 Changes",
						Lines = {
							"<b>Freeze Duration:</b> <font color=\"rgb(80,255,130)\">1s -> 1.2s</font>",
							"<b>Aftershock Damage:</b> <font color=\"rgb(80,255,130)\">30% -> 40%</font>"
						}
					}
				})
			}
		}
	}
}