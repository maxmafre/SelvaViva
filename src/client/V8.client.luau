-- SELVA VIVA V8 cliente: HUD de missoes, botao de voo da arara e animacao procedural leve.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local pl = Players.LocalPlayer
local remote = RS:WaitForChild("SelvaVivaV8", 30)
local remoteV7 = RS:WaitForChild("SelvaVivaV7", 30)

local gui = Instance.new("ScreenGui")
gui.Name = "SelvaVivaV8Hud"
gui.ResetOnSpawn = false
gui.Parent = pl:WaitForChild("PlayerGui")

local aviso = Instance.new("TextLabel")
aviso.AnchorPoint = Vector2.new(0.5, 0)
aviso.Size = UDim2.fromOffset(320, 28)
aviso.Position = UDim2.new(0.5, 0, 0, 40)
aviso.BackgroundColor3 = Color3.fromRGB(18, 42, 28)
aviso.BackgroundTransparency = 0.25
aviso.TextColor3 = Color3.fromRGB(255, 230, 150)
aviso.TextSize = 14
aviso.Font = Enum.Font.GothamBold
aviso.Text = "" aviso.Visible = false
aviso.Parent = gui
Instance.new("UICorner", aviso).CornerRadius = UDim.new(0, 14)

local voar = Instance.new("TextButton")
voar.Size = UDim2.fromScale(0.18, 0.09)
voar.Position = UDim2.fromScale(0.8, 0.78)
voar.BackgroundColor3 = Color3.fromRGB(40, 110, 220)
voar.TextColor3 = Color3.new(1, 1, 1)
voar.Text = "VOAR"
voar.TextScaled = true
voar.Font = Enum.Font.GothamBlack
voar.Visible = false
voar.Parent = gui
Instance.new("UICorner", voar).CornerRadius = UDim.new(0, 16)
voar.Activated:Connect(function()
	if remote then remote:FireServer("AlternarVoo") end
end)

local function atualizarBotaoVoo()
	voar.Visible = (pl:GetAttribute("AnimalAtual") or "") == "Arara"
end
pl:GetAttributeChangedSignal("AnimalAtual"):Connect(function()
	atualizarBotaoVoo()
	if remote then remote:FireServer("AplicarAparencia") end
end)
atualizarBotaoVoo()

if remote then
	remote.OnClientEvent:Connect(function(acao, valor)
		if acao == "Missao" then
			aviso.Text = tostring(valor) aviso.Visible = true
			local meu = aviso.Text
			task.delay(2.5, function() if aviso.Text == meu then aviso.Visible = false end end)
		elseif acao == "Voo" then
			voar.Text = valor and "POUSAR" or "VOAR"
			aviso.Text = valor and "Voando! Use o joystick/WASD para guiar" or "Pousou"
		end
	end)
	remote:FireServer("ChecarGamePass")
end

-- Animacao do animal fica no V10.client (sem entortar o root).

-- Avisa o servidor para reaplicar aparencia quando equipar pelo lobby V7
if remoteV7 then
	remoteV7.OnClientEvent:Connect(function(acao)
		if acao == "Equipado" and remote then
			task.wait(0.3)
			remote:FireServer("AplicarAparencia")
			atualizarBotaoVoo()
		end
	end)
end
