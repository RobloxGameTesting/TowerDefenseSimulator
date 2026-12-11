return {
	ToolTip = {
		"A cheap unit spawning tower that summons a steady supply of friendly elf units.",
		"Upgraded elves have hidden, flying, and lead detections."
	},
	[0] = {
		["Tower Ability"] = {
			{
				Header = "Basic Elf",
				Icon = 117001982967930,
				Description = "Basic elf unit that collides with enemies.",
				Content = {
					{ Text = "Spawn Time: 10s" },
					{ Text = "Health: 15" },
					{ Text = "Speed: 8" },
					{ Text = "Unit Limit: 30" }
				}
			}
		}
	},
	[1] = {
		["Tower Ability"] = {
			{
				Header = "Basic Elf",
				Icon = 117001982967930,
				Description = "Basic elf unit that collides with enemies.",
				Content = {
					{ Text = "Spawn Time: 10s" },
					{ Text = "Health: 15" },
					{ Text = "Speed: 8" },
					{ Text = "Unit Limit: 30" }
				}
			},
			{
				Header = "Snowball Elf",
				Icon = 125956529169231,
				Description = "Ranged elf unit that throws snowballs at enemies.",
				Content = {
					{ Text = "Spawn Time: 10s" },
					{ Text = "Health: 15" },
					{ Text = "Speed: 6" },
					{ Text = "Range: 17" },
					{ Text = "Damage: 4" },
					{ Text = "Cooldown: 2s" },
					{ Text = "Unit Limit: 30" }
				}
			}
		}
	},
	[2] = {
		["Tower Ability"] = {
			{
				Header = "Basic Elf",
				Icon = 117001982967930,
				Description = "Basic elf unit that collides with enemies.",
				Content = {
					{ Text = "Spawn Time: 10s" },
					{ Text = "Health: 15" },
					{ Text = "Speed: 8" },
					{ Text = "Unit Limit: 30" }
				}
			},
			{
				Header = "Cannoneer Elf",
				Icon = 125956529169231,
				Description = "A ranged elf unit that shoots snowballs at enemies.",
				Content = {
					{ Text = "Spawn Time: 25s" },
					{ Text = "Health: 0" },
					{ Text = "Speed: 4" },
					{ Text = "Range: 18" },
					{ Text = "Damage: 4" },
					{ Text = "Cooldown: 0.5" },
					{ Text = "Unit Limit: 30" }
				}
			},
			{
				Header = "Bomber Elf",
				Icon = 75868965324711,
				Description = "A CRAZY elf that explodes on death.",
				Content = {
					{ Text = "Spawn Time: 10s" },
					{ Text = "Health: 5" },
					{ Text = "Speed: 12" },
					{ Text = "Damage: 45" },
					{ Text = "Explosion Radius: 5" },
					{ Text = "Unit Limit: 30" }
				}
			}
		}
	},
	[3] = {
		["Tower Ability"] = {
			{
				Header = "Guardian Elf",
				Icon = 117001982967930,
				Description = "Elf unit that swings a sword in close range.",
				Content = {
					{ Text = "Spawn Time: 10s" },
					{ Text = "Health: 50" },
					{ Text = "Speed: 8" },
					{ Text = "Range: 7" },
					{ Text = "Damage: 18" },
					{ Text = "Cooldown: 0.5s" },
					{ Text = "Unit Limit: 30" }
				}
			},
			{
				Header = "Gunner Elf",
				Icon = 125956529169231,
				Description = "A ranged elf that fires snowballs at enemies in a burst.",
				Content = {
					{ Text = "Spawn Time: 25s" },
					{ Text = "Health: 25" },
					{ Text = "Speed: 4" },
					{ Text = "Damage: 4" },
					{ Text = "Range: 22" },
					{ Text = "Cooldown: 0.4s" },
					{ Text = "Burst Cooldown: 1s" },
					{ Text = "Detects Hidden Enemies" },
					{ Text = "Unit Limit: 30" }
				}
			},
			{
				Header = "Bomber Elf",
				Icon = 75868965324711,
				Description = "A CRAZY elf that explodes on death.",
				Content = {
					{ Text = "Spawn Time: 10s" },
					{ Text = "Health: 5" },
					{ Text = "Speed: 12" },
					{ Text = "Damage: 45" },
					{ Text = "Explosion Radius: 4" },
					{ Text = "Unit Limit: 30" }
				}
			}
		}
	},
	[4] = {
		["Tower Ability"] = {
			{
				Header = "Guardian Elf",
				Icon = 117001982967930,
				Description = "Elf unit that swings a sword in close range.",
				Content = {
					{ Text = "Spawn Time: 10s" },
					{ Text = "Health: 75" },
					{ Text = "Speed: 8" },
					{ Text = "Range: 7" },
					{ Text = "Damage: 28" },
					{ Text = "Cooldown: 0.5s" },
					{ Text = "Defense: 30%" },
					{ Text = "Unit Limit: 30" }
				}
			},
			{
				Header = "Gunner Elf",
				Icon = 125956529169231,
				Description = "A ranged elf that fires snowballs at enemies in a burst.",
				Content = {
					{ Text = "Spawn Time: 25s" },
					{ Text = "Health: 25" },
					{ Text = "Speed: 4" },
					{ Text = "Damage: 4" },
					{ Text = "Range: 22" },
					{ Text = "Cooldown: 0.4s" },
					{ Text = "Burst Cooldown: 1s" },
					{ Text = "Detects Hidden Enemies" },
					{ Text = "Unit Limit: 30" }
				}
			},
			{
				Header = "Ripped Elf",
				Icon = 70951173324126,
				Description = "An absolute unit. Throws a giant snowball at enemies.",
				Content = {
					{ Text = "Spawn Time: 100s" },
					{ Text = "Health: 1000" },
					{ Text = "Damage: 375" },
					{ Text = "Explosion Radius: 4" },
					{ Text = "Range: 60" },
					{ Text = "Cooldown: 7s" },
					{ Text = "Speed: 2" },
					{ Text = "Unit Limit: 3" }
				}
			},
			{
				Header = "Gift Bomber Elf",
				Icon = 75868965324711,
				Description = "An explosive elf with a heavier payload.",
				Content = {
					{ Text = "Spawn Time: 50s" },
					{ Text = "Health: 500" },
					{ Text = "Speed: 3" },
					{ Text = "Range: 25" },
					{ Text = "Explosion Damage: 60" },
					{ Text = "Explosion Radius: 4.5" },
					{ Text = "Cooldown: 2" },
					{ Text = "Detects Hidden & Flying Enemies" },
					{ Text = "Unit Limit: 30" }
				}
			}
		}
	}
}