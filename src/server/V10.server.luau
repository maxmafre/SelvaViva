-- SELVA VIVA V10: jogador vira animal quadrupede de verdade, avatar humano escondido,
-- lobby fisico separado bonito (spawn, portal JOGAR, vitrine de animais, loja).
-- Base V6 do Nexo + V7/V8/V9. Modelo procedural caprichado (sem mesh externa ainda).
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local V, C, RGB = Vector3.new, CFrame.new, Color3.fromRGB

local remote = RS:FindFirstChild("SelvaVivaV10") or Instance.new("RemoteEvent")
remote.Name = "SelvaVivaV10" remote.Parent = RS

local LOBBY = V(0, 42, 920)
local ESPECIES = {
	Lobo     = {cor=RGB(105,112,122), claro=RGB(205,210,205), escuro=RGB(52,58,68),  s=1.0,  orelha="tri",  cauda=1.0},
	Coelho   = {cor=RGB(225,214,200), claro=RGB(250,245,238), escuro=RGB(150,130,115),s=0.72, orelha="longa",cauda=0.35},
	Capivara = {cor=RGB(150,105,70),  claro=RGB(190,150,105), escuro=RGB(105,72,45),  s=0.95, orelha="red",  cauda=0.15, focinhoLargo=true},
	Veado    = {cor=RGB(175,130,90),  claro=RGB(235,220,195), escuro=RGB(120,85,55),  s=1.12, orelha="tri",  cauda=0.4, chifre=true, pernaLonga=true},
	Raposa   = {cor=RGB(215,110,45),  claro=RGB(250,240,225), escuro=RGB(90,55,35),   s=0.9,  orelha="tri",  cauda=1.25, pontaBranca=true},
	Arara    = {cor=RGB(35,105,215),  claro=RGB(250,200,60),  escuro=RGB(20,60,140),  s=0.8,  orelha="nenhuma",cauda=1.3, bico=true, asa=true},
	Onca     = {cor=RGB(225,175,70),  claro=RGB(245,225,180), escuro=RGB(80,55,30),   s=1.08, orelha="red",  cauda=1.05, manchas=true},
}
local PRECOS = {Lobo=0,Coelho=150,Capivara=350,Veado=600,Raposa=900,Arara=1100,Onca=1600}

local function parte(pai,nome,tam,cor,cf,forma)
	local a = Instance.new("Part")
	a.Name=nome a.Size=tam a.Color=cor a.CFrame=cf
	a.Shape = forma or Enum.PartType.Ball
	a.Material = Enum.Material.SmoothPlastic
	a.Anchored=false a.CanCollide=false a.CanTouch=false a.CanQuery=false a.Massless=true
	a.Parent=pai
	return a
end

