local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MatchmakingResultCard = require(script.Parent.MatchmakingResultCard)
local MatchmakingResults = require(script.Parent.MatchmakingResults)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement

local towers = {
	{ key = "scout", icon = "rbxassetid://6034525915" },
	{ key = "soldier", icon = "rbxassetid://6034483344" },
	{ key = "mini", icon = "rbxassetid://6034509993" }
}

local function resultCard(layoutOrder: number, p: string)
	return createElement(MatchmakingResultCard, {
		index = layoutOrder,
		layoutOrder = layoutOrder,
		title = `@{p}`,
		levelText = `Lv. {40 + layoutOrder}`,
		lossesText = tostring(layoutOrder * 2),
		triumphsText = tostring(layoutOrder + 10),
		playerImage = `rbxthumb://type=AvatarHeadShot&id={layoutOrder}&w=420&h=420`,
		towers = towers
	})
end

local function App()
	return createElement(MatchmakingResults, {
		visible = true,
		screenSize = Vector2.new(1920, 1080)
	}, {
		Player1 = createElement(MatchmakingResultCard, {
			index = 1,
			layoutOrder = 1,
			title = "@PlayerOne",
			levelText = `Lv. {41}`,
			lossesText = tostring(2),
			triumphsText = tostring(11),
			playerImage = `rbxthumb://type=AvatarHeadShot&id={1}&w=420&h=420`,
			towers = towers
		}),
		Player2 = createElement(MatchmakingResultCard, {
			index = 2,
			layoutOrder = 2,
			title = "@PlayerTwo",
			levelText = `Lv. {42}`,
			lossesText = tostring(4),
			triumphsText = tostring(12),
			playerImage = `rbxthumb://type=AvatarHeadShot&id={2}&w=420&h=420`,
			towers = towers
		}),
		Player3 = createElement(MatchmakingResultCard, {
			index = 3,
			layoutOrder = 3,
			title = "@PlayerThree",
			levelText = `Lv. {43}`,
			lossesText = tostring(6),
			triumphsText = tostring(13),
			playerImage = `rbxthumb://type=AvatarHeadShot&id={3}&w=420&h=420`,
			towers = towers
		}),
		Player4 = createElement(MatchmakingResultCard, {
			index = 4,
			layoutOrder = 4,
			title = "@PlayerFour",
			levelText = `Lv. {44}`,
			lossesText = tostring(8),
			triumphsText = tostring(14),
			playerImage = `rbxthumb://type=AvatarHeadShot&id={4}&w=420&h=420`,
			towers = towers
		})
	})
end

return function(p)
	local root = ReactRoblox.createRoot(p)
	root:render(createElement(App))

	return function()
		root:unmount()
	end
end