return function()
	local flatten = require(script.Parent.flatten)

	it("should return a flattened dictionary", function()
		local v = flatten({
			hello = "world",
			goodbye = { yes = "no", no = "yes" }
		})

		expect(v).to.be.a("table")

		expect(v.hello).to.equal("world")
		expect(v.yes).to.equal("no")
		expect(v.no).to.equal("yes")
	end)

	it("should not flatten nested dictionaries if depth = 0", function()
		local v = {
			hello = "world",
			goodbye = { yes = "no", no = "yes" }
		}

		local v2 = flatten(v, 0)

		expect(v2).to.be.a("table")

		expect(v2.hello).to.equal("world")
		expect(v2.goodbye).to.equal(v.goodbye)
	end)

	it("should flatten as deeply as possible", function()
		local v = flatten({
			hello = "world",
			goodbye = {
				yes = "no",
				no = "yes",
				maybe = {
					maybe = "ok",
					okay = { experience = "roblox" }
				}
			}
		})

		expect(v).to.be.a("table")

		expect(v.hello).to.equal("world")
		expect(v.yes).to.equal("no")
		expect(v.no).to.equal("yes")
		expect(v.maybe).to.equal("ok")
		expect(v.experience).to.equal("roblox")
	end)
end