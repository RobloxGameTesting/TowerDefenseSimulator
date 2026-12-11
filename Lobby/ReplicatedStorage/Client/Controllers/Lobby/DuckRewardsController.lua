local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Cache = require(ReplicatedStorage.Client.Modules.Cache)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)

local ViewController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.ViewController)

local cache = Cache("Flags")
local cache2 = Cache("Inventory.Troops")

local function timeLeft(p: number) -- 1 equivalent call inferred from this helper
	local v = math.max(0, p + 230400 - os.time())

	if v > 86400 then
		return math.ceil(v / 86400) .. " days"
	end

	if v > 3600 then
		return math.ceil(v / 3600) .. " hours"
	end

	return math.ceil(v / 60) .. " minutes"
end

local function updateText(lock, p: number?) -- 4 equivalent calls inferred from this helper
	lock.Enabled = true

	if p then
		lock.Status.TextLabel.Visible = true
		lock.Status.Banner.Visible = true
		local textLabel = lock.Status.TextLabel
		textLabel.Text = timeLeft(p) -- inferred equivalent call
	else
		lock.Status.TextLabel.Visible = false
		lock.Status.Banner.Visible = false
		lock.Status.TextLabel.Text = ""
	end
end

local function toggle(folder, enabled: boolean)
	local highlight = folder:FindFirstChildOfClass("Highlight")

	if highlight then
		highlight.Enabled = not enabled
	end

	folder:SetAttribute("Enabled", enabled)

	if folder.PrimaryPart then
		folder.PrimaryPart.Prompt.Enabled = not enabled
	end

	for _, descendant in folder:GetDescendants() do
		if not (descendant:IsA("Beam") or descendant:IsA("ParticleEmitter") or descendant:IsA("BillboardGui") or descendant:IsA("SurfaceGui")) then
			continue
		end

		descendant.Enabled = enabled
	end
end

local function update()
	local value = cache:GetValue() or {}
	local value2 = cache2:GetValue() or {}

	local model = workspace:WaitForChild("DuckRewards"):WaitForChild("Model")
	local timers = model:WaitForChild("Timers")
	local v = { model:WaitForChild("First"), model:WaitForChild("Second"), model:WaitForChild("Third") }

	local firstDuckHuntWin = value.FirstDuckHuntWin
	local secondDuckHuntWin = value.SecondDuckHuntWin

	toggle(v[2], false)
	toggle(v[3], false)

	updateText(timers.Second.Lock) -- inferred equivalent call
	updateText(timers.Third.Lock) -- inferred equivalent call

	v[1].PrimaryPart.Prompt.Enabled = not value2.Biologist and firstDuckHuntWin == nil

	if firstDuckHuntWin then
		if os.time() - firstDuckHuntWin < 230400 then
			updateText(timers.Second.Lock, firstDuckHuntWin) -- inferred equivalent call
		else
			timers.Second.Lock.Enabled = false
			toggle(v[2], true)
		end
	end

	if secondDuckHuntWin then
		if os.time() - secondDuckHuntWin < 230400 then
			updateText(timers.Third.Lock, secondDuckHuntWin) -- inferred equivalent call
		else
			timers.Third.Lock.Enabled = false
			toggle(v[3], true)
		end
	end
end

local function init()
	local model = workspace:WaitForChild("DuckRewards"):WaitForChild("Model")
	local timers = model:WaitForChild("Timers")

	for k, v in { model:WaitForChild("First"), model:WaitForChild("Second"), model:WaitForChild("Third") } do
		local prompt = v.PrimaryPart.Prompt
		local lock = timers:WaitForChild(v.Name):WaitForChild("Lock")

		prompt.PromptShown:Connect(function()
			lock.Status.Visible = false
		end)

		prompt.PromptHidden:Connect(function()
			lock.Status.Visible = true
		end)

		prompt.Triggered:Connect(function()
			if k ~= 1 then
				NewNetwork.Channel("DuckRewards"):fireServer("Purchase", k)
				return
			end

			ViewController:getEmitter("Shop"):Emit("Select", "Gamepasses")
			ViewController:setView("Shop")
		end)
	end

	cache.Updated:Connect(update)
	cache2.Updated:Connect(update)

	cache:Get():andThen(update)
	cache2:Get():andThen(update)
end

task.spawn(init)

return nil