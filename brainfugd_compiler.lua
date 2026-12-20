-- time to write a brainfu## compilier YAY
Krp = Krp or {}
Krp.contains = function(ref_table, value)
    local return_val = nil
    local amount = 0
    for i = 1, #ref_table do
        if ref_table[i] == value then
            return_val = true
            amount = amount + 1 -- i dont think krp.add is even loaded rn
        end
    end
    return return_val, amount
end
Krp.does_not_contain = function(ref_table, value)
    if type(value) ~= "table" then
        local old_val = value
        value = nil
        value = {}
        value[1] = old_val
    end
    for i = 1, #ref_table do
        for i2 = 1, #value do
            if ref_table[i] == value[i2] then
                return false
            end
        end
    end
    return true
end
local cmds = {
    "+", "-", ">", "<", "[", "]", ",", "."
}
Krp.execute_brainfugd = function(script, input)
    Krp._Brainfugd = {
        array = {},
        pointer = 1,
        script = script,
        output = {},
    }
    for i = 1, 100 do
        Krp._Brainfugd.array[i] = 0
    end
    local input_pos = 1
    local bfu = Krp._Brainfugd
    local f = {
        Krp.contains,
        Krp.does_not_contain
    }
    local new_script = {}
    for i in script:gmatch(".") do
        if f[1](cmds, i) then
            new_script[#new_script+1] = i
        end
    end
    bfu.script, script = new_script, new_script
    local checks = function()
        if not bfu.array[bfu.pointer] then bfu.array[bfu.pointer] = 0 end
        bfu.array[bfu.pointer] = bfu.array[bfu.pointer] % 256
    end
    local jumps, stack = {}, {}
    for idx = 1, #script do
        if script[idx] == "[" then
            stack[#stack + 1] = idx
        elseif script[idx] == "]" then
            local open = table.remove(stack)
            if not open then error("Unmatched ']' at " .. idx) end
            jumps[open] = idx
            jumps[idx] = open
        end
    end
    if #stack > 0 then error("Unmatched '[' at " .. stack[#stack]) end
    local i = 1
    while i <= #script do
        -- THE BIG ACTUAL LOOP!!!!!
        -- biggest elseif chain, worse than localthunks' if name == this elsif name == this
        if script[i] == "+" then
            checks()
            bfu.array[bfu.pointer] = (bfu.array[bfu.pointer] + 1) % 256
        elseif script[i] == "-" then
            checks()
            bfu.array[bfu.pointer] = (bfu.array[bfu.pointer]- 1) % 256
        elseif script[i] == ">" then
            checks()
            bfu.pointer = (bfu.pointer % #bfu.array) + 1
        elseif script[i] == "<" then
            checks()
            bfu.pointer = ((bfu.pointer - 2) % #bfu.array) + 1
        elseif script[i] == "." then
            checks()
            bfu.output[#bfu.output+1] = string.char(bfu.array[bfu.pointer])
        elseif script[i] == "," then
            checks()
            bfu.array[bfu.pointer] = string.byte(input or "", input_pos) or 0
            input_pos = input_pos + 1
        elseif script[i] == "[" then
            checks()
            if bfu.array[bfu.pointer] == 0 then
                i = jumps[i]
            end
        elseif script[i] == "]" then
            checks()
            if bfu.array[bfu.pointer] ~= 0 then
                i = jumps[i]
            end
        end
        i = i + 1
    end
    return table.concat(bfu.output)
end
--[[local script_for_brain = io.read()
local input_for_brain = io.read() or nil
print(Krp.execute_brainfugd(script_for_brain, input_for_brain))
if u ever wanted to brain fugd then uncomment this]]