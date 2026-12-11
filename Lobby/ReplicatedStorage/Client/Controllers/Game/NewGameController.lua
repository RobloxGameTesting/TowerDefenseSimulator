local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Currency = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Hotbar.Views.Currency)

local currency = Instance.new("ScreenGui")
currency.Name = "Currency"
currency.ResetOnSpawn = false
currency.IgnoreGuiInset = true
currency.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local currency2 = Currency({
	DisableShop = true,
	GemsVisible = false,
	HideBuyIcons = true,
	OnlyShowOnChange = true
})

currency2.Parent = currency
currency2.Position = UDim2.fromScale(0.5, 0.1)
return {}