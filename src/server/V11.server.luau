-- V11: lobby no chao, biodiversidade densa, NPCs visiveis perto do spawn.
local Players=game:GetService("Players")
local V,C,RGB=Vector3.new,CFrame.new,Color3.fromRGB
local LOBBY=V(0,42,920)
task.wait(2)
local velho=workspace:FindFirstChild("LobbyV10")
-- LobbyV10 agora fica no chao (V10 corrigido); remove qualquer resto no ceu
for _,a in ipairs(workspace:GetChildren()) do
 if a.Name=="LobbyV10" and velho and a~=velho then a:Destroy() end
end
local spawnLoc=workspace:FindFirstChildOfClass("SpawnLocation")
if spawnLoc then spawnLoc.CFrame=C(LOBBY.X,LOBBY.Y+1,LOBBY.Z+16) spawnLoc.Anchored=true end
local function irLobby(pl)
 local char=pl.Character local root=char and char:FindFirstChild("HumanoidRootPart")
 if root and pl:GetAttribute("NoLobby")~=false then
  root.CFrame=C(LOBBY.X,LOBBY.Y+5,LOBBY.Z+16)*CFrame.Angles(0,math.pi,0)
  root.AssemblyLinearVelocity=V(0,0,0) pl:SetAttribute("NoLobby",true)
 end
end
Players.PlayerAdded:Connect(function(pl)
 pl.CharacterAdded:Connect(function() task.wait(1) irLobby(pl) task.wait(2) irLobby(pl) end)
end)
for _,pl in ipairs(Players:GetPlayers()) do irLobby(pl) end

local mapa=workspace:WaitForChild("SelvaViva_Mapa",20)
local spawn=mapa and mapa:FindFirstChild("SpawnSelva")
local centro=spawn and spawn.Position or V(0,20,0)
local bio=workspace:FindFirstChild("BiodiversidadeV11")
if bio then bio:Destroy() end
bio=Instance.new("Folder") bio.Name="BiodiversidadeV11" bio.Parent=workspace
local rng=Random.new(1111)
local function parte(nome,tam,cor,pos,forma,mat)
 local a=Instance.new("Part") a.Name=nome a.Size=tam a.Color=cor a.CFrame=C(pos)
 a.Shape=forma or Enum.PartType.Ball a.Material=mat or Enum.Material.SmoothPlastic
 a.Anchored=true a.CanCollide=false a.CanQuery=false a.Parent=bio return a
end
local function chao(x,z)
 local params=RaycastParams.new() params.FilterType=Enum.RaycastFilterType.Include
 params.FilterDescendantsInstances={workspace.Terrain}
 local hit=workspace:Raycast(V(x,220,z),V(0,-440,0),params)
 return hit and hit.Position.Y or centro.Y
