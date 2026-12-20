Krp._bf_ui = Krp._bf_ui or {
    script = "",
    input = "",
    output = "",
    status = "",
}
Krp._bf_ui.status = Krp._bf_ui.status or ""
local function parse_bf_input(raw)
    if not raw or raw == "" then return "" end
    local chars = {}
    for part in (raw .. ","):gmatch("(.-),") do
        local trimmed = part:match("^%s*(.-)%s*$")
        if trimmed ~= "" then
            chars[#chars + 1] = trimmed:sub(1, 1)
        end
    end
    return table.concat(chars)
end
local function normalize_bf_script(raw)
    if not raw then return "" end
    return (raw:gsub("%(", "["):gsub("%)", "]"))
end
G.FUNCS.krp_bf_close = function(e)
    G.FUNCS.exit_overlay_menu()
    if not Krp._bf_ui.done then
        Krp._bf_ui.done = true
        G.E_MANAGER:add_event(Event({
            func = function()
                SMODS.add_card{ set = "Tarot", key = "c_krp_brainfugd", area = G.consumeables }
                return true
            end
        }))
    end
end
if not Krp._bf_key_hooked then
    Krp._bf_key_hooked = true
    local old_text_input_key = G.FUNCS.text_input_key
    G.FUNCS.text_input_key = function(args)
        args = args or {}
        local hook = G.CONTROLLER and G.CONTROLLER.text_input_hook
        local cfg = hook and hook.config and hook.config.ref_table
        local text = cfg and cfg.text
        if text and text.ref_table == Krp._bf_ui and not args.caps
            and not G.CONTROLLER.capslock
            and (args.key == "0" or args.key == "[" or args.key == "]") then
            if (cfg.max_length or 0) > string.len(text.ref_table[text.ref_value] or "") then
                TRANSPOSE_TEXT_INPUT(0)
                MODIFY_TEXT_INPUT{
                    letter = args.key,
                    text_table = text,
                    pos = text.current_position + 1,
                }
                TRANSPOSE_TEXT_INPUT(1)
            end
            return
        end
        return old_text_input_key(args)
    end
end
G.FUNCS.krp_bf_clear_script = function(e)
    Krp._bf_ui.script = ""
    play_sound("button")
    Krp.open_brainfugd_ui()
end
G.FUNCS.krp_bf_clear_input = function(e)
    Krp._bf_ui.input = ""
    play_sound("button")
    Krp.open_brainfugd_ui()
end
local function clear_bf_fields()
    Krp._bf_ui.script = ""
    Krp._bf_ui.input = ""
end
G.FUNCS.krp_bf_paste_input = function(e)
    local clip = love.system.getClipboardText()
    if clip and clip ~= "" then
        Krp._bf_ui.input = clip:gsub("[\r\n]+", ""):sub(1, 128)
        play_sound("button")
        Krp.open_brainfugd_ui()
    else
        play_sound("cancel")
    end
end
G.FUNCS.krp_bf_paste = function(e)
    local clip = love.system.getClipboardText()
    if clip and clip ~= "" then
        clip = clip:gsub("[\r\n]+", "")
        Krp._bf_ui.script = normalize_bf_script(clip)
        play_sound("button")
        Krp.open_brainfugd_ui()
    else
        play_sound("cancel")
    end
end
G.FUNCS.krp_bf_run = function(e)
    local parsed_in = parse_bf_input(Krp._bf_ui.input)
    local script = normalize_bf_script(Krp._bf_ui.script)
    local ok, out = pcall(Krp.execute_brainfugd, script, parsed_in)
    if not ok then
        Krp._bf_ui.output = "BF ERR: " .. tostring(out)
        Krp._bf_ui.status = ""
        play_sound("cancel")
        return
    end
    out = tostring(out or ""):gsub("%z", "")
    Krp._bf_ui.output = out
    Krp._bf_ui.status = ""
    if out == "1987" then
        check_for_unlock{
            type = "brainfugd"
        }
        local pool = {}
        for _, center in ipairs(G.P_JOKER_RARITY_POOLS[4] or {}) do
            if center.key and not (G.GAME.used_jokers and G.GAME.used_jokers[center.key]) then
                pool[#pool + 1] = center.key
            end
        end
        if #pool == 0 then
            for _, center in ipairs(G.P_JOKER_RARITY_POOLS[4] or {}) do
                if center.key then pool[#pool + 1] = center.key end
            end
        end
        local c = SMODS.add_card{
            set = "Joker",
            key = pseudorandom_element(pool, pseudoseed("krp_bf_1987")),
            area = G.jokers,
        }
        c:set_edition('e_negative')
        Krp._bf_ui.status = "(Secret unlocked!)"
        clear_bf_fields()
        Krp._bf_ui.done = true
        play_sound("krp_congrat.mp3")
        G.FUNCS.exit_overlay_menu()
        return
    end
    if out ~= "" then
        local fn, load_err = loadstring(out)
        if not fn then
            Krp._bf_ui.status = "(Wasn't lua code, nothing ran)"
            play_sound("tarot1")
            return
        end
        local run_ok, run_err = pcall(fn)
        if not run_ok then
            Krp._bf_ui.status = "(LUA ERR: " .. tostring(run_err) .. ")"
            play_sound("cancel")
        else
            Krp._bf_ui.status = ""
            clear_bf_fields()
            Krp._bf_ui.done = true
            play_sound("tarot2")
            G.FUNCS.exit_overlay_menu()
        end
    end
end
function Krp.open_brainfugd_ui()
    G.FUNCS.overlay_menu({
        config = { no_esc = true },
        definition = create_UIBox_generic_options({
            no_back = true,
            contents = {
                {
                    n = G.UIT.C,
                    config = { align = "cm", padding = 0.1 },
                    nodes = {
                        {
                            n = G.UIT.R,
                            config = { align = "cm", padding = 0.05 },
                            nodes = {
                                { n = G.UIT.T, config = { text = "BRAINFUGD", scale = 0.7, colour = G.C.GOLD, shadow = true } }
                            }
                        },
                        {
                            n = G.UIT.R,
                            config = { align = "cm", padding = 0.03 },
                            nodes = {
                                { n = G.UIT.T, config = { text = "+/- cell  |  >/< move  |  ( ) = [ ] loop  |  . out  |  , in", scale = 0.3, colour = G.C.UI.TEXT_INACTIVE } }
                            }
                        },
                        {
                            n = G.UIT.R,
                            config = { align = "cm", padding = 0.04 },
                            nodes = {
                                { n = G.UIT.T, config = { text = "Brainfugd Script:", scale = 0.4, colour = G.C.UI.TEXT_LIGHT, shadow = true } }
                            }
                        },
                        {
                            n = G.UIT.R,
                            config = { align = "cm", padding = 0.04 },
                            nodes = {
                                {
                                    n = G.UIT.C,
                                    config = { align = "cm" },
                                    nodes = {
                                        create_text_input({
                                            w = 6.2,
                                            h = 0.65,
                                            text_scale = 0.35,
                                            max_length = 500,
                                            all_caps = false,
                                            extended_corpus = true,
                                            prompt_text = "+-<>().,   ( () -> [] )",
                                            ref_table = Krp._bf_ui,
                                            ref_value = "script",
                                        })
                                    }
                                },
                                { n = G.UIT.B, config = { w = 0.15, h = 0.1 } },
                                {
                                    n = G.UIT.C,
                                    config = { align = "cm" },
                                    nodes = {
                                        UIBox_button({
                                            label = { "Paste" },
                                            minw = 1.4,
                                            minh = 0.65,
                                            scale = 0.35,
                                            colour = G.C.BLUE,
                                            button = "krp_bf_paste",
                                        })
                                    }
                                },
                            }
                        },
                        {
                            n = G.UIT.R,
                            config = { align = "cm", padding = 0.02 },
                            nodes = {
                                UIBox_button({
                                    label = { "Clear Script" },
                                    minw = 2.2,
                                    minh = 0.45,
                                    scale = 0.3,
                                    colour = G.C.ORANGE,
                                    button = "krp_bf_clear_script",
                                })
                            }
                        },
                        {
                            n = G.UIT.R,
                            config = { align = "cm", padding = 0.04 },
                            nodes = {
                                { n = G.UIT.T, config = { text = "Input (comma-separated, e.g. A,B,C):", scale = 0.35, colour = G.C.UI.TEXT_LIGHT, shadow = true } }
                            }
                        },
                        {
                            n = G.UIT.R,
                            config = { align = "cm", padding = 0.03 },
                            nodes = {
                                { n = G.UIT.T, config = { text = "Each ',' command reads the next item in order.", scale = 0.28, colour = G.C.UI.TEXT_INACTIVE } }
                            }
                        },
                        {
                            n = G.UIT.R,
                            config = { align = "cm", padding = 0.04 },
                            nodes = {
                                {
                                    n = G.UIT.C,
                                    config = { align = "cm" },
                                    nodes = {
                                        create_text_input({
                                            w = 6.2,
                                            h = 0.6,
                                            text_scale = 0.35,
                                            max_length = 128,
                                            all_caps = false,
                                            extended_corpus = true,
                                            prompt_text = "e.g. H,i,!  (leave empty if no ',' used)",
                                            ref_table = Krp._bf_ui,
                                            ref_value = "input",
                                        })
                                    }
                                },
                                { n = G.UIT.B, config = { w = 0.15, h = 0.1 } },
                                {
                                    n = G.UIT.C,
                                    config = { align = "cm" },
                                    nodes = {
                                        UIBox_button({
                                            label = { "Paste" },
                                            minw = 1.4,
                                            minh = 0.6,
                                            scale = 0.35,
                                            colour = G.C.BLUE,
                                            button = "krp_bf_paste_input",
                                        })
                                    }
                                },
                            }
                        },
                        {
                            n = G.UIT.R,
                            config = { align = "cm", padding = 0.02 },
                            nodes = {
                                UIBox_button({
                                    label = { "Clear Input" },
                                    minw = 2.2,
                                    minh = 0.45,
                                    scale = 0.3,
                                    colour = G.C.ORANGE,
                                    button = "krp_bf_clear_input",
                                })
                            }
                        },
                        {
                            n = G.UIT.R,
                            config = { align = "cm", padding = 0.04 },
                            nodes = {
                                { n = G.UIT.T, config = { text = "Output: ", scale = 0.4, colour = G.C.MONEY, shadow = true } },
                                { n = G.UIT.T, config = { ref_table = Krp._bf_ui, ref_value = "output", scale = 0.4, colour = G.C.WHITE, shadow = true } },
                            }
                        },
                        {
                            n = G.UIT.R,
                            config = { align = "cm", padding = 0.02 },
                            nodes = {
                                { n = G.UIT.T, config = { ref_table = Krp._bf_ui, ref_value = "status", scale = 0.28, colour = G.C.UI.TEXT_INACTIVE } },
                            }
                        },
                        {
                            n = G.UIT.R,
                            config = { align = "cm", padding = 0.08 },
                            nodes = {
                                {
                                    n = G.UIT.C,
                                    config = { align = "cm" },
                                    nodes = {
                                        UIBox_button({
                                            label = { "Run" },
                                            minw = 2.2,
                                            colour = G.C.GREEN,
                                            button = "krp_bf_run",
                                        })
                                    }
                                },
                                { n = G.UIT.B, config = { w = 0.4, h = 0.1 } },
                                {
                                    n = G.UIT.C,
                                    config = { align = "cm" },
                                    nodes = {
                                        UIBox_button({
                                            label = { "Close" },
                                            minw = 2.2,
                                            colour = G.C.RED,
                                            button = "krp_bf_close",
                                        })
                                    }
                                },
                            }
                        },
                    }
                }
            }
        })
    })
end

SMODS.Consumable{
    set = "Tarot",
    key = "brainfugd",
    atlas = "krp_consumeables",
    pos = { x = 5, y = 0 },
    cost = 3,
    hidden = true,
    soul_rate = 0.04,
    soul_set = "Spectral",
    unlocked = true,
    discovered = false,
    loc_txt = {
        name = "BrainFu{C:gold}GD{}",
        text = {
            {
            "Run any {C:blue}Lua{} command,",
            "but you have to write it",
            "in {C:attention}BrainFuGD",
            },
            {
                "{C:inactive,s:0.8}(Yes I wrote a whole compiler for this)",
            },
        }
    },
    loc_vars = function(self, info_queue, card)
    info_queue[#info_queue + 1] = {
        key = "krp_brainfugd",
        set = "Other",
    }
    return { vars = {} }
    end,
    can_use = function(self, card)
        return true
    end,
    use = function(self, card, area, copier)
        Krp._bf_ui.done = false
        Krp._bf_ui.output = ""
        Krp._bf_ui.status = ""
        Krp.open_brainfugd_ui()
    end,
}