local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local MatchmakingStyle = require(script.Parent.MatchmakingStyle)
local StoryTile = require(script.Parent.StoryTile)
local useFontScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useFontScale)

local function getCurrentTime() -- 1 equivalent call inferred from this helper
	if RunService:IsRunning() then
		return (workspace:GetServerTimeNow())
	end

	return (tick())
end

local function Story(p)
	local state, setState = React.useState(0)
	local compact = p.controls.Compact
	local textSize = useFontScale(MatchmakingStyle.getFontSize("subheader1", compact))
	local unlocksAt = React.useMemo(function()
		if not p.controls.Locked or not p.controls.TimedLock or p.controls.UnlocksInSeconds <= 0 then
			return nil
		end

		return getCurrentTime() + p.controls.UnlocksInSeconds -- inferred equivalent call
	end, { p.controls.Locked, p.controls.TimedLock, p.controls.UnlocksInSeconds })
	local udim

	if compact then
		udim = UDim2.fromOffset(204, 68)
	else
		udim = UDim2.fromOffset(360, 92)
	end

	return React.createElement(
		"Frame",
		{ BackgroundColor3 = MatchmakingStyle.colors.surface, Size = UDim2.fromScale(1, 1) },
		{
			Layout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				Padding = UDim.new(0, MatchmakingStyle.spacing.large),
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center
			}),
			Tile = React.createElement(StoryTile, {
				compact = compact,
				image = 129664072496886,
				layoutOrder = 1,
				locked = p.controls.Locked,
				lockReason = "Complete Fallen Harbor",
				onActivated = function()
					setState(function(p2)
						return p2 + 1
					end)
				end,
				progressText = "3 / 6 missions complete",
				revealCycle = p.controls.RevealCycle,
				selected = p.controls.Selected,
				size = udim,
				subtitle = "Continue your story",
				title = "Dustlands",
				unlocksAt = unlocksAt
			}),
			ActivationCount = React.createElement("TextLabel", {
				BackgroundTransparency = 1,
				FontFace = Font.fromName("Montserrat", Enum.FontWeight.SemiBold),
				LayoutOrder = 2,
				Size = UDim2.fromOffset(udim.X.Offset, 28),
				Text = `Activations: {state}`,
				TextColor3 = Color3.fromRGB(220, 223, 230),
				TextSize = textSize
			})
		}
	)
end

return {
	react = React,
	reactRoblox = ReactRoblox,
	controls = {
		Compact = true,
		Locked = true,
		RevealCycle = 0,
		Selected = false,
		TimedLock = true,
		UnlocksInSeconds = 432000
	},
	story = Story
}