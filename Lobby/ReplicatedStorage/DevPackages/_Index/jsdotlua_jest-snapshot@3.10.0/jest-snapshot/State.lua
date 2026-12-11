local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local err = luaupolyfill.Error

local object = luaupolyfill.Object
local set = luaupolyfill.Set

require(script.Parent.Parent:WaitForChild("jest-types"))

require(script.Parent:WaitForChild("PrettyFormat"))

local utils = require(script.Parent:WaitForChild("utils"))
local addExtraLineBreaks = utils.addExtraLineBreaks
local getSnapshotData = utils.getSnapshotData
local keyToTestName = utils.keyToTestName
local removeExtraLineBreaks = utils.removeExtraLineBreaks

local saveSnapshotFile = utils.saveSnapshotFile
local serialize = utils.serialize
local testNameToKey = utils.testNameToKey

require(script.Parent:WaitForChild("types"))

local class = {}
class.__index = class

function class.new(snapshotPath, data)
	local snapshotData = getSnapshotData(snapshotPath.getInstance(), data.updateSnapshot)

	local data2 = snapshotData.data
	return (setmetatable({
		_snapshotPath = snapshotPath,
		_initialData = data2,
		_snapshotData = data2,
		_dirty = snapshotData.dirty,
		_inlineSnapshots = {},
		_uncheckedKeys = set.new(object.keys(data2)),
		_counters = {},
		_index = 0,
		expand = data.expand or false,
		added = 0,
		matched = 0,
		unmatched = 0,
		_updateSnapshot = data.updateSnapshot,
		updated = 0,
		_snapshotFormat = data.snapshotFormat
	}, class))
end

function class:markSnapshotsAsCheckedForTest(p: string)
	for _, uncheckedKey in self._uncheckedKeys do
		if keyToTestName(uncheckedKey) == p then
			self._uncheckedKeys:delete(uncheckedKey)
		end
	end
end

function class:_addSnapshot(p: string, p2: string, p3)
	self._dirty = true

	if p3.isInline then
		error(err("Jest-Roblox: inline snapshot testing is not currently supported"))
	else
		self._snapshotData[p] = p2
	end
end

function class:clear()
	self._snapshotData = self._initialData
	self._inlineSnapshots = {}
	self._counters = {}
	self._index = 0
	self.added = 0
	self.matched = 0
	self.unmatched = 0
	self.updated = 0
end

function class:save()
	local v = #object.keys(self._snapshotData) > 0
	local v2 = #self._inlineSnapshots > 0

	local v3 = { deleted = false, saved = false }

	if (self._dirty or self._uncheckedKeys.size > 0) and (v or v2) then
		if v and (self._dirty or self._updateSnapshot == "all") then
			saveSnapshotFile(self._snapshotData, self._snapshotPath.getPath())
		end

		if v2 then
			error(err("Jest-Roblox: inline snapshot testing is not currently supported"))
		end

		v3.saved = true
	elseif not v and self._snapshotPath.getInstance() ~= nil then
		if self._updateSnapshot == "all" then
			error("Jest-Roblox: You shouldn't reach this code path. Please file an issue at github.com/Roblox/jest-roblox-internal or in #jest-roblox")
		end

		v3.deleted = true
	end

	return v3
end

function class:getUncheckedCount()
	return self._uncheckedKeys.size or 0
end

function class:getUncheckedKeys()
	return array.from(self._uncheckedKeys)
end

function class:removeUncheckedKeys()
	if self._updateSnapshot == "all" and self._uncheckedKeys.size > 0 then
		self._dirty = true

		for _, uncheckedKey in self._uncheckedKeys do
			self._snapshotData[uncheckedKey] = nil
		end

		self._uncheckedKeys:clear()
	end
end

function class:match(data)
	local testName = data.testName
	local received = data.received

	local isInline = data.isInline
	local error_ = data.error_

	self._counters[testName] = (self._counters[testName] or 0) + 1
	local counter = self._counters[testName]
	local v

	if data.key then
		v = data.key
	else
		v = testNameToKey(testName, counter)
	end

	if not isInline or self._snapshotData[v] == nil then
		self._uncheckedKeys:delete(v)
	end

	local v2 = addExtraLineBreaks(serialize(received, nil, self._snapshotFormat))
	local v3 = nil

	if isInline then
		error(err("Jest-Roblox: inline snapshot testing is not currently supported"))
	else
		v3 = self._snapshotData[v]
	end

	local v4 = v3 == v2
	local v5 = v3 ~= nil
	local success, _ = pcall(function()
		require(self._snapshotPath.getInstance())
	end)

	if v4 and not isInline then
		self._snapshotData[v] = v2
	end

	if
		v5 and self._updateSnapshot == "all"
		or not (v5 and (isInline or success)) and (self._updateSnapshot == "new" or self._updateSnapshot == "all")
	then
		if self._updateSnapshot == "all" then
			if v4 then
				self.matched += 1
			else
				if v5 then
					self.updated += 1
				else
					self.added += 1
				end

				self:_addSnapshot(v, v2, { error = error_, isInline = isInline })
			end
		else
			self:_addSnapshot(v, v2, { error = error_, isInline = isInline })
			self.added += 1
		end

		return {
			actual = "",
			count = counter,
			expected = "",
			key = v,
			pass = true
		}
	else
		if v4 then
			self.matched += 1
			return {
				actual = "",
				count = counter,
				expected = "",
				key = v,
				pass = true
			}
		end

		self.unmatched += 1
		local expected

		if v3 then
			expected = removeExtraLineBreaks(v3)
		end

		return {
			actual = removeExtraLineBreaks(v2),
			count = counter,
			expected = expected,
			key = v,
			pass = false
		}
	end
end

function class:fail(p: string, _, p2: string)
	self._counters[p] = (self._counters[p] or 0) + 1
	local counter = self._counters[p]

	local selected = p2 or testNameToKey(p, counter)

	self._uncheckedKeys:delete(selected)
	self.unmatched += 1
	return selected
end

return { default = class }