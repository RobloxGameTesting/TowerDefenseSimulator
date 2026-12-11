return function()
	local count = require(script.Parent.count)

	it("should return the number of elements in the given dictionary", function()
		local v = count({ hello = "world", goodbye = "world" })

		expect(v).to.equal(2)
	end)

	it("should return 0 for an empty dictionary", function()
		local v = count({})

		expect(v).to.equal(0)
	end)

	it("should return the number of elements matching the given predicate", function()
		local v = count({ hello = "world", goodbye = "world" }, function(_, p): boolean
			return p == "goodbye"
		end)

		expect(v).to.equal(1)
	end)
end