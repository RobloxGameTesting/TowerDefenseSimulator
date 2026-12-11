local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local PolicyService = game:GetService("PolicyService")

local v = { 95916091377213, 131275641499297, 97910733748920 }

local LocalPlayer = Players.LocalPlayer

local function loadAd(part) -- 1 equivalent call inferred from this helper
	local descendants = part:QueryDescendants("Decal")

	for _, descendant in descendants do
		descendant:Destroy()
	end

	local adGui = Instance.new("AdGui")
	adGui.Parent = part
end

local function configureAds()
	local success, policyInfoForPlayerAsync = pcall(
		PolicyService.GetPolicyInfoForPlayerAsync,
		PolicyService,
		LocalPlayer
	)

	if success and policyInfoForPlayerAsync and policyInfoForPlayerAsync.AreAdsAllowed then
		local tagged = CollectionService:GetTagged("BillboardAd")

		for _, part in tagged do
			if part:IsA("BasePart") then
				loadAd(part) -- inferred equivalent call
			end
		end
	end
end

local function setupNPC(model, animation) -- 1 equivalent call inferred from this helper
	local animationController = model:FindFirstChild("AnimationController")

	if not animationController then
		return
	end

	local track = animationController:LoadAnimation(animation)
	track.Looped = true
	track:Play()
end

return function(parent, _)
	local animations = Instance.new("Folder")
	animations.Name = "Animations"
	animations.Parent = parent

	local v2 = {}

	for k, v3 in v do
		local content = Content.fromAssetId(v3)

		if not content then
			continue
		end

		local animation = Instance.new("Animation")
		animation.Name = "Cheer" .. tostring(k)
		animation.AnimationId = content.Uri
		animation.Parent = animations
		table.insert(v2, animation)
	end

	local environment = parent:FindFirstChild("Environment")

	local npcs = environment and environment:FindFirstChild("NPCs")

	if npcs then
		for _, model in npcs:GetChildren() do
			if not model:IsA("Model") then
				continue
			end

			local v3 = v2[model:GetAttribute("Pose") or 1]

			if v3 then
				setupNPC(model, v3) -- inferred equivalent call
			end
		end
	end

	configureAds()
end