-- Constroi animal quadrupede. Se root~=nil, juntas Motor6D no root (jogador).
-- Se root==nil, pecas ancoradas em torno de origem (vitrine).
local function construirAnimal(especie, pai, root, origem)
	local e = ESPECIES[especie] or ESPECIES.Lobo
	local s = e.s*1.28
	local modelo = Instance.new("Model") modelo.Name = root and "AnimalV10" or ("Vitrine_"..especie)
	modelo.Parent = pai
	local baseCF = root and root.CFrame or origem
	local altura = root and 2.6 or 0 -- HRP fica ~2.6 acima do chao; animal montado abaixo dele
	local perna = e.pernaLonga and 1.55 or 1.25
	local corpoY = perna + 0.55
	local function cf(x,y,z,rx,ry,rz)
		return C(x*s,(y-altura)*s,z*s) * CFrame.Angles(math.rad(rx or 0),math.rad(ry or 0),math.rad(rz or 0))
	end
	local function node(nome,tam,cor,localCF,junta)
		local a = parte(modelo,nome,tam*s,cor,baseCF*localCF)
		if root then
			local m = Instance.new("Motor6D") m.Name = junta or nome
			m.Part0=root m.Part1=a m.C0=localCF m.Parent=a
		else
			a.Anchored=true
		end
		return a
	end
	-- corpo: torax, ancas, ombros, barriga clara, dorso escuro
	node("Corpo",V(1.5,1.25,2.6),e.cor,cf(0,corpoY,0),"BodyJoint")
	node("Ancas",V(1.42,1.2,1.45),e.cor,cf(0,corpoY-0.03,0.95),"BodyJoint")
	node("Ombros",V(1.6,1.45,1.3),e.cor,cf(0,corpoY+0.12,-0.85),"BodyJoint")
	node("Barriga",V(1.25,1.0,2.2),e.claro,cf(0,corpoY-0.32,-0.1),"BodyJoint")
	node("Dorso",V(1.15,0.55,2.7),e.escuro,cf(0,corpoY+0.48,0.1),"BodyJoint")
	if e.manchas then
		local rng=Random.new(7)
		for i=1,16 do
			local lado=i%2==0 and 1 or -1
			node("Mancha",V(0.12,0.3,0.34),e.escuro,cf(lado*0.72,corpoY+rng:NextNumber(-0.35,0.4),rng:NextNumber(-1.1,1.3),0,0,rng:NextNumber(-30,30)),"BodyJoint")
		end
	end
	-- pescoco e cabeca
	local cabY = corpoY + (e.pernaLonga and 1.15 or 0.72)
	node("Pescoco",V(1.05,1.25,1.15),e.cor,cf(0,corpoY+0.42,-1.25,18),"HeadJoint")
	node("Cabeca",V(1.3,1.1,1.35),e.cor,cf(0,cabY,-1.78),"HeadJoint")
	node("BochechaE",V(0.45,0.6,0.8),e.claro,cf(-0.5,cabY-0.15,-1.9,0,0,-13),"HeadJoint")
	node("BochechaD",V(0.45,0.6,0.8),e.claro,cf(0.5,cabY-0.15,-1.9,0,0,13),"HeadJoint")
	if e.bico then
		node("Bico",V(0.55,0.5,0.85),RGB(245,240,230),cf(0,cabY-0.08,-2.55,18),"HeadJoint")
		node("BicoBaixo",V(0.42,0.3,0.55),RGB(60,60,66),cf(0,cabY-0.38,-2.4),"JawJoint")
	else
		local fw = e.focinhoLargo and 1.0 or 0.8
		node("Focinho",V(fw,0.55,1.0),e.claro,cf(0,cabY-0.18,-2.42),"HeadJoint")
		node("Mandibula",V(fw*0.85,0.24,0.85),e.escuro,cf(0,cabY-0.42,-2.38),"JawJoint")
		node("Nariz",V(0.55,0.34,0.34),RGB(25,25,30),cf(0,cabY-0.1,-2.9),"HeadJoint")
	end
	for _,lado in ipairs({-1,1}) do
		node("Olho",V(0.27,0.27,0.22),RGB(240,181,56),cf(lado*0.47,cabY+0.14,-2.22),"HeadJoint")
		node("Pupila",V(0.13,0.17,0.12),RGB(15,15,18),cf(lado*0.47,cabY+0.14,-2.33),"HeadJoint")
		node("Brilho",V(0.06,0.06,0.06),RGB(255,255,255),cf(lado*0.51,cabY+0.2,-2.36),"HeadJoint")
		if e.orelha=="tri" then
			local orelha=node("Orelha",V(0.46,0.8,0.36),e.cor,cf(lado*0.47,cabY+0.72,-1.62,0,0,-lado*15),"EarJoint")
			orelha.Shape=Enum.PartType.Ball
			node("OrelhaDentro",V(0.24,0.48,0.16),e.escuro,cf(lado*0.47,cabY+0.7,-1.82),"EarJoint")
		elseif e.orelha=="longa" then
			node("Orelha",V(0.3,1.35,0.28),e.cor,cf(lado*0.3,cabY+0.95,-1.7,-10,0,-lado*12),"EarJoint")
			node("OrelhaDentro",V(0.16,1.0,0.13),RGB(235,170,165),cf(lado*0.3,cabY+0.93,-1.86,-10,0,-lado*12),"EarJoint")
		elseif e.orelha=="red" then
			node("Orelha",V(0.5,0.48,0.36),e.escuro,cf(lado*0.5,cabY+0.6,-1.66),"EarJoint")
			node("OrelhaDentro",V(0.28,0.28,0.15),e.claro,cf(lado*0.5,cabY+0.6,-1.83),"EarJoint")
		end
		if e.chifre then
			node("Chifre",V(0.15,1.15,0.16),RGB(180,160,120),cf(lado*0.3,cabY+0.95,-1.6,-15,0,-lado*20),"HeadJoint")
			node("ChifreRamo",V(0.12,0.6,0.13),RGB(180,160,120),cf(lado*0.52,cabY+1.1,-1.5,-38,0,-lado*38),"HeadJoint")
		end
		if e.asa then
			node("Asa",V(0.22,1.15,1.9),e.escuro,cf(lado*0.82,corpoY+0.25,0.15,8,0,lado*18),lado<0 and "WingL" or "WingR")
			node("AsaPonta",V(0.18,0.8,1.2),RGB(220,60,50),cf(lado*0.95,corpoY-0.25,0.75,14,0,lado*24),lado<0 and "WingL" or "WingR")
		end
	end
	-- cauda em segmentos
	local tc = e.cauda
	if tc > 0.2 then
		node("Cauda1",V(0.5,0.52,1.1*tc),e.cor,cf(0,corpoY+0.18,1.75,-16),"TailJoint")
		node("Cauda2",V(0.42,0.44,0.95*tc),e.cor,cf(0,corpoY+0.05,2.5*tc,18),"TailJoint")
		node("CaudaPonta",V(0.34,0.34,0.6*tc),e.pontaBranca and e.claro or e.escuro,cf(0,corpoY-0.18,3.05*tc,24),"TailJoint")
	else
		node("Cauda1",V(0.55,0.5,0.5),e.claro,cf(0,corpoY+0.1,1.65),"TailJoint")
	end
	-- 4 patas: coxa, canela, pe (juntas separadas p/ animacao)
	local posicoes = {{-0.54,-0.95,"LegFL"},{0.54,-0.95,"LegFR"},{-0.54,0.95,"LegBL"},{0.54,0.95,"LegBR"}}
	for _,p in ipairs(posicoes) do
		local x,z,junta = p[1],p[2],p[3]
		node("Coxa",V(0.46,perna*0.72,0.56),e.cor,cf(x,perna*0.72,z,z>0 and -10 or 7),junta)
		node("Canela",V(0.32,perna*0.68,0.38),e.escuro,cf(x,perna*0.34,z+0.07,z>0 and 10 or -5),junta)
		node("Pe",V(0.46,0.24,0.66),e.claro,cf(x,0.13,z-0.12),junta)
	end
	return modelo
