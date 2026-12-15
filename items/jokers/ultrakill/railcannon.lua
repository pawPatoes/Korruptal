local function get_targets(card)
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

local function draw_ultrakill_beam(x1, y1, x2, y2, is_green, alpha)
    local outer = is_green and { 0.1, 1.0, 0.35 } or { 0.1, 0.72, 1.0 }
    local inner = is_green and { 0.85, 1.0, 0.88 } or { 0.88, 0.98, 1.0 }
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
            local c = st.coin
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

            if not st.coin_pinged and st.t >= 0.65 then
                st.coin_pinged = true
                play_sound("krp_coin", 1.75)
            end

            local gx, gy = card_screen_center(st.card)
            local target_a = math.atan2(c.y - gy, c.x - gx)
            local diff = (target_a - st.gun_rot + math.pi) % (2 * math.pi) - math.pi
            st.gun_rot = st.gun_rot + diff * math.min(1, dt * 16)

            if st.t >= 0.7 then
                st.phase = "parry_freeze"
                st.phase_t = 0
                c.vx, c.vy = 0, 0
                G.video_soundtrack = ""
                play_sound("krp_parry")
            end
        elseif st.phase == "parry_freeze" then
            st.phase_t = st.phase_t + dt
            if st.phase_t >= 0.22 then
                st.phase = "shoot"
                st.phase_t = 0
                st.recoil_vel = 0
                play_sound("krp_railcannon_shot")
                play_sound("krp_explode")
                if G.ROOM then
                    G.ROOM.jiggle = (G.ROOM.jiggle or 0) + 28
                end
                if st.card then
                    st.card:juice_up(0.8, 0.8)
                end
                if st.targets and #st.targets > 0 then
                    SMODS.destroy_cards(st.targets, { bypass_eternal = true })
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
        local c = st.coin

        if st.phase == "parry_freeze" then
            love.graphics.push("all")
            love.graphics.setColor(1, 1, 1, 0.62)
            love.graphics.rectangle("fill", 0, 0, w, h)
            love.graphics.pop()

            draw_ultrakill_beam(gun_x, gun_y, c.x, c.y, st.is_green, 1.0)
        elseif st.phase == "shoot" then
            local alpha = math.max(0, 1 - st.phase_t / 1.4)
            draw_ultrakill_beam(gun_x, gun_y, c.x, c.y, st.is_green, alpha)
            draw_ultrakill_beam(c.x, c.y, st.target_x, st.target_y, st.is_green, alpha)
        end

        if Krp._rail_coin_img and Krp._rail_coin_quads and (st.phase == "drop" or st.phase == "parry_freeze") then
            local xs, ys = w / 1920, h / 1080
            love.graphics.push("all")
            for i = 1, #c.prev do
                local p = c.prev[i]
                love.graphics.setColor(1, 0.9, 0, 0.35 * (i / #c.prev))
                love.graphics.draw(Krp._rail_coin_img, Krp._rail_coin_quads[1], p.x, p.y, 0, xs, ys, 32, 32)
            end
            love.graphics.setColor(1, 1, 1, 1)
            local idx = (math.floor((c.frame_t or 0) * 20) % 4) + 1
            local rot = (st.phase == "drop") and (c.frame_t * 14) or 0
            love.graphics.draw(Krp._rail_coin_img, Krp._rail_coin_quads[idx], c.x, c.y, rot, xs, ys, 32, 32)
            love.graphics.pop()
        end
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
        local targets = get_targets(card)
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
            delay = 0.9,
            blockable = false,
            blocking = false,
            func = function()
                check_for_unlock{
                    type = "use_railcannon"
                }
                return true
            end
        }))
        local targets = get_targets(card)
        if #targets == 0 then return end
        if to_big(G.GAME.dollars + (G.GAME.dollar_buffer or 0)) >= to_big(card.ability.extra.cost) then
            ease_dollars(-card.ability.extra.cost)
            Krp.add(card.ability.extra, "cost", card.ability.extra.gain, "+")

            local gx, gy = card_screen_center(card)
            local tx, ty = card_screen_center(targets[1])
            local is_green = pseudorandom("railgun_beam", 1, pseudorandom("railgun_beam_2", 25, 100)) == 1

            play_sound("krp_coin")
            G.KRP_RAIL = {
                phase = "drop",
                t = 0,
                phase_t = 0,
                gun_rot = 0,
                recoil_vel = 0,
                card = card,
                targets = targets,
                target_x = tx,
                target_y = ty,
                is_green = is_green,
                coin = {
                    x = gx,
                    y = gy,
                    vx = (math.random() < 0.5 and -1 or 1) * math.random(220, 420),
                    vy = -math.random(460, 620),
                    frame_t = 0,
                    prev = {},
                },
            }
        end
    end,
}