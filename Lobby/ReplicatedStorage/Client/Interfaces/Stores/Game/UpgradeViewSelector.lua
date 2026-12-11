local ReplicatedStorage = game:GetService("ReplicatedStorage")

local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local v = {
	"model",
	"tower",
	"enabled",
	"disabled",
	"level",
	"towerDisplayName",
	"golden",
	"damage",
	"cash",
	"spent",
	"target",
	"ammo",
	"maxAmmo",
	"ownerName",
	"locked",
	"path",
	"valid"
}

local function shallowCompareValues(buffs, buffs2) -- 1 equivalent call inferred from this helper
	if buffs == buffs2 then
		return true
	end

	if typeof(buffs) == "table" and typeof(buffs2) == "table" then
		return tbl.shallowCompare(buffs, buffs2)
	end

	return false
end

local function deepCompareValues(options, options2) -- 1 equivalent call inferred from this helper
	if options == options2 then
		return true
	end

	if typeof(options) == "table" and typeof(options2) == "table" then
		return tbl.deepCompare(options, options2)
	end

	return false
end

local UpgradeViewSelector = {}

function UpgradeViewSelector.select(data)
	return {
		model = data.model,
		tower = data.tower,
		enabled = data.enabled,
		disabled = data.disabled,
		level = data.level,
		towerDisplayName = data.towerDisplayName,
		golden = data.golden,
		damage = data.damage,
		cash = data.cash,
		spent = data.spent,
		target = data.target,
		ammo = data.ammo,
		maxAmmo = data.maxAmmo,
		ownerName = data.ownerName,
		buffs = data.buffs,
		options = data.options,
		locked = data.locked,
		path = data.path,
		valid = data.valid
	}
end

function UpgradeViewSelector.isEqual(p, p2): boolean
	for _, v2 in v do
		if p[v2] ~= p2[v2] then
			return false
		end
	end

	if not shallowCompareValues(p.buffs, p2.buffs) then -- inferred equivalent call
		return false
	end

	if deepCompareValues(p.options, p2.options) then -- inferred equivalent call
		return true
	end

	return false
end

return UpgradeViewSelector