end

local function esconderHumano(char)
	for _,a in ipairs(char:GetDescendants()) do
		if a:IsA("Accessory") then a:Destroy()
		elseif (a:IsA("BasePart") or a:IsA("Decal") or a:IsA("Texture"))
			and not a:FindFirstAncestor("AnimalV10") then
			a.Transparency = 1
			if a:IsA("BasePart") then a.CastShadow = false end
		end
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum then hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end
end

local function vestirAnimal(pl)
	local char = pl.Character if not char then return end
	local root = char:FindFirstChild("HumanoidRootPart") if not root then return end
	local especie = pl:GetAttribute("AnimalAtual") or "Lobo"
	if not ESPECIES[especie] then especie = "Lobo" end
	local atual = char:FindFirstChild("AnimalV10")
	if atual and atual:GetAttribute("Especie") == especie then esconderHumano(char) return end
	if atual then atual:Destroy() end
	local velho = char:FindFirstChild("LoboVisual") if velho then velho:Destroy() end
	local modelo = construirAnimal(especie, char, root, nil)
	modelo:SetAttribute("Especie", especie)
	esconderHumano(char)
end

-- ===== LOBBY FISICO =====
local function bloco(pai,nome,tam,cor,cf,material,forma,colide)
	local a = Instance.new("Part")
	a.Name=nome a.Size=tam a.Color=cor a.CFrame=cf
	a.Shape = forma or Enum.PartType.Block
	a.Material = material or Enum.Material.SmoothPlastic
	a.Anchored=true a.CanCollide = colide ~= false
	a.TopSurface=Enum.SurfaceType.Smooth a.BottomSurface=Enum.SurfaceType.Smooth
	a.Parent=pai
	return a
