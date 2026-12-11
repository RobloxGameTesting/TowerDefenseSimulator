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

local v = imageLabel(nil, 110244659028717) -- inferred equivalent call
return {
	UpdateName = "Enforcer Tower",
	ImageId = 121832347668906,
	Sections = {
		{
			Name = "Update Log:",
			Content = {
				{
					Type = "Log",
					Props = {
						HeaderName = "Enforcer Tower",
						HeaderSubject = "Introducing Enforcer, our next Evolved Tower.",
						Points = {
							"Enforcer evolves from Shotgunner into a mid-game tower with a unique skillset. Enforcer is an all-arounder, brandishing a shotgun with a spread, capable of calling vehicles out onto the battlefield, and stunning enemies with a flashbang.",
							"Enforcer can be purchased for 15,000 coins and 4,750 gems after reaching Shotgunner Level 20.",
							"Stun your enemies with Flash Bang, charge your enemies by calling in a SWAT Van Support, and rearrange your battlefield with Helicopter Reposition.",
							v,
							imageLabel(nil, 71600306756187) -- inferred equivalent call
						}
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "Looking Ahead...",
						HeaderSubject = "Here's a sneak peek of our upcoming reworked Gladiator tower. You'll get your hands on him exactly one week from today.",
						Points = { imageLabel(nil, 102229613739737) } -- inferred equivalent call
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
						HeaderSubject = "Balance changes have been made to Shotgunner, Juggernaut, Kingpin, Medic, and Commander's Gunner APC.",
						Points = {}
					}
				},
				itemChange("Shotgunner", nil, {
					{
						Title = "Level 0-1 Changes",
						Lines = {
							"<b>Level 0 Price:</b> <font color=\"rgb(255,100,100)\">$1,225 -> $1,500</font>",
							"<b>Level 0-1 Cooldown:</b> <font color=\"rgb(80,255,130)\">1.2s -> 1.1s</font>",
							"<b>Level 0-1 Spread:</b> <font color=\"rgb(255,100,100)\">10 -> 5</font>",
							"<b>Level 1 Cost:</b> <font color=\"rgb(255,100,100)\">$640 -> $750</font>"
						}
					},
					{
						Title = "Level 2-4 Changes",
						Lines = {
							"<b>Level 2 Cost:</b> <font color=\"rgb(80,255,130)\">$1,550 -> $1,500</font>",
							"<b>Level 2-3 Pellets:</b> <font color=\"rgb(255,100,100)\">10 -> 9</font>",
							"<b>Level 2 Spread:</b> <font color=\"rgb(255,100,100)\">15 -> 10</font>",
							"<b>Level 2-3 Cooldown:</b> <font color=\"rgb(80,255,130)\">0.85s -> 0.8s</font>",
							"<b>Level 3 Cost:</b> <font color=\"rgb(255,100,100)\">$6,000 -> $6,500</font>",
							"<b>Level 4 Cost:</b> <font color=\"rgb(255,100,100)\">$18,500 -> $18,777</font>",
							"<b>Level 4 Cooldown:</b> <font color=\"rgb(255,100,100)\">0.75s -> 0.8s</font>"
						}
					}
				}),
				itemChange("EvolvedJuggernaut", "Juggernaut", {
					{
						Title = "Level 0-3 Changes",
						Lines = {
							"<b>Level 0 Price:</b> <font color=\"rgb(255,100,100)\">$8,500 -> $10,000</font>",
							"<b>Level 0 Cooldown:</b> <font color=\"rgb(80,255,130)\">0.15s -> 0.14s</font>",
							"<b>Level 0 Damage:</b> <font color=\"rgb(80,255,130)\">9 -> 10</font>",
							"<b>Level 1 Cost:</b> <font color=\"rgb(80,255,130)\">$3,000 -> $2,800</font>",
							"<b>Level 1 Damage:</b> <font color=\"rgb(80,255,130)\">9 -> 10</font>",
							"<b>Level 2 Damage:</b> <font color=\"rgb(80,255,130)\">14 -> 15</font>",
							"<b>Level 3 Damage:</b> <font color=\"rgb(80,255,130)\">28 -> 30</font>"
						}
					},
					{
						Title = "Fortify Path Changes",
						Lines = {
							"<b>Level 4A Fortify Radius:</b> <font color=\"rgb(80,255,130)\">10 -> 13</font>",
							"<b>Level 4A Debuff Reduction:</b> <font color=\"rgb(80,255,130)\">25% -> 35%</font>",
							"<b>Level 5A Cost:</b> <font color=\"rgb(255,100,100)\">$55,000 -> $60,000</font>",
							"<b>Level 5A Fortify Radius:</b> <font color=\"rgb(80,255,130)\">13 -> 14</font>",
							"<b>Level 5A Debuff Reduction:</b> <font color=\"rgb(80,255,130)\">25% -> 40%</font>",
							"<b>Level 6A Cost:</b> <font color=\"rgb(80,255,130)\">$100,000 -> $95,000</font>",
							"<b>Level 6A Fortify Radius:</b> <font color=\"rgb(80,255,130)\">13 -> 14</font>",
							"<b>Level 6A Debuff Reduction:</b> <font color=\"rgb(80,255,130)\">30% -> 40%</font>",
							"<b>Level 7A Fortify Radius:</b> <font color=\"rgb(80,255,130)\">14 -> 16</font>"
						}
					},
					{
						Title = "Experimental Weaponry Path Changes",
						Lines = {
							"<b>Level 6B Cost:</b> <font color=\"rgb(255,100,100)\">$120,000 -> $130,000</font>",
							"<b>Level 6B Damage:</b> <font color=\"rgb(80,255,130)\">135 -> 140</font>",
							"<b>Level 6B Range:</b> <font color=\"rgb(255,100,100)\">28 -> 26</font>",
							"<b>Level 7B Cost:</b> <font color=\"rgb(80,255,130)\">$250,000 -> $230,000</font>",
							"<b>Level 7B Damage:</b> <font color=\"rgb(255,100,100)\">180 -> 165</font>",
							"<b>Level 7B Range:</b> <font color=\"rgb(255,100,100)\">28 -> 26</font>",
							"<b>Level 7B Boss Damage Multiplier:</b> <font color=\"rgb(80,255,130)\">1.4x -> 1.5x</font>"
						}
					}
				}),
				itemChange("EvolvedKingpin", "Kingpin", {
					{
						Title = "Bounty Changes",
						Lines = {
							"<b>Bounty Cooldown:</b> <font color=\"rgb(80,255,130)\">150s -> 120s</font>",
							"<b>Bounty Initial Cooldown:</b> <font color=\"rgb(80,255,130)\">Added 40s</font>",
							"<b>Level 4A Cash Reward:</b> <font color=\"rgb(80,255,130)\">50% -> 60%</font>",
							"<b>Level 5A Cash Reward:</b> <font color=\"rgb(80,255,130)\">70% -> 80%</font>",
							"<b>Level 6A Reward Cap:</b> <font color=\"rgb(255,100,100)\">$60,000 -> $50,000</font>"
						}
					},
					{
						Title = "Unit Changes",
						Lines = {
							"<b>Bouncer Health:</b> <font color=\"rgb(255,100,100)\">550 -> 500</font>",
							"<b>Level 3 Lackey Damage:</b> <font color=\"rgb(255,100,100)\">8 -> 7</font>",
							"<b>Level 3 Lackey Range:</b> <font color=\"rgb(255,100,100)\">27 -> 25</font>",
							"<b>Contractor Health:</b> <font color=\"rgb(80,255,130)\">200 -> 400</font>",
							"<b>Contractor Damage:</b> <font color=\"rgb(80,255,130)\">165 -> 170</font>",
							"<b>Contractor Lifespan:</b> <font color=\"rgb(80,255,130)\">70s -> 75s</font>"
						}
					}
				}),
				itemChange("Medic", nil, {
					{
						Title = "Ubercharge and Cost Changes",
						Lines = {
							"<b>Level 3 Cost:</b> <font color=\"rgb(80,255,130)\">$2,950 -> $2,400</font>",
							"<b>Level 3 Ubercharge Duration:</b> <font color=\"rgb(255,100,100)\">10s -> 7.5s</font>",
							"<b>Level 4 Cost:</b> <font color=\"rgb(80,255,130)\">$6,000 -> $5,000</font>",
							"<b>Level 4 Ubercharge Duration:</b> <font color=\"rgb(255,100,100)\">12.5s -> 10s</font>",
							"<b>Level 5 Cost:</b> <font color=\"rgb(80,255,130)\">$14,000 -> $12,000</font>",
							"<b>Level 5 Ubercharge Duration:</b> <font color=\"rgb(255,100,100)\">15s -> 10s</font>"
						}
					}
				})
			}
		}
	}
}