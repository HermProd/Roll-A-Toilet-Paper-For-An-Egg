-- Starts the player's side of the game and connects the pieces together.
local UI = require(script.Parent.UI)
local Hud = require(script.Parent.Hud)
local Meter = require(script.Parent.Meter)
local Rolls = require(script.Parent.Rolls)
local Results = require(script.Parent.Results)
local Menus = require(script.Parent.Menus)

Menus.Toast = Hud.Toast

-- The meter starting/stopping moves the camera behind your pad
Meter.OnCharge = function(info)
	if info then
		Menus.Close()
		Results.Close()
	end
	Rolls.PadCamera(info)
end

-- Big launches shake the camera
Meter.OnGrade = function(gradeName)
	if gradeName == "PERFECT!" then
		Rolls.Shake(1.2)
	elseif gradeName == "Excellent" then
		Rolls.Shake(0.6)
	end
end

-- Your roll's live numbers go to the HUD
Rolls.OnOwnUpdate = Hud.Update

-- Closing the results brings the camera back to you
Results.OnClose = function()
	Hud.HideLive()
	Rolls.FinishOwn()
end

UI.Root.Enabled = true