end
local function placa(pai,texto,pos,tam,corFundo)
	local p = bloco(pai,"Placa",tam or V(10,3,0.4),corFundo or RGB(24,60,38),C(pos),Enum.Material.Wood)
	local gui = Instance.new("SurfaceGui") gui.Face=Enum.NormalId.Front gui.Parent=p
	local t = Instance.new("TextLabel") t.Size=UDim2.fromScale(1,1) t.BackgroundTransparency=1
	t.Text=texto t.TextColor3=RGB(255,240,200) t.Font=Enum.Font.GothamBlack t.TextScaled=true t.Parent=gui
	local gui2 = gui:Clone() gui2.Face=Enum.NormalId.Back gui2.Parent=p
	return p
end

local lobby = workspace:FindFirstChild("LobbyV10")
if lobby then lobby:Destroy() end
lobby = Instance.new("Folder") lobby.Name="LobbyV10" lobby.Parent=workspace
local LY = LOBBY.Y
-- ilha: disco de grama, terra embaixo, caminho de pedra, praca central
bloco(lobby,"Ilha",V(4,120,120),RGB(86,160,74),C(LOBBY.X,LY-2,LOBBY.Z),Enum.Material.Grass,Enum.PartType.Cylinder)
	.CFrame = C(LOBBY.X,LY-2,LOBBY.Z)*CFrame.Angles(0,0,math.rad(90))
bloco(lobby,"Terra",V(16,96,96),RGB(120,86,55),C(LOBBY.X,LY-12,LOBBY.Z),Enum.Material.Ground,Enum.PartType.Cylinder)
	.CFrame = C(LOBBY.X,LY-12,LOBBY.Z)*CFrame.Angles(0,0,math.rad(90))
bloco(lobby,"Praca",V(0.4,34,34),RGB(196,178,140),C(LOBBY.X,LY+0.2,LOBBY.Z),Enum.Material.Sand,Enum.PartType.Cylinder)
	.CFrame = C(LOBBY.X,LY+0.2,LOBBY.Z)*CFrame.Angles(0,0,math.rad(90))
bloco(lobby,"CaminhoPortal",V(9,0.35,52),RGB(170,160,145),C(LOBBY.X,LY+0.18,LOBBY.Z-38),Enum.Material.Cobblestone)
bloco(lobby,"CaminhoLoja",V(44,0.35,8),RGB(170,160,145),C(LOBBY.X+34,LY+0.18,LOBBY.Z+18),Enum.Material.Cobblestone)
-- cerca em volta (segura o jogador na ilha)
for i=1,40 do
	local ang=(i/40)*math.pi*2
	local x,z=LOBBY.X+math.cos(ang)*57, LOBBY.Z+math.sin(ang)*57
	bloco(lobby,"Cerca",V(0.5,3.2,0.5),RGB(110,76,45),C(x,LY+1.6,z),Enum.Material.Wood)
	if i%2==0 then
		local ang2=((i+1)/40)*math.pi*2
		local mx,mz=LOBBY.X+math.cos(ang2)*57, LOBBY.Z+math.sin(ang2)*57
		local meio=V((x+mx)/2,LY+2.6,(z+mz)/2)
		local dist=(V(x,0,z)-V(mx,0,mz)).Magnitude
		bloco(lobby,"CercaTopo",V(dist,0.35,0.35),RGB(130,92,55),C(meio)*CFrame.Angles(0,-math.atan2(mz-z,mx-x),0),Enum.Material.Wood)
	end
