local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local useScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useScale)

local useTowerReplicatorField = require(ReplicatedStorage.Client.Interfaces.Hooks.useTowerReplicatorField)

local TowerAmmo = require(ReplicatedStorage.Client.Interfaces.Game.Components.TowerAmmo)

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement

return function(props)
	local level = props.Level or 0
	local name = props.Name or "Minigunner"
	local v = not props.Owner and "Your" or props.Owner .. "'s"
	local ammo = props.Ammo or 0
	local maxAmmo = props.MaxAmmo or 0
	local v2 = useTowerReplicatorField(props.Model, "StarCannonPhase")
	local ammoText = nil

	if v2 == Enum2.StarCannonPhases.Rebooting then
		ammoText = "Rebooting"
	elseif v2 ~= nil then
		local v3 = math.clamp(ammo / math.max(1, maxAmmo), 0, 1)
		ammoText = string.format("%d%%", (math.floor(v3 * 100)))
	end

	return createElement("Frame", {
		BackgroundColor3 = Color3.fromRGB(44, 44, 44),
		BackgroundTransparency = 1,
		Position = props.Position or UDim2.fromScale(0.5, 0.5),
		Size = props.Size or UDim2.fromOffset(224, 52),
		AnchorPoint = props.AnchorPoint or Vector2.new(0, 1)
	}, {
		scale = createElement("UIScale", { Scale = useScale(1.5) }),
		owner = createElement("TextLabel", {
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Heavy,
				Enum.FontStyle.Normal
			),
			RichText = true,
			Text = string.format("<u>%s Tower</u>", v),
			TextColor3 = props.Owner and Color3.fromRGB(255, 166, 0) or Color3.fromRGB(142, 219, 255),
			TextSize = 18,
			TextStrokeTransparency = 0,
			TextXAlignment = Enum.TextXAlignment.Left,
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 0.4,
			Size = UDim2.new(0, 0, 0.5, -2)
		}, {
			uIPadding = createElement("UIPadding", {
				PaddingBottom = UDim.new(0, 4),
				PaddingLeft = UDim.new(0, 8),
				PaddingRight = UDim.new(0, 8),
				PaddingTop = UDim.new(0, 4)
			}),
			borderStroke = createElement("UIStroke", {
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Color = Color3.fromRGB(255, 255, 255),
				LineJoinMode = Enum.LineJoinMode.Bevel
			})
		}),
		textLabel = createElement("TextLabel", {
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			RichText = true,
			Text = string.format("%s | <font color=\"#55aaff\">Lv. %d</font>", name, level),
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 18,
			TextStrokeTransparency = 0,
			AnchorPoint = Vector2.new(0, 1),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 0.4,
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.new(0, 0, 0.5, -2)
		}, {
			uIPadding1 = createElement("UIPadding", {
				PaddingBottom = UDim.new(0, 4),
				PaddingLeft = UDim.new(0, 8),
				PaddingRight = UDim.new(0, 8),
				PaddingTop = UDim.new(0, 4)
			}),
			borderStroke1 = createElement("UIStroke", {
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Color = Color3.fromRGB(255, 255, 255),
				LineJoinMode = Enum.LineJoinMode.Bevel
			}),
			ammo = createElement(TowerAmmo, {
				Ammo = ammo,
				MaxAmmo = maxAmmo,
				ammoText = ammoText,
				Size = UDim2.new(1, 0, 0, 16),
				Position = UDim2.new(0, 0, 1, 8),
				AnchorPoint = Vector2.new(0, 0)
			})
		})
	})
end