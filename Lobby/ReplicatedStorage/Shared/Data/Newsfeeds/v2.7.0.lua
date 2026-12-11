local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ImageCaption = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.News.ImageCaption)

local function imageLabel(text, image) -- 5 equivalent calls inferred from this helper
	return function(layoutOrder, p)
		return ImageCaption({
			Transparency = p.Transparency,
			LayoutOrder = layoutOrder,
			Image = image,
			Text = text
		})
	end
end

local function gladiatorSkin(p) -- 8 equivalent calls inferred from this helper
	return { Type = "skin", Name = "Gladiator", Skin = p, Details = p }
end

local function yellowPoint(p)
	return `<font color="rgb(255,255,127)">• {p}</font>`
end

local function statLine(p, p2)
	return `<b>{p}:</b> {p2}`
end

local function itemChange(name, displayName, changes)
	return {
		Type = "ItemChange",
		Props = {
			Item = { Type = "tower", Name = name, DisplayName = displayName },
			Changes = changes
		}
	}
end

local v = {
	Type = "Log",
	Props = {
		HeaderName = "Gladiator Rework Has Arrived!",
		HeaderSubject = "You asked, and we heard you. Gladiator's rework is out for you all to play and enjoy right now.",
		Points = {
			"Gladiator is a melee tower focused on AOE that applies fire, and can also break out of stuns applied to him.",
			"Our goal with this Gladiator rework was to restore him to his former glory, while bringing him up to speed with our suite of other melee towers.",
			imageLabel(nil, 126931970480527), -- inferred equivalent call
			"In short, we kept everything you loved about him - and made him modern and relevant again."
		}
	}
}

local v2 = itemChange("Gladiator", nil, {
	{
		Title = "Level 0 Stats",
		Lines = {
			"<b>Price:</b> $525",
			"<b>Damage:</b> 5",
			"<b>Cooldown:</b> 0.95",
			"<b>Range:</b> 5.5",
			"<b>Max Hits:</b> 2",
			"<b>Parry Duration:</b> 0.75s",
			"<b>Detection:</b> Hidden"
		}
	},
	{
		Title = "Level 1: Arena Conditioning",
		Lines = {
			"<b>Cost:</b> $375",
			"<b>Damage:</b> 7",
			"<b>Cooldown:</b> 0.8",
			"<b>Range:</b> 5.5",
			"<b>Max Hits:</b> 2",
			"<b>Parry Duration:</b> 0.75s",
			"<b>Detection:</b> Hidden"
		}
	},
	{
		Title = "Level 2: Warrior's Call",
		Lines = {
			"<b>Cost:</b> $1,250",
			"<b>Damage:</b> 17",
			"<b>Cooldown:</b> 0.8",
			"<b>Range:</b> 5.5",
			"<b>Max Hits:</b> 2",
			"<b>Parry Duration:</b> 0.75s",
			"<b>War Cry Attack Speed Buff:</b> +65%",
			"<b>War Cry Duration:</b> 15s",
			"<b>War Cry Cooldown:</b> 30s",
			"<b>War Cry Attack Cooldown:</b> 1.5s",
			"<b>War Cry Range Multiplier:</b> 1.5x",
			"<b>Detection:</b> Hidden"
		}
	},
	{
		Title = "Level 3: Champion's Flame",
		Lines = {
			"<b>Cost:</b> $2,125",
			"<b>Damage:</b> 27",
			"<b>Cooldown:</b> 0.7",
			"<b>Range:</b> 6",
			"<b>Max Hits:</b> 5",
			"<b>Parry Duration:</b> 0.75s",
			"<b>War Cry Attack Speed Buff:</b> +65%",
			"<b>War Cry Duration:</b> 15s",
			"<b>War Cry Cooldown:</b> 30s",
			"<b>War Cry Attack Cooldown:</b> 1.5s",
			"<b>War Cry Range Multiplier:</b> 1.5x",
			"<b>Fire Aspect:</b> Enabled",
			"<b>Fire Aspect Cooldown:</b> 4s",
			"<b>Burn Damage:</b> 2",
			"<b>Burn Tick Rate:</b> 0.3s",
			"<b>Burn Duration:</b> 1.2s",
			"<b>Detection:</b> Hidden and Lead"
		}
	},
	{
		Title = "Level 4: Centurion",
		Lines = {
			"<b>Cost:</b> $6,200",
			"<b>Damage:</b> 57",
			"<b>Cooldown:</b> 0.7",
			"<b>Range:</b> 6",
			"<b>Max Hits:</b> 7",
			"<b>Parry Duration:</b> 0.75s",
			"<b>War Cry Attack Speed Buff:</b> +65%",
			"<b>War Cry Duration:</b> 15s",
			"<b>War Cry Cooldown:</b> 30s",
			"<b>War Cry Attack Cooldown:</b> 1.5s",
			"<b>War Cry Range Multiplier:</b> 1.5x",
			"<b>Fire Aspect:</b> Enabled",
			"<b>Fire Aspect Cooldown:</b> 3s",
			"<b>Burn Damage:</b> 4",
			"<b>Burn Tick Rate:</b> 0.3s",
			"<b>Burn Duration:</b> 1.2s",
			"<b>Detection:</b> Hidden and Lead"
		}
	},
	{
		Title = "Level 5: King of the Arena",
		Lines = {
			"<b>Cost:</b> $14,900",
			"<b>Damage:</b> 77",
			"<b>Cooldown:</b> 0.55",
			"<b>Range:</b> 6.5",
			"<b>Max Hits:</b> 10",
			"<b>Parry Duration:</b> 0.75s",
			"<b>War Cry Attack Speed Buff:</b> +65%",
			"<b>War Cry Duration:</b> 15s",
			"<b>War Cry Cooldown:</b> 30s",
			"<b>War Cry Attack Cooldown:</b> 1.5s",
			"<b>War Cry Range Multiplier:</b> 1.5x",
			"<b>Fire Aspect:</b> Enabled",
			"<b>Fire Aspect Cooldown:</b> 2s",
			"<b>Burn Damage:</b> 7",
			"<b>Burn Tick Rate:</b> 0.15s",
			"<b>Burn Duration:</b> 1.5s",
			"<b>Detection:</b> Hidden and Lead"
		}
	}
})

