local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Abbreviate = require(ReplicatedStorage.Shared.Modules.Abbreviate)
local Comma = require(ReplicatedStorage.Shared.UI.Comma)

local PartyContext = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.Party.PartyContext)
local React = require(ReplicatedStorage.Shared.UI.React)
local Setting = require(ReplicatedStorage.Client.Interfaces.Components.Settings.Setting)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)

local createElement = React.createElement

local function formatNumber(p: number) -- 2 equivalent calls inferred from this helper
	if not p then
		return ""
	end

	if p <= 9999 then
		return Comma(p)
	end

	return Abbreviate(p)
end

return function(p)
	local v = React.useContext(PartyContext)

	local partyParams = v.partyParams
	local partyLocked = partyParams.partyLocked
	local membersCanInvite = partyParams.membersCanInvite
	local minimumLevel = partyParams.minimumLevel
	local maximumLevel = partyParams.maximumLevel

	local v2 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(30, 30, 30),
		BackgroundTransparency = 0.2,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.new(0.75, 5, 0.5, 0),
		Size = UDim2.fromOffset(384, 384),
		Visible = p.visible,
		ZIndex = 4
	}

	local v3 = {
		BottomImage = "rbxassetid://6275896591",
		ElasticBehavior = Enum.ElasticBehavior.Never,
		MidImage = "rbxassetid://6275893557",
		TopImage = "rbxassetid://6275890853",
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0, 0.5),
		Selectable = false,
		Size = UDim2.new(1, 20, 1, -16),
		ZIndex = 2,
		CanvasSize = UDim2.fromScale(0, 0)
	}

	local createElement2 = React.createElement
	local fragment = React.Fragment
	local children = {
		locked = createElement(Setting, {
			AnchorPoint = Vector2.new(0, 0.5),
			Description = "",
			Icon = 15117261700,
			IconAnchorPoint = Vector2.new(0.5, 0.5),
			IconPosition = UDim2.new(0, 38, 0.5, 0),
			IconSize = UDim2.fromOffset(30, 30),
			LayoutOrder = 0,
			Size = UDim2.new(0.93, 0, 0, 54),
			Title = "Party Lock",
			Type = "Switch",
			Value = {
				Name = "partyLocked",
				Type = "Switch",
				Current = partyLocked,
				UpdateSetting = function(p2, p3)
					v.onUpdateSettingsCallback(p2, p3)
				end,
				SwitchProps = { IconPosition = UDim2.fromScale(0.5, 0.5), HideText = true }
			}
		}),
		maximumLevel = 0,
		membersCanInvite = 0,
		minimumLevel = 0
	}

	local v4 = {
		AnchorPoint = Vector2.new(0, 0.5),
		Description = "",
		Icon = 13126940137,
		IconAnchorPoint = Vector2.new(0.5, 0.5),
		IconPosition = UDim2.new(0, 38, 0.5, 0),
		IconSize = UDim2.fromOffset(40, 40),
		LayoutOrder = 2,
		Size = UDim2.new(0.93, 0, 0, 54),
		Title = "Maximum Level",
		Type = "IntegerInput",
		Value = 0
	}

	local maximumLevel2 = {
		Name = "maximumLevel",
		Type = "IntegerInput",
		Current = formatNumber(maximumLevel), -- inferred equivalent call
		UpdateSetting = function(p2, p3)
			local v5 = math.round((math.max(p3, minimumLevel)))

			v.onUpdateSettingsCallback(p2, v5)
		end
	}
	v4.Value = maximumLevel2
	children.maximumLevel = createElement(Setting, v4)

	children.membersCanInvite = createElement(Setting, {
		AnchorPoint = Vector2.new(0, 0.5),
		Description = "",
		Icon = 15117261700,
		IconAnchorPoint = Vector2.new(0.5, 0.5),
		IconPosition = UDim2.new(0, 38, 0.5, 0),
		IconSize = UDim2.fromOffset(40, 40),
		LayoutOrder = 1,
		Size = UDim2.new(0.93, 0, 0, 54),
		Title = "Members Can Invite",
		Type = "Switch",
		Value = {
			Name = "membersCanInvite",
			Type = "Switch",
			Current = membersCanInvite,
			UpdateSetting = function(p2, p3)
				v.onUpdateSettingsCallback(p2, p3)
			end,
			SwitchProps = { IconPosition = UDim2.fromScale(0.5, 0.5), HideText = true }
		}
	})

	local v5 = {
		AnchorPoint = Vector2.new(0, 0.5),
		Description = "",
		Icon = "13126940137",
		IconAnchorPoint = Vector2.new(0.5, 0.5),
		IconPosition = UDim2.new(0, 38, 0.5, 0),
		IconSize = UDim2.fromOffset(40, 40),
		LayoutOrder = 3,
		Size = UDim2.new(0.93, 0, 0, 54),
		Title = "Minimum Level",
		Type = "IntegerInput",
		Value = 0
	}

	local minimumLevel2 = {
		Name = "minimumLevel",
		Type = "IntegerInput",
		Current = formatNumber(minimumLevel), -- inferred equivalent call
		UpdateSetting = function(p2, value)
			local v6 = math.round((math.clamp(value, 1, maximumLevel)))

			v.onUpdateSettingsCallback(p2, v6)
		end
	}
	v5.Value = minimumLevel2
	children.minimumLevel = createElement(Setting, v5)
	return createElement("Frame", v2, {
		scrollList = createElement("ScrollingFrame", v3, {
			options = createElement2(fragment, nil, children),
			uiListLayout = createElement("UIListLayout", {
				Padding = UDim.new(0, 8),
				SortOrder = Enum.SortOrder.LayoutOrder
			}),
			uiPadding = createElement("UIPadding", { PaddingLeft = UDim.new(0, 8) })
		}),
		title = createElement(TextLabel, {
			FontWeight = "Heavy",
			Text = "Party Settings",
			TextScaled = true,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			AnchorPoint = Vector2.new(0, 0.4),
			Position = UDim2.fromOffset(2, -18),
			Size = UDim2.new(1, -128, 0, 20),
			StrokeThickness = 2,
			StrokeTransparency = 0.5
		})
	})
end