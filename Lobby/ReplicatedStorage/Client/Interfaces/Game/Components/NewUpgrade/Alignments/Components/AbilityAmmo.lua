local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Shared.UI.React)

local Interfaces = ReplicatedStorage.Client.Interfaces
local BaseComponents = script.Parent.Parent.BaseComponents
local Components = Interfaces.Game.Components

local Container = require(BaseComponents.Container)
local Ability = require(Components.Ability)

local createElement = React.createElement

return function(props)
	return createElement(Container, {
		Size = UDim2.fromOffset(64, 92),
		BackgroundTransparency = 1,
		BackgroundColor3 = Color3.fromRGB(39, 39, 39),
		CornerRadius = 8,
		LayoutOrder = props.LayoutOrder or 1,
		Scale = 1,
		Visible = true
	}, {
		abilityButton = createElement(Ability, {
			Size = UDim2.fromOffset(66, 66),
			Position = props.bounceSpring:map(function(p)
				return UDim2.new(0.5, 0, 0, 32) + UDim2.fromScale(0, p)
			end),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Name = props.Name,
			DisplayName = props.DisplayName,
			Description = props.Description,
			TowerName = props.TowerName,
			TowerDisplayName = props.TowerDisplayName,
			Model = props.Model,
			Icon = props.Icon,
			Price = props.Price,
			CoolDown = nil,
			Callback = props.OnActivated,
			TransparencyModifier = props.Transparency,
			percentageProgress = props.ProgressPercent,
			bounceSpring = props.bounceSpring,
			durationBounceSpring = props.durationBounceSpring,
			Ammo = props.Ammo,
			MaxAmmo = props.MaxAmmo,
			TimeLeft = props.TimeLeft
		})
	})
end