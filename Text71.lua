repeat task.wait() until game:IsLoaded()

--------------------------------------------------
-- TOGGLE
--------------------------------------------------
if getgenv().AUTO_LOBBY_OBBY then
	getgenv().AUTO_LOBBY_OBBY = false
	return
end

getgenv().AUTO_LOBBY_OBBY = true

--------------------------------------------------
-- SERVICIOS
--------------------------------------------------
local Players = game:GetService("Players")
local player = Players.LocalPlayer

--------------------------------------------------
-- URLS
--------------------------------------------------
local modo1 = "https://raw.githubusercontent.com/davidsebas348-hub/Modo-1/refs/heads/main/Auto%20obby.lua"
local modo2 = "https://raw.githubusercontent.com/davidsebas348-hub/DESYINC-NO-GUI-/refs/heads/main/Modo%202"

--------------------------------------------------
-- VARIABLES
--------------------------------------------------
local running = false

--------------------------------------------------
-- EJECUTAR SCRIPT
--------------------------------------------------
local function run(url)

	if not getgenv().AUTO_LOBBY_OBBY then return end

	pcall(function()
		loadstring(game:HttpGet(url))()
	end)

end

--------------------------------------------------
-- ESTADOS
--------------------------------------------------
local function isLobby()
	return player.Team and player.Team.Name == "Lobby"
end

local function isAlive()
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	return hum and hum.Health > 0
end

local function waitAlive()
	if isAlive() then return end
	player.CharacterAdded:Wait()
end

--------------------------------------------------
-- SECUENCIA
--------------------------------------------------
local function sequence()

	if not getgenv().AUTO_LOBBY_OBBY then return end
	if running then return end

	running = true

	task.spawn(function()

		if not isLobby() then
			running = false
			return
		end

		waitAlive()

		if not isLobby() then
			running = false
			return
		end

		run(modo2)
		task.wait(0.5)

		run(modo1)
		task.wait(1)

		run(modo2)

		running = false

	end)

end

--------------------------------------------------
-- EJECUTAR AL INICIO
--------------------------------------------------
if isLobby() then
	sequence()
end

--------------------------------------------------
-- CAMBIO DE TEAM
--------------------------------------------------
player:GetPropertyChangedSignal("Team"):Connect(function()

	if not getgenv().AUTO_LOBBY_OBBY then return end

	if isLobby() then
		task.wait(5)
		sequence()
	end

end)

--------------------------------------------------
-- RESPAWN
--------------------------------------------------
player.CharacterAdded:Connect(function()

	if not getgenv().AUTO_LOBBY_OBBY then return end

	if isLobby() then
		task.wait(5)
		sequence()
	end

end)
