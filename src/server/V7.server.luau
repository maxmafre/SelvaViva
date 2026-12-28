-- SELVA VIVA V7: lobby/economia/animais desbloqueaveis (base V6 do Nexo)
-- Modelos mesh bonitos ainda em producao: equipar aplica atributo/stats, nao finge mesh pronta.
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local DSS=game:GetService("DataStoreService")
local Marketplace=game:GetService("MarketplaceService")

local CATALOGO={
 Lobo={preco=0,velocidade=16,pv=100},
 Coelho={preco=150,velocidade=20,pv=60},
 Capivara={preco=350,velocidade=15,pv=140},
 Veado={preco=600,velocidade=22,pv=110},
 Raposa={preco=900,velocidade=23,pv=90,gamepass=0},
 Arara={preco=1100,velocidade=18,pv=70},
 Onca={preco=1600,velocidade=24,pv=160,gamepass=0},
}
local remote=RS:FindFirstChild("SelvaVivaV7") or Instance.new("RemoteEvent")
remote.Name="SelvaVivaV7" remote.Parent=RS
local store=nil
pcall(function() store=DSS:GetDataStore("SelvaVivaV7") end)

local function salvar(pl)
 if not store then return end
 local ls=pl:FindFirstChild("leaderstats")
 local dados={folhas=ls and ls.Folhas.Value or 0,desbloqueados=pl:GetAttribute("Desbloqueados"),animal=pl:GetAttribute("AnimalAtual")}
 pcall(function() store:SetAsync("u"..pl.UserId,dados) end)
end

Players.PlayerAdded:Connect(function(pl)
 local ls=Instance.new("Folder") ls.Name="leaderstats" ls.Parent=pl
 local folhas=Instance.new("IntValue") folhas.Name="Folhas" folhas.Value=50 folhas.Parent=ls
 pl:SetAttribute("Desbloqueados","Lobo")
 pl:SetAttribute("AnimalAtual","Lobo")
 if store then
  local ok,dados=pcall(function() return store:GetAsync("u"..pl.UserId) end)
  if ok and type(dados)=="table" then
   folhas.Value=dados.folhas or folhas.Value
   pl:SetAttribute("Desbloqueados",dados.desbloqueados or "Lobo")
   pl:SetAttribute("AnimalAtual",dados.animal or "Lobo")
  end
 end
 task.spawn(function()
  while pl.Parent do task.wait(60) folhas.Value+=5 end
 end)
end)
Players.PlayerRemoving:Connect(salvar)
game:BindToClose(function() for _,pl in ipairs(Players:GetPlayers()) do salvar(pl) end end)

remote.OnServerEvent:Connect(function(pl,acao,animal)
 local info=CATALOGO[animal]
 if not info then return end
 local desbloqueados=pl:GetAttribute("Desbloqueados") or "Lobo"
 local tem=string.find(","..desbloqueados..",",","..animal..",",1,true)~=nil
 if acao=="Comprar" and not tem then
  local ls=pl:FindFirstChild("leaderstats") local folhas=ls and ls:FindFirstChild("Folhas")
  local viaPass=false
  if info.gamepass and info.gamepass>0 then
   local ok,owns=pcall(function() return Marketplace:UserOwnsGamePassAsync(pl.UserId,info.gamepass) end)
   viaPass=ok and owns
  end
  if viaPass or (folhas and folhas.Value>=info.preco) then
   if not viaPass then folhas.Value-=info.preco end
   pl:SetAttribute("Desbloqueados",desbloqueados..","..animal)
   tem=true
   remote:FireClient(pl,"Comprado",animal)
   salvar(pl)
  else
   remote:FireClient(pl,"SemFolhas",animal)
  end
 end
 if (acao=="Equipar" or acao=="Comprar") and tem then
  pl:SetAttribute("AnimalAtual",animal)
  local char=pl.Character local hum=char and char:FindFirstChildOfClass("Humanoid")
  if hum then hum.WalkSpeed=info.velocidade hum.MaxHealth=info.pv hum.Health=math.min(hum.Health,info.pv) end
  remote:FireClient(pl,"Equipado",animal)
 end
end)
print("SELVA VIVA V7 lobby/economia pronta")
