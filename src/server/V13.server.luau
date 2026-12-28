-- SELVA VIVA V13: meshes reais do Nexo (GLB via Open Cloud) no jogador e vitrine.
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local InsertService=game:GetService("InsertService")
local RunService=game:GetService("RunService")
local IDS={Lobo=80532898756142,Onca=82880355378204,Coelho=109273522300550,Veado=115878159052506,Capivara=132454964655528,Raposa=130091990227621,Arara=89908877630643}
local folder=RS:WaitForChild("SelvaViva_Meshes")
for nome,id in pairs(IDS) do
 if not folder:FindFirstChild(nome) then
  local ok,modelo=pcall(function() return InsertService:LoadAsset(id) end)
  if ok and modelo then
   modelo.Name=nome
   -- LoadAsset pode vir embrulhado: sobe filhos se nao tiver sv_ direto
   modelo.Parent=folder
   print("[V13] mesh carregada",nome,id)
  else
   warn("[V13] falhou LoadAsset",nome,id,modelo)
  end
 end
end
local Art=require(RS:WaitForChild("SelvaViva_ArtV11"))
local visuais={}
local function vestirMesh(pl)
 local char=pl.Character if not char then return end
 local root=char:FindFirstChild("HumanoidRootPart") if not root then return end
 local especie=pl:GetAttribute("AnimalAtual") or "Lobo"
 if not IDS[especie] then especie="Lobo" end
 local atual=char:FindFirstChild("AnimalV10")
 if atual and atual:GetAttribute("MeshV13")==especie then return end
 local pronto=Art.Ready(especie)
 if not pronto then warn("[V13] template invalido",especie) return end
 if atual then atual:Destroy() end
 local velho=char:FindFirstChild("LoboVisual") if velho then velho:Destroy() end
 local v=Art.Build(root,char,especie,1.15,2.6,nil,false,false)
 if not v then return end
 v.g.Name="AnimalV10"
 v.g:SetAttribute("Especie",especie)
 v.g:SetAttribute("MeshV13",especie)
 visuais[pl]=v
 -- humano continua escondido pelo V10; garante mesh visivel
 for _,p in ipairs(v.g:GetDescendants()) do if p:IsA("BasePart") then p.Transparency=0 end end
 print("[V13] jogador virou mesh",especie)
end
local function ligar(pl)
 pl:GetAttributeChangedSignal("AnimalAtual"):Connect(function() task.defer(vestirMesh,pl) end)
 pl.CharacterAdded:Connect(function() task.wait(0.5) vestirMesh(pl) end)
 if pl.Character then task.defer(vestirMesh,pl) end
end
Players.PlayerAdded:Connect(ligar)
for _,pl in ipairs(Players:GetPlayers()) do ligar(pl) end
-- vitrine do lobby com mesh ancorada
task.spawn(function()
 task.wait(3)
 local lobby=workspace:FindFirstChild("LobbyV10")
 if not lobby then return end
 for nome in pairs(IDS) do
  local vit=lobby:FindFirstChild("Vitrine_"..nome)
  if vit and Art.Ready(nome) then
   local cf,size=vit:GetBoundingBox()
   local base=Instance.new("Part") base.Name="RaizVitrine_"..nome base.Size=Vector3.new(0.1,0.1,0.1)
   base.Transparency=1 base.Anchored=true base.CanCollide=false
   base.CFrame=CFrame.new(cf.Position.X,cf.Position.Y-size.Y/2,cf.Position.Z)
   base.Parent=lobby
   local v=Art.Build(base,lobby,nome,1.0,0,nil,false,true)
   if v then v.g.Name="VitrineMesh_"..nome vit:Destroy() end
  end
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
end)
-- rede de seguranca
while true do
 task.wait(2)
 for _,pl in ipairs(Players:GetPlayers()) do vestirMesh(pl) end
end
