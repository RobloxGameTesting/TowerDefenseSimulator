local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BattlepassStars = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.Battlepass.BattlepassStars)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local React = require(ReplicatedStorage.Shared.UI.React)
local UltimateEffect = require(ReplicatedStorage.Client.Interfaces.Game.Components.UltimateEffect)

local createElement = React.createElement
local memo = React.memo

local v = {
	[Enum2.SkinRarity.Gem] = function(p)
		return createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			LayoutOrder = p.LayoutOrder or 1
		}, {
			effect = createElement(
				UltimateEffect,
				{
					Color = Color3.fromRGB(214, 29, 231),
					SweepColor = Color3.fromRGB(214, 29, 231),
					Rotation = true,
					strokeThickness = 2
				},
				p.children
			)
		}, p.children)
	end,
	[Enum2.SkinRarity.GoldenButton] = function(p)
		return createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			LayoutOrder = p.LayoutOrder or 1
		}, {
			effect = createElement(
				UltimateEffect,
				{
					Color = Color3.fromRGB(255, 255, 255),
					SweepColor = Color3.fromRGB(255, 255, 255),
					Rotation = true,
					strokeThickness = 2
				},
				p.children
			)
		}, p.children)
	end,
	[Enum2.SkinRarity.Golden] = function(p)
		return createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			LayoutOrder = p.LayoutOrder or 1
		}, {
			effect = createElement(
				UltimateEffect,
				{
					Color = Color3.fromRGB(255, 255, 255),
					SweepColor = Color3.fromRGB(255, 217, 0),
					Rotation = true
				},
				p.children
			)
		}, p.children)
	end,
	[Enum2.SkinRarity.Ultimate] = function(p)
		return createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			LayoutOrder = p.LayoutOrder or 1
		}, {
			effect = createElement(UltimateEffect, {}, p.children),
			stars = createElement(BattlepassStars, {
				duration = NumberRange.new(1, 2),
				rate = 12,
				speed = 90,
				scale = 0.3
			})
		}, p.children)
	end,
	[Enum2.SkinRarity.Exclusive] = function(p)
		return createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			LayoutOrder = p.LayoutOrder or 1
		}, {
			effect = createElement(UltimateEffect, { Color = Color3.fromRGB(255, 0, 55) }, p.children),
			stars = createElement(BattlepassStars, {
				duration = NumberRange.new(1, 2),
				rate = 6,
				speed = 90,
				scale = 0.3
			})
		}, p.children)
	end
}

local function CustomSkinRarityComponent(p)
	if v[tostring(p.Rarity)] then
		return createElement(v[tostring(p.Rarity)], {}, p.children)
	end

	return nil
end

return memo(CustomSkinRarityComponent)