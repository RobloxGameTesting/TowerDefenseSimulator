local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Packages.React)
local ReactRoblox = require(ReplicatedStorage.Packages.ReactRoblox)
local UILabs = require(ReplicatedStorage.Packages.UILabs)

local MatchmakingModel = require(script.Parent.MatchmakingModel)
local MatchmakingStyle = require(script.Parent.MatchmakingStyle)
local MatchmakingTrialData = require(script.Parent.MatchmakingTrialData)
local SquadSizeWindow = require(script.Parent.SquadSizeWindow)

local createElement = React.createElement
local useState = React.useState

local v = {
	"Survival / Easy",
	"Survival / Casual",
	"Survival / Intermediate",
	"Survival / Molten",
	"Survival / Fallen",
	"Survival / Frost",
	"Survival / Hardcore",
	"Survival / Voidcore",
	"Arcade / Trial",
	"Arcade / Pizza Party",
	"Arcade / Badlands II",
	"Arcade / Polluted Wasteland II"
}

local v2 = {
	["Survival / Easy"] = { modeId = "easy", modeTab = "Survival" },
	["Survival / Casual"] = { modeId = "casual", modeTab = "Survival" },
	["Survival / Intermediate"] = { modeId = "intermediate", modeTab = "Survival" },
	["Survival / Molten"] = { modeId = "molten", modeTab = "Survival" },
	["Survival / Fallen"] = { modeId = "fallen", modeTab = "Survival" },
	["Survival / Frost"] = { modeId = "frost", modeTab = "Survival" },
	["Survival / Hardcore"] = { modeId = "hardcore", modeTab = "Survival" },
	["Survival / Voidcore"] = { modeId = "voidcore", modeTab = "Survival" },
	["Arcade / Trial"] = { modeId = "trial", modeTab = "Arcade" },
	["Arcade / Pizza Party"] = { modeId = "pizza-party", modeTab = "Arcade" },
	["Arcade / Badlands II"] = { modeId = "badlands-ii", modeTab = "Arcade" },
	["Arcade / Polluted Wasteland II"] = { modeId = "polluted-wasteland", modeTab = "Arcade" }
}

local function resolveInitialSelection(initialSelection: string): nil | string -- 1 equivalent call inferred from this helper
	if initialSelection == "Solo" then
		return "solo"
	elseif initialSelection == "Duo" then
		return "duo"
	elseif initialSelection == "Trio" then
		return "trio"
	elseif initialSelection == "Quad" then
		return "quad"
	end

	return nil
end

local function SquadSizePreview(p)
	local v3 = v2[p.controls.Gamemode] or v2[v[1]]
	local modeEntry

	if v3.modeId == "trial" then
		modeEntry = MatchmakingTrialData.resolve({
			mapName = "Forgetten Docks",
			trialName = "HiddenEnemies"
		})
	else
		modeEntry = MatchmakingModel.findMode(v3.modeTab, v3.modeId)
	end

	local currentPartySize = math.clamp(math.floor(p.controls.CurrentPartySize), 1, 4)
	local maxPlayers = math.clamp(math.floor(p.controls.MaxPlayers), 1, 4)

	local state, setState = useState(resolveInitialSelection(p.controls.InitialSelection)) -- inferred equivalent call

	assert(modeEntry, `Missing squad-size Story mode: {p.controls.Gamemode}`)

	return createElement(
		"Frame",
		{
			BackgroundColor3 = MatchmakingStyle.colors.background,
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1)
		},
		{
			BackgroundGradient = createElement("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, MatchmakingStyle.colors.backgroundGradientStart),
					ColorSequenceKeypoint.new(0.48, MatchmakingStyle.colors.background),
					ColorSequenceKeypoint.new(1, MatchmakingStyle.colors.backgroundGradientEnd)
				}),
				Rotation = 8
			}),
			Window = createElement(SquadSizeWindow, {
				currentPartySize = currentPartySize,
				maxPlayers = maxPlayers,
				modeEntry = modeEntry,
				onBack = function() end,
				onClose = function() end,
				onSquadSizeActivated = setState,
				selectedSizeId = state
			})
		}
	)
end

local function SquadSizeWindowStory(p)
	local formatted = `{p.controls.Gamemode}:{p.controls.InitialSelection}:{p.controls.MaxPlayers}:{p.controls.CurrentPartySize}`

	return createElement("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, {
		[`Preview_{formatted}`] = createElement(SquadSizePreview, p)
	})
end

return {
	react = React,
	reactRoblox = ReactRoblox,
	controls = {
		Gamemode = UILabs.Choose(v),
		MaxPlayers = UILabs.Slider(4, 1, 4, 1),
		CurrentPartySize = UILabs.Slider(1, 1, 4, 1),
		InitialSelection = UILabs.Choose({ "None", "Solo", "Duo", "Trio", "Quad" })
	},
	story = SquadSizeWindowStory
}