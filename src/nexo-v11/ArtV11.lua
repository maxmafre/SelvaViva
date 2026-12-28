local specs = {
    Lobo = {
        body={center=Vector3.new(0.0,1.77,-0.0728),size=Vector3.new(1.404,1.5182,2.9056),pivot=Vector3.new(0,0,0)},
        head={center=Vector3.new(0.0,2.3743,-1.5465),size=Vector3.new(1.4429,1.7163,2.2671),pivot=Vector3.new(0,1.9,-0.83)},
        jaw={center=Vector3.new(0.0,1.97,-2.2094),size=Vector3.new(0.4,0.2399,0.7586),pivot=Vector3.new(0,2.03,-1.88)},
        upper1={center=Vector3.new(-0.481,1.2005,-1.0082),size=Vector3.new(0.352,0.9189,0.4543),pivot=Vector3.new(-0.481,1.47,-1.04)},
        lower1={center=Vector3.new(-0.481,0.3915,-1.0669),size=Vector3.new(0.2992,0.783,0.6),pivot=Vector3.new(-0.481,0.7644,-0.893)},
        upper2={center=Vector3.new(-0.481,1.1875,0.814),size=Vector3.new(0.5412,0.945,0.7306),pivot=Vector3.new(-0.481,1.47,0.89)},
        lower2={center=Vector3.new(-0.481,0.4228,0.8755),size=Vector3.new(0.2992,0.8456,0.7957),pivot=Vector3.new(-0.481,0.7644,0.5519)},
        upper3={center=Vector3.new(0.481,1.2005,-1.0082),size=Vector3.new(0.352,0.9189,0.4543),pivot=Vector3.new(0.481,1.47,-1.04)},
        lower3={center=Vector3.new(0.481,0.3915,-1.0669),size=Vector3.new(0.2992,0.783,0.6),pivot=Vector3.new(0.481,0.7644,-0.893)},
        upper4={center=Vector3.new(0.481,1.1875,0.814),size=Vector3.new(0.5412,0.945,0.7306),pivot=Vector3.new(0.481,1.47,0.89)},
        lower4={center=Vector3.new(0.481,0.4228,0.8755),size=Vector3.new(0.2992,0.8456,0.7957),pivot=Vector3.new(0.481,0.7644,0.5519)},
        tail={center=Vector3.new(0.0,1.63,2.1587),size=Vector3.new(0.3742,0.9576,1.9989),pivot=Vector3.new(0,1.84,1.22)},
    },
    Onca = {
        body={center=Vector3.new(0.0,1.77,-0.0728),size=Vector3.new(1.6848,1.5182,2.9056),pivot=Vector3.new(0,0,0)},
        head={center=Vector3.new(0.0,2.3195,-1.3952),size=Vector3.new(1.6262,1.6068,1.9645),pivot=Vector3.new(0,1.9,-0.83)},
        jaw={center=Vector3.new(0.0,1.97,-2.0494),size=Vector3.new(0.56,0.2396,0.4386),pivot=Vector3.new(0,2.03,-1.88)},
        upper1={center=Vector3.new(-0.5772,1.1457,-1.1274),size=Vector3.new(0.4,0.8885,0.4893),pivot=Vector3.new(-0.5772,1.4,-1.15)},
        lower1={center=Vector3.new(-0.5772,0.3746,-1.18),size=Vector3.new(0.34,0.7492,0.6),pivot=Vector3.new(-0.5772,0.728,-1.01)},
        upper2={center=Vector3.new(-0.5772,1.1309,0.835),size=Vector3.new(0.615,0.9182,0.7686),pivot=Vector3.new(-0.5772,1.4,0.89)},
        lower2={center=Vector3.new(-0.5772,0.4101,0.8743),size=Vector3.new(0.34,0.8203,0.7813),pivot=Vector3.new(-0.5772,0.728,0.568)},
        upper3={center=Vector3.new(0.5772,1.1457,-1.1274),size=Vector3.new(0.4,0.8885,0.4893),pivot=Vector3.new(0.5772,1.4,-1.15)},
        lower3={center=Vector3.new(0.5772,0.3746,-1.18),size=Vector3.new(0.34,0.7492,0.6),pivot=Vector3.new(0.5772,0.728,-1.01)},
        upper4={center=Vector3.new(0.5772,1.1309,0.835),size=Vector3.new(0.615,0.9182,0.7686),pivot=Vector3.new(0.5772,1.4,0.89)},
        lower4={center=Vector3.new(0.5772,0.4101,0.8743),size=Vector3.new(0.34,0.8203,0.7813),pivot=Vector3.new(0.5772,0.728,0.568)},
        tail={center=Vector3.new(0.0,1.63,2.1587),size=Vector3.new(0.3742,0.9576,1.9989),pivot=Vector3.new(0,1.84,1.22)},
    },
    Coelho = {
        body={center=Vector3.new(0.0,0.9494,0.1285),size=Vector3.new(1.2274,1.2494,1.6196),pivot=Vector3.new(0,0,0)},
        head={center=Vector3.new(0.0,2.054,-0.8449),size=Vector3.new(0.944,1.8944,1.1902),pivot=Vector3.new(0,1.15,-0.36)},
        upper1={center=Vector3.new(-0.34,0.6408,-0.426),size=Vector3.new(0.272,0.5584,0.3111),pivot=Vector3.new(-0.34,0.73,-0.43)},
        lower1={center=Vector3.new(-0.34,0.197,-0.4716),size=Vector3.new(0.2312,0.394,0.48),pivot=Vector3.new(-0.34,0.3796,-0.357)},
        upper2={center=Vector3.new(-0.34,0.6307,0.47),size=Vector3.new(0.6482,0.5786,0.7075),pivot=Vector3.new(-0.34,0.73,0.47)},
        lower2={center=Vector3.new(-0.34,0.2212,0.4497),size=Vector3.new(0.2312,0.4423,0.696),pivot=Vector3.new(-0.34,0.3796,0.3021)},
        upper3={center=Vector3.new(0.34,0.6408,-0.426),size=Vector3.new(0.272,0.5584,0.3111),pivot=Vector3.new(0.34,0.73,-0.43)},
        lower3={center=Vector3.new(0.34,0.197,-0.4716),size=Vector3.new(0.2312,0.394,0.48),pivot=Vector3.new(0.34,0.3796,-0.357)},
        upper4={center=Vector3.new(0.34,0.6307,0.47),size=Vector3.new(0.6482,0.5786,0.7075),pivot=Vector3.new(0.34,0.73,0.47)},
        lower4={center=Vector3.new(0.34,0.2212,0.4497),size=Vector3.new(0.2312,0.4423,0.696),pivot=Vector3.new(0.34,0.3796,0.3021)},
        tail={center=Vector3.new(0.0,1.13,0.96),size=Vector3.new(0.6,0.58,0.62),pivot=Vector3.new(0,1.04,0.84)},
    },
    Veado = {
        body={center=Vector3.new(0.0,2.4019,0.0061),size=Vector3.new(1.1,1.2629,2.7679),pivot=Vector3.new(0,0,0)},
        head={center=Vector3.new(0.0,3.5097,-1.5075),size=Vector3.new(1.4132,2.4685,1.8751),pivot=Vector3.new(0,2.54,-0.84)},
        upper1={center=Vector3.new(-0.37,1.7677,-0.824),size=Vector3.new(0.208,1.2646,0.4023),pivot=Vector3.new(-0.37,2.21,-0.91)},
        lower1={center=Vector3.new(-0.37,0.5801,-0.8618),size=Vector3.new(0.1768,1.1602,0.4738),pivot=Vector3.new(-0.37,1.1492,-0.689)},
        upper2={center=Vector3.new(-0.37,1.76,0.7198),size=Vector3.new(0.3198,1.28,0.7381),pivot=Vector3.new(-0.37,2.21,0.92)},
        lower2={center=Vector3.new(-0.37,0.5986,0.8524),size=Vector3.new(0.1768,1.1972,0.9692),pivot=Vector3.new(-0.37,1.1492,0.4117)},
        upper3={center=Vector3.new(0.37,1.7677,-0.824),size=Vector3.new(0.208,1.2646,0.4023),pivot=Vector3.new(0.37,2.21,-0.91)},
        lower3={center=Vector3.new(0.37,0.5801,-0.8618),size=Vector3.new(0.1768,1.1602,0.4738),pivot=Vector3.new(0.37,1.1492,-0.689)},
        upper4={center=Vector3.new(0.37,1.76,0.7198),size=Vector3.new(0.3198,1.28,0.7381),pivot=Vector3.new(0.37,2.21,0.92)},
        lower4={center=Vector3.new(0.37,0.5986,0.8524),size=Vector3.new(0.1768,1.1972,0.9692),pivot=Vector3.new(0.37,1.1492,0.4117)},
        tail={center=Vector3.new(0.0,2.5276,1.4651),size=Vector3.new(0.4,0.4932,0.6512),pivot=Vector3.new(0,2.5,1.2)},
    },
    Capivara = {
        body={center=Vector3.new(0.0,1.1638,0.0062),size=Vector3.new(1.7025,1.7314,2.7961),pivot=Vector3.new(0,0,0)},
        head={center=Vector3.new(0.0,1.7774,-1.5653),size=Vector3.new(1.2041,1.1937,1.5813),pivot=Vector3.new(0,1.46,-0.95)},
        upper1={center=Vector3.new(-0.48,0.6381,-0.84),size=Vector3.new(0.352,0.5637,0.3923),pivot=Vector3.new(-0.48,0.73,-0.84)},
        lower1={center=Vector3.new(-0.48,0.1991,-0.8908),size=Vector3.new(0.2992,0.3982,0.54),pivot=Vector3.new(-0.48,0.3796,-0.767)},
        upper2={center=Vector3.new(-0.48,0.6251,0.88),size=Vector3.new(0.5412,0.5898,0.5907),pivot=Vector3.new(-0.48,0.73,0.88)},
        lower2={center=Vector3.new(-0.48,0.2304,0.8839),size=Vector3.new(0.2992,0.4608,0.54),pivot=Vector3.new(-0.48,0.3796,0.7121)},
        upper3={center=Vector3.new(0.48,0.6381,-0.84),size=Vector3.new(0.352,0.5637,0.3923),pivot=Vector3.new(0.48,0.73,-0.84)},
        lower3={center=Vector3.new(0.48,0.1991,-0.8908),size=Vector3.new(0.2992,0.3982,0.54),pivot=Vector3.new(0.48,0.3796,-0.767)},
        upper4={center=Vector3.new(0.48,0.6251,0.88),size=Vector3.new(0.5412,0.5898,0.5907),pivot=Vector3.new(0.48,0.73,0.88)},
        lower4={center=Vector3.new(0.48,0.2304,0.8839),size=Vector3.new(0.2992,0.4608,0.54),pivot=Vector3.new(0.48,0.3796,0.7121)},
        tail={center=Vector3.new(0.0,1.17,1.29),size=Vector3.new(0.26,0.26,0.3),pivot=Vector3.new(0,1.18,1.28)},
    },
    Raposa = {
        body={center=Vector3.new(0.0,1.57,-0.0728),size=Vector3.new(1.1664,1.5182,2.9056),pivot=Vector3.new(0,0,0)},
        head={center=Vector3.new(0.0,2.2291,-1.6265),size=Vector3.new(1.2534,1.826,2.4271),pivot=Vector3.new(0,1.7,-0.83)},
        jaw={center=Vector3.new(0.0,1.77,-2.2894),size=Vector3.new(0.4,0.2399,0.9186),pivot=Vector3.new(0,1.83,-1.88)},
        upper1={center=Vector3.new(-0.3996,0.9969,-1.0161),size=Vector3.new(0.304,0.7862,0.3856),pivot=Vector3.new(-0.3996,1.2,-1.04)},
        lower1={center=Vector3.new(-0.3996,0.32,-1.0604),size=Vector3.new(0.2584,0.6401,0.48),pivot=Vector3.new(-0.3996,0.624,-0.92)},
        upper2={center=Vector3.new(-0.3996,0.9857,0.8332),size=Vector3.new(0.4674,0.8087,0.6166),pivot=Vector3.new(-0.3996,1.2,0.89)},
        lower2={center=Vector3.new(-0.3996,0.3471,0.8747),size=Vector3.new(0.2584,0.6941,0.6497),pivot=Vector3.new(-0.3996,0.624,0.614)},
        upper3={center=Vector3.new(0.3996,0.9969,-1.0161),size=Vector3.new(0.304,0.7862,0.3856),pivot=Vector3.new(0.3996,1.2,-1.04)},
        lower3={center=Vector3.new(0.3996,0.32,-1.0604),size=Vector3.new(0.2584,0.6401,0.48),pivot=Vector3.new(0.3996,0.624,-0.92)},
        upper4={center=Vector3.new(0.3996,0.9857,0.8332),size=Vector3.new(0.4674,0.8087,0.6166),pivot=Vector3.new(0.3996,1.2,0.89)},
        lower4={center=Vector3.new(0.3996,0.3471,0.8747),size=Vector3.new(0.2584,0.6941,0.6497),pivot=Vector3.new(0.3996,0.624,0.614)},
        tail={center=Vector3.new(0.0,1.4036,2.1739),size=Vector3.new(0.915,0.8652,2.17),pivot=Vector3.new(0,1.64,1.22)},
    },
    Arara = {
        body={center=Vector3.new(0.0,0.9647,0.0339),size=Vector3.new(0.8,1.0239,1.4484),pivot=Vector3.new(0,0,0)},
        head={center=Vector3.new(0.0,1.569,-0.7881),size=Vector3.new(0.9104,0.753,1.2747),pivot=Vector3.new(0,1.24,-0.29)},
        jaw={center=Vector3.new(0.0,1.32,-1.04),size=Vector3.new(0.38,0.22,0.44),pivot=Vector3.new(0,1.32,-0.94)},
        wing1={center=Vector3.new(-1.0134,1.05,0.2844),size=Vector3.new(1.8042,0.3574,1.5337),pivot=Vector3.new(-0.25,1.06,-0.13)},
        wing2={center=Vector3.new(1.0134,1.05,0.2844),size=Vector3.new(1.8042,0.3574,1.5337),pivot=Vector3.new(0.25,1.06,-0.13)},
        tail={center=Vector3.new(0.0,0.6665,1.4665),size=Vector3.new(0.8012,0.4626,1.8726),pivot=Vector3.new(0,0.83,0.52)},
        upper1={center=Vector3.new(-0.22,0.5012,-0.0076),size=Vector3.new(0.18,0.3185,0.1939),pivot=Vector3.new(-0.22,0.59,0)},
        lower1={center=Vector3.new(-0.22,0.2224,-0.1527),size=Vector3.new(0.2311,0.3239,0.3825),pivot=Vector3.new(-0.22,0.31,-0.02)},
        upper2={center=Vector3.new(0.22,0.5012,-0.0076),size=Vector3.new(0.18,0.3185,0.1939),pivot=Vector3.new(0.22,0.59,0)},
        lower2={center=Vector3.new(0.22,0.2224,-0.1527),size=Vector3.new(0.2311,0.3239,0.3825),pivot=Vector3.new(0.22,0.31,-0.02)},
    },
}

