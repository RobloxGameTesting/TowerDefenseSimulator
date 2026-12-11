local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local Timezone = require(ReplicatedStorage.Shared.Modules.Timezone)

return {
	Release = {
		name = "Season 0",
		startsAt = Timezone("EST")(DateTime.fromUniversalTime(2025, 7, 23)),
		endsAt = Timezone("EST")(DateTime.fromUniversalTime(2025, 10, 22)),
		rewards = {
			[Enum2.Rank.PrivateI] = {
				{
					Type = "Tag",
					Value = { "Woodland" }
				},
				{
					Type = "Crate",
					Value = { "Low Grade", 3 }
				}
			},
			[Enum2.Rank.PrivateII] = {
				{
					Type = "Currency",
					Value = { "Coins", 150 }
				}
			},
			[Enum2.Rank.PrivateIII] = {
				{
					Type = "Currency",
					Value = { "Experience", 200 }
				},
				{
					Type = "Sticker",
					Value = { "GLHF" }
				}
			},
			[Enum2.Rank.SergeantI] = {
				{
					Type = "Tag",
					Value = { "Tan Camo" }
				},
				{
					Type = "Crate",
					Value = { "Low Grade", 3 }
				}
			},
			[Enum2.Rank.SergeantII] = {
				{
					Type = "Currency",
					Value = { "Coins", 200 }
				},
				{
					Type = "Currency",
					Value = { "Experience", 300 }
				},
				{
					Type = "Sticker",
					Value = { "Stay Cool" }
				}
			},
			[Enum2.Rank.SergeantIII] = {
				{
					Type = "Totem",
					Value = { "Trophy" }
				},
				{
					Type = "Emote",
					Value = { "Kudos" }
				}
			},
			[Enum2.Rank.LieutenantI] = {
				{
					Type = "Tag",
					Value = { "Arctic Camo" }
				},
				{
					Type = "Crate",
					Value = { "Mid Grade", 3 }
				}
			},
			[Enum2.Rank.LieutenantII] = {
				{
					Type = "Currency",
					Value = { "Coins", 300 }
				},
				{
					Type = "Currency",
					Value = { "Experience", 400 }
				},
				{
					Type = "Sticker",
					Value = { "Molten Rage" }
				}
			},
			[Enum2.Rank.LieutenantIII] = {
				{
					Type = "Tag",
					Value = { "Team Fury" }
				},
				{
					Type = "Totem",
					Value = { "Champion Templar" }
				}
			},
			[Enum2.Rank.MajorI] = {
				{
					Type = "Tag",
					Value = { "Navy Camo" }
				},
				{
					Type = "Crate",
					Value = { "High Grade", 2 }
				}
			},
			[Enum2.Rank.MajorII] = {
				{
					Type = "Currency",
					Value = { "Coins", 400 }
				},
				{
					Type = "Currency",
					Value = { "Experience", 500 }
				},
				{
					Type = "Sticker",
					Value = { "Despair" }
				}
			},
			[Enum2.Rank.MajorIII] = {
				{
					Type = "Totem",
					Value = { "Accelerator Champion" }
				},
				{
					Type = "Emote",
					Value = { "Victory's Kiss" }
				}
			},
			[Enum2.Rank.GeneralI] = {
				{
					Type = "Tag",
					Value = { "Crimson Camo" }
				},
				{
					Type = "Crate",
					Value = { "High Grade", 3 }
				}
			},
			[Enum2.Rank.GeneralII] = {
				{
					Type = "Currency",
					Value = { "Coins", 500 }
				},
				{
					Type = "Currency",
					Value = { "Experience", 600 }
				},
				{
					Type = "Sticker",
					Value = { "LET'S GOOO" }
				}
			},
			[Enum2.Rank.GeneralIII] = {
				{
					Type = "Skin",
					Value = { "Accelerator", "Champion" }
				},
				{
					Type = "Emote",
					Value = { "Ascended" }
				}
			}
		}
	}
}