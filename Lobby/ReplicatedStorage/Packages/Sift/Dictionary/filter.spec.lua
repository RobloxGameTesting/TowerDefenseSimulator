return function()
	local filter = require(script.Parent.filter)

	it("should return a copy of the given dictionary with only the elements that match the predicate", function()
		local v = { hello = "world", goodbye = "goodbye" }

		local v2 = filter(v, function(p): boolean
			return p == "world"
		end)

		expect(v2).to.be.a("table")
		expect(v2).never.to.equal(v)

		expect(v2.hello).to.equal("world")
	end)

	it("should not modify the original dictionary", function()
		local v = { hello = "world", goodbye = "goodbye" }

		local v2 = filter(v, function(p): boolean
			return p == "world"
		end)

		expect(v2).never.to.equal(v)

		expect(v.hello).to.equal("world")
		expect(v.goodbye).to.equal("goodbye")

		expect(v2.hello).to.equal("world")
	end)
end