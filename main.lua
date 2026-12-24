---@diagnostic disable: undefined-field
-- i hate undefined fields
local mod = SMODS.current_mod
local mod_path = SMODS.current_mod.path -- why didnt i use mod.path? idk
mod.optional_features = { -- goofy ahh <-- correct
    post_trigger = true
}
-- Purple gradient for mod badge frfr
SMODS.Gradient({
    key = "purple",
    colours = {
        HEX("5A189A"),
        HEX("7B2CBF"),
        HEX("9D4EDD"),
        HEX("7B2CBF"),
    },
    cycle = 4,
    interpolation = "trig",
})
SMODS.current_mod.calculate = function(self, context) -- for the achievements and calculate contexts
    if context.final_scoring_step and Krp.recursive(G, "GAME", "selected_back", "effect", "center", "key") == "b_plasma" then
        check_for_unlock({
            type = "krp_pre_plasma", -- RIIIGHT before plasma does its return balance = true or smth
            chips = SMODS.Scoring_Parameters.chips.current,  -- unlock of the non-newtonian deck
            mult = SMODS.Scoring_Parameters.mult.current
        })
    end
    if (context.buying_card or context.open_booster) and (Krp.recursive(context, "card", "cost") or -6767) > 0 then
        check_for_unlock({ -- buy for the unlock of prime deck
            type = "krp_buy",
            card = context.card,
        })
    end
    if context.remove_playing_cards then
        check_for_unlock{
            type = "krp_destroy_card", -- for railcannon unlock
            amount = #context.removed
        }
    end
    if context.joker_type_destroyed then
        check_for_unlock{
            type = "krp_destroy_card", -- line 36
            amount = 1 -- peak not giving a shit
        }
    end
end
local old_calc_joker = Card.calculate_joker -- score = function() cuz if context.joker_main mixed in with otheres
function Card:calculate_joker(context) -- is a little anoying
    local ret = old_calc_joker(self, context)
    if context.joker_main and not self.debuff then
        local center = Krp.recursive(self, "config", "center")
        if center and type(center.score) == "function" then
            local s_ret = center:score(self, context)
            if s_ret then
                return ret and SMODS.merge_effects({ ret, s_ret }) or s_ret -- feeding smods.merge_effects :D
            end
        end
    end
    return ret
end
SMODS.Gradient({ -- for goober like badge thing
    key = "alt_purple",
    colours = {
        HEX("7B2CBF"),
        HEX("C77DFF"),
        HEX("E0AAFF"),
        HEX("C77DFF"),
    },
    cycle = 4,
    interpolation = "trig",
})
mod.badge_colour = SMODS.Gradients.krp_purple
G.C.krp_purple, G.C.krp_alt_purple = SMODS.Gradients.krp_purple, SMODS.Gradients.krp_alt_purple -- peak double var declaration of independence
Krp = Krp or {} --[[ if it works it works - Cryptid
however cryptid's implementation was
if not Cryptid then
    Cryptid = {}
end
which is so much longer!]]
-- i hate need check nils
---@diagnostic disable-next-line: need-check-nil
Krp.config = mod.config
---@param text string
---@param size number
---@param color? table
---@return table
local function Krp_create_credit_tab(text, size, color)  -- COLOR NOT COLOUR!!!!!
    return
    {n = G.UIT.R, config = {align = "cm"}, nodes = {
        {n = G.UIT.T, config = {text = text, colour = color or G.C.UI.TEXT_LIGHT, scale = size}},
    }}
end
mod.credits_tab = function() -- i could probably function this, i should do that wait hold on
    return {n = G.UIT.ROOT, config = {align = "cm", padding = 0.05, r = 0.1, colour = G.C.BLACK}, nodes = {
        {n = G.UIT.C, config = {align = "cm", padding = 0.1}, nodes = {
            Krp_create_credit_tab("Pixelated Summation Font - Fairfaxbold.ttf by Rebecca Bettencourt", 0.4),
            Krp_create_credit_tab("Middle sprite code - Inspired by cryptid", 0.5),
            Krp_create_credit_tab("Tier 3 voucher idea + sprite - Taken from Cryptid", 0.5),
            Krp_create_credit_tab("Mod name + goobers - https://twitch.tv/Korruptal", 0.5),
            Krp_create_credit_tab("\"Absolute\" Spectral - The hit show by the hit production", 0.4),
            Krp_create_credit_tab("Electric Railcannon - The hit game developed by the hit developer published by the hit publisher", 0.3),
            Krp_create_credit_tab("Electric Railcannon sfx and assets - taken from ULTRAKILL and code heavily modified from Yahimod", 0.3),
            Krp_create_credit_tab("Achievement icons - Cryptid", 0.5),
            Krp_create_credit_tab("Ultrakill Deck Asset - Modified from Yahimod", 0.4),
            Krp_create_credit_tab("La peace - KSI", 0.4),
            Krp_create_credit_tab("Note: Most references can be found on the card's info boxes", 0.3, G.C.UI.TEXT_DARK),
        }} -- ahh much cleaner YIPPE!!!
    }}
