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

local function buffLine(p, p2, p3)
	return `<b>{p}:</b> <font color="rgb(80,255,130)">{p2} → {p3}</font>`
end

local function nerfLine(p, p2, p3)
	return `<b>{p}:</b> <font color="rgb(255,100,100)">{p2} → {p3}</font>`
end

local function buffNote(p)
	return `<font color="rgb(80,255,130)">{p}</font>`
end

return {
	UpdateName = "Mecha Base",
	ImageId = 138591346923336,
	Sections = {
		{
			Name = "Update Log:",
			Content = {
				{
					Type = "Log",
					Props = {
						HeaderName = "Mecha Base",
						Points = {
							"Introducing our next Evolved tower, Mecha Base!",
							"Mecha Base evolves from Military Base into a mid-late game tower with three different active abilities, providing options for offense, defense and utility. Send out heavy mechs with rapid-fire pistols and machine guns, deploy your shock barriers to stop groups of enemies in their tracks, and send C.M.D.R mechs to aid your army of bots. Not enough to stop your enemies? Mecha Base has a surprise for you.",
							"Extra help is here; In an official homage to Tower Blitz, the Bliss of Finality spaceship has arrived. For a small price of $60,000, call in support from an ally dimension to absolutely blitz the battlefield! From the Overlord to the Fallen King, no boss can match the raw strength of this ariel behemoth. The United Earth Command stands with TDS!",
							"Mecha Base can be purchased for 15,000 coins and 6,500 gems after reaching Military Base Level 20.",
							imageLabel(71415175450427) -- inferred equivalent call
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						Item = {
							Type = "tower",
							Name = "EvolvedMechaBase",
							DisplayName = "Mecha Base"
						},
						Changes = {
							{
								Title = "General Stats",
								Lines = {
									"<b>Tower Limit:</b> 3",
									"<b>Immunities:</b> Stun and Freeze",
									"<b>Production:</b> Each mech queue runs on its own spawn timer.",
									"<b>Upgrade Paths:</b> Choose Path A or Path B at Level 4.",
									"<b>Shock Barrier:</b> Unlocks at Level 3; deals energy damage and stuns enemies entering its 3-stud radius. Detects Hidden enemies.",
									"<b>Missiles:</b> Mech missile explosions have no damage falloff."
								}
							},
							{
								Title = "Level 0 Stats",
								Lines = {
									"<b>Placement Cost:</b> $12,000",
									"<b>Spawn Time:</b> Mark I every 55s",
									"<b>Mark I Health:</b> 2,000",
									"<b>Mark I Damage:</b> 6",
									"<b>Mark I Range:</b> 22",
									"<b>Mark I Attack Cooldown:</b> 0.19s"
								}
							},
							{
								Title = "Level 1: Bunker Down",
								Lines = {
									"<b>Cost:</b> $1,526",
									"<b>Spawn Time:</b> Mark I every 45s",
									"<b>Mark I:</b> 2,000 HP; 6 damage; 22 range; 0.19s attack cooldown."
								}
							},
							{
								Title = "Level 2: New Hardware",
								Lines = {
									"<b>Cost:</b> $8,077",
									"<b>Spawn Time:</b> Mark II every 45s",
									"<b>Mark II:</b> 3,500 HP; 9 damage; 22 range; 0.19s attack cooldown."
								}
							},
							{
								Title = "Level 3: Stormbreaker Grid",
								Lines = {
									"<b>Cost:</b> $12,000",
									"<b>Spawn Queues:</b> Mark II every 45s; Mark I every 40s.",
									"<b>Mark II:</b> 3,500 HP; 9 damage; 22 range; 0.19s attack cooldown.",
									"<b>Mark I:</b> 2,000 HP; 6 damage; 22 range; 0.19s attack cooldown.",
									"<b>Shock Barrier:</b> 50 damage; 0.25s stun; 20s lifetime; 60s ability cooldown; free to use."
								}
							},
							{
								Title = "Level 4A: Mass Production",
								Lines = {
									"<b>Cost:</b> $15,000",
									"<b>Spawn Queues:</b> F.M.B. Mark II every 40s; Mark II every 35s.",
									"<b>F.M.B. Mark II:</b> 5,000 HP; 9 damage; 22 range; 0.19s attack cooldown.",
									"<b>F.M.B. Mark II Missiles:</b> 2 missiles dealing 20 damage each every 3s; 2 explosion radius.",
									"<b>Mark II:</b> 3,500 HP; 9 damage; 22 range; 0.19s attack cooldown.",
									"<b>Shock Barrier:</b> 50 damage; 0.5s stun; 30s lifetime; 60s ability cooldown."
								}
							},
							{
								Title = "Level 4B: Improved Facilities",
								Lines = {
									"<b>Cost:</b> $28,750",
									"<b>Spawn Queues:</b> 2 Assault Mark III mechs every 40s.",
									"<b>Assault Mark III:</b> 2,000 HP; 15 damage; 30 range; 0.12s attack cooldown.",
									"<b>Assault Mark III Missiles:</b> 2 missiles dealing 50 damage each every 3s; 2 explosion radius.",
									"<b>Shock Barrier:</b> 100 damage; 0.1s stun; 10s lifetime; 30s ability cooldown."
								}
							},
							{
								Title = "Level 5A: Experimental R&D",
								Lines = {
									"<b>Cost:</b> $21,500",
									"<b>Unlock Requirement:</b> Mecha Base Level 5",
									"<b>Spawn Queues:</b> Mark III every 40s; F.M.B. Mark II every 35s.",
									"<b>Mark III:</b> 7,000 HP; 14 damage; 25 range; 0.17s attack cooldown.",
									"<b>Mark III Missiles:</b> 2 missiles dealing 60 damage each every 3s; 2 explosion radius.",
									"<b>F.M.B. Mark II:</b> 5,000 HP; 9 damage; 22 range; 0.19s attack cooldown; 2 missiles dealing 20 damage each every 3s; 2 explosion radius.",
									"<b>Shock Barrier:</b> 50 damage; 0.75s stun; 45s lifetime; 60s ability cooldown."
								}
							},
							{
								Title = "Level 5B: Streamlined Factories",
								Lines = {
									"<b>Cost:</b> $37,500",
									"<b>Unlock Requirement:</b> Mecha Base Level 10",
									"<b>Spawn Queues:</b> Dawnmaker Mark III every 40s; Assault Mark III every 40s.",
									"<b>Dawnmaker Mark III:</b> 2,500 HP; 15 damage; 35 range; 0.15s attack cooldown.",
									"<b>Dawnmaker Mark III Missiles:</b> 4 missiles dealing 160 damage each every 2s; 2 explosion radius.",
									"<b>Assault Mark III:</b> 2,000 HP; 15 damage; 30 range; 0.12s attack cooldown; 2 missiles dealing 50 damage each every 3s; 2 explosion radius.",
									"<b>Shock Barrier:</b> 250 damage; 0.1s stun; 15s lifetime; 30s ability cooldown."
								}
							},
							{
								Title = "Level 6A: B.O.F",
								Lines = {
									"<b>Cost:</b> $70,000",
									"<b>Unlock Requirement:</b> Mecha Base Level 15",
									"<b>Spawn Queues:</b> Rhino Mark III every 40s; F.M.B. Mark II every 35s.",
									"<b>Rhino Mark III:</b> 8,000 HP; 15 damage; 25 range; 0.15s attack cooldown.",
									"<b>Rhino Mark III Missiles:</b> 2 missiles dealing 60 damage each every 3s; 2 explosion radius.",
									"<b>F.M.B. Mark II:</b> 5,000 HP; 9 damage; 22 range; 0.19s attack cooldown; 2 missiles dealing 20 damage each every 3s; 2 explosion radius.",
									"<b>Shock Barrier:</b> 50 damage; 1s stun; 60s lifetime; 60s ability cooldown.",
									"Unlocks Bliss of Finality."
								}
							},
							{
								Title = "Level 6B: M.A.D",
								Lines = {
									"<b>Cost:</b> $82,500",
									"<b>Unlock Requirement:</b> Mecha Base Level 20",
									"<b>Spawn Queues:</b> Iron Storm Mark IV every 50s; Dawnmaker Mark III every 40s.",
									"<b>Iron Storm Mark IV:</b> 6,000 HP; 45 damage; 30 range; 0.1s attack cooldown; Hidden Detection.",
									"<b>Iron Storm Mark IV Missiles:</b> 4 missiles dealing 50 damage each every 3s; 2 explosion radius.",
									"<b>Dawnmaker Mark III:</b> 2,500 HP; 15 damage; 35 range; 0.15s attack cooldown; 4 missiles dealing 160 damage each every 2s; 2 explosion radius.",
									"<b>Shock Barrier:</b> 400 damage; 0.1s stun; 20s lifetime; 30s ability cooldown.",
									"Unlocks Commander Mech."
								}
							},
							{
								Title = "Commander Mech Ability — Level 6B",
								Lines = {
									"<b>Activation Cost:</b> $5,000",
									"<b>Cooldown:</b> 90s; 45s initial cooldown.",
									"<b>C.M.D.R. Mark V:</b> 7,000 HP; 15 damage; 35 range; 0.1s attack cooldown; Hidden and Lead Detection.",
									"<b>Missiles:</b> 4 missiles dealing 125 damage each every 5s; 2.5 explosion radius.",
									"<b>Landing:</b> 1,000 damage in a 20-stud radius.",
									"<b>Shield Bash:</b> 1,111 damage; 8.5 range; 1.25s cooldown.",
									"<b>Healing Grenade:</b> Heals 3,000 HP in a 6-stud radius every 8s.",
									"<b>Weakness Grenade:</b> Affected enemies take 15% more damage from mechs for 5s; 4-stud radius; 20s cooldown.",
									"<b>Death Explosion:</b> 1,250 damage in a 20-stud radius."
								}
							},
							{
								Title = "Bliss of Finality Ability — Level 6A",
								Lines = {
									"<b>Activation Cost:</b> $60,000",
									"<b>Cooldown:</b> 180s; 120s initial cooldown.",
									"<b>Duration:</b> 60s",
									"<b>Detection:</b> Hidden and Flying",
									"<b>Gatling Guns:</b> 5 guns dealing 12 damage each every 0.1s.",
									"<b>Missiles:</b> 20 missiles dealing 80 damage each every 6s; 4 explosion radius; no damage falloff.",
									"<b>Laser:</b> 500 energy damage every 0.1s for 3.5s; 6 radius; 20s cooldown; damage falls off from the center."
								}
							}
						}
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "Black Friday Sale",
						Points = {
							imageLabel(108754281318606), -- inferred equivalent call
							"We’re thankful for you! Here are some discounts. This sale will run until <t:1796403600:F>."
						}
					}
				},
				{
					Type = "Log",
					Props = {
						Points = {
							"Archer: Back on sale",
							"Gatling Gun: 40% off",
							"Cowboy: 40% off",
							"Engineer: 35% off",
							"Hacker: 30% off",
							"Mercenary Base: 30% off",
							"Saboteur: 30% off",
							"VIP: 30% off",
							"All standard currency packs: 20% off"
						}
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "Looking Ahead…",
						Points = {
							"Here’s a look at our upcoming Hunter Refresh. This will be available next Friday, December 4th.",
							imageLabel(105104168585536) -- inferred equivalent call
						}
					}
				},
				{
					Type = "EventButton",
					Props = { eventId = "8205508870746014482" }
				}
			}
		},
		{
			Name = "Bug Fixes",
			Content = {
				{
					Type = "Log",
					Props = {
						Points = {
							"Fixed invisible parts on Molten Warlord blocking players",
							"Fixed tower sell value and tower options being wrong after using a Revive Ticket",
							"Fixed a floating grey cube and an invisible block in Abyssal Trench",
							"Fixed Commander’s Call to Arms breaking when a second one is activated while the first is still active",
							"Fixed Swarmer’s bombs staying on the path after using its ability",
							"Fixed towers using the weapons or animations of their base forms after a Revive Ticket",
							"Fixed Gatling Gun and Commando instantly reloading when Medic’s ability wears off",
							"Fixed Saboteur dealing no damage to flying enemies",
							"Fixed Mako DJ’s effect not being removed from towers when sold, and stacking when replaced",
							"Fixed Snowballer storing up attacks at 2x game speed and dealing big bursts",
							"Fixed Cowboy animations spinning or still firing while reloading, including at 2x game speed",
							"Fixed Mecha Bunny Cowboy glitching at max level",
							"Fixed Medic being able to switch targets at 0x game speed",
							"Fixed cliff spots that never highlighted while placing cliff towers on Pizza Party, Retro Stained Temple, Outskirts Commune, Legacy Toyboard, Harbor and several other maps",
							"Fixed the Golden Perks toggle",
							"Fixed God and Infinite Money showing as enabled while playing a gamemode",
							"Fixed Cancel Timer starting an extra wave",
							"Fixed the Mutation modifier not turning off properly",
							"Fixed the Tower Level setting being doubled when placing towers",
							"Fixed the Time Scale button having no upper limit",
							"Fixed Enforcer’s flashbang missing enemies at the front of a group",
							"Fixed Demoman’s aim time, Engineer’s animations, and landmines and bear traps not following game speed",
							"Fixed the Block and Add Friend buttons in the player list",
							"Removed enemies that no longer appear from the enemy index",
							"Fixed Accelerator’s firing animation playing when placed and its charge-up finishing early or varying",
							"Fixed a stray cube on Voidborne Electroshocker’s back",
							"Fixed Pulse Trooper’s Sweeper beam blocking players",
							"Fixed Barricades sometimes staying on the map with no health left",
							"Fixed skill credits being lost when buying a skill without enough coins",
							"Fixed skill refunds giving decimal amounts",
							"Fixed the skill upgrade button showing as unaffordable when you can afford it",
							"Fixed being unable to gift Saboteur"
						}
					}
				}
			}
		},
		{
			Name = "Balance Changes",
			Content = {
				{
					Type = "ItemChange",
					Props = {
						Item = { Type = "tower", Name = "Military Base" },
						Changes = {
							{
								Title = "General Changes",
								Lines = {
									"<b>Airstrike Cooldown:</b> <font color=\"rgb(255,100,100)\">45s → 60s</font>",
									"<font color=\"rgb(80,255,130)\">Tank shells, Railgun Tank shells and airstrikes no longer have explosion damage falloff.</font>"
								}
							},
							{
								Title = "Level 0 Stats",
								Lines = {
									"<b>Placement Cost:</b> <font color=\"rgb(255,100,100)\">$400 → $1,400</font>",
									"<b>Unit Spawn Time:</b> <font color=\"rgb(80,255,130)\">45s → 30s</font>",
									"<b>Unit Health:</b> <font color=\"rgb(80,255,130)\">60 → 175</font>"
								}
							},
							{
								Title = "Level 1: Mechanics",
								Lines = {
									"<b>Cost:</b> <font color=\"rgb(255,100,100)\">$200 → $750</font>",
									"<b>Unit Spawn Time:</b> <font color=\"rgb(80,255,130)\">35s → 20s</font>",
									"<b>Unit Health:</b> <font color=\"rgb(80,255,130)\">60 → 175</font>"
								}
							},
							{
								Title = "Level 2: Barbed Wire",
								Lines = {
									"<b>Cost:</b> <font color=\"rgb(255,100,100)\">$400 → $1,100</font>",
									"<b>Unit Spawn Time:</b> <font color=\"rgb(80,255,130)\">35s → 20s</font>",
									"<b>Unit Health:</b> <font color=\"rgb(80,255,130)\">100 → 275</font>"
								}
							},
							{
								Title = "Level 3: Mounted Gunner",
								Lines = {
									"<b>Cost:</b> <font color=\"rgb(255,100,100)\">$2,000 → $3,500</font>",
									"<b>Unit Spawn Time:</b> <font color=\"rgb(80,255,130)\">35s → 20s</font>",
									"<b>Unit Health:</b> <font color=\"rgb(80,255,130)\">100 → 300</font>",
									"<b>Vehicle Speed:</b> <font color=\"rgb(80,255,130)\">5 → 6</font>",
									"<b>Gunner Damage:</b> <font color=\"rgb(80,255,130)\">4 → 6</font>",
									"<b>Gunner Cooldown:</b> <font color=\"rgb(80,255,130)\">0.225s → 0.2s</font>"
								}
							},
							{
								Title = "Level 4: Tank",
								Lines = {
									"<b>Cost:</b> <font color=\"rgb(255,100,100)\">$7,500 → $15,000</font>",
									"<b>Unit Spawn Time:</b> <font color=\"rgb(255,100,100)\">35s → 45s</font>",
									"<b>Unit Health:</b> <font color=\"rgb(80,255,130)\">500 → 1,250</font>",
									"<b>Unit Range:</b> <font color=\"rgb(80,255,130)\">30 → 35</font>",
									"<b>Vehicle Speed:</b> <font color=\"rgb(255,100,100)\">5 → 3</font>",
									"<b>Gunner Damage:</b> <font color=\"rgb(80,255,130)\">8 → 15</font>",
									"<b>Gunner Cooldown:</b> <font color=\"rgb(80,255,130)\">0.225s → 0.2s</font>",
									"<b>Shell Damage:</b> <font color=\"rgb(80,255,130)\">40 → 85</font>",
									"<b>Shell Explosion Radius:</b> <font color=\"rgb(255,100,100)\">6 → 4</font>",
									"<b>Airstrike Damage:</b> <font color=\"rgb(80,255,130)\">75 → 125</font>",
									"<b>Airstrike Explosion Radius:</b> <font color=\"rgb(255,100,100)\">8 → 7</font>"
								}
							},
							{
								Title = "Level 5: Railgun Tank",
								Lines = {
									"<b>Cost:</b> <font color=\"rgb(255,100,100)\">$25,000 → $37,500</font>",
									"<b>Unit Spawn Time:</b> <font color=\"rgb(255,100,100)\">35s → 45s</font>",
									"<b>Unit Health:</b> <font color=\"rgb(80,255,130)\">1,600 → 3,250</font>",
									"<b>Unit Range:</b> <font color=\"rgb(80,255,130)\">30 → 35</font>",
									"<b>Vehicle Speed:</b> <font color=\"rgb(255,100,100)\">5 → 3</font>",
									"<b>Gunner Damage:</b> <font color=\"rgb(80,255,130)\">22 → 25</font>",
									"<b>Gunner Cooldown:</b> <font color=\"rgb(80,255,130)\">0.175s → 0.15s</font>",
									"<b>Shell Damage:</b> <font color=\"rgb(80,255,130)\">75 → 450</font>",
									"<b>Shell Cooldown:</b> <font color=\"rgb(255,100,100)\">2s → 4s</font>",
									"<b>Shell Explosion Radius:</b> <font color=\"rgb(255,100,100)\">8 → 3.75</font>",
									"<b>Airstrike Damage:</b> <font color=\"rgb(80,255,130)\">125 → 200</font>",
									"<b>Airstrike Explosion Radius:</b> <font color=\"rgb(255,100,100)\">12 → 7.5</font>"
								}
							}
						}
					}
				},
				{
					Type = "ItemChange",
					Props = {
						Item = { Type = "tower", Name = "Militant" },
						Changes = {
							{
								Title = "Level 4: Stealth Mercenary",
								Lines = {
									"<b>Cost:</b> <font color=\"rgb(255,100,100)\">$5,400 → $7,500</font>",
									"<b>Attack Cooldown:</b> <font color=\"rgb(80,255,130)\">0.12s → 0.1s</font>"
								}
							}
						}
					}
				}
			}
		}
	}
}