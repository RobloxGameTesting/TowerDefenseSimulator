local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

return {
	[Enum2.BanReason.Exploiting] = "You have been banned for exploiting (Code: 501).",
	[Enum2.BanReason.Toxicity] = "You have been banned for toxicity (Code: 502).",
	[Enum2.BanReason.Scamming] = "You have been banned for scamming (Code: 503).",
	[Enum2.BanReason.Abusing] = "You have been banned for abusing a bug (Code: 504).",
	[Enum2.BanReason.Other] = "You have been banned for other reasons (Code: 600)."
}