end
-- arvores e lampioes
local rng=Random.new(1010)
for i=1,14 do
	local ang=rng:NextNumber(0,math.pi*2) local raio=rng:NextNumber(38,52)
	local x,z=LOBBY.X+math.cos(ang)*raio, LOBBY.Z+math.sin(ang)*raio
	if math.abs(x-LOBBY.X)>8 or z>LOBBY.Z-10 then
		bloco(lobby,"Tronco",V(11,2.2,2.2),RGB(96,64,40),C(x,LY+5.5,z),Enum.Material.Wood,Enum.PartType.Cylinder)
			.CFrame=C(x,LY+5.5,z)*CFrame.Angles(0,0,math.rad(90))
		for j=1,3 do
			bloco(lobby,"Copa",V(11-j*2,8-j,11-j*2),RGB(45+rng:NextInteger(0,25),130+rng:NextInteger(0,40),55),
				C(x+rng:NextNumber(-2,2),LY+13+j*2.4,z+rng:NextNumber(-2,2)),Enum.Material.Grass,Enum.PartType.Ball,false)
		end
	end
end
for _,pos in ipairs({{-14,-14},{14,-14},{-14,14},{14,14},{-6,-34},{6,-34}}) do
	local x,z=LOBBY.X+pos[1],LOBBY.Z+pos[2]
	bloco(lobby,"LampiaoPoste",V(0.5,7,0.5),RGB(70,55,40),C(x,LY+3.5,z),Enum.Material.Wood)
	local luz=bloco(lobby,"Lampiao",V(1.4,1.4,1.4),RGB(255,220,140),C(x,LY+7.4,z),Enum.Material.Neon,Enum.PartType.Ball,false)
	local pl2=Instance.new("PointLight") pl2.Color=RGB(255,220,160) pl2.Range=26 pl2.Brightness=1.4 pl2.Parent=luz
end
-- placa principal + fonte central
placa(lobby,"SELVA VIVA",V(LOBBY.X,LY+13,LOBBY.Z+24),V(26,5,0.6))
bloco(lobby,"ArcoE",V(1.2,13,1.2),RGB(110,76,45),C(LOBBY.X-12,LY+6.5,LOBBY.Z+24),Enum.Material.Wood)
bloco(lobby,"ArcoD",V(1.2,13,1.2),RGB(110,76,45),C(LOBBY.X+12,LY+6.5,LOBBY.Z+24),Enum.Material.Wood)
bloco(lobby,"FonteBase",V(1.6,11,11),RGB(150,150,155),C(LOBBY.X,LY+0.8,LOBBY.Z+6),Enum.Material.Concrete,Enum.PartType.Cylinder)
	.CFrame=C(LOBBY.X,LY+0.8,LOBBY.Z+6)*CFrame.Angles(0,0,math.rad(90))
bloco(lobby,"FonteAgua",V(0.5,9.4,9.4),RGB(70,180,230),C(LOBBY.X,LY+1.7,LOBBY.Z+6),Enum.Material.Glass,Enum.PartType.Cylinder,false)
	.CFrame=C(LOBBY.X,LY+1.7,LOBBY.Z+6)*CFrame.Angles(0,0,math.rad(90))
