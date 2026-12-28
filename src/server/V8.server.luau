-- SELVA VIVA V8: missoes, voo da arara, visual, expansao do mapa e aparencia por animal.
-- Base: V6 do Nexo (mapa/fauna) + V7 (lobby/economia). Modelos mesh bonitos seguem em producao;
-- a aparencia abaixo e temporaria (cor/escala/acessorios simples) e nao finge ser mesh final.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local Marketplace = game:GetService("MarketplaceService")

-- GamePasses configuraveis: preencher IDs reais quando Max criar. 0 = desativado.
local GAMEPASSES = {
	Explorador = 0, -- preco sugerido 49 Robux
	Guardiao = 0, -- preco sugerido 99 Robux
	Raposa = 0,
	Onca = 0,
}

local remote = RS:FindFirstChild("SelvaVivaV8") or Instance.new("RemoteEvent")
remote.Name = "SelvaVivaV8"
remote.Parent = RS

-- Visual: luz quente, neblina leve e pos-processamento suave
pcall(function()
	Lighting.ClockTime = 10.5
	Lighting.Brightness = 2.2
	Lighting.Ambient = Color3.fromRGB(90, 110, 90)
	Lighting.OutdoorAmbient = Color3.fromRGB(140, 160, 140)
	Lighting.FogColor = Color3.fromRGB(170, 210, 190)
	Lighting.FogStart = 400
	Lighting.FogEnd = 1600
	local atmo = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
	atmo.Density = 0.25
	atmo.Color = Color3.fromRGB(200, 230, 210)
	atmo.Parent = Lighting
	local cc = Lighting:FindFirstChildOfClass("ColorCorrectionEffect") or Instance.new("ColorCorrectionEffect")
	cc.Saturation = 0.15
	cc.Contrast = 0.05
	cc.Parent = Lighting
	local bloom = Lighting:FindFirstChildOfClass("BloomEffect") or Instance.new("BloomEffect")
	bloom.Intensity = 0.35
	bloom.Size = 24
	bloom.Threshold = 0.85
	bloom.Parent = Lighting
end)

-- Expansao visual do mapa: anel de montanhas e arvores gigantes alem do limite V6 (1280),
-- empurrando a sensacao de mundo para ~1920. Decorativo e ancorado, sem tocar no terreno V6.
task.spawn(function()
	local mapa = workspace:WaitForChild("SelvaViva_Mapa", 60)
	if not mapa then return end
	if mapa:FindFirstChild("ExpansaoV8") then return end
	local pasta = Instance.new("Folder")
	pasta.Name = "ExpansaoV8"
	pasta.Parent = mapa
	local rng = Random.new(808)
	for i = 1, 90 do
		local ang = (i / 90) * math.pi * 2
		local raio = rng:NextNumber(820, 960)
		local x, z = math.cos(ang) * raio, math.sin(ang) * raio
		local altura = rng:NextNumber(120, 260)
		local montanha = Instance.new("Part")
		montanha.Name = "MontanhaV8"
		montanha.Anchored = true
		montanha.CanCollide = true
		montanha.Material = Enum.Material.Rock
		montanha.Color = Color3.fromRGB(105, 115, 110)
		montanha.Size = Vector3.new(rng:NextNumber(160, 260), altura, rng:NextNumber(160, 260))
		montanha.CFrame = CFrame.new(x, altura / 2 - 10, z) * CFrame.Angles(0, rng:NextNumber(0, 3), 0)
		montanha.Parent = pasta
		local neve = Instance.new("Part")
		neve.Anchored = true
		neve.CanCollide = false
		neve.Material = Enum.Material.Snow
		neve.Color = Color3.fromRGB(240, 248, 255)
		neve.Size = Vector3.new(montanha.Size.X * 0.45, 18, montanha.Size.Z * 0.45)
		neve.CFrame = CFrame.new(x, altura - 12, z)
		neve.Parent = pasta
	end
	for _ = 1, 140 do
		local ang = rng:NextNumber(0, math.pi * 2)
		local raio = rng:NextNumber(700, 820)
		local x, z = math.cos(ang) * raio, math.sin(ang) * raio
		local tronco = Instance.new("Part")
		tronco.Anchored = true
		tronco.Material = Enum.Material.Wood
		tronco.Color = Color3.fromRGB(96, 64, 40)
		tronco.Size = Vector3.new(6, rng:NextNumber(50, 90), 6)
		tronco.CFrame = CFrame.new(x, tronco.Size.Y / 2, z)
		tronco.Parent = pasta
		local copa = Instance.new("Part")
		copa.Shape = Enum.PartType.Ball
		copa.Anchored = true
		copa.CanCollide = false
		copa.Material = Enum.Material.Grass
		copa.Color = Color3.fromRGB(rng:NextInteger(35, 70), rng:NextInteger(120, 170), rng:NextInteger(45, 80))
		local d = rng:NextNumber(38, 64)
		copa.Size = Vector3.new(d, d * 0.75, d)
		copa.CFrame = CFrame.new(x, tronco.Size.Y + d * 0.3, z)
		copa.Parent = pasta
	end
	print("SELVA VIVA V8 expansao do mapa pronta")
end)

