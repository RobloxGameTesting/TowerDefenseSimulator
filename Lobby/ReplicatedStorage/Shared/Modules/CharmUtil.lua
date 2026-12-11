local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)
local CharmUtil = {}

function CharmUtil.set(p, p2, p3)
	if p[p2] == p3 then
		return p
	end

	local clone = table.clone(p)
	clone[p2] = p3

	return clone
end

function CharmUtil.deleteKey(p, p2)
	if not p[p2] then
		return p
	end

	local clone = table.clone(p)
	clone[p2] = nil

	return clone
end

function CharmUtil.merge(p, items)
	if not next(items) then
		return p
	end

	local clone = table.clone(p)

	for k, item in items do
		clone[k] = item
	end

	return clone
end

function CharmUtil.watch(callback, callback2)
	task.spawn(function()
		callback2(Charm.untracked(callback))
	end)

	return Charm.subscribe(callback, callback2)
end

return CharmUtil