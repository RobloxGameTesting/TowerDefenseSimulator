local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ImageCaption = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.News.ImageCaption)

local function imageLabel(image, text) -- 4 equivalent calls inferred from this helper
	return function(layoutOrder, p)
		return ImageCaption({
			Transparency = p.Transparency,
			LayoutOrder = layoutOrder,
			Image = image,
			Text = text
		})
	end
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
	UpdateName = "Solar Requiem - Night IV",
	ImageId = 77255085601469,
	Sections = {
		{
			Name = "Solar Requiem - Night IV",
			Content = {
				{
					Type = "Log",
					Props = {
						HeaderName = "Solar Requiem - Night IV",
						HeaderSubject = "The finale has arrived! The four-night event is coming to a close, and we’re so excited to share with you all the conclusion of the Solar Eclipse storyline. We’ll be bringing back some classic and beloved enemies, alongside introducing new enemies for you all. ",
						Points = {
							"Test your might in this final battle at the summit of Totality Tower. ",
							imageLabel(99363720741095), -- inferred equivalent call
							"Thank you for participating of Solar Requiem Night IV. We can’t wait for you to experience the finale."
						}
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "Star Cannon On-Sale Now!",
						HeaderSubject = "",
						Points = {
							"Star Cannon is a large cliff tower that charges up over a period of time to fire an extremely powerful explosive shot. Enemies drop batteries, which you can pick up to charge the cannon faster, to maximize this tower’s utility. The Star Cannon must be fired manually, so use it wisely! ",
							imageLabel( -- inferred equivalent call
								109084844642963,
								"As an alternative to purchasing – you’re able to earn the Star Cannon by clearing all 4 nights on Hard"
							)
						}
					}
				},
				{
					Type = "GamepassButton",
					Props = { gamepassId = 2060357235 }
				},
				towerChange("Star Cannon", nil, {
					{
						Title = "General Stats",
						Lines = {
							"<b>Placement Cost:</b> $20,210",
							"<b>Tower Limit:</b> 1",
							"<b>Placement Type:</b> Cliff",
							"<b>Firing Windup:</b> 1.5s",
							"<b>Charge per Battery:</b> 2s",
							"<b>Immunities:</b> Stun and Freeze",
							"<b>Damage Scaling:</b> Increases with the square of the charge percentage.",
							"<b>Full-charge Time:</b> Natural charging only; excludes firing and rebooting."
						}
					},
					{
						Title = "Level 0 Stats",
						Lines = {
							"<b>Base Damage:</b> 200",
							"<b>Full-charge Damage:</b> 4,000",
							"<b>Full-charge Time:</b> 30s",
							"<b>Range:</b> 90",
							"<b>Explosion Radius:</b> 2.5",
							"<b>Max Hits:</b> 3",
							"<b>Battery Drop Chance:</b> 10% while charging",
							"<b>Detection:</b> Flying and Lead"
						}
					},
					{
						Title = "Level 1: Solar-Flare Batteries",
						Lines = {
							"<b>Cost:</b> $9,001",
							"<b>Base Damage:</b> 300",
							"<b>Full-charge Damage:</b> 5,500",
							"<b>Full-charge Time:</b> 30s",
							"<b>Range:</b> 90",
							"<b>Explosion Radius:</b> 2.5",
							"<b>Max Hits:</b> 3",
							"<b>Full-charge Stun:</b> 1s (non-boss enemies)",
							"<b>Battery Drop Chance:</b> 10% while charging",
							"<b>Detection:</b> Flying and Lead"
						}
					},
					{
						Title = "Level 2: Eclipsed Crew",
						Lines = {
							"<b>Cost:</b> $29,001",
							"<b>Base Damage:</b> 500",
							"<b>Full-charge Damage:</b> 15,000",
							"<b>Full-charge Time:</b> 45s",
							"<b>Range:</b> 90",
							"<b>Explosion Radius:</b> 3",
							"<b>Max Hits:</b> 3",
							"<b>Full-charge Stun:</b> 2s (non-boss enemies)",
							"<b>Battery Drop Chance:</b> 15% while charging",
							"<b>Detection:</b> Flying and Lead"
						}
					},
					{
						Title = "Level 3: Lunar Charges",
						Lines = {
							"<b>Cost:</b> $80,000",
							"<b>Base Damage:</b> 2,000",
							"<b>Full-charge Damage:</b> 45,000",
							"<b>Full-charge Time:</b> 60s",
							"<b>Range:</b> 90",
							"<b>Explosion Radius:</b> 3",
							"<b>Max Hits:</b> 3",
							"<b>Full-charge Stun:</b> 4s (non-boss enemies)",
							"<b>Battery Drop Chance:</b> 15% while charging",
							"<b>Detection:</b> Flying, Lead, and Hidden"
						}
					},
					{
						Title = "Level 4: Shot of the Century",
						Lines = {
							"<b>Cost:</b> $240,000",
							"<b>Base Damage:</b> 5,000",
							"<b>Full-charge Damage:</b> 140,000",
							"<b>Full-charge Time:</b> 70s",
							"<b>Range:</b> 90",
							"<b>Explosion Radius:</b> 5",
							"<b>Max Hits:</b> 6",
							"<b>Full-charge Stun:</b> 4s",
							"<b>Full-charge Boss Stun:</b> 4s",
							"<b>Battery Drop Chance:</b> 15% while charging",
							"<b>Detection:</b> Flying, Lead, and Hidden"
						}
					}
				}),
				{
					Type = "Commerce",
					Props = {
						Content = {
							{
								Type = "Log",
								Props = {
									HeaderName = "Umbra Plushie On Sale Now!",
									HeaderSubject = "",
									Points = {
										"In celebration of the Solar Requiem event – we’ve collaborated with Juniper Creates to bring back the beloved Umbra Plushie. You’ll see the option to purchase this through Shopify in our brand new Merch section of our Matchmaking menu. ",
										imageLabel(76187172048491) -- inferred equivalent call
									}
								}
							}
						}
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "Looking Ahead…",
						HeaderSubject = "",
						Points = {
							"Here’s a sneak peek at Time Dilator, dropping next Friday, November 6th. Be there on time!",
							imageLabel(125059293554930) -- inferred equivalent call
						}
					}
				},
				{
					Type = "EventButton",
					Props = { eventId = "1132324507562934895" }
				}
			}
		},
		{
			Name = "Gameplay Changes",
			Content = {
				{
					Type = "Log",
					Props = {
						Points = {
							"Nights 2 & 3 have been adjusted for Lightbringer achievement and crate rewards have been buffed to compensate",
							"Fixed Slasher Bleed effect not respecting timescale"
						}
					}
				}
			}
		},
		{
			Name = "Balance Changes",
			Content = {
				towerChange("Engineer", nil, {
					{
						Title = "Level 4 Changes",
						Lines = { "<b>Damage:</b> <font color=\"rgb(80,255,130)\">30 → 33</font>" }
					},
					{
						Title = "Level 6 Changes",
						Lines = {
							"<b>War Machine Sentry Explosion Damage:</b> <font color=\"rgb(80,255,130)\">60 → 75</font>",
							"<b>War Machine Sentry Explosion Radius:</b> <font color=\"rgb(255,100,100)\">5 → 3</font>",
							"<font color=\"rgb(80,255,130)\">War Machine sentry explosion damage is now consistent.</font>"
						}
					}
				}),
				towerChange("Firework Technician", nil, {
					{
						Title = "General Changes",
						Lines = { "<font color=\"rgb(255,100,100)\">Detection Grant now only grants hidden detection; no longer grants lead or flying detection.</font>" }
					},
					{
						Title = "Base Changes",
						Lines = {
							"<b>Firework Damage:</b> <font color=\"rgb(80,255,130)\">5 → 6</font>",
							"<b>Firework Burn Damage:</b> <font color=\"rgb(80,255,130)\">1 → 2</font>"
						}
					},
					{
						Title = "Level 1 Changes",
						Lines = {
							"<b>Detection Buff Duration:</b> <font color=\"rgb(80,255,130)\">10s → 20s</font>",
							"<b>Firework Damage:</b> <font color=\"rgb(80,255,130)\">10 → 12</font>",
							"<b>Firework Burn Damage:</b> <font color=\"rgb(80,255,130)\">2 → 3</font>"
						}
					},
					{
						Title = "Level 2 Changes",
						Lines = {
							"<b>Detection Buff Duration:</b> <font color=\"rgb(80,255,130)\">15s → 30s</font>",
							"<b>Firework Damage:</b> <font color=\"rgb(80,255,130)\">20 → 24</font>",
							"<b>Firework Burn Damage:</b> <font color=\"rgb(80,255,130)\">2 → 3</font>"
						}
					},
					{
						Title = "Level 3 Changes",
						Lines = {
							"<b>Detection Buff Duration:</b> <font color=\"rgb(80,255,130)\">15s → 30s</font>",
							"<b>Firework Damage:</b> <font color=\"rgb(80,255,130)\">30 → 35</font>",
							"<b>Firework Burn Damage:</b> <font color=\"rgb(80,255,130)\">4 → 5</font>"
						}
					},
					{
						Title = "Level 4 Changes",
						Lines = {
							"<b>Detection Buff Duration:</b> <font color=\"rgb(80,255,130)\">20s → 60s</font>",
							"<b>Firework Damage:</b> <font color=\"rgb(80,255,130)\">45 → 55</font>",
							"<b>Firework Burn Damage:</b> <font color=\"rgb(80,255,130)\">7 → 9</font>"
						}
					}
				}),
				towerChange("Ranger", nil, {
					{
						Title = "Base Changes",
						Lines = {
							"<b>Range:</b> <font color=\"rgb(80,255,130)\">70 → 100</font>",
							"<font color=\"rgb(80,255,130)\">Now detects lead enemies from Level 0 (previously Level 2).</font>"
						}
					},
					{
						Title = "Level 2 Changes",
						Lines = { "<b>Range Buff:</b> <font color=\"rgb(80,255,130)\">10% → 20%</font>" }
					},
					{
						Title = "Level 4 Changes",
						Lines = {
							"<b>Damage:</b> <font color=\"rgb(255,100,100)\">875 → 700</font>",
							"<b>Explosion Damage:</b> <font color=\"rgb(80,255,130)\">375 → 700</font>",
							"<b>Explosion Radius:</b> <font color=\"rgb(255,100,100)\">5 → 2.5</font>",
							"<b>Max Explosion Hits:</b> <font color=\"rgb(255,100,100)\">3 → 1</font>"
						}
					}
				}),
				towerChange("Slasher", nil, {
					{
						Title = "Level 2 and Above Changes",
						Lines = {
							"<b>Max Bleed Stacks:</b> <font color=\"rgb(255,100,100)\">450 → 400</font>",
							"<b>Bleed Health Scaling Exponent:</b> <font color=\"rgb(255,100,100)\">0.23 → 0.22</font>"
						}
					},
					{
						Title = "Level 2 Changes",
						Lines = {
							"<b>Bleed Stacks per Hit:</b> <font color=\"rgb(255,100,100)\">13 → 10</font>",
							"<b>Critical Damage Multiplier:</b> <font color=\"rgb(80,255,130)\">2.1x → 3x</font>"
						}
					},
					{
						Title = "Level 3 Changes",
						Lines = {
							"<b>Bleed Stacks per Hit:</b> <font color=\"rgb(255,100,100)\">22 → 18</font>",
							"<b>Critical Damage Multiplier:</b> <font color=\"rgb(80,255,130)\">2.5x → 4x</font>"
						}
					},
					{
						Title = "Level 4 Changes",
						Lines = { "<b>Bleed Stacks per Hit:</b> <font color=\"rgb(255,100,100)\">45 → 40</font>" }
					}
				})
			}
		}
	}
}