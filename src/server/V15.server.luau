-- SELVA VIVA V15: floresta em camadas (referencia reel do Max).
-- Arvores de especies variadas com densidade em clareiras, chao com folha/pedra/galho,
-- sub-bosque de heliconia e taja que se afasta do jogador, cipos pendurados balancando,
-- nuvens com volume, neblina em camadas, raios de sol e sombra de fundo pelo ciclo do sol.
-- Performance: tudo ancorado, sem colisao (menos troncos), CastShadow so nas copas,
-- streaming do mapa cuida do resto. Nao mexe em animal/lobby/economia.
local Players=game:GetService("Players")
local Lighting=game:GetService("Lighting")
local RunService=game:GetService("RunService")
local V,C,RGB=Vector3.new,CFrame.new,Color3.fromRGB
local rng=Random.new(1515)

local mapa=workspace:WaitForChild("SelvaViva_Mapa",30)
if not mapa then warn("[V15] mapa nao encontrado") return end
local spawn=mapa:WaitForChild("SpawnSelva",10)
local centro=spawn and spawn.Position or V(0,20,0)
local LOBBY=V(0,42,920)

local velha=workspace:FindFirstChild("FlorestaV15")
if velha then velha:Destroy() end
local floresta=Instance.new("Folder") floresta.Name="FlorestaV15" floresta.Parent=workspace
local function subpasta(nome)
 local f=Instance.new("Folder") f.Name=nome f.Parent=floresta return f
end
local pArvores,pChao,pSub,pCipos,pNuvens=
 subpasta("Arvores"),subpasta("Chao"),subpasta("SubBosque"),subpasta("Cipos"),subpasta("Nuvens")

local params=RaycastParams.new()
params.FilterType=Enum.RaycastFilterType.Include
params.FilterDescendantsInstances={workspace.Terrain}
local function chao(x,z)
 local hit=workspace:Raycast(V(x,260,z),V(0,-520,0),params)
 if not hit or hit.Material==Enum.Material.Water then return nil end
 return hit.Position.Y
end
local function livre(x,z,raioSpawn)
 if math.abs(x)>600 or math.abs(z)>600 then return false end
 local dx,dz=x-centro.X,z-centro.Z
 if dx*dx+dz*dz<(raioSpawn or 20)^2 then return false end
 local lx,lz=x-LOBBY.X,z-LOBBY.Z
 if lx*lx+lz*lz<95^2 then return false end
 return true
end
local function parte(pai,nome,tam,cor,cf,forma,mat,sombra,colide)
 local a=Instance.new("Part")
 a.Name=nome a.Size=tam a.Color=cor a.CFrame=cf
 a.Shape=forma or Enum.PartType.Block
 a.Material=mat or Enum.Material.SmoothPlastic
 a.Anchored=true a.CanCollide=colide==true a.CanTouch=false a.CanQuery=false
 a.CastShadow=sombra==true
 a.Parent=pai
 return a
end
local function verde(base)
 return RGB(base[1]+rng:NextInteger(-12,12),base[2]+rng:NextInteger(-18,18),base[3]+rng:NextInteger(-10,10))
end
local VERDES={{34,105,52},{46,128,58},{28,92,48},{62,145,66},{40,116,72}}

