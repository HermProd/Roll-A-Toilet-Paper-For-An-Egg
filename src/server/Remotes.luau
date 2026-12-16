-- How the server and players' games talk. Everything a player sends is checked on the server: players
-- never decide their distance, grade, eggs or Sheets.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local folder = Instance.new("Folder")
folder.Name = "Remotes"
folder.Parent = ReplicatedStorage

local function make(className, name)
	local remote = Instance.new(className)
	remote.Name = name
	remote.Parent = folder
	return remote
end

return {
	Request = make("RemoteFunction", "Request"), -- player -> server: "Release", "CancelCharge", "Upgrade"... returns a result
	Profile = make("RemoteEvent", "Profile"), -- server -> player: your Sheets, levels, best distance, eggs
	Charge = make("RemoteEvent", "Charge"), -- server -> player: start the launch meter (or nil = stop it)
	Roll = make("RemoteEvent", "Roll"), -- server -> everyone: someone's roll was launched (everyone draws it)
	Result = make("RemoteEvent", "Result"), -- server -> player: how your run went (distance, egg, Sheets)
	Toast = make("RemoteEvent", "Toast"), -- server -> player: a short message
}
