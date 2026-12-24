-- heavily modded from yahimod
local function card_screen_center(c)
    if not c or not c.VT then return love.graphics.getWidth() * 0.5, love.graphics.getHeight() * 0.5 end
    local scale = (G.TILESIZE or 20) * (G.TILESCALE or 1)
    local rx = (G.ROOM and G.ROOM.T and G.ROOM.T.x) or 0
    local ry = (G.ROOM and G.ROOM.T and G.ROOM.T.y) or 0
    return (c.VT.x + c.VT.w * 0.5 + rx) * scale, (c.VT.y + c.VT.h * 0.5 + ry) * scale
end

local function ensure_coin_gfx()
    if Krp._rail_coin_img then return end
    local mod_obj = SMODS.Mods["korruptal"]
    if not mod_obj then return end
    local ok, fdata = pcall(NFS.newFileData, mod_obj.path .. "assets/1x/coin.png")
    if ok and fdata then
        Krp._rail_coin_img = love.graphics.newImage(fdata)
        local w, h = Krp._rail_coin_img:getDimensions()
        local fw, fh = 64, 64
        Krp._rail_coin_quads = {}
        for i = 0, 3 do
            Krp._rail_coin_quads[i + 1] = love.graphics.newQuad(0, i * fh, fw, fh, w, h)
        end
    end
end

local function resolve_beam_colors(colour)
    if type(colour) == "string" then
        colour = HEX(colour)
    end
    if type(colour) == "table" then
        local outer = { colour[1] or 0.1, colour[2] or 0.72, colour[3] or 1.0 }
        local inner = {
            math.min(1, outer[1] + (1 - outer[1]) * 0.8),
            math.min(1, outer[2] + (1 - outer[2]) * 0.8),
            math.min(1, outer[3] + (1 - outer[3]) * 0.8),
        }
        return outer, inner
    end
    return { 0.1, 0.72, 1.0 }, { 0.88, 0.98, 1.0 }
end

local _beam_pts = {}

local function draw_ultrakill_beam(x1, y1, x2, y2, outer, inner, alpha)
    local dx, dy = x2 - x1, y2 - y1
    local len = math.sqrt(dx * dx + dy * dy)
    if len < 1 then return end
    local nx, ny = -dy / len, dx / len

    local segs = 6
    _beam_pts[1] = x1
    _beam_pts[2] = y1
    local n = 2
    local time_base = G.TIMERS.REAL * 90
    for i = 1, segs - 1 do
        local t = i / segs
        local jitter = (math.sin(time_base + i * 7.3) * 0.6 + (math.random() - 0.5) * 0.8) * 14
        _beam_pts[n + 1] = x1 + dx * t + nx * jitter
        _beam_pts[n + 2] = y1 + dy * t + ny * jitter
        n = n + 2
    end
    _beam_pts[n + 1] = x2
    _beam_pts[n + 2] = y2
    for i = n + 3, #_beam_pts do _beam_pts[i] = nil end

    love.graphics.push("all")
    love.graphics.setLineStyle("rough")
    love.graphics.setLineJoin("none")
    love.graphics.setLineWidth(76 * alpha)
    love.graphics.setColor(outer[1], outer[2], outer[3], 0.35 * alpha)
    love.graphics.line(_beam_pts)

    love.graphics.setLineWidth(38 * alpha)
    love.graphics.setColor(outer[1], outer[2], outer[3], 0.85 * alpha)
    love.graphics.line(_beam_pts)

    love.graphics.setLineWidth(14 * alpha)
    love.graphics.setColor(inner[1], inner[2], inner[3], 1.0 * alpha)
    love.graphics.line(_beam_pts)
    love.graphics.pop()
end

local function spawn_rail_coin(gx, gy, i, total)
    local dir = (i % 2 == 1) and -1 or 1
    return {
        x = gx,
        y = gy,
        vx = dir * math.random(180, 440) + (i - (total + 1) / 2) * 90,
        vy = -math.random(440, 640) - (i - 1) * 40,
        frame_t = (i - 1) * 0.08,
        prev = {},
    }
