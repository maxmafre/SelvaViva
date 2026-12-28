-- SELVA VIVA V14: mesh sem esferas soltas.
-- Causa V13: V6 esconde tudo fora de "LoboVisual" e V10/cliente escondem tudo
-- fora de "AnimalV10"; a mesh caia no meio e sobravam as esferas procedurais.
-- Correcao: mesh dentro de AnimalV10 > LoboVisual (os dois filtros preservam),
-- limpeza continua dos modelos procedurais antigos, validacao escala/pivot,
-- NPCs V6/V11 tambem em mesh, fallback procedural visivel se a mesh falhar.
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local InsertService=game:GetService("InsertService")
local RunService=game:GetService("RunService")
local IDS={Lobo=80532898756142,Onca=82880355378204,Coelho=109273522300550,Veado=115878159052506,Capivara=132454964655528,Raposa=130091990227621,Arara=89908877630643}
local folder=RS:WaitForChild("SelvaViva_Meshes")
for nome,id in pairs(IDS) do
 if not folder:FindFirstChild(nome) then
  local ok,modelo=pcall(function() return InsertService:LoadAsset(id) end)
  if ok and modelo then modelo.Name=nome modelo.Parent=folder print("[V14] mesh carregada",nome)
  else warn("[V14] falhou LoadAsset",nome,tostring(modelo)) end
 end
end
local Art=require(RS:WaitForChild("SelvaViva_ArtV11"))

local function validar(v,especie)
 if not v or not v.g then return false end
 local n=0
 for _,p in ipairs(v.g:GetDescendants()) do
  if p:IsA("BasePart") then
   n+=1
   if not p:IsA("MeshPart") then return false end -- nada de esfera/peça solta
   p.Transparency=0 p.CanCollide=false p.CanTouch=false p.CanQuery=false p.Massless=true
  end
 end
 if n<8 then return false end
 local ok,cf,size=pcall(function() return v.g:GetBoundingBox() end)
 if not ok then return false end
 -- escala/pivot sãos: animal entre 1.5 e 9 studs de comprimento/altura
 if size.Z<1.5 or size.Z>9 or size.Y<0.8 or size.Y>7 or size.X>9 then
  warn("[V14] escala/pivot fora do esperado",especie,size) return false
 end
 return true
end

local visuais={} -- [player]=visual mesh
local function limparChar(char,manter)
 for _,a in ipairs(char:GetChildren()) do
  if a~=manter and (a.Name=="LoboVisual" or (a.Name=="AnimalV10" and a:GetAttribute("MeshV14")==nil)) then
   a:Destroy()
  end
 end
end
local function fallbackVisivel(char)
 -- mesh falhou: mantem procedural V10, mas garante visivel (V6 esconde fora de LoboVisual)
 local atual=char:FindFirstChild("AnimalV10")
 if atual then
  for _,p in ipairs(atual:GetDescendants()) do if p:IsA("BasePart") then p.Transparency=0 end end
 end
end
local function vestir(pl)
 local char=pl.Character if not char then return end
 local root=char:FindFirstChild("HumanoidRootPart") if not root then return end
 local especie=pl:GetAttribute("AnimalAtual") or "Lobo"
 if not IDS[especie] then especie="Lobo" end
 local atual=char:FindFirstChild("AnimalV10")
 if atual and atual:GetAttribute("MeshV14")==especie then
  limparChar(char,atual)
  for _,p in ipairs(atual:GetDescendants()) do if p:IsA("BasePart") then p.Transparency=0 end end
  return
 end
 if not Art.Ready(especie) then limparChar(char,nil) fallbackVisivel(char) return end
 -- wrapper AnimalV10 > LoboVisual: preservado pelos filtros V6 e V10/cliente
 local wrapper=Instance.new("Model") wrapper.Name="AnimalV10"
 wrapper:SetAttribute("Especie",especie) wrapper:SetAttribute("MeshV14",especie)
 wrapper.Parent=char
 local v=Art.Build(root,wrapper,especie,1.15,2.6,nil,false,false)
 if not validar(v,especie) then
  wrapper:Destroy() visuais[pl]=nil
  warn("[V14] mesh invalida, fallback procedural",especie)
  fallbackVisivel(char) return
 end
 limparChar(char,wrapper)
 visuais[pl]=v
 print("[V14] jogador virou mesh",especie)
end
local function ligar(pl)
 pl:GetAttributeChangedSignal("AnimalAtual"):Connect(function() task.defer(vestir,pl) end)
 pl.CharacterAdded:Connect(function() task.wait(0.6) vestir(pl) end)
 if pl.Character then task.defer(vestir,pl) end
