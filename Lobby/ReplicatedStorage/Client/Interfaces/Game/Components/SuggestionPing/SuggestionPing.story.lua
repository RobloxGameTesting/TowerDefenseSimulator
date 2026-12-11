local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Packages.React)
local ReactRoblox = require(ReplicatedStorage.Packages.ReactRoblox)
local parentModule = require(script.Parent)

local createElement = React.createElement
local createPortal = ReactRoblox.createPortal

local CurrentCamera = workspace.CurrentCamera

return {
	react = React,
	reactRoblox = ReactRoblox,
	controls = {
		Lifetime = 10,
		Header = "UPGRADE!",
		RequesterName = "Player1",
		Radius = 3.75,
		Color = Color3.fromRGB(1, 162, 255)
	},
	story = function(p)
		return createPortal(createElement("Folder", { Name = "Pings" }, {
			SuggestionPing = createElement(parentModule, {
				position = Vector3.new(0, 0, 0),
				header = p.controls.Header,
				requesterName = p.controls.RequesterName,
				endTimestamp = workspace:GetServerTimeNow() + p.controls.Lifetime,
				imageId = 16742136020,
				radius = p.controls.Radius,
				color = p.controls.Color
			})
		}), CurrentCamera)
	end
}