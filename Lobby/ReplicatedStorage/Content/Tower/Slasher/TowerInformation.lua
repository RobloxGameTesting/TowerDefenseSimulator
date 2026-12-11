return {
	ToolTip = {
		"A mid to late-game melee tower that applies a bleed damage over time debuff on enemies.",
		"At 450 bleed stacks enemies will take a massive burst of damage. (Amount of damage done by bleed is relative to the health of the enemy)",
		"Capable of detecting hidden & lead enemies."
	},
	[0] = {
		["Tower Ability"] = {
			{
				Header = "Knife Expert",
				Icon = 102669883500047,
				Description = "Triggers a crit every 3rd hit.",
				Content = {
					{ Text = "Critical Multiplier: 2x" }
				}
			}
		}
	},
	[1] = {
		["Tower Ability"] = {
			{
				Header = "Knife Expert",
				Icon = 102669883500047,
				Description = "Triggers a crit every 3rd hit.",
				Content = {
					{ Text = "Critical Multiplier: 2x" }
				}
			}
		}
	},
	[2] = {
		["Tower Ability"] = {
			{
				Header = "Knife Expert",
				Icon = 102669883500047,
				Description = "Triggers a crit every 3rd hit and applies bleed.",
				Content = {
					{ Text = "Critical Multiplier: 3x" },
					{
						Text = "Stacks 10 bleed per hit, up to 400 max stacks. When max stacks are reached, bleed collapses, dealing all accumulated bleed damage at once."
					},
					{ Text = "Bleed Base Damage: 4 (per stack). Scales with enemy HP." },
					{ Text = "Bleed Tick Rate: 1s" },
					{ Text = "Bleed Collapse Cooldown: 5s" }
				}
			}
		}
	},
	[3] = {
		["Tower Ability"] = {
			{
				Header = "Knife Expert",
				Icon = 102669883500047,
				Description = "Triggers a crit every 3rd hit and applies bleed.",
				Content = {
					{ Text = "Critical Multiplier: 4x" },
					{
						Text = "Stacks 18 bleed per hit, up to 400 max stacks. When max stacks are reached, bleed collapses, dealing all accumulated bleed damage at once."
					},
					{ Text = "Bleed Base Damage: 4 (per stack). Scales with enemy HP." },
					{ Text = "Bleed Tick Rate: 1s" },
					{ Text = "Bleed Collapse Cooldown: 5s" }
				}
			}
		}
	},
	[4] = {
		["Tower Ability"] = {
			{
				Header = "Knife Expert",
				Icon = 102669883500047,
				Description = "Triggers a crit every 3rd hit and applies bleed.",
				Content = {
					{ Text = "Critical Multiplier: 4x" },
					{
						Text = "Stacks 40 bleed per hit, up to 400 max stacks. When max stacks are reached, bleed collapses, dealing all accumulated bleed damage at once."
					},
					{ Text = "Bleed Base Damage: 4 (per stack). Scales with enemy HP." },
					{ Text = "Bleed Tick Rate: 1s" },
					{ Text = "Bleed Collapse Cooldown: 5s" }
				}
			}
		}
	}
}