local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)

local function getBlurForView(p: string): number
	if
		p == "Hotbar"
		or p == "Crate"
		or p == "Music"
		or p == "ShopFocus"
		or p == "ShopModelFocus"
		or p == "Upgrades"
		or p == "Skills"
		or p == "TowerResearch"
		or p == ""
	then
		return 0
	end

	return 20
end

local signal, v = Charm.signal({
	blur = 0,
	blurSuppressed = false,
	currentView = "Hotbar",
	enabled = true,
	prompts = {}
})

local function setStateKey(p: string, p2) -- 4 equivalent calls inferred from this helper
	local v2 = signal()

	if v2[p] == p2 then
		return
	end

	local clone = table.clone(v2)
	clone[p] = p2
	v(clone)
end

local ViewStateStore = {}
ViewStateStore.getState = signal

function ViewStateStore.getBlur()
	return signal().blur
end

function ViewStateStore.getVisibleBlur()
	local v2 = signal()
	return if v2.enabled and not v2.blurSuppressed then v2.blur else 0
end

function ViewStateStore.getCurrentView()
	return signal().currentView
end

function ViewStateStore.getEnabled()
	return signal().enabled
end

function ViewStateStore.getPrompts()
	return signal().prompts
end

function ViewStateStore.setBlur(p: number)
	setStateKey("blur", p) -- inferred equivalent call
end

local v2 = 0

function ViewStateStore.suppressBlur()
	local flag = false
	v2 += 1
	setStateKey("blurSuppressed", true) -- inferred equivalent call
	return function()
		if flag then
			return
		end

		flag = true

		v2 -= 1

		if v2 == 0 then
			setStateKey("blurSuppressed", false) -- inferred equivalent call
		end
	end
end

function ViewStateStore.setEnabled(flag: boolean)
	setStateKey("enabled", flag) -- inferred equivalent call
end

function ViewStateStore.setView(currentView: string)
	local v3 = signal()
	local blur = (currentView == "Hotbar" or currentView == "Crate" or currentView == "Music" or currentView == "ShopFocus" or currentView == "ShopModelFocus" or currentView == "Upgrades" or currentView == "Skills" or currentView == "TowerResearch" or currentView == "")
		and 0
		or 20

	if v3.currentView == currentView and v3.blur == blur then
		return
	end

	local clone = table.clone(v3)
	clone.blur = blur
	clone.currentView = currentView
	v(clone)
end

function ViewStateStore.addPrompt(p, value: number?)
	local v3 = signal()
	local clone = table.clone(v3.prompts)

	if value then
		value = math.clamp(value, 1, #clone + 1)
		table.insert(clone, value, p)
	else
		table.insert(clone, p)
	end

	local clone2 = table.clone(v3)
	clone2.prompts = clone
	v(clone2)

	return value
end

function ViewStateStore.closePrompt(value: number?)
	local v3 = signal()
	local clone = table.clone(v3.prompts)
	table.remove(clone, value or 1)

	local clone2 = table.clone(v3)
	clone2.prompts = clone
	v(clone2)
end

return ViewStateStore