bloco(lobby,"FontePilar",V(1.4,5,1.4),RGB(150,150,155),C(LOBBY.X,LY+3.4,LOBBY.Z+6),Enum.Material.Concrete)
bloco(lobby,"FonteTopo",V(3.4,0.8,3.4),RGB(70,180,230),C(LOBBY.X,LY+6.2,LOBBY.Z+6),Enum.Material.Glass,Enum.PartType.Ball,false)
-- portal JOGAR (norte)
local portalPos = V(LOBBY.X, LY, LOBBY.Z-50)
bloco(lobby,"PortalPilarE",V(2,16,2),RGB(90,90,100),C(portalPos.X-6,LY+8,portalPos.Z),Enum.Material.Slate)
bloco(lobby,"PortalPilarD",V(2,16,2),RGB(90,90,100),C(portalPos.X+6,LY+8,portalPos.Z),Enum.Material.Slate)
bloco(lobby,"PortalTopo",V(15,2.4,2.4),RGB(90,90,100),C(portalPos.X,LY+16.5,portalPos.Z),Enum.Material.Slate)
placa(lobby,"JOGAR",V(portalPos.X,LY+13.2,portalPos.Z),V(11,3.2,0.5),RGB(35,120,55))
local portal = bloco(lobby,"PortalJogar",V(10,13,1),RGB(90,230,160),C(portalPos.X,LY+6.5,portalPos.Z),Enum.Material.Neon,Enum.PartType.Block,false)
portal.Transparency=0.35
local luzPortal=Instance.new("PointLight") luzPortal.Color=RGB(120,255,190) luzPortal.Range=34 luzPortal.Brightness=2 luzPortal.Parent=portal
-- vitrine de animais (oeste, em arco)
local ordem={"Lobo","Coelho","Capivara","Veado","Raposa","Arara","Onca"}
for i,especie in ipairs(ordem) do
	local ang = math.rad(150 + (i-1)*22)
	local x,z = LOBBY.X+math.cos(ang)*40, LOBBY.Z+math.sin(ang)*40
	bloco(lobby,"Pedestal",V(1.6,7,7),RGB(160,150,135),C(x,LY+0.8,z),Enum.Material.Concrete,Enum.PartType.Cylinder)
		.CFrame=C(x,LY+0.8,z)*CFrame.Angles(0,0,math.rad(90))
	local olhar = C(V(x,LY+1.6,z), V(LOBBY.X,LY+1.6,LOBBY.Z))
	construirAnimal(especie, lobby, nil, olhar)
	local preco = PRECOS[especie]
	local rotulo = bloco(lobby,"Rotulo",V(6,1.8,0.3),RGB(24,60,38),
		C(V(x,LY+5.6,z),V(LOBBY.X,LY+5.6,LOBBY.Z)),Enum.Material.Wood,Enum.PartType.Block,false)
	local gui=Instance.new("SurfaceGui") gui.Face=Enum.NormalId.Front gui.Parent=rotulo
	local t=Instance.new("TextLabel") t.Size=UDim2.fromScale(1,1) t.BackgroundTransparency=1
	t.Text=especie..(preco>0 and ("  "..preco.." Folhas") or "  Gratis")
	t.TextColor3=RGB(255,240,200) t.Font=Enum.Font.GothamBold t.TextScaled=true t.Parent=gui
end
placa(lobby,"ANIMAIS",V(LOBBY.X-30,LY+9,LOBBY.Z+30),V(13,3.4,0.5))
-- loja (leste): barraca com toldo e itens com prompt
local lojaPos=V(LOBBY.X+42,LY,LOBBY.Z+18)
bloco(lobby,"LojaBalcao",V(13,3,4),RGB(120,84,50),C(lojaPos.X,LY+1.5,lojaPos.Z),Enum.Material.WoodPlanks)
for _,dx in ipairs({-6,6}) do for _,dz in ipairs({-3,3}) do
	bloco(lobby,"LojaPoste",V(0.7,10,0.7),RGB(96,64,40),C(lojaPos.X+dx,LY+5,lojaPos.Z+dz),Enum.Material.Wood)
end end
for i=0,5 do
	bloco(lobby,"LojaToldo",V(2.6,0.35,9),i%2==0 and RGB(220,80,60) or RGB(250,245,235),
		C(lojaPos.X-6.5+i*2.6,LY+10.4,lojaPos.Z)*CFrame.Angles(math.rad(10),0,0),Enum.Material.Fabric,Enum.PartType.Block,false)
