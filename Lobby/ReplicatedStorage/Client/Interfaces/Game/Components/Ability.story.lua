local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Ability = require(script.Parent.Ability)

local AbilitiesStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.AbilitiesStore)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement

return function(p)
	local model = Instance.new("Model")

	local element = createElement(Ability, {
		Icon = 4594880289,
		Binding = 1,
		Model = model,
		Name = "Ability",
		Callback = function(): boolean
			AbilitiesStore.updateAbility(model, "Ability", 5, 5)

			return true
		end
	})

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		model:Destroy()
		root:unmount()
	end
end