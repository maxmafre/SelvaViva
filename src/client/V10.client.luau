-- SELVA VIVA V10 cliente: animacao quadrupede (andar/correr/idle), avisos pequenos no topo.
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local RunService=game:GetService("RunService")
local pl=Players.LocalPlayer
local remote=RS:WaitForChild("SelvaVivaV10",30)

local gui=Instance.new("ScreenGui") gui.Name="SelvaVivaV10Hud" gui.ResetOnSpawn=false
gui.Parent=pl:WaitForChild("PlayerGui")
-- aviso pequeno no topo, some rapido (nada de escrita gigante no meio)
local aviso=Instance.new("TextLabel")
aviso.AnchorPoint=Vector2.new(0.5,0) aviso.Position=UDim2.new(0.5,0,0,8)
aviso.Size=UDim2.fromOffset(320,28) aviso.BackgroundColor3=Color3.fromRGB(18,42,28)
aviso.BackgroundTransparency=0.25 aviso.TextColor3=Color3.fromRGB(255,240,200)
aviso.Font=Enum.Font.GothamBold aviso.TextSize=14 aviso.Text="" aviso.Visible=false aviso.Parent=gui
Instance.new("UICorner",aviso).CornerRadius=UDim.new(0,10)
local avisoSeq=0
local function mostrarAviso(txt)
	avisoSeq+=1 local meu=avisoSeq
	aviso.Text=tostring(txt) aviso.Visible=true
	task.delay(2.5,function() if avisoSeq==meu then aviso.Visible=false end end)
end
pl:SetAttribute("MostrarAvisoV10",0)
-- outros scripts chamam via atributo compartilhado no PlayerGui? usa BindableEvent local
local bind=Instance.new("BindableEvent") bind.Name="AvisoV10" bind.Parent=gui
bind.Event:Connect(mostrarAviso)
if remote then remote.OnClientEvent:Connect(function(acao,txt)
	if acao=="Aviso" then mostrarAviso(txt) end
end) end

-- botoes pequenos no topo-esquerda, longe do analogico (canto inferior esquerdo livre)
local function botao(texto,y,cor)
	local b=Instance.new("TextButton")
	b.Position=UDim2.fromOffset(10,y) b.Size=UDim2.fromOffset(104,36)
	b.BackgroundColor3=cor b.TextColor3=Color3.new(1,1,1) b.Text=texto
	b.Font=Enum.Font.GothamBlack b.TextSize=15 b.Parent=gui
	Instance.new("UICorner",b).CornerRadius=UDim.new(0,10)
	return b
end
local btnLobby=botao("Lobby",70,Color3.fromRGB(18,42,28))
btnLobby.Activated:Connect(function()
	if remote then remote:FireServer("VoltarLobby") end
	local lobbyGui=pl.PlayerGui:FindFirstChild("SelvaVivaLobby")
	local frame=lobbyGui and lobbyGui:FindFirstChildOfClass("Frame")
	if frame then frame.Visible=true end
end)
local btnJogar=botao("JOGAR",112,Color3.fromRGB(35,140,60))
btnJogar.Activated:Connect(function()
	if remote then remote:FireServer("Jogar") end
	local lobbyGui=pl.PlayerGui:FindFirstChild("SelvaVivaLobby")
	local frame=lobbyGui and lobbyGui:FindFirstChildOfClass("Frame")
	if frame then frame.Visible=false end
end)

-- animacao do animal: patas alternadas, corpo balanca, cabeca, cauda, orelhas, asas
local juntas={} local modeloAtual=nil
local function coletar(char)
	juntas={} modeloAtual=nil
	local modelo=char and char:FindFirstChild("AnimalV10")
	if not modelo then return end
	modeloAtual=modelo
	for _,a in ipairs(modelo:GetDescendants()) do
		if a:IsA("Motor6D") then
			if not juntas[a.Name] then juntas[a.Name]={} end
			table.insert(juntas[a.Name],{m=a,c0=a.C0})
		end
	end
end
local fase=0
RunService.RenderStepped:Connect(function(dt)
	local char=pl.Character if not char then return end
	local modelo=char:FindFirstChild("AnimalV10")
	if modelo~=modeloAtual then coletar(char) end
	if not modeloAtual then return end
	-- humano invisivel tambem no cliente (acessorios que carregam depois)
	for _,a in ipairs(char:GetDescendants()) do
		if (a:IsA("BasePart") or a:IsA("Decal")) and not a:FindFirstAncestor("AnimalV10") then
			if a:IsA("BasePart") then a.LocalTransparencyModifier=1 end
			a.Transparency=1
		end
	end
	local root=char:FindFirstChild("HumanoidRootPart")
	local hum=char:FindFirstChildOfClass("Humanoid")
	if not root or not hum then return end
	local vel=Vector3.new(root.AssemblyLinearVelocity.X,0,root.AssemblyLinearVelocity.Z).Magnitude
	local andar=math.clamp(vel/16,0,1.4)
	fase+=dt*(4+vel*0.55)*math.max(andar,0.001)
	local t=os.clock()
	local function aplicar(nome,rot)
		local lista=juntas[nome] if not lista then return end
		for _,j in ipairs(lista) do
			if j.m.Parent then j.m.C0=j.c0*rot end
		end
	end
	-- patas: diagonal alternada (FL+BR juntas, FR+BL juntas); correr = amplitude maior
	local amp=0.62*andar
	aplicar("LegFL",CFrame.Angles(math.sin(fase)*amp,0,0))
	aplicar("LegBR",CFrame.Angles(math.sin(fase)*amp,0,0))
	aplicar("LegFR",CFrame.Angles(math.sin(fase+math.pi)*amp,0,0))
	aplicar("LegBL",CFrame.Angles(math.sin(fase+math.pi)*amp,0,0))
	-- corpo: sobe/desce e inclina ao correr; respira parado
	local bob=math.sin(fase*2)*0.07*andar+math.sin(t*2)*0.02
	aplicar("BodyJoint",CFrame.new(0,bob,0)*CFrame.Angles(math.sin(fase*2)*0.035*andar,0,math.sin(fase)*0.02*andar))
	aplicar("HeadJoint",CFrame.new(0,math.sin(fase*2+0.6)*0.05*andar,0)*CFrame.Angles(math.sin(t*1.6)*0.04-0.08*andar,math.sin(t*0.7)*0.06*(1-math.min(andar,1)),0))
	aplicar("JawJoint",CFrame.Angles(andar>0.7 and 0.18 or 0,0,0))
	aplicar("TailJoint",CFrame.Angles(0,math.sin(t*(3+andar*5))*0.35,0))
	aplicar("EarJoint",CFrame.Angles(math.sin(fase*2)*0.08*andar,0,0))
	local voando=pl:GetAttribute("Voando")
	local asa=voando and math.sin(t*14)*0.7 or math.sin(t*2)*0.05
	aplicar("WingL",CFrame.Angles(0,0,asa))
	aplicar("WingR",CFrame.Angles(0,0,-asa))
end)
print("SELVA VIVA V10 cliente pronto")
