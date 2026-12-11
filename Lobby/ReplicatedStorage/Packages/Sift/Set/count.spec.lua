return function()
	local count = require(script.Parent.count)

	it("should count the number of values in a set", function()
		expect(count({ hello = true, world = true })).to.equal(2)
	end)

	it("should count the number of values in a set matching the predicate", function()
		expect(count({ hello = true, world = true }, function(p): boolean
			return p == "hello"
		end)).to.equal(1)
	end)
end