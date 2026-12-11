local KingpinTooltips = {}

local function highlight(displayName: string) -- 3 equivalent calls inferred from this helper
	return `<font color="rgb(255,185,0)"><b>{displayName}</b></font>`
end

local function line(text: string) -- 16 equivalent calls inferred from this helper
	return { Text = text }
end

local function formatPercent(p: number) -- 1 equivalent call inferred from this helper
	local v = p * 100

	if v % 1 == 0 then
	end

	return `{v}%`
end

local v = {
	KingpinHenchman = {
		displayName = "Lackey",
		description = "Just a regular dude that shoots enemies with a submachine gun at a medium range.",
		spawnTime = 40
	},
	MoneyRunner = {
		displayName = "Money Runner",
		description = "Keep the change! Runs down the path and awards cash on death.",
		spawnTime = 45
	},
	KingpinBouncer = {
		displayName = "Bouncer",
		description = "Hits enemies with a bat at close range. His favorite three words are tussle, thwart, and thrash.",
		spawnTime = 40
	},
	KingpinHitman = {
		displayName = "Contractor",
		description = "Aims her sniper rifle before firing a powerful shot; no witnesses.",
		spawnTime = 80
	}
}

local v2 = { Gunner = "KingpinHenchman", Bouncer = "KingpinBouncer", Hitman = "KingpinHitman" }

local function getUnitData(p: string) -- 15 equivalent calls inferred from this helper
	return v[v2[p] or p] or { displayName = p, description = p }
end

function KingpinTooltips.unitSelection(data)
	local content = { line(data.description) } -- inferred equivalent call

	if data.spawnTime then
		table.insert(content, line(`Spawn Time: {data.spawnTime}s`)) -- inferred equivalent call
	end

	return { Header = data.name, Subject = "Unit", Content = content }
end

function KingpinTooltips.unlockNewUnitQueue(p: number?)
	local content = {}

	if p then
		table.insert(content, line(`Unlocks {p} unit queues.`)) -- inferred equivalent call
	else
		table.insert(content, line("Unlocks another unit queue.")) -- inferred equivalent call
	end

	return {
		ButtonText = `Unlock {"<font color=\"rgb(255,185,0)\"><b>Unit Queue</b></font>"}`,
		Header = "Unit Queue",
		Content = content
	}
end

function KingpinTooltips.unlockUnit(p: string, p2: number?)
	local unitData = getUnitData(p) -- inferred equivalent call
	local content = { line("Adds this unit to the Kingpin's selectable unit queues.") } -- inferred equivalent call

	local v3 = p2 or unitData.spawnTime

	if v3 then
		table.insert(content, line(`Spawn Time: {v3}s`)) -- inferred equivalent call
	end

	return {
		ButtonText = `Unlock {highlight(unitData.displayName)}`,
		Header = unitData.displayName,
		Content = content
	} -- inferred equivalent call
end

function KingpinTooltips.upgradeUnit(p: string, p2: number, p3: number, p4: number?)
	local unitData = getUnitData(p) -- inferred equivalent call
	local content = { line(`{unitData.displayName}: Level {p2} -> {p3}`) } -- inferred equivalent call

	local v3 = p4 or unitData.spawnTime

	if v3 then
		table.insert(content, line(`Spawn Time: {v3}s`)) -- inferred equivalent call
	end

	return {
		ButtonText = `Upgrade {highlight(unitData.displayName)}`,
		Header = "Unit Upgrade",
		Content = content
	} -- inferred equivalent call
end

function KingpinTooltips.upgradeSpawnTime(p: string, p2: number)
	local unitData = getUnitData(p) -- inferred equivalent call
	return {
		ButtonText = ("Upgrade %*"):format(highlight(unitData.displayName)), -- inferred equivalent call
		Header = "Spawn Time",
		Content = { line(`{unitData.displayName}: Spawn Time -> {p2}s`) } -- inferred equivalent call
	}
end

function KingpinTooltips.unlockBounty(p: number, p2: number?)
	local v3 = formatPercent(p) -- inferred equivalent call
	local content = {
		line("Marks an enemy for a cash reward when it dies."), -- inferred equivalent call
		line(`Reward: {v3} of enemy cash reward`) -- inferred equivalent call
	}

	if p2 then
		table.insert(content, line(`Cooldown: {p2}s`)) -- inferred equivalent call
	end

	return {
		ButtonText = `Unlock {"<font color=\"rgb(255,185,0)\"><b>Bounty</b></font>"}`,
		Header = "Ability",
		Content = content
	}
end

function KingpinTooltips.upgradeBounty(p: number, p2: number?)
	local v3 = KingpinTooltips.unlockBounty(p, p2)
	v3.ButtonText = `Upgrade {"<font color=\"rgb(255,185,0)\"><b>Bounty</b></font>"}`
	return v3
end

function KingpinTooltips.unlockBodyGuard(p: number, p2: number, p3: number)
	return {
		ButtonText = `Unlock {"<font color=\"rgb(255,185,0)\"><b>Body Guard</b></font>"}`,
		Header = "Passive",
		Content = {
			line("Dealing damage fills a meter that summons a nearby Body Guard."), -- inferred equivalent call
			line(`Body Guard Level: {p}`), -- inferred equivalent call
			line(`Damage Meter: {p2}`), -- inferred equivalent call
			line(`Unit Limit: {p3}`) -- inferred equivalent call
		}
	}
end

function KingpinTooltips.upgradeBodyGuard(p: number, p2: number, p3: number)
	local v3 = KingpinTooltips.unlockBodyGuard(p, p2, p3)
	v3.ButtonText = `Upgrade {"<font color=\"rgb(255,185,0)\"><b>Body Guard</b></font>"}`
	return v3
end

KingpinTooltips.UnitSelection = {
	Gunner = KingpinTooltips.unitSelection({
		name = (getUnitData("KingpinHenchman")).displayName, -- inferred equivalent call
		description = (getUnitData("KingpinHenchman")).description, -- inferred equivalent call
		spawnTime = (getUnitData("KingpinHenchman")).spawnTime -- inferred equivalent call
	}),
	MoneyRunner = KingpinTooltips.unitSelection({
		name = (getUnitData("MoneyRunner")).displayName, -- inferred equivalent call
		description = (getUnitData("MoneyRunner")).description, -- inferred equivalent call
		spawnTime = (getUnitData("MoneyRunner")).spawnTime -- inferred equivalent call
	}),
	Bouncer = KingpinTooltips.unitSelection({
		name = (getUnitData("KingpinBouncer")).displayName, -- inferred equivalent call
		description = (getUnitData("KingpinBouncer")).description, -- inferred equivalent call
		spawnTime = (getUnitData("KingpinBouncer")).spawnTime -- inferred equivalent call
	}),
	Hitman = KingpinTooltips.unitSelection({
		name = (getUnitData("KingpinHitman")).displayName, -- inferred equivalent call
		description = (getUnitData("KingpinHitman")).description, -- inferred equivalent call
		spawnTime = (getUnitData("KingpinHitman")).spawnTime -- inferred equivalent call
	})
}

return KingpinTooltips