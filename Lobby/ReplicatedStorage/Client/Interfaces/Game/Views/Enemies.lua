local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Client.Interfaces.Stores.Game.EnemiesStore)
require(ReplicatedStorage.Packages.ReactCharm)
require(ReplicatedStorage.Client.Interfaces.Hooks.useScale)

local NewEnemyHealth = require(ReplicatedStorage.Client.Interfaces.Game.Components.NewEnemyHealth)
require(ReplicatedStorage.Client.Interfaces.Hooks.useCurrentTeam)

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement

local vector2 = Vector2.new(1987, 1152)

local function EnemyHealthSlot(props)
	local maxHealth = math.max(props.MaxHealth or props.Health or 1, 1)
	local health = math.clamp(props.Health or maxHealth, 0, maxHealth)
	local shieldHealth = math.max(props.Shield or 0, 0)
	local scale = props.Scale or 1

	return createElement("Frame", {
		BackgroundTransparency = 1,
		LayoutOrder = props.LayoutOrder,
		Size = UDim2.fromOffset(768, 64),
		Visible = props.Visible ~= false
	}, {
		healthParent = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(vector2.X * scale, vector2.Y * scale)
		}, {
			health = createElement(NewEnemyHealth, {
				health = health,
				maxHealth = maxHealth,
				shieldHealth = shieldHealth,
				enemyName = props.DisplayName or props.Name
			})
		})
	})
end

return function(_): nil
	return nil
end