-- Aparencia temporaria por animal: cor do corpo, escala e orelhas/cauda simples.
local APARENCIA = {
	Lobo = { cor = Color3.fromRGB(120, 120, 130), escala = 1 },
	Coelho = { cor = Color3.fromRGB(230, 225, 220), escala = 0.7 },
	Capivara = { cor = Color3.fromRGB(150, 105, 70), escala = 0.95 },
	Veado = { cor = Color3.fromRGB(175, 130, 90), escala = 1.1 },
	Raposa = { cor = Color3.fromRGB(215, 110, 45), escala = 0.9 },
	Arara = { cor = Color3.fromRGB(40, 110, 220), escala = 0.75 },
	Onca = { cor = Color3.fromRGB(225, 175, 70), escala = 1.15 },
}

local function aplicarAparencia(pl)
	local char = pl.Character
	if not char then return end
	local animal = pl:GetAttribute("AnimalAtual") or "Lobo"
	local info = APARENCIA[animal] or APARENCIA.Lobo
	for _, parte in ipairs(char:GetDescendants()) do
		if parte:IsA("BasePart") and parte.Name ~= "HumanoidRootPart" then
			parte.Color = info.cor
		end
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum then
		pcall(function()
			local s = hum:FindFirstChild("BodyHeightScale")
			if s then s.Value = info.escala end
			local w = hum:FindFirstChild("BodyWidthScale")
			if w then w.Value = info.escala end
		end)
	end
	local cabeca = char:FindFirstChild("Head")
	if cabeca then
		for _, nome in ipairs({ "OrelhaV8E", "OrelhaV8D" }) do
			local antiga = cabeca:FindFirstChild(nome)
			if antiga then antiga:Destroy() end
		end
		if animal ~= "Arara" then
			for _, lado in ipairs({ -0.35, 0.35 }) do
				local orelha = Instance.new("Part")
				orelha.Name = lado < 0 and "OrelhaV8E" or "OrelhaV8D"
				orelha.Size = Vector3.new(0.25, animal == "Coelho" and 1.2 or 0.55, 0.15)
				orelha.Color = info.cor
				orelha.CanCollide = false
				orelha.Massless = true
				orelha.CFrame = cabeca.CFrame * CFrame.new(lado, 0.85, 0)
				orelha.Parent = cabeca
				local weld = Instance.new("WeldConstraint")
				weld.Part0 = cabeca
				weld.Part1 = orelha
				weld.Parent = orelha
			end
		end
	end
end

