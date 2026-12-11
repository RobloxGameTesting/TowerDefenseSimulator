local ChapterCollection = {}

function ChapterCollection.getSortedNumericKeys(items)
	local sortedNumericKeys = {}

	for k in items do
		table.insert(sortedNumericKeys, k)
	end

	table.sort(sortedNumericKeys)
	return sortedNumericKeys
end

function ChapterCollection.count(items)
	local count = 0

	for _ in items do
		count += 1
	end

	return count
end

return ChapterCollection