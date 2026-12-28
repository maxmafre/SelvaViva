do
    local W,T,L=workspace,workspace.Terrain,game.Lighting
    local SSS,RS=game.ServerScriptService,game.ReplicatedStorage
    local SPS=game.StarterPlayer.StarterPlayerScripts
    local V,C,RGB=Vector3.new,CFrame.new,Color3.fromRGB
    local M,R=Enum.Material,Random.new(347)
    local AGUA=12

    -- Limpa apenas a instalação Selva Viva
    for _,v in ipairs({
        {W,"SelvaViva_Mapa"},{SSS,"SelvaViva_LoboServidor"},
        {SPS,"SelvaViva_LoboControle"},{RS,"SelvaViva_Correr"},
        {RS,"SelvaViva_Acao"}
    }) do
        local a=v[1]:FindFirstChild(v[2])
        if a then a:Destroy() end
    end
    local function folder(n,p)
        local a=Instance.new("Folder")
        a.Name=n a.Parent=p
        return a
    end
    local mapa=folder("SelvaViva_Mapa",W)
    local decor=folder("Vegetacao",mapa)
    local fontes=folder("AguaPotavel",mapa)
    local poleiros=folder("Poleiros",mapa)
    local base=W:FindFirstChild("Baseplate")
    if base and base:IsA("BasePart") then
        base.Transparency=1 base.CanCollide=false base.CanQuery=false
    end
    local function config(n,v)
        local ok=pcall(function() W[n]=v end)
        if not ok then warn("Ajuste Workspace."..n.." manualmente") end
    end
    config("StreamingEnabled",true)
    config("StreamingMinRadius",64)
    config("StreamingTargetRadius",256)
    config("StreamingIntegrityMode",Enum.StreamingIntegrityMode.PauseOutsideLoadedArea)
    config("StreamOutBehavior",Enum.StreamOutBehavior.Opportunistic)
    pcall(function()
        game.StarterPlayer.EnableMouseLockOption=false
        T.Decoration=true T.GrassLength=0.25
    end)

    -- Cinco biomas e mapa de 1280 x 1280
    local function suave(a,b,x)
        local t=math.clamp((x-a)/(b-a),0,1)
        return t*t*(3-2*t)
    end
    local function rio(z)
        return 110+math.sin(z/100)*75+math.sin(z/55)*25
    end
    local function largura(z) return 22+math.noise(z/100,0,9)*8 end
    local function trilha(z)
        return -180+math.sin(z/175)*130+math.sin(z/90)*45
    end
    local function terreno(x,z)
        local n=math.noise(x/150,z/150,3)
        local n2=math.noise(x/48,z/48,17)
        local n3=math.noise(x/19,z/19,5)
        local campo=suave(-140,80,-z+n2*60)
        local mont=suave(40,300,x+n2*60)*suave(20,300,-z)
        local pant=suave(30,260,x+n2*60)*suave(20,260,z)
        local h=24+n*30+n2*8+n3*2-campo*5+mont*(44+n*25)
        h=h*(1-pant)+(11+n*16+n2*8)*pant
        local dist=math.abs(x-rio(z))
        local mg=suave(largura(z),largura(z)+38,dist)
        h=(2+n2*3)*(1-mg)+h*mg
        local muro=suave(535,625,math.max(math.abs(x),math.abs(z)))
        h=h*(1-muro)+(122+n2*23)*muro
        local caminho=math.min(math.abs(x-trilha(z)),
            math.abs(z-(-55+math.sin(x/155)*65+math.sin(x/42)*5)))
        local b,mat="Selva",n2>0 and M.LeafyGrass or M.Grass
        if mont>0.48 or muro>0.18 then
            b,mat="Montanha",n2>0 and M.Slate or M.Rock
        elseif dist<largura(z)+12+n3*4 then b,mat="Praia",M.Sand
        elseif pant>0.55 then b,mat="Pantanal",h<14 and M.Mud or M.LeafyGrass
        elseif campo>0.55 then b,mat="Cerrado",n2>0.1 and M.Ground or M.Grass end
        if caminho<7+n3*3 and h>AGUA+1 and muro<0.1 then mat=M.Ground end
        return h,mat,b,caminho
    end
    for mat,cor in pairs({
        [M.Grass]=RGB(105,145,66),[M.LeafyGrass]=RGB(65,110,43),
        [M.Ground]=RGB(145,112,76),[M.Sand]=RGB(219,200,156),
        [M.Mud]=RGB(104,91,62),[M.Rock]=RGB(112,118,111),
        [M.Slate]=RGB(86,97,103)
    }) do T:SetMaterialColor(mat,cor) end

    -- Terrain real, 100 setores, substituição inclusive dos voxels de ar
    local setores=0
    for bx=-640,512,128 do
        for bz=-640,512,128 do
            local mats,occ={},{}
            for ix=1,32 do
                mats[ix],occ[ix]={},{}
                local col={}
                for iz=1,32 do
                    local h,mat=terreno(bx+(ix-0.5)*4,bz+(iz-0.5)*4)
                    col[iz]={h,mat}
                end
                for iy=1,40 do
                    mats[ix][iy],occ[ix][iy]={},{}
                    local y=-16+(iy-1)*4
                    for iz=1,32 do
                        local h,mat=col[iz][1],col[iz][2]
                        local o=math.clamp((h-y)/4,0,1)
                        if o>0 then
                            mats[ix][iy][iz]=y<h-7 and M.Rock or mat
                            occ[ix][iy][iz]=o
                        elseif h<AGUA and y<AGUA then
                            mats[ix][iy][iz]=M.Water
                            occ[ix][iy][iz]=math.clamp((AGUA-y)/4,0,1)
                        else
                            mats[ix][iy][iz]=M.Air occ[ix][iy][iz]=0
                        end
                    end
                end
            end
            T:WriteVoxels(Region3.new(V(bx,-16,bz),V(bx+128,144,bz+128)),4,mats,occ)
            setores+=1
            if setores%10==0 then print("V6: setores",setores,"/100") end
            task.wait()
        end
    end
    T.WaterColor=RGB(35,139,148)
    T.WaterTransparency=0.25 T.WaterWaveSize=0.2
    T.WaterWaveSpeed=10 T.WaterReflectance=0.23
    local rp=RaycastParams.new()
    rp.FilterType=Enum.RaycastFilterType.Include
    rp.FilterDescendantsInstances={T} rp.IgnoreWater=true
    local function chao(x,z)
        local r=W:Raycast(V(x,165,z),V(0,-205,0),rp)
        return r and r.Position
    end

    -- Vegetação e pedras em modelos atômicos
    local pecas,arvores,gigantes,palmas,rochas,plantas,aguas=0,0,0,0,0,0,0
    local function modelo(n)
        local g=Instance.new("Model")
        g.Name=n g.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
        return g
    end
    local function parte(g,tipo,n,tam,cf,cor,mat,col)
        local a=Instance.new(tipo)
        a.Name=n a.Size=tam a.CFrame=cf a.Color=cor a.Material=mat
        a.Anchored=true a.CanCollide=col~=false a.CanTouch=false
        a.CastShadow=a.CanCollide
        if not a.CanCollide then a.CanQuery=false end
        a.Parent=g pecas+=1 return a
    end
    local function galho(g,a,b,l,cor,col)
        local p=parte(g,"Part","Madeira",V((b-a).Magnitude,l,l),
            CFrame.lookAt((a+b)/2,b)*CFrame.Angles(0,math.pi/2,0),cor,M.Wood,col)
        p.Shape=Enum.PartType.Cylinder
    end
    local function folha(g,pos,tam,cor)
        parte(g,R:NextNumber()<0.5 and "WedgePart" or "CornerWedgePart","Folhagem",tam,
            C(pos)*CFrame.Angles(R:NextNumber(-0.6,0.6),R:NextNumber(0,6.28),
            R:NextNumber(-0.45,0.45)),cor,M.Grass,false)
    end
    local function copa(g,pos,s)
        for i=1,5 do
            local ang=i*2.4 local t=R:NextInteger(0,31)
            folha(g,pos+V(math.cos(ang)*s*0.3,(i%2)*s*0.19,math.sin(ang)*s*0.3),
                V(s*1.2,s*0.55,s),RGB(31+t,97+t,34+t))
        end
    end
    local function pouso(pos)
        local a=Instance.new("Vector3Value")
        a.Name="Galho" a.Value=pos a.Parent=poleiros
    end
    local locais={}
    local sz=-40 local sx=trilha(sz)
    local function gigante(a)
        local g=modelo("ArvoreGigante_Oca")
        local madeira=RGB(95,65,39)
        for j=0,15 do
            local ang=j*math.pi/8
            local dir=V(math.cos(ang),0,math.sin(ang))
            -- Deixa uma abertura de verdade para o lobo entrar
            if dir.Z> -0.76 then
                local pos=a+dir*8.5+V(0,15,0)
                parte(g,"Part","Tronco",V(4.2,32,2.6),
                    CFrame.lookAt(pos,pos+dir),madeira,M.Wood,true)
                galho(g,a+dir*8.5+V(0,2,0),a+dir*13,1.8,madeira,true)
            end
        end
        local piso=parte(g,"Part","Piso",V(0.35,15.7,15.7),
            C(a+V(0,0.12,0))*CFrame.Angles(0,0,math.pi/2),RGB(130,92,55),M.WoodPlanks,true)
        piso.Shape=Enum.PartType.Cylinder
        local lamp=parte(g,"Part","Luz interna",V(0.5,0.5,0.5),
            C(a+V(0,8,0)),RGB(255,204,134),M.Neon,false)
        local luz=Instance.new("PointLight")
        luz.Color=RGB(255,205,140) luz.Brightness=1.7 luz.Range=24 luz.Parent=lamp
        for j=1,5 do
            local dir=V(math.cos(j*1.26),0,math.sin(j*1.26))
            local fim=a+dir*19+V(0,34,0)
            galho(g,a+V(0,29,0)+dir*7,fim,4.2,madeira,true)
            copa(g,fim+V(0,3,0),15)
            if j<=2 then pouso(fim+V(0,2.8,0)) end
        end
        copa(g,a+V(0,38,0),19)
        g.Parent=decor table.insert(locais,a) gigantes+=1
    end
    for i=1,130 do
        if gigantes>=5 then break end
        local x,z
        if i<=15 then x=sx+38+R:NextNumber(-8,8) z=sz+R:NextNumber(10,46)
        else x,z=R:NextNumber(-500,-120),R:NextNumber(-100,480) end
        local h,_,_,d=terreno(x,z) local a=chao(x,z)
        if a and h>AGUA+4 and d>17 then
            local ok=true
            for _,v in ipairs(locais) do if (a-v).Magnitude<55 then ok=false end end
            for _,o in ipairs({V(9,0,0),V(-9,0,0),V(0,0,10),V(0,0,-12)}) do
                local b=chao(x+o.X,z+o.Z)
                if not b or math.abs(b.Y-a.Y)>2 then ok=false end
            end
            if ok then gigante(a) end
        end
    end
    local limite={Selva=88,Cerrado=28,Pantanal=18,Praia=22,Montanha=10}
    local cont={Selva=0,Cerrado=0,Pantanal=0,Praia=0,Montanha=0}
    for i=1,850 do
        local x,z=R:NextNumber(-525,525),R:NextNumber(-525,525)
        local h,_,b,d=terreno(x,z) local a=chao(x,z) local livre=true
        if a then for _,v in ipairs(locais) do if (a-v).Magnitude<24 then livre=false end end end
        if a and livre and h>AGUA+1 and d>15 and cont[b]<limite[b] then
            cont[b]+=1
            local g=modelo(b.."_Arvore")
            local madeira=RGB(R:NextInteger(75,118),68,43)
            local h=b=="Selva" and R:NextNumber(16,29) or R:NextNumber(8,17)
            local m=a+V(R:NextNumber(-1,1),h*0.55,0)
            local topo=a+V(R:NextNumber(-2,3),h,0) local l=R:NextNumber(1.6,3)
            if b=="Praia" or (b=="Pantanal" and i%2==0) then
                palmas+=1 galho(g,a,m,1.8,madeira,true) galho(g,m,topo,1.15,madeira,true)
                for j=1,7 do
                    local dir=V(math.cos(j*6.28/7),0,math.sin(j*6.28/7))
                    local pos=topo+dir*3
                    parte(g,"WedgePart","Palma",V(2.7,1.4,7.5),
                        CFrame.lookAt(pos,pos+dir),RGB(55,158,58),M.Grass,false)
                end
                pouso(topo+V(0,1,0))
            else
                arvores+=1 galho(g,a,m,l,madeira,true) galho(g,m,topo,l*0.65,madeira,true)
                for j=1,3 do
                    local ang=j*2.1+R:NextNumber(-0.4,0.4)
                    local dir=V(math.cos(ang),0,math.sin(ang))
                    local fim=topo+dir*R:NextNumber(3,6)-V(0,2,0)
                    galho(g,m,fim,l*0.45,madeira,true)
                    copa(g,fim,b=="Selva" and 8 or 6)
                    if j==1 then pouso(fim+V(0,1.2,0)) end
                    if h>20 then galho(g,a+V(0,2,0),a+dir*4,l*0.4,madeira,true) end
                end
            end
            g.Parent=decor
        end
    end
    for i=1,330 do
        local x,z=R:NextNumber(-550,550),R:NextNumber(-550,550)
        local h,_,b,d=terreno(x,z) local a=chao(x,z) local livre=true
        if a then for _,v in ipairs(locais) do if (v-a).Magnitude<22 then livre=false end end end
        if a and livre and h>AGUA-1 and d>10 then
            local g=modelo(b.."_Detalhe")
            if b=="Montanha" or i%3==0 then
                local s=R:NextNumber(2,7)
                for j=1,3 do
                    local t=R:NextNumber(0.6,1.2)*s
                    parte(g,j%2==0 and "CornerWedgePart" or "WedgePart","Rocha",
                        V(t,t*0.8,t*1.4),C(a+V(R:NextNumber(-1.5,1.5),t*0.27,R:NextNumber(-1.5,1.5)))*
                        CFrame.Angles(R:NextNumber(-0.8,0.8),R:NextNumber(0,6.28),R:NextNumber(-0.6,0.6)),
                        RGB(88+j*13,98+j*9,94+j*7),j==1 and M.Rock or M.Slate,true)
                    rochas+=1
                end
            else
                plantas+=1
                local cor=b=="Cerrado" and RGB(157,149,65) or RGB(46,140,53)
                local tam=b=="Pantanal" and 2.5 or R:NextNumber(1,2)
                for j=1,4 do
                    local dir=V(math.cos(j*1.57),0,math.sin(j*1.57))
                    local pos=a+dir*tam*0.5+V(0,tam*0.55,0)
                    parte(g,"WedgePart","Planta",V(tam*0.45,tam*1.4,tam*1.5),
                        CFrame.lookAt(pos,pos+dir),cor,M.Grass,false)
                end
                if i%4==0 then
                    folha(g,a+V(0,1.15,0),V(0.65,0.5,0.65),RGB(242,191,55))
                    folha(g,a+V(0.35,1.2,0),V(0.45,0.4,0.5),RGB(250,120,139))
                end
            end
            g.Parent=decor
        end
    end
    local function fonte(x,z)
        local a=chao(x,z)
        if not a or a.Y>AGUA+5 then return end
        local p=parte(fontes,"Part","Beber",V(1,1,1),C(x,math.max(a.Y,AGUA)+1,z),RGB(0,0,0),M.SmoothPlastic,false)
        p.Transparency=1 aguas+=1
    end
    for z=-510,510,27 do
        fonte(rio(z)-largura(z)-7,z) fonte(rio(z)+largura(z)+7,z)
    end
    for x=160,500,50 do for z=160,500,50 do
        local h,_,b=terreno(x,z) if h<AGUA and b=="Pantanal" then fonte(x,z) end
    end end

    -- Montanhas-limite com barreiras e spawn seguro
    for _,lado in ipairs({-1,1}) do for _,eixo in ipairs({"X","Z"}) do
        local pos=eixo=="X" and V(lado*620,125,0) or V(0,125,lado*620)
        local dim=eixo=="X" and V(8,320,1280) or V(1280,320,8)
        local p=parte(mapa,"Part","Limite",dim,C(pos),RGB(0,0,0),M.SmoothPlastic,true)
        p.Transparency=1 p.CastShadow=false
    end end
    for _,a in ipairs(W:GetChildren()) do if a:IsA("SpawnLocation") then a.Enabled=false end end
    local spawn=Instance.new("SpawnLocation") spawn.Name="SpawnSelva"
    spawn.Size=V(7,1,7) spawn.Position=(chao(sx,sz) or V(sx,30,sz))+V(0,0.5,0)
    spawn.Anchored=true spawn.Neutral=true spawn.Transparency=1 spawn.Parent=mapa
    L.ClockTime=16.5 L.GlobalShadows=true
    local at=L:FindFirstChild("SelvaViva_Atmosfera") or Instance.new("Atmosphere")
    at.Name="SelvaViva_Atmosfera" at.Parent=L at.Density=0.19 at.Haze=0.8 at.Color=RGB(204,233,217)

    -- SERVIDOR: sobrevivência, evolução, bando, fauna e ciclo
    local evento=Instance.new("RemoteEvent") evento.Name="SelvaViva_Acao" evento.Parent=RS
    local S=Instance.new("Script") S.Name="SelvaViva_LoboServidor"
    S.Source=[==[

local P=game:GetService("Players")
local Run=game:GetService("RunService")
local Tween=game:GetService("TweenService")
local Debris=game:GetService("Debris")
local DS=game:GetService("DataStoreService")
local W,L=workspace,game.Lighting
local mapa=W:WaitForChild("SelvaViva_Mapa")
local spawn=mapa:WaitForChild("SpawnSelva")
local remote=game.ReplicatedStorage:WaitForChild("SelvaViva_Acao")
local V,C,RGB=Vector3.new,CFrame.new,Color3.fromRGB
local R=Random.new(602)
local runtime=Instance.new("Folder")
runtime.Name="AnimaisVivos" runtime.Parent=mapa
local animais,aves,lumes,perfis,visuais,ultimo={},{},{},{},{},{}
local noite=false
local store
pcall(function() store=DS:GetDataStore("SelvaViva_ProgressoV5") end)
local etapas={
    {nome="Filhote",min=0,s=0.78,vel=15,dano=30,cor=RGB(149,151,150)},
    {nome="Jovem",min=100,s=0.96,vel=17,dano=38,cor=RGB(113,125,133)},
    {nome="Adulto",min=300,s=1.12,vel=19,dano=47,cor=RGB(83,94,106)},
    {nome="Alfa",min=600,s=1.3,vel=21,dano=60,cor=RGB(47,54,65)}
}
local function etapa(pl)
    local x=pl:GetAttribute("XP") or 0
    for i=4,1,-1 do if x>=etapas[i].min then return etapas[i],i end end
end
local function xp(pl,n)
    if not pl.Parent then return end
    local x=(pl:GetAttribute("XP") or 0)+n
    pl:SetAttribute("XP",x)
    pl:SetAttribute("Nivel",math.floor(x/100)+1)
    pl:SetAttribute("Estagio",etapa(pl).nome)
end
local function vivo(pl)
    local c=pl.Character
    local h=c and c:FindFirstChildOfClass("Humanoid")
    local r=c and c:FindFirstChild("HumanoidRootPart")
    if h and r and h.Health>0 then return c,h,r end
end
local function somar(pl,n,v)
    local a=pl:GetAttribute(n) or 100
    local b=math.clamp(a+v,0,100)
    pl:SetAttribute(n,b) return b-a
end
local function salvar(pl)
    local f=perfis[pl]
    if not store or not f or not f.carregado then return end
    local dados={XP=pl:GetAttribute("XP") or 0,Biomas=f.visitados}
    local ok=pcall(function()
        store:UpdateAsync("p_"..pl.UserId,function(old)
            old=type(old)=="table" and old or {}
            local b=type(old.Biomas)=="table" and old.Biomas or {}
            for k in pairs(dados.Biomas) do b[k]=true end
            return {XP=math.max(tonumber(old.XP) or 0,dados.XP),Biomas=b}
        end)
    end)
    if not ok then warn("Selva V6: save indisponível") end
end
local function modelo(n)
    local g=Instance.new("Model")
    g.Name=n g.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
    return g
end
local function parte(g,n,tam,cor,cf,ancora,forma,tipo)
    local a=Instance.new(tipo or "Part")
    a.Name=n a.Size=tam a.Color=cor a.CFrame=cf
    if a:IsA("Part") then a.Shape=forma or Enum.PartType.Ball end
    a.Material=Enum.Material.SmoothPlastic
    a.Anchored=ancora a.CanCollide=false a.CanTouch=false
    a.CanQuery=false a.Massless=true a.Parent=g
    return a
end
local function prompt(obj,acao,nome,dist)
    local p=Instance.new("ProximityPrompt")
    p.ActionText=acao p.ObjectText=nome p.KeyboardKeyCode=Enum.KeyCode.E
    p.MaxActivationDistance=dist p.RequiresLineOfSight=false p.HoldDuration=0.15
    p.Parent=obj return p
end
local ray=RaycastParams.new()
ray.FilterType=Enum.RaycastFilterType.Include
ray.FilterDescendantsInstances={W.Terrain} ray.IgnoreWater=true
local obst=RaycastParams.new()
obst.FilterType=Enum.RaycastFilterType.Include
obst.FilterDescendantsInstances={mapa.Vegetacao}
obst.RespectCanCollide=true
local overlap=OverlapParams.new()
overlap.FilterType=Enum.RaycastFilterType.Include
overlap.FilterDescendantsInstances={mapa.Vegetacao}
local function chao(x,z)
    local a=W:Raycast(V(x,165,z),V(0,-205,0),ray)
    return a and a.Position
end
local function livre(a,raio)
    if not a or a.Y<13.2 or a.Y>85 then return false end
    if math.abs(a.X)>535 or math.abs(a.Z)>535 then return false end
    for _,p in ipairs(W:GetPartBoundsInRadius(a+V(0,1.6,0),raio or 2,overlap)) do
        if p.CanCollide then return false end
    end
    return true
end
local function horizontal(v)
    local a=V(v.X,0,v.Z)
    return a.Magnitude>0.001 and a.Unit or V(0,0,-1)
end

-- Arte original: formas sobrepostas, peito e ancas esculpidos,
-- pescoço, focinho, mandíbula, pelos, olhos, patas com dois segmentos.
-- NPCs usam peças ancoradas movidas diretamente (sem Motor6D).
-- Somente o lobo do jogador usa juntas ligadas ao Humanoid invisível.
local function arte(root,pai,tipo,escala,altura,cor,alfa,ancora)
    local g=modelo("LoboVisual") g.Parent=pai
    local nodes,olhos={},{}
    local pivots={}
    local bodyY=1.65
    local onca=tipo=="Onca"
    local cervo=tipo=="Veado"
    local coelho=tipo=="Coelho"
    local claro=coelho and RGB(225,214,200) or onca and RGB(245,219,161) or RGB(192,198,195)
    local escuro=coelho and RGB(108,89,80) or onca and RGB(66,45,29) or RGB(48,54,64)
    local preto=RGB(22,25,29)
    local function cf(x,y,z,rx,ry,rz)
        return C(x,y,z)*CFrame.Angles(math.rad(rx or 0),math.rad(ry or 0),math.rad(rz or 0))
    end
    local function node(n,tam,c,base,grupo,forma,classe)
        local pos=base.Position
        local localcf=C(pos*escala-V(0,altura,0))*base.Rotation
        local a=parte(g,n,tam*escala,c,root.CFrame*localcf,ancora,forma,classe)
        local m
        if not ancora then
            m=Instance.new("Motor6D")
            m.Part0=root m.Part1=a m.C0=localcf m.Parent=a
        end
        table.insert(nodes,{p=a,j=m,base=base,grupo=grupo,cor=c})
        return a
    end
    local function piv(n,x,y,z) pivots[n]=V(x,y,z) end
    piv("head",0,2.02,-1.18) piv("jaw",0,2.18,-1.98)
    piv("tail",0,1.75,1.28)
    if cervo then
        bodyY=2.25 piv("head",0,2.8,-0.93) piv("jaw",0,3.05,-1.92)
        piv("tail",0,2.4,1.15)
        node("Torax",V(1.02,1.35,2.45),cor,cf(0,2.25,0),"body")
        node("Ancas",V(1.14,1.25,1.3),cor,cf(0,2.2,0.87),"body")
        node("Peito",V(0.92,1.4,1.05),claro,cf(0,2.28,-0.94,-12),"body")
        node("Pescoco",V(0.75,1.67,0.86),cor,cf(0,2.85,-1.05,22),"head")
        node("Cabeca",V(0.9,0.88,1.2),cor,cf(0,3.4,-1.51),"head")
        node("Focinho",V(0.57,0.48,0.86),claro,cf(0,3.21,-2.02),"head")
        node("Nariz",V(0.5,0.3,0.31),preto,cf(0,3.24,-2.43),"head")
        node("Rabo branco",V(0.44,0.55,0.7),claro,cf(0,2.44,1.46,25),"tail")
        for _,l in ipairs({-1,1}) do
            node("Orelha",V(0.33,0.8,0.43),cor,cf(l*0.43,3.78,-1.35,0,0,-l*40),"head")
            node("Interior",V(0.19,0.5,0.21),claro,cf(l*0.5,3.78,-1.51,0,0,-l*40),"head")
            node("Chifre",V(0.15,1.07,0.16),RGB(174,155,115),cf(l*0.28,4.15,-1.27,-15,0,-l*18),"head")
            node("Ramo chifre",V(0.13,0.58,0.14),RGB(174,155,115),cf(l*0.48,4.3,-1.16,-38,0,-l*35),"head")
            local eye=node("Olho",V(0.19,0.22,0.18),RGB(103,72,39),cf(l*0.4,3.49,-1.79),"head")
            table.insert(olhos,eye)
            node("Pupila",V(0.1,0.14,0.1),preto,cf(l*0.45,3.49,-1.82),"head")
            node("Reflexo",V(0.045,0.045,0.045),RGB(255,255,244),cf(l*0.49,3.54,-1.85),"head")
        end
    elseif coelho then
        bodyY=1.0 piv("head",0,1.23,-0.62) piv("jaw",0,1.26,-1.1) piv("tail",0,1,0.65)
        node("Corpo",V(1.05,1.03,1.5),cor,cf(0,1,0.12),"body")
        node("Ancas",V(1.14,1.12,1.0),cor,cf(0,1,0.56),"body")
        node("Peito",V(0.75,0.86,0.7),claro,cf(0,1.08,-0.54),"body")
        node("Cabeca",V(0.85,0.86,0.86),cor,cf(0,1.53,-0.69),"head")
        node("Bochecha",V(0.74,0.43,0.6),claro,cf(0,1.39,-1.04),"head")
        node("Nariz",V(0.23,0.18,0.22),RGB(221,149,143),cf(0,1.48,-1.33),"head")
        node("Rabo fofo",V(0.63,0.57,0.56),claro,cf(0,1.15,1.24),"tail")
        for _,l in ipairs({-1,1}) do
            node("Orelha longa",V(0.29,1.27,0.28),cor,cf(l*0.28,2.37,-0.57,-10,0,-l*12),"head")
            node("Interior rosa",V(0.15,0.94,0.12),RGB(224,158,153),cf(l*0.28,2.36,-0.73,-10,0,-l*12),"head")
            local eye=node("Olho",V(0.24,0.26,0.2),RGB(99,67,46),cf(l*0.35,1.64,-0.91),"head")
            table.insert(olhos,eye)
            node("Pupila",V(0.13,0.17,0.12),preto,cf(l*0.40,1.64,-0.96),"head")
            node("Reflexo",V(0.06,0.06,0.06),RGB(255,255,255),cf(l*0.44,1.70,-1.0),"head")
        end
    else
        node("Torax",V(1.55,1.25,2.54),cor,cf(0,1.7,-0.04),"body")
        node("Ancas",V(1.41,1.19,1.48),cor,cf(0,1.66,0.94),"body")
        node("Ombros",V(1.65,1.5,1.35),cor,cf(0,1.8,-0.83),"body")
        node("Peito",V(1.25,1.31,1.28),claro,cf(0,1.63,-1.05),"body")
        node("Dorso",V(1.14,0.55,2.7),escuro,cf(0,2.12,0.08),"body")
        node("Pescoco",V(1.16,1.35,1.27),cor,cf(0,2.12,-1.1,17),"head")
        node("Crina",V(1.29,1.13,1.12),alfa and escuro or cor,cf(0,2.2,-1.18),"head")
        node("Cabeca",V(1.39,1.15,1.42),cor,cf(0,2.43,-1.71),"head")
        node("Focinho",V(0.83,0.57,onca and 0.81 or 1.03),claro,cf(0,2.24,-2.30),"head")
        node("Mandibula",V(0.72,0.25,0.86),escuro,cf(0,2.02,-2.28),"jaw")
        node("Nariz",V(0.58,0.32,0.36),preto,cf(0,2.27,-2.76),"head")
        node("Brilho nariz",V(0.23,0.08,0.06),RGB(120,128,131),cf(-0.08,2.39,-2.91),"head")
        for _,l in ipairs({-1,1}) do
            node("Bochecha",V(0.48,0.64,0.88),claro,cf(l*0.51,2.28,-1.82,0,0,l*13),"head")
            node("Tufo de pelo",V(0.36,0.75,0.7),cor,cf(l*0.49,2.3,-1.43,0,0,l*20),"head",nil,"WedgePart")
            if onca then
                node("Orelha redonda",V(0.52,0.5,0.38),escuro,cf(l*0.51,3.03,-1.63),"head")
                node("Interior",V(0.3,0.29,0.16),claro,cf(l*0.51,3.04,-1.81),"head")
                for j=1,7 do
                    node("Roseta",V(0.09,0.24+(j%2)*0.12,0.28),escuro,
                        cf(l*(0.68-(j%3)*0.04),1.6+(j%3)*0.22,-0.92+j*0.32,0,0,j*21),"body")
                end
            else
                node("Orelha triangular",V(0.48,0.83,0.38),cor,cf(l*0.48,3.1,-1.55,0,0,-l*15),"head",nil,"WedgePart")
                node("Interior orelha",V(0.26,0.52,0.18),escuro,cf(l*0.48,3.1,-1.78,0,0,-l*15),"head")
            end
            local eye=node("Olho",V(0.29,0.27,0.24),alfa and RGB(104,224,255) or RGB(240,181,56),
                cf(l*0.48,2.53,-2.18),"head")
            table.insert(olhos,eye)
            node("Pupila",V(0.13,0.18,0.13),preto,cf(l*0.48,2.53,-2.29),"head")
            node("Reflexo",V(0.065,0.065,0.065),RGB(255,255,255),cf(l*0.52,2.59,-2.35),"head")
        end
        node("Rabo base",V(0.53,0.55,1.14),cor,cf(0,1.84,1.73,-16),"tail")
        node("Rabo meio",V(0.43,0.46,0.96),cor,cf(0,1.75,2.57,20),"tail")
        node("Rabo ponta",V(0.35,0.35,0.58),escuro,cf(0,1.55,3.11,24),"tail")
    end

    -- Coxas, canelas e pés separados; proporções por espécie
    local legY=cervo and 2.05 or coelho and 0.86 or 1.48
    local legX=cervo and 0.37 or coelho and 0.39 or 0.54
    local front=cervo and -0.8 or coelho and -0.43 or -1.0
    local back=cervo and 0.8 or coelho and 0.67 or 0.95
    local i=0
    for _,x in ipairs({-legX,legX}) do
        for _,z in ipairs({front,back}) do
            i+=1 local gr="leg"..i piv(gr,x,legY,z)
            local largo=cervo and 0.24 or coelho and (z>0 and 0.49 or 0.28) or 0.44
            node("Coxa",V(largo,legY*0.62,largo*1.25),cor,
                cf(x,legY*0.79,z, z>0 and -12 or 8),gr)
            node("Canela",V(largo*0.65,legY*0.67,largo*0.79),escuro,
                cf(x,legY*0.36,z+0.08,z>0 and 12 or -5),gr)
            node("Pe",V(largo*1.08,0.24,largo*1.5),cervo and preto or claro,
                cf(x,0.13,z-0.11),gr)
        end
    end
    return {g=g,root=root,nodes=nodes,olhos=olhos,piv=pivots,s=escala,altura=altura,
        tipo=tipo,fase=0,ancora=ancora}
end

-- Poses explícitas: o root lógico determina a posição,
-- as patas se movem independentemente de física/streaming.
local function redor(p,rot) return C(p)*rot*C(-p) end
local function anim(a,dt,t,vel,estado,hit,ataque)
    if not a or not a.g.Parent then return end
    local andar=math.clamp(vel/15,0,1)
    local repouso=estado=="Descansar"
    local bebe=estado=="Beber" or estado=="Pastar" or estado=="Comer"
    local nada=estado=="Nadar"
    a.fase+=dt*(5+vel*0.5)*andar
    local coelho=a.tipo=="Coelho"
    local bob=math.sin(a.fase*2)*(coelho and 0.17 or 0.055)*andar+math.sin(t*2)*0.025
    if repouso then bob-=0.55 end
    if nada then bob+=0.85 end
    local head=C(0,bebe and -0.27 or 0,ataque and -0.24 or 0)*
        redor(a.piv.head,CFrame.Angles(bebe and -0.46 or ataque and -0.22 or math.sin(t*2)*0.04,0,0))
    local tail=redor(a.piv.tail,CFrame.Angles(0,math.sin(t*(repouso and 3 or 6))*0.31,0))
    local jaw=redor(a.piv.jaw,CFrame.Angles(ataque and -0.46 or bebe and math.sin(t*12)*0.07 or 0,0,0))
    local base=a.root.CFrame
    for _,n in ipairs(a.nodes) do
        local f=n.base
        if n.grupo=="head" then f=head*f
        elseif n.grupo=="jaw" then f=head*jaw*f
        elseif n.grupo=="tail" then f=tail*f
        elseif string.sub(n.grupo,1,3)=="leg" then
            local i=tonumber(string.sub(n.grupo,4)) or 1
            local phase=(i==1 or i==4) and 0 or math.pi
            if coelho then phase=i%2==0 and math.pi or 0 end
            local ang=repouso and (i%2==0 and 1.05 or -0.9) or math.sin(a.fase+phase)*0.65*andar
            f=redor(a.piv[n.grupo],CFrame.Angles(ang,0,0))*f
        end
        local pos=f.Position*a.s+V(0,bob*a.s-a.altura,0)
        local cf=C(pos)*f.Rotation
        if n.j then n.j.C0=cf else n.p.CFrame=base*cf end
        if n.grupo=="body" then
            local col=hit and n.cor:Lerp(RGB(255,92,70),0.52) or n.cor
            if n.p.Color~=col then n.p.Color=col end
        end
    end
    for _,o in ipairs(a.olhos) do
        local mat=noite and Enum.Material.Neon or Enum.Material.SmoothPlastic
        if o.Material~=mat then o.Material=mat end
    end
end

-- Avatar invisível e evolução visual, preservando natação e controles
local function ocultar(a)
    if a.Name=="LoboVisual" or a:FindFirstAncestor("LoboVisual") then return end
    if a:IsA("BasePart") or a:IsA("Decal") or a:IsA("Texture") then a.Transparency=1 end
end
local function atualizaLobo(pl)
    local c,h,r=vivo(pl) if not r then return end
    local e,i=etapa(pl)
    if visuais[pl] and visuais[pl].g.Parent==c and visuais[pl].estagio==i then return end
    if visuais[pl] and visuais[pl].g.Parent then visuais[pl].g:Destroy() end
    local altura=r.Size.Y/2+h.HipHeight
    if h.RigType==Enum.HumanoidRigType.R6 then
        local a=c:FindFirstChild("Left Leg") altura+=a and a.Size.Y or 2
    end
    local v=arte(r,c,"Lobo",e.s,altura,e.cor,i==4,false)
    v.estagio=i visuais[pl]=v
end
local function jogador(pl)
    if perfis[pl] then return end
    perfis[pl]={visitados={},carregado=false}
    pl:SetAttribute("XP",0) pl:SetAttribute("Nivel",1) pl:SetAttribute("Estagio","Filhote")
    pl:SetAttribute("Bando",0) pl:SetAttribute("Ordem","Seguir") pl.RespawnLocation=spawn
    local function nascer(c)
        local h=c:WaitForChild("Humanoid") c:WaitForChild("HumanoidRootPart")
        pl:SetAttribute("Fome",100) pl:SetAttribute("Sede",100) pl:SetAttribute("Correndo",false)
        h.WalkSpeed=etapa(pl).vel h.AutoRotate=true
        h.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
        for _,a in ipairs(c:GetDescendants()) do ocultar(a) end
        c.DescendantAdded:Connect(ocultar) atualizaLobo(pl)
    end
    pl.CharacterAdded:Connect(nascer)
    if pl.Character then task.spawn(nascer,pl.Character) end
    task.spawn(function()
        if not store then return end
        local ok,d=pcall(function() return store:GetAsync("p_"..pl.UserId) end)
        if not pl.Parent or not perfis[pl] then return end
        if ok then
            if type(d)=="table" then
                if type(d.Biomas)=="table" then for k in pairs(d.Biomas) do perfis[pl].visitados[k]=true end end
                xp(pl,math.max(0,tonumber(d.XP) or 0))
            end
            perfis[pl].carregado=true
        else warn("V6: DataStore indisponível; progresso nesta sessão") end
    end)
end
P.PlayerAdded:Connect(jogador)
for _,pl in ipairs(P:GetPlayers()) do jogador(pl) end

-- Biomas, sobrevivência e XP
local function bioma(x,z)
    local n=math.noise(x/48,z/48,17)
    local function s(a,b,v) local t=math.clamp((v-a)/(b-a),0,1) return t*t*(3-2*t) end
    local rio=110+math.sin(z/100)*75+math.sin(z/55)*25
    if s(40,300,x+n*60)*s(20,300,-z)>0.48 or math.max(math.abs(x),math.abs(z))>570 then return "Montanha" end
    if math.abs(x-rio)<34+math.noise(z/100,0,9)*8 then return "Praia" end
    if s(30,260,x+n*60)*s(20,260,z)>0.55 then return "Pantanal" end
    if s(-140,80,-z+n*60)>0.55 then return "Cerrado" end
    return "Selva"
end
task.spawn(function()
    local t=0
    while task.wait(1) do
        t+=1
        for _,pl in ipairs(P:GetPlayers()) do
            local _,h,r=vivo(pl)
            if r and perfis[pl] then
                local corr=pl:GetAttribute("Correndo") and r.AssemblyLinearVelocity.Magnitude>10
                somar(pl,"Fome",corr and -0.36 or -0.12)
                somar(pl,"Sede",corr and -0.62 or -0.23)
                local vazio=pl:GetAttribute("Fome")<=0 or pl:GetAttribute("Sede")<=0
                local e=etapa(pl)
                h.WalkSpeed=vazio and 11 or (pl:GetAttribute("Correndo") and e.vel+10 or e.vel)
                if vazio then h:TakeDamage(3) end
                local b=bioma(r.Position.X,r.Position.Z) pl:SetAttribute("Bioma",b)
                if not perfis[pl].visitados[b] then perfis[pl].visitados[b]=true xp(pl,25) end
                if t%60==0 then task.spawn(salvar,pl) end
            end
        end
    end
end)
for _,a in ipairs(mapa.AguaPotavel:GetChildren()) do
    prompt(a,"Beber","Água",13).Triggered:Connect(function(pl)
        local c,_,r=vivo(pl)
        if r and (r.Position-a.Position).Magnitude<16 then
            if somar(pl,"Sede",55)>=5 then xp(pl,8) end
            c:SetAttribute("BeberAte",os.clock()+1.4)
        end
    end)
end

-- IA usa chão lógico, não a altura do pivot visual
local function perto(pos)
    local alvo,dist,pl=nil,math.huge,nil
    for _,j in ipairs(P:GetPlayers()) do
        local _,_,r=vivo(j)
        if r then local d=(r.Position-pos).Magnitude
            if d<dist then alvo,dist,pl=r.Position,d,j end
        end
    end return alvo,dist,pl
end
local function ponto(near,origem)
    origem=origem or spawn.Position
    for i=1,110 do
        local x,z
        if near then
            local ang=R:NextNumber(0,6.28) local d=R:NextNumber(12,near==2 and 28 or 48)
            x,z=origem.X+math.cos(ang)*d,origem.Z+math.sin(ang)*d
        else x,z=R:NextNumber(-510,510),R:NextNumber(-510,510) end
        local a=chao(x,z)
        if livre(a,1.5) then
            local _,dist=perto(a)
            local min=near and 9 or 85
            local separado=true
            for _,s in pairs(animais) do if (s.pos-a).Magnitude<4 then separado=false break end end
            if dist>min and separado then return a end
        end
    end
end
local function waypoint(s,raio)
    for i=1,12 do
        local ang=R:NextNumber(0,math.pi*2) local d=R:NextNumber(6,raio or 28)
        local a=chao(s.pos.X+math.cos(ang)*d,s.pos.Z+math.sin(ang)*d)
        if livre(a,1.2) and math.abs(a.Y-s.pos.Y)<12 then return a end
    end
    return s.pos+V(R:NextNumber(-6,6),0,R:NextNumber(-6,6))
end
local function mudar(s,estado,dur)
    s.estado=estado s.ate=os.clock()+dur
    s.g:SetAttribute("Estado",estado)
end
local function andar(s,destino,vel,dt,salto)
    local d=V(destino.X-s.pos.X,0,destino.Z-s.pos.Z)
    if d.Magnitude<0.25 or vel<=0 then return 0 end
    local dir=d.Unit
    local step=math.min(d.Magnitude,vel*dt)
    for _,ang in ipairs({0,35,-35,70,-70,112,-112,170}) do
        local u=CFrame.Angles(0,math.rad(ang),0):VectorToWorldSpace(dir)
        local nx,nz=s.pos.X+u.X*step,s.pos.Z+u.Z*step
        local a=chao(nx,nz)
        if a and a.Y>13.2 and math.abs(a.Y-s.pos.Y)<math.max(1.25,step*1.25)
            and math.abs(nx)<535 and math.abs(nz)<535 then
            local origem=s.pos+V(0,math.min(s.altura,1.3),0)
            local lado=V(-u.Z,0,u.X)*(s.tipo=="Veado" and 0.5 or 0.38)
            local livre1=not W:Raycast(origem+lado,u*(step+0.65),obst)
            local livre2=not W:Raycast(origem-lado,u*(step+0.65),obst)
            if livre1 and livre2 then
                local anterior=s.pos
                s.pos=a
                local mistura=s.dir:Lerp(u,math.min(1,dt*7))
                s.dir=horizontal(mistura)
                s.dist+=(a-anterior).Magnitude
                local ponto=a+V(0,s.altura+(salto or 0),0)
                -- Esta é a posição física de todas as peças ancoradas.
                s.root.CFrame=CFrame.lookAt(ponto,ponto+s.dir)
                s.preso=0
                return (a-anterior).Magnitude/dt
            end
        end
    end
    s.preso+=dt
    if s.preso>0.7 then s.destino=waypoint(s,25) end
    if s.preso>3 then
        -- Procura um local próximo livre; evita ficar preso para sempre
        local a=waypoint(s,12)
        if livre(chao(a.X,a.Z),1.5) then
            local p=chao(a.X,a.Z) s.pos=p
            s.root.CFrame=C(p+V(0,s.altura,0))*s.root.CFrame.Rotation
        end
        s.preso=0
    end
    return 0
end

local function danoVisual(s,n)
    s.hit=os.clock()+0.22
    local b=Instance.new("BillboardGui")
    b.Size=UDim2.fromOffset(82,42) b.StudsOffset=V(0,2.7,0)
    b.AlwaysOnTop=true b.Adornee=s.root b.Parent=s.root
    local t=Instance.new("TextLabel")
    t.Size=UDim2.fromScale(1,1) t.BackgroundTransparency=1
    t.Text="-"..math.floor(n) t.TextColor3=RGB(255,105,70)
    t.TextStrokeTransparency=0.12 t.TextScaled=true t.Font=Enum.Font.GothamBlack t.Parent=b
    Tween:Create(b,TweenInfo.new(0.6),{StudsOffset=V(0,4.5,0)}):Play()
    Debris:AddItem(b,0.75)
end
local function carne(pos)
    local a=parte(runtime,"Carne",V(1.4,0.65,1.1),RGB(167,79,58),C(pos),true)
    local porcoes=3
    prompt(a,"Comer","Carne",9).Triggered:Connect(function(pl)
        local c,_,r=vivo(pl)
        if not a.Parent or not r or (r.Position-a.Position).Magnitude>11 then return end
        if (pl:GetAttribute("Fome") or 100)>=100 then return end
        porcoes-=1
        if somar(pl,"Fome",22)>0 then xp(pl,12) end
        c:SetAttribute("BeberAte",os.clock()+0.7)
        if porcoes<=0 then a:Destroy() else a.Size*=0.72 end
    end)
    Debris:AddItem(a,90)
end
local criar
local function ferir(s,n,pl,origem)
    if not s or not animais[s.g] or s.hp<=0 then return false end
    s.hp=math.max(0,s.hp-n)
    s.g:SetAttribute("PV",s.hp)
    danoVisual(s,n)
    s.fuga=origem or s.pos+V(1,0,0)
    s.fugaAte=os.clock()+5
    if s.hp<=0 then
        local tipo=s.tipo
        local pos=s.pos+V(0,0.5,0)
        animais[s.g]=nil s.g:Destroy()
        carne(pos)
        if pl then xp(pl,tipo=="Onca" and 85 or tipo=="Veado" and 45 or 28) end
        if tipo~="Onca" then task.delay(10,function() criar(tipo,false) end) end
    end
    return true
end
local function contar(pl)
    local n=0 for _,s in pairs(animais) do if s.dono==pl then n+=1 end end
    pl:SetAttribute("Bando",n) return n
end
local function alvoPerto(pos,lim,presasApenas)
    local alvo=nil
    for _,s in pairs(animais) do
        if s.hp>0 and (s.tipo=="Coelho" or s.tipo=="Veado" or (not presasApenas and s.tipo=="Onca")) then
            local d=(s.pos+V(0,1.5,0)-pos).Magnitude
            if d<lim then alvo,lim=s,d end
        end
    end return alvo,lim
end

-- Gerador de NPCs: cada um nasce em posição válida e recebe estado Andar
criar=function(tipo,near,origem,mae)
    local a=ponto(near,origem)
    if not a then
        if not near then task.delay(5,function() criar(tipo,false) end) end
        return nil
    end
    local escala=tipo=="Coelho" and 0.68 or tipo=="Veado" and 1.0 or tipo=="Onca" and 1.15 or 0.95
    if mae then escala*=0.62 end
    local cor=tipo=="Coelho" and RGB(155,134,117) or tipo=="Veado" and RGB(157,108,62)
        or tipo=="Onca" and RGB(213,154,62) or RGB(108,115,123)
    local altura=tipo=="Veado" and 2.4 or tipo=="Coelho" and 1.05 or 2.2
    local g=modelo(tipo=="Lobo" and "LoboSelvagem" or tipo)
    local root=parte(g,"Raiz",V(1,1,1),RGB(0,0,0),C(a+V(0,altura,0)),true)
    root.Transparency=1 g.PrimaryPart=root
    local vis=arte(root,g,tipo,escala,altura,cor,false,true)
    local hp=tipo=="Coelho" and 45 or tipo=="Veado" and 80 or tipo=="Onca" and 130 or 100
    local s={g=g,root=root,vis=vis,tipo=tipo,altura=altura,pos=a,dir=V(0,0,-1),hp=hp,
        max=hp,mae=mae,dist=0,preso=0,ataque=0,hit=0,idle=0,pertoSpawn=near~=nil and near~=false,
        fase=R:NextNumber(0,6.28)}
    g:SetAttribute("Tipo",tipo)
    g:SetAttribute("PV",hp) g:SetAttribute("PVMax",hp)
    g:SetAttribute("Alvo",tipo~="Lobo")
    animais[g]=s
    s.destino=waypoint(s,22)
    mudar(s,"Andar",R:NextNumber(3.5,6))
    g.Parent=runtime
    if tipo=="Lobo" then
        s.prm=prompt(root,"Recrutar","Lobo selvagem",11)
        s.prm.Triggered:Connect(function(pl)
            local _,_,r=vivo(pl)
            if not r or s.dono or contar(pl)>=3 or (r.Position-root.Position).Magnitude>13 then return end
            s.dono=pl s.prm.Enabled=false g.Name="LoboCompanheiro"
            s.slot=contar(pl) xp(pl,50)
            mudar(s,"Seguir",10)
        end)
    end
    return s
end

-- Conecta ataque imediatamente, antes da criação da fauna
remote.OnServerEvent:Connect(function(pl,acao,valor)
    local c,h,r=vivo(pl) if not r then return end
    if acao=="Correr" and typeof(valor)=="boolean" then
        pl:SetAttribute("Correndo",valor)
        if (pl:GetAttribute("Fome") or 100)>0 and (pl:GetAttribute("Sede") or 100)>0 then
            h.WalkSpeed=valor and etapa(pl).vel+10 or etapa(pl).vel
        end
    elseif acao=="Seguir" then pl:SetAttribute("Ordem","Seguir")
    elseif acao=="Esperar" then pl:SetAttribute("Ordem","Esperar")
    elseif acao=="Atacar" then
        local t=os.clock()
        if t-(ultimo[pl] or 0)<0.55 then return end
        ultimo[pl]=t c:SetAttribute("AtaqueAte",t+0.31)
        local s=alvoPerto(r.Position,10.5,false)
        if s then
            ferir(s,etapa(pl).dano,pl,r.Position)
            remote:FireClient(pl,"Acerto")
        else remote:FireClient(pl,"Errou") end
    end
end)
print("V6 SERVIDOR: combate e controles conectados")

-- Fauna diversa próxima ao spawn: coelhos, veados e lobos
local inicial={}
local function seguro(tipo,near,origem,mae)
    local ok,s=pcall(criar,tipo,near,origem,mae)
    if not ok then warn("V6 spawn de "..tipo..": "..tostring(s)) return nil end
    return s
end
local function gerar()
    for _,tipo in ipairs({"Coelho","Coelho","Veado","Veado","Lobo","Lobo","Lobo"}) do
        local s=seguro(tipo,true)
        if s then table.insert(inicial,s) end
    end
    -- Filhotes seguem a mãe, além dos adultos explorando
    for _,s in ipairs(inicial) do
        if s.tipo=="Coelho" or s.tipo=="Veado" then seguro(s.tipo,2,s.pos,s) end
    end
    for i=1,13 do seguro(i%3==0 and "Veado" or "Coelho",false) end
    for i=1,5 do seguro("Lobo",false) end
    seguro("Onca",false)
    local total=0 for _ in pairs(animais) do total+=1 end
    print("V6 NPCs criados:",total," | adultos próximos ao spawn:",#inicial)
    task.delay(10,function()
        local mov=0
        for _,s in ipairs(inicial) do if s.dist>=2 then mov+=1 end end
        print("V6 DIAGNÓSTICO 10s: NPCs próximos que andaram pelo menos 2 studs:",mov,"/",#inicial)
    end)
end

-- Estados: pastar, beber, andar, descansar, brincar, fugir e caçar
local function aguaPerto(s)
    local a,dist=nil,75
    for _,f in ipairs(mapa.AguaPotavel:GetChildren()) do
        local d=(f.Position-s.pos).Magnitude
        if d<dist then
            -- Procura chão seco próximo à água, não manda a presa afundar.
            local dir=horizontal(s.pos-f.Position)
            for off=6,20,4 do
                local p=chao(f.Position.X+dir.X*off,f.Position.Z+dir.Z*off)
                if livre(p,1) then a,dist=p,d break end
            end
        end
    end
    return a
end
local function ameaca(s,radius)
    local pos,d=perto(s.pos)
    if not pos then d=math.huge end
    for _,o in pairs(animais) do
        if o~=s and (o.tipo=="Onca" or o.tipo=="Lobo") then
            local dist=(o.pos-s.pos).Magnitude
            if dist<d then pos,d=o.pos,dist end
        end
    end
    return d<radius and pos or nil
end
local function decidir(s)
    local n=os.clock()
    if s.tipo=="Coelho" or s.tipo=="Veado" then
        local perigo=s.fugaAte and s.fugaAte>n and s.fuga or ameaca(s,noite and 43 or 29)
        if perigo then
            local dir=horizontal(s.pos-perigo)
            s.destino=s.pos+dir*32 mudar(s,"Fugir",2)
            return s.tipo=="Veado" and 16 or 12,0
        elseif s.mae and animais[s.mae.g] and (s.mae.pos-s.pos).Magnitude>5 then
            s.destino=s.mae.pos mudar(s,"Seguir",2) return 11,0
        end
    elseif s.tipo=="Onca" then
        local pos,d,pl=perto(s.pos)
        if noite then
            local presa,dp=alvoPerto(s.pos,70,true)
            if pos and d<90 and (not presa or d<dp) then
                s.destino=pos mudar(s,"Cacar",1)
                if d<5.5 then
                    if n-s.ataque>1.3 then
                        local _,h=vivo(pl) if h then h:TakeDamage(12) end
                        s.ataque=n
                    end return 0,0
                end return 22,0
            elseif presa then
                s.destino=presa.pos mudar(s,"Cacar",1)
                if dp<4.5 then if n-s.ataque>1.3 then ferir(presa,25,nil,s.pos) s.ataque=n end return 0,0 end
                return 17,0
            end
        elseif pos and d<50 then
            s.destino=s.pos+horizontal(s.pos-pos)*35 mudar(s,"Fugir",2) return 20,0
        end
    elseif s.dono then
        local c,h,r=vivo(s.dono)
        if not r or s.dono:GetAttribute("Ordem")=="Esperar" then
            s.idle+=0.1 mudar(s,s.idle>3 and "Descansar" or "Esperar",1) return 0,0
        end
        local presa=alvoPerto(r.Position,28,true)
        if presa then
            s.destino=presa.pos mudar(s,"Cacar",1)
            if (s.pos-presa.pos).Magnitude<4.5 then
                if n-s.ataque>0.9 then ferir(presa,20,s.dono,s.pos) s.ataque=n end
                return 0,0
            end return 21,0
        end
        local ix=s.slot or 1
        local dest=(r.CFrame*C((ix-2)*3.4,0,5+ix)).Position
        if (dest-s.pos).Magnitude>5.5 then
            s.idle=0 s.destino=dest mudar(s,"Seguir",1)
            return math.clamp((dest-s.pos).Magnitude*1.9,12,31),0
        end
        s.idle+=0.1
        if s.idle>2 and math.sin(n*0.7+s.fase)>0.985 then
            s.destino=s.pos+r.CFrame.RightVector*4 mudar(s,"Brincar",1)
            return 5,math.abs(math.sin(n*10))*0.6
        end
        mudar(s,s.idle>5 and "Descansar" or "Esperar",1) return 0,0
    end

    if n>s.ate or (s.estado=="Andar" and (s.destino-s.pos).Magnitude<1.5)
        or s.estado=="Fugir" or s.estado=="Cacar" then
        local sorte=R:NextNumber()
        if sorte<0.52 then s.destino=waypoint(s,24) mudar(s,"Andar",R:NextNumber(4,7))
        elseif sorte<0.68 then mudar(s,"Pastar",R:NextNumber(2,4))
        elseif sorte<0.81 then mudar(s,"Descansar",R:NextNumber(2,5))
        elseif sorte<0.9 then s.destino=waypoint(s,10) mudar(s,"Brincar",2)
        else
            local a=aguaPerto(s)
            if a then s.destino=a mudar(s,"IrBeber",8)
            else s.destino=waypoint(s,22) mudar(s,"Andar",4) end
        end
    end
    if s.estado=="IrBeber" then
        if (s.destino-s.pos).Magnitude<2.5 then mudar(s,"Beber",3) return 0,0 end
        return 6,0
    end
    if s.estado=="Andar" then return s.tipo=="Coelho" and 4.5 or 5.5,0 end
    if s.estado=="Brincar" then return 5,math.abs(math.sin(n*10))*0.55 end
    return 0,0
end

-- Pássaros com corpo, pescoço, asas, olhos, bico e cauda
for i,a in ipairs(mapa.Poleiros:GetChildren()) do
    if #aves>=14 then break end
    local g=modelo("Passaro")
    local cor=i%2==0 and RGB(42,150,126) or RGB(55,112,190)
    local body=parte(g,"Corpo",V(0.66,0.66,1.2),cor,C(),true)
    g.PrimaryPart=body
    parte(g,"Peito",V(0.57,0.56,0.68),RGB(231,215,152),C(0,-0.12,-0.32),true)
    parte(g,"Cabeca",V(0.52,0.54,0.62),cor,C(0,0.3,-0.55),true)
    parte(g,"Bico",V(0.26,0.22,0.42),RGB(249,181,58),C(0,0.24,-0.92),true,nil,"WedgePart")
    local asas={}
    for _,l in ipairs({-1,1}) do
        parte(g,"Olho",V(0.1,0.11,0.09),RGB(23,26,29),C(l*0.23,0.34,-0.73),true)
        parte(g,"Reflexo",V(0.04,0.04,0.04),RGB(255,255,255),C(l*0.27,0.37,-0.77),true)
        local a1=parte(g,"Asa",V(0.9,0.16,0.66),cor,C(l*0.66,0,0),true)
        local a2=parte(g,"Penas",V(0.94,0.13,0.46),RGB(30,67,100),C(l*1.35,0,0.02),true)
        asas[l]={a1,a2}
        parte(g,"Cauda",V(0.21,0.12,0.8),cor,C(l*0.17,0,0.8)*CFrame.Angles(0,l*0.2,0),true)
        parte(g,"Pe",V(0.12,0.16,0.22),RGB(107,76,40),C(l*0.19,-0.39,0),true)
    end
    local pos=a.Value+V(0,0.53,0)
    g:PivotTo(C(pos)) g.Parent=runtime
    table.insert(aves,{g=g,pos=pos,asas=asas,fase=i*2})
end
for i=1,24 do
    local z=i<=12 and spawn.Position.Z+R:NextNumber(-45,45) or R:NextNumber(-480,480)
    local x=i<=12 and spawn.Position.X+R:NextNumber(-45,45) or 140+math.sin(z/100)*75
    local a=chao(x,z)
    if a then
        local v=parte(runtime,"Vagalume",V(0.18,0.18,0.18),RGB(237,255,112),C(a),true)
        v.Material=Enum.Material.Neon v.Transparency=1
        table.insert(lumes,{p=v,pos=a+V(0,2.7,0),fase=i})
    end
end

-- Loop em duas frequências: jogadores responsivos, fauna moderada.
-- Falha de um animal é isolada; o ataque continua funcionando.
local t,acc,aJog=0,0,0
local hora=16.5 local noiteAnterior=false
Run.Heartbeat:Connect(function(dt)
    t+=dt acc+=dt aJog+=dt hora=(hora+dt*24/360)%24
    noite=hora>=18.5 or hora<6
    if aJog>=0.045 then
        local delta=aJog aJog=0
        for _,pl in ipairs(P:GetPlayers()) do
            local c,h,r=vivo(pl)
            if r then
                local ok,err=pcall(function()
                    atualizaLobo(pl)
                    local pos=r.Position
                    if math.abs(pos.X)>635 or math.abs(pos.Z)>635 or pos.Y< -25 then
                        c:PivotTo(spawn.CFrame*C(0,5,0)) r.AssemblyLinearVelocity=V(0,0,0)
                    end
                    local vel=r.AssemblyLinearVelocity
                    local beber=(c:GetAttribute("BeberAte") or 0)>os.clock()
                    local atacar=(c:GetAttribute("AtaqueAte") or 0)>os.clock()
                    anim(visuais[pl],delta,t,V(vel.X,0,vel.Z).Magnitude,
                        h:GetState()==Enum.HumanoidStateType.Swimming and "Nadar" or beber and "Beber" or "Andar",false,atacar)
                end)
                if not ok and not pl:GetAttribute("AvisoVisual") then
                    pl:SetAttribute("AvisoVisual",true) warn("V6 visual:",err)
                end
            end
        end
    end
    if acc<0.1 then return end
    local delta=math.min(acc,0.25) acc=0
    L.ClockTime=hora
    local luz=math.clamp(math.sin((hora-6)/24*math.pi*2)*1.6,0,1)
    L.Brightness=0.8+1.8*luz
    L.OutdoorAmbient=RGB(65,83,121):Lerp(RGB(130,145,137),luz)
    mapa:SetAttribute("Hora",hora) mapa:SetAttribute("Noite",noite)
    if noite and not noiteAnterior then
        for _,pl in ipairs(P:GetPlayers()) do
            local _,_,r=vivo(pl)
            if r then
                local existe=false
                for _,s in pairs(animais) do if s.tipo=="Onca" and (s.pos-r.Position).Magnitude<130 then existe=true end end
                if not existe then
                    for g,s in pairs(animais) do if s.tipo=="Onca" then animais[g]=nil g:Destroy() end end
                    seguro("Onca",true,r.Position+V(40,0,0))
                end
                break
            end
        end
    end
    noiteAnterior=noite

    for g,s in pairs(animais) do
        if not g.Parent then animais[g]=nil continue end
        local ok,err=pcall(function()
            local vel,salto=decidir(s)
            local real=andar(s,s.destino,vel,delta,salto)
            anim(s.vis,delta,t,real,s.estado,(s.hit or 0)>os.clock(),os.clock()-s.ataque<0.3)
        end)
        if not ok and not s.erro then
            s.erro=true warn("V6 IA "..s.tipo..": "..tostring(err))
        end
    end
    for _,a in ipairs(aves) do
        local ciclo=(t+a.fase)%30 local pos,voo
        if ciclo<6 then pos=a.pos voo=false
        elseif ciclo<10 then pos=a.pos:Lerp(a.pos+V(17,8,0),(ciclo-6)/4) voo=true
        elseif ciclo<25 then local ang=(ciclo-10)/15*6.28
            pos=a.pos+V(math.cos(ang)*17,8+math.sin(ang)*3,math.sin(ang)*17) voo=true
        else pos=(a.pos+V(17,8,0)):Lerp(a.pos,(ciclo-25)/5) voo=true end
        local d=pos-a.g:GetPivot().Position d=V(d.X,0,d.Z)
        local cf=d.Magnitude>0.05 and CFrame.lookAt(pos,pos+d) or C(pos)
        a.g:PivotTo(cf)
        for _,l in ipairs({-1,1}) do
            local flap=voo and math.sin(t*20)*0.68 or -0.85
            local asa=cf*C(l*0.32,0,0)*CFrame.Angles(0,0,l*flap)
            a.asas[l][1].CFrame=asa*C(l*0.48,0,0)
            a.asas[l][2].CFrame=asa*C(l*1.12,0,0.08)
        end
    end
    for _,v in ipairs(lumes) do
        v.p.Transparency=noite and (math.sin(t*3+v.fase)>0 and 0.05 or 0.65) or 1
        if noite then v.p.Position=v.pos+V(math.sin(t+v.fase)*2,math.sin(t*1.5+v.fase),math.cos(t+v.fase)*2) end
    end
end)
task.spawn(gerar)
P.PlayerRemoving:Connect(function(pl)
    salvar(pl) perfis[pl]=nil visuais[pl]=nil ultimo[pl]=nil
    for _,s in pairs(animais) do if s.dono==pl then
        s.dono=nil s.g.Name="LoboSelvagem"
        if s.prm then s.prm.Enabled=true end
    end end
end)
game:BindToClose(function() for _,pl in ipairs(P:GetPlayers()) do salvar(pl) end end)
print("V6 pronta: IA ancorada, sobrevivência, evolução e combate")

]==]
    S.Parent=SSS

    -- CLIENTE: HUD e comandos
    local CL=Instance.new("LocalScript") CL.Name="SelvaViva_LoboControle"
    CL.Source=[==[
local pl=game.Players.LocalPlayer
local UIS=game:GetService("UserInputService")
local evento=game.ReplicatedStorage:WaitForChild("SelvaViva_Acao")
local gui=Instance.new("ScreenGui") gui.Name="SelvaViva_HUD" gui.ResetOnSpawn=false
gui.Parent=pl:WaitForChild("PlayerGui")
local painel=Instance.new("Frame") painel.Size=UDim2.fromOffset(228,174)
painel.AnchorPoint=Vector2.new(1,0) painel.Position=UDim2.new(1,-15,0,65)
painel.BackgroundColor3=Color3.fromRGB(21,36,31) painel.BackgroundTransparency=0.16 painel.Parent=gui
Instance.new("UICorner",painel).CornerRadius=UDim.new(0,12)
local function label(pai,txt,dim,pos,tam)
    local a=Instance.new("TextLabel") a.Size=dim a.Position=pos
    a.Text=txt a.TextSize=tam a.Font=Enum.Font.GothamBold
    a.TextColor3=Color3.new(1,1,1) a.BackgroundTransparency=1 a.Parent=pai return a
end
local function barra(nome,y,cor)
    local fundo=Instance.new("Frame") fundo.Size=UDim2.new(1,-20,0,25)
    fundo.Position=UDim2.fromOffset(10,y) fundo.BackgroundColor3=Color3.fromRGB(45,55,48)
    fundo.ClipsDescendants=true fundo.Parent=painel
    Instance.new("UICorner",fundo).CornerRadius=UDim.new(0,7)
    local fill=Instance.new("Frame") fill.Size=UDim2.fromScale(1,1)
    fill.BackgroundColor3=cor fill.BorderSizePixel=0 fill.Parent=fundo
    Instance.new("UICorner",fill).CornerRadius=UDim.new(0,7)
    local txt=label(fundo,"",UDim2.fromScale(1,1),UDim2.fromScale(0,0),12)
    local function atualizar()
        local v=pl:GetAttribute(nome) or (nome=="XP" and 0 or 100)
        local vis=nome=="XP" and v%100 or v
        fill.Size=UDim2.fromScale(vis/100,1)
        fill.BackgroundColor3=(nome~="XP" and v<=20) and Color3.fromRGB(235,72,59) or cor
        txt.Text=string.upper(nome).." "..math.floor(vis)..(nome=="XP" and "/100" or "%")
    end
    pl:GetAttributeChangedSignal(nome):Connect(atualizar) atualizar()
end
local nivel=label(painel,"",UDim2.new(1,0,0,24),UDim2.fromOffset(0,0),14)
barra("Fome",27,Color3.fromRGB(220,149,47))
barra("Sede",56,Color3.fromRGB(48,160,225))
barra("XP",85,Color3.fromRGB(104,204,112))
local bando=label(painel,"",UDim2.new(1,0,0,25),UDim2.fromOffset(0,112),12)
local aviso=label(painel,"",UDim2.new(1,-4,0,25),UDim2.fromOffset(2,140),12)
aviso.TextColor3=Color3.fromRGB(255,220,115)
local banner=label(gui,"",UDim2.fromOffset(360,64),UDim2.new(0.5,-180,0,20),23)
banner.BackgroundColor3=Color3.fromRGB(33,86,62) banner.Visible=false
Instance.new("UICorner",banner).CornerRadius=UDim.new(0,14)
local ultimo=pl:GetAttribute("Estagio") or "Filhote"
local seq=0
local function hud()
    local e=pl:GetAttribute("Estagio") or "Filhote"
    nivel.Text=e.." | Nível "..(pl:GetAttribute("Nivel") or 1)
    bando.Text="Bando "..(pl:GetAttribute("Bando") or 0).."/3 | "..(pl:GetAttribute("Ordem") or "Seguir")
    local f,s=pl:GetAttribute("Fome") or 100,pl:GetAttribute("Sede") or 100
    aviso.Text=(f<=0 or s<=0) and "PERDENDO VIDA!" or
        (s<=20 and "Procure água!" or (f<=20 and "Precisa caçar!" or (pl:GetAttribute("Bioma") or "Selva")))
    if e~=ultimo then
        ultimo=e seq+=1 local token=seq
        banner.Text="EVOLUÇÃO! Agora você é "..e banner.BackgroundTransparency=0.1 banner.Visible=true
        task.delay(4,function() if seq==token then banner.Visible=false end end)
    end
end
for _,n in ipairs({"Estagio","Nivel","Bando","Ordem","Fome","Sede","Bioma"}) do
    pl:GetAttributeChangedSignal(n):Connect(hud)
end
hud()
local function camera(c)
    local h=c:WaitForChild("Humanoid") h.CameraOffset=Vector3.new(0,-0.9,0)
    if workspace.CurrentCamera then workspace.CurrentCamera.CameraSubject=h end
    evento:FireServer("Correr",false)
end
pl.CharacterAdded:Connect(camera)
if pl.Character then task.spawn(camera,pl.Character) end

-- Ataque independente do gameProcessed do mouse; não dispara escrevendo no chat
local CAS=game:GetService("ContextActionService")
local Run=game:GetService("RunService")
local ataque=Instance.new("TextButton")
ataque.Name="Atacar"
ataque.Size=UDim2.fromOffset(112,58)
ataque.AnchorPoint=Vector2.new(1,1)
ataque.Position=UDim2.new(1,-18,1,-110)
ataque.Text="ATACAR • F"
ataque.TextSize=16
ataque.Font=Enum.Font.GothamBlack
ataque.TextColor3=Color3.new(1,1,1)
ataque.BackgroundColor3=Color3.fromRGB(166,65,46)
ataque.Parent=gui
Instance.new("UICorner",ataque).CornerRadius=UDim.new(0,18)

local alvoTxt=label(gui,"Sem alvo no alcance",UDim2.fromOffset(215,31),UDim2.new(0.5,-107,1,-75),13)
alvoTxt.BackgroundColor3=Color3.fromRGB(25,36,29)
alvoTxt.BackgroundTransparency=0.22
Instance.new("UICorner",alvoTxt).CornerRadius=UDim.new(0,9)
local destaque=Instance.new("Highlight")
destaque.Name="AlvoLocal"
destaque.FillColor=Color3.fromRGB(255,187,71)
destaque.FillTransparency=0.82
destaque.OutlineColor=Color3.fromRGB(255,221,130)
destaque.OutlineTransparency=0.15
destaque.DepthMode=Enum.HighlightDepthMode.Occluded
destaque.Enabled=false
destaque.Parent=workspace

local ultima=0
local function morder()
    if UIS:GetFocusedTextBox() then return end
    if os.clock()-ultima<0.2 then return end
    ultima=os.clock()
    evento:FireServer("Atacar")
    ataque.BackgroundColor3=Color3.fromRGB(240,115,63)
    task.delay(0.17,function() ataque.BackgroundColor3=Color3.fromRGB(166,65,46) end)
end
ataque.Activated:Connect(morder)
CAS:BindActionAtPriority("SelvaVivaAtacar",function(_,estado)
    if estado==Enum.UserInputState.Begin then morder() end
    return Enum.ContextActionResult.Pass
end,false,Enum.ContextActionPriority.High.Value,Enum.KeyCode.F,Enum.UserInputType.MouseButton1)
UIS.InputBegan:Connect(function(i,processado)
    if i.KeyCode==Enum.KeyCode.F or i.UserInputType==Enum.UserInputType.MouseButton1 then
        morder()
        return
    end
    if processado or UIS:GetFocusedTextBox() then return end
    if i.KeyCode==Enum.KeyCode.LeftShift then evento:FireServer("Correr",true)
    elseif i.KeyCode==Enum.KeyCode.G then evento:FireServer("Seguir")
    elseif i.KeyCode==Enum.KeyCode.H then evento:FireServer("Esperar") end
end)
UIS.InputEnded:Connect(function(i)
    if i.KeyCode==Enum.KeyCode.LeftShift then evento:FireServer("Correr",false) end
end)
UIS.WindowFocusReleased:Connect(function() evento:FireServer("Correr",false) end)

-- Resposta do servidor confirma acerto real, não um ataque fictício
local retornoAte=0
evento.OnClientEvent:Connect(function(acao)
    if acao=="Acerto" then
        alvoTxt.Text="ACERTOU!"
        alvoTxt.TextColor3=Color3.fromRGB(255,222,84)
        retornoAte=os.clock()+0.32
    elseif acao=="Errou" then
        alvoTxt.Text="Chegue mais perto!"
        alvoTxt.TextColor3=Color3.fromRGB(255,147,111)
        retornoAte=os.clock()+0.32
    end
end)
local acum=0
Run.Heartbeat:Connect(function(dt)
    acum+=dt if acum<0.12 then return end acum=0
    local c=pl.Character local r=c and c:FindFirstChild("HumanoidRootPart")
    local mapa=workspace:FindFirstChild("SelvaViva_Mapa")
    local fauna=mapa and mapa:FindFirstChild("AnimaisVivos")
    local melhor,dist=nil,10.5
    if r and fauna then
        for _,g in ipairs(fauna:GetChildren()) do
            if g:IsA("Model") and g:GetAttribute("Alvo") and (g:GetAttribute("PV") or 0)>0 and g.PrimaryPart then
                local d=(g.PrimaryPart.Position-r.Position).Magnitude
                if d<dist then melhor,dist=g,d end
            end
        end
    end
    destaque.Adornee=melhor destaque.Enabled=melhor~=nil
    if os.clock()>=retornoAte then
        alvoTxt.Text=melhor and ((melhor:GetAttribute("Tipo") or melhor.Name).."  ♥ "..math.ceil(melhor:GetAttribute("PV") or 0).."/"..(melhor:GetAttribute("PVMax") or 0)) or "Sem alvo no alcance"
        alvoTxt.TextColor3=melhor and Color3.fromRGB(255,221,130) or Color3.fromRGB(216,225,216)
    end
end)

]==]
    CL.Parent=SPS
    print("SELVA VIVA V6 PRONTA | 1280 x 1280 | 5 biomas")
    print("Árvores:",arvores,"Gigantes:",gigantes,"Palmeiras:",palmas,
        "Rochas:",rochas,"Plantas:",plantas,"Fontes:",aguas,"Peças:",pecas)
    print("F5: sobrevivência, XP, bando, IA nova, ataque e ciclo dia/noite")
end
