return {
	ToolTip = {
		"A unit summoning tower that endlessly spawns friendly Humvees and tanks down the path. At later levels can also call in air-strikes on the path.",
		"Units are capable of detecting hidden enemies."
	},
	[0] = {
		["Tower Ability"] = {
			{
				Header = "Military Caravan",
				Icon = 3877873543,
				Description = "Periodically spawns a Humvee to run over enemies.",
				Content = {
					{ Text = "Spawn Time: 30s" },
					{ Text = "Health: 175" },
					{ Text = "Vehicle Speed: 8" }
				}
			}
		}
	},
	[1] = {
		["Tower Ability"] = {
			{
				Header = "Military Caravan",
				Icon = 3877873543,
				Description = "Periodically spawns a Humvee to run over enemies.",
				Content = {
					{ Text = "Spawn Time: 20s" },
					{ Text = "Health: 175" },
					{ Text = "Vehicle Speed: 8" }
				}
			}
		}
	},
	[2] = {
		["Tower Ability"] = {
			{
				Header = "Military Caravan",
				Icon = 3877873543,
				Description = "Periodically spawns a Humvee to run over enemies.",
				Content = {
					{ Text = "Spawn Time: 20s" },
					{ Text = "Health: 275" },
					{ Text = "Vehicle Speed: 6" }
				}
			}
		}
	},
	[3] = {
		["Tower Ability"] = {
			{
				Header = "Military Caravan",
				Icon = 3877873543,
				Description = "Periodically spawns a Humvee to run over and attack enemies.",
				Content = {
					{ Text = "Spawn Time: 20s" },
					{ Text = "Health: 300" },
					{ Text = "Damage: 6" },
					{ Text = "Range: 30" },
					{ Text = "Cooldown: 0.2s" },
					{ Text = "Vehicle Speed: 5" },
					{ Text = "Detections: Hidden" }
				}
			}
		}
	},
	[4] = {
		["Tower Ability"] = {
			{
				Header = "Airstrike",
				Icon = 16899461518,
				Description = "Call in an airstrike on the path.",
				Content = {
					{ Text = "Cooldown: 60s" },
					{ Text = "Price: 500 Cash" },
					{ Text = "Missile Damage: 125" },
					{ Text = "Missile Amount: 6" },
					{ Text = "Detections: Hidden" },
					{ Text = "Explosion Radius: 7" }
				}
			},
			{
				Header = "Military Caravan",
				Icon = 3444568329,
				Description = "Periodically spawns a Tank to run over and attack enemies.",
				Content = {
					{ Text = "Spawn Time: 45s" },
					{ Text = "Health: 1250" },
					{ Text = "Damage: 15" },
					{ Text = "Range: 35" },
					{ Text = "Cooldown: 0.2s" },
					{ Text = "Explosion Damage: 85" },
					{ Text = "Explosion Cooldown: 2s" },
					{ Text = "Explosion Radius: 4" },
					{ Text = "Detections: Hidden" },
					{ Text = "Vehicle Speed: 3" }
				}
			}
		}
	},
	[5] = {
		["Tower Ability"] = {
			{
				Header = "Airstrike",
				Icon = 16899461518,
				Description = "Call in an airstrike on the path.",
				Content = {
					{ Text = "Cooldown: 60s" },
					{ Text = "Price: 500 Cash" },
					{ Text = "Airstrike Damage: 200" },
					{ Text = "Missile Amount: 6" },
					{ Text = "Explosion Radius: 7" }
				}
			},
			{
				Header = "Military Caravan",
				Icon = 3444568580,
				Description = "Periodically spawns a Railgun Tank to run over and attack enemies.",
				Content = {
					{ Text = "Spawn Time: 45s" },
					{ Text = "Health: 3250" },
					{ Text = "Damage: 25" },
					{ Text = "Range: 35" },
					{ Text = "Cooldown: 0.15s" },
					{ Text = "Explosion Damage: 450" },
					{ Text = "Explosion Cooldown: 4s" },
					{ Text = "Missile Explosion Radius: 3.75" },
					{ Text = "Detections: Hidden" },
					{ Text = "Vehicle Speed: 3" }
				}
			}
		}
	}
}