-- ===== ARVORES: 6 especies, copa em camadas (fundo/meio/frente) =====
local copas={} -- pontos altos para pendurar cipos
local function copa(x,y,z,raio,achatado)
 local n=rng:NextInteger(2,3)
 for i=1,n do
  local d=raio*rng:NextNumber(1.5,2.1)
  parte(pArvores,"Copa",V(d,d*(achatado or 0.55),d),verde(VERDES[rng:NextInteger(1,#VERDES)]),
   C(x+rng:NextNumber(-raio*.45,raio*.45),y+(i-1)*raio*.38,z+rng:NextNumber(-raio*.45,raio*.45)),
   Enum.PartType.Ball,Enum.Material.Grass,true)
 end
 table.insert(copas,V(x,y,z))
end
local function tronco(x,y,z,altura,grossura,cor,inclina)
 local cf=C(x,y+altura/2,z)*CFrame.Angles(inclina or 0,rng:NextNumber(0,6.28),0)
 parte(pArvores,"Tronco",V(grossura,altura,grossura),cor,cf,Enum.PartType.Cylinder,Enum.Material.Wood,false,true)
 return x,y+altura,z
end
local ESPECIES={
 function(x,y,z) -- sumauma emergente: gigante de copa guarda-chuva e raizes tabulares
  local h=rng:NextNumber(52,72)
  for i=1,4 do
   local ang=i/4*math.pi*2+rng:NextNumber(0,1)
   parte(pArvores,"RaizTabular",V(1.2,7,6),RGB(112,88,66),
    C(x+math.cos(ang)*3.4,y+3,z+math.sin(ang)*3.4)*CFrame.Angles(0,-ang,0),Enum.PartType.Wedge,Enum.Material.Wood)
  end
  tronco(x,y,z,h,4.6,RGB(122,96,72))
  copa(x,y+h,z,rng:NextNumber(13,17),0.34)
 end,
 function(x,y,z) -- castanheira: alta, copa redonda em camadas
  local h=rng:NextNumber(40,54)
  tronco(x,y,z,h,3.2,RGB(105,80,58))
  copa(x,y+h,z,rng:NextNumber(9,12),0.6)
 end,
 function(x,y,z) -- acai/palmeira: tronco fino inclinado e leque de folhas
  local h=rng:NextNumber(24,36) local incl=rng:NextNumber(0.06,0.2)
  local tx,ty,tz=tronco(x,y,z,h,1.1,RGB(140,125,95),incl)
  tx+=math.sin(incl)*h*0.5
  for i=1,7 do
   local ang=i/7*math.pi*2
   parte(pArvores,"FolhaPalmeira",V(1.6,0.25,11),verde({52,150,70}),
    C(tx+math.cos(ang)*4.6,ty+1.6,tz+math.sin(ang)*4.6)*CFrame.Angles(0.5,-ang+math.pi/2,0),
    Enum.PartType.Wedge,Enum.Material.Grass,true)
  end
  table.insert(copas,V(tx,ty,tz))
 end,
 function(x,y,z) -- figueira: tronco grosso, raizes aereas e copa larga
  local h=rng:NextNumber(30,42)
  tronco(x,y,z,h,5.2,RGB(96,78,60))
  for i=1,5 do
   local ang=rng:NextNumber(0,6.28) local r=rng:NextNumber(6,10)
   local rx,rz=x+math.cos(ang)*r,z+math.sin(ang)*r
   local ry=chao(rx,rz) or y
   parte(pArvores,"RaizAerea",V(0.5,h*0.8,0.5),RGB(110,92,70),
    C(rx,(y+h*0.85+ry)/2,rz),Enum.PartType.Cylinder,Enum.Material.Wood)
  end
  copa(x,y+h,z,rng:NextNumber(12,15),0.45)
 end,
 function(x,y,z) -- pau-brasil / arvore media de tronco avermelhado
  local h=rng:NextNumber(22,34)
  tronco(x,y,z,h,2.2,RGB(150,84,52),rng:NextNumber(-0.05,0.05))
  copa(x,y+h,z,rng:NextNumber(7,10),0.65)
 end,
 function(x,y,z) -- arvore jovem do sub-bosque (camada baixa)
  local h=rng:NextNumber(10,18)
  tronco(x,y,z,h,1.2,RGB(110,86,62),rng:NextNumber(-0.08,0.08))
  copa(x,y+h,z,rng:NextNumber(4,6),0.7)
 end,
}
local PESOS={0.06,0.16,0.20,0.12,0.24,0.22}
local function especie()
 local r=rng:NextNumber() local acc=0
 for i,p in ipairs(PESOS) do acc+=p if r<=acc then return ESPECIES[i] end end
 return ESPECIES[#ESPECIES]
end
-- densidade em manchas: clareiras e mata fechada alternando (camadas de fundo)
local function densidade(x,z)
 local mancha=math.sin(x*0.011+1.7)*math.cos(z*0.009-0.6)
 local dist=math.sqrt(x*x+z*z)
 local base=0.16+0.30*math.max(0,mancha)
 if dist>480 then base*=0.55 end -- borda vira silhueta de fundo
 return base
end
local nArvores=0
for gx=-600,600,46 do
 for gz=-600,600,46 do
  local x=gx+rng:NextNumber(-17,17) local z=gz+rng:NextNumber(-17,17)
  if livre(x,z,24) and rng:NextNumber()<densidade(x,z) then
   local y=chao(x,z)
   if y and y>13.5 then especie()(x,y-0.4,z) nArvores+=1 end
  end
 end
end

-- ===== CHAO: serapilheira (folha seca), pedra e galho =====
local CORES_FOLHA={RGB(150,104,52),RGB(176,126,58),RGB(122,88,44),RGB(190,150,70),RGB(104,128,52)}
for _=1,520 do
 local ang=rng:NextNumber(0,6.28) local raio=14+math.sqrt(rng:NextNumber())*560
 local x,z=centro.X+math.cos(ang)*raio,centro.Z+math.sin(ang)*raio
 if livre(x,z,8) then
  local y=chao(x,z)
  if y and y>13.2 then
   local tipo=rng:NextInteger(1,10)
   if tipo<=6 then -- tapete de folhas secas
    local d=rng:NextNumber(2.2,4.6)
    parte(pChao,"FolhaSeca",V(d,0.14,d*0.8),CORES_FOLHA[rng:NextInteger(1,#CORES_FOLHA)],
     C(x,y+0.1,z)*CFrame.Angles(0,rng:NextNumber(0,6.28),0),Enum.PartType.Cylinder,Enum.Material.Grass)
   elseif tipo<=8 then -- pedra com musgo
    local d=rng:NextNumber(1.2,3)
    parte(pChao,"Pedra",V(d,d*0.62,d*0.85),RGB(118,122,118),
     C(x,y+d*0.22,z)*CFrame.Angles(rng:NextNumber(-0.2,0.2),rng:NextNumber(0,6.28),0),
     Enum.PartType.Ball,Enum.Material.Slate,true)
    parte(pChao,"Musgo",V(d*0.7,0.3,d*0.55),verde({64,150,74}),C(x,y+d*0.55,z),Enum.PartType.Ball,Enum.Material.Grass)
   else -- galho caido
    parte(pChao,"Galho",V(0.45,0.45,rng:NextNumber(4,8)),RGB(104,78,54),
     C(x,y+0.3,z)*CFrame.Angles(math.pi/2,0,rng:NextNumber(0,6.28)),Enum.PartType.Cylinder,Enum.Material.Wood)
   end
  end
 end
end

-- ===== SUB-BOSQUE interativo: heliconia e taja afastam do jogador =====
local plantas={}
local function registrarPlanta(pos,pecas)
 table.insert(plantas,{pos=pos,pecas=pecas,bend=V(0,0,0)})
end
local function folhaGrande(pai,x,y,z,ang,comprimento,cor,altura)
 local cf=C(x+math.cos(ang)*comprimento*0.42,y+altura,z+math.sin(ang)*comprimento*0.42)
  *CFrame.Angles(-0.55,-ang+math.pi/2,0)
 return {p=parte(pai,"Folha",V(comprimento*0.42,0.16,comprimento),cor,cf,Enum.PartType.Wedge,Enum.Material.Grass),cf=cf}
end
for _=1,210 do
 local ang=rng:NextNumber(0,6.28) local raio=16+math.sqrt(rng:NextNumber())*430
 local x,z=centro.X+math.cos(ang)*raio,centro.Z+math.sin(ang)*raio
 if livre(x,z,10) then
  local y=chao(x,z)
  if y and y>13.5 then
   local pecas={}
   if rng:NextNumber()<0.5 then -- heliconia: folhas grandes + bractea vermelha/laranja
    local n=rng:NextInteger(3,5)
    for i=1,n do
     table.insert(pecas,folhaGrande(pSub,x,y,z,(i/n)*6.28+rng:NextNumber(0,1),
      rng:NextNumber(4.5,6.5),verde({44,140,64}),rng:NextNumber(2.2,3.2)))
    end
    local bcf=C(x,y+3.1,z)*CFrame.Angles(0.4,rng:NextNumber(0,6.28),0)
    table.insert(pecas,{p=parte(pSub,"Heliconia",V(0.7,2.1,0.45),
     rng:NextInteger(0,1)==0 and RGB(232,64,44) or RGB(244,128,36),bcf,Enum.PartType.Wedge),cf=bcf})
   else -- taja/caladium: folha coracao variegada verde e rosa
    local n=rng:NextInteger(3,4)
    for i=1,n do
     local a=(i/n)*6.28+rng:NextNumber(0,1)
     local lx,lz=x+math.cos(a)*1.5,z+math.sin(a)*1.5
     local cf=C(lx,y+rng:NextNumber(1.8,2.6),lz)*CFrame.Angles(-0.7,-a+math.pi/2,0)
     table.insert(pecas,{p=parte(pSub,"Taja",V(2.4,0.14,3),
      i%2==0 and RGB(74,160,84) or RGB(196,120,140),cf,Enum.PartType.Ball,Enum.Material.Grass),cf=cf})
     local scf=C((x+lx)/2,y+1,(z+lz)/2)*CFrame.Angles(0.3,-a,0)
     table.insert(pecas,{p=parte(pSub,"CauleTaja",V(0.16,2.2,0.16),RGB(90,150,80),scf,Enum.PartType.Cylinder),cf=scf})
    end
   end
   registrarPlanta(V(x,y,z),pecas)
  end
 end
end

-- ===== CIPOS pendurados das copas, balancando =====
local cipos={}
for _=1,130 do
 if #copas==0 then break end
 local topo=copas[rng:NextInteger(1,#copas)]
 local x=topo.X+rng:NextNumber(-7,7) local z=topo.Z+rng:NextNumber(-7,7)
 local compr=rng:NextNumber(9,22)
 local cf=C(x,topo.Y-compr/2,z)
 local cipo=parte(pCipos,"Cipo",V(0.32,compr,0.32),verde({70,120,62}),cf,Enum.PartType.Cylinder,Enum.Material.Grass)
 parte(pCipos,"FolhaCipo",V(1.6,1.1,1.6),verde({58,142,70}),
  C(x,topo.Y-compr+0.6,z),Enum.PartType.Ball,Enum.Material.Grass)
 if #cipos<70 then
  table.insert(cipos,{p=cipo,cf=cf,topo=V(x,topo.Y,z),fase=rng:NextNumber(0,6.28)})
 end
end

-- ===== NUVENS com volume + Clouds nativo do Terrain =====
pcall(function()
 local nuvens=workspace.Terrain:FindFirstChildOfClass("Clouds") or Instance.new("Clouds")
 nuvens.Density=0.5 nuvens.Cover=0.38 nuvens.Color=RGB(255,252,248)
 nuvens.Parent=workspace.Terrain
end)
local nuvensVol={}
for _=1,24 do
 local m=Instance.new("Model") m.Name="Nuvem" m.Parent=pNuvens
 local cx,cz=rng:NextNumber(-750,750),rng:NextNumber(-750,750)
 local cy=rng:NextNumber(185,245)
 for i=1,rng:NextInteger(3,5) do
  local d=rng:NextNumber(46,95)
  local puff=parte(m,"Puff",V(d,d*0.34,d*0.72),RGB(255,253,250),
   C(cx+rng:NextNumber(-38,38),cy+rng:NextNumber(-5,5),cz+rng:NextNumber(-22,22)),
   Enum.PartType.Ball,Enum.Material.SmoothPlastic)
  puff.Transparency=0.38
 end
 table.insert(nuvensVol,{m=m,vel=rng:NextNumber(1.2,2.6)})
end

-- ===== LUZ: neblina em camadas, raios de sol, sombra de fundo, ciclo do sol =====
Lighting.GlobalShadows=true
pcall(function() Lighting.ShadowSoftness=0.4 end)
pcall(function() Lighting.GeographicLatitude=-12 end) -- sol tropical, sombra longa de manha/tarde
local atmo=Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
atmo.Parent=Lighting atmo.Density=0.34 atmo.Haze=1.6 atmo.Glare=0.25
local raios=Lighting:FindFirstChildOfClass("SunRaysEffect") or Instance.new("SunRaysEffect")
raios.Parent=Lighting raios.Spread=0.85
Lighting.FogStart=170 Lighting.FogEnd=920 -- fundo some na neblina, frente nitida

local function luzDoCiclo()
 local hora=Lighting.ClockTime
 local sol=math.clamp(math.sin((hora-6)/12*math.pi),0,1) -- 0 noite, 1 meio-dia
 local crepusculo=math.clamp(1-math.abs(sol-0.22)*4,0,1)
 raios.Intensity=0.05+0.22*sol+0.12*crepusculo
 atmo.Color=RGB(70,92,120):Lerp(RGB(196,232,208),sol):Lerp(RGB(246,196,150),crepusculo*0.55)
 Lighting.FogColor=RGB(52,70,96):Lerp(RGB(178,216,196),sol):Lerp(RGB(240,190,150),crepusculo*0.5)
 Lighting.FogEnd=620+380*sol
end
luzDoCiclo()

-- ===== ANIMACAO leve: planta afasta, cipo balanca, nuvem deriva, luz segue o sol =====
local acc=0
RunService.Heartbeat:Connect(function(dt)
 acc+=dt
 if acc<0.12 then return end
 local passo=math.min(acc,0.3) acc=0
 local t=os.clock()
 local raizes={}
 for _,pl in ipairs(Players:GetPlayers()) do
  local char=pl.Character local root=char and char:FindFirstChild("HumanoidRootPart")
  if root then table.insert(raizes,root.Position) end
 end
 for _,planta in ipairs(plantas) do
  local alvo=V(0,0,0)
  for _,pos in ipairs(raizes) do
   local d=planta.pos-pos local dist=math.sqrt(d.X*d.X+d.Z*d.Z)
   if dist<8 and math.abs(d.Y)<9 then
    local forca=(1-dist/8)*0.85
    alvo=V(d.X/(dist+0.01)*forca,0,d.Z/(dist+0.01)*forca)
   end
  end
  local novo=planta.bend:Lerp(alvo,math.min(1,passo*7))
  if (novo-planta.bend).Magnitude>0.004 or novo.Magnitude>0.01 then
   planta.bend=novo
   local giro=CFrame.Angles(novo.Z,0,-novo.X)
   for _,item in ipairs(planta.pecas) do
    item.p.CFrame=C(planta.pos)*giro*C(-planta.pos.X,-planta.pos.Y,-planta.pos.Z)*item.cf
   end
  end
 end
 for _,cipo in ipairs(cipos) do
  local balanco=math.sin(t*0.7+cipo.fase)*0.045
  cipo.p.CFrame=C(cipo.topo)*CFrame.Angles(balanco,0,balanco*0.6)
   *C(-cipo.topo.X,-cipo.topo.Y,-cipo.topo.Z)*cipo.cf
 end
 for _,nuvem in ipairs(nuvensVol) do
  local cf=nuvem.m:GetPivot()
  local nx=cf.Position.X+nuvem.vel*passo
  if nx>860 then nx=-860 end
  nuvem.m:PivotTo(C(nx,cf.Position.Y,cf.Position.Z))
 end
 luzDoCiclo()
end)

print(("[V15] floresta em camadas pronta: %d arvores, %d plantas interativas, %d cipos")
 :format(nArvores,#plantas,#cipos))
