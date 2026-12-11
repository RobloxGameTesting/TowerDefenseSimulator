local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(script.Parent.Parent.Enum)
require(ReplicatedStorage.Shared.Types.PVPConstantTypes)

return {
	[Enum2.Rank.Unranked] = {
		Name = "Unranked",
		Icon = 97617499395750,
		RankRange = NumberRange.new(-1e999, -1)
	},
	[Enum2.Rank.PrivateI] = {
		Name = "Private I",
		Icon = 72595603160930,
		RankRange = NumberRange.new(0, 199)
	},
	[Enum2.Rank.PrivateII] = {
		Name = "Private II",
		Icon = 72595603160930,
		RankRange = NumberRange.new(200, 349)
	},
	[Enum2.Rank.PrivateIII] = {
		Name = "Private III",
		Icon = 72595603160930,
		RankRange = NumberRange.new(350, 499)
	},
	[Enum2.Rank.SergeantI] = {
		Name = "Sergeant I",
		Icon = 74050782647742,
		RankRange = NumberRange.new(500, 699)
	},
	[Enum2.Rank.SergeantII] = {
		Name = "Sergeant II",
		Icon = 74050782647742,
		RankRange = NumberRange.new(700, 899)
	},
	[Enum2.Rank.SergeantIII] = {
		Name = "Sergeant III",
		Icon = 74050782647742,
		RankRange = NumberRange.new(900, 1099)
	},
	[Enum2.Rank.LieutenantI] = {
		Name = "Lieutenant I",
		Icon = 79710891035311,
		RankRange = NumberRange.new(1100, 1399)
	},
	[Enum2.Rank.LieutenantII] = {
		Name = "Lieutenant II",
		Icon = 79710891035311,
		RankRange = NumberRange.new(1400, 1599)
	},
	[Enum2.Rank.LieutenantIII] = {
		Name = "Lieutenant III",
		Icon = 79710891035311,
		RankRange = NumberRange.new(1600, 1799)
	},
	[Enum2.Rank.MajorI] = {
		Name = "Major I",
		Icon = 136521762479365,
		RankRange = NumberRange.new(1800, 1999)
	},
	[Enum2.Rank.MajorII] = {
		Name = "Major II",
		Icon = 136521762479365,
		RankRange = NumberRange.new(2000, 2199)
	},
	[Enum2.Rank.MajorIII] = {
		Name = "Major III",
		Icon = 136521762479365,
		RankRange = NumberRange.new(2200, 2399)
	},
	[Enum2.Rank.GeneralI] = {
		Name = "General I",
		Icon = 103014364943903,
		RankRange = NumberRange.new(2400, 2699)
	},
	[Enum2.Rank.GeneralII] = {
		Name = "General II",
		Icon = 103014364943903,
		RankRange = NumberRange.new(2700, 2999)
	},
	[Enum2.Rank.GeneralIII] = {
		Name = "General III",
		Icon = 103014364943903,
		RankRange = NumberRange.new(3000, 1e999)
	}
}