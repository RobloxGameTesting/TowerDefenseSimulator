require(script.Parent.Parent:WaitForChild("luau-polyfill"))

local GetChangedFilesPromise = {}

require(script.Parent.Parent:WaitForChild("jest-types"))

function GetChangedFilesPromise.default(_, _): nil
	return nil
end

return GetChangedFilesPromise