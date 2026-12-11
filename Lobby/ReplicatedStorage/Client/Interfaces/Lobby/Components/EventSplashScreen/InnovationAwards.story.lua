local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local parentModule = require(script.Parent)
local InnovationTeleportConfig = require(ReplicatedStorage.Client.Interfaces.Lobby.InnovationTeleportConfig)

return {
	react = React,
	reactRoblox = ReactRoblox,
	controls = {},
	story = function()
		return React.createElement(parentModule, {
			Size = UDim2.fromOffset(900, 550),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Title = "Vote for TDS!",
			EventThumbnail = InnovationTeleportConfig.DestinationThumbnail,
			EventThumbnailPosition = UDim2.fromScale(0.5, 0.5),
			Objectives = {
				{
					Icon = InnovationTeleportConfig.ObjectiveIcon,
					Text = "<font size=\"11\">Support Tower Defense Simulator</font><font size=\"3\"><br /><br /></font><font size=\"8\" weight=\"800\">Visit The Block and vote for TDS in the Innovation Awards!</font><font size=\"3\"><br /></font>"
				},
				{
					Icon = InnovationTeleportConfig.ObjectiveIcon,
					Text = "<font size=\"11\">Cast Your Vote</font><font size=\"3\"><br /><br /></font><font size=\"8\" weight=\"800\">Select Vote Now to teleport directly to the voting experience.</font><font size=\"3\"><br /></font>"
				}
			},
			Buttons = {
				{
					AnchorPoint = Vector2.new(0.5, 0.5),
					Text = "Vote Now!",
					Size = UDim2.new(0, 200, 1, 0),
					Position = UDim2.fromScale(0.5, 1.25),
					Color = Color3.fromRGB(10, 220, 80)
				},
				{
					AnchorPoint = Vector2.new(0.5, 0.5),
					Text = "Not Now",
					Size = UDim2.new(0, 200, 1, 0),
					Position = UDim2.fromScale(0.5, 1.25),
					Color = Color3.fromRGB(229, 40, 40)
				}
			}
		})
	end
}