local v3 = {
	Type = "Log",
	Props = {
		HeaderName = "Updated Gladiator Skins",
		HeaderSubject = "Lord Sinister fans, we got you: Pumpkin Gladiator and his other iconic skins have received a major glow-up with this rework.",
		Points = { imageLabel(nil, 79719408333693) } -- inferred equivalent call
	}
}

local v4 = {
	Type = "Log",
	Props = {
		HeaderName = "Shop Revamp",
		HeaderSubject = "We're thrilled to release our updated Shop to you all.",
		Points = {
			"Our team has been wanting to address the state of shop for quite a while, so we hope you all have a better and easier time navigating through everything we have to offer.",
			imageLabel(nil, 107869329795828), -- inferred equivalent call
			"For countries with restricted loot box rules, crates are now presented with a clear view of which skin you'll get next upon your next crate opening.",
			imageLabel(nil, 112662183503937), -- inferred equivalent call
			"We wanted to simplify the way this information is presented for everyone, and look forward to hearing your thoughts!"
		}
	}
}

local v5 = {
	Type = "Log",
	Props = {
		HeaderName = "Looking Ahead:",
		HeaderSubject = "Frost Mode will be getting an update next week, most notably with the long-awaited Frost Champion.",
		Points = {
			"Alongside Frost Champion being added, we've also reworked a multitude of existing Frost enemies to help the game mode stand out more from the other survival modes.",
			"More enemies have a higher emphasis on targeting and attacking your towers.",
			"The Frost Hero and Frost Necromancer have received new tools to help the Frost Army push.",
			"We're excited for you all to get your hands on the updated Frost Mode next week.",
			imageLabel(nil, 71812438355834) -- inferred equivalent call
		}
	}
}
return {
	UpdateName = "Gladiator Rework",
	ImageId = 130987856808684,
	Sections = {
		{
			Name = "Update Log:",
			Content = {
				v,
				v2,
				v3,
				{
					Type = "Items",
					Props = {
						Minimize = 0.75,
						Items = {
							gladiatorSkin("Default"), -- inferred equivalent call
							gladiatorSkin("Demon"), -- inferred equivalent call
							gladiatorSkin("Pumpkin"), -- inferred equivalent call
							gladiatorSkin("Vigilante"), -- inferred equivalent call
							gladiatorSkin("Beach"), -- inferred equivalent call
							gladiatorSkin("Pirate"), -- inferred equivalent call
							gladiatorSkin("Galactic"), -- inferred equivalent call
							gladiatorSkin("Slugger") -- inferred equivalent call
						}
					}
				},
				v4,
				v5,
				{
					Type = "EventButton",
					Props = { eventId = "7088623956126728857" }
				}
			}
		}
	}
}