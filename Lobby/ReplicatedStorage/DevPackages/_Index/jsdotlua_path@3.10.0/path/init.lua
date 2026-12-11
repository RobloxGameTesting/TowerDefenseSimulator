local path = require(script:WaitForChild("path"))
local path2 = path.Path

function makePathImpl()
	local pathImpl = path2.new()
	pathImpl:initialize("/", "/")
	return pathImpl
end

return { path = makePathImpl(), Path = path2 }