end
Players.PlayerAdded:Connect(ligar)
for _,pl in ipairs(Players:GetPlayers()) do ligar(pl) end

-- NPCs: troca esferas V6/V11 por mesh ancorada seguindo a Raiz
local npcVisuais={} -- [model]={v=,root=,ultimaPos=,vel=}
local function vestirNPC(g)
 if npcVisuais[g] then return end
 local tipo=g:GetAttribute("Tipo") or g.Name
 if tipo=="LoboSelvagem" or tipo=="LoboCompanheiro" then tipo="Lobo" end
 if not IDS[tipo] or not Art.Ready(tipo) then return end
 local root=g:FindFirstChild("Raiz") or g.PrimaryPart
 if not root then return end
 local velho=g:FindFirstChild("LoboVisual") if velho then velho:Destroy() end
 local escala=tipo=="Coelho" and 0.8 or tipo=="Veado" and 1.0 or tipo=="Onca" and 1.15 or 0.95
 local altura=root.Position.Y -- substituido abaixo pela altura logica
 altura=tipo=="Veado" and 2.4 or tipo=="Coelho" and 1.05 or 2.2
 local v=Art.Build(root,g,tipo,escala,altura,nil,false,true)
 if validar(v,tipo) then npcVisuais[g]={v=v,root=root,pos=root.Position,vel=0}
 else if v and v.g then v.g:Destroy() end end
end
local function limparNPCsEsfera()
 local bio=workspace:FindFirstChild("BiodiversidadeV11")
 if bio then for _,a in ipairs(bio:GetChildren()) do
  if a:IsA("Model") and a.Name:sub(1,4)=="NPC_" then a:Destroy() end
 end end
 local mapa=workspace:FindFirstChild("SelvaViva_Mapa")
 local fauna=mapa and mapa:FindFirstChild("AnimaisVivos")
 if fauna then for _,g in ipairs(fauna:GetChildren()) do if g:IsA("Model") then vestirNPC(g) end end end
end

-- vitrine do lobby em mesh (sem procedural)
task.spawn(function()
 task.wait(4)
 local lobby=workspace:FindFirstChild("LobbyV10") if not lobby then return end
 for nome in pairs(IDS) do
  local vit=lobby:FindFirstChild("Vitrine_"..nome)
  if vit and Art.Ready(nome) then
   local cf,size=vit:GetBoundingBox()
   local base=Instance.new("Part") base.Name="RaizVitrine_"..nome base.Size=Vector3.new(0.1,0.1,0.1)
   base.Transparency=1 base.Anchored=true base.CanCollide=false base.CanQuery=false
   base.CFrame=CFrame.new(cf.Position.X,cf.Position.Y-size.Y/2,cf.Position.Z)
   base.Parent=lobby
   local v=Art.Build(base,lobby,nome,1.0,0,nil,false,true)
   if validar(v,nome) then v.g.Name="VitrineMesh_"..nome vit:Destroy()
   elseif v and v.g then v.g:Destroy() base:Destroy() end
  end
  local vm=lobby:FindFirstChild("VitrineMesh_"..nome)
  if vm then for _,p in ipairs(vm:GetDescendants()) do if p:IsA("BasePart") then p.Transparency=0 end end end
 end
end)

RunService.Heartbeat:Connect(function(dt)
 local t=os.clock()
 for pl,v in pairs(visuais) do
  if v.g.Parent and pl.Character then
   local root=pl.Character:FindFirstChild("HumanoidRootPart")
   local vel=root and Vector3.new(root.AssemblyLinearVelocity.X,0,root.AssemblyLinearVelocity.Z).Magnitude or 0
   local estado=vel>14 and "Correr" or vel>1 and "Andar" or "Idle"
   if (pl:GetAttribute("AnimalAtual") or "")=="Arara" and root and root.AssemblyLinearVelocity.Y>3 then estado="Voar" end
   pcall(Art.Animate,v,dt,t,vel,estado,false,false,false)
  end
 end
 for g,s in pairs(npcVisuais) do
  if not g.Parent or not s.root.Parent then npcVisuais[g]=nil
  else
   local vel=dt>0 and (s.root.Position-s.pos).Magnitude/dt or 0
   s.pos=s.root.Position
   pcall(Art.Animate,s.v,dt,t,math.min(vel,20),vel>1 and "Andar" or "Idle",false,false,false)
  end
 end
end)
-- rede de seguranca: nenhuma esfera procedural volta
while true do
 task.wait(0.5)
 for _,pl in ipairs(Players:GetPlayers()) do vestir(pl) end
 limparNPCsEsfera()
end
