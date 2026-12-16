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

local function draw_ultrakill_beam(x1, y1, x2, y2, colour, alpha)
    local outer, inner = resolve_beam_colors(colour)
    local dx, dy = x2 - x1, y2 - y1
    local len = math.sqrt(dx * dx + dy * dy)
    if len < 1 then return end
    local nx, ny = -dy / len, dx / len

    local segs = 14
    local pts = { x1, y1 }
    for i = 1, segs - 1 do
        local t = i / segs
        local jitter = (math.sin(G.TIMERS.REAL * 90 + i * 7.3) * 0.6 + (math.random() - 0.5) * 0.8) * 14
        pts[#pts + 1] = x1 + dx * t + nx * jitter
        pts[#pts + 1] = y1 + dy * t + ny * jitter
    end
    pts[#pts + 1] = x2
    pts[#pts + 1] = y2

    love.graphics.push("all")
    love.graphics.setLineJoin("bevel")
    love.graphics.setLineWidth(96 * alpha)
    love.graphics.setColor(outer[1], outer[2], outer[3], 0.35 * alpha)
    love.graphics.line(pts)

    love.graphics.setLineWidth(48 * alpha)
    love.graphics.setColor(outer[1], outer[2], outer[3], 0.85 * alpha)
    love.graphics.line(pts)

    love.graphics.setLineWidth(18 * alpha)
    love.graphics.setColor(inner[1], inner[2], inner[3], 1.0 * alpha)
    love.graphics.line(pts)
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

if not Krp._rail_hooks_installed then
    Krp._rail_hooks_installed = true

    local old_update = love.update
    function love.update(dt)
        if old_update then old_update(dt) end
        local st = G and G.KRP_RAIL
        if not st then return end
        st.t = st.t + dt

        local w, h = love.graphics.getWidth(), love.graphics.getHeight()
        local margin = 48

        if st.phase == "drop" then
            local gx, gy = card_screen_center(st.card)
            if st.coins_spawned < st.coins_total then
                st.coin_spawn_t = st.coin_spawn_t + dt
                local cur_delay = math.max(0.05, st.coin_delay * (0.78 ^ (st.coins_spawned - 1)))
                while st.coins_spawned < st.coins_total and st.coin_spawn_t >= cur_delay do
                    st.coin_spawn_t = st.coin_spawn_t - cur_delay
                    st.coins_spawned = st.coins_spawned + 1
                    st.coins[#st.coins + 1] = spawn_rail_coin(gx, gy, st.coins_spawned, st.coins_total)
                    play_sound("krp_coin")
                    cur_delay = math.max(0.05, st.coin_delay * (0.78 ^ (st.coins_spawned - 1)))
                end
            else
                st.drop_t = st.drop_t + dt
            end

            for i, c in ipairs(st.coins) do
                c.frame_t = c.frame_t + dt
                table.insert(c.prev, { x = c.x, y = c.y })
                if #c.prev > 6 then table.remove(c.prev, 1) end

                c.x = c.x + c.vx * dt
                c.y = c.y + c.vy * dt
                c.vy = c.vy + 1650 * dt

                if c.x < margin then c.x = margin; c.vx = math.abs(c.vx) * 0.85 end
                if c.x > w - margin then c.x = w - margin; c.vx = -math.abs(c.vx) * 0.85 end
                if c.y < margin then c.y = margin; c.vy = math.abs(c.vy) * 0.65 end
                if c.y > h - margin then c.y = h - margin; c.vy = -math.abs(c.vy) * 0.72 end
            end

            if not st.coin_pinged and st.drop_t >= 0.65 then
                st.coin_pinged = true
                play_sound("krp_coin", 1.75)
            end

            local first_c = st.coins[1]
            if first_c then
                local target_a = math.atan2(first_c.y - gy, first_c.x - gx)
                local diff = (target_a - st.gun_rot + math.pi) % (2 * math.pi) - math.pi
                st.gun_rot = st.gun_rot + diff * math.min(1, dt * 16)
            end

            if st.drop_t >= 0.7 then
                st.phase = "parry_freeze"
                st.phase_t = 0
                st.chain_idx = 1
                for _, c in ipairs(st.coins) do
                    c.vx, c.vy = 0, 0
                end
                G.video_soundtrack = ""
                play_sound("krp_parry")
            end
        elseif st.phase == "parry_freeze" then
            st.phase_t = st.phase_t + dt
            local step_t = math.max(0.05, 0.22 * (0.78 ^ ((st.chain_idx or 1) - 1)))
            if st.phase_t >= step_t then
                if st.chain_idx < #st.coins then
                    st.chain_idx = st.chain_idx + 1
                    st.phase_t = 0
                    play_sound("krp_coin", 1.75 + 0.12 * (st.chain_idx - 1))
                    play_sound("krp_parry")
                else
                    st.phase = "shoot"
                    st.phase_t = 0
                    st.recoil_vel = 0
                    play_sound(st.shot_sound or "krp_railcannon_shot")
                    if not st.skip_explode then
                        play_sound("krp_explode")
                    end
                    if G.ROOM then
                        G.ROOM.jiggle = (G.ROOM.jiggle or 0) + 28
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
            st.phase_t = st.phase_t + dt
            if st.phase_t < 0.18 then
                st.recoil_vel = st.recoil_vel + 140 * dt
            else
                st.recoil_vel = st.recoil_vel * math.exp(-4.5 * dt)
            end
            st.gun_rot = st.gun_rot + st.recoil_vel * dt

            if st.phase_t > 0.55 then
                local rest = math.floor(st.gun_rot / (2 * math.pi) + 0.5) * 2 * math.pi
                st.gun_rot = st.gun_rot + (rest - st.gun_rot) * math.min(1, dt * 8)
            end

            if st.phase_t >= 1.4 then
                G.video_soundtrack = nil
                G.KRP_RAIL = nil
            end
        end
    end

    local old_draw = love.draw
    function love.draw()
        if old_draw then old_draw() end
        local st = G and G.KRP_RAIL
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
                draw_ultrakill_beam(gun_x, gun_y, coins[1].x, coins[1].y, st.colour, 1.0)
                for i = 2, (st.chain_idx or 1) do
                    if coins[i] then
                        draw_ultrakill_beam(coins[i - 1].x, coins[i - 1].y, coins[i].x, coins[i].y, st.colour, 1.0)
                    end
                end
            end
        elseif st.phase == "shoot" then
            local alpha = math.max(0, 1 - st.phase_t / 1.4)
            if #coins > 0 then
                draw_ultrakill_beam(gun_x, gun_y, coins[1].x, coins[1].y, st.colour, alpha)
                for i = 2, #coins do
                    draw_ultrakill_beam(coins[i - 1].x, coins[i - 1].y, coins[i].x, coins[i].y, st.colour, alpha)
                end
                local last_c = coins[#coins]
                for _, tp in ipairs(st.target_pts or {}) do
                    draw_ultrakill_beam(last_c.x, last_c.y, tp.x, tp.y, st.colour, alpha)
                end
            else
                for _, tp in ipairs(st.target_pts or {}) do
                    draw_ultrakill_beam(gun_x, gun_y, tp.x, tp.y, st.colour, alpha)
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

    if use_coin then
        local coin_count = math.max(1, amount or 1)
        local coins = { spawn_rail_coin(gx, gy, 1, coin_count) }
        play_sound("krp_coin")
        G.KRP_RAIL = {
            phase = "drop",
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
            colour = beam_colour,
            coin_delay = opts.coin_delay or 0.2,
            shot_sound = opts.shot_sound,
            skip_explode = opts.skip_explode,
            on_hit = opts.on_hit,
            coins = coins,
        }
    else
        local first_tp = target_pts[1]
        local aim = first_tp and math.atan2(first_tp.y - gy, first_tp.x - gx) or 0
        play_sound(opts.shot_sound or "krp_railcannon_shot")
        if not opts.skip_explode then
            play_sound("krp_explode")
        end
        if G.ROOM then
            G.ROOM.jiggle = (G.ROOM.jiggle or 0) + 28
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
            colour = beam_colour,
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
            local st = G and G.KRP_RAIL
            if st and st.card == card and st.gun_rot then
                r = r + st.gun_rot
            end
            card.children.floating_sprite:draw_shader('dissolve', 0, nil, nil, card.children.center, scale_mod, r, nil, 0.1 + 0.03 * math.sin(1.8 * G.TIMERS.REAL), nil, 0.6)
            card.children.floating_sprite:draw_shader('dissolve', nil, nil, nil, card.children.center, scale_mod, r)
        end,
    },
    rarity = 3,
    cost = 11,
    unlocked = false,
    discovered = false,
    blueprint_compat = false,
    eternal_compat = true,
    perishable_compat = false,
    config = {
        extra = {
            cost = 5,
            gain = 1,
        }
    },
    loc_vars = function(self, info_queue, card)
        local is_alt = pseudorandom("railgun_name", 1, pseudorandom("railgun_name_2", 25, 100)) == 1
        return {
            key = is_alt and (self.key .. "_alt") or self.key,
            vars = {
                card.ability.extra.cost,
                card.ability.extra.gain,
                " ",
            }
        }
    end,
    check_for_unlock = function(self, args)
        if args.type == "destroy_card" then
            if Krp.recursive(G, "GAME", "Krp", "destroyed_cards") then
                Krp.add(G.GAME.Krp, "destroyed_cards", args.amount or 1, "+")
                if G.GAME.Krp.destroyed_cards >= 10 then
                    return true
                end
            end
        end
    end,
    can_use = function(self, card)
        if G and G.KRP_RAIL then return false end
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
            trigger = "after",
            delay = 1,
            blockable = false,
            blocking = false,
            func = function()
                check_for_unlock{
                    type = "use_railcannon"
                }
                return true
            end
        }))
        local targets = Krp.get_targets(card)
        if #targets == 0 then return end
        if to_big(G.GAME.dollars + (G.GAME.dollar_buffer or 0)) >= to_big(card.ability.extra.cost) then
            ease_dollars(-card.ability.extra.cost)
            Krp.add(card.ability.extra, "cost", card.ability.extra.gain, "+")
            Krp.OBLITERATE_CARD(card, targets, true, math.min(15, math.max(1, card.ability.extra.cost - 5)), {
                coin_delay = 0.2,
            })
        end
    end,
}