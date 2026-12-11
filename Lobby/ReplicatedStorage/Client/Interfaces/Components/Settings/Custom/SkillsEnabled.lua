local ReplicatedStorage = game:GetService("ReplicatedStorage")

local useGameStateValue = require(ReplicatedStorage.Client.Interfaces.Hooks.useGameStateValue)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)

local Notification = require(ReplicatedStorage.Client.Modules.Universal.Interface.Components.Notification)
local ToggleButton = require(ReplicatedStorage.Client.Interfaces.Components.ToggleButton)

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement

return function(p)
	local clicked = p.Clicked or function(_) end

	local v = useSound("Click")

	local v2 = useGameStateValue("Intermission", false)
	local v3 = workspace.Type.Value == "Lobby" or v2

	return createElement("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = v3 and 1 or 0.6,
		ZIndex = 2
	}, {
		uICorner = createElement("UICorner", { CornerRadius = UDim.new(0, 6) }),
		toggle = createElement(ToggleButton, {
			Enabled = p.Current,
			Clicked = function()
				v()

				if v3 then
					clicked(not p.Current)
				else
					Notification.Create({
						Text = "You can only change this setting in the Lobby or Intermission Lobby.",
						Color = Color3.fromRGB(255, 0, 0)
					})
				end
			end
		})
	})
end