end
G.FUNCS.krp_reset_achievements = function(e) -- reset all ur achievements no r u sure :D
    fetch_achievements() -- GOOFY ahh function
    for k, v in pairs(SMODS.Achievements) do
        if v.mod and v.mod.id == "korruptal" then
            if G.SETTINGS and G.SETTINGS.ACHIEVEMENTS_EARNED then
                G.SETTINGS.ACHIEVEMENTS_EARNED[k] = nil
            end
            v.earned = nil
            if G.ACHIEVEMENTS and G.ACHIEVEMENTS[k] then
                G.ACHIEVEMENTS[k].earned = nil
            end
        end
    end
    fetch_achievements()
    G:save_progress() -- yeah ur cooked its saving :D
    play_sound("tarot2")
end
mod.config_tab = function()
    return {n = G.UIT.ROOT, config = {align = "cm", padding = 0.05, r = 0.1, colour = G.C.BLACK}, nodes = {
        {n = G.UIT.C, config = {align = "cm", padding = 0.1}, nodes = {
            {n = G.UIT.R, config = {align = "cm", padding = 0.08}, nodes = {
                UIBox_button({
                    label = { "Reset Achievements" },
                    button = "krp_reset_achievements",
                    minw = 4.2,
                    colour = G.C.RED,
                }) -- the config
            }},
        }}
    }}
end
local old_init = Game.init_game_object -- We're to :INJECT() into this function :D
function Game:init_game_object()
    local ret = old_init(self)
    ret.Krp = ret.Krp or {}
    ret.Krp.destroyed_cards = 0
    return ret