-- Selva Viva · V11 · adaptador de meshes originais e articulação rígida.
-- Não cria geometria falsa: cada peça visível é um MeshPart importado.
-- Os grupos sv_* são malhas de corpo, cabeça, mandíbula, cauda,
-- pernas superiores/inferiores e asas com pivôs anatômicos distintos.
local Art = {}
local RS = game:GetService("ReplicatedStorage")
local V, C = Vector3.new, CFrame.new
local A = CFrame.Angles
local warnings = {}
local function warnOnce(key, message)
    if not warnings[key] then warnings[key]=true; warn("[Selva Viva · Arte V11] "..message) end
end
local function typeName(tipo)
    if tipo=="Onça" or tipo=="Onça-pintada" or tipo=="OncaPintada" then return "Onca" end
    if tipo=="Pássaro" or tipo=="Passaro" then return "Arara" end
    return tipo
end
function Art.ValidateTemplate(tipo,model)
    tipo=typeName(tipo)
    if not model or not specs[tipo] then return false end
    local found={}
    for _,p in ipairs(model:GetDescendants()) do
        if p:IsA("MeshPart") then
            local item=p
            repeat
                local group=item.Name:match("^sv_([%w]+)")
                if group and specs[tipo][group] and not found[group] then found[group]=p; break end
                item=item.Parent
            until item==model or not item
        end
    end
    for group in pairs(specs[tipo]) do
        if not found[group] then return false end
    end
    return true, found
