local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Shared.UI.Fusion)
local Elements = require(script.Parent.Elements)

local New = Fusion.New
local _ = Fusion.Value
local Hydrate = Fusion.Hydrate
local Children = Fusion.Children
local ForValues = Fusion.ForValues
local Computed = Fusion.Computed
local Cleanup = Fusion.Cleanup
local OnEvent = Fusion.OnEvent
local OnChange = Fusion.OnChange

local clone = Elements.Tabs:Clone()
local clone2 = clone.TabItem:Clone()
clone.TabItem:Destroy()

return function(data)
	return Hydrate((clone:Clone()))({
		Position = data.Position,
		AnchorPoint = data.AnchorPoint,
		Size = data.Size,
		[Children] = {
			New("UIPadding")({}),
			New("UIListLayout")({
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(data.Padding or 0.0325, 0)
			}),
			ForValues(data.Tabs, function(text)
				local v, v2 = Computed(function(): boolean
					return data.Selected:get() == text
				end)

				local clone3 = clone2:Clone()
				return Hydrate(clone3)({
					Size = data.TabSize,
					BackgroundColor3 = Computed(function()
						return v:get() and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(34, 34, 34)
					end),
					[Children] = { Hydrate(clone3.TextLabel)({
							Text = text,
							TextColor3 = Computed(function()
								return v:get() and Color3.fromRGB(36, 36, 36) or Color3.fromRGB(255, 255, 255)
							end)
						}) },
					[Cleanup] = { v2 },
					[OnEvent("Activated")] = function()
						if data.Clicked and not v:get() then
							data.Clicked(text)
						end

						data.Selected:set(text)
					end
				})
			end, function(instance)
				instance:Destroy()
			end)
		}
	})
end