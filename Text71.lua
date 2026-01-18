--== NPC or DIE! - TELEPORT AUTO SOLO SI ERES LOBBY ==--
--== RAW / LOCAL ==--

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local HRP = Character:WaitForChild("HumanoidRootPart")

-- CONFIG
local TELEPORT_DELAY = 10
local RANGO_SHERIFF = 450

-- Objetos válidos
local Objetos = {}

-- ================= DETECTOR DE ROL =================

local function jugadorTieneTool(player)
	if player.Character then
		for _, v in ipairs(player.Character:GetChildren()) do
			if v:IsA("Tool") then
				return true
			end
		end
	end
	local backpack = player:FindFirstChild("Backpack")
	if backpack then
		for _, v in ipairs(backpack:GetChildren()) do
			if v:IsA("Tool") then
				return true
			end
		end
	end
	return false
end

local function sheriffCerca()
	if not HRP then return false end
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LocalPlayer and jugadorTieneTool(p) then
			if p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
				local dist = (HRP.Position - p.Character.HumanoidRootPart.Position).Magnitude
				if dist <= RANGO_SHERIFF then
					return true
				end
			end
		end
	end
	return false
end

local function soyLobby()
	if jugadorTieneTool(LocalPlayer) then
		return false
	end
	if sheriffCerca() then
		return false
	end
	return true
end

-- ================= OBJETOS =================

local function prepararParte(part)
	part.Transparency = 1
	part.CanCollide = false
end

local function prepararObjeto(obj)
	if obj:IsA("BasePart") then
		prepararParte(obj)
	end
	for _, d in pairs(obj:GetDescendants()) do
		if d:IsA("BasePart") then
			prepararParte(d)
		end
	end
end

local function esValido(obj)
	return
		((obj.Name == "ObbyEndPart" or obj.Name == "HardObbyEndPart")
			and obj.Parent and obj.Parent.Name == "Obby")
		or
		((obj.Name == "Base" or obj.Name == "NeonPurchasePad")
			and obj.Parent and obj.Parent.Name == "PurchasePad")
		or
		(obj.Name == "Part" and obj.Parent and obj.Parent.Name == "InvisibleWalls")
end

local function registrar(obj)
	if esValido(obj) and not Objetos[obj] then
		prepararObjeto(obj)
		Objetos[obj] = true
		print("Objeto registrado:", obj.Name)
	end
end

-- Escaneo inicial
for _, obj in pairs(Workspace:GetDescendants()) do
	registrar(obj)
end

Workspace.DescendantAdded:Connect(registrar)

-- Respawn seguro
LocalPlayer.CharacterAdded:Connect(function(char)
	Character = char
	HRP = Character:WaitForChild("HumanoidRootPart")
end)

-- ================= TELEPORT LOOP CON TOGGLE =================

-- Creamos la variable global para toggle
if _G.TeleportActivo == nil then
	_G.TeleportActivo = false
end

-- Cambiamos estado
_G.TeleportActivo = not _G.TeleportActivo

-- Loop del teleport
if _G.TeleportActivo then
	print("Teleport cada 10s ACTIVADO ✅")
	_G.TeleportLoop = task.spawn(function()
		while _G.TeleportActivo do
			task.wait(TELEPORT_DELAY)

			if HRP and soyLobby() then
				for obj in pairs(Objetos) do
					if obj and obj.Parent then
						if obj:IsA("BasePart") then
							obj.CFrame = HRP.CFrame + Vector3.new(0, 5, 0)
						end
						for _, d in pairs(obj:GetDescendants()) do
							if d:IsA("BasePart") then
								d.CFrame = HRP.CFrame + Vector3.new(0, 5, 0)
							end
						end
					end
				end
			end
		end
	end)
else
	-- Si ya estaba activo, lo desactivamos
	_G.TeleportActivo = false
	print("Teleport DESACTIVADO ❌")
end