end
local coresFlor={RGB(255,90,120),RGB(255,200,60),RGB(180,120,255),RGB(255,255,255),RGB(255,130,60)}
for i=1,700 do
 local ang=rng:NextNumber(0,math.pi*2) local raio=12+math.sqrt(rng:NextNumber())*260
 local x,z=centro.X+math.cos(ang)*raio,centro.Z+math.sin(ang)*raio
 local y=chao(x,z) local tipo=rng:NextInteger(1,10)
 if tipo<=4 then -- flor
  parte("Caule",V(.14,1.1,.14),RGB(50,130,60),V(x,y+.55,z),Enum.PartType.Cylinder)
  parte("Flor",V(.75,.4,.75),coresFlor[rng:NextInteger(1,#coresFlor)],V(x,y+1.2,z))
  parte("Miolo",V(.3,.25,.3),RGB(255,230,120),V(x,y+1.42,z))
 elseif tipo<=7 then -- arbusto / capim
  parte("Arbusto",V(rng:NextNumber(1.6,3),rng:NextNumber(1.2,2),rng:NextNumber(1.6,3)),RGB(rng:NextInteger(35,70),rng:NextInteger(120,175),rng:NextInteger(45,75)),V(x,y+.8,z),nil,Enum.Material.Grass)
  parte("Folhas",V(1.4,1,1.4),RGB(80,190,90),V(x+.7,y+1.5,z+.3),nil,Enum.Material.Grass)
 elseif tipo==8 then -- cogumelo
  parte("PeCogumelo",V(.45,.9,.45),RGB(245,235,215),V(x,y+.45,z),Enum.PartType.Cylinder)
  parte("Chapeu",V(1.5,.65,1.5),rng:NextInteger(0,1)==0 and RGB(220,60,55) or RGB(240,150,60),V(x,y+1.05,z))
 elseif tipo==9 then -- pedra com musgo
  parte("Pedra",V(rng:NextNumber(1.4,2.6),1.1,rng:NextNumber(1.4,2.4)),RGB(125,130,135),V(x,y+.45,z),nil,Enum.Material.Slate)
  parte("Musgo",V(1.1,.35,1.1),RGB(70,160,80),V(x,y+1.05,z),nil,Enum.Material.Grass)
 else -- borboleta
  local cor=coresFlor[rng:NextInteger(1,#coresFlor)]
  parte("Borboleta",V(.9,.08,.55),cor,V(x,y+rng:NextNumber(2,4),z),Enum.PartType.Block)
 end
end
-- NPCs visiveis perto do spawn, passeando
local especies={{n="Coelho",c=RGB(230,218,200),s=.8},{n="Capivara",c=RGB(155,108,72),s=1},{n="Veado",c=RGB(180,135,92),s=1.15},{n="Raposa",c=RGB(218,112,48),s=.95},{n="Lobo",c=RGB(108,115,125),s=1.05}}
local npcs={}
for i=1,26 do
 local e=especies[(i-1)%#especies+1] local s=e.s
 local m=Instance.new("Model") m.Name="NPC_"..e.n m.Parent=bio
 local ang=rng:NextNumber(0,math.pi*2) local raio=rng:NextNumber(18,95)
 local x,z=centro.X+math.cos(ang)*raio,centro.Z+math.sin(ang)*raio
 local origem=V(x,chao(x,z),z)
 local function np(nome,tam,cor,off)
  local a=Instance.new("Part") a.Name=nome a.Size=tam*s a.Color=cor a.Shape=Enum.PartType.Ball
  a.Material=Enum.Material.SmoothPlastic a.Anchored=true a.CanCollide=false a.CanQuery=false
  a.CFrame=C(origem+off*s) a.Parent=m return {p=a,off=off*s}
 end
 local pecas={}
 table.insert(pecas,np("Corpo",V(1.5,1.25,2.6),e.c,V(0,1.85,0)))
 table.insert(pecas,np("Cabeca",V(1.15,1,1.2),e.c,V(0,2.55,-1.7)))
 table.insert(pecas,np("Focinho",V(.7,.5,.9),RGB(245,238,225),V(0,2.35,-2.45)))
 table.insert(pecas,np("Nariz",V(.4,.28,.3),RGB(25,25,30),V(0,2.45,-2.9)))
 for _,lado in ipairs({-1,1}) do
  table.insert(pecas,np("Orelha",V(.4,.75,.3),e.c,V(lado*.42,3.25,-1.55)))
  table.insert(pecas,np("Olho",V(.2,.2,.16),RGB(20,20,22),V(lado*.42,2.7,-2.2)))
  table.insert(pecas,np("PataF",V(.42,1.35,.5),e.c,V(lado*.52,.7,-.9)))
  table.insert(pecas,np("PataT",V(.42,1.35,.5),e.c,V(lado*.52,.7,.9)))
 end
 table.insert(pecas,np("Cauda",V(.45,.45,1.2),e.c,V(0,2.1,1.75)))
 table.insert(npcs,{pecas=pecas,pos=origem,alvo=origem,vel=rng:NextNumber(3,6),fase=rng:NextNumber(0,6)})
end
task.spawn(function()
 while true do
  local dt=task.wait(.12)
  for _,npc in ipairs(npcs) do
   local d=npc.alvo-npc.pos
   if Vector3.new(d.X,0,d.Z).Magnitude<3 then
    local ang=rng:NextNumber(0,math.pi*2) local raio=rng:NextNumber(15,110)
    local x,z=centro.X+math.cos(ang)*raio,centro.Z+math.sin(ang)*raio
    npc.alvo=V(x,chao(x,z),z)
   else
    local dir=Vector3.new(d.X,0,d.Z).Unit
    npc.pos+=dir*npc.vel*dt npc.pos=V(npc.pos.X,chao(npc.pos.X,npc.pos.Z),npc.pos.Z)
    npc.fase+=dt*7
    local rot=CFrame.lookAt(npc.pos,npc.pos+dir)
    for _,item in ipairs(npc.pecas) do
     local bob=math.abs(math.sin(npc.fase))*.12
     item.p.CFrame=rot*C(item.off.X,item.off.Y+bob,item.off.Z)
    end
   end
  end
 end
end)
print("SELVA VIVA V11 lobby chao + biodiversidade + NPCs pronta")
