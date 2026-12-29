-- StudScope: static, read-only instance inventory. Findings are review hints.
local M = {}
M.rules = {
    {key='parts', label='BaseParts'},
    {key='meshes', label='MeshParts'},
    {key='unanchored', label='Unanchored parts'},
    {key='transparentCollision', label='Invisible collidable parts'},
    {key='shadows', label='Parts casting shadows'},
    {key='emitters', label='Enabled particle emitters'},
    {key='highRate', label='Emitters at 100+ particles/sec'},
    {key='lights', label='Enabled lights'},
    {key='shadowLights', label='Enabled shadow-casting lights'},
    {key='sounds', label='Sound instances'},
}
function M.scan(roots, yieldFn)
    local result = {total=0, counts={}, examples={}, particleRate=0}
    for _,rule in ipairs(M.rules) do
        result.counts[rule.key] = 0
        result.examples[rule.key] = {}
    end
    local function add(key, obj)
        result.counts[key] = result.counts[key] + 1
        local examples = result.examples[key]
        if #examples < 100 then examples[#examples+1] = obj end
    end
    local seen, stack = {}, {}
    for _,root in ipairs(roots) do stack[#stack+1] = root end
    while #stack > 0 do
        local obj = table.remove(stack)
        if not seen[obj] then
            seen[obj] = true
            result.total = result.total + 1
            if obj:IsA('BasePart') then
                add('parts',obj)
                if obj:IsA('MeshPart') then add('meshes',obj) end
                if not obj.Anchored then add('unanchored',obj) end
                if obj.Transparency >= 0.99 and obj.CanCollide then add('transparentCollision',obj) end
                if obj.CastShadow then add('shadows',obj) end
            end
            if obj:IsA('ParticleEmitter') and obj.Enabled then
                add('emitters',obj)
                result.particleRate = result.particleRate + obj.Rate
                if obj.Rate >= 100 then add('highRate',obj) end
            end
            if obj:IsA('Light') and obj.Enabled then
                add('lights',obj)
                if obj.Shadows then add('shadowLights',obj) end
            end
            if obj:IsA('Sound') then add('sounds',obj) end
            for _,child in ipairs(obj:GetChildren()) do stack[#stack+1] = child end
            if yieldFn and result.total % 500 == 0 then yieldFn() end
        end
    end
    return result
end
function M.snapshot(result)
    local saved = {total=result.total, particleRate=result.particleRate, counts={}}
    for key,value in pairs(result.counts) do saved.counts[key] = value end
    return saved
end
return M
