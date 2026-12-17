--- Default keybinds. Each profile has categories, each category has actions.
--- Use Enum.KeyCode.None for an action that has no key yet.
return {
	["Keyboard"] = {
		["Movement"] = {
			["Sprint"] = Enum.KeyCode.LeftShift,
			["Crouch"] = Enum.KeyCode.C,
			["Dash"] = Enum.KeyCode.Q,
		},

		["Animation"] = {
			["Wave"] = Enum.KeyCode.Z,
			["Point"] = Enum.KeyCode.X,
			["Sit"] = Enum.KeyCode.None,
		},

		["Tool"] = {
			-- Both on E on purpose, both actions fire
			["Interact"] = Enum.KeyCode.E,
			["Pick Up"] = Enum.KeyCode.E,
		},

		["Interface"] = {
			["Backpack"] = Enum.KeyCode.Tab,
			["Tool 1"] = Enum.KeyCode.One,
			["Tool 2"] = Enum.KeyCode.Two,
			["Tool 3"] = Enum.KeyCode.Three,
		},
	},

	["Controller"] = {
		["Movement"] = {
			["Sprint"] = Enum.KeyCode.ButtonL3,
			["Crouch"] = Enum.KeyCode.ButtonR3,
			["Dash"] = Enum.KeyCode.ButtonR1,
		},

		["Animation"] = {
			["Wave"] = Enum.KeyCode.DPadLeft,
			["Point"] = Enum.KeyCode.DPadRight,
		},

		["Tool"] = {
			["Interact"] = Enum.KeyCode.ButtonX,
			["Pick Up"] = Enum.KeyCode.ButtonX,
		},

		["Interface"] = {
			["Backpack"] = Enum.KeyCode.ButtonY,
		},
	},
}