end
local old_process = SMODS.Achievement.process_loc_text -- i hate en-us.lua >:(
function SMODS.Achievement:process_loc_text()
    ---@diagnostic disable-next-line: need-check-nil
    old_process(self)
    if self.hidden_loc_txt then
        if self.hidden_loc_txt.name then
            self.hidden_name = true
            SMODS.process_loc_text(G.localization.misc.achievement_names, self.key .. "_hidden", self.hidden_loc_txt, "name")
        end
        if self.hidden_loc_txt.description then
            self.hidden_text = true
            SMODS.process_loc_text(G.localization.misc.achievement_descriptions, self.key .. "_hidden", self.hidden_loc_txt, "description")
        end
    end
end
Krp.goober = { -- goobers!!!!!!111111111
    triple = false,
    goober = {},
    og = {},
}
--------------------------
-- START OF KRP FUNCTIONS
--------------------------
---@param operator? "+"|"*"
---@return number
---@diagnostic disable
Krp.local_add = function(key, amount, operator)
    if not operator then operator = "+" sendWarnMessage("[Korruptal]: No operator passed into Krp.local_add, defaulting to \"+\"") end
    if operator ~= "+" and operator ~= "*" then return error("Attempted to preform non-existant operation") end
    local key2 = (operator == "+") and (key + amount) or (operator == "*") and (key * amount)
    return key2
end
---@diagnostic enable
---@param operator? "+"|"*"
---@param ref_table table
---@param amount number
---@return number
Krp.add = function(ref_table, key, amount, operator)
    local key2 = Krp.local_add(ref_table[key], amount, operator)
    ref_table[key] = key2
    return key2
end
---@param ref_table table
---@param decimal number
---@return number
Krp.round = function(ref_table, key, decimal)
    local multiplier = 10 ^ decimal
    ref_table[key] = math.floor(ref_table[key] * multiplier + 0.5) / multiplier
    return ref_table[key]
end
---@return boolean
---@return number
Krp.check_room = function(item, warn_card, amount_needed)
    local cardfilled, cardlimit = #G[item .. "s"].cards + (G.GAME[item .. "_buffer"] or 0), G[item .. "s"].config.card_limit
    local amount = cardlimit - cardfilled
    local room = cardlimit > cardfilled
    if amount < (amount_needed or 1 ) then
        if warn_card then alert_no_space(warn_card, G[item .. "s"]) end
        return false, amount
    end
    return room, amount
end
---@param ref_table table
---@param ... any
---@return any
Krp.recursive = function(ref_table, ...) -- ... my beloved
    local refs_cur = ref_table
    for _, v in ipairs({...}) do
        if type(refs_cur) == "table" and refs_cur[v] ~= nil then
            refs_cur = refs_cur[v]
        else
            return nil
        end
    end -- aint no way cryptid also made Cryptid.safe_get that does exactly this WHAT
    return refs_cur
end
--------------------------
-- END OF KRP FUNCTIONS
--------------------------
local old_badges = SMODS.create_mod_badges
function SMODS.create_mod_badges(obj, badges)
    old_badges(obj, badges)
    if obj then
        local key = obj.key -- we add the reference: thing
        if Krp.recursive(obj, "pools", "railcannon") or key == "b_krp_ultrakill" or key == "sleeve_krp_ultrakill_sleeve" then
            badges[#badges + 1] = create_badge("Reference: ULTRAKILL", G.C.emult, G.C.WHITE, 0.8)
        elseif key == "c_krp_solver" then
            badges[#badges + 1] = create_badge("Reference: The Hit Show", G.C.emult, G.C.WHITE, 0.8)
        elseif Krp.recursive(obj, "rarity") == "krp_goober" or key == "j_krp_gbr_pog" then
            badges[#badges + 1] = create_badge({"Reference: Korruptal", "(The Streamer)"}, G.C.krp_alt_purple, G.C.WHITE, 0.8)
        elseif key == "j_krp_la_peace" then -- nothing here                                                                                                                                                                                     -- dont be in the files  
            badges[#badges + 1] = create_badge({"Reference: KSI", "Reference: KSI", "Reference: KSI", "Reference: KSI", "Why are you here?", "nah thats la peace", "the code is uh", "wait what code this mod", "doesnt have a code bruh", "dumbass", "r u in the files", "uhhh", "1987 is ur code", "bro why r u here", "leave", "have fun with ur la peace", "or smth", "brainfugd", "try to put 1987", "into brainfugd"}, G.C.krp_alt_purple, G.C.WHITE, 0.8)
        end
    end
end
-- oh well fugd the last comment MOOORE
---@param card SMODS.Joker
---@return table
Krp.get_targets = function(card)
    local targets = {}
    if G.hand then
        for _, v in ipairs(G.hand.highlighted) do
            targets[#targets + 1] = v
        end
    end
    if G.jokers then
        for _, v in ipairs(G.jokers.highlighted) do
            if v ~= card then
                targets[#targets + 1] = v
            end
        end
    end
    if G.consumeables then
        for _, v in ipairs(G.consumeables.highlighted) do
            if v ~= card then
                targets[#targets + 1] = v
            end
        end
    end
    return targets
end
Krp.get_sleeve_deck = function(sleeve) -- get current deck key is outdated
    local cs_key = sleeve and sleeve.get_current_deck_key and sleeve.get_current_deck_key()
    if cs_key == "" then return "" end
    if G and G.STAGE == G.STAGES.RUN then
        return Krp.recursive(G, "GAME", "selected_back", "effect", "center", "key") or cs_key
    end
    return cs_key
end
-- Make 2x
local function ensure_2x_assets(sub_dir) -- i barely understand this bro copy and pasta goes HAARD
    sub_dir = sub_dir or ""
    local src_dir = mod_path .. "assets/1x" .. sub_dir
    local dst_dir = mod_path .. "assets/2x" .. sub_dir
    local dir_info = NFS.getInfo(src_dir)
    if not dir_info or dir_info.type ~= "directory" then
        return
    end

    if not NFS.getInfo(dst_dir) then
        NFS.createDirectory(dst_dir)
    end

    for _, file in ipairs(NFS.getDirectoryItems(src_dir)) do
        local src_path = src_dir .. "/" .. file
        local dst_path = dst_dir .. "/" .. file
        local src_info = NFS.getInfo(src_path)
        if src_info and src_info.type == "directory" then
            ensure_2x_assets(sub_dir .. "/" .. file)
        elseif src_info and string.match(file, "%.png$") then
            local dst_info = NFS.getInfo(dst_path)
            local needs_gen = not dst_info or (src_info.modtime and dst_info.modtime and src_info.modtime > dst_info.modtime)
            if needs_gen then
                local raw = NFS.read(src_path)
                if raw then
                    local file_data = love.filesystem.newFileData(raw, file)
                    local src_img = love.image.newImageData(file_data)
                    local w, h = src_img:getWidth(), src_img:getHeight()
                    local dst_img = love.image.newImageData(w * 2, h * 2)
                    for y = 0, h - 1 do
                        for x = 0, w - 1 do
                            local r, g, b, a = src_img:getPixel(x, y)
                            local dx, dy = x * 2, y * 2
                            dst_img:setPixel(dx, dy, r, g, b, a)
                            dst_img:setPixel(dx + 1, dy, r, g, b, a)
                            dst_img:setPixel(dx, dy + 1, r, g, b, a)
                            dst_img:setPixel(dx + 1, dy + 1, r, g, b, a)
                        end
                    end
                    local encoded = dst_img:encode("png")
                    NFS.write(dst_path, encoded:getString())
                end
            end
        end
    end
end
ensure_2x_assets()
-- Atlases
SMODS.Atlas({
    key = "modicon",
    path = "icon.png",
    px = 32,
    py = 32,
})
SMODS.Atlas({
    key = "krp_jokers",
    path = "jokers.png",
    px = 71,
    py = 95,
})
SMODS.Atlas({
    key = "krp_backs",
    path = "backs.png",
    px = 71,
    py = 95,
})
SMODS.Atlas({
    key = "krp_consumeables",
    path = "consumeables.png",
    px = 65,
    py = 95,
})
SMODS.Atlas{
    key = "krp_vouchers",
    path = "vouchers.png",
    px = 71,
    py = 95,
}
SMODS.Atlas{
    key = "krp_boosters",
    path = "boosters.png",
    px = 71,
    py = 95,
}
SMODS.Atlas{
    key = "krp_stickers",
    path = "stickers.png",
    px = 71,
    py = 95,
}
SMODS.Atlas{
    key = "krp_jokers2",
    path = "jokers2.png",
    px = 71,
    py = 95,
}
SMODS.Atlas{
    key = "krp_achievements",
    path = "achievements.png",
    px = 66,
    py = 66,
}
SMODS.Atlas{
    key = "krp_enhancements",
    path = "enhancements.png",
    px = 71,
    py = 95,
}
SMODS.Atlas{
    key = "krp_rock",
    path = "rock.png",
    px = 69,
    py = 93,
    atlas_table = "ANIMATION_ATLAS",
    frames = 30,
    fps = 30,
}
SMODS.Atlas{
    key = "krp_rock_rare",
    path = "rock_rare.png",
    px = 69,
    py = 93,
    atlas_table = "ANIMATION_ATLAS",
    frames = 68,
    fps = 30,
}
if CardSleeves then
    SMODS.Atlas{
    key = "krp_sleeves",
    path = "sleeves.png",
    px = 73,
    py = 95,
}
end
local to_load = {}
local full_dir = mod_path .. "assets/sounds"
local dir_info = NFS.getInfo(full_dir)
if dir_info and dir_info.type == "directory" then
    local files = NFS.getDirectoryItems(full_dir)
    table.sort(files)
    for _, file in ipairs(files) do
        local info = NFS.getInfo(full_dir .. "/" .. file)
        if info and info.type == "file" then
            to_load[#to_load + 1] = file
        end
    end
end
for _, v in ipairs(to_load) do
    SMODS.Sound{
        key = v,
        path = v
    }
end
SMODS.Font({
    key = "math",
    path = "FairfaxBold.ttf",
    render_scale = 200,
    TEXT_HEIGHT_SCALE = 0.83,
    TEXT_OFFSET = {x = 0, y = 0},
    FONTSCALE = 0.1,
    squish = 1,
    DESCSCALE = 1,
})
-- The loader :fire:
local function load_items(dir)
    local full_dir = mod_path .. dir
    local dir_info = NFS.getInfo(full_dir)
    if not dir_info or dir_info.type ~= "directory" then
        local f, err = SMODS.load_file(dir)
        if err then error(err) elseif f then f() end
        return { hello_modder_why_r_u_reading_me_im_angy = function() return true end }
    end
    local files = NFS.getDirectoryItems(full_dir)
    table.sort(files)
    for _, file in ipairs(files) do
        local rel_path = dir .. "/" .. file
        local info = NFS.getInfo(mod_path .. rel_path)
        if info and info.type == "directory" then
            load_items(rel_path)
        elseif string.match(file, "%.lua$") then
            local f, err = SMODS.load_file(rel_path)
            if err then
                error(err)
            elseif f then
                f()
            end
        end
    end
    return { hello_modder_why_r_u_reading_me_im_angy = function() return true end }
end
load_items("items"):hello_modder_why_r_u_reading_me_im_angy()
load_items("lib"):hello_modder_why_r_u_reading_me_im_angy()
load_items("brainfugd_compiler.lua"):hello_modder_why_r_u_reading_me_im_angy()