-- Missoes: visitar biomas (por posicao) e sobreviver. Recompensa em Folhas, validada no servidor.
local BIOMAS = {
	{ nome = "Selva", x = 0, z = 0, raio = 260, folhas = 40 },
	{ nome = "Rio", x = 0, z = -420, raio = 220, folhas = 60 },
	{ nome = "Cerrado", x = 460, z = 200, raio = 240, folhas = 80 },
	{ nome = "Pantanal", x = -460, z = 260, raio = 240, folhas = 80 },
	{ nome = "Montanhas", x = 0, z = 560, raio = 260, folhas = 120 },
}

local function folhasDe(pl)
	local ls = pl:FindFirstChild("leaderstats")
	return ls and ls:FindFirstChild("Folhas")
end

Players.PlayerAdded:Connect(function(pl)
	pl:SetAttribute("BiomasVisitados", "")
	pl:SetAttribute("Voando", false)
	pl.CharacterAdded:Connect(function()
		task.wait(1)
		aplicarAparencia(pl)
	end)
	task.spawn(function()
		while pl.Parent do
			task.wait(2)
			local char = pl.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if root then
				local visitados = pl:GetAttribute("BiomasVisitados") or ""
				for _, bioma in ipairs(BIOMAS) do
					local dx, dz = root.Position.X - bioma.x, root.Position.Z - bioma.z
					if dx * dx + dz * dz <= bioma.raio * bioma.raio
						and not string.find("," .. visitados .. ",", "," .. bioma.nome .. ",", 1, true) then
						pl:SetAttribute("BiomasVisitados", visitados == "" and bioma.nome or visitados .. "," .. bioma.nome)
						local folhas = folhasDe(pl)
						if folhas then folhas.Value += bioma.folhas end
						remote:FireClient(pl, "Missao", "Bioma " .. bioma.nome .. " descoberto! +" .. bioma.folhas .. " Folhas")
					end
				end
			end
		end
	end)
end)

-- Voo da arara: alterna com validacao (so Arara equipada), forca limitada no servidor.
local voos = {}
remote.OnServerEvent:Connect(function(pl, acao)
	if acao == "AlternarVoo" then
		if (pl:GetAttribute("AnimalAtual") or "") ~= "Arara" then
			remote:FireClient(pl, "Missao", "So a Arara pode voar. Desbloqueie no lobby.")
			return
		end
		local char = pl.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not root or not hum then return end
		if voos[pl] then
			voos[pl]:Destroy()
			voos[pl] = nil
			pl:SetAttribute("Voando", false)
			hum.PlatformStand = false
			remote:FireClient(pl, "Voo", false)
		else
			local att = Instance.new("Attachment")
			att.Parent = root
			local lv = Instance.new("LinearVelocity")
			lv.Attachment0 = att
			lv.MaxForce = 60000
			lv.VectorVelocity = Vector3.new(0, 14, 0)
			lv.RelativeTo = Enum.ActuatorRelativeTo.World
			lv.Parent = root
			voos[pl] = lv
			pl:SetAttribute("Voando", true)
			remote:FireClient(pl, "Voo", true)
			task.spawn(function()
				while voos[pl] == lv and pl.Parent and root.Parent do
					local direcao = hum.MoveDirection
					lv.VectorVelocity = Vector3.new(direcao.X * 34, 12, direcao.Z * 34)
					task.wait(0.15)
				end
				if voos[pl] == lv then
					lv:Destroy()
					voos[pl] = nil
					pl:SetAttribute("Voando", false)
				end
			end)
		end
	elseif acao == "AplicarAparencia" then
		aplicarAparencia(pl)
	elseif acao == "ChecarGamePass" then
		for nome, id in pairs(GAMEPASSES) do
			if id > 0 then
				local ok, owns = pcall(function()
					return Marketplace:UserOwnsGamePassAsync(pl.UserId, id)
				end)
				if ok and owns then
					pl:SetAttribute("GamePass_" .. nome, true)
				end
			end
		end
	end
end)

Players.PlayerRemoving:Connect(function(pl)
	if voos[pl] then voos[pl]:Destroy() end
	voos[pl] = nil
end)

print("SELVA VIVA V8 missoes/voo/visual pronta")
