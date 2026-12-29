-- Bundled with src/scan.lua by tools/build.py.
assert(plugin, 'Install StudScope as a local Studio plugin, not a game script.')
local Selection = game:GetService('Selection')
local RunService = game:GetService('RunService')
local toolbar = plugin:CreateToolbar('StudScope')
local toggle = toolbar:CreateButton('StudScope.Open','Inspect scene complexity (read-only)','','StudScope')
toggle.ClickableWhenViewportHidden = true
local info = DockWidgetPluginGuiInfo.new(Enum.InitialDockState.Right, false, false, 400, 640, 280, 350)
local widget = plugin:CreateDockWidgetPluginGuiAsync('StudScope.Local.v1',info)
widget.Title = 'StudScope | Scene review'
local colors = {bg=Color3.fromRGB(25,29,39), card=Color3.fromRGB(40,46,59), text=Color3.fromRGB(238,241,247), muted=Color3.fromRGB(173,187,206), blue=Color3.fromRGB(43,105,167)}
local function make(class,parent,props)
    local o = Instance.new(class)
    for k,v in pairs(props) do o[k] = v end
    o.Parent = parent
    return o
end
local panel = make('ScrollingFrame',widget,{Size=UDim2.fromScale(1,1),BackgroundColor3=colors.bg,BorderSizePixel=0,ScrollBarThickness=6,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y})
make('UIPadding',panel,{PaddingTop=UDim.new(0,12),PaddingBottom=UDim.new(0,12),PaddingLeft=UDim.new(0,12),PaddingRight=UDim.new(0,12)})
make('UIListLayout',panel,{Padding=UDim.new(0,7),SortOrder=Enum.SortOrder.LayoutOrder})
local order = 0
local function label(text,height,heading)
    order=order+1
    return make('TextLabel',panel,{LayoutOrder=order,Size=UDim2.new(1,-8,0,height),BackgroundTransparency=1,Text=text,TextColor3=heading and colors.text or colors.muted,Font=heading and Enum.Font.GothamBold or Enum.Font.Gotham,TextSize=heading and 17 or 13,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left})
end
local function button(text,callback)
    order=order+1
    local b=make('TextButton',panel,{LayoutOrder=order,Size=UDim2.new(1,-8,0,34),BackgroundColor3=colors.card,BorderSizePixel=0,Text=text,TextColor3=colors.text,Font=Enum.Font.GothamMedium,TextSize=13,TextWrapped=true})
    make('UICorner',b,{CornerRadius=UDim.new(0,6)})
    b.Activated:Connect(callback)
    return b
end
local result, baseline, scope, busy = nil,nil,nil,false
label('StudScope / v0.1.0',28,true)
label('Static scene inventory. Review hints, not FPS or verified performance problems. No automatic edits.',48,false)
local status=label('Choose a scan in Edit mode.',42,false)
local summary, rows = nil,{}
local function delta(n,old)
    if old==nil then return '' end
    return string.format('  (%+d)',n-old)
end
local function refresh()
    if not result then return end
    local base = scope=='Workspace' and baseline or nil
    summary.Text=string.format('%s | %d instances%s\nEnabled emitter rate sum: %.0f/s%s',scope,result.total,delta(result.total,base and base.total),result.particleRate,base and string.format(' (%+.0f)',result.particleRate-base.particleRate) or '')
    for _,rule in ipairs(Scan.rules) do
        local count=result.counts[rule.key]
        rows[rule.key].Text=rule.label..': '..count..delta(count,base and base.counts[rule.key])..'  · Select'
    end
end
local function editMode()
    if not RunService:IsEdit() then status.Text='Stop Play/Test before using StudScope.'; return false end
    return true
end
local function runScan(which)
    if busy or not editMode() then return end
    local roots=which=='Workspace' and {workspace} or Selection:Get()
    if #roots==0 then status.Text='Select a model or object in Explorer first.'; return end
    busy=true
    status.Text='Scanning '..which..'…'
    task.spawn(function()
        local ok,value=pcall(Scan.scan,roots,function() task.wait() end)
        busy=false
        if not ok then status.Text='Scan failed. See Output.'; warn('[StudScope]',value); return end
        if not editMode() then return end
        result,scope=value,which
        status.Text='Scan complete. Click a metric to select up to 100 matching instances.'
        refresh()
    end)
end
button('Scan Workspace',function() runScan('Workspace') end).BackgroundColor3=colors.blue
button('Scan selected objects',function() runScan('Selection') end)
button('Save Workspace baseline',function()
    if busy or not editMode() then return end
    if not result or scope~='Workspace' then status.Text='Run a Workspace scan first.'; return end
    baseline=Scan.snapshot(result)
    status.Text='Baseline saved for this Studio session. Rescan after your changes.'
    refresh()
end)
button('Clear baseline',function() baseline=nil; refresh(); status.Text='Baseline cleared.' end)
summary=label('No results yet.',56,true)
for _,rule in ipairs(Scan.rules) do
    local key=rule.key
    rows[key]=button(rule.label..': —',function()
        if busy or not result or not editMode() then return end
        local live={}
        for _,obj in ipairs(result.examples[key]) do
            if obj:IsDescendantOf(game) then live[#live+1]=obj end
        end
        if #live==0 then status.Text='No matching objects remain in this snapshot.'; return end
        Selection:Set(live)
        status.Text=string.format('Selected %d of %d snapshot matches. Rescan after edits.',#live,result.counts[key])
    end)
end
label('Notes: invisible collisions may be intentional; unanchored parts and shadows are not errors. Emitter rates are nominal, not measured. Use MicroProfiler and Scene Analysis for runtime validation.',100,false)
toggle.Click:Connect(function() widget.Enabled=not widget.Enabled end)
widget:GetPropertyChangedSignal('Enabled'):Connect(function() toggle:SetActive(widget.Enabled) end)
toggle:SetActive(widget.Enabled)
