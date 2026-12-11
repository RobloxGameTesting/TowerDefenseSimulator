local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Bezier = require(ReplicatedStorage.Shared.Modules.Bezier)
local CutSceneController = require(ReplicatedStorage.Client.Controllers.Shared.CutSceneController)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local MapEffects = {}

local v = Maid.new()
local v2 = Maid.new()

local function getOrientation(cframe: CFrame) -- 1 equivalent call inferred from this helper
	local orientation, v3, v4 = cframe:ToOrientation()
	return (Vector3.new(math.deg(orientation), math.deg(v3), (math.deg(v4))))
end

local function toggleModel(folder, flag: boolean)
	for _, descendant in folder:GetDescendants() do
		if
			descendant:IsA("BasePart")
			or descendant:IsA("Decal")
			or descendant:IsA("Beam")
			or descendant:IsA("ParticleEmitter")
		then
			descendant.LocalTransparencyModifier = flag and 0 or 1
		end

		if not descendant:IsA("BasePart") then
			continue
		end

		local canCollide

		if flag then
			canCollide = descendant.Transparency < 1
		else
			canCollide = false
		end

		descendant.CanCollide = canCollide
	end
end

local function stopAllAnimations(animator) -- 2 equivalent calls inferred from this helper
	for _, v3 in animator:GetPlayingAnimationTracks() do
		v3:Stop()
	end
end

local function getCharacters(p)
	local environment = p.Environment

	return {
		riftWalker = environment:FindFirstChild("RiftWalkerStruggle"),
		kronus = environment:FindFirstChild("KronusHold"),
		narrator = environment:FindFirstChild("Narrator")
	}
end

local function kronusJumpOut(kronus)
	local animation = kronus:WaitForChild("Animation")
	local jumpAnimation = kronus:WaitForChild("JumpAnimation")

	local pivot = kronus:GetPivot()
	local v3 = pivot + Vector3.new(50, 0, 100)
	local v4 = v3:Lerp(v3, 0.5) + Vector3.new(0, 100, 0)
	local v5 = Bezier.new(pivot.Position, v4.Position, v3.Position)

	local animator = kronus.AnimationController.Animator
	stopAllAnimations(animator) -- inferred equivalent call
	local track = animator:LoadAnimation(jumpAnimation)
	track.Looped = false
	track:AdjustSpeed(GameState.TimeScale)

	repeat
		task.wait()
	until track.Length

	local numberValue = Instance.new("NumberValue")
	numberValue.Value = 0
	numberValue.Changed:Connect(function(p)
		kronus:PivotTo(CFrame.new(v5:Get(p)) * pivot.Rotation)
	end)

	track:Play()
	TimescaleUtilities.Delay(track.Length * 0.95, function()
		track:AdjustSpeed(0)
	end)

	TweenService:Create(kronus.PrimaryPart, TweenInfo.new(0.35, Enum.EasingStyle.Linear), {
		Orientation = getOrientation(CFrame.lookAt(pivot.Position, v3.Position)) -- inferred equivalent call
	}):Play()

	TimescaleUtilities.Delay(0.4, function()
		TweenService:Create(numberValue, TweenInfo.new(4), { Value = 1 }):Play()

		TimescaleUtilities.Wait(2)

		if numberValue then
			numberValue:Destroy()
			numberValue = nil
		end
	end)

	v:Mark(function()
		if numberValue then
			numberValue:Destroy()
			numberValue = nil
		end

		track:Stop()
		stopAllAnimations(animator) -- inferred equivalent call
		animator:LoadAnimation(animation):Play()
		kronus:PivotTo(pivot)
	end)
end

local function initEnvironment(p)
	v:Sweep()
	v2:Sweep()

	v:Mark(CutSceneController.CutSceneFinished:Connect(function(p2)
		if p2 == "NullNight3Cutscene2" then
			MapEffects.onWave(p, 30)
		end
	end))

	for _, v3 in getCharacters(p) do
		toggleModel(v3, false)

		v2:Mark(function()
			toggleModel(v3, true)
		end)
	end
end

function MapEffects.init(p)
	initEnvironment(p)
end

function MapEffects.cleanup(p)
	initEnvironment(p)
end

function MapEffects.onWave(p, p2: number)
	if p2 < 1 then
		return
	end

	if p2 == 1 then
		CutSceneController.WaitForCutScene("NullNight3Cutscene1"):expect()
		v2:Sweep()
	end

	if p2 >= 20 then
		local characters = getCharacters(p)

		if characters.kronus and characters.riftWalker then
			toggleModel(characters.riftWalker.VFX, false)

			v:Mark(function()
				toggleModel(characters.riftWalker.VFX, true)
			end)

			kronusJumpOut(characters.kronus)
		else
			return
		end
	end

	if p2 > 29 then
		for _, v3 in getCharacters(p) do
			local parent = v3.Parent
			v3.Parent = nil

			v:Mark(function()
				v3.Parent = parent
			end)
		end
	end
end

return MapEffects