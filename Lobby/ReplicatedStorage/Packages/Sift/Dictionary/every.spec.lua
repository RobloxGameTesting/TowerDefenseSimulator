return function()
	local every = require(script.Parent.every)

	it("should return true if all elements match the predicate", function()
		expect(every({ hello = "world", goodbye = "world" }, function(p): boolean
			return p == "world"
		end)).to.equal(true)
	end)

	it("should return false if any elements do not match the predicate", function()
		expect(every({ hello = "world", goodbye = "world" }, function(p): boolean
			return p == "hello"
		end)).to.equal(false)
	end)
end