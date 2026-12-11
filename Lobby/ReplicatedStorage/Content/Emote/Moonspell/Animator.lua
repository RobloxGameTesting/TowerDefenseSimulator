local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local cframe = CFrame.new(0, -0.336, 0)

local Animator = {}
Animator.__index = Animator

function Animator.Initialize(player)
	local instance = player.Character.Instance

	local staff = instance:FindFirstChild("Staff")
	local handle = staff and staff:FindFirstChild("Handle")

	if not handle then
		warn("Moonspell: missing \"Staff\" accessory with a Handle")
		return
	end

	handle.Transparency = 1

	local motor6D = handle:FindFirstChildWhichIsA("Motor6D")

	if not (motor6D and motor6D.Part0) then
		warn("Moonspell: staff Handle has no connected Motor6D")
		return
	end

	motor6D.Enabled = true

	local v = {}
	local function attachVfx(childName: string, upperTorso, cframe2: CFrame)
		local folder = instance:FindFirstChild(childName)
		local childRoot = folder and folder:FindFirstChild("Root")

		if not childRoot then
			return
		end

		for _, part in folder:GetDescendants() do
			if part:IsA("BasePart") then
				part.Massless = true
			end
		end

		childRoot.CFrame = upperTorso.CFrame * cframe2
		local weldConstraint = Instance.new("WeldConstraint")
		weldConstraint.Part0 = upperTorso
		weldConstraint.Part1 = childRoot
		weldConstraint.Parent = childRoot

		EmitterManager.toggle(folder, false)
		table.insert(v, folder)
	end

	local aura = staff:FindFirstChild("Aura")

	if aura then
		EmitterManager.toggle(aura, false)
		table.insert(v, aura)
	end

	local upperTorso = instance:FindFirstChild("UpperTorso")

	if upperTorso then
		attachVfx("BodyAura", upperTorso, cframe)
	end

	local function fadeStaff(transparency: number, duration: number) -- 2 equivalent calls inferred from this helper
		TweenService:Create(handle, TweenInfo.new(duration), { Transparency = transparency }):Play()
	end

	local function setVfx(flag: boolean) -- 2 equivalent calls inferred from this helper
		if player.Preview then
			return
		end

		for _, v2 in v do
			EmitterManager.toggle(v2, flag)
		end
	end

	local v2 = {}
	local function playSound()
		if player.Preview then
			return
		end

		local v3 = player.Track.TimePosition - 0
		local v4 = EasySound.Create({
			id = 120191352937930,
			parent = instance:FindFirstChild("HumanoidRootPart"),
			audioGroup = "Emotes",
			timeScaled = false,
			volume = 1,
			startTime = math.max(v3, 0),
			destroyOnEnd = true
		})

		v2[v4] = true
		v4.Ended:Once(function()
			v2[v4] = nil
		end)
		v4:Play()
	end

	player.Maid:Mark(function()
		for k in v2 do
			EasySound.Destroy(k)
		end

		table.clear(v2)
	end)

	player:OnTrackPlayed(player.Track.Animation.AnimationId, function(p)
		local function runPass()
			local v3 = {
				{
					at = 0.7,
					run = function()
						fadeStaff(0, 0.35) -- inferred equivalent call
					end
				},
				{
					at = 5,
					run = function()
						fadeStaff(1, 0.35) -- inferred equivalent call
					end
				},
				{
					at = 0.9,
					run = function()
						setVfx(true) -- inferred equivalent call
					end
				},
				{
					at = 5.3,
					run = function()
						setVfx(false) -- inferred equivalent call
					end
				},
				{ at = 0, run = playSound }
			}

			table.sort(v3, function(a, b): boolean
				return a.at < b.at
			end)

			local timePosition = p.TimePosition

			for _, v4 in v3 do
				if v4.at <= timePosition then
					v4.run()
				else
					player:Delay(v4.at - timePosition, v4.run)
				end
			end
		end

		runPass()
		player.Maid:Mark(p.DidLoop:Connect(runPass))
	end)
end

return Animator