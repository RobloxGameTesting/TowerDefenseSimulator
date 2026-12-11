local CollectionService = game:GetService("CollectionService")
local MarketplaceService = game:GetService("MarketplaceService")

local function setup()
	local success, result = pcall(function()
		return MarketplaceService:GetProductInfo(786591818, Enum.InfoType.GamePass).PriceInRobux
	end)

	local countdown = workspace:FindFirstChild("Countdown")

	if countdown then
		if success and result then
			countdown.BillboardGui.Price.Text = `Lv. 150 or {result}`
		else
			countdown.BillboardGui.Price.Text = "Lv. 150 or 1800"
		end
	end

	for _, v in CollectionService:GetTagged("UnitAnimated") do
		local animations = v:FindFirstChild("Animations")

		if not animations then
			continue
		end

		local animationController = v:FindFirstChildOfClass("AnimationController")

		if not animationController then
			continue
		end

		local v2 = animationController:FindFirstChildOfClass("Animator")

		if not v2 then
			v2 = Instance.new("Animator")
			v2.Parent = animationController
		end

		local track = v2:LoadAnimation((animations:FindFirstChild("Idle")))

		track.Looped = true
		track:Play()
	end
end

return {
	name = "Mercenary Base Tower",
	starts = DateTime.fromUnixTimestamp(1713556800),
	running = setup,
	inactive = setup
}