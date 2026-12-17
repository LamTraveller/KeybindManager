# KeybindManager

A client-side keybind module for Roblox. It binds every action in a config with
ContextActionService and fires one signal, so your scripts listen for **actions**
("Sprint", "Wave") instead of raw keys.

- Keyboard and controller profiles, swapped automatically when the player changes device
- Rebinding at runtime (the old key is unbound right away)
- Saving and loading player keybinds as plain strings
- Optional on-screen buttons for mobile
- Turning single actions off and on, for example while a menu is open
- Several actions can share one key on purpose (input is passed on, so all of them fire)
- Invalid keys in saved data are skipped with a warning instead of breaking setup

## Setup

1. Put the `KeybindManager` folder in `ReplicatedStorage` (or build it with `rojo build -o KeybindManager.rbxm`).
2. Edit `KeybindsConfig.luau` with your own actions.
3. Call `Init()` once from a LocalScript.

To try it in Studio: `rojo serve test.project.json`, which also loads the example script.

## Usage

```lua
local keybindManager = require(ReplicatedStorage.KeybindManager)
keybindManager.Init()

keybindManager.signal:Connect(function(actionName, inputState, inputObject)
	if actionName == "Sprint" and inputState == Enum.UserInputState.Begin then
		-- start sprinting
	end
end)
```

## API

| Function | What it does |
| --- | --- |
| `Init(defaults?)` | Call once. Uses `KeybindsConfig` unless you pass your own defaults. |
| `signal` | Fires `(actionName, inputState, inputObject)` for every bound action. |
| `Load(settings?)` | Loads saved keybinds. `nil` loads the defaults. |
| `Rebind(actionName, key)` | Changes one action's key in the active profile. Returns `false` if the key or action is invalid. |
| `SetEnabled(actionName, enabled)` | Stops or resumes an action without unbinding it. |
| `SetTouchButton(actionName, enabled)` | Shows an on-screen button for the action on touch devices. |
| `GetKey(actionName)` | Returns the action's current `KeyCode`, or `nil`. |
| `Export()` | Returns all keybinds with keys as strings, ready for a DataStore. |

## Config format

```lua
return {
	["Keyboard"] = {
		["Movement"] = {
			["Sprint"] = Enum.KeyCode.LeftShift,
		},
	},
	["Controller"] = {
		["Movement"] = {
			["Sprint"] = Enum.KeyCode.ButtonL3,
		},
	},
}
```

Keys can be `Enum.KeyCode` values or their names as strings (`"LeftShift"`).
Use `Enum.KeyCode.None` for an action with no key yet (`Unknown` from older saves works too).

## Notes

Input only exists on the client, so this module runs on the client. If an action
affects other players (an emote others can see, an ability), send it to the server
with a RemoteEvent and check it there.

## Saving

The module doesn't save anything. Send `Export()` to the server, check it, and save it with your own data system. Load it back with `Load(saved)` on the next join.

If you add new actions later, make sure your data system fills them in for old saves (for example with ProfileStore's `Reconcile()`), or they won't be bound for those players.

## License

MIT. `GoodSignal.luau` is by stravant, also MIT.