end
function Art.Ready(tipo)
    tipo=typeName(tipo)
    local folder=RS:FindFirstChild("SelvaViva_Meshes")
    return Art.ValidateTemplate(tipo,folder and folder:FindFirstChild(tipo))
end
function Art.Build(root,pai,tipo,escala,altura,cor,alfa,ancora)
    tipo=typeName(tipo)
    local ready,found=Art.Ready(tipo)
    if not ready then
        warnOnce(tipo,"modelo "..tostring(tipo).." não foi importado ou faltam grupos sv_*. Confira Art/IMPORTAR.md")
        return nil
    end
    local g=Instance.new("Model")
    g.Name="LoboVisual"
    g:SetAttribute("Arte","Mesh V11")
    g.Parent=pai -- antes dos MeshParts, para o filtro do avatar preservar a arte
    local nodes, pivots={}, {}
    local baseColor=Color3.new(1,1,1)
    if not ancora then
        if typeof(cor)=="Color3" then baseColor=baseColor:Lerp(cor,.13) end
        if alfa then baseColor=baseColor:Lerp(Color3.fromRGB(193,224,255),.15) end
    end
    for name,spec in pairs(specs[tipo]) do
        local template=found[name]
        local p=template:Clone()
        p.Name="sv_"..name
        for _,d in ipairs(p:GetDescendants()) do
            if d:IsA("JointInstance") or d:IsA("Constraint") or d:IsA("Script") or d:IsA("LocalScript") then d:Destroy() end
        end
        p.Anchored=ancora==true
        p.CanCollide=false; p.CanTouch=false; p.CanQuery=false
        p.Massless=true
        p.Size=spec.size*escala
        p.Color=baseColor
        p.Material=Enum.Material.SmoothPlastic
        p.CastShadow=true
        p.Transparency=0
        local cf=C(spec.center*escala-V(0,altura,0))
        p.CFrame=root.CFrame*cf
        p.Parent=g
        local motor
        if not ancora then
            motor=Instance.new("Motor6D")
            motor.Name="Art_"..name
            motor.Part0=root; motor.Part1=p
            motor.C0=cf; motor.Parent=p
        end
        pivots[name]=spec.pivot
        table.insert(nodes,{p=p,j=motor,base=C(spec.center),grupo=name,cor=baseColor})
    end
    return {meshV11=true,g=g,root=root,nodes=nodes,olhos={},piv=pivots,s=escala,altura=altura,tipo=tipo,fase=0,ancora=ancora}
