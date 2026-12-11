local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ImageCaption = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.News.ImageCaption)

return {
	UpdateName = "⚡ SHOCK AND AWE ⚡",
	ImageId = 118275230019795,
	Sections = {
		{
			Name = "📜 Update Log:",
			Content = {
				{
					Type = "Log",
					Props = {
						HeaderName = "⚡ Tesla Tower ⚡",
						HeaderSubject = "Tesla is a new tower that excels in defending with a mix of good AOE Stun and Crowd Control Damage.",
						Points = { function(layoutOrder, p)
								return ImageCaption({
									Transparency = p.Transparency,
									LayoutOrder = layoutOrder,
									Image = 72306651127345
								})
							end }
					}
				}
			}
		},
		{
			Name = "🔨 Gamemode Changes:",
			Content = {
				{
					Type = "Log",
					Props = {
						HeaderName = "Easy Mode",
						Points = {
							"<font size=\"24\"><b>Early Game:</b></font>",
							"With the gamemode now lasting 20 waves, early game enemies have been pushed to much quicker debuts.",
							"The early game wave structure has been tweaked to give beginners more room to adjust to the quicker introductions.",
							"<font size=\"24\"><b>Mid Game:</b></font>",
							"Moved debut waves for enemies a lot earlier in the mid game.",
							"Replaced the Bolt enemy with Enraged",
							"<font size=\"24\"><b>Late Game:</b></font>",
							"Removed Hidden Boss, Breaker4, and Speedy Boss in the late game to not overwhelm beginners with quick and tanky enemies.",
							"<font size=\"24\"><b>Boss:</b></font>",
							"Greatly reduced the Brute's HP and upped his cash payout to make him overall more appropriately balanced for a 20 wave structure."
						}
					}
				},
				{
					Type = "Log",
					Props = {
						Minimize = 0.5,
						HeaderName = "Intermediate Mode",
						Points = {
							"<font size=\"24\"><b>Early Game:</b></font>",
							"Condensed early game pace and added Abnormals, Quicks, Heavies, and Elite Abnormal to the wave layout after Wave 6 to mimic a mutation effect.",
							"Removed Tank Attribute from the entire mode.",
							"Moved Ghoul's debut to mid game.",
							"<font size=\"24\"><b>Mid Game:</b></font>",
							"Removed Enraged and Armored. Added Bolt as a fast threat.",
							"Added Boomers to the wave structure.",
							"Changed Ghoul from a regenerating enemy into a tanky hidden enemy akin to Hidden Boss.",
							"Slimes no longer mutate into another enemy and only act as a spam fodder enemy.",
							"Moved Hidden Boss debut to late game.",
							"<font size=\"24\"><b>Late Game:</b></font>",
							"Added Elite Hazmats as a spam fodder enemy.",
							"Greatly buffed Failed Experiment.",
							"Added Giant Boss as a tanky miniboss enemy at Wave 28.",
							"<font size=\"24\"><b>Boss:</b></font>",
							"Mild adjustments to Patient Zero's attack speeds to allow him to push a bit further.",
							"Buffed Patient Zero's Defense 15% → <font color=\"rgb(100,255,100)\">20%</font>",
							"Additionally made his Rage a lot more consistent."
						}
					}
				},
				{
					Type = "Log",
					Props = {
						Minimize = 0.65,
						HeaderName = "Molten Mode",
						Points = {
							"<font size=\"24\"><b>Early Game:</b></font>",
							"Adjusted the pace of early game enemies; debuts and attributes for enemies have been pushed back to bring a more linear build-up.",
							"Moltens now spawn in the early game to give a warm introduction to the gamemode.",
							"<font size=\"24\"><b>Mid Game:</b></font>",
							"Molten variants have had their debuts pushed earlier to put pressure on players with difficulty spikes.",
							"Attributes on enemies are a lot more prevalent in the mid game to highlight Molten's specialty, presenting players a proper encounter to attribute-heavy waves.",
							"<font size=\"24\"><b>Late Game:</b></font>",
							"Late game waves reflect the changes likewise done with the mid game as the difficulty jumps between bosses.",
							"Focuses on unique attributes and interesting wave dynamics, with a lot of summoner/debuffer enemies.",
							"<font size=\"24\"><b>Boss:</b></font>",
							"Molten Warlord has been buffed greatly, receiving great buffs to stand out more as a boss.",
							"Furthermore, its rage mode has been changed to a considerable extent, with a surprising element thrown in to catch players off guard."
						}
					}
				},
				{
					Type = "Log",
					Props = {
						Minimize = 0.5,
						HeaderName = "Fallen Mode",
						Points = {
							"<font size=\"24\"><b>Early Game:</b></font>",
							"Adjusted enemy debuts and added the Fallen Skeleton in early game.",
							"Fallen Dreg revamped into a Corpse Enemy.",
							"Wave structure has been adjusted to play a more unique part on the mode, with more mixed-up rushes.",
							"The Squire has been moved back a bit for a much greater buff in stats.",
							"<font size=\"24\"><b>Mid Game:</b></font>",
							"The mid game is seen with a much more spread lineup.",
							"The Fallen Jester now has a dedicated wave as a difficult spike.",
							"Enemy buffs and debuffs are presented to the player to encourage more strategic gameplay.",
							"<font size=\"24\"><b>Late Game:</b></font>",
							"The late game is seen with a numerous amount of changes, more significantly with how enemy abilities play in respect to the wave structure.",
							"Enemy debuts have been altered. The Fallen Honor Guard receives an ability to permanently buff the speeds of other enemies, even after it falls, encouraging players to kill it as fast as possible.",
							"<font size=\"24\"><b>Boss:</b></font>",
							"The Fallen King is met with a great amount of buffs, especially paired with Fallen Honor Guard's speed boost.",
							"The Fallen King has received a health increase to a quarter of a million health.",
							"Its defense and speed have received minor nerfs, but now stands out more as a boss with its abilities being greatly enhanced.",
							"When first spawning in, Fallen King will begin the battle by summoning a large army of enemies to shield himself. You're going to want some decent splash damage to fend them off!"
						}
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "Frost Mode",
						Points = {
							"<font size=\"24\"><b>Early Game:</b></font>",
							"Enemy stats are buffed across the board with tiny wave changes.",
							"<font size=\"24\"><b>Mid Game:</b></font>",
							"Most enemy stats are significantly buffed, but others are altered.",
							"Several waves received small adjustments.",
							"<font size=\"24\"><b>Late Game:</b></font>",
							"Some enemy stats are significantly buffed, while others received only a small buff or altered.",
							"Trickster Elf waves are adjusted to allow for more strategic targeting/early killing of elves. Additionally, their attribute buffs are completely changed.",
							"<font size=\"24\"><b>Boss:</b></font>",
							"The Frost Spirit received several buffs on all of its abilities except its summon ability. Frost Spirit no longer spawns the Frost Mage.",
							"Frost Spirit's Phase 2 has been completely changed to follow a set ability pattern cycle, which can create some interesting ability combos. He basically locks in on Phase 2. Make sure to kill his summons quickly before that happens!"
						}
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "The Final Act (Hard Mode)",
						Points = {
							"<font size=\"24\"><b>Early Game:</b></font>",
							"Updating HP Scaling to account for balance changes",
							"Duo 1.2x → <font color=\"rgb(255,100,100)\">1.15x</font>",
							"Trio 1.4x → <font color=\"rgb(255,100,100)\">1.3x</font>",
							"Quad 1.6x → <font color=\"rgb(255,100,100)\">1.4x</font>"
						}
					}
				}
			}
		},
		{
			Name = "🔨 Consumable Changes:",
			Content = {
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Barricade",
						Points = { "<b>Health:</b> 150 → <font color=\"rgb(100,255,100)\">200</font>" }
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Air-Strike",
						Points = { "<b>Damage:</b> 100 → <font color=\"rgb(100,255,100)\">200</font>" }
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Range Flag",
						Points = { "<b>Duration:</b> 60s → <font color=\"rgb(255,100,100)\">45s</font>" }
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Blizzard Bomb",
						Points = {
							"<b>Limit:</b> 2 → <font color=\"rgb(100,255,100)\">3</font>",
							"<b>Initial Cooldown:</b> 30s → <font color=\"rgb(255,100,100)\">10s</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Nuke",
						Points = { "<b>Damage:</b> 50,000 → <font color=\"rgb(100,255,100)\">75,000</font>" }
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Molten Monster",
						Points = {
							"<b>Health:</b> 100,000 → <font color=\"rgb(255,100,100)\">20,000</font>",
							"<b>Damage:</b> 1,000 → <font color=\"rgb(255,100,100)\">600</font>",
							"<b>Explosion Damage:</b> 2,500 → <font color=\"rgb(255,100,100)\">1,500</font>",
							"<b>Defense:</b> 25% → <font color=\"rgb(100,255,100)\">150%</font>"
						}
					}
				}
			}
		},
		{
			Name = "🔨 Tower Changes:",
			Content = {
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Paintballer",
						Points = {
							"<b>Placement Footprint:</b> 1.5 → <font color=\"rgb(255,100,100)\">1.25</font>",
							"<b>Max Hits (All Levels):</b> 5 → <font color=\"rgb(100,255,100)\">8</font>",
							"<b>Lvl 0 Cost:</b> $400 → <font color=\"rgb(255,100,100)\">$100</font>",
							"<b>Lvl 0 Damage:</b> 2 → <font color=\"rgb(255,100,100)\">1</font>",
							"<b>Lvl 0 Firerate:</b> 1.6s → <font color=\"rgb(100,255,100)\">1.7s</font>",
							"<b>Lvl 0 Range:</b> 7 → <font color=\"rgb(100,255,100)\">7.5</font>",
							"<b>Lvl 1 Cost:</b> $200 → <font color=\"rgb(255,100,100)\">$25</font>",
							"<b>Lvl 1 Damage:</b> 2 → <font color=\"rgb(255,100,100)\">1</font>",
							"<b>Lvl 1 Firerate:</b> 1.6s → <font color=\"rgb(100,255,100)\">1.7s</font>",
							"<b>Lvl 1 Range:</b> 8 → <font color=\"rgb(100,255,100)\">9</font>",
							"<b>Lvl 1 Splash Radius:</b> 3 → <font color=\"rgb(100,255,100)\">3.5</font>",
							"<b>Lvl 2 Cost:</b> $675 → <font color=\"rgb(255,100,100)\">$150</font>",
							"<b>Lvl 2 Damage:</b> 6 → <font color=\"rgb(255,100,100)\">2</font>",
							"<b>Lvl 2 Firerate:</b> 1.6s → <font color=\"rgb(255,100,100)\">1.4s</font>",
							"<b>Lvl 2 Range:</b> 8 → <font color=\"rgb(100,255,100)\">9</font>",
							"<b>Lvl 2 Splash Radius:</b> 3.5 → <font color=\"rgb(100,255,100)\">4</font>",
							"<b>Lvl 3 Cost:</b> $1,000 → <font color=\"rgb(255,100,100)\">$600</font>",
							"<b>Lvl 3 Damage:</b> 6 → <font color=\"rgb(255,100,100)\">3</font>",
							"<b>Lvl 3 Firerate:</b> 0.9s → <font color=\"rgb(255,100,100)\">0.7s</font>",
							"<b>Lvl 3 Range:</b> 8 → <font color=\"rgb(100,255,100)\">9</font>",
							"<b>Lvl 3 Splash Radius:</b> 3.5 → <font color=\"rgb(100,255,100)\">4</font>",
							"<b>Lvl 4 Cost:</b> $2,250 → <font color=\"rgb(255,100,100)\">$1,500</font>",
							"<b>Lvl 4 Damage:</b> 10 → <font color=\"rgb(255,100,100)\">8</font>",
							"<b>Lvl 4 Firerate:</b> 0.75s → <font color=\"rgb(255,100,100)\">0.7s</font>",
							"<b>Lvl 4 Range:</b> 9 → <font color=\"rgb(100,255,100)\">10.5</font>",
							"<b>Lvl 4 Splash Radius:</b> 4 → <font color=\"rgb(100,255,100)\">4.5</font>",
							"<b>Lvl 5 Cost:</b> $4,000 → <font color=\"rgb(255,100,100)\">$3,600</font>",
							"<b>Lvl 5 Damage:</b> 15 → <font color=\"rgb(100,255,100)\">20</font>",
							"<b>Lvl 5 Firerate:</b> 0.6s → <font color=\"rgb(100,255,100)\">0.7s</font>",
							"<b>Lvl 5 Range:</b> 9 → <font color=\"rgb(100,255,100)\">10.5</font>",
							"<b>Lvl 5 Splash Radius:</b> 4.5 → <font color=\"rgb(100,255,100)\">5</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Demoman",
						Points = {
							"<b>Lvl 0 Cost:</b> $575 → <font color=\"rgb(255,100,100)\">$500</font>",
							"<b>Lvl 0 Firerate:</b> 2.6s → <font color=\"rgb(100,255,100)\">2.8s</font>",
							"<b>Lvl 0 Range:</b> 9 → <font color=\"rgb(100,255,100)\">10</font>",
							"<b>Lvl 0 Splash Radius:</b> 3.5 → <font color=\"rgb(100,255,100)\">4.75</font>",
							"<b>Lvl 1 Cost:</b> $150 → <font color=\"rgb(100,255,100)\">$225</font>",
							"<b>Lvl 1 Firerate:</b> 2.25s → <font color=\"rgb(255,100,100)\">2s</font>",
							"<b>Lvl 1 Range:</b> 11 → <font color=\"rgb(100,255,100)\">12</font>",
							"<b>Lvl 1 Splash Radius:</b> 3.5 → <font color=\"rgb(100,255,100)\">4.75</font>",
							"<b>Lvl 2 Cost:</b> $475 → <font color=\"rgb(100,255,100)\">$500</font>",
							"<b>Lvl 2 Firerate:</b> 2.25s → <font color=\"rgb(255,100,100)\">2s</font>",
							"<b>Lvl 2 Range:</b> 11 → <font color=\"rgb(100,255,100)\">12</font>",
							"<b>Lvl 2 Splash Radius:</b> 4 → <font color=\"rgb(100,255,100)\">5.25</font>",
							"<b>Lvl 3 Cost:</b> $1,650 → <font color=\"rgb(100,255,100)\">$2,100</font>",
							"<b>Lvl 3 Damage:</b> 18 → <font color=\"rgb(100,255,100)\">22</font>",
							"<b>Lvl 3 Firerate:</b> 1.75s → <font color=\"rgb(255,100,100)\">1.7s</font>",
							"<b>Lvl 3 Splash Radius:</b> 4 → <font color=\"rgb(100,255,100)\">5.25</font>",
							"<b>Lvl 4 Cost:</b> $6,250 → <font color=\"rgb(100,255,100)\">$6,500</font>",
							"<b>Lvl 4 Damage:</b> 50 → <font color=\"rgb(255,100,100)\">47</font>",
							"<b>Lvl 4 Firerate:</b> 1.5s → <font color=\"rgb(255,100,100)\">1.3s</font>",
							"<b>Lvl 4 Range:</b> 15 → <font color=\"rgb(100,255,100)\">15.5</font>",
							"<b>Lvl 4 Splash Radius:</b> 4.5 → <font color=\"rgb(100,255,100)\">6</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Soldier",
						Points = {
							"<b>Lvl 0 Range:</b> 13 → <font color=\"rgb(100,255,100)\">17</font>",
							"<b>Lvl 0 Burst Cooldown:</b> 1s → <font color=\"rgb(255,100,100)\">0.85s</font>",
							"<b>Lvl 1 Cost:</b> $100 → <font color=\"rgb(255,100,100)\">$50</font>",
							"<b>Lvl 1 Firerate:</b> 0.15s → <font color=\"rgb(255,100,100)\">0.1s</font>",
							"<b>Lvl 1 Range:</b> 15 → <font color=\"rgb(100,255,100)\">17</font>",
							"<b>Lvl 1 Burst Cooldown:</b> 1s → <font color=\"rgb(255,100,100)\">0.85s</font>",
							"<b>Lvl 2 Cost:</b> $400 → <font color=\"rgb(100,255,100)\">$650</font>",
							"<b>Lvl 2 Firerate:</b> 0.15s → <font color=\"rgb(255,100,100)\">0.1s</font>",
							"<b>Lvl 2 Range:</b> 16 → <font color=\"rgb(100,255,100)\">19</font>",
							"<b>Lvl 2 Burst Cooldown:</b> 1s → <font color=\"rgb(255,100,100)\">0.85s</font>",
							"<b>Lvl 3 Cost:</b> $1,500 → <font color=\"rgb(100,255,100)\">$2,250</font>",
							"<b>Lvl 3 Firerate:</b> 0.15s → <font color=\"rgb(255,100,100)\">0.1s</font>",
							"<b>Lvl 3 Range:</b> 16 → <font color=\"rgb(100,255,100)\">19</font>",
							"<b>Lvl 3 Burst Count:</b> 5 → <font color=\"rgb(100,255,100)\">6</font>",
							"<b>Lvl 3 Burst Cooldown:</b> 0.8s → <font color=\"rgb(255,100,100)\">0.6s</font>",
							"<b>Lvl 4 Cost:</b> $4,750 → <font color=\"rgb(255,100,100)\">$4,600</font>",
							"<b>Lvl 4 Firerate:</b> 0.12s → <font color=\"rgb(255,100,100)\">0.1s</font>",
							"<b>Lvl 4 Range:</b> 18 → <font color=\"rgb(100,255,100)\">22</font>",
							"<b>Lvl 4 Burst Count:</b> 7 → <font color=\"rgb(100,255,100)\">8</font>",
							"<b>Lvl 4 Burst Cooldown:</b> 0.8s → <font color=\"rgb(255,100,100)\">0.6s</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Militant",
						Points = {
							"<b>Lvl 0 Cost:</b> $700 → <font color=\"rgb(255,100,100)\">$600</font>",
							"<b>Lvl 1 Cost:</b> $200 → <font color=\"rgb(255,100,100)\">$150</font>",
							"<b>Lvl 1 Firerate:</b> 0.18s → <font color=\"rgb(100,255,100)\">0.2s</font>",
							"<b>Lvl 1 Range:</b> 16 → <font color=\"rgb(100,255,100)\">17</font>",
							"<b>Lvl 2 Cost:</b> $900 → <font color=\"rgb(100,255,100)\">$1,050</font>",
							"<b>Lvl 2 Firerate:</b> 0.18s → <font color=\"rgb(255,100,100)\">0.15s</font>",
							"<b>Lvl 2 Range:</b> 16 → <font color=\"rgb(100,255,100)\">17</font>",
							"<b>Lvl 3 Cost:</b> $2,750 → <font color=\"rgb(100,255,100)\">$3,125</font>",
							"<b>Lvl 3 Damage:</b> 4 → <font color=\"rgb(100,255,100)\">5</font>",
							"<b>Lvl 3 Range:</b> 18 → <font color=\"rgb(255,100,100)\">17</font>",
							"<b>Lvl 4 Cost:</b> $9,000 → <font color=\"rgb(255,100,100)\">$5,750</font>",
							"<b>Lvl 4 Damage:</b> 12 → <font color=\"rgb(255,100,100)\">10</font>",
							"<b>Lvl 4 Range:</b> 21 → <font color=\"rgb(255,100,100)\">19</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Shotgunner",
						Points = {
							"<b>Limit:</b> 9",
							"<b>Lvl 0 Cost:</b> $300 → <font color=\"rgb(100,255,100)\">$950</font>",
							"<b>Lvl 0 Damage:</b> 1 → <font color=\"rgb(100,255,100)\">2</font>",
							"<b>Lvl 0 Firerate:</b> 2s → <font color=\"rgb(255,100,100)\">1s</font>",
							"<b>Lvl 0 Bullet Count:</b> 8 → <font color=\"rgb(255,100,100)\">6</font>",
							"<b>Lvl 0 Bullet Spread:</b> 45 → <font color=\"rgb(100,255,100)\">120</font>",
							"<b>Lvl 1 Cost:</b> $150 → <font color=\"rgb(100,255,100)\">$350</font>",
							"<b>Lvl 1 Damage:</b> 1 → <font color=\"rgb(100,255,100)\">3</font>",
							"<b>Lvl 1 Firerate:</b> 1.4s → <font color=\"rgb(255,100,100)\">1s</font>",
							"<b>Lvl 1 Bullet Count:</b> 8 → <font color=\"rgb(255,100,100)\">6</font>",
							"<b>Lvl 1 Bullet Spread:</b> 45 → <font color=\"rgb(100,255,100)\">120</font>",
							"<b>Lvl 2 Cost:</b> $950 → <font color=\"rgb(100,255,100)\">$1350</font>",
							"<b>Lvl 2 Damage:</b> 2 → <font color=\"rgb(100,255,100)\">3</font>",
							"<b>Lvl 2 Firerate:</b> 1.2s → <font color=\"rgb(255,100,100)\">1s</font>",
							"<b>Lvl 2 Bullet Count:</b> 10 → <font color=\"rgb(255,100,100)\">8</font>",
							"<b>Lvl 3 Cost:</b> $2500 → <font color=\"rgb(100,255,100)\">$3750</font>",
							"<b>Lvl 3 Damage:</b> 4 → <font color=\"rgb(100,255,100)\">5</font>",
							"<b>Lvl 3 Firerate:</b> 1.1s → <font color=\"rgb(255,100,100)\">0.8s</font>",
							"<b>Lvl 3 Bullet Count:</b> 10 → <font color=\"rgb(255,100,100)\">8</font>",
							"<b>Lvl 4 Cost:</b> $6500 → <font color=\"rgb(100,255,100)\">$10500</font>",
							"<b>Lvl 4 Damage:</b> 6 → <font color=\"rgb(100,255,100)\">11</font>",
							"<b>Lvl 4 Firerate:</b> 0.95s → <font color=\"rgb(255,100,100)\">0.8s</font>",
							"<b>Lvl 4 Bullet Count:</b> 12 → <font color=\"rgb(255,100,100)\">9</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Hunter",
						Points = {
							"<b>Shop Price:</b> 200 → <font color=\"rgb(100,255,100)\">1,000 Coins</font>",
							"<b>Category:</b> Starter → Intermediate",
							"<b>Limit:</b> 12 → <font color=\"rgb(255,100,100)\">10</font>",
							"<b>Lvl 0 Cost:</b> $750 → <font color=\"rgb(100,255,100)\">$1,625</font>",
							"<b>Lvl 0 Damage:</b> 8 → <font color=\"rgb(100,255,100)\">45</font>",
							"<b>Lvl 0 Firerate:</b> 2.25s → <font color=\"rgb(100,255,100)\">3.45s</font>",
							"<b>Lvl 0 Range:</b> 18 → <font color=\"rgb(100,255,100)\">22</font>",
							"<b>Lvl 1 Cost:</b> $200 → <font color=\"rgb(100,255,100)\">$725</font>",
							"<b>Lvl 1 Damage:</b> 8 → <font color=\"rgb(100,255,100)\">45</font>",
							"<b>Lvl 1 Firerate:</b> 1.75s → <font color=\"rgb(100,255,100)\">2.45s</font>",
							"<b>Lvl 1 Range:</b> 18 → <font color=\"rgb(100,255,100)\">22</font>",
							"<b>Lvl 2 Hidden Detection:</b> Enabled → Disabled",
							"<b>Lvl 2 Cost:</b> $800 → <font color=\"rgb(100,255,100)\">$2,850</font>",
							"<b>Lvl 2 Damage:</b> 14 → <font color=\"rgb(100,255,100)\">96</font>",
							"<b>Lvl 2 Firerate:</b> 1.75s → <font color=\"rgb(100,255,100)\">2.45s</font>",
							"<b>Lvl 2 Range:</b> 22 → <font color=\"rgb(100,255,100)\">24</font>",
							"<b>Lvl 3 Cost:</b> $3,250 → <font color=\"rgb(100,255,100)\">$9,400</font>",
							"<b>Lvl 3 Damage:</b> 36 → <font color=\"rgb(100,255,100)\">156</font>",
							"<b>Lvl 3 Firerate:</b> 1.6s → <font color=\"rgb(100,255,100)\">2.1s</font>",
							"<b>Lvl 3 Range:</b> 25 → <font color=\"rgb(100,255,100)\">26</font>",
							"<b>Lvl 4 Cost:</b> $9,400 → <font color=\"rgb(100,255,100)\">$20,000</font>",
							"<b>Lvl 4 Damage:</b> 120 → <font color=\"rgb(100,255,100)\">225</font>",
							"<b>Lvl 4 Firerate:</b> 2s → <font color=\"rgb(255,100,100)\">1.8s</font>",
							"<b>Lvl 4 Range:</b> 28 → <font color=\"rgb(255,100,100)\">27.5</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Crook Boss",
						Points = {
							"<b>Pistol Goon Unit:</b>",
							"<b>Spawnrate:</b> 50s → <font color=\"rgb(255,100,100)\">45s</font>",
							"<b>Lifespan:</b> 150s → <font color=\"rgb(100,255,100)\">200s</font>",
							"<b>Health:</b> 15 → <font color=\"rgb(100,255,100)\">30</font>",
							"<b>Firerate:</b> 1s → <font color=\"rgb(255,100,100)\">0.6s</font>",
							"<b>Range:</b> 20 → <font color=\"rgb(255,100,100)\">17</font>",
							"<b>Tommy Goon Unit:</b>",
							"<b>Spawnrate:</b> 50s → <font color=\"rgb(255,100,100)\">32.5s</font>",
							"<b>Lifespan:</b> 200s → <font color=\"rgb(255,100,100)\">150s</font>",
							"<b>Limit:</b> 4 → <font color=\"rgb(255,100,100)\">3</font>",
							"<b>Lvl 0 Health:</b> 100 → <font color=\"rgb(100,255,100)\">175</font>",
							"<b>Lvl 0 Damage:</b> 4 → <font color=\"rgb(100,255,100)\">5</font>",
							"<b>Lvl 0 Range:</b> 17 → <font color=\"rgb(100,255,100)\">18.5</font>",
							"<b>Lvl 1Health:</b> 175 → <font color=\"rgb(100,255,100)\">275</font>",
							"<b>Lvl 1 Damage:</b> 10 → <font color=\"rgb(255,100,100)\">6</font>",
							"<b>Lvl 1 Range:</b> 18 → <font color=\"rgb(100,255,100)\">20</font>",
							"<b>Lvl 0 Flying Detection:</b> Disabled → Enabled",
							"<b>Lvl 0 Cost:</b> $600 → <font color=\"rgb(100,255,100)\">$1,800</font>",
							"<b>Lvl 0 Damage:</b> 3 → <font color=\"rgb(100,255,100)\">10</font>",
							"<b>Lvl 0 Range:</b> 12.5 → <font color=\"rgb(100,255,100)\">14</font>",
							"<b>Lvl 1 Cost:</b> $300 → <font color=\"rgb(100,255,100)\">$1,200</font>",
							"<b>Lvl 1 Damage:</b> 4 → <font color=\"rgb(100,255,100)\">12</font>",
							"<b>Lvl 1 Firerate:</b> 0.75s → <font color=\"rgb(255,100,100)\">0.6s</font>",
							"<b>Lvl 1 Range:</b> 12.5 → <font color=\"rgb(100,255,100)\">14</font>",
							"<b>Lvl 2 Cost:</b> $900 → <font color=\"rgb(100,255,100)\">$3,650</font>",
							"<b>Lvl 2 Damage:</b> 6 → <font color=\"rgb(100,255,100)\">24</font>",
							"<b>Lvl 2 Firerate:</b> 0.75s → <font color=\"rgb(255,100,100)\">0.6s</font>",
							"<b>Lvl 2 Range:</b> 14 → <font color=\"rgb(100,255,100)\">17</font>",
							"<b>Lvl 3 Cost:</b> $4,250 → <font color=\"rgb(100,255,100)\">$13,750</font>",
							"<b>Lvl 3 Damage:</b> 6 → <font color=\"rgb(100,255,100)\">24</font>",
							"<b>Lvl 3 Firerate:</b> 0.2s → <font color=\"rgb(255,100,100)\">0.18s</font>",
							"<b>Lvl 3 Range:</b> 15 → <font color=\"rgb(100,255,100)\">18.5</font>",
							"<b>Lvl 4 Cost:</b> $20,000 → <font color=\"rgb(100,255,100)\">$30,000</font>",
							"<b>Lvl 4 Damage:</b> 18 → <font color=\"rgb(100,255,100)\">28</font>",
							"<b>Lvl 4 Range:</b> 17 → <font color=\"rgb(100,255,100)\">18.5</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Assassin",
						Points = {
							"<b>Lvl 0 Cost:</b> $200 → <font color=\"rgb(100,255,100)\">$300</font>",
							"<b>Lvl 0 Damage:</b> 2 → <font color=\"rgb(100,255,100)\">3</font>",
							"<b>Lvl 0 Firerate:</b> 0.65s → <font color=\"rgb(255,100,100)\">0.6s</font>",
							"<b>Lvl 1 Cost:</b> $250 → <font color=\"rgb(100,255,100)\">$450</font>",
							"<b>Lvl 1 Damage:</b> 3 → <font color=\"rgb(100,255,100)\">6</font>",
							"<b>Lvl 2 Cost:</b> $950 → <font color=\"rgb(255,100,100)\">$750</font>",
							"<b>Lvl 2 Damage:</b> 12 → <font color=\"rgb(255,100,100)\">6</font>",
							"<b>Lvl 2 Firerate:</b> 0.6s → <font color=\"rgb(255,100,100)\">0.5s</font>",
							"<b>Lvl 2 Whirlwind Damage:</b> 6 → <font color=\"rgb(100,255,100)\">12</font>",
							"<b>Lvl 3 Cost:</b> $2,350 → <font color=\"rgb(100,255,100)\">$2,400</font>",
							"<b>Lvl 3 Damage:</b> 24 → <font color=\"rgb(255,100,100)\">14</font>",
							"<b>Lvl 3 Firerate:</b> 0.6s → <font color=\"rgb(255,100,100)\">0.35s</font>",
							"<b>Lvl 3 Whirlwind Damage:</b> 18 → <font color=\"rgb(100,255,100)\">21</font>",
							"<b>Lvl 4 Cost:</b> $7,250 → <font color=\"rgb(255,100,100)\">$6,350</font>",
							"<b>Lvl 4 Damage:</b> 40 → <font color=\"rgb(255,100,100)\">35</font>",
							"<b>Lvl 4 Firerate:</b> 0.5s → <font color=\"rgb(255,100,100)\">0.35s</font>",
							"<b>Lvl 4 Range:</b> 7 → <font color=\"rgb(255,100,100)\">6.5</font>",
							"<b>Lvl 4 Whirlwind Damage:</b> 30 → <font color=\"rgb(100,255,100)\">35</font>",
							"<b>Lvl 4 Whirlwind Range:</b> 6 → <font color=\"rgb(100,255,100)\">6.5</font>",
							"<b>Lvl 4 Knives Damage:</b> 60 → <font color=\"rgb(255,100,100)\">55</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Pyromancer",
						Points = {
							"<b>Lvl 0 Cost:</b> $850 → <font color=\"rgb(100,255,100)\">$900</font>",
							"<b>Lvl 0 Range:</b> 7 → <font color=\"rgb(100,255,100)\">8</font>",
							"<b>Lvl 0 Burn Damage:</b> 1 → <font color=\"rgb(100,255,100)\">2</font>",
							"<b>Lvl 0 Burn Time:</b> 3s → <font color=\"rgb(100,255,100)\">4s</font>",
							"<b>Lvl 0 Defense Melt:</b> 0% → <font color=\"rgb(100,255,100)\">1%</font>",
							"<b>Lvl 1 Cost:</b> $350 → <font color=\"rgb(255,100,100)\">$325</font>",
							"<b>Lvl 1 Firerate:</b> 0.25s → <font color=\"rgb(255,100,100)\">0.15s</font>",
							"<b>Lvl 1 Range:</b> 9 → <font color=\"rgb(100,255,100)\">10</font>",
							"<b>Lvl 1 Burn Damage:</b> 1 → <font color=\"rgb(100,255,100)\">2</font>",
							"<b>Lvl 1 Burn Tick:</b> 0.75s → <font color=\"rgb(100,255,100)\">1s</font>",
							"<b>Lvl 1 Burn Time:</b> 3s → <font color=\"rgb(100,255,100)\">4s</font>",
							"<b>Lvl 1 Defense Melt:</b> 0% → <font color=\"rgb(100,255,100)\">1%</font>",
							"<b>Lvl 2 Cost:</b> $950 → <font color=\"rgb(255,100,100)\">$915</font>",
							"<b>Lvl 2 Firerate:</b> 0.25s → <font color=\"rgb(255,100,100)\">0.15s</font>",
							"<b>Lvl 2 Range:</b> 9 → <font color=\"rgb(100,255,100)\">10</font>",
							"<b>Lvl 2 Burn Tick:</b> 0.75s → <font color=\"rgb(100,255,100)\">1s</font>",
							"<b>Lvl 2 Burn Time:</b> 3s → <font color=\"rgb(100,255,100)\">4s</font>",
							"<b>Lvl 2 Defense Melt:</b> 0% → <font color=\"rgb(100,255,100)\">1%</font>",
							"<b>Lvl 3 Cost:</b> $1,500 → <font color=\"rgb(100,255,100)\">$1,750</font>",
							"<b>Lvl 3 Damage:</b> 2 → <font color=\"rgb(100,255,100)\">3</font>",
							"<b>Lvl 3 Firerate:</b> 0.25s → <font color=\"rgb(255,100,100)\">0.15s</font>",
							"<b>Lvl 3 Range:</b> 10 → <font color=\"rgb(100,255,100)\">12.5</font>",
							"<b>Lvl 3 Burn Damage:</b> 3 → <font color=\"rgb(100,255,100)\">5</font>",
							"<b>Lvl 3 Burn Tick:</b> 0.5s → <font color=\"rgb(100,255,100)\">1s</font>",
							"<b>Lvl 3 Burn Time:</b> 5s → <font color=\"rgb(100,255,100)\">8s</font>",
							"<b>Lvl 4 Cost:</b> $3,800 → <font color=\"rgb(255,100,100)\">$3,400</font>",
							"<b>Lvl 4 Damage:</b> 3 → <font color=\"rgb(100,255,100)\">4</font>",
							"<b>Lvl 4 Firerate:</b> 0.25s → <font color=\"rgb(255,100,100)\">0.15s</font>",
							"<b>Lvl 4 Range:</b> 10 → <font color=\"rgb(100,255,100)\">12.5</font>",
							"<b>Lvl 4 Burn Damage:</b> 4 → <font color=\"rgb(100,255,100)\">12</font>",
							"<b>Lvl 4 Burn Tick:</b> 0.5s → <font color=\"rgb(100,255,100)\">1s</font>",
							"<b>Lvl 4 Burn Time:</b> 7.5s → <font color=\"rgb(100,255,100)\">10s</font>",
							"<b>Lvl 4 Defense Melt:</b> 5% → <font color=\"rgb(100,255,100)\">8%</font>",
							"<b>Lvl 5 Cost:</b> $9,000 → <font color=\"rgb(255,100,100)\">$7,000</font>",
							"<b>Lvl 5 Firerate:</b> 0.25s → <font color=\"rgb(255,100,100)\">0.15s</font>",
							"<b>Lvl 5 Range:</b> 12 → <font color=\"rgb(100,255,100)\">14</font>",
							"<b>Lvl 5 Burn Damage:</b> 8 → <font color=\"rgb(100,255,100)\">35</font>",
							"<b>Lvl 5 Burn Tick:</b> 0.5s → <font color=\"rgb(100,255,100)\">1s</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Ace Pilot",
						Points = {
							"<b>Lvl 0 Cost:</b> $550 → <font color=\"rgb(255,100,100)\">$500</font>",
							"<b>Lvl 0 Range:</b> 7.5 → <font color=\"rgb(100,255,100)\">9</font>",
							"<b>Lvl 1 Cost:</b> $200 → <font color=\"rgb(100,255,100)\">$225</font>",
							"<b>Lvl 1 Range:</b> 7.5 → <font color=\"rgb(100,255,100)\">9</font>",
							"<b>Lvl 2 Cost:</b> $350 → <font color=\"rgb(100,255,100)\">$625</font>",
							"<b>Lvl 2 Damage:</b> 3 → <font color=\"rgb(100,255,100)\">4</font>",
							"<b>Lvl 2 Range:</b> 7.5 → <font color=\"rgb(100,255,100)\">9</font>",
							"<b>Lvl 2 Splash Radius:</b> 2.5 → <font color=\"rgb(100,255,100)\">3</font>",
							"<b>Lvl 3 Cost:</b> $1,850 → <font color=\"rgb(255,100,100)\">$1,500</font>",
							"<b>Lvl 3 Range:</b> 8 → <font color=\"rgb(100,255,100)\">10</font>",
							"<b>Lvl 3 Splash Damage:</b> 20 → <font color=\"rgb(100,255,100)\">30</font>",
							"<b>Lvl 3 Splash Radius:</b> 2.5 → <font color=\"rgb(100,255,100)\">3</font>",
							"<b>Lvl 4 Cost:</b> $3,200 → <font color=\"rgb(255,100,100)\">$2,500</font>",
							"<b>Lvl 4 Damage:</b> 7 → <font color=\"rgb(255,100,100)\">6</font>",
							"<b>Lvl 4 Range:</b> 8.5 → <font color=\"rgb(100,255,100)\">10</font>",
							"<b>Lvl 4 Splash Radius:</b> 2.75 → <font color=\"rgb(100,255,100)\">3</font>",
							"<b>Lvl 5 Cost:</b> $8,000 → <font color=\"rgb(100,255,100)\">$9,500</font>",
							"<b>Lvl 5 Damage:</b> 14 → <font color=\"rgb(100,255,100)\">15</font>",
							"<b>Lvl 5 Range:</b> 9.5 → <font color=\"rgb(100,255,100)\">10</font>",
							"<b>Lvl 5 Splash Damage:</b> 40 → <font color=\"rgb(100,255,100)\">45</font>",
							"<b>Lvl 5 Splash Radius:</b> 3 → <font color=\"rgb(100,255,100)\">3.5</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Medic",
						Points = {
							"<b>Limit:</b> 5 → <font color=\"rgb(255,100,100)\">4</font>",
							"<b>Lvl 0 Cost:</b> $500 → <font color=\"rgb(255,100,100)\">$400</font>",
							"<b>Lvl 1 Cost:</b> $500 → <font color=\"rgb(255,100,100)\">$400</font>",
							"<b>Lvl 2 Cost:</b> $750 → <font color=\"rgb(255,100,100)\">$675</font>",
							"<b>Lvl 5 Cost:</b> $16,000 → <font color=\"rgb(255,100,100)\">$15,000</font>",
							"<b>Lvl 5 Shield Recharge Time:</b> 2.5s → <font color=\"rgb(100,255,100)\">4s</font>",
							"<b>Uber Lvl 1 Duration:</b> 7.5s → <font color=\"rgb(100,255,100)\">$10s</font>",
							"<b>Uber Lvl 2 Duration:</b> 10s → <font color=\"rgb(100,255,100)\">$12.5s</font>",
							"<b>Uber Lvl 2 Damage Buff:</b> 27.5% → <font color=\"rgb(100,255,100)\">30%</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Farm",
						Points = {
							"<b>Limit:</b> 8 → <font color=\"rgb(100,255,100)\">12</font>",
							"<b>Lvl 0 Cost:</b> $250 → <font color=\"rgb(100,255,100)\">$300</font>",
							"<b>Lvl 1 Cost:</b> $200 → <font color=\"rgb(100,255,100)\">$250</font>",
							"<b>Lvl 2 Cost:</b> $550 → <font color=\"rgb(255,100,100)\">$500</font>",
							"<b>Lvl 2 Income:</b> $250 → <font color=\"rgb(255,100,100)\">$200</font>",
							"<b>Lvl 3 Cost:</b> $1,000 → <font color=\"rgb(100,255,100)\">$1,050</font>",
							"<b>Lvl 3 Income:</b> $500 → <font color=\"rgb(255,100,100)\">$400</font>",
							"<b>Lvl 4 Cost:</b> $2,500 → <font color=\"rgb(255,100,100)\">$2,100</font>",
							"<b>Lvl 5 Cost:</b> $5,000 → <font color=\"rgb(255,100,100)\">$4,000</font>",
							"<b>Lvl 5 Income:</b> $1,500 → <font color=\"rgb(255,100,100)\">$1,150</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Electroshocker",
						Points = {
							"<b>Shop Price:</b> 3,000 → <font color=\"rgb(255,100,100)\">2,500 Coins</font>",
							"<b>Category:</b> Advanced → Intermediate",
							"<b>Limit:</b> 4 → <font color=\"rgb(100,255,100)\">10</font>",
							"<b>Lvl 0 Cost:</b> $725 → <font color=\"rgb(255,100,100)\">$425</font>",
							"<b>Lvl 0 Firerate:</b> 0.85s → <font color=\"rgb(255,100,100)\">0.75s</font>",
							"<b>Lvl 0 Range:</b> 7.5 → <font color=\"rgb(100,255,100)\">10</font>",
							"<b>Lvl 0 Max Hits:</b> 2 → <font color=\"rgb(255,100,100)\">1</font>",
							"<b>Lvl 0 Shock Time:</b> 0.3s → <font color=\"rgb(255,100,100)\">0s</font>",
							"<b>Lvl 0 Defense Melt:</b> 5% → <font color=\"rgb(255,100,100)\">0%</font>",
							"<b>Lvl 1 Cost:</b> $300 → <font color=\"rgb(255,100,100)\">$200</font>",
							"<b>Lvl 1 Damage:</b> 3 → <font color=\"rgb(100,255,100)\">4</font>",
							"<b>Lvl 1 Range:</b> 9 → <font color=\"rgb(100,255,100)\">10</font>",
							"<b>Lvl 1 Max Hits:</b> 2 → <font color=\"rgb(255,100,100)\">1</font>",
							"<b>Lvl 1 Shock Time:</b> 0.3s → <font color=\"rgb(255,100,100)\">0s</font>",
							"<b>Lvl 1 Defense Melt:</b> 5% → <font color=\"rgb(255,100,100)\">0%</font>",
							"<b>Lvl 2 Hidden Detection:</b> Disabled → Enabled",
							"<b>Lvl 2 Flying Detection:</b> Enabled → Disabled",
							"<b>Lvl 2 Cost:</b> $600 → <font color=\"rgb(100,255,100)\">$625</font>",
							"<b>Lvl 2 Damage:</b> 4 → <font color=\"rgb(100,255,100)\">8</font>",
							"<b>Lvl 2 Range:</b> 10 → <font color=\"rgb(100,255,100)\">12.5</font>",
							"<b>Lvl 2 Max Hits:</b> 3 → <font color=\"rgb(255,100,100)\">1</font>",
							"<b>Lvl 2 Shock Time:</b> 0.3s → <font color=\"rgb(255,100,100)\">0s</font>",
							"<b>Lvl 2 Defense Melt:</b> 5% → <font color=\"rgb(255,100,100)\">0%</font>",
							"<b>Lvl 3 Flying Detection:</b> Enabled → Disabled",
							"<b>Lvl 3 Cost:</b> $2,000 → <font color=\"rgb(100,255,100)\">$2,500</font>",
							"<b>Lvl 3 Damage:</b> 8 → <font color=\"rgb(100,255,100)\">20</font>",
							"<b>Lvl 3 Firerate:</b> 0.75s → <font color=\"rgb(255,100,100)\">0.65s</font>",
							"<b>Lvl 3 Range:</b> 12 → <font color=\"rgb(100,255,100)\">14</font>",
							"<b>Lvl 3 Max Hits:</b> 4 → <font color=\"rgb(255,100,100)\">1</font>",
							"<b>Lvl 3 Shock Time:</b> 0.3s → <font color=\"rgb(255,100,100)\">0s</font>",
							"<b>Lvl 3 Defense Melt:</b> 10% → <font color=\"rgb(255,100,100)\">0%</font>",
							"<b>Lvl 4 Flying Detection:</b> Enabled → Disabled",
							"<b>Lvl 4 Cost:</b> $5,000 → <font color=\"rgb(100,255,100)\">$6,350</font>",
							"<b>Lvl 4 Damage:</b> 50 → <font color=\"rgb(100,255,100)\">125</font>",
							"<b>Lvl 4 Firerate:</b> 2.5s → <font color=\"rgb(255,100,100)\">2.25s</font>",
							"<b>Lvl 4 Range:</b> 14 → <font color=\"rgb(100,255,100)\">16</font>",
							"<b>Lvl 4 Max Hits:</b> 6 → <font color=\"rgb(255,100,100)\">2</font>",
							"<b>Lvl 4 Shock Time:</b> 1s → <font color=\"rgb(255,100,100)\">0.1s</font>",
							"<b>Lvl 4 Defense Melt:</b> 15% → <font color=\"rgb(255,100,100)\">0%</font>",
							"<b>Lvl 5 Flying Detection:</b> Enabled → Disabled",
							"<b>Lvl 5 Cost:</b> $15,000 → <font color=\"rgb(100,255,100)\">$16,935</font>",
							"<b>Lvl 5 Damage:</b> 100 → <font color=\"rgb(100,255,100)\">200</font>",
							"<b>Lvl 5 Firerate:</b> 2.5s → <font color=\"rgb(255,100,100)\">2.25s</font>",
							"<b>Lvl 5 Range:</b> 14 → <font color=\"rgb(100,255,100)\">17</font>",
							"<b>Lvl 5 Max Hits:</b> 8 → <font color=\"rgb(255,100,100)\">3</font>",
							"<b>Lvl 5 Shock Time:</b> 1.25s → <font color=\"rgb(255,100,100)\">0.15s</font>",
							"<b>Lvl 5 Defense Melt:</b> 15% → <font color=\"rgb(100,255,100)\">25%</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Tesla",
						Points = {
							"<b>Shop Price:</b> 6,000 Coins",
							"<b>Limit:</b> 2",
							"<b>Lvl 0 Lead Detection:</b> Enabled",
							"<b>Lvl 0 Cost:</b> $2,500",
							"<b>Lvl 0 Damage:</b> 20",
							"<b>Lvl 0 Firerate:</b> 2.5s",
							"<b>Lvl 0 Range:</b> 16",
							"<b>Lvl 0 Max Hits:</b> 5",
							"<b>Lvl 0 Shock Time:</b> 0.5s",
							"<b>Lvl 0 Chain Range:</b> 40",
							"<b>Lvl 1 Cost:</b> $1,856",
							"<b>Lvl 1 Damage:</b> 25",
							"<b>Lvl 1 Firerate:</b> 2.25s",
							"<b>Lvl 1 Range:</b> 16",
							"<b>Lvl 1 Max Hits:</b> 5",
							"<b>Lvl 1 Shock Time:</b> 0.5s",
							"<b>Lvl 1 Chain Range:</b> 40",
							"<b>Lvl 1 Flying Detection:</b> Enabled",
							"<b>Lvl 2 Cost:</b> $8,400",
							"<b>Lvl 2 Damage:</b> 40",
							"<b>Lvl 2 Firerate:</b> 1.8s",
							"<b>Lvl 2 Range:</b> 16.5",
							"<b>Lvl 2 Max Hits:</b> 7",
							"<b>Lvl 2 Shock Time:</b> 0.6s",
							"<b>Lvl 2 Chain Range:</b> 40",
							"<b>Lvl 2 Damage Threshold:</b> 1,400",
							"<b>Lvl 2 Smite Damage:</b> 85",
							"<b>Lvl 2 Smite Radius:</b> 2",
							"<b>Lvl 2 Smite Shock Time:</b> 2.5s",
							"<b>Lvl 3 Cost:</b> $18,450",
							"<b>Lvl 3 Damage:</b> 84",
							"<b>Lvl 3 Firerate:</b> 1.4s",
							"<b>Lvl 3 Range:</b> 16.5",
							"<b>Lvl 3 Max Hits:</b> 8",
							"<b>Lvl 3 Shock Time:</b> 0.3s",
							"<b>Lvl 3 Chain Range:</b> 40",
							"<b>Lvl 3 Damage Threshold:</b> 2,250",
							"<b>Lvl 3 Smite Damage:</b> 165",
							"<b>Lvl 3 Smite Radius:</b> 2",
							"<b>Lvl 3 Smite Shock Time:</b> 3.3s",
							"<b>Lvl 4 Cost:</b> $50,001",
							"<b>Lvl 4 Damage:</b> 105",
							"<b>Lvl 4 Firerate:</b> 1.2s",
							"<b>Lvl 4 Range:</b> 17.5",
							"<b>Lvl 4 Max Hits:</b> 12",
							"<b>Lvl 4 Shock Time:</b> 0.4s",
							"<b>Lvl 4 Chain Range:</b> 40",
							"<b>Lvl 4 Damage Threshold:</b> 4,900",
							"<b>Lvl 4 Smite Damage:</b> 260",
							"<b>Lvl 4 Smite Radius:</b> 2.5",
							"<b>Lvl 4 Smite Shock Time:</b> 2.5s"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Mortar",
						Points = {
							"<b>Limit:</b> 5 → <font color=\"rgb(255,100,100)\">3</font>",
							"<b>Placement Footprint:</b> 1.5 → <font color=\"rgb(100,255,100)\">1.75</font>",
							"<b>Lvl 0 Cost:</b> $900 → <font color=\"rgb(100,255,100)\">$1,000</font>",
							"<b>Lvl 0 Damage:</b> 12 → <font color=\"rgb(100,255,100)\">15</font>",
							"<b>Lvl 0 Range:</b> 20 → <font color=\"rgb(100,255,100)\">24</font>",
							"<b>Lvl 0 Splash Radius:</b> 6 → <font color=\"rgb(255,100,100)\">5.5</font>",
							"<b>Lvl 1 Cost:</b> $325 → <font color=\"rgb(100,255,100)\">$500</font>",
							"<b>Lvl 1 Damage:</b> 12 → <font color=\"rgb(100,255,100)\">15</font>",
							"<b>Lvl 1 Firerate:</b> 3s → <font color=\"rgb(255,100,100)\">2.75s</font>",
							"<b>Lvl 1 Range:</b> 20 → <font color=\"rgb(100,255,100)\">27</font>",
							"<b>Lvl 1 Splash Radius:</b> 6 → <font color=\"rgb(255,100,100)\">5.5</font>",
							"<b>Lvl 2 Cost:</b> $1400 → <font color=\"rgb(100,255,100)\">$2250</font>",
							"<b>Lvl 2 Damage:</b> 24 → <font color=\"rgb(100,255,100)\">35</font>",
							"<b>Lvl 2 Firerate:</b> 3s → <font color=\"rgb(255,100,100)\">2.75s</font>",
							"<b>Lvl 2 Range:</b> 24 → <font color=\"rgb(100,255,100)\">27</font>",
							"<b>Lvl 2 Splash Radius:</b> 7.5 → <font color=\"rgb(255,100,100)\">7</font>",
							"<b>Lvl 3 Cost:</b> $3250 → <font color=\"rgb(100,255,100)\">$4250</font>",
							"<b>Lvl 3 Damage:</b> 55 → <font color=\"rgb(100,255,100)\">65</font>",
							"<b>Lvl 3 Firerate:</b> 3s → <font color=\"rgb(255,100,100)\">2.75s</font>",
							"<b>Lvl 3 Range:</b> 27 → <font color=\"rgb(100,255,100)\">30</font>",
							"<b>Lvl 4 Cost:</b> $12000 → <font color=\"rgb(100,255,100)\">$19000</font>",
							"<b>Lvl 4 Damage:</b> 100 → <font color=\"rgb(100,255,100)\">125</font>",
							"<b>Lvl 4 Firerate:</b> 3s → <font color=\"rgb(255,100,100)\">2.75s</font>",
							"<b>Lvl 4 Range:</b> 27 → <font color=\"rgb(100,255,100)\">34</font>",
							"<b>Lvl 4 Cluster Count:</b> 3 → <font color=\"rgb(100,255,100)\">4</font>",
							"<b>Lvl 4 Cluster Damage:</b> 40 → <font color=\"rgb(255,100,100)\">30</font>",
							"<b>Lvl 4 Cost:</b> $25000 → <font color=\"rgb(100,255,100)\">$35500</font>",
							"<b>Lvl 4 Damage:</b> 150 → <font color=\"rgb(100,255,100)\">290</font>",
							"<b>Lvl 4 Firerate:</b> 3s → <font color=\"rgb(255,100,100)\">2.75s</font>",
							"<b>Lvl 4 Range:</b> 30 → <font color=\"rgb(100,255,100)\">34</font>",
							"<b>Lvl 4 Cluster Damage:</b> 50 → <font color=\"rgb(255,100,100)\">40</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Turret",
						Points = { "<b>Lvl 5 Range:</b> 26 → <font color=\"rgb(100,255,100)\">27</font>" }
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Mercenary Base",
						Points = {
							"<b>Removed Unit Limits</b>",
							"<b>Lvl 3 Cost:</b> $7,500 → <font color=\"rgb(100,255,100)\">$9,600</font>",
							"<b>Lvl 6 Cost:</b> $36,000 → <font color=\"rgb(100,255,100)\">$45,000</font>",
							"<b>Lvl 5 Damage Buff:</b> 15% → <font color=\"rgb(255,100,100)\">12.5%</font>",
							"<b>Lvl 6 Damage Buff:</b> 20% → <font color=\"rgb(255,100,100)\">15%</font>",
							"<b>Unit Wait Time:</b> 3s → <font color=\"rgb(100,255,100)\">5s</font>",
							"<b>Rifleman Unit:</b>",
							"<b>Lvl 0/1/2 Spawnrate:</b> 40s → <font color=\"rgb(255,100,100)\">30s</font>",
							"<b>Lvl 0/1/2 Lifespan:</b> 240s → <font color=\"rgb(255,100,100)\">150s</font>",
							"<b>Lvl 3/4/5 Spawnrate:</b> 40s → <font color=\"rgb(255,100,100)\">30s</font>",
							"<b>Lvl 3/4/5 Lifespan:</b> 240s → <font color=\"rgb(255,100,100)\">150s</font>",
							"<b>Lvl 3/4/5 Health:</b> 75 → <font color=\"rgb(100,255,100)\">80</font>",
							"<b>Lvl 3/4/5 Damage:</b> 11 → <font color=\"rgb(255,100,100)\">10</font>",
							"<b>Lvl 6 Spawnrate:</b> 40s → <font color=\"rgb(255,100,100)\">30s</font>",
							"<b>Lvl 6 Lifespan:</b> 240s → <font color=\"rgb(255,100,100)\">150s</font>",
							"<b>Lvl 6 Damage:</b> 25 → <font color=\"rgb(255,100,100)\">19</font>",
							"<b>Grenadier Unit:</b>",
							"<b>Lvl 0/1/2 Spawnrate:</b> 35s → <font color=\"rgb(255,100,100)\">25s</font>",
							"<b>Lvl 0/1/2 Lifespan:</b> 240s → <font color=\"rgb(255,100,100)\">150s</font>",
							"<b>Lvl 0/1/2 Damage:</b> 25 → <font color=\"rgb(255,100,100)\">20</font>",
							"<b>Lvl 0/1/2 Firerate:</b> 1.5s → <font color=\"rgb(255,100,100)\">1.4s</font>",
							"<b>Lvl 3/4/5 Spawnrate:</b> 35s → <font color=\"rgb(255,100,100)\">25s</font>",
							"<b>Lvl 3/4/5 Lifespan:</b> 240s → <font color=\"rgb(255,100,100)\">150s</font>",
							"<b>Lvl 3/4/5 Damage:</b> 40 → <font color=\"rgb(255,100,100)\">35</font>",
							"<b>Lvl 3/4/5 Firerate:</b> 1.25s → <font color=\"rgb(100,255,100)\">1.3s</font>",
							"<b>Lvl 3/4/5 Explosion Radius:</b> 5.5 → <font color=\"rgb(100,255,100)\">6</font>",
							"<b>Lvl 6 Spawnrate:</b> 35s → <font color=\"rgb(255,100,100)\">25s</font>",
							"<b>Lvl 6 Lifespan:</b> 240s → <font color=\"rgb(255,100,100)\">150s</font>",
							"<b>Lvl 6 Damage:</b> 75 → <font color=\"rgb(255,100,100)\">60</font>",
							"<b>Lvl 6 Firerate:</b> 1.1s → <font color=\"rgb(100,255,100)\">1.3s</font>",
							"<b>Lvl 6 Range:</b> 22.5 → <font color=\"rgb(255,100,100)\">22</font>",
							"<b>Riot Guard Unit:</b>",
							"<b>Lvl 4/5 Spawnrate:</b> 50s → <font color=\"rgb(255,100,100)\">40s</font>",
							"<b>Lvl 4/5 Lifespan:</b> 240s → <font color=\"rgb(255,100,100)\">75s</font>",
							"<b>Lvl 4/5 Health:</b> 1,000 → <font color=\"rgb(255,100,100)\">800</font>",
							"<b>Lvl 6 Spawnrate:</b> 50s → <font color=\"rgb(255,100,100)\">40s</font>",
							"<b>Lvl 6 Lifespan:</b> 240s → <font color=\"rgb(255,100,100)\">75s</font>",
							"<b>Lvl 6 Health:</b> 2,600 → <font color=\"rgb(255,100,100)\">2,000</font>",
							"<b>Field Medic Unit:</b>",
							"<b>Lvl 5 Lifespan:</b> 240s → <font color=\"rgb(255,100,100)\">150s</font>",
							"<b>Lvl 6 Lifespan:</b> 240s → <font color=\"rgb(255,100,100)\">150s</font>",
							"<b>Lvl 6 Health:</b> 700 → <font color=\"rgb(255,100,100)\">600</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Cowboy",
						Points = {
							"<b>Limit:</b> 10 → <font color=\"rgb(255,100,100)\">6</font>",
							"<b>Lvl 0 Cost:</b> $500 → <font color=\"rgb(255,100,100)\">$450</font>",
							"<b>Lvl 0 Damage:</b> 3 → <font color=\"rgb(255,100,100)\">2</font>",
							"<b>Lvl 0 Firerate:</b> 1s → <font color=\"rgb(255,100,100)\">0.6s</font>",
							"<b>Lvl 0 Range:</b> 14 → <font color=\"rgb(100,255,100)\">15</font>",
							"<b>Lvl 0 Income:</b> $30 → <font color=\"rgb(255,100,100)\">$20</font>",
							"<b>Lvl 0 Spin Duration:</b> 1.5s → <font color=\"rgb(100,255,100)\">1.75s</font>",
							"<b>Lvl 1 Damage:</b> 3 → <font color=\"rgb(255,100,100)\">2</font>",
							"<b>Lvl 1 Firerate:</b> 0.75s → <font color=\"rgb(255,100,100)\">0.5s</font>",
							"<b>Lvl 1 Range:</b> 14 → <font color=\"rgb(100,255,100)\">15</font>",
							"<b>Lvl 1 Income:</b> $30 → <font color=\"rgb(255,100,100)\">$20</font>",
							"<b>Lvl 2 Cost:</b> $550 → <font color=\"rgb(255,100,100)\">$450</font>",
							"<b>Lvl 2 Damage:</b> 5 → <font color=\"rgb(255,100,100)\">3</font>",
							"<b>Lvl 2 Firerate:</b> 0.75s → <font color=\"rgb(255,100,100)\">0.5s</font>",
							"<b>Lvl 2 Range:</b> 16 → <font color=\"rgb(100,255,100)\">17</font>",
							"<b>Lvl 2 Income:</b> $50 → <font color=\"rgb(255,100,100)\">$30</font>",
							"<b>Lvl 3 Cost:</b> $1,500 → <font color=\"rgb(100,255,100)\">$2,400</font>",
							"<b>Lvl 3 Damage:</b> 8 → <font color=\"rgb(100,255,100)\">14</font>",
							"<b>Lvl 3 Firerate:</b> 0.5s → <font color=\"rgb(100,255,100)\">0.8s</font>",
							"<b>Lvl 3 Range:</b> 20 → <font color=\"rgb(255,100,100)\">19</font>",
							"<b>Lvl 3 Income:</b> $50 → <font color=\"rgb(100,255,100)\">$65</font>",
							"<b>Lvl 4 Cost:</b> $3,000 → <font color=\"rgb(100,255,100)\">$4,600</font>",
							"<b>Lvl 4 Damage:</b> 8 → <font color=\"rgb(100,255,100)\">14</font>",
							"<b>Lvl 4 Firerate:</b> 0.25s → <font color=\"rgb(100,255,100)\">0.35s</font>",
							"<b>Lvl 4 Range:</b> 20 → <font color=\"rgb(255,100,100)\">19</font>",
							"<b>Lvl 4 Income:</b> $100 → <font color=\"rgb(100,255,100)\">$135</font>",
							"<b>Lvl 5 Cost:</b> $5,250 → <font color=\"rgb(100,255,100)\">$8,500</font>",
							"<b>Lvl 5 Damage:</b> 15 → <font color=\"rgb(100,255,100)\">22</font>",
							"<b>Lvl 5 Range:</b> 20 → <font color=\"rgb(100,255,100)\">21</font>",
							"<b>Lvl 5 Income:</b> $200 → <font color=\"rgb(255,100,100)\">$180</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Commander",
						Points = {
							"<b>Limit:</b> 4 → <font color=\"rgb(100,255,100)\">6</font>",
							"<b>Level 2 CTA Buff:</b> 15% → <font color=\"rgb(255,100,100)\">10%</font>",
							"<b>Level 3 CTA Buff:</b> 22.5% → <font color=\"rgb(255,100,100)\">15%</font>",
							"<b>Level 4 CTA Buff:</b> 30% → <font color=\"rgb(255,100,100)\">20% Support</font> Caravan Ability",
							"<b>Gunner APC Unit:</b>",
							"<b>Health:</b> 250 → <font color=\"rgb(255,100,100)\">200</font>",
							"<b>Damage:</b> 10 → <font color=\"rgb(255,100,100)\">8</font>",
							"<b>Missile APC Unit:</b>",
							"<b>Flying Detection:</b> Enabled → Disabled",
							"<b>Health:</b> 400 → <font color=\"rgb(255,100,100)\">300</font>",
							"<b>Damage:</b> 50 → <font color=\"rgb(255,100,100)\">40</font>",
							"<b>Hidden Detection:</b> Enabled → Disabled",
							"<b>Flying Detection:</b> Enabled → Disabled",
							"<b>Lvl 0 Cost:</b> $850 → <font color=\"rgb(255,100,100)\">$650</font>",
							"<b>Lvl 0 Range:</b> 9 → <font color=\"rgb(100,255,100)\">10</font>",
							"<b>Lvl 0 Firerate Buff:</b> 12.5% → <font color=\"rgb(255,100,100)\">10%</font>",
							"<b>Hidden Detection:</b> Enabled → Disabled",
							"<b>Flying Detection:</b> Enabled → Disabled",
							"<b>Lvl 1 Cost:</b> $300 → <font color=\"rgb(100,255,100)\">$400</font>",
							"<b>Lvl 1 Range:</b> 9 → <font color=\"rgb(100,255,100)\">10</font>",
							"<b>Lvl 2 Cost:</b> $2,500 → <font color=\"rgb(255,100,100)\">$2,250</font>",
							"<b>Lvl 2 Damage:</b> 10 → <font color=\"rgb(100,255,100)\">15</font>",
							"<b>Lvl 2 Range:</b> 11 → <font color=\"rgb(100,255,100)\">13</font>",
							"<b>Lvl 3 Cost:</b> $5,500 → <font color=\"rgb(255,100,100)\">$4,500</font>",
							"<b>Lvl 3 Damage:</b> 15 → <font color=\"rgb(100,255,100)\">30</font>",
							"<b>Lvl 3 Range:</b> 12.5 → <font color=\"rgb(100,255,100)\">15</font>",
							"<b>Lvl 4 Cost:</b> $15,000 → <font color=\"rgb(255,100,100)\">$14,000</font>",
							"<b>Lvl 4 Damage:</b> 25 → <font color=\"rgb(100,255,100)\">50</font>",
							"<b>Lvl 4 Range:</b> 14 → <font color=\"rgb(100,255,100)\">17</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "DJ Booth",
						Points = {
							"<b>Range Track:</b> ",
							"<b>Level 3 Max Hits:</b> 8 → <font color=\"rgb(255,100,100)\">6</font>",
							"<b>Level 4 Max Hits:</b> 9 → <font color=\"rgb(255,100,100)\">7</font>",
							"<b>Level 4 Knockback:</b> 22.5 → <font color=\"rgb(255,100,100)\">20</font>",
							"<b>Level 5 Max Hits:</b> 10 → <font color=\"rgb(255,100,100)\">8</font>",
							"<b>Damage Track:</b> ",
							"<b>Level 3 Defense Melt:</b> 5% → <font color=\"rgb(255,100,100)\">3%</font>",
							"<b>Level 3 Defense Melt Cap:</b> 25% → <font color=\"rgb(255,100,100)\">12%</font>",
							"<b>Level 4 Defense Melt:</b> 7% → <font color=\"rgb(255,100,100)\">5%</font>",
							"<b>Level 4 Defense Melt Cap:</b> 25% → <font color=\"rgb(255,100,100)\">15%</font>",
							"<b>Level 5 Defense Melt:</b> 10% → <font color=\"rgb(255,100,100)\">6%</font>",
							"<b>Level 5 Defense Melt Cap:</b> 25% → <font color=\"rgb(255,100,100)\">18%</font>",
							"<b>Lvl 0 Cost:</b> $1,200 → <font color=\"rgb(255,100,100)\">$850</font>",
							"<b>Trinity Buffs:</b> ",
							"<b>Inactive Range Boost:</b> 12.5% → <font color=\"rgb(255,100,100)\">10%</font>",
							"<b>Inactive Eco Boost:</b> 7.5% → <font color=\"rgb(255,100,100)\">5%</font>",
							"<b>Inactive Damage Boost:</b> 10% → <font color=\"rgb(255,100,100)\">7.5%</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Minigunner",
						Points = {
							"<b>Lvl 4 Cost:</b> $17,000 → <font color=\"rgb(255,100,100)\">$15,500</font>",
							"<b>Lvl 4 Damage:</b> 17 → <font color=\"rgb(255,100,100)\">15</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Ranger",
						Points = {
							"<b>Limit:</b> 7 → <font color=\"rgb(100,255,100)\">8</font>",
							"<b>Lvl 0 Max Hits:</b> 1",
							"<b>Lvl 0 Damage:</b> 80 → <font color=\"rgb(100,255,100)\">100</font>",
							"<b>Lvl 0 Firerate:</b> 4.5s → <font color=\"rgb(100,255,100)\">6s</font>",
							"<b>Lvl 0 Range:</b> 50 → <font color=\"rgb(100,255,100)\">70</font>",
							"<b>Lvl 1 Damage:</b> 80 → <font color=\"rgb(100,255,100)\">100</font>",
							"<b>Lvl 1 Firerate:</b> 3.5s → <font color=\"rgb(100,255,100)\">4.75s</font>",
							"<b>Lvl 1 Range:</b> 50 → <font color=\"rgb(100,255,100)\">70</font>",
							"<b>Lvl 2 Cost:</b> $4,500 → <font color=\"rgb(100,255,100)\">$5,500</font>",
							"<b>Lvl 2 Damage:</b> 140 → <font color=\"rgb(100,255,100)\">185</font>",
							"<b>Lvl 2 Firerate:</b> 3.5s → <font color=\"rgb(100,255,100)\">4.75s</font>",
							"<b>Lvl 2 Range:</b> 50 → <font color=\"rgb(100,255,100)\">70</font>",
							"<b>Lvl 3 Range Buff:</b> 15% → <font color=\"rgb(255,100,100)\">10%</font>",
							"<b>Lvl 3 Cost:</b> $13,500 → <font color=\"rgb(100,255,100)\">$15,750</font>",
							"<b>Lvl 3 Damage:</b> 300 → <font color=\"rgb(100,255,100)\">430</font>",
							"<b>Lvl 3 Firerate:</b> 3.25s → <font color=\"rgb(100,255,100)\">4.5s</font>",
							"<b>Lvl 3 Range:</b> 50 → <font color=\"rgb(100,255,100)\">70</font>",
							"<b>Lvl 3 Range Buff:</b> 15% → <font color=\"rgb(255,100,100)\">10%</font>",
							"<b>Lvl 4 Cost:</b> $30,000 → <font color=\"rgb(255,100,100)\">$25,000</font>",
							"<b>Lvl 4 Damage:</b> 1,050 → <font color=\"rgb(255,100,100)\">875</font>",
							"<b>Lvl 4 Firerate:</b> 7s → <font color=\"rgb(100,255,100)\">8.5s</font>",
							"<b>Lvl 4 Range:</b> 50 → <font color=\"rgb(100,255,100)\">70</font>",
							"<b>Lvl 4 Explosion Damage:</b> 150 → <font color=\"rgb(100,255,100)\">375</font>",
							"<b>Lvl 4 Explosion Max Hits:</b> N/A → 1",
							"<b>Lvl 4 Range Buff:</b> 15% → <font color=\"rgb(255,100,100)\">10%</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Pursuit",
						Points = {
							"<b>Limit:</b> 5 → <font color=\"rgb(100,255,100)\">6</font>",
							"<b>Patrol Cooldown:</b> 20s → <font color=\"rgb(255,100,100)\">10s</font>",
							"<b>Level 4A Patrol Range:</b> 18.5 → <font color=\"rgb(255,100,100)\">10</font>",
							"<b>Level 4B Patrol Range:</b> 17.5 → <font color=\"rgb(100,255,100)\">18</font>",
							"<b>Level 5A Patrol Range:</b> 21 → <font color=\"rgb(255,100,100)\">10</font>",
							"<b>Level 5B Patrol Range:</b> 19.5 → <font color=\"rgb(100,255,100)\">20</font>",
							"<b>Level 0 Speed:</b> 30 → <font color=\"rgb(100,255,100)\">35</font>",
							"<b>Level 1 Speed:</b> 16 → <font color=\"rgb(100,255,100)\">35</font>",
							"<b>Level 2 Speed:</b> 25 → <font color=\"rgb(100,255,100)\">35</font>",
							"<b>Level 3 Speed:</b> 25 → <font color=\"rgb(100,255,100)\">35</font>",
							"<b>Level 4A Speed:</b> 25 → <font color=\"rgb(100,255,100)\">35</font>",
							"<b>Level 4B Speed:</b> 25 → <font color=\"rgb(100,255,100)\">45</font>",
							"<b>Level 5A Speed:</b> 25 → <font color=\"rgb(100,255,100)\">35</font>",
							"<b>Level 5B Speed:</b> 25 → <font color=\"rgb(100,255,100)\">45</font>",
							"<b>Lvl 0 Cost:</b> $3,000 → <font color=\"rgb(100,255,100)\">$5,000</font>",
							"<b>Lvl 0 Damage:</b> 6 → <font color=\"rgb(100,255,100)\">7</font>",
							"<b>Lvl 0 Firerate:</b> 0.25s → <font color=\"rgb(255,100,100)\">0.2s</font>",
							"<b>Lvl 0 Range:</b> 7 → <font color=\"rgb(255,100,100)\">6</font>",
							"<b>Lvl 0 Ammo:</b> 35 → <font color=\"rgb(100,255,100)\">50</font>",
							"<b>Lvl 0 Reload Time:</b> 4s → <font color=\"rgb(255,100,100)\">3.5s</font>",
							"<b>Lvl 1 Cost:</b> $1,200 → <font color=\"rgb(100,255,100)\">$1,750</font>",
							"<b>Lvl 1 Damage:</b> 8 → <font color=\"rgb(100,255,100)\">10</font>",
							"<b>Lvl 1 Firerate:</b> 0.25s → <font color=\"rgb(255,100,100)\">0.2s</font>",
							"<b>Lvl 1 Range:</b> 8 → <font color=\"rgb(255,100,100)\">6</font>",
							"<b>Lvl 1 Ammo:</b> 35 → <font color=\"rgb(100,255,100)\">50</font>",
							"<b>Lvl 1 Reload Time:</b> 4s → <font color=\"rgb(255,100,100)\">3.5s</font>",
							"<b>Lvl 2 Cost:</b> $1,850 → <font color=\"rgb(100,255,100)\">$3,000</font>",
							"<b>Lvl 2 Firerate:</b> 0.25s → <font color=\"rgb(255,100,100)\">0.15s</font>",
							"<b>Lvl 2 Range:</b> 8.5 → <font color=\"rgb(255,100,100)\">7</font>",
							"<b>Lvl 2 Ammo:</b> 50 → <font color=\"rgb(100,255,100)\">65</font>",
							"<b>Lvl 2 Reload Time:</b> 4s → <font color=\"rgb(255,100,100)\">3s</font>",
							"<b>Lvl 3 Firerate:</b> 0.2s → <font color=\"rgb(255,100,100)\">0.15s</font>",
							"<b>Lvl 3 Range:</b> 8.5 → <font color=\"rgb(255,100,100)\">7</font>",
							"<b>Lvl 3 Ammo:</b> 75 → <font color=\"rgb(255,100,100)\">65</font>",
							"<b>Lvl 3 Reload Time:</b> 3.5s → <font color=\"rgb(255,100,100)\">3s</font>",
							"<b>Lvl 3 Explosion Damage:</b> 35 → <font color=\"rgb(100,255,100)\">45</font>",
							"<b>Lvl 3 Explosion Radius:</b> 3 → <font color=\"rgb(100,255,100)\">4</font>",
							"<b>Lvl 3 Missile Cooldown:</b> 7s → <font color=\"rgb(255,100,100)\">4s</font>",
							"<b>TOP PATH:</b>",
							"<b>Lvl 4 Cost:</b> $16,000 → <font color=\"rgb(100,255,100)\">$18,000</font>",
							"<b>Lvl 4 Rev-up Time:</b> 1.5s → <font color=\"rgb(255,100,100)\">0s</font>",
							"<b>Lvl 4 Damage:</b> 12 → <font color=\"rgb(100,255,100)\">24</font>",
							"<b>Lvl 4 Firerate:</b> 0.1s → <font color=\"rgb(100,255,100)\">0.12s</font>",
							"<b>Lvl 4 Range:</b> 11 → <font color=\"rgb(255,100,100)\">8</font>",
							"<b>Lvl 4 Ammo:</b> 150 → <font color=\"rgb(255,100,100)\">75</font>",
							"<b>Lvl 4 Explosion Damage:</b> 35 → <font color=\"rgb(100,255,100)\">45</font>",
							"<b>Lvl 4 Explosion Radius:</b> 3 → <font color=\"rgb(100,255,100)\">4</font>",
							"<b>Lvl 4 Missile Cooldown:</b> 6s → <font color=\"rgb(100,255,100)\">8s</font>",
							"<b>BOTTOM PATH:</b>",
							"<b>Lvl 4 Cost:</b> $10,000 → <font color=\"rgb(255,100,100)\">$8,500</font>",
							"<b>Lvl 4 Firerate:</b> 0.2s → <font color=\"rgb(255,100,100)\">0.15s</font>",
							"<b>Lvl 4 Range:</b> 11 → <font color=\"rgb(255,100,100)\">10</font>",
							"<b>Lvl 4 Ammo:</b> 75 → <font color=\"rgb(255,100,100)\">65</font>",
							"<b>Lvl 4 Reload Time:</b> 3.5s → <font color=\"rgb(255,100,100)\">3s</font>",
							"<b>Lvl 4 Explosion Damage:</b> 25 → <font color=\"rgb(100,255,100)\">45</font>",
							"<b>Lvl 4 Explosion Radius:</b> 6 → <font color=\"rgb(100,255,100)\">7.5</font>",
							"<b>Lvl 4 Missile Cooldown:</b> 3s → <font color=\"rgb(100,255,100)\">4s</font>",
							"<b>TOP PATH:</b>",
							"<b>Lvl 5 Cost:</b> $42,500 → <font color=\"rgb(100,255,100)\">$45,000</font>",
							"<b>Lvl 5 Rev-up Time:</b> 1.5s → <font color=\"rgb(255,100,100)\">0s</font>",
							"<b>Lvl 5 Damage:</b> 26 → <font color=\"rgb(100,255,100)\">50</font>",
							"<b>Lvl 5 Range:</b> 12 → <font color=\"rgb(255,100,100)\">8</font>",
							"<b>Lvl 5 Ammo:</b> 200 → <font color=\"rgb(255,100,100)\">75</font>",
							"<b>Lvl 5 Reload Time:</b> 2.5s → <font color=\"rgb(100,255,100)\">3s</font>",
							"<b>Lvl 5 Explosion Damage:</b> 35 → <font color=\"rgb(100,255,100)\">45</font>",
							"<b>Lvl 5 Missile Firerate:</b> 0.25s → <font color=\"rgb(100,255,100)\">0.5s</font>",
							"<b>Lvl 5 Missile Cooldown:</b> 6s → <font color=\"rgb(100,255,100)\">8s</font>",
							"<b>BOTTOM PATH:</b>",
							"<b>Lvl 5 Cost:</b> $28,500 → <font color=\"rgb(255,100,100)\">$15,000</font>",
							"<b>Lvl 5 Damage:</b> 12 → <font color=\"rgb(255,100,100)\">10</font>",
							"<b>Lvl 5 Firerate:</b> 0.2s → <font color=\"rgb(255,100,100)\">0.15s</font>",
							"<b>Lvl 5 Ammo:</b> 75 → <font color=\"rgb(255,100,100)\">65</font>",
							"<b>Lvl 5 Reload Time:</b> 2.25s → <font color=\"rgb(100,255,100)\">3s</font>",
							"<b>Lvl 5 Explosion Radius:</b> 6 → <font color=\"rgb(100,255,100)\">7.5</font>",
							"<b>Lvl 5 Missile Cooldown:</b> 3s → <font color=\"rgb(100,255,100)\">4s</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Golden Scout",
						Points = {
							"<b>Limit:</b> 16 → N/A",
							"<b>Lvl 2 Cost:</b> $500 → <font color=\"rgb(100,255,100)\">$600</font>",
							"<b>Lvl 3 Cost:</b> $2,325 → <font color=\"rgb(255,100,100)\">$2,250</font>",
							"<b>Lvl 3 Damage:</b> 40 → <font color=\"rgb(255,100,100)\">35</font>",
							"<b>Lvl 4 Cost:</b> $5,500 → <font color=\"rgb(255,100,100)\">$3,400</font>",
							"<b>Lvl 4 Damage:</b> 50 → <font color=\"rgb(255,100,100)\">35</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Golden Soldier",
						Points = {
							"<b>Lvl 0 Cost:</b> $500 → <font color=\"rgb(255,100,100)\">$450</font>",
							"<b>Lvl 0 Range:</b> 18 → <font color=\"rgb(255,100,100)\">17</font>",
							"<b>Lvl 0 Burst Count:</b> 4 → <font color=\"rgb(255,100,100)\">2</font>",
							"<b>Lvl 0 Burst Cooldown:</b> 0.75s → <font color=\"rgb(255,100,100)\">0.33s</font>",
							"<b>Lvl 1 Cost:</b> $250 → <font color=\"rgb(255,100,100)\">$100</font>",
							"<b>Lvl 1 Range:</b> 18 → <font color=\"rgb(255,100,100)\">17</font>",
							"<b>Lvl 1 Burst Count:</b> 5 → <font color=\"rgb(255,100,100)\">2</font>",
							"<b>Lvl 1 Burst Cooldown:</b> 0.5s → <font color=\"rgb(255,100,100)\">0.33s</font>",
							"<b>Lvl 2 Cost:</b> $800 → <font color=\"rgb(255,100,100)\">$750</font>",
							"<b>Lvl 2 Burst Count:</b> 5 → <font color=\"rgb(255,100,100)\">2</font>",
							"<b>Lvl 2 Burst Cooldown:</b> 0.5s → <font color=\"rgb(255,100,100)\">0.25s</font>",
							"<b>Lvl 3 Cost:</b> $5,750 → <font color=\"rgb(255,100,100)\">$4,600</font>",
							"<b>Lvl 3 Damage:</b> 4 → <font color=\"rgb(100,255,100)\">5</font>",
							"<b>Lvl 3 Firerate:</b> 0.08s → <font color=\"rgb(100,255,100)\">0.12s</font>",
							"<b>Lvl 4 Cost:</b> $14,500 → <font color=\"rgb(255,100,100)\">$11,111</font>",
							"<b>Lvl 4 Damage:</b> 10 → <font color=\"rgb(100,255,100)\">12</font>",
							"<b>Lvl 4 Firerate:</b> 0.08s → <font color=\"rgb(100,255,100)\">0.12s</font>",
							"<b>Lvl 4 Range:</b> 24 → <font color=\"rgb(255,100,100)\">22</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Golden Pyromancer",
						Points = {
							"<b>Lvl 0 Cost:</b> $800 → <font color=\"rgb(255,100,100)\">$750</font>",
							"<b>Lvl 0 Range:</b> 7.5 → <font color=\"rgb(100,255,100)\">9</font>",
							"<b>Lvl 0 Burn Damage:</b> 1 → <font color=\"rgb(100,255,100)\">2</font>",
							"<b>Lvl 0 Burn Time:</b> 3s → <font color=\"rgb(100,255,100)\">5s</font>",
							"<b>Lvl 0 Defense Melt:</b> 0% → <font color=\"rgb(100,255,100)\">2%</font>",
							"<b>Lvl 1 Cost:</b> $350 → <font color=\"rgb(255,100,100)\">$300</font>",
							"<b>Lvl 1 Firerate:</b> 0.25s → <font color=\"rgb(255,100,100)\">0.15s</font>",
							"<b>Lvl 1 Range:</b> 10 → <font color=\"rgb(100,255,100)\">11</font>",
							"<b>Lvl 1 Burn Damage:</b> 1 → <font color=\"rgb(100,255,100)\">2</font>",
							"<b>Lvl 1 Burn Tick:</b> 0.75s → <font color=\"rgb(100,255,100)\">1s</font>",
							"<b>Lvl 1 Burn Time:</b> 3s → <font color=\"rgb(100,255,100)\">5s</font>",
							"<b>Lvl 1 Defense Melt:</b> 0% → <font color=\"rgb(100,255,100)\">2%</font>",
							"<b>Lvl 1 Pierce:</b> 4 → <font color=\"rgb(100,255,100)\">5</font>",
							"<b>Lvl 2 Cost:</b> $750 → <font color=\"rgb(100,255,100)\">$800</font>",
							"<b>Lvl 2 Firerate:</b> 0.25s → <font color=\"rgb(255,100,100)\">0.15s</font>",
							"<b>Lvl 2 Range:</b> 10 → <font color=\"rgb(100,255,100)\">11</font>",
							"<b>Lvl 2 Burn Tick:</b> 0.75s → <font color=\"rgb(100,255,100)\">1s</font>",
							"<b>Lvl 2 Burn Time:</b> 3s → <font color=\"rgb(100,255,100)\">5s</font>",
							"<b>Lvl 2 Defense Melt:</b> 0% → <font color=\"rgb(100,255,100)\">2%</font>",
							"<b>Lvl 3 Cost:</b> $1,750 → <font color=\"rgb(100,255,100)\">$2,444</font>",
							"<b>Lvl 3 Damage:</b> 3 → <font color=\"rgb(100,255,100)\">4</font>",
							"<b>Lvl 3 Firerate:</b> 0.25s → <font color=\"rgb(255,100,100)\">0.15s</font>",
							"<b>Lvl 3 Range:</b> 10 → <font color=\"rgb(100,255,100)\">13.5</font>",
							"<b>Lvl 3 Burn Damage:</b> 3 → <font color=\"rgb(100,255,100)\">5</font>",
							"<b>Lvl 3 Burn Tick:</b> 0.5s → <font color=\"rgb(100,255,100)\">1s</font>",
							"<b>Lvl 3 Burn Time:</b> 6s → <font color=\"rgb(100,255,100)\">9s</font>",
							"<b>Lvl 3 Defense Melt:</b> 5% → <font color=\"rgb(100,255,100)\">7%</font>",
							"<b>Lvl 3 Pierce:</b> 6 → <font color=\"rgb(100,255,100)\">8</font>",
							"<b>Lvl 4 Cost:</b> $5,750 → <font color=\"rgb(100,255,100)\">$9,800</font>",
							"<b>Lvl 4 Damage:</b> 4 → <font color=\"rgb(100,255,100)\">9</font>",
							"<b>Lvl 4 Firerate:</b> 0.25s → <font color=\"rgb(255,100,100)\">0.15s</font>",
							"<b>Lvl 4 Range:</b> 10 → <font color=\"rgb(100,255,100)\">13.5</font>",
							"<b>Lvl 4 Burn Damage:</b> 6 → <font color=\"rgb(100,255,100)\">15</font>",
							"<b>Lvl 4 Burn Tick:</b> 0.5s → <font color=\"rgb(100,255,100)\">1s</font>",
							"<b>Lvl 4 Burn Time:</b> 12s → <font color=\"rgb(100,255,100)\">360s</font>",
							"<b>Lvl 4 Defense Melt:</b> 5% → <font color=\"rgb(100,255,100)\">10%</font>",
							"<b>Lvl 4 Pierce:</b> 6 → <font color=\"rgb(100,255,100)\">8</font>",
							"<b>Lvl 5 Cost:</b> $9,500 → <font color=\"rgb(100,255,100)\">$21,435</font>",
							"<b>Lvl 5 Damage:</b> 8 → <font color=\"rgb(100,255,100)\">12</font>",
							"<b>Lvl 5 Firerate:</b> 0.25s → <font color=\"rgb(255,100,100)\">0.15s</font>",
							"<b>Lvl 5 Range:</b> 12 → <font color=\"rgb(100,255,100)\">15</font>",
							"<b>Lvl 5 Burn Damage:</b> 8 → <font color=\"rgb(100,255,100)\">40</font>",
							"<b>Lvl 5 Burn Tick:</b> 0.5s → <font color=\"rgb(100,255,100)\">1s</font>",
							"<b>Lvl 5 Burn Time:</b> 20s → <font color=\"rgb(100,255,100)\">360s</font>",
							"<b>Lvl 5 Defense Melt:</b> 10% → <font color=\"rgb(100,255,100)\">15%</font>",
							"<b>Lvl 5 Pierce:</b> 10 → <font color=\"rgb(100,255,100)\">12</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Golden Crook Boss",
						Points = {
							"<b>Pistol Goon Unit:</b>",
							"<b>Spawnrate:</b> 50s → <font color=\"rgb(255,100,100)\">45s</font>",
							"<b>Lifespan:</b> 150s → <font color=\"rgb(100,255,100)\">200s</font>",
							"<b>Health:</b> 25 → <font color=\"rgb(100,255,100)\">40</font>",
							"<b>Damage:</b> 3 → <font color=\"rgb(100,255,100)\">4</font>",
							"<b>Range:</b> 20 → <font color=\"rgb(255,100,100)\">17</font>",
							"<b>Tommy Goon Unit:</b>",
							"<b>Spawnrate:</b> 50s → <font color=\"rgb(255,100,100)\">31s</font>",
							"<b>Lifespan:</b> 200s → <font color=\"rgb(255,100,100)\">150s</font>",
							"<b>Limit:</b> 4 → <font color=\"rgb(255,100,100)\">3</font>",
							"<b>Health:</b> 125 → <font color=\"rgb(100,255,100)\">175</font>",
							"<b>Lvl 0 Damage:</b> 5 → <font color=\"rgb(100,255,100)\">6</font>",
							"<b>Lvl 0 Range:</b> 17.5 → <font color=\"rgb(100,255,100)\">20</font>",
							"<b>Lvl 0 Health:</b> 125 → <font color=\"rgb(100,255,100)\">175</font>",
							"<b>Lvl 1 Damage:</b> 12 → <font color=\"rgb(255,100,100)\">8</font>",
							"<b>Lvl 1 Firerate:</b> 0.1s → <font color=\"rgb(100,255,100)\">0.12s</font>",
							"<b>Lvl 1 Range:</b> 20 → <font color=\"rgb(100,255,100)\">21</font>",
							"<b>Lvl 1 Health:</b> 225 → <font color=\"rgb(100,255,100)\">300</font>",
							"<b>Spawnrate:</b> 50s → <font color=\"rgb(255,100,100)\">31s</font>",
							"<b>Lifespan:</b> 200s → <font color=\"rgb(255,100,100)\">150s</font>",
							"<b>Limit:</b> 4 → <font color=\"rgb(255,100,100)\">3</font>",
							"<b>Lvl 0 Cost:</b> $800 → <font color=\"rgb(100,255,100)\">$2,250</font>",
							"<b>Lvl 0 Damage:</b> 4 → <font color=\"rgb(100,255,100)\">12</font>",
							"<b>Lvl 0 Firerate:</b> 0.9s → <font color=\"rgb(255,100,100)\">0.8s</font>",
							"<b>Lvl 0 Range:</b> 14 → <font color=\"rgb(100,255,100)\">15</font>",
							"<b>Lvl 0 Flying Detection:</b> Disabled → Enabled",
							"<b>Lvl 1 Cost:</b> $500 → <font color=\"rgb(100,255,100)\">$1,325</font>",
							"<b>Lvl 1 Damage:</b> 6 → <font color=\"rgb(100,255,100)\">14</font>",
							"<b>Lvl 1 Firerate:</b> 0.7s → <font color=\"rgb(255,100,100)\">0.55s</font>",
							"<b>Lvl 1 Range:</b> 14 → <font color=\"rgb(100,255,100)\">15</font>",
							"<b>Lvl 2 Cost:</b> $1,500 → <font color=\"rgb(100,255,100)\">$3,750</font>",
							"<b>Lvl 2 Damage:</b> 10 → <font color=\"rgb(100,255,100)\">25</font>",
							"<b>Lvl 2 Firerate:</b> 0.7s → <font color=\"rgb(255,100,100)\">0.55s</font>",
							"<b>Lvl 2 Range:</b> 15 → <font color=\"rgb(100,255,100)\">17.5</font>",
							"<b>Lvl 3 Cost:</b> $6,000 → <font color=\"rgb(100,255,100)\">$18,500</font>",
							"<b>Lvl 3 Damage:</b> 10 → <font color=\"rgb(100,255,100)\">25</font>",
							"<b>Lvl 3 Firerate:</b> 0.18s → <font color=\"rgb(255,100,100)\">0.15s</font>",
							"<b>Lvl 3 Range:</b> 16 → <font color=\"rgb(100,255,100)\">21</font>",
							"<b>Lvl 4 Cost:</b> $30,000 → <font color=\"rgb(100,255,100)\">$35,000</font>",
							"<b>Lvl 4 Damage:</b> 20 → <font color=\"rgb(100,255,100)\">36</font>",
							"<b>Lvl 4 Firerate:</b> 0.1s → <font color=\"rgb(100,255,100)\">0.12s</font>",
							"<b>Lvl 4 Range:</b> 17.5 → <font color=\"rgb(100,255,100)\">21</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Golden Cowboy",
						Points = {
							"<b>Limit:</b> 10 → <font color=\"rgb(255,100,100)\">6</font>",
							"<b>Lvl 0 Damage:</b> 4 → <font color=\"rgb(255,100,100)\">2</font>",
							"<b>Lvl 0 Firerate:</b> 1s → <font color=\"rgb(255,100,100)\">0.35s</font>",
							"<b>Lvl 0 Range:</b> 14 → <font color=\"rgb(100,255,100)\">15</font>",
							"<b>Lvl 0 Income:</b> $35 → <font color=\"rgb(255,100,100)\">$20</font>",
							"<b>Lvl 0 Spin Duration:</b> 1.5s → <font color=\"rgb(100,255,100)\">1.75s</font>",
							"<b>Lvl 1 Cost:</b> $150 → <font color=\"rgb(100,255,100)\">$225</font>",
							"<b>Lvl 1 Damage:</b> 4 → <font color=\"rgb(255,100,100)\">2</font>",
							"<b>Lvl 1 Firerate:</b> 0.75s → <font color=\"rgb(255,100,100)\">0.3s</font>",
							"<b>Lvl 1 Range:</b> 14 → <font color=\"rgb(100,255,100)\">17</font>",
							"<b>Lvl 1 Income:</b> $35 → <font color=\"rgb(255,100,100)\">$20</font>",
							"<b>Lvl 2 Hidden Detection:</b> Disabled → Enabled",
							"<b>Lvl 2 Cost:</b> $600 → <font color=\"rgb(100,255,100)\">$1,000</font>",
							"<b>Lvl 2 Damage:</b> 6 → <font color=\"rgb(255,100,100)\">4</font>",
							"<b>Lvl 2 Firerate:</b> 0.75s → <font color=\"rgb(255,100,100)\">0.3s</font>",
							"<b>Lvl 2 Range:</b> 16 → <font color=\"rgb(100,255,100)\">17</font>",
							"<b>Lvl 2 Income:</b> $60 → <font color=\"rgb(255,100,100)\">$40</font>",
							"<b>Lvl 3 Cost:</b> $1,750 → <font color=\"rgb(100,255,100)\">$4,500</font>",
							"<b>Lvl 3 Damage:</b> 10 → <font color=\"rgb(100,255,100)\">15</font>",
							"<b>Lvl 3 Firerate:</b> 0.5s → <font color=\"rgb(255,100,100)\">0.4s</font>",
							"<b>Lvl 3 Range:</b> 18 → <font color=\"rgb(100,255,100)\">19</font>",
							"<b>Lvl 3 Income:</b> $60 → <font color=\"rgb(100,255,100)\">$75</font>",
							"<b>Lvl 4 Cost:</b> $4,750 → <font color=\"rgb(100,255,100)\">$7,500</font>",
							"<b>Lvl 4 Damage:</b> 10 → <font color=\"rgb(100,255,100)\">15</font>",
							"<b>Lvl 4 Firerate:</b> 0.25s → <font color=\"rgb(255,100,100)\">0.2s</font>",
							"<b>Lvl 4 Range:</b> 20 → <font color=\"rgb(255,100,100)\">19</font>",
							"<b>Lvl 5 Cost:</b> $9,500 → <font color=\"rgb(100,255,100)\">$15,000</font>",
							"<b>Lvl 5 Damage:</b> 24 → <font color=\"rgb(100,255,100)\">30</font>",
							"<b>Lvl 5 Firerate:</b> 0.25s → <font color=\"rgb(255,100,100)\">0.2s</font>",
							"<b>Lvl 5 Range:</b> 20 → <font color=\"rgb(100,255,100)\">21</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Golden Minigunner",
						Points = {
							"<b>Limit:</b> 12 → N/A",
							"<b>Lvl 0 Cost:</b> $3,000 → <font color=\"rgb(255,100,100)\">$2,000</font>",
							"<b>Lvl 0 Rev-up Time:</b> 1.4s → <font color=\"rgb(255,100,100)\">0.8s</font>",
							"<b>Lvl 0 Damage:</b> 3 → <font color=\"rgb(255,100,100)\">2</font>",
							"<b>Lvl 0 Range:</b> 15 → <font color=\"rgb(100,255,100)\">16</font>",
							"<b>Lvl 1 Cost:</b> $900 → <font color=\"rgb(255,100,100)\">$250</font>",
							"<b>Lvl 1 Rev-up Time:</b> 1.2s → <font color=\"rgb(255,100,100)\">0.8s</font>",
							"<b>Lvl 1 Damage:</b> 4 → <font color=\"rgb(255,100,100)\">2</font>",
							"<b>Lvl 1 Firerate:</b> 0.12s → <font color=\"rgb(255,100,100)\">0.1s</font>",
							"<b>Lvl 1 Range:</b> 15 → <font color=\"rgb(100,255,100)\">16</font>",
							"<b>Lvl 2 Cost:</b> $2,000 → <font color=\"rgb(255,100,100)\">$1,500</font>",
							"<b>Lvl 2 Rev-up Time:</b> 1.2s → <font color=\"rgb(255,100,100)\">0.8s</font>",
							"<b>Lvl 2 Damage:</b> 5 → <font color=\"rgb(255,100,100)\">3</font>",
							"<b>Lvl 2 Firerate:</b> 0.12s → <font color=\"rgb(255,100,100)\">0.1s</font>",
							"<b>Lvl 2 Range:</b> 18 → <font color=\"rgb(100,255,100)\">19</font>",
							"<b>Lvl 3 Cost:</b> $8,500 → <font color=\"rgb(100,255,100)\">$9,001</font>",
							"<b>Lvl 3 Rev-up Time:</b> 1s → <font color=\"rgb(255,100,100)\">0.6s</font>",
							"<b>Lvl 3 Range:</b> 18 → <font color=\"rgb(100,255,100)\">19</font>",
							"<b>Lvl 4 Cost:</b> $30,000 → <font color=\"rgb(255,100,100)\">$18,624</font>",
							"<b>Lvl 4 Rev-up Time:</b> 1s → <font color=\"rgb(255,100,100)\">0.6s</font>",
							"<b>Lvl 4 Damage:</b> 28 → <font color=\"rgb(255,100,100)\">17</font>",
							"<b>Lvl 4 Firerate:</b> 0.1s → <font color=\"rgb(255,100,100)\">0.09s</font>",
							"<b>Lvl 4 Range:</b> 20 → <font color=\"rgb(100,255,100)\">21</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Brawler",
						Points = {
							"<b>Limit:</b> 6 → <font color=\"rgb(100,255,100)\">10</font>",
							"<b>Reposition Cooldown:</b> 20s → <font color=\"rgb(255,100,100)\">15s</font>",
							"<b>Reposition Level 3 Damage:</b> 0 → <font color=\"rgb(100,255,100)\">15</font>",
							"<b>Reposition Level 4 Damage:</b> 100 → <font color=\"rgb(255,100,100)\">25</font>",
							"<b>Reposition Level 5 Damage:</b> 200 → <font color=\"rgb(255,100,100)\">60</font>",
							"<b>Lvl 0 Cost:</b> $600 → <font color=\"rgb(255,100,100)\">$300</font>",
							"<b>Lvl 0 Firerate:</b> 0.6s → <font color=\"rgb(100,255,100)\">1.2s</font>",
							"<b>Lvl 0 Range:</b> 6 → <font color=\"rgb(255,100,100)\">5.75</font>",
							"<b>Lvl 1 Cost:</b> $300 → <font color=\"rgb(255,100,100)\">$150</font>",
							"<b>Lvl 1 Damage:</b> 9 → <font color=\"rgb(255,100,100)\">6</font>",
							"<b>Lvl 1 Firerate:</b> 0.6s → <font color=\"rgb(100,255,100)\">0.8s</font>",
							"<b>Lvl 1 Range:</b> 6 → <font color=\"rgb(255,100,100)\">5.75</font>",
							"<b>Lvl 2 Hidden Detection:</b> True → False",
							"<b>Lvl 2 Cost:</b> $850 → <font color=\"rgb(255,100,100)\">$750</font>",
							"<b>Lvl 2 Damage:</b> 12 → <font color=\"rgb(255,100,100)\">10</font>",
							"<b>Lvl 2 Firerate:</b> 0.6s → <font color=\"rgb(100,255,100)\">0.75s</font>",
							"<b>Lvl 2 Range:</b> 6 → <font color=\"rgb(255,100,100)\">5.75</font>",
							"<b>Lvl 2 Final Hit Damage:</b> 24 → <font color=\"rgb(255,100,100)\">15</font>",
							"<b>Lvl 3 Cost:</b> $2,000 → <font color=\"rgb(255,100,100)\">$1,500</font>",
							"<b>Lvl 3 Damage:</b> 20 → <font color=\"rgb(100,255,100)\">22</font>",
							"<b>Lvl 3 Firerate:</b> 0.6s → <font color=\"rgb(100,255,100)\">0.75s</font>",
							"<b>Lvl 3 Range:</b> 6 → <font color=\"rgb(100,255,100)\">6.25</font>",
							"<b>Lvl 3 Final Hit Damage:</b> 40 → <font color=\"rgb(255,100,100)\">33</font>",
							"<b>Lvl 3 Combo Cooldown:</b> 0.65s → <font color=\"rgb(255,100,100)\">0.6s</font>",
							"<b>Lvl 4 Hidden Detection:</b> False → True",
							"<b>Lvl 4 Cost:</b> $5,000 → <font color=\"rgb(255,100,100)\">$3,000</font>",
							"<b>Lvl 4 Damage:</b> 40 → <font color=\"rgb(255,100,100)\">34</font>",
							"<b>Lvl 4 Firerate:</b> 0.5s → <font color=\"rgb(100,255,100)\">0.6s</font>",
							"<b>Lvl 4 Range:</b> 7 → <font color=\"rgb(255,100,100)\">6.5</font>",
							"<b>Lvl 4 Final Hit Damage:</b> 80 → <font color=\"rgb(255,100,100)\">51</font>",
							"<b>Lvl 5 Cost:</b> $12,500 → <font color=\"rgb(255,100,100)\">$9,999</font>",
							"<b>Lvl 5 Damage:</b> 85 → <font color=\"rgb(255,100,100)\">66</font>",
							"<b>Lvl 5 Range:</b> 7 → <font color=\"rgb(100,255,100)\">7.25</font>",
							"<b>Lvl 5 Final Hit Damage:</b> 170 → <font color=\"rgb(255,100,100)\">100</font>",
							"<b>Lvl 5 Combo Cooldown:</b> 0.5s → <font color=\"rgb(255,100,100)\">0.4s</font>",
							"<b>Knockback Force:</b> 30 → <font color=\"rgb(100,255,100)\">35</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Necromancer",
						Points = {
							"<b>Summon Delay:</b> 1.33s → <font color=\"rgb(255,100,100)\">0.5s</font>",
							"<b>Build Delay:</b> 0.85s → <font color=\"rgb(255,100,100)\">0.5s</font>",
							"<b>Level 1 Gravestone:</b> ",
							"<b>Skeleton Unit Chance:</b> 30% → <font color=\"rgb(255,100,100)\">25%</font>",
							"<b>Sword Skeleton Unit Chance:</b> 70% → <font color=\"rgb(255,100,100)\">58.33%</font>",
							"<b>Giant Skeleton Unit Chance:</b> 0% → <font color=\"rgb(100,255,100)\">16.67%</font>",
							"<b>Sword Skeleton Unit Limit:</b> 3 → <font color=\"rgb(100,255,100)\">4</font>",
							"<b>Giant Skeleton Unit Limit:</b> 1",
							"<b>Level 2 Gravestone:</b> ",
							"<b>Skeleton Knight Unit Chance:</b> 30% → <font color=\"rgb(255,100,100)\">23.08%</font>",
							"<b>Giant Skeleton Unit Chance:</b> 20% → <font color=\"rgb(255,100,100)\">15.38%</font>",
							"<b>Sword Skeleton Unit Chance:</b> 50% → <font color=\"rgb(255,100,100)\">38.46%</font>",
							"<b>Hallow Guard Unit Chance:</b> 0% → <font color=\"rgb(100,255,100)\">23.08%</font>",
							"<b>Giant Skeleton Unit Limit:</b> 1 → <font color=\"rgb(100,255,100)\">2</font>",
							"<b>Sword Skeleton Unit Limit:</b> 4 → <font color=\"rgb(255,100,100)\">2</font>",
							"<b>Hallow Guard Unit Limit:</b> 1",
							"<b>Level 3 Gravestone:</b> ",
							"<b>Skeleton Knight Unit Limit:</b> 6 → <font color=\"rgb(255,100,100)\">5</font>",
							"<b>Hallow Guard Unit Limit:</b> 2 → <font color=\"rgb(100,255,100)\">3</font>",
							"<b>Skeleton Unit:</b>",
							"<b>Health:</b> 60 → <font color=\"rgb(100,255,100)\">120</font>",
							"<b>Sword Skeleton Unit:</b>",
							"<b>Level Unlock:</b> 2 → <font color=\"rgb(255,100,100)\">1</font>",
							"<b>Health:</b> 90 → <font color=\"rgb(100,255,100)\">150</font>",
							"<b>Damage:</b> 20 → <font color=\"rgb(100,255,100)\">25</font>",
							"<b>Firerate:</b> 0.8s → <font color=\"rgb(255,100,100)\">0.7s</font>",
							"<b>Range:</b> 7.5 → <font color=\"rgb(255,100,100)\">6</font>",
							"<b>Speed:</b> 3.5 → <font color=\"rgb(255,100,100)\">3.3</font>",
							"<b>Giant Skeleton Unit:</b>",
							"<b>Level Unlock:</b> 3 → <font color=\"rgb(255,100,100)\">2</font>",
							"<b>Health:</b> 600 → <font color=\"rgb(100,255,100)\">1,500</font>",
							"<b>Speed:</b> 2.4 → <font color=\"rgb(100,255,100)\">3.5</font>",
							"<b>Skeleton Knight Unit:</b>",
							"<b>Health:</b> 250 → <font color=\"rgb(100,255,100)\">335</font>",
							"<b>Damage:</b> 90 → <font color=\"rgb(100,255,100)\">100</font>",
							"<b>Firerate:</b> 0.65s → <font color=\"rgb(255,100,100)\">0.55s</font>",
							"<b>Range:</b> 7.5 → <font color=\"rgb(255,100,100)\">6</font>",
							"<b>Speed:</b> 3.5 → <font color=\"rgb(255,100,100)\">3.3</font>",
							"<b>Defense:</b> 0% → <font color=\"rgb(100,255,100)\">15%</font>",
							"<b>Hallow Guard Unit:</b>",
							"<b>Level Unlock:</b> 4 → <font color=\"rgb(255,100,100)\">3</font>",
							"<b>Health:</b> 1,500 → <font color=\"rgb(100,255,100)\">2,500</font>",
							"<b>Speed:</b> 2.4 → <font color=\"rgb(100,255,100)\">3.5</font>",
							"<b>Defense:</b> 20% → <font color=\"rgb(255,100,100)\">15%</font>",
							"<b>Executioner Skeleton Unit:</b>",
							"<b>Damage:</b> 50 → <font color=\"rgb(100,255,100)\">100</font>",
							"<b>Firerate:</b> 3s → <font color=\"rgb(100,255,100)\">6s</font>",
							"<b>Range:</b> 30 → <font color=\"rgb(100,255,100)\">32</font>",
							"<b>Speed:</b> 1.2 → <font color=\"rgb(100,255,100)\">2</font>",
							"<b>Defense:</b> 0% → <font color=\"rgb(100,255,100)\">25%</font>",
							"<b>Lvl 0 Cost:</b> $1,650 → <font color=\"rgb(100,255,100)\">$4,200</font>",
							"<b>Lvl 0 Damage:</b> 10 → <font color=\"rgb(100,255,100)\">15</font>",
							"<b>Lvl 0 Firerate:</b> 1.5s → <font color=\"rgb(255,100,100)\">1.2s</font>",
							"<b>Lvl 0 Range:</b> 21 → <font color=\"rgb(100,255,100)\">23</font>",
							"<b>Souls:</b> 50 → <font color=\"rgb(100,255,100)\">105</font>",
							"<b>Projectile Speed:</b> 50 → <font color=\"rgb(100,255,100)\">75</font>",
							"<b>Max Graves:</b> 2 → <font color=\"rgb(100,255,100)\">3</font>",
							"<b>Spawn Count:</b> 2 → <font color=\"rgb(100,255,100)\">3</font>",
							"<b>Lvl 1 Cost:</b> $1,150 → <font color=\"rgb(100,255,100)\">$3,950</font>",
							"<b>Lvl 1 Damage:</b> 12 → <font color=\"rgb(100,255,100)\">20</font>",
							"<b>Lvl 1 Firerate:</b> 1.2s → <font color=\"rgb(255,100,100)\">1.1s</font>",
							"<b>Lvl 1 Range:</b> 21 → <font color=\"rgb(100,255,100)\">23</font>",
							"<b>Pierce:</b> 2 → <font color=\"rgb(255,100,100)\">1</font>",
							"<b>Souls:</b> 60 → <font color=\"rgb(100,255,100)\">125</font>",
							"<b>Projectile Speed:</b> 50 → <font color=\"rgb(100,255,100)\">75</font>",
							"<b>Max Graves:</b> 4 → <font color=\"rgb(255,100,100)\">3</font>",
							"<b>Spawn Count:</b> 2 → <font color=\"rgb(100,255,100)\">3</font>",
							"<b>Lvl 2 Cost:</b> $3,900 → <font color=\"rgb(100,255,100)\">$11,320</font>",
							"<b>Lvl 2 Damage:</b> 12 → <font color=\"rgb(100,255,100)\">30</font>",
							"<b>Lvl 2 Firerate:</b> 1.2s → <font color=\"rgb(255,100,100)\">1.1s</font>",
							"<b>Lvl 2 Range:</b> 24 → <font color=\"rgb(100,255,100)\">26</font>",
							"<b>Pierce:</b> 2 → <font color=\"rgb(255,100,100)\">1</font>",
							"<b>Souls:</b> 96 → <font color=\"rgb(100,255,100)\">180</font>",
							"<b>Projectile Speed:</b> 50 → <font color=\"rgb(100,255,100)\">75</font>",
							"<b>Lvl 3 Cost:</b> $11,320 → <font color=\"rgb(100,255,100)\">$26,650</font>",
							"<b>Lvl 3 Damage:</b> 30 → <font color=\"rgb(100,255,100)\">45</font>",
							"<b>Lvl 3 Range:</b> 25 → <font color=\"rgb(100,255,100)\">28</font>",
							"<b>Pierce:</b> 2 → <font color=\"rgb(255,100,100)\">1</font>",
							"<b>Souls:</b> 450 → <font color=\"rgb(100,255,100)\">540</font>",
							"<b>Projectile Speed:</b> 50 → <font color=\"rgb(100,255,100)\">75</font>",
							"<b>Lead Detection:</b> Disabled → Enabled",
							"<b>Lvl 4 Cost:</b> $44,000 → <font color=\"rgb(100,255,100)\">$65,000</font>",
							"<b>Lvl 4 Damage:</b> 20 → <font color=\"rgb(100,255,100)\">30</font>",
							"<b>Lvl 4 Range:</b> 32 → <font color=\"rgb(100,255,100)\">36</font>",
							"<b>Souls:</b> 1,440 → <font color=\"rgb(100,255,100)\">2,020</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Accelerator",
						Points = {
							"<b>Placement Footprint:</b> 1.5 → <font color=\"rgb(100,255,100)\">1.75</font>",
							"<b>Stun Immunity:</b> Disabled → Enabled",
							"<b>Lvl 0 Cost:</b> $4,500 → <font color=\"rgb(100,255,100)\">$7,500</font>",
							"<b>Lvl 0 Damage:</b> 10 → <font color=\"rgb(100,255,100)\">12</font>",
							"<b>Lvl 0 Range:</b> 18 → <font color=\"rgb(100,255,100)\">20</font>",
							"<b>Lvl 0 Charge Time:</b> 2.5s → <font color=\"rgb(100,255,100)\">6.5s</font>",
							"<b>Lvl 0 Overheat Amount:</b> 300 → <font color=\"rgb(100,255,100)\">9000</font>",
							"<b>Lvl 1 Cost:</b> $1,000 → <font color=\"rgb(100,255,100)\">$2,000</font>",
							"<b>Lvl 1 Range:</b> 20 → <font color=\"rgb(100,255,100)\">22</font>",
							"<b>Lvl 1 Charge Time:</b> 2.5s → <font color=\"rgb(100,255,100)\">6.5s</font>",
							"<b>Lvl 1 Overheat Amount:</b> 300 → <font color=\"rgb(100,255,100)\">11250</font>",
							"<b>Lvl 2 Cost:</b> $2,500 → <font color=\"rgb(100,255,100)\">$4,800</font>",
							"<b>Lvl 2 Damage:</b> 15 → <font color=\"rgb(100,255,100)\">25</font>",
							"<b>Lvl 2 Range:</b> 20 → <font color=\"rgb(100,255,100)\">22</font>",
							"<b>Lvl 2 Charge Time:</b> 2.5s → <font color=\"rgb(100,255,100)\">6.5s</font>",
							"<b>Lvl 2 Overheat Amount:</b> 600 → <font color=\"rgb(100,255,100)\">18750</font>",
							"<b>Lvl 3 Cost:</b> $4,750 → <font color=\"rgb(100,255,100)\">$9,999</font>",
							"<b>Lvl 3 Range:</b> 20 → <font color=\"rgb(100,255,100)\">22</font>",
							"<b>Lvl 3 Charge Time:</b> 2.5s → <font color=\"rgb(100,255,100)\">6.5s</font>",
							"<b>Lvl 3 Overheat Amount:</b> 600 → <font color=\"rgb(100,255,100)\">30000</font>",
							"<b>Lvl 4 Cost:</b> $11,250 → <font color=\"rgb(100,255,100)\">$30,000</font>",
							"<b>Lvl 4 Damage:</b> 40 → <font color=\"rgb(100,255,100)\">50</font>",
							"<b>Lvl 4 Range:</b> 22.5 → <font color=\"rgb(100,255,100)\">24</font>",
							"<b>Lvl 4 Charge Time:</b> 1.5s → <font color=\"rgb(100,255,100)\">5.5s</font>",
							"<b>Lvl 4 Overheat Amount:</b> 1280 → <font color=\"rgb(100,255,100)\">50000</font>",
							"<b>Lvl 4 Laser Cooldown:</b> 2.5s → <font color=\"rgb(255,100,100)\">1s</font>",
							"<b>Lvl 5 Cost:</b> $36,000 → <font color=\"rgb(100,255,100)\">$67,050</font>",
							"<b>Lvl 5 Damage:</b> 100 → <font color=\"rgb(255,100,100)\">55</font>",
							"<b>Lvl 5 Range:</b> 25 → <font color=\"rgb(100,255,100)\">26</font>",
							"<b>Lvl 5 Charge Time:</b> 1.5s → <font color=\"rgb(100,255,100)\">5.5s</font>",
							"<b>Lvl 5 Overheat Amount:</b> 2400 → <font color=\"rgb(100,255,100)\">100000</font>",
							"<b>Lvl 5 Laser Cooldown:</b> 2.5s → <font color=\"rgb(255,100,100)\">1s</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Engineer",
						Points = {
							"<b>Lvl 0 Flying Detection:</b> Disabled → Enabled",
							"<b>Lvl 0 Damage:</b> 1 → <font color=\"rgb(100,255,100)\">2 Pistol</font> Sentry",
							"<b>Lvl 0 Firerate:</b> 0.6s → <font color=\"rgb(100,255,100)\">1s</font> Pistol Sentry",
							"<b>Lvl 2 Hidden Detection:</b> Disabled → Enabled Rifle Sentry",
							"<b>Lvl 2 Scrap Cost:</b> 45 → <font color=\"rgb(255,100,100)\">32</font>",
							"<b>Lvl 2 Unit:</b> Pistol Sentry → Rifle Sentry",
							"<b>Lvl 2 Cost:</b> $550 → <font color=\"rgb(100,255,100)\">$1,000</font>",
							"<b>Lvl 2 Damage:</b> 10 → <font color=\"rgb(255,100,100)\">8</font>",
							"<b>Lvl 3 Firerate:</b> 0.3s → <font color=\"rgb(255,100,100)\">0.18s</font> Rifle Sentry",
							"<b>Lvl 3 Cost:</b> $2,250 → <font color=\"rgb(255,100,100)\">$2,077</font>",
							"<b>Lvl 3 Damage:</b> 15 → <font color=\"rgb(100,255,100)\">20</font>",
							"<b>Lvl 4 Unit:</b> Rifle Sentry → Minigun Sentry",
							"<b>Lvl 4 Firerate:</b> 0.1s → <font color=\"rgb(100,255,100)\">0.12s</font> Minigun Sentry",
							"<b>Lvl 4 Health:</b> 60 → <font color=\"rgb(100,255,100)\">150 Minigun</font> Sentry",
							"<b>Lvl 4 Scrap Cost:</b> 180 → <font color=\"rgb(255,100,100)\">150</font>",
							"<b>Lvl 4 Cost:</b> $4,750 → <font color=\"rgb(100,255,100)\">$7,500</font>",
							"<b>Lvl 4 Damage:</b> 30 → <font color=\"rgb(255,100,100)\">25</font>",
							"<b>Lvl 4 Max Units:</b> 3 → <font color=\"rgb(255,100,100)\">2</font>",
							"<b>Lvl 4 Sentry Shield:</b> Enabled → Disabled",
							"<b>Lvl 5 Sentry Shield:</b> Disabled → Enabled",
							"<b>Lvl 5 Cost:</b> $13,500 → <font color=\"rgb(255,100,100)\">$12,500</font>",
							"<b>Lvl 5 Damage:</b> 60 → <font color=\"rgb(100,255,100)\">75</font>",
							"<b>Lvl 6 Cost:</b> $35,000 → <font color=\"rgb(255,100,100)\">$32,500</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Hacker",
						Points = {
							"<b>Lvl 0 Cost:</b> $1,400 → <font color=\"rgb(255,100,100)\">$900</font>",
							"<b>Lvl 0 Damage:</b> 4 → <font color=\"rgb(255,100,100)\">0</font>",
							"<b>Lvl 0 Firerate:</b> 0.8s → <font color=\"rgb(255,100,100)\">0.3s</font>",
							"<b>Lvl 0 Slowness:</b> 0% → <font color=\"rgb(100,255,100)\">12.5%</font>",
							"<b>Lvl 0 Wire Fraud:</b> 0% → <font color=\"rgb(100,255,100)\">12.5%</font>",
							"<b>Lvl 0 Conversion EV:</b> 0.6 → <font color=\"rgb(255,100,100)\">0.45</font>",
							"<b>Lvl 1 Cost:</b> $600 → <font color=\"rgb(255,100,100)\">$300</font>",
							"<b>Lvl 1 Damage:</b> 4 → <font color=\"rgb(255,100,100)\">0</font>",
							"<b>Lvl 1 Firerate:</b> 0.5s → <font color=\"rgb(255,100,100)\">0.3s</font>",
							"<b>Lvl 1 Slowness:</b> 0% → <font color=\"rgb(100,255,100)\">15%</font>",
							"<b>Lvl 1 Wire Fraud:</b> 7.5% → <font color=\"rgb(100,255,100)\">12.5%</font>",
							"<b>Lvl 1 Conversion EV:</b> 0.6 → <font color=\"rgb(255,100,100)\">0.45</font>",
							"<b>Lvl 2 Cost:</b> $1,250 → <font color=\"rgb(100,255,100)\">$1,337</font>",
							"<b>Lvl 2 Damage:</b> 6 → <font color=\"rgb(255,100,100)\">0</font>",
							"<b>Lvl 2 Firerate:</b> 0.5s → <font color=\"rgb(255,100,100)\">0.3s</font>",
							"<b>Lvl 2 Wire Fraud:</b> 10% → <font color=\"rgb(100,255,100)\">15%</font>",
							"<b>Lvl 2 Conversion EV:</b> 0.65 → <font color=\"rgb(255,100,100)\">0.5</font>",
							"<b>Lvl 3 Damage:</b> 20 → <font color=\"rgb(255,100,100)\">10</font>",
							"<b>Lvl 3 Firerate:</b> 0.5s → <font color=\"rgb(255,100,100)\">0.3s</font>",
							"<b>Lvl 3 Slowness:</b> 15% → <font color=\"rgb(100,255,100)\">17.5%</font>",
							"<b>Lvl 3 Wire Fraud:</b> 10% → <font color=\"rgb(100,255,100)\">15%</font>",
							"<b>Lvl 3 Conversion EV:</b> 0.725 → <font color=\"rgb(255,100,100)\">0.625</font>",
							"<b>Lvl 4 Cost:</b> $22,000 → <font color=\"rgb(100,255,100)\">$24,000</font>",
							"<b>Lvl 4 Synapses:</b> 2 → <font color=\"rgb(100,255,100)\">3</font>",
							"<b>Lvl 4 Wire Fraud:</b> 12.5% → <font color=\"rgb(100,255,100)\">20%</font>",
							"<b>Lvl 4 Conversion EV:</b> 0.825 → <font color=\"rgb(255,100,100)\">0.725</font>",
							"<b>TOP PATH:</b>",
							"<b>Lvl 5 Damage:</b> 15 → <font color=\"rgb(100,255,100)\">25</font>",
							"<b>Lvl 5 Synapses:</b> 4 → <font color=\"rgb(255,100,100)\">3</font>",
							"<b>Lvl 5 Wire Fraud:</b> 12.5% → <font color=\"rgb(100,255,100)\">15%</font>",
							"<b>Lvl 5 Conversion EV:</b> 0.9 → <font color=\"rgb(255,100,100)\">0.825</font>",
							"<b>BOTTOM PATH:</b>",
							"<b>Lvl 5 Cost:</b> $48,000 → <font color=\"rgb(100,255,100)\">$55,320</font>",
							"<b>Lvl 5 Damage:</b> 18 → <font color=\"rgb(100,255,100)\">20</font>",
							"<b>Lvl 5 Synapses:</b> 3 → <font color=\"rgb(100,255,100)\">4</font>",
							"<b>Lvl 5 Slowness:</b> 25% → <font color=\"rgb(255,100,100)\">22.5%</font>",
							"<b>Lvl 5 Wire Fraud:</b> 20% → <font color=\"rgb(100,255,100)\">25%</font>",
							"<b>Lvl 5 Conversion EV:</b> 0.825 → <font color=\"rgb(255,100,100)\">0.725</font>",
							"<b>Lvl 5 Clone Cost:</b> 65% → <font color=\"rgb(100,255,100)\">75%</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Gladiator",
						Points = {
							"<b>Lvl 0 Firerate Buff:</b> 35% → <font color=\"rgb(100,255,100)\">60%</font>",
							"<b>Lvl 0 Cost:</b> $450 → <font color=\"rgb(100,255,100)\">$525</font>",
							"<b>Lvl 0 Damage:</b> 2 → <font color=\"rgb(100,255,100)\">5</font>",
							"<b>Lvl 0 Firerate:</b> 1s → <font color=\"rgb(255,100,100)\">0.95s</font>",
							"<b>Lvl 0 Range:</b> 5 → <font color=\"rgb(100,255,100)\">5.5</font>",
							"<b>Lvl 0 Pierce:</b> 3 → <font color=\"rgb(255,100,100)\">2</font>",
							"<b>Lvl 0 Parry Cooldown:</b> 5s → <font color=\"rgb(255,100,100)\">1.25s</font>",
							"<b>Lvl 1 Cost:</b> $200 → <font color=\"rgb(100,255,100)\">$450</font>",
							"<b>Lvl 1 Damage:</b> 3 → <font color=\"rgb(100,255,100)\">7</font>",
							"<b>Lvl 1 Firerate:</b> 1s → <font color=\"rgb(255,100,100)\">0.75s</font>",
							"<b>Lvl 1 Range:</b> 5 → <font color=\"rgb(100,255,100)\">5.5</font>",
							"<b>Lvl 1 Pierce:</b> 3 → <font color=\"rgb(255,100,100)\">2</font>",
							"<b>Lvl 1 Parry Cooldown:</b> 5s → <font color=\"rgb(255,100,100)\">1.25s</font>",
							"<b>Lvl 2 Cost:</b> $500 → <font color=\"rgb(100,255,100)\">$1,250</font>",
							"<b>Lvl 2 Damage:</b> 5 → <font color=\"rgb(100,255,100)\">17</font>",
							"<b>Lvl 2 Firerate:</b> 1s → <font color=\"rgb(255,100,100)\">0.75s</font>",
							"<b>Lvl 2 Range:</b> 5 → <font color=\"rgb(100,255,100)\">5.5</font>",
							"<b>Lvl 2 Pierce:</b> 3 → <font color=\"rgb(255,100,100)\">2</font>",
							"<b>Lvl 2 Parry Cooldown:</b> 5s → <font color=\"rgb(255,100,100)\">1.25s</font>",
							"<b>Lvl 3 Cost:</b> $1,500 → <font color=\"rgb(100,255,100)\">$2,000</font>",
							"<b>Lvl 3 Damage:</b> 10 → <font color=\"rgb(100,255,100)\">37</font>",
							"<b>Lvl 3 Firerate:</b> 1s → <font color=\"rgb(100,255,100)\">1.14s</font>",
							"<b>Lvl 3 Range:</b> 5 → <font color=\"rgb(100,255,100)\">5.75</font>",
							"<b>Lvl 3 Pierce:</b> 3 → <font color=\"rgb(100,255,100)\">5</font>",
							"<b>Lvl 3 Parry Cooldown:</b> 5s → <font color=\"rgb(255,100,100)\">1.25s</font>",
							"<b>Lvl 4 Cost:</b> $2,500 → <font color=\"rgb(100,255,100)\">$6,000</font>",
							"<b>Lvl 4 Damage:</b> 25 → <font color=\"rgb(100,255,100)\">77</font>",
							"<b>Lvl 4 Firerate:</b> 0.75s → <font color=\"rgb(100,255,100)\">1.14s</font>",
							"<b>Lvl 4 Range:</b> 5 → <font color=\"rgb(100,255,100)\">5.75</font>",
							"<b>Lvl 4 Pierce:</b> 3 → <font color=\"rgb(100,255,100)\">7</font>",
							"<b>Lvl 4 Parry Cooldown:</b> 5s → <font color=\"rgb(255,100,100)\">1.25s</font>",
							"<b>Lvl 5 Cost:</b> $6,000 → <font color=\"rgb(100,255,100)\">$13,900</font>",
							"<b>Lvl 5 Damage:</b> 40 → <font color=\"rgb(100,255,100)\">177</font>",
							"<b>Lvl 5 Firerate:</b> 0.5s → <font color=\"rgb(100,255,100)\">1.35s</font>",
							"<b>Lvl 5 Pierce:</b> 3 → <font color=\"rgb(100,255,100)\">10</font>",
							"<b>Lvl 5 Parry Cooldown:</b> 5s → <font color=\"rgb(255,100,100)\">1.25s</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Executioner",
						Points = {
							"<b>Limit:</b> 8 → <font color=\"rgb(100,255,100)\">9</font>",
							"<b>Lvl 0 Cost:</b> $800 → <font color=\"rgb(255,100,100)\">$750</font>",
							"<b>Lvl 0 Damage:</b> 4 → <font color=\"rgb(100,255,100)\">5</font>",
							"<b>Lvl 1 Damage:</b> 4 → <font color=\"rgb(100,255,100)\">5</font>",
							"<b>Lvl 2 Damage:</b> 8 → <font color=\"rgb(100,255,100)\">10</font>",
							"<b>Lvl 3 Cost:</b> $2,500 → <font color=\"rgb(255,100,100)\">$1,900</font>",
							"<b>Lvl 3 Damage:</b> 15 → <font color=\"rgb(100,255,100)\">18</font>",
							"<b>Lvl 4 Cost:</b> $6,000 → <font color=\"rgb(255,100,100)\">$4,500</font>",
							"<b>Lvl 4 Damage:</b> 30 → <font color=\"rgb(100,255,100)\">35</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Frost Blaster",
						Points = {
							"<b>Limit:</b> N/A → 14",
							"<b>Lvl 0 Cost:</b> $800 → <font color=\"rgb(255,100,100)\">$750</font>",
							"<b>Lvl 0 Damage:</b> 6 → <font color=\"rgb(255,100,100)\">5</font>",
							"<b>Lvl 0 Firerate:</b> 1.2s → <font color=\"rgb(255,100,100)\">0.9s</font>",
							"<b>Lvl 0 Pierce:</b> 3 → <font color=\"rgb(255,100,100)\">2</font>",
							"<b>Lvl 0 Hit Slowness:</b> 30% → <font color=\"rgb(255,100,100)\">5%</font>",
							"<b>Lvl 0 Max Slowness:</b> 30% → <font color=\"rgb(255,100,100)\">20%</font>",
							"<b>Lvl 0 Slowness Time:</b> 2s → <font color=\"rgb(100,255,100)\">3s</font>",
							"<b>Lvl 0 Freeze Time:</b> 0.75s → <font color=\"rgb(255,100,100)\">0s</font>",
							"<b>Lvl 1 Cost:</b> $300 → <font color=\"rgb(100,255,100)\">$350</font>",
							"<b>Lvl 1 Damage:</b> 6 → <font color=\"rgb(255,100,100)\">5</font>",
							"<b>Lvl 1 Firerate:</b> 1s → <font color=\"rgb(255,100,100)\">0.6s</font>",
							"<b>Lvl 1 Pierce:</b> 3 → <font color=\"rgb(255,100,100)\">2</font>",
							"<b>Lvl 1 Hit Slowness:</b> 30% → <font color=\"rgb(255,100,100)\">5%</font>",
							"<b>Lvl 1 Max Slowness:</b> 30% → <font color=\"rgb(255,100,100)\">20%</font>",
							"<b>Lvl 1 Slowness Time:</b> 2s → <font color=\"rgb(100,255,100)\">3s</font>",
							"<b>Lvl 1Freeze Time:</b> 0.75s → <font color=\"rgb(255,100,100)\">0s</font>",
							"<b>Lvl 2 Cost:</b> $1,000 → <font color=\"rgb(100,255,100)\">$1,100</font>",
							"<b>Lvl 2 Damage:</b> 10 → <font color=\"rgb(255,100,100)\">9</font>",
							"<b>Lvl 2 Firerate:</b> 1s → <font color=\"rgb(255,100,100)\">0.6s</font>",
							"<b>Lvl 2 Pierce:</b> 4 → <font color=\"rgb(255,100,100)\">2</font>",
							"<b>Lvl 2 Hit Slowness:</b> 30% → <font color=\"rgb(255,100,100)\">5%</font>",
							"<b>Lvl 2 Max Slowness:</b> 30% → <font color=\"rgb(255,100,100)\">20%</font>",
							"<b>Lvl 2 Slowness Time:</b> 2s → <font color=\"rgb(100,255,100)\">3s</font>",
							"<b>Lvl 2 Freeze Time:</b> 0.75s → <font color=\"rgb(255,100,100)\">0s</font>",
							"<b>Lvl 2 Defense Melt:</b> 10% → <font color=\"rgb(255,100,100)\">0%</font>",
							"<b>Lvl 3 Cost:</b> $2,500 → <font color=\"rgb(100,255,100)\">$3,200</font>",
							"<b>Lvl 3 Damage:</b> 20 → <font color=\"rgb(255,100,100)\">9</font>",
							"<b>Lvl 3 Firerate:</b> 1s → <font color=\"rgb(255,100,100)\">0.25s</font>",
							"<b>Lvl 3 Pierce:</b> 5 → <font color=\"rgb(255,100,100)\">2</font>",
							"<b>Lvl 3 Hit Slowness:</b> 30% → <font color=\"rgb(255,100,100)\">5%</font>",
							"<b>Lvl 3 Max Slowness:</b> 30% → <font color=\"rgb(255,100,100)\">20%</font>",
							"<b>Lvl 3 Slowness Time:</b> 2s → <font color=\"rgb(100,255,100)\">3s</font>",
							"<b>Lvl 3 Freeze Time:</b> 1s → <font color=\"rgb(255,100,100)\">0s</font>",
							"<b>Lvl 3 Defense Melt:</b> 10% → <font color=\"rgb(255,100,100)\">0%</font>",
							"<b>Lvl 4 Cost:</b> $7,500 → <font color=\"rgb(100,255,100)\">$12,000</font>",
							"<b>Lvl 4 Damage:</b> 60 → <font color=\"rgb(100,255,100)\">75</font>",
							"<b>Lvl 4 Firerate:</b> 1.5s → <font color=\"rgb(255,100,100)\">1s</font>",
							"<b>Lvl 4 Range:</b> 23 → <font color=\"rgb(100,255,100)\">27.5</font>",
							"<b>Lvl 4 Pierce:</b> 7 → <font color=\"rgb(255,100,100)\">3</font>",
							"<b>Lvl 4 Hit Slowness:</b> 30% → <font color=\"rgb(100,255,100)\">35%</font>",
							"<b>Lvl 4 Max Slowness:</b> 30% → <font color=\"rgb(100,255,100)\">35%</font>",
							"<b>Lvl 4 Slowness Time:</b> 2s → <font color=\"rgb(100,255,100)\">4s</font>",
							"<b>Lvl 4 Freeze Time:</b> 1.5s → <font color=\"rgb(255,100,100)\">0s</font>",
							"<b>Lvl 4 Defense Melt:</b> 10% → <font color=\"rgb(100,255,100)\">20%</font>"
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Toxic Gunner",
						Points = { "<b>Poison Damage:</b> 4 → <font color=\"rgb(255,100,100)\">3</font>" }
					}
				},
				{
					Type = "ItemChange",
					Props = {
						SubjectName = "Warlock",
						Points = {
							"<b>Lvl 0 Range:</b> 19 → <font color=\"rgb(255,100,100)\">18</font>",
							"<b>Lvl 0 Melee Damage:</b> 50 → <font color=\"rgb(255,100,100)\">45</font>",
							"<b>Lvl 1 Range:</b> 20 → <font color=\"rgb(255,100,100)\">19</font>",
							"<b>Lvl 1 Melee Damage:</b> 85 → <font color=\"rgb(255,100,100)\">75</font>",
							"<b>Lvl 2 Range:</b> 23 → <font color=\"rgb(255,100,100)\">22</font>",
							"<b>Lvl 2 Knockback Force:</b> 20 → <font color=\"rgb(255,100,100)\">15</font>",
							"<b>Lvl 3 Melee Damage:</b> 150 → <font color=\"rgb(255,100,100)\">140</font>",
							"<b>Lvl 3 Range:</b> 23 → <font color=\"rgb(255,100,100)\">22</font>",
							"<b>Lvl 3 Knockback Force:</b> 22.5 → <font color=\"rgb(255,100,100)\">17.5</font>",
							"<b>Lvl 3 Melee Damage:</b> 250 → <font color=\"rgb(255,100,100)\">200</font>",
							"<b>Lvl 4 Cost:</b> $18,500 → <font color=\"rgb(100,255,100)\">$22,500</font>",
							"<b>Lvl 4 Damage:</b> 200 → <font color=\"rgb(255,100,100)\">190</font>",
							"<b>Lvl 4 Firerate:</b> 0.75s → <font color=\"rgb(100,255,100)\">0.8s</font>",
							"<b>Lvl 4 Knockback Force:</b> 30 → <font color=\"rgb(255,100,100)\">17.5</font>",
							"<b>Lvl 4 Melee Damage:</b> 400 → <font color=\"rgb(255,100,100)\">350</font>",
							"<b>Lvl 4 Bleed Stack:</b> 3 → <font color=\"rgb(255,100,100)\">2</font>",
							"<b>Lvl 5 Cost:</b> $28,000 → <font color=\"rgb(100,255,100)\">$32,500</font>",
							"<b>Lvl 5 Firerate:</b> 0.6s → <font color=\"rgb(100,255,100)\">0.7s</font>",
							"<b>Lvl 5 Range:</b> 26 → <font color=\"rgb(255,100,100)\">24</font>",
							"<b>Lvl 5 Knockback Force:</b> 37.5 → <font color=\"rgb(255,100,100)\">20</font>",
							"<b>Lvl 5 Melee Damage:</b> 700 → <font color=\"rgb(255,100,100)\">550</font>",
							"<b>Lvl 5 Bleed Stack:</b> 6 → <font color=\"rgb(255,100,100)\">5</font>"
						}
					}
				},
				{
					Type = "Log",
					Props = {
						SubjectName = "32",
						Points = { "You made it to the bottom." }
					}
				}
			}
		}
	}
}