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

local function changeLine(p, p2, p3)
	return `<b>{p}:</b> <font color="rgb(255,255,127)">{p2} → {p3}</font>`
end

local function buffLine(p, p2, p3)
	return `<b>{p}:</b> <font color="rgb(80,255,130)">{p2} → {p3}</font>`
end

local function nerfLine(p, p2, p3)
	return `<b>{p}:</b> <font color="rgb(255,100,100)">{p2} → {p3}</font>`
end

local function buffNote(p)
	return `<font color="rgb(80,255,130)">{p}</font>`
end

local function nerfNote(p)
	return `<font color="rgb(255,100,100)">{p}</font>`
end

local function towerChange(name, displayName, changes)
	return {
		Type = "ItemChange",
		Props = {
			Item = { Type = "tower", Name = name, DisplayName = displayName },
			Changes = changes
		}
	}
end

return {
	UpdateName = "Solar Requiem - Night II",
	ImageId = 103254595271182,
	Sections = {
		{
			Name = "Solar Requiem - Night II",
			Content = {
				{
					Type = "Log",
					Props = {
						HeaderName = "Solar Requiem - Night II is here!",
						HeaderSubject = "Journey through the next chapter of our four part event, boasting a brand new map, scoring, enemies and of course — a bespoke boss to bring it all together. ",
						Points = {
							"Venture through Umbra and Penumbras' story together — uncovering their forbidden love story, and the tragic start of Umbra's corruption.",
							imageLabel(90583492944239), -- inferred equivalent call
							"20 waves. Unique enemies. Do you have what it takes to triumph Night II?",
							"In case you missed it: Last week we released the Sun and Moon Crate, packed with solar and lunar themed skins."
						}
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "On Sale Now",
						HeaderSubject = "We're bringing back Slasher and Harvester for a limited — time to celebrate the spooky season. Enjoy!",
						Points = {}
					}
				},
				{
					Type = "Items",
					Props = {
						Items = {
							{ Type = "tower", Name = "Slasher", Skin = "Default" }
						}
					}
				},
				{
					Type = "GamepassButton",
					Props = { gamepassId = 7386135 }
				},
				{
					Type = "Items",
					Props = {
						Items = {
							{ Type = "tower", Name = "Harvester", Skin = "Default" }
						}
					}
				},
				{
					Type = "GamepassButton",
					Props = { gamepassId = 953808062 }
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "Looking Ahead…",
						HeaderSubject = "I wouldn't dare to forget. Not a single moment…",
						Points = {
							"Solar Requiem Night III is en-route to arrive on October 23rd. Journey through the third night of our four part event, telling the tale of Umbra and Penumbras' story. ",
							imageLabel(78408294981367), -- inferred equivalent call
							"We'll also be releasing a Hollow Crate later this month, filled to the brim with spooky skins. Stay tuned. "
						}
					}
				}
			}
		},
		{
			Name = "Bug Fixes and Changes",
			Content = {
				{
					Type = "Log",
					Props = {
						Points = {
							"Fixed tooltips incorrectly displaying tower names",
							"Fixed the Commander Umbra skin",
							"Added a Skip button to the tutorial",
							"Refactored Harvester and updated its visual effects"
						}
					}
				}
			}
		},
		{
			Name = "Balance Changes",
			Content = {
				towerChange("Necromancer", nil, {
					{
						Title = "Base Changes",
						Lines = {
							"<b>Damage:</b> <font color=\"rgb(80,255,130)\">15 → 16</font>",
							"<b>Cooldown:</b> <font color=\"rgb(80,255,130)\">1.2s → 1s</font>",
							"<b>Range:</b> <font color=\"rgb(80,255,130)\">23 → 26</font>",
							"<b>Soul Meter:</b> <font color=\"rgb(255,100,100)\">105 → 176</font>",
							"<b>Gravestone Build Zone:</b> <font color=\"rgb(80,255,130)\">6.5 → 7</font>",
							"<b>Detection:</b> <font color=\"rgb(255,255,127)\">Flying → Lead</font>"
						}
					},
					{
						Title = "Level 1 Changes",
						Lines = {
							"<b>Cost:</b> <font color=\"rgb(80,255,130)\">$3,950 → $3,400</font>",
							"<b>Damage:</b> <font color=\"rgb(80,255,130)\">20 → 25</font>",
							"<b>Cooldown:</b> <font color=\"rgb(80,255,130)\">1.1s → 1s</font>",
							"<b>Range:</b> <font color=\"rgb(80,255,130)\">23 → 26</font>",
							"<b>Soul Meter:</b> <font color=\"rgb(255,100,100)\">125 → 225</font>"
						}
					},
					{
						Title = "Level 2 Changes",
						Lines = {
							"<b>Cost:</b> <font color=\"rgb(255,100,100)\">$11,320 → $12,000</font>",
							"<b>Damage:</b> <font color=\"rgb(80,255,130)\">30 → 34</font>",
							"<b>Cooldown:</b> <font color=\"rgb(80,255,130)\">1.1s → 0.8s</font>",
							"<b>Range:</b> <font color=\"rgb(80,255,130)\">26 → 28</font>",
							"<b>Soul Meter:</b> <font color=\"rgb(255,100,100)\">180 → 442</font>"
						}
					},
					{
						Title = "Level 3 Changes",
						Lines = {
							"<b>Cost:</b> <font color=\"rgb(255,100,100)\">$26,650 → $40,000</font>",
							"<b>Damage:</b> <font color=\"rgb(80,255,130)\">45 → 80</font>",
							"<b>Cooldown:</b> <font color=\"rgb(80,255,130)\">0.8s → 0.7s</font>",
							"<b>Range:</b> <font color=\"rgb(80,255,130)\">28 → 32</font>",
							"<b>Soul Meter:</b> <font color=\"rgb(255,100,100)\">405 → 1,040</font>"
						}
					},
					{
						Title = "Level 4 Changes",
						Lines = {
							"<b>Cost:</b> <font color=\"rgb(255,100,100)\">$65,000 → $80,000</font>",
							"<b>Beam Damage (3 Targets):</b> <font color=\"rgb(80,255,130)\">28 → 42</font>",
							"<b>Beam Damage (2 Targets):</b> <font color=\"rgb(80,255,130)\">42 → 63</font>",
							"<b>Beam Damage (1 Target):</b> <font color=\"rgb(80,255,130)\">84 → 126</font>",
							"<b>Soul Meter:</b> <font color=\"rgb(255,100,100)\">1,620 → 2,730</font>",
							"<b>Detection Gained:</b> <font color=\"rgb(255,255,127)\">Lead → Flying</font>"
						}
					},
					{
						Title = "Gravestone Changes",
						Lines = {
							"<b>Explosion Max Hits:</b> <font color=\"rgb(80,255,130)\">3 → 1,000</font>",
							"<font color=\"rgb(80,255,130)\">Gravestone explosions now hit consistently.</font>"
						}
					},
					{
						Title = "Summon Changes",
						Lines = {
							"<b>Sword Skeleton Health:</b> <font color=\"rgb(80,255,130)\">120 → 125</font>",
							"<b>Sword Skeleton Damage:</b> <font color=\"rgb(80,255,130)\">24 → 25</font>",
							"<b>Giant Skeleton Health:</b> <font color=\"rgb(80,255,130)\">1,200 → 1,300</font>",
							"<font color=\"rgb(255,100,100)\">Giant Skeleton no longer has Hidden detection.</font>",
							"<font color=\"rgb(255,100,100)\">Giant Skeleton is now less likely to spawn from gravestones.</font>",
							"<b>Skeleton Knight Health:</b> <font color=\"rgb(80,255,130)\">235 → 300</font>",
							"<b>Skeleton Knight Damage:</b> <font color=\"rgb(255,100,100)\">87 → 70</font>",
							"<b>Hallow Guard Health:</b> <font color=\"rgb(80,255,130)\">2,000 → 2,500</font>",
							"<b>Executioner Skeleton Health:</b> <font color=\"rgb(80,255,130)\">3,000 → 3,500</font>",
							"<b>Executioner Skeleton Damage:</b> <font color=\"rgb(80,255,130)\">75 → 100</font>",
							"<b>Executioner Skeleton Cooldown:</b> <font color=\"rgb(255,100,100)\">6s → 8s</font>",
							"<b>Executioner Skeleton Speed:</b> <font color=\"rgb(255,255,127)\">2 → 1.6</font>"
						}
					}
				}),
				towerChange("EvolvedEnforcer", "Enforcer", {
					{
						Title = "Helicopter Reposition Changes",
						Lines = {
							"<b>Cost:</b> <font color=\"rgb(80,255,130)\">$2,500 → $500</font>",
							"<b>Cooldown:</b> <font color=\"rgb(80,255,130)\">90s → 60s</font>",
							"<b>Initial Cooldown:</b> <font color=\"rgb(80,255,130)\">90s → 25s</font>",
							"<b>Helicopter Speed:</b> <font color=\"rgb(80,255,130)\">20 → 60</font>"
						}
					},
					{
						Title = "SWAT Van Changes",
						Lines = {
							"<b>SWAT Van Speed:</b> <font color=\"rgb(255,255,127)\">7 → 4.5</font>",
							"<b>SWAT Van Gunner Speed:</b> <font color=\"rgb(255,255,127)\">7 → 4.5</font>"
						}
					}
				}),
				towerChange("Accelerator", nil, {
					{
						Title = "Charge Time Changes",
						Lines = {
							"<b>Levels 0-1 Charge Time:</b> <font color=\"rgb(80,255,130)\">6.5s → 5s</font>",
							"<b>Level 2 Charge Time:</b> <font color=\"rgb(80,255,130)\">5.5s → 4s</font>"
						}
					},
					{
						Title = "Upgrade Cost Changes",
						Lines = {
							"<b>Level 3 Cost:</b> <font color=\"rgb(80,255,130)\">$9,999 → $9,500</font>",
							"<b>Level 4 Cost:</b> <font color=\"rgb(80,255,130)\">$27,500 → $24,500</font>",
							"<b>Level 5 Cost:</b> <font color=\"rgb(80,255,130)\">$50,000 → $43,500</font>"
						}
					}
				})
			}
		}
	}
}