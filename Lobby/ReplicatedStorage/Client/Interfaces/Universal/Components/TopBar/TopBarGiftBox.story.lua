local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Giftbox = require(ReplicatedStorage.Client.Controllers.Lobby.LegacyLobbyInterfaceController.Elements.Menus.Container.Modules.Giftbox)

local giftbox = ReplicatedStorage.Assets.Templates.UI.Giftbox

local gifts = {
	{
		Cover = 9361085943,
		Sender = "Daily Gift",
		Reward = "500 Coins",
		RewardIcon = 6031068426,
		Clicked = function(): boolean
			return true
		end
	}
}

local seasons = {
	{
		Cover = 9361085943,
		Sender = "Duck Hunting",
		Reward = "Ducky Commander",
		RewardIcon = 9378098303,
		Clicked = function(): boolean
			return true
		end
	}
}

return function(parent)
	local topBarGiftBoxStory = giftbox:Clone()
	topBarGiftBoxStory.Name = "TopBarGiftBoxStory"
	topBarGiftBoxStory.Position = UDim2.fromOffset(0, 0)
	topBarGiftBoxStory.Size = UDim2.fromOffset(380, 360)
	topBarGiftBoxStory.Parent = parent

	Giftbox.Container = topBarGiftBoxStory.Content
	Giftbox:Initialize({
		Gifts = gifts,
		Seasons = seasons,
		ListenForUpdates = false,
		Load = false,
		Open = true
	})

	return function()
		Giftbox:Destroy()
		topBarGiftBoxStory:Destroy()
	end
end