end

local function clear_rail_state()
    if G and G.KRP_RAIL and G.KRP_RAIL.saved_paused ~= nil and G.SETTINGS then
        G.SETTINGS.paused = G.KRP_RAIL.saved_paused
    end
    G.KRP_RAIL = nil
    if G and G.CONTROLLER and G.CONTROLLER.locks then
        G.CONTROLLER.locks.krp_rail = nil
    end
end

if not Krp._rail_hooks_installed then
    Krp._rail_hooks_installed = true

    if EventManager and EventManager.update then
        local old_em_update = EventManager.update
        function EventManager:update(dt, forced)
            local st = Krp.recursive(G, "KRP_RAIL")
            if st and (st.phase == "drop" or st.phase == "parry_freeze") then
                return
            end
            return old_em_update(self, dt, forced)
        end
    end
    local old_modulate = modulate_sound
    function _G.modulate_sound(dt)
        local st = Krp.recursive(G, "KRP_RAIL")
        if st and (st.phase == "drop" or st.phase == "parry_freeze" or (st.phase == "shoot" and (st.phase_t or 0) < 0.5)) and G.SETTINGS and G.SETTINGS.SOUND then
            local saved = G.SETTINGS.SOUND.music_volume
            G.SETTINGS.SOUND.music_volume = 0
            old_modulate(dt)
            G.SETTINGS.SOUND.music_volume = saved
        else
            old_modulate(dt)
        end
    end
    local old_main_menu = Game.main_menu
    function Game:main_menu(change_context)
        clear_rail_state()
        return old_main_menu(self, change_context)
    end

    local old_start_run = Game.start_run
    function Game:start_run(args)
        clear_rail_state()
        return old_start_run(self, args)
    end

    local old_update = love.update
    function love.update(dt)
        if old_update then old_update(dt) end
        local st = Krp.recursive(G, "KRP_RAIL")
        if not st then return end
        Krp.add(st, "t", dt, "+")

        local w, h = love.graphics.getWidth(), love.graphics.getHeight()
        local margin = 48

        if st.phase == "drop" then
            local gx, gy = card_screen_center(st.card)
            if st.coins_spawned < st.coins_total then
                Krp.add(st, "coin_spawn_t", dt, "+")
                local floor = (#st.coins >= 10) and 0 or 0.01
                local cur_delay = math.max(floor, st.coin_delay * (0.86 ^ (st.coins_spawned - 1)))
                while st.coins_spawned < st.coins_total and st.coin_spawn_t >= cur_delay do
                    Krp.add(st, "coin_spawn_t", -cur_delay, "+")
                    Krp.add(st, "coins_spawned", 1, "+")
                    st.coins[#st.coins + 1] = spawn_rail_coin(gx, gy, st.coins_spawned, st.coins_total)
                    if st.t - (st.last_sfx_t or -1) >= 0.04 then
                        st.last_sfx_t = st.t
                        play_sound("krp_coin.ogg")
                    end
                    floor = (#st.coins >= 10) and 0 or 0.01
                    cur_delay = math.max(floor, st.coin_delay * (0.86 ^ (st.coins_spawned - 1)))
                end
            else
                Krp.add(st, "drop_t", dt, "+")
            end

            for i, c in ipairs(st.coins) do
                Krp.add(c, "frame_t", dt, "+")
                c.trail_t = (c.trail_t or 0) + dt
                if c.trail_t >= 0.03 then
                    c.trail_t = 0
                    if #c.prev < 4 then
                        c.prev[#c.prev + 1] = { x = c.x, y = c.y }
                    else
                        local oldest = table.remove(c.prev, 1)
                        oldest.x, oldest.y = c.x, c.y
                        c.prev[4] = oldest
                    end
                end

                Krp.add(c, "x", c.vx * dt, "+")
                Krp.add(c, "y", c.vy * dt, "+")
                Krp.add(c, "vy", 1650 * dt, "+")

                if c.x < margin then c.x = margin; c.vx = Krp.local_add(math.abs(c.vx), 0.85, "*") end
                if c.x > w - margin then c.x = w - margin; c.vx = Krp.local_add(-math.abs(c.vx), 0.85, "*") end
                if c.y < margin then c.y = margin; c.vy = Krp.local_add(math.abs(c.vy), 0.65, "*") end
                if c.y > h - margin then c.y = h - margin; c.vy = Krp.local_add(-math.abs(c.vy), 0.72, "*") end
            end

            if not st.coin_pinged and st.drop_t >= 0.65 then
                st.coin_pinged = true
                play_sound("krp_coin.ogg", 1.75)
            end

            local first_c = st.coins[1]
            if first_c then
                local target_a = math.atan2(first_c.y - gy, first_c.x - gx)
                local diff = (target_a - st.gun_rot + math.pi) % (2 * math.pi) - math.pi
                Krp.add(st, "gun_rot", diff * math.min(1, dt * 16), "+")
            end

            if st.drop_t >= 0.7 then
                st.phase = "parry_freeze"
                st.phase_t = 0
                st.chain_idx = 1
                for _, c in ipairs(st.coins) do
                    c.vx, c.vy = 0, 0
                end
                play_sound("krp_parry.ogg")
            end
        elseif st.phase == "parry_freeze" then
            Krp.add(st, "phase_t", dt, "+")
            local floor = (#st.coins >= 10) and 0 or 0.01
            local step_t = math.max(floor, 0.22 * (0.86 ^ ((st.chain_idx or 1) - 1)))
            while st.phase == "parry_freeze" and st.phase_t >= step_t do
                if st.chain_idx < #st.coins then
                    Krp.add(st, "phase_t", -step_t, "+")
                    Krp.add(st, "chain_idx", 1, "+")
                    if st.t - (st.last_sfx_t or -1) >= 0.04 then
                        st.last_sfx_t = st.t
                        play_sound("krp_coin.ogg", Krp.local_add(1.75, 0.12 * (st.chain_idx - 1), "+"))
                        play_sound("krp_parry.ogg")
                    end
                    step_t = math.max(floor, 0.22 * (0.86 ^ (st.chain_idx - 1)))
                else
                    st.phase = "shoot"
                    st.phase_t = 0
                    st.recoil_vel = 0
                    if st.saved_paused ~= nil and G and G.SETTINGS then
                        G.SETTINGS.paused = st.saved_paused
                        st.saved_paused = nil
                    end
                    st.target_pts = {}
                    for _, t in ipairs(st.targets or {}) do
                        local tx, ty = card_screen_center(t)
                        st.target_pts[#st.target_pts + 1] = { x = tx, y = ty }
                    end
                    play_sound(st.shot_sound or "krp_railcannon_shot.ogg", 1, 2.5)
                    if not st.skip_explode then
                        play_sound("krp_explosion.mp3")
                    end
                    if G.ROOM then
                        G.ROOM.jiggle = Krp.local_add(G.ROOM.jiggle or 0, 100, "+")
                    end
                    if st.card then
                        st.card:juice_up(0.8, 0.8)
                    end
                    if st.on_hit then
                        st.on_hit(st.targets)
                    elseif st.targets and #st.targets > 0 then
                        SMODS.destroy_cards(st.targets, { bypass_eternal = true })
                    end
                    for _, target in ipairs(st.targets or {}) do
                        if Krp.recursive(target, "config", "center", "key") == "j_krp_dreamachine" then
                            check_for_unlock{ type = "kill_dreamachine" }
                        end
                    end
                end
            end
        elseif st.phase == "shoot" then
            Krp.add(st, "phase_t", dt, "+")
            if st.phase_t < 0.18 then
                Krp.add(st, "recoil_vel", -140 * dt, "+")
            else
                 -- //We're to gradually retard the recoil spin
                Krp.add(st, "recoil_vel", math.exp(-4.5 * dt), "*")
            end
            Krp.add(st, "gun_rot", st.recoil_vel * dt, "+") 

            if st.phase_t > 0.55 then
                local rest = math.floor(st.gun_rot / (2 * math.pi) + 0.5) * 2 * math.pi
                Krp.add(st, "gun_rot", (rest - st.gun_rot) * math.min(1, dt * 8), "+")
            end

            if st.phase_t >= 1.4 then
                clear_rail_state()
            end
        end
    end

    local old_draw = love.draw
    function love.draw()
        if old_draw then old_draw() end
        local st = Krp.recursive(G, "KRP_RAIL")
        if not st then return end

        ensure_coin_gfx()
        local w, h = love.graphics.getWidth(), love.graphics.getHeight()
        local gun_x, gun_y = card_screen_center(st.card)
        local coins = st.coins or {}

        if st.phase == "parry_freeze" then
            local white_alpha = math.min(0.92, 0.45 + (st.chain_idx or 1) * 0.14)
            love.graphics.push("all")
            love.graphics.setColor(1, 1, 1, white_alpha)
            love.graphics.rectangle("fill", 0, 0, w, h)
            love.graphics.pop()

            if coins[1] then
                draw_ultrakill_beam(gun_x, gun_y, coins[1].x, coins[1].y, st.outer, st.inner, 1.0)
                for i = 2, (st.chain_idx or 1) do
                    if coins[i] then
                        draw_ultrakill_beam(coins[i - 1].x, coins[i - 1].y, coins[i].x, coins[i].y, st.outer, st.inner, 1.0)
                    end
                end
            end
        elseif st.phase == "shoot" then
            local alpha = math.max(0, 1 - st.phase_t / 1.4)
            if #coins > 0 then
                draw_ultrakill_beam(gun_x, gun_y, coins[1].x, coins[1].y, st.outer, st.inner, alpha)
                for i = 2, #coins do
                    draw_ultrakill_beam(coins[i - 1].x, coins[i - 1].y, coins[i].x, coins[i].y, st.outer, st.inner, alpha)
                end
                local last_c = coins[#coins]
                for _, tp in ipairs(st.target_pts or {}) do
                    draw_ultrakill_beam(last_c.x, last_c.y, tp.x, tp.y, st.outer, st.inner, alpha)
                end
            else
                for _, tp in ipairs(st.target_pts or {}) do
                    draw_ultrakill_beam(gun_x, gun_y, tp.x, tp.y, st.outer, st.inner, alpha)
                end
            end
        end

        if Krp._rail_coin_img and Krp._rail_coin_quads and (st.phase == "drop" or st.phase == "parry_freeze") then
            local xs, ys = w / 1920, h / 1080
            love.graphics.push("all")
            for _, c in ipairs(coins) do
                for i = 1, #c.prev do
                    local p = c.prev[i]
                    love.graphics.setColor(1, 0.9, 0, 0.35 * (i / #c.prev))
                    love.graphics.draw(Krp._rail_coin_img, Krp._rail_coin_quads[1], p.x, p.y, 0, xs, ys, 32, 32)
                end
                love.graphics.setColor(1, 1, 1, 1)
                local idx = (math.floor((c.frame_t or 0) * 20) % 4) + 1
                local rot = (st.phase == "drop") and (c.frame_t * 14) or 0
                love.graphics.draw(Krp._rail_coin_img, Krp._rail_coin_quads[idx], c.x, c.y, rot, xs, ys, 32, 32)
            end
            love.graphics.pop()
        end
    end
end

function Krp.OBLITERATE_CARD(card, targets, use_coin, amount, opts)
    opts = opts or {}
    if not targets then return end
    if targets.VT then targets = { targets } end
    if #targets == 0 then return end

    local gx, gy = card_screen_center(card)
    local target_pts = {}
    for _, t in ipairs(targets) do
        local tx, ty = card_screen_center(t)
        target_pts[#target_pts + 1] = { x = tx, y = ty }
    end

    local beam_colour = opts.colour
    if beam_colour == nil then
        local is_green = pseudorandom("railgun_beam", 1, pseudorandom("railgun_beam_2", 25, 100)) == 1
        beam_colour = is_green and { 0.1, 1.0, 0.35 } or { 0.1, 0.72, 1.0 }
    end
    local outer_c, inner_c = resolve_beam_colors(beam_colour)

    if G and G.CONTROLLER and G.CONTROLLER.locks then
        G.CONTROLLER.locks.krp_rail = true
    end

    if use_coin then
        local saved_paused
        if G and G.KRP_RAIL and G.KRP_RAIL.saved_paused ~= nil then
            saved_paused = G.KRP_RAIL.saved_paused
        else
            saved_paused = (G and G.SETTINGS and G.SETTINGS.paused) or false
        end
        if G and G.SETTINGS then
            G.SETTINGS.paused = true
        end
        local coin_count = math.max(1, amount or 1)
        local coins = { spawn_rail_coin(gx, gy, 1, coin_count) }
        play_sound("krp_coin.ogg")
        G.KRP_RAIL = {
            phase = "drop",
            saved_paused = saved_paused,
            t = 0,
            drop_t = 0,
            phase_t = 0,
            chain_idx = 1,
            coins_total = coin_count,
            coins_spawned = 1,
            coin_spawn_t = 0,
            gun_rot = 0,
            recoil_vel = 0,
            card = card,
            targets = targets,
            target_pts = target_pts,
            outer = outer_c,
            inner = inner_c,
            coin_delay = opts.coin_delay or 0.2,
            shot_sound = opts.shot_sound,
            skip_explode = opts.skip_explode,
            on_hit = opts.on_hit,
            coins = coins,
        }
    else
        local first_tp = target_pts[1]
        local aim = first_tp and math.atan2(first_tp.y - gy, first_tp.x - gx) or 0
        play_sound(opts.shot_sound or "krp_railcannon_shot.ogg")
        if not opts.skip_explode then
            play_sound("krp_explosion.mp3")
        end
        if G.ROOM then
            G.ROOM.jiggle = (G.ROOM.jiggle or 0) + 100
        end
        if card then
            card:juice_up(0.8, 0.8)
        end
        if opts.on_hit then
            opts.on_hit(targets)
        else
            SMODS.destroy_cards(targets, { bypass_eternal = true })
        end
        for _, target in ipairs(targets) do
            if Krp.recursive(target, "config", "center", "key") == "j_krp_dreamachine" then
                check_for_unlock{ type = "kill_dreamachine" }
            end
        end
        G.KRP_RAIL = {
            phase = "shoot",
            t = 0,
            phase_t = 0,
            gun_rot = aim,
            recoil_vel = 0,
            card = card,
            targets = targets,
            target_pts = target_pts,
            outer = outer_c,
            inner = inner_c,
            coins = {},
        }
    end
end

SMODS.Joker{
    key = "elec_railcannon",
    atlas = "krp_jokers2",
    pos = { x = 0, y = 0 },
    soul_pos = {
        x = 0,
        y = 1,
        draw = function(card, scale_mod, rotate_mod)
            if not card.children.floating_sprite then return end
            local r = rotate_mod or 0
            local st = Krp.recursive(G, "KRP_RAIL")
            if st and st.card == card and st.gun_rot then
                r = Krp.local_add(r, st.gun_rot, "+")
            end
            card.children.floating_sprite:draw_shader('dissolve', 0, nil, nil, card.children.center, scale_mod, r, nil, 0.1 + 0.03 * math.sin(1.8 * G.TIMERS.REAL), nil, 0.6)
            card.children.floating_sprite:draw_shader('dissolve', nil, nil, nil, card.children.center, scale_mod, r)
        end,
    },
    rarity = 3,
    cost = 11,
    unlocked = false,
    discovered = false,
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = false,
    config = {
        extra = {
            cost = 1,
            gain = 1,
            xmult = 1,
            xmult_gain = 0.25,
        }
    },
    pools = {
        ["railcannon"] = true
    },
    loc_vars = function(self, info_queue, card)
        local is_alt = pseudorandom("railgun_name", 1, pseudorandom("railgun_name_2", 25, 100)) == 1
        return {
            key = is_alt and (self.key .. "_alt") or self.key,
            vars = {
                card.ability.extra.cost,
                card.ability.extra.gain,
                " ",
                card.ability.extra.xmult,
                card.ability.extra.xmult_gain
            }
        }
    end,
    check_for_unlock = function(self, args)
        if args.type == "krp_destroy_card" then
            if Krp.recursive(G, "GAME", "Krp", "destroyed_cards") then
                Krp.add(G.GAME.Krp, "destroyed_cards", args.amount or 1, "+")
                if G.GAME.Krp.destroyed_cards >= 10 then
                    return true
                end
            end
        end
    end,
    can_use = function(self, card)
        if Krp.recursive(G, "KRP_RAIL") then return false end
        local targets = Krp.get_targets(card)
        return #targets > 0
            and #targets <= card.ability.consumeable.max_highlighted
            and to_big(G.GAME.dollars) >= to_big(card.ability.extra.cost)
    end,
    keep_on_use = function()
        return true
    end,
    add_to_deck = function(self, card, from_debuff)
        if from_debuff then return end
        card.ability.consumeable = { max_highlighted = 1 }
        G.jokers.config.highlighted_limit = math.max(G.jokers.config.highlighted_limit or 1, 2)
    end,
    remove_from_deck = function(self, card, from_debuff)
        if from_debuff then return end
        if #SMODS.find_card(self.key, true) <= 1 and G.jokers.config.highlighted_limit == 2 then
            G.jokers.config.highlighted_limit = 1
        end
    end,
    update = function(self, card, dt)
        if card.area == G.jokers then
            if not card.ability.consumeable then
                card.ability.consumeable = { max_highlighted = 1 }
            end
            if G.jokers.config.highlighted_limit < 2 then
                G.jokers.config.highlighted_limit = 2
            end
        end
    end,
    use = function(self, card, area, copier)
        G.E_MANAGER:add_event(Event({
            trigger = "immediate",
            blockable = false,
            blocking = true,
            func = function()
                local targets = Krp.get_targets(card)
                if #targets == 0 then return end
                if to_big(G.GAME.dollars + (G.GAME.dollar_buffer or 0)) >= to_big(card.ability.extra.cost) then
                    ease_dollars(-card.ability.extra.cost)
                    Krp.add(card.ability.extra, "cost", card.ability.extra.gain, "+")
                    local amount = math.min(25, math.max(1, card.ability.extra.cost - 1))
                    Krp.OBLITERATE_CARD(card, targets, true, amount, {
                        coin_delay = 0.2,
                        on_hit = function(hit_targets)
                        if hit_targets[1] and hit_targets[1].sell_cost then
                            ease_dollars(hit_targets[1].sell_cost)
                        end
                        SMODS.destroy_cards(hit_targets, { bypass_eternal = true })
                        SMODS.scale_card(card, {
                            ref_table = card.ability.extra,
                            ref_value = "xmult",
                            scalar_value = "xmult_gain",
                            no_message = true,
                        })
                        Krp.round(card.ability.extra, "xmult", 2)
                    end,
                    })
                end
                return true
            end
        }))
        G.E_MANAGER:add_event(Event({
            trigger = "immediate",
            blockable = true,
            blocking = false,
            func = function()
                check_for_unlock{
                    type = "use_railcannon"
                }
                return true
            end
        }))
    end,
    calculate = function(self, card, context)
        if context.joker_main then
            if card.ability.extra.xmult ~= 1 then
                return {
                    xmult = card.ability.extra.xmult
                }
            end
        end
    end,
}