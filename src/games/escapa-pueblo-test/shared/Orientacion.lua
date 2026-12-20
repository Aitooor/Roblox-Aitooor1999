-- Señales de objetivo del pueblo y elección de dificultad del grupo en el porche.
return function(ui,hud,p,state,I,world)
 local frame,round,new,label,button=ui.frame,ui.round,ui.new,ui.label,ui.button
 local T=I.t
 local levels={"Fácil","Normal","Difícil"}
 local colors={"63f4b8","ffd35a","ff7c83"}
 local box=round(frame(hud,.23,.574,.54,.17,"16142c",.04),14)
 box.Name="Dificultad" box.Visible=false
 new("UIStroke",box,{Color=Color3.fromHex("7167ac"),Thickness=2})
 local title=label(box,"",.035,.09,.93,.23,"fff5dc")
 local votes={}
 for i,color in colors do
  local b,tx=button(box,"",.027+(i-1)*.32,.424,.304,.443,color,"18152e")
  b.Name="Nivel"..i
  local stroke=new("UIStroke",b,{Color=Color3.new(1,1,1),Thickness=3,Enabled=false})
  votes[i]={tx=tx,stroke=stroke}
  b.Activated:Connect(function() state.Votar:FireServer(i) end)
 end
 local styles={Fusible={"FUSIBLE","ffbd56"},Generador={"ENTREGÁ ACÁ","62fff8"},Palanca={"PALANCA","ff8384"}}
 local markers={}
 local function attach(m)
  local node=m:FindFirstChild("Luz")
  local style=styles[m.Name]
  if not node or not style or markers[m] then return end
  local tag=new("BillboardGui",p.PlayerGui,{Name="Objetivo"..m.Name,AlwaysOnTop=true,LightInfluence=0,Adornee=node,Size=UDim2.fromOffset(118,44),StudsOffsetWorldSpace=Vector3.new(0,6,0),Enabled=false})
  local card=round(frame(tag,.04,.04,.92,.55,"121126",.08),7)
  new("UIStroke",card,{Thickness=1.5,Color=Color3.fromHex(style[2])})
  local tx=label(card,"",.045,.1,.91,.8,style[2])
  label(tag,"▼",.37,.56,.26,.43,style[2])
  markers[m]={tag=tag,tx=tx}
 end
 local arrow=round(frame(hud,.34,.283,.32,.053,"112436",.09),8)
 arrow.Visible=false
 local direction=label(arrow,"",.02,.13,.96,.74,"72fff3")
 local function refresh()
  local stage=state:GetAttribute("Fase")
  local active=p:GetAttribute("Activo") and not p:GetAttribute("EnEspera") and not p:GetAttribute("Fuera") and not p:GetAttribute("Gano")
  box.Visible=active and stage=="Grupo" and p:GetAttribute("EnPuerta")==true or false
  if box.Visible then
   title.Text=T("Votá la dificultad • Alejate para salir")
   for i,record in votes do
    local own=p:GetAttribute("Voto")==i
    record.stroke.Enabled=own
    record.tx.Text=(own and "✓ " or "")..T(levels[i]).."  ·  "..(state:GetAttribute("Votos"..i) or 0)
   end
  end
  local night=active and stage=="Noche"
  local want=nil
  if night then
   if (state:GetAttribute("Faros") or 0)<(state:GetAttribute("Total") or 1) then
    want=p:GetAttribute("Fusible") and "Generador" or "Fusible"
   elseif (state:GetAttribute("Carga") or 0)<100 then want="Palanca" end
   for _,m in world:GetChildren() do if styles[m.Name] then attach(m) end end
  end
  arrow.Visible=false
  for m,data in markers do
   if not night or m.Parent~=world then data.tag:Destroy() markers[m]=nil continue end
   data.tag.Enabled=m.Name==want
   data.tx.Text=T(styles[m.Name][1])
   if data.tag.Enabled and want=="Generador" then
    local cam=workspace.CurrentCamera
    local pos=data.tag.Adornee.Position
    local _,inside=cam:WorldToViewportPoint(pos)
    if not inside then
     arrow.Visible=true
     direction.Text=cam.CFrame:PointToObjectSpace(pos).X<0 and "◀  "..T("GENERADOR") or T("GENERADOR").."  ▶"
    end
   end
  end
 end
 task.spawn(function() while hud.Parent do refresh() task.wait(.12) end end)
end