end
placa(lobby,"LOJA",V(lojaPos.X,LY+8,lojaPos.Z-3.4),V(9,2.8,0.5),RGB(160,70,40))
local ITENS={{nome="Fruta",preco=30,cor=RGB(230,70,60),x=-4},{nome="Mel",preco=60,cor=RGB(245,180,50),x=0},{nome="PenaVeloz",preco=120,cor=RGB(120,220,255),x=4}}
for _,item in ipairs(ITENS) do
	local p=bloco(lobby,"Item_"..item.nome,V(1.5,1.5,1.5),item.cor,C(lojaPos.X+item.x,LY+3.9,lojaPos.Z),Enum.Material.SmoothPlastic,Enum.PartType.Ball,false)
	local prompt=Instance.new("ProximityPrompt")
	prompt.ActionText="Comprar "..item.preco.." Folhas" prompt.ObjectText=item.nome
	prompt.KeyboardKeyCode=Enum.KeyCode.E prompt.MaxActivationDistance=10 prompt.HoldDuration=0.2
	prompt.Parent=p
	prompt.Triggered:Connect(function(pl)
		local remoteV9=RS:FindFirstChild("SelvaVivaV9")
		-- reusa a logica de compra da V9 via atributo: chama direto aqui
		local ls=pl:FindFirstChild("leaderstats") local f=ls and ls:FindFirstChild("Folhas")
		if not f or f.Value<item.preco then remote:FireClient(pl,"Aviso","Folhas insuficientes") return end
		f.Value-=item.preco
		local hum=pl.Character and pl.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			if item.nome=="Fruta" then hum.Health=math.min(hum.MaxHealth,hum.Health+25)
			elseif item.nome=="Mel" then hum.Health=math.min(hum.MaxHealth,hum.Health+60)
			else hum.WalkSpeed+=4 end
		end
		remote:FireClient(pl,"Aviso",item.nome.." comprado!")
	end)
end

-- spawn no lobby + portal + voltar
local function irLobby(pl)
	local char=pl.Character local root=char and char:FindFirstChild("HumanoidRootPart")
	if root then root.CFrame=C(LOBBY.X,LY+5,LOBBY.Z+16)*CFrame.Angles(0,math.pi,0) root.AssemblyLinearVelocity=V(0,0,0) end
	pl:SetAttribute("NoLobby",true)
end
local function irMapa(pl)
	local mapa=workspace:FindFirstChild("SelvaViva_Mapa")
	local spawn=mapa and mapa:FindFirstChild("SpawnSelva")
	local char=pl.Character local root=char and char:FindFirstChild("HumanoidRootPart")
	if root and spawn then
		root.CFrame=spawn.CFrame*C(0,5,0) root.AssemblyLinearVelocity=V(0,0,0)
		pl:SetAttribute("NoLobby",false)
		remote:FireClient(pl,"Aviso","Boa caca!")
	end
end
local ultimoPortal={}
portal.Touched:Connect(function(hit)
	local pl=Players:GetPlayerFromCharacter(hit.Parent)
	if not pl then return end
	local agora=os.clock()
	if ultimoPortal[pl] and agora-ultimoPortal[pl]<3 then return end
	ultimoPortal[pl]=agora
	irMapa(pl)
end)
remote.OnServerEvent:Connect(function(pl,acao)
	if acao=="Jogar" then irMapa(pl)
	elseif acao=="VoltarLobby" then irLobby(pl) end
end)

Players.PlayerAdded:Connect(function(pl)
	pl:GetAttributeChangedSignal("AnimalAtual"):Connect(function() vestirAnimal(pl) end)
	pl.CharacterAdded:Connect(function(char)
		task.wait(0.4)
		vestirAnimal(pl)
		irLobby(pl)
		char.DescendantAdded:Connect(function(a)
			if not a:FindFirstAncestor("AnimalV10") then task.defer(esconderHumano,char) end
		end)
	end)
end)
for _,pl in ipairs(Players:GetPlayers()) do
	pl:GetAttributeChangedSignal("AnimalAtual"):Connect(function() vestirAnimal(pl) end)
	if pl.Character then vestirAnimal(pl) end
end
-- rede de seguranca: humano nunca reaparece, animal sempre presente
task.spawn(function()
	while true do
		task.wait(1)
		for _,pl in ipairs(Players:GetPlayers()) do
			if pl.Character then vestirAnimal(pl) end
		end
	end
end)
print("SELVA VIVA V10 animal+lobby fisico pronta")
