local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")

local Elements = require(script.Parent.Elements)
local Rotation = require(Shared.UI.Rotation)
local ViewController = require(script.Parent.Parent.Parent.Controllers.ViewController)

local Fusion = require(Shared.UI.Fusion)
local value = Fusion.Value
local ForPairs = Fusion.ForPairs
local forPairs = Fusion.ForPairs
local New = Fusion.New
local Hydrate = Fusion.Hydrate
local OnEvent = Fusion.OnEvent
local Tween = Fusion.Tween
local Spring = Fusion.Spring
local Computed = Fusion.Computed
local Children = Fusion.Children
local Cleanup = Fusion.Cleanup

local adSlideshow = Elements.AdSlideshow
local Slideshow = Elements.Slideshow
local v

if RunService:IsRunning() then
	v = Rotation("Slideshow")
else
	v = value({})
end

local function PageNum(p)
	local selected = p.Selected or value(false)
	local tweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

	return New("Frame")({
		BorderSizePixel = 0,
		Size = UDim2.fromOffset(60, 10),
		BackgroundTransparency = Tween(Computed(function(): number
			return if selected:get() then 0 else 0.5
		end), tweenInfo),
		BackgroundColor3 = Tween(Computed(function()
			return selected:get() and Color3.fromRGB(85, 255, 127) or Color3.fromRGB(255, 255, 255)
		end), tweenInfo),
		[Children] = { New("UIStroke")({
				Name = "UIStroke",
				Color = Color3.fromRGB(255, 255, 255),
				Thickness = Tween(Computed(function(): number
					return if selected:get() then 2 else 0
				end), tweenInfo)
			}) }
	})
end

return function(data)
	local clone = adSlideshow:Clone()
	local flag = true

	local visible = value(false)
	local v2 = value(clone.Pages.UIPageLayout.CurrentPage)

	local udim = data.IsLarge and UDim2.new(0.5, -8, 0, 180) or clone.Size

	local pageNum = clone.PageNum
	local uiListLayout = pageNum.UIListLayout
	local v3 = Hydrate(clone.Pages.UIPageLayout)({})

	uiListLayout.Parent = nil
	pageNum:ClearAllChildren()

	for _, image in clone.Pages:GetChildren() do
		if image:IsA("ImageLabel") then
			image:Destroy()
		end
	end

	local currentPageChangedConnection = v3:GetPropertyChangedSignal("CurrentPage"):Connect(function()
		v2:set(v3.CurrentPage)
	end)

	local forPairs2 = ForPairs(v, function(p, childName)
		local child = Slideshow:FindFirstChild(childName)

		if not child then
			return p, nil
		end

		local gamePass = child:GetAttribute("GamePass")
		local clone2 = child:Clone()
		local price = clone2:FindFirstChild("Price")
		local priceInRobux = nil

		if gamePass then
			local success, result = pcall(function()
				return MarketplaceService:GetProductInfo(gamePass, Enum.InfoType.GamePass)
			end)

			priceInRobux = success and result.PriceInRobux or priceInRobux
		end

		local value2 = price and price:FindFirstChild("Value")

		if value2 then
			local text

			if priceInRobux then
				text = priceInRobux .. " Robux"
			else
				text = value2.Text
			end

			value2.Text = text
		end

		return p, Hydrate(clone2)({ Visible = true })
	end, function(_, instance)
		instance:Destroy()
	end)

	local v4 = nil
	task.spawn(function()
		while flag do
			local now = tick()
			v4 = now

			task.wait(10)

			if v4 == now then
				v3:Previous()
			end
		end
	end)

	return New("Frame")({
		ZIndex = 10,
		BackgroundTransparency = 1,
		Background = data.Background,
		Position = clone.Position,
		Size = udim,
		[Cleanup] = function()
			currentPageChangedConnection:Disconnect()
			flag = false
		end,
		[Children] = { Hydrate(clone)({
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1, 1),
				[OnEvent("Activated")] = data.Clicked,
				[OnEvent("MouseEnter")] = function()
					visible:set(true)
				end,
				[OnEvent("MouseLeave")] = function()
					visible:set(false)
				end,
				[Children] = {
					Hydrate(clone.Glow)({ Visible = visible }),
					Hydrate(clone.DropShadow)({
						Visible = Computed(function(): boolean
							return not visible:get()
						end)
					}),
					Hydrate(clone.Detector)({
						[OnEvent("Activated")] = function()
							local v5 = v2:get()

							if not v5 then
								return
							end

							local tower = v5:GetAttribute("Tower")
							local crate = v5:GetAttribute("Crate")
							local gamePass = v5:GetAttribute("GamePass")
							local season = v5:GetAttribute("Season")

							if tower or crate then
								ViewController:getEmitter("Inventory"):Emit(
									"Select",
									tower and "Towers" or "Crates",
									tower or crate
								)
								ViewController:setView("Inventory")
							elseif gamePass then
								MarketplaceService:PromptGamePassPurchase(LocalPlayer, gamePass)
							elseif season then
								ViewController:getEmitter("Season"):Emit("Select", season)
							end
						end
					}),
					Hydrate(clone.Back)({
						[OnEvent("Activated")] = function()
							v4 = tick()
							v3:Previous()
						end
					}),
					Hydrate(clone.Next)({
						[OnEvent("Activated")] = function()
							v4 = tick()
							v3:Next()
						end
					}),
					Hydrate(clone.PageNum)({
						[Children] = {
							Hydrate(uiListLayout)({}),
							forPairs(forPairs2, function(p)
								return PageNum({
									Selected = Computed(function(): boolean
										return p == v2:get()
									end)
								})
							end, function(instance)
								instance:Destroy()
							end)
						}
					}),
					Hydrate(clone.Pages)({
						[Children] = { v3, forPairs2 }
					})
				}
			}) }
	})
end