end
local function about(p,rot) return C(p)*rot*C(-p) end
function Art.Animate(a,dt,t,vel,estado,hit,ataque,noite)
    if not a or not a.meshV11 then return false end
    if not a.g.Parent or not a.root.Parent then return true end
    estado=estado or ""
    vel=vel or 0
    dt=math.clamp(dt or 0,0,.10)
    local bird=a.tipo=="Arara"
    local rabbit=a.tipo=="Coelho"
    local deer=a.tipo=="Veado"
    local cat=a.tipo=="Onca"
    local capy=a.tipo=="Capivara"
    local rest=estado=="Descansar" or estado=="Dormir" or estado=="Deitar"
    local eat=estado=="Beber" or estado=="Pastar" or estado=="Comer"
    local recruit=estado=="Recrutar"
    local dead=estado=="Morte" or estado=="Morto"
    local swim=estado=="Nadar"
    local flight=bird and (estado=="Voar" or estado=="Fugir")
    local pace=math.clamp(vel/(rabbit and 13 or deer and 17 or 15),0,1)
    local run=vel>14 or estado=="Correr" or estado=="Fugir"
    local phase=a.fase+(4+vel*.55)*dt*pace
    if flight then phase=t*9 end
    a.fase=phase
    local bob=math.sin(t*2.4)*.021
    if not rest and not dead then
        bob+=math.sin(phase*2)*(rabbit and .18 or cat and .055 or .045)*pace
    end
    if rest then bob-=rabbit and .23 or capy and .25 or .42 end
    if dead then bob-=.76 end
    if swim then bob+=.74 end
    if flight then bob+=math.sin(phase)*.065 end
    local pitch=eat and -.55 or ataque and -.18 or recruit and .24 or math.sin(t*2)*.035
    if rabbit and eat then pitch=-.28 end
    if bird and eat then pitch=-.72 end
    if deer and eat then pitch=-.85 end
    local head=about(a.piv.head or V(),A(pitch,math.sin(t*1.7)*.05,0))
    if ataque then head=C(0,0,-.18)*head end
    local jaw=about(a.piv.jaw or V(),A(ataque and -.36 or eat and math.sin(t*10)*.085 or recruit and -.12 or 0,0,0))
    local tail=about(a.piv.tail or V(),A(math.sin(t*2.1)*.07,math.sin(t*(run and 9 or 4))*(rest and .08 or capy and .06 or .28),0))
    local poses={body=C(),head=head,jaw=head*jaw,tail=tail}
    for i=1,4 do
        local upper,lower="upper"..i,"lower"..i
        if a.piv[upper] then
            local off=(i==1 or i==4) and 0 or math.pi
            if rabbit then off=(i==1 or i==3) and 0 or math.pi end
            if bird then off=i*math.pi end
            local angle=math.sin(phase+off)*(run and .87 or .54)*pace
            local knee=math.max(0,math.sin(phase+off+.9))*.65*pace
            if rest then angle=i%2==0 and -.48 or .58; knee=-.62 end
            if dead then angle=i%2==0 and -.5 or .5; knee=.3 end
            if swim then angle=math.sin(t*7+off)*.52; knee=.43 end
            if flight then angle=-.72; knee=.52 end
            local uf=about(a.piv[upper],A(angle,0,0))
            poses[upper]=uf
            poses[lower]=uf*about(a.piv[lower] or a.piv[upper],A(knee,0,0))
        end
    end
    if bird then
        for i,s in ipairs({-1,1}) do
            local group="wing"..i
            local amplitude=flight and math.sin(phase)*.95 or -.9
            -- As asas se dobram para os flancos ao pousar.
            poses[group]=about(a.piv[group],A(0,s*(flight and .05 or .7),s*amplitude))
        end
    end
    local death=dead and A(0,0,math.pi/2) or C()
    for _,n in ipairs(a.nodes) do
        local color=hit and n.cor:Lerp(Color3.new(1,.52,.43),.65) or n.cor
        local f=death*(poses[n.grupo] or C())*n.base
        local cf=C(f.Position*a.s+V(0,bob*a.s-a.altura,0))*f.Rotation
        if n.j then n.j.C0=cf else n.p.CFrame=a.root.CFrame*cf end
        if n.p.Color~=color then n.p.Color=color end
    end
    return true
end
-- Cria uma miniatura animável para ViewportFrame/WorldModel ou cenário de lobby.
-- Use o root retornado para girar a miniatura (sem câmera/humanoid externo).
function Art.Preview(pai,tipo,escala,cf)
    local root=Instance.new("Part")
    root.Name="RaizPreview"
    root.Anchored=true; root.Transparency=1; root.CanCollide=false
    root.CanTouch=false; root.CanQuery=false
    root.Size=V(.08,.08,.08); root.CFrame=cf or C()
    root.Parent=pai
    local vis=Art.Build(root,pai,tipo,escala or 1,0,nil,false,true)
    if not vis then root:Destroy() return nil end
    return vis
end
function Art.List()
    return {"Lobo","Onca","Coelho","Veado","Capivara","Raposa","Arara"}
end
return Art
