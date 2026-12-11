local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ImageCaption = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.News.ImageCaption)

return {
	UpdateName = "☣️ Saboteur Tower ⚠️",
	ImageId = 77241442932102,
	Sections = {
		{
			Name = "📜 Update Log:",
			Content = {
				{
					Type = "Log",
					Props = {
						HeaderName = "☠️ Polluted Wastelands II",
						HeaderSubject = "Return to the Wastelands once more — now with buffed enemies across the board and removed multiplayer HP scaling. Triumph the map to unlock the Saboteur tower in the shop!",
						Points = {}
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "☣️ Saboteur Tower",
						HeaderSubject = "A deadly poison tower that fires a toxic spread gun, slowing and melting enemies over time. At higher levels, unlock the Aggressive Toxins sabotage grenade — weakening enemies and forcing towers to focus fire on them. Unlock it in the shop by triumphing Polluted Wastelands II, or grab it via gamepass!",
						Points = { function(layoutOrder, p)
								return ImageCaption({
									Transparency = p.Transparency,
									LayoutOrder = layoutOrder,
									Image = 74221909542382
								})
							end }
					}
				},
				{
					Type = "GamepassButton",
					Props = { gamepassId = 1804464267 }
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "🎒 Revamped Inventory",
						HeaderSubject = "Your inventory just got a major glow-up! Save and swap entire loadouts on the fly, navigate with a cleaner layout, and manage your towers, skins, and consumables with a sleeker, snappier UX.",
						Points = {
							function(layoutOrder, p)
								return ImageCaption({
									Transparency = p.Transparency,
									LayoutOrder = layoutOrder,
									Image = 87335288759773
								})
							end,
							function(layoutOrder, p)
								return ImageCaption({
									Transparency = p.Transparency,
									LayoutOrder = layoutOrder,
									Image = 93341690351597,
									Text = "New crates!"
								})
							end
						}
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "🏙️ Brand New Lobby",
						HeaderSubject = "Step into a freshly rebuilt lobby! A new look, a new vibe, and a better place to hang out with friends between runs.",
						Points = { function(layoutOrder, p)
								return ImageCaption({
									Transparency = p.Transparency,
									LayoutOrder = layoutOrder,
									Image = 78208407202198
								})
							end }
					}
				}
			}
		},
		{
			Name = "🛠️ Game Changes:",
			Content = {
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Saboteur",
						Points = {
							"<b>Limit:</b> 8",
							"<b>Lvl 0 Price:</b> $575",
							"<b>Lvl 1 Price:</b> $550",
							"<b>Lvl 2 Price:</b> $1,475",
							"<b>Lvl 3 Price:</b> $5,150",
							"<b>Lvl 4 Price:</b> $15,115",
							"<b>Lvl 0 Damage:</b> 2",
							"<b>Lvl 1 Damage:</b> 2",
							"<b>Lvl 2 Damage:</b> 4",
							"<b>Lvl 3 Damage:</b> 7",
							"<b>Lvl 4 Damage:</b> 7",
							"<b>Lvl 0 Cooldown:</b> 1.2s",
							"<b>Lvl 1 Cooldown:</b> 1.2s",
							"<b>Lvl 2 Cooldown:</b> 1s",
							"<b>Lvl 3 Cooldown:</b> 0.9s",
							"<b>Lvl 4 Cooldown:</b> 0.65s",
							"<b>Lvl 0 Range:</b> 11.5",
							"<b>Lvl 1 Range:</b> 11.5",
							"<b>Lvl 2 Range:</b> 13.5",
							"<b>Lvl 3 Range:</b> 14.5",
							"<b>Lvl 4 Range:</b> 14.5",
							"<b>Lvl 0 Bullet Count:</b> 3",
							"<b>Lvl 1 Bullet Count:</b> 3",
							"<b>Lvl 2 Bullet Count:</b> 3",
							"<b>Lvl 3 Bullet Count:</b> 3",
							"<b>Lvl 4 Bullet Count:</b> 5",
							"<b>Lvl 0 Max Hits:</b> 1",
							"<b>Lvl 1 Max Hits:</b> 2",
							"<b>Lvl 2 Max Hits:</b> 2",
							"<b>Lvl 3 Max Hits:</b> 2",
							"<b>Lvl 4 Max Hits:</b> 3",
							"<b>Lvl 0 Slow Percent:</b> 10%",
							"<b>Lvl 1 Slow Percent:</b> 10%",
							"<b>Lvl 2 Slow Percent:</b> 10%",
							"<b>Lvl 3 Slow Percent:</b> 10%",
							"<b>Lvl 4 Slow Percent:</b> 15%",
							"<b>Lvl 0 Poison Damage:</b> 1",
							"<b>Lvl 1 Poison Damage:</b> 1",
							"<b>Lvl 2 Poison Damage:</b> 2",
							"<b>Lvl 3 Poison Damage:</b> 4",
							"<b>Lvl 4 Poison Damage:</b> 7",
							"<b>Lvl 0 Poison Length:</b> 4s",
							"<b>Lvl 1 Poison Length:</b> 4s",
							"<b>Lvl 2 Poison Length:</b> 5s",
							"<b>Lvl 3 Poison Length:</b> 5.5s",
							"<b>Lvl 4 Poison Length:</b> 7s",
							"<b>Lvl 0 Poison Tick Rate:</b> 0.9s",
							"<b>Lvl 1 Poison Tick Rate:</b> 0.9s",
							"<b>Lvl 2 Poison Tick Rate:</b> 0.9s",
							"<b>Lvl 3 Poison Tick Rate:</b> 0.6s",
							"<b>Lvl 4 Poison Tick Rate:</b> 0.4s",
							"Lvl 3 unlocks <b>Aggressive Toxins</b> active ability.",
							"<b>Ability Cooldown:</b> 120s",
							"<b>Ability Initial Cooldown:</b> 60s",
							"<b>Ability Cost:</b> $500",
							"<b>Ability Radius:</b> 3.5",
							"<b>Lvl 3 Ability Duration:</b> 3s",
							"<b>Lvl 3 Ability Damage Taken Debuff:</b> 10%",
							"<b>Lvl 4 Ability Duration:</b> 9s",
							"<b>Lvl 4 Ability Damage Taken Debuff:</b> 15%"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Hacker",
						Points = {
							"Enemies that have On Death abilities will correctly play their\nabilities when converted.",
							"Cloning Towers now respects the local placement limit of towers."
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Accelerator",
						Points = {
							"<b>Lvl 0 Cooldown:</b> 0.2s → <font color=\"rgb(100,255,100)\">0.22s</font>",
							"<b>Lvl 0 Range:</b> 20 → <font color=\"rgb(255,100,100)\">19</font>",
							"<b>Lvl 2 Range:</b> 22 → <font color=\"rgb(255,100,100)\">21</font>",
							"<b>Lvl 3 Range:</b> 22 → <font color=\"rgb(255,100,100)\">21</font>",
							"<b>Lvl 4 Range:</b> 24 → <font color=\"rgb(255,100,100)\">22.5</font>",
							"<b>Lvl 5 Range:</b> 26 → <font color=\"rgb(255,100,100)\">24</font>",
							"<b>Lvl 5 Price:</b> $60,000 → <font color=\"rgb(255,100,100)\">$55,000</font>",
							"<b>Lvl 5 Charge Time:</b> 6.5s → <font color=\"rgb(255,100,100)\">5.5s</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Archer",
						Points = {
							"<b>Lvl 0 Damage:</b> 4 → <font color=\"rgb(100,255,100)\">5</font>",
							"<b>Lvl 1 Damage:</b> 4 → <font color=\"rgb(100,255,100)\">5</font>",
							"<b>Lvl 2 Damage:</b> 6 → <font color=\"rgb(100,255,100)\">8</font>",
							"<b>Lvl 3 Damage:</b> 8 → <font color=\"rgb(100,255,100)\">10</font>",
							"<b>Lvl 5 Damage:</b> 35 → <font color=\"rgb(100,255,100)\">40</font>",
							"<b>Lvl 0 Cooldown:</b> 1.7s → <font color=\"rgb(255,100,100)\">1.6s</font>",
							"<b>Lvl 1 Cooldown:</b> 1.7s → <font color=\"rgb(255,100,100)\">1.4s</font>",
							"<b>Lvl 2 Cooldown:</b> 1.6s → <font color=\"rgb(255,100,100)\">1.4s</font>",
							"<b>Lvl 3 Cooldown:</b> 1.5s → <font color=\"rgb(255,100,100)\">1.4s</font>",
							"<b>Lvl 4 Cooldown:</b> 1.5s → <font color=\"rgb(255,100,100)\">1.2s</font>",
							"<b>Lvl 5 Cooldown:</b> 1.25s → <font color=\"rgb(255,100,100)\">1s</font>",
							"<b>Lvl 0 Range:</b> 16 → <font color=\"rgb(100,255,100)\">16.5</font>",
							"<b>Lvl 1 Range:</b> 19 → <font color=\"rgb(100,255,100)\">20</font>",
							"<b>Lvl 2 Range:</b> 19 → <font color=\"rgb(100,255,100)\">20</font>",
							"<b>Lvl 3 Range:</b> 22 → <font color=\"rgb(255,100,100)\">21</font>",
							"<b>Lvl 4 Range:</b> 23 → <font color=\"rgb(255,100,100)\">21</font>",
							"<b>Lvl 1 Price:</b> $100 → <font color=\"rgb(100,255,100)\">$250</font>",
							"<b>Lvl 2 Price:</b> $400 → <font color=\"rgb(100,255,100)\">$550</font>",
							"<b>Lvl 3 Price:</b> $1,000 → <font color=\"rgb(100,255,100)\">$1,250</font>",
							"<b>Lvl 4 Price:</b> $2,750 → <font color=\"rgb(100,255,100)\">$3,000</font>",
							"<b>Lvl 5 Price:</b> $8,575 → <font color=\"rgb(255,100,100)\">$8,500</font>",
							"<b>Lvl 3 Burn Damage:</b> 1 → <font color=\"rgb(100,255,100)\">3</font>",
							"<b>Lvl 4 Burn Damage:</b> 3 → <font color=\"rgb(100,255,100)\">5</font>",
							"<b>Lvl 5 Burn Damage:</b> 6 → <font color=\"rgb(100,255,100)\">14</font>",
							"<b>Lvl 3 Burn Tick:</b> 0.5s → <font color=\"rgb(100,255,100)\">1s</font>",
							"<b>Lvl 4 Burn Tick:</b> 0.5s → <font color=\"rgb(100,255,100)\">1s</font>",
							"<b>Lvl 5 Burn Tick:</b> 0.5s → <font color=\"rgb(100,255,100)\">1s</font>",
							"<b>Lvl 4 Burn Time:</b> 3s → <font color=\"rgb(100,255,100)\">4s</font>",
							"<b>Lvl 4 Max Hits:</b> 4 → 4",
							"<b>Lvl 5 Max Hits:</b> 6 → <font color=\"rgb(100,255,100)\">8</font>",
							"<b>Lvl 4 Stun Time:</b> 0.3s → <font color=\"rgb(255,100,100)\">0s</font>",
							"<b>Lvl 5 Stun Time:</b> 0.45s → <font color=\"rgb(255,100,100)\">0.15s</font>",
							"<b>Lvl 4 Explosive Damage:</b> 35 → <font color=\"rgb(255,100,100)\">25</font>",
							"<b>Lvl 5 Explosive Damage:</b> 35 → <font color=\"rgb(100,255,100)\">45</font>",
							"<b>Lvl 4 Explosive Radius:</b> 5 → <font color=\"rgb(255,100,100)\">2</font>",
							"<b>Lvl 5 Explosive Radius:</b> 5 → <font color=\"rgb(255,100,100)\">2.5</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Commando",
						Points = {
							"<b>Lvl 0 Price:</b> $2,350 → <font color=\"rgb(255,100,100)\">$2,150</font>",
							"<b>Lvl 2 Price:</b> $3,250 → <font color=\"rgb(255,100,100)\">$2,850</font>",
							"<b>Lvl 3 Price:</b> $8,500 → <font color=\"rgb(255,100,100)\">$8,115</font>",
							"<b>Lvl 4 Price:</b> $18,000 → <font color=\"rgb(100,255,100)\">$25,000</font>",
							"<b>Lvl 0 Range:</b> 13 → <font color=\"rgb(100,255,100)\">16</font>",
							"<b>Lvl 2 Range:</b> 14.5 → <font color=\"rgb(100,255,100)\">17.5</font>",
							"<b>Lvl 3 Range:</b> 16 → <font color=\"rgb(100,255,100)\">17.5</font>",
							"<b>Lvl 4 Range:</b> 17 → <font color=\"rgb(100,255,100)\">20</font>",
							"<b>Lvl 1 Cooldown:</b> 0.15s → <font color=\"rgb(255,100,100)\">0.14s</font>",
							"<b>Lvl 2 Cooldown:</b> 0.15s → <font color=\"rgb(255,100,100)\">0.14s</font>",
							"<b>Lvl 3 Cooldown:</b> 0.13s → <font color=\"rgb(100,255,100)\">0.14s</font>",
							"<b>Lvl 4 Cooldown:</b> 0.13s → <font color=\"rgb(255,100,100)\">0.1s</font>",
							"<b>Lvl 2 Burst Cooldown:</b> 0.15s → <font color=\"rgb(255,100,100)\">0.14s</font>",
							"<b>Lvl 3 Burst Cooldown:</b> 0.13s → <font color=\"rgb(100,255,100)\">0.14s</font>",
							"<b>Lvl 4 Burst Cooldown:</b> 0.13s → <font color=\"rgb(255,100,100)\">0.1s</font>",
							"<b>Lvl 0 Reload Time:</b> 3s → <font color=\"rgb(255,100,100)\">2.25s</font>",
							"<b>Lvl 3 Damage:</b> 15 → <font color=\"rgb(100,255,100)\">16</font>",
							"<b>Lvl 4 Damage:</b> 24 → <font color=\"rgb(100,255,100)\">28</font>",
							"<b>Lvl 3 Missile Damage:</b> 100 → <font color=\"rgb(100,255,100)\">275</font>",
							"<b>Lvl 4 Missile Damage:</b> 125 → <font color=\"rgb(100,255,100)\">325</font>",
							"<b>Lvl 3 Missile Explosion Radius:</b> 4 → <font color=\"rgb(255,100,100)\">1.5</font>",
							"<b>Lvl 4 Missile Explosion Radius:</b> 6 → <font color=\"rgb(255,100,100)\">1.5</font>",
							"<b>Lvl 3 Missile Expire Time:</b> 360s → <font color=\"rgb(255,100,100)\">80s</font>",
							"<b>Lvl 4 Missile Expire Time:</b> 360s → <font color=\"rgb(255,100,100)\">80s</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "DJ Booth",
						Points = {
							"<b>Purple Track Slow Duration — Lvl 3:</b> 6s → <font color=\"rgb(255,100,100)\">5s</font>",
							"<b>Purple Track Base Slow Debuff — Lvl 3:</b> 20 → <font color=\"rgb(255,100,100)\">10</font>",
							"<b>Purple Track Base Slow Debuff — Lvl 4:</b> 20 → <font color=\"rgb(255,100,100)\">10</font>",
							"<b>Purple Track Max Slow Debuff — Lvl 3:</b> 40 → <font color=\"rgb(255,100,100)\">25</font>",
							"<b>Purple Track Max Slow Debuff — Lvl 4:</b> 40 → <font color=\"rgb(255,100,100)\">30</font>",
							"<b>Red Track Damage — Lvl 3:</b> 15 → <font color=\"rgb(100,255,100)\">20</font>",
							"<b>Red Track Damage — Lvl 4:</b> 24 → <font color=\"rgb(100,255,100)\">50</font>",
							"<b>Red Track Damage — Lvl 5:</b> 50 → <font color=\"rgb(100,255,100)\">75</font>",
							"<b>Red Track Base Defense Melt — Lvl 3:</b> 3 → <font color=\"rgb(255,100,100)\">2</font>",
							"<b>Red Track Defense Melt Per Tower — Lvl 3:</b> 1 → <font color=\"rgb(255,100,100)\">0.25</font>",
							"<b>Red Track Defense Melt Per Tower — Lvl 4:</b> 1 → <font color=\"rgb(255,100,100)\">0.25</font>",
							"<b>Red Track Max Defense Melt — Lvl 3:</b> 12 → <font color=\"rgb(255,100,100)\">10</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Military Base",
						Points = {
							"<b>Lvl 0 Humvee Spawn Rate:</b> 50 → <font color=\"rgb(255,100,100)\">45</font>",
							"<b>Lvl 0 Humvee Health:</b> 50 → <font color=\"rgb(100,255,100)\">60</font>",
							"<b>Lvl 2 Humvee Health:</b> 80 → <font color=\"rgb(100,255,100)\">100</font>",
							"<b>Lvl 2 Humvee Speed:</b> 6 → <font color=\"rgb(100,255,100)\">8</font>",
							"<b>Lvl 3 Humvee Damage:</b> 3 → <font color=\"rgb(100,255,100)\">4</font>",
							"<b>Lvl 3 Humvee Speed:</b> 5.5 → <font color=\"rgb(255,100,100)\">5</font>",
							"<b>Lvl 5 Railgun Tank Explosion Damage:</b> 100 → <font color=\"rgb(255,100,100)\">75</font>",
							"<b>Lvl 5 Railgun Tank Explosion Cooldown:</b> 3s → <font color=\"rgb(255,100,100)\">2s</font>",
							"<b>Lvl 5 Railgun Tank Speed:</b> 5.5 → <font color=\"rgb(255,100,100)\">5</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Swarmer",
						Points = {
							"<b>Lvl 2 Cooldown:</b> 1s → <font color=\"rgb(100,255,100)\">1.2s</font>",
							"<b>Lvl 3 Cooldown:</b> 2s → <font color=\"rgb(255,100,100)\">1.5s</font>",
							"<b>Lvl 4 Cooldown:</b> 1.6s → <font color=\"rgb(255,100,100)\">1.25s</font>",
							"<b>Lvl 5 Cooldown:</b> 1.2s → <font color=\"rgb(100,255,100)\">1.25s</font>",
							"<b>Lvl 1 Bee Damage:</b> 2 → <font color=\"rgb(100,255,100)\">3</font>",
							"<b>Lvl 2 Bee Damage:</b> 2 → <font color=\"rgb(100,255,100)\">3</font>",
							"<b>Lvl 3 Bee Damage:</b> 2 → <font color=\"rgb(100,255,100)\">3</font>",
							"<b>Lvl 1 Bee Tick:</b> 1.25s → <font color=\"rgb(255,100,100)\">1s</font>",
							"<b>Lvl 1 Bee Duration:</b> 4s → <font color=\"rgb(255,100,100)\">2.1s</font>",
							"<b>Lvl 2 Bee Duration:</b> 4.5s → <font color=\"rgb(255,100,100)\">4.1s</font>",
							"<b>Lvl 3 Bee Grenade Damage:</b> 50 → <font color=\"rgb(255,100,100)\">30</font>",
							"<b>Lvl 4 Bee Grenade Damage:</b> 75 → <font color=\"rgb(255,100,100)\">70</font>",
							"<b>Lvl 1 Max Stacks:</b> 5 → <font color=\"rgb(255,100,100)\">3</font>",
							"<b>Lvl 2 Max Stacks:</b> 10 → <font color=\"rgb(255,100,100)\">6</font>",
							"<b>Lvl 3 Max Stacks:</b> 20 → <font color=\"rgb(255,100,100)\">12</font>",
							"<b>Lvl 5 Max Stacks:</b> 40 → <font color=\"rgb(255,100,100)\">30</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Tesla",
						Points = {
							"Changed Smite functionality. Is now based on hits dealt rather\nthan damage dealt.",
							"<b>Lvl 0 Price:</b> $2,500 → <font color=\"rgb(255,100,100)\">$2,000</font>",
							"<b>Lvl 2 Price:</b> $8,400 → <font color=\"rgb(100,255,100)\">$8,888</font>",
							"<b>Lvl 4 Price:</b> $50,001 → <font color=\"rgb(255,100,100)\">$44,001</font>",
							"<b>Lvl 0 Damage:</b> 20 → <font color=\"rgb(255,100,100)\">15</font>",
							"<b>Lvl 1 Damage:</b> 25 → <font color=\"rgb(255,100,100)\">20</font>",
							"<b>Lvl 2 Damage:</b> 40 → <font color=\"rgb(255,100,100)\">20</font>",
							"<b>Lvl 3 Damage:</b> 84 → <font color=\"rgb(255,100,100)\">20</font>",
							"<b>Lvl 4 Damage:</b> 105 → <font color=\"rgb(255,100,100)\">20</font>",
							"<b>Lvl 1 Cooldown:</b> 2.25s → <font color=\"rgb(255,100,100)\">2s</font>",
							"<b>Lvl 1 Range:</b> 16 → <font color=\"rgb(100,255,100)\">17</font>",
							"<b>Lvl 2 Range:</b> 16.5 → <font color=\"rgb(100,255,100)\">18.5</font>",
							"<b>Lvl 4 Range:</b> 17.5 → <font color=\"rgb(100,255,100)\">20</font>",
							"<b>Lvl 2 Max Hits:</b> 7 → <font color=\"rgb(255,100,100)\">5</font>",
							"<b>Lvl 3 Max Hits:</b> 7 → <font color=\"rgb(255,100,100)\">6</font>",
							"<b>Lvl 4 Max Hits:</b> 12 → <font color=\"rgb(255,100,100)\">8</font>",
							"<b>Lvl 0 Shock Time:</b> 0.5s → <font color=\"rgb(255,100,100)\">0.2s</font>",
							"<b>Lvl 1 Shock Time:</b> 0.5s → <font color=\"rgb(255,100,100)\">0.25s</font>",
							"<b>Lvl 2 Shock Time:</b> 0.6s → <font color=\"rgb(255,100,100)\">0.25s</font>",
							"<b>Lvl 3 Shock Time:</b> 0.45s → <font color=\"rgb(255,100,100)\">0.25s</font>",
							"<b>Lvl 4 Shock Time:</b> 0.55s → <font color=\"rgb(255,100,100)\">0.3s</font>",
							"<b>Lvl 0 Chain Range:</b> 30 → <font color=\"rgb(255,100,100)\">12</font>",
							"<b>Lvl 1 Chain Range:</b> 30 → <font color=\"rgb(255,100,100)\">12</font>",
							"<b>Lvl 2 Chain Range:</b> 30 → <font color=\"rgb(255,100,100)\">16</font>",
							"<b>Lvl 3 Chain Range:</b> 30 → <font color=\"rgb(255,100,100)\">16</font>",
							"<b>Lvl 4 Chain Range:</b> 30 → <font color=\"rgb(255,100,100)\">20</font>",
							"<b>Lvl 2 Smite Radius:</b> 2 → <font color=\"rgb(100,255,100)\">5</font>",
							"<b>Lvl 3 Smite Radius:</b> 2 → <font color=\"rgb(100,255,100)\">5.5</font>",
							"<b>Lvl 4 Smite Radius:</b> 2.5 → <font color=\"rgb(100,255,100)\">7</font>",
							"<b>Lvl 2 Smite Charge:</b> 1,400 → <font color=\"rgb(255,100,100)\">5</font>",
							"<b>Lvl 3 Smite Charge:</b> 2,250 → <font color=\"rgb(255,100,100)\">4</font>",
							"<b>Lvl 4 Smite Charge:</b> 4,900 → <font color=\"rgb(255,100,100)\">3</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Turret",
						Points = {
							"Lead detection moved to Lvl 1.",
							"<b>Lvl 0 Price:</b> $8,250 → <font color=\"rgb(100,255,100)\">$8,750</font>",
							"<b>Lvl 1 Price:</b> $3,250 → <font color=\"rgb(255,100,100)\">$2,750</font>",
							"<b>Lvl 5 Price:</b> $75,000 → <font color=\"rgb(255,100,100)\">$65,000</font>",
							"<b>Lvl 1 Cooldown:</b> 0.3s → <font color=\"rgb(100,255,100)\">0.4s</font>",
							"<b>Lvl 2 Cooldown:</b> 0.3s → <font color=\"rgb(255,100,100)\">0.26s</font>",
							"<b>Lvl 0 Damage:</b> 20 → <font color=\"rgb(100,255,100)\">24</font>",
							"<b>Lvl 1 Damage:</b> 20 → <font color=\"rgb(100,255,100)\">30</font>",
							"<b>Lvl 0 Range:</b> 15 → <font color=\"rgb(100,255,100)\">18</font>",
							"<b>Lvl 1 Range:</b> 20 → <font color=\"rgb(255,100,100)\">18</font>",
							"<b>Lvl 2 Range:</b> 20 → <font color=\"rgb(100,255,100)\">22</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Warlock",
						Points = {
							"Lead Detection added at Lvl 5.",
							"<b>Lvl 4 Price:</b> $22,500 → <font color=\"rgb(255,100,100)\">$20,000</font>",
							"<b>Lvl 5 Price:</b> $32,500 → <font color=\"rgb(255,100,100)\">$30,000</font>",
							"<b>Lvl 4 Bleed Stack:</b> 2 → <font color=\"rgb(100,255,100)\">3</font>",
							"<b>Lvl 4 Bleed Tick:</b> 1s → <font color=\"rgb(100,255,100)\">1.8s</font>",
							"<b>Lvl 5 Bleed Tick:</b> 1s → <font color=\"rgb(100,255,100)\">1.8s</font>"
						}
					}
				}
			}
		}
	}
}