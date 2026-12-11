local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ImageCaption = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.News.ImageCaption)

return {
	UpdateName = "🏹 Archer Update 🏹",
	ImageId = 92778251073731,
	Sections = {
		{
			Name = "📜 Update Log:",
			Content = {
				{
					Type = "Log",
					Props = {
						HeaderName = "❄️ Operation I.C.E ❄️",
						Points = { "The Operation I.C.E event has ended!" }
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "🏹 Archer Mini-Rework 🏹",
						Points = {
							"Archer now unlocks the ability to equip one of three different ammo types (Flame Arrows, Shock Arrows, Explosive Arrows). Gives the tower extra utility and the ability to adapt to different enemies and scenarios. Has strong early to mid-game capabilities.",
							"Flame Arrows apply damage overtime",
							"Shock Arrows apply stun",
							"Explosive Arrows deal AOE damage",
							function(layoutOrder, p)
								return ImageCaption({
									Transparency = p.Transparency,
									LayoutOrder = layoutOrder,
									Image = 91463346837490,
									Text = "Unlock and equip different ammo arrow types"
								})
							end
						}
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "🧟 Necromancer Mini-Rework 🧟",
						Points = { "Necromancer got fixed to have greater consistency with summoning stronger minions at higher levels, level 4's basic attack can either target up to 3 different enemies or can stack on a single target for extra damage if not enough targets are in it's range, and the tower has been buffed to match the power of other Hardcore towers. Has strong late-game defensive capabilities with its minions." }
					}
				},
				{
					Type = "Log",
					Props = { HeaderName = "New Content Creator Skin 🔥", Points = {} }
				},
				{
					Type = "Items",
					Props = {
						Items = {
							{
								Type = "tower",
								Name = "Brawler",
								Skin = "Jordan",
								Details = "Jordan"
							}
						}
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "🔥 Next Week 🔥",
						Points = { "Pizza Party Mini-Rework", "...keep an eye on our socials for more info! 📢" }
					}
				}
			}
		},
		{
			Name = "🔨 Game Changes:",
			Content = {
				{
					Type = "Log",
					Props = {
						Minimize = 0.5,
						SubjectName = "Small Changes",
						Points = {
							"Fixed Electroshocker not damaging lead",
							"Fixed flying detection not working on pyromancer",
							"Fixed flying detection not working on cryomancer",
							"Fixed Hardcore tower prices not reflecting scaled pricing",
							"Fixed damage numbers not appearing",
							"Fixed incorrect damage type colors",
							"Fixed Electroshocker's Energy damage type",
							"Fixed Beach Minigunner arms",
							"Fixed Cryptid Freezer upgraded weapons",
							"Fixed Plushie Accelerator low fps idle animation",
							"Removed Different Trap ranges from Trapper",
							"Added spawn type limits to Necromancer summon",
							"Updated Necromancer's max level damage to scale with number of\ntargets",
							"Fixes made to make burst towers more consistent with triggering\nfireworks buff",
							"Fixed where you can be softlocked by doing the New Year quest again",
							"Fixed brawler stacking",
							"Fixed dialog setting",
							"Necromancer's category has been moved to Hardcore"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Archer",
						Points = {
							"Level 3: Unlock Flame Arrows",
							"Level 4: Unlock Shock Arrows",
							"Level 5: Unlock Explosive Arrows",
							"Level 0 Cost: 600 → <font color=\"rgb(255,100,100)\">400</font>",
							"Level 1 Cost: 100 → <font color=\"rgb(255,100,100)\">50</font>",
							"Level 2 Cost: 700 → <font color=\"rgb(255,100,100)\">400</font>",
							"Level 3 Cost: 1500 → <font color=\"rgb(255,100,100)\">800</font>",
							"Level 4 Cost: 3000 → <font color=\"rgb(255,100,100)\">2375</font>",
							"Level 0 Range: 20 → <font color=\"rgb(255,100,100)\">18</font>",
							"Level 1 Range: 22 → <font color=\"rgb(255,100,100)\">19</font>",
							"Level 2 Range: 22 → <font color=\"rgb(255,100,100)\">19</font>",
							"Level 4 Range: 24 → <font color=\"rgb(255,100,100)\">23</font>",
							"Level 5 Range: 26 → <font color=\"rgb(255,100,100)\">24</font>",
							"Level 0 Cooldown: 2.5 → <font color=\"rgb(255,100,100)\">1.7 Sec</font>",
							"Level 1 Cooldown: 2 → <font color=\"rgb(255,100,100)\">1.7 Sec</font>",
							"Level 2 Cooldown: 2.25 → <font color=\"rgb(255,100,100)\">1.6 Sec</font>",
							"Level 3 Cooldown: 2.25 → <font color=\"rgb(255,100,100)\">1.5 Sec</font>",
							"Level 5 Cooldown: 1.5 → <font color=\"rgb(255,100,100)\">1.25 Sec</font>",
							"Level 2 Damage: 8 → <font color=\"rgb(255,100,100)\">6</font>",
							"Level 3 Damage: 10 → <font color=\"rgb(255,100,100)\">8</font>",
							"Level 4 Damage: 20 → <font color=\"rgb(255,100,100)\">16</font>",
							"Level 2 Max Hits: 2 → <font color=\"rgb(100,255,100)\">3</font>",
							"Level 3 Flame Arrow Max Hits: 5 → <font color=\"rgb(255,100,100)\">3</font>",
							"Level 4 Flame Arrow Max Hits: 5 → <font color=\"rgb(255,100,100)\">4</font>",
							"Level 5 Flame Arrow Max Hits: 8 → <font color=\"rgb(255,100,100)\">6</font>",
							"Level 3 Burn Damage: 1",
							"Level 4 Burn Damage: 2",
							"Level 5 Burn Damage: 4",
							"Level 3 Burn Duration: 2 Sec",
							"Level 4 Burn Duration: 3 Sec",
							"Level 5 Burn Duration: 4 Sec",
							"Flame Arrow Burn Tick Rate: 0.5 Sec",
							"Level 4 Shock Arrow Max Hits: 3",
							"Level 5 Shock Arrow Max Hits: 5",
							"Level 4 Stun Time: 0.25 Sec",
							"Level 5 Stun Time: 0.3 Sec",
							"Level 5 Explosive Arrow Max Hits: 1",
							"Level 5 Explosion Radius: 5",
							"Level 5 Explosion Damage: 48"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Mortar",
						Points = {
							"Tower Limit: 4 → <font color=\"rgb(100,255,100)\">5</font>",
							"Level 0 Cost: 1000 → <font color=\"rgb(255,100,100)\">900</font>",
							"Level 1 Cost: 600 → <font color=\"rgb(255,100,100)\">325</font>",
							"Level 2 Cost: 1300 → <font color=\"rgb(100,255,100)\">1400</font>",
							"Level 3 Cost: 3200 → <font color=\"rgb(100,255,100)\">3500</font>",
							"Level 4 Cost: 8500 → <font color=\"rgb(100,255,100)\">10000</font>",
							"Level 5 Cost: 20000 → <font color=\"rgb(100,255,100)\">22500</font>",
							"Level 0 Cooldown: 5 → <font color=\"rgb(255,100,100)\">4</font>",
							"Level 1 Cooldown: 4.5 → <font color=\"rgb(255,100,100)\">3</font>",
							"Level 2 Cooldown: 4 → <font color=\"rgb(255,100,100)\">3</font>",
							"Level 3 Cooldown: 4 → <font color=\"rgb(255,100,100)\">3</font>",
							"Level 4 Cooldown: 3.5 → <font color=\"rgb(255,100,100)\">3</font>",
							"Level 5 Cooldown: 3.5 → <font color=\"rgb(255,100,100)\">3</font>",
							"Level 0 Range: 22 → <font color=\"rgb(255,100,100)\">20</font>",
							"Level 1 Range: 24 → <font color=\"rgb(255,100,100)\">20</font>",
							"Level 3 Range: 28 → <font color=\"rgb(255,100,100)\">27</font>",
							"Level 4 Range: 30 → <font color=\"rgb(255,100,100)\">27</font>",
							"Level 5 Range: 35 → <font color=\"rgb(255,100,100)\">30</font>",
							"Level 3 Damage: 55 → <font color=\"rgb(255,100,100)\">50</font>",
							"Level 4 Damage: 125 → <font color=\"rgb(255,100,100)\">120</font>",
							"Level 5 Damage: 250 → <font color=\"rgb(255,100,100)\">200</font>",
							"Level 0 Explosion Radius: 5 → <font color=\"rgb(100,255,100)\">6</font>",
							"Level 1 Explosion Radius: 5 → <font color=\"rgb(100,255,100)\">6</font>",
							"Level 2 Explosion Radius: 6.5 → <font color=\"rgb(100,255,100)\">7.5</font>",
							"Level 3 Explosion Radius: 6.5 → <font color=\"rgb(100,255,100)\">8.5</font>",
							"Level 4 Explosion Radius: 6.5 → <font color=\"rgb(100,255,100)\">8.5</font>",
							"Level 5 Explosion Radius: 8 → <font color=\"rgb(100,255,100)\">10</font>",
							"Level 4 Cluster Count: 3 → <font color=\"rgb(100,255,100)\">4</font>",
							"Level 5 Cluster Count: 3 → <font color=\"rgb(100,255,100)\">6</font>",
							"Level 5 Cluster Damage: 50 → <font color=\"rgb(100,255,100)\">75</font>",
							"Level 4 Cluster Radius: 4 → <font color=\"rgb(100,255,100)\">5</font>",
							"Level 5 Cluster Radius: 4 → <font color=\"rgb(100,255,100)\">5</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Pursuit",
						Points = {
							"Level 0 Reload Time: 3 → <font color=\"rgb(100,255,100)\">4 Sec</font>",
							"Level 1 Reload Time: 3 → <font color=\"rgb(100,255,100)\">4 Sec</font>",
							"Level 2 Reload Time: 3 → <font color=\"rgb(100,255,100)\">4 Sec</font>",
							"Level 3 Reload Time: 2.5 → <font color=\"rgb(100,255,100)\">3.5 Sec</font>",
							"Level 4(A) Reload Time: 2.25 → <font color=\"rgb(100,255,100)\">3 Sec</font>",
							"Level 5(A) Reload Time: 1.75 → <font color=\"rgb(100,255,100)\">2.5 Sec</font>",
							"Level 4(A) Damage 10 → <font color=\"rgb(100,255,100)\">12</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Rocketeer",
						Points = {
							"Level 0 Cost: 2000 → <font color=\"rgb(255,100,100)\">1500</font>",
							"Level 1 Cost: 300 → <font color=\"rgb(255,100,100)\">250</font>",
							"Level 2 Cost: 1250 → <font color=\"rgb(100,255,100)\">1600</font>",
							"Level 3 Cost: 5500 → <font color=\"rgb(100,255,100)\">7500</font>",
							"Level 4 Cost: 18000 → <font color=\"rgb(100,255,100)\">20000</font>",
							"Level 0 Cooldown: 5 → <font color=\"rgb(255,100,100)\">3.5</font>",
							"Level 1 Cooldown: 4 → <font color=\"rgb(255,100,100)\">3</font>",
							"Level 2 Cooldown: 4 → <font color=\"rgb(255,100,100)\">3</font>",
							"Level 3 Cooldown: 3.5 → <font color=\"rgb(255,100,100)\">3</font>",
							"Level 0 Damage: 40 → <font color=\"rgb(255,100,100)\">30</font>",
							"Level 1 Damage: 40 → <font color=\"rgb(255,100,100)\">30</font>",
							"Level 2 Damage: 70 → <font color=\"rgb(255,100,100)\">60</font>",
							"Level 3 Damage: 135 → <font color=\"rgb(100,255,100)\">150</font>",
							"Level 4 Damage: 275 → <font color=\"rgb(100,255,100)\">400</font>",
							"Level 0 Deadzone: 12 → <font color=\"rgb(255,100,100)\">10</font>",
							"Level 1 Deadzone: 12 → <font color=\"rgb(255,100,100)\">10</font>",
							"Level 2 Deadzone: 12 → <font color=\"rgb(255,100,100)\">10</font>",
							"Level 0 Explosion Radius: 2.5 → <font color=\"rgb(100,255,100)\">3</font>",
							"Level 1 Explosion Radius: 2.5 → <font color=\"rgb(100,255,100)\">3</font>",
							"Level 2 Explosion Radius: 2.5 → <font color=\"rgb(100,255,100)\">3</font>",
							"Level 4 Explosion Radius: 5 → <font color=\"rgb(255,100,100)\">4</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Freezer",
						Points = {
							"Level 0 Cost: 450 → <font color=\"rgb(255,100,100)\">425</font>",
							"Level 1 Cost: 150 → <font color=\"rgb(100,255,100)\">225</font>",
							"Level 2 Cost: 625 → <font color=\"rgb(100,255,100)\">650</font>",
							"Level 3 Cost: 1650 → <font color=\"rgb(100,255,100)\">2000</font>",
							"Level 4 Cost: 5000 → <font color=\"rgb(255,100,100)\">4500</font>",
							"Level 0 Range: 10 → <font color=\"rgb(100,255,100)\">12</font>",
							"Level 2 Range: 12 → <font color=\"rgb(100,255,100)\">14</font>",
							"Level 4 Range: 14 → <font color=\"rgb(100,255,100)\">16</font>",
							"Level 0 Burst Cooldown: 0.6 → <font color=\"rgb(255,100,100)\">0.5</font>",
							"Level 3 Burst Cooldown: 0.12 → <font color=\"rgb(100,255,100)\">0.15</font>",
							"Level 4 Burst Cooldown: 0.1 → <font color=\"rgb(100,255,100)\">0.15</font>",
							"Level 2 Damage: 1 → <font color=\"rgb(100,255,100)\">2</font>",
							"Level 3 Damage: 2 → <font color=\"rgb(100,255,100)\">3</font>",
							"Level 4 Damage: 3 → <font color=\"rgb(100,255,100)\">5</font>",
							"Level 3 Burst Cooldown: 1 → <font color=\"rgb(255,100,100)\">0.75</font>",
							"Level 4 Burst Cooldown: 1 → <font color=\"rgb(255,100,100)\">0.75</font>",
							"Hidden Detection unlocked at level 2 (Previously level 4)",
							"Defense Melt 10 is enabled at level 3 (Previously level 0)",
							"Level 0 Max Slow: 45% → <font color=\"rgb(100,255,100)\">50%</font>",
							"Level 0 Slow Percent on Hit: 15% → <font color=\"rgb(255,100,100)\">10%</font>",
							"Level 1 Slow Percent on Hit: 20% → <font color=\"rgb(255,100,100)\">15%</font>",
							"Level 0 Debuff Duration: 3 → <font color=\"rgb(100,255,100)\">5 Sec</font>",
							"Level 1 Debuff Duration: 3 → <font color=\"rgb(100,255,100)\">5 Sec</font>",
							"Level 2 Debuff Duration: 3 → <font color=\"rgb(100,255,100)\">5 Sec</font>",
							"Level 3 Debuff Duration: 3 → <font color=\"rgb(100,255,100)\">5 Sec</font>",
							"Level 4 Debuff Duration: 3 → <font color=\"rgb(100,255,100)\">5 Sec</font>",
							"Freeze is now enabled at level 2 (Previously level 0)",
							"Level 4 Freeze Duration: 2 → <font color=\"rgb(100,255,100)\">3 Sec</font>",
							"Frost Grenade Cooldown 25 → <font color=\"rgb(255,100,100)\">15 Sec</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Necromancer",
						Points = {
							"Changes made to make summoning stronger units at higher levels more\nconsistent",
							"Max level basic attack fires 3 beams can stack on a single target for extra\ndamage if not enough targets are in range",
							"Level 1 Cost: 650 → <font color=\"rgb(100,255,100)\">1150</font>",
							"Level 2 Cost: 1750 → <font color=\"rgb(100,255,100)\">3950</font>",
							"Level 3 Cost: 9500 → <font color=\"rgb(100,255,100)\">11320</font>",
							"Level 4 Cost: 30000 → <font color=\"rgb(100,255,100)\">48000</font>",
							"Level 0 Cooldown: 2 → <font color=\"rgb(255,100,100)\">1.5 Sec</font>",
							"Level 1 Cooldown: 2 → <font color=\"rgb(255,100,100)\">1.2 Sec</font>",
							"Level 2 Cooldown: 1.5 → <font color=\"rgb(255,100,100)\">1.2 Sec</font>",
							"Level 3 Cooldown: 1.5 → <font color=\"rgb(255,100,100)\">0.8 Sec</font>",
							"Level 4 Cooldown: 0.3 → <font color=\"rgb(100,255,100)\">0.4 Sec</font>",
							"Level 0 Damage: 15 → <font color=\"rgb(255,100,100)\">10</font>",
							"Level 1 Damage: 18 → <font color=\"rgb(255,100,100)\">12</font>",
							"Level 2 Damage: 18 → <font color=\"rgb(255,100,100)\">12</font>",
							"Level 3 Damage: 40 → <font color=\"rgb(255,100,100)\">20</font>",
							"Level 4 Damage: 20 → <font color=\"rgb(255,100,100)\">15</font>",
							"Level 0 Range: 16 → <font color=\"rgb(100,255,100)\">21</font>",
							"Level 1 Range: 16 → <font color=\"rgb(100,255,100)\">21</font>",
							"Level 2 Range: 16 → <font color=\"rgb(100,255,100)\">24</font>",
							"Level 3 Range: 18 → <font color=\"rgb(100,255,100)\">26</font>",
							"Level 4 Range: 20 → <font color=\"rgb(100,255,100)\">32</font>",
							"Level 0 Soul Meter: 30 → <font color=\"rgb(100,255,100)\">50</font>",
							"Level 1 Soul Meter: 30 → <font color=\"rgb(100,255,100)\">60</font>",
							"Level 2 Soul Meter: 30 → <font color=\"rgb(100,255,100)\">96</font>",
							"Level 3 Soul Meter: 30 → <font color=\"rgb(100,255,100)\">320</font>",
							"Level 4 Soul Meter: 30 → <font color=\"rgb(100,255,100)\">1440</font>",
							"Level 2 Max Hits: 3 → <font color=\"rgb(255,100,100)\">2</font>",
							"Level 3 Max Hits: 5 → <font color=\"rgb(255,100,100)\">2</font>",
							"Level 4 Max Hits: 7 → <font color=\"rgb(255,100,100)\">3</font>",
							"Level 0 Max Graves: 4 → <font color=\"rgb(255,100,100)\">2</font>",
							"Level 1 Max Graves: 6 → <font color=\"rgb(255,100,100)\">4</font>",
							"Level 3 Max Graves: 7 → <font color=\"rgb(255,100,100)\">6</font>",
							"Level 4 Max Graves: 8 → <font color=\"rgb(100,255,100)\">9</font>",
							"Level 4 Gravestone Explosion Damage: 300 → <font color=\"rgb(100,255,100)\">500</font>",
							"Level 4 Gravestone Explosion Radius: 1.5 → <font color=\"rgb(100,255,100)\">4</font>",
							"<b><u>Skeleton</u></b>",
							"Health: 30 → <font color=\"rgb(100,255,100)\">60</font>",
							"<b><u>Sword Skeleton</u></b>",
							"Health: 60 → <font color=\"rgb(100,255,100)\">90</font>",
							"Speed: 4 → <font color=\"rgb(255,100,100)\">3.5</font>",
							"Range: 6 → <font color=\"rgb(100,255,100)\">7.5</font>",
							"<b><u>Giant Skeleton</u></b>",
							"Health: 250 → <font color=\"rgb(100,255,100)\">600</font>",
							"Speed: 1.8 → <font color=\"rgb(100,255,100)\">2.4</font>",
							"<b><u>Skeleton Knight</u></b>",
							"Health: 100 → <font color=\"rgb(100,255,100)\">250</font>",
							"Damage: 35 → <font color=\"rgb(100,255,100)\">90</font>",
							"Range: 7 → <font color=\"rgb(100,255,100)\">7.5</font>",
							"<b><u>Hallow Guard</u></b>",
							"Health: 750 → <font color=\"rgb(100,255,100)\">1500</font>",
							"Defense: 0% → <font color=\"rgb(100,255,100)\">20%</font>",
							"<b><u>Executioner Skeleton</u></b>",
							"Speed: 1.8 → <font color=\"rgb(255,100,100)\">1.2</font>",
							"Cooldown: 4 → <font color=\"rgb(255,100,100)\">3</font>",
							"Added Flying Detection",
							"Added Lead Detection"
						}
					}
				}
			}
		}
	}
}