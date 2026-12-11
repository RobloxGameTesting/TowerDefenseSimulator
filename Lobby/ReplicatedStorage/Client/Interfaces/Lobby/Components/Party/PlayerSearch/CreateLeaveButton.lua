local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PartyContext = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.Party.PartyContext)

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks
local Button = require(ReplicatedStorage.Client.Interfaces.Components.Button)
local React = require(ReplicatedStorage.Shared.UI.React)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)
local useSpring = require(Hooks.useSpring)

local createElement = React.createElement
local useBinding = React.useBinding
local useEffect = React.useEffect

local LocalPlayer = Players.LocalPlayer

return function()
	local v = React.useContext(PartyContext)

	local currentWindow = v.currentWindow
	local host = v.host

	local position, v2 = useSpring(UDim2.fromScale(0.5, 1.035), 0.8, 20, true)
	local v3, v4 = useBinding(tick())
	local text, v5 = useBinding("CREATE PARTY")
	local text2, v6 = useBinding("Create or join a party to start playing!")

	useEffect(function()
		if currentWindow == "PartySearch" or currentWindow == "CurrentParty" then
			v2(UDim2.fromScale(0.5, 1.035))
		else
			v2(UDim2.fromScale(0.5, 3))
		end

		if host then
			v5("LEAVE PARTY")

			if host == LocalPlayer then
				v6("Leaving will change the party leader!")
			else
				v6("Not feeling the vibes? You can leave the party!")
			end
		else
			v5("CREATE PARTY")
			v6("Create or join a party to start playing!")
		end
	end, { currentWindow, host })

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(60, 60, 60),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = position,
		Size = UDim2.fromOffset(384, 128),
		Visible = true,
		ZIndex = 3
	}, {
		button = createElement(Button, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0, 40),
			Size = UDim2.fromOffset(256, 48),
			ZIndex = 3,
			Text = text,
			Color = host and Color3.fromRGB(207, 58, 58) or nil,
			TextStrokeColor = Color3.new(0, 0, 0),
			TextStrokeTransparency = 0,
			Clicked = function()
				if tick() - v3:getValue() < 0.2 then
					return
				end

				v4(tick())

				if host then
					v.leaveParty()
				else
					v.createParty()
				end
			end
		}),
		description = createElement(TextLabel, {
			FontWeight = "Heavy",
			Text = text2,
			TextScaled = true,
			TextWrapped = true,
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 0.8, 0),
			Size = UDim2.new(1.3, 0, 0, 24),
			StrokeThickness = 2,
			StrokeTransparency = 0.35
		})
	})
end