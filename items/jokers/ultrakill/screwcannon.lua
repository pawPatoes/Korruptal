if not Krp._screw_sell_hook then
    Krp._screw_sell_hook = true
    if EventManager and EventManager.clear_queue then
        local old_clear_queue = EventManager.clear_queue
        function EventManager:clear_queue(queue, exception)
            if Krp._screw_drill_src and (not queue or queue == "base") then
                Krp._screw_drill_src:stop()
            end
            return old_clear_queue(self, queue, exception)
        end
    end
    local old_sell_card = Card.sell_card
    function Card:sell_card()
        local is_joker = self.ability and self.ability.set == "Joker"
        local is_self_cannon = self.config and self.config.center and self.config.center.key == "j_krp_screw_railcannon"
        local not_screwed = not (self.ability and self.ability["krp_screwed"])
        local cannons = (is_joker and not is_self_cannon and not_screwed and G and G.jokers) and SMODS.find_card("j_krp_screw_railcannon") or {}

        if #cannons > 0 then
            if Krp.recursive(G, "KRP_RAIL") then return end
            if self.area and self.area.remove_from_highlighted then
                self.area:remove_from_highlighted(self, true)
            end
            local cannon = pseudorandom_element(cannons, pseudoseed("krp_screw_cannon"))
            Krp.OBLITERATE_CARD(cannon, self, false, 1, {
                colour = G.C.GREEN,
                shot_sound = "krp_screwdriver_shot.ogg",
                skip_explode = true,
                on_hit = function(hit_targets)
                    for _, v in ipairs(G.jokers.cards) do
                        if v.ability and v.ability["krp_screwed"] then
                            v:remove_sticker("krp_screwed")
                        end
                    end
                    local t = hit_targets[1]
                    if t and not t.removed then
                        t:add_sticker("krp_screwed", true)
                        cannon:juice_up()
                        t:juice_up()
                        SMODS.calculate_effect({
                            message = localize("k_screwed_ex"),
                            colour = G.C.GREEN,
                        }, t)
                    end
                    if not Krp._screw_drill_src then
                        local fdata = NFS.newFileData(SMODS.Mods["korruptal"].path .. "assets/sounds/screwdriver_drill.ogg")
                        Krp._screw_drill_src = love.audio.newSource(fdata, "static")
                        Krp._screw_drill_src:setLooping(true)
                    end
                    local drill_src = Krp._screw_drill_src
                    local vol = (G.SETTINGS.SOUND.volume / 100) * (G.SETTINGS.SOUND.game_sounds_volume / 100)
                    drill_src:stop()
                    drill_src:setVolume(vol)
                    drill_src:play()
                    G.E_MANAGER:add_event(Event({
                        trigger = "after",
                        blockable = false,
                        blocking = false,
                        timer = "REAL",
                        delay = 2,
                        func = function()
                            drill_src:stop()
                            return true
                        end
                    }))
                end,
            })
            return
        end

        old_sell_card(self)
    end
end

SMODS.Joker{
    key = "screw_railcannon",
    atlas = "krp_jokers2",
    pos = { x = 1, y = 0 },
    soul_pos = {
        x = 1,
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
    unlocked = true,
    discovered = false,
    blueprint_compat = false,
    eternal_compat = true,
    perishable_compat = true,
    config = {
        extra = {
            gain = 2.5, -- 200% (double)
            sucks = 0.25 -- 25% sell rate sucked
        }
    },
    pools = {
        ["railcannon"] = true
    },
    loc_txt = {
        name = "{X:green,C:white}Screwdriver#3#Railcannon{}",
        text = {
            "When selling a {C:attention}Joker{},",
            "suck out {X:money,C:white} #1#% {} of",
            "{X:money,C:white} #2#% {} of its {C:attention}Sell Value{}",
            "at end of round",
        },
    },
    loc_vars = function(self, info_queue, card)
        return {
            vars = {
                card.ability.extra.gain * 100,
                card.ability.extra.sucks * 100,
                " "
            }
        }
    end,
}
SMODS.Sticker{
    key = "screwed",
    atlas = "krp_stickers",
    pos = { x = 1, y = 0 },
    badge_colour = HEX("00ff3c"),
    should_apply = function(...)
        return false
    end,
    config = {
        extra = {
            gain = 2.5,
            sucks = 0.25
        },
    },
    loc_txt = {
        name = "Screwed",
        label = "Screwed",
        text = {
            "Suck out {X:money,C:white} #1#% {} of",
            "{X:money,C:white} #2#% {} of this card's {C:attention}Sell Value{}",
            "at end of round",
        }
    },
    apply = function(self, card, val)
        card.ability[self.key] = val and {} or nil
    end,
    loc_vars = function(self, info_queue, card)
        local og = G.P_CENTERS.j_krp_screw_railcannon.config.extra
        return {
            vars = {
                og.gain * 100,
                og.sucks * 100
            }
        }
    end,
    calculate = function(self, card, context)
        if G.STAGE == G.STAGES.RUN and G.jokers and not next(SMODS.find_card("j_krp_screw_railcannon", true)) then
            card:remove_sticker(self.key)
            card:juice_up()
            SMODS.calculate_effect({
                message = "Un" .. string.lower(localize("k_screwed_ex")), -- unnecessary
                colour = G.C.GREEN,
                Krp_not_a_trigger = true
            }, card)
        end
        if context.end_of_round and context.main_eval and not context.blueprint then
            local og = G.P_CENTERS.j_krp_screw_railcannon.config.extra
            local sucked = math.max(1, math.floor((card.sell_cost or 0) * og.sucks))
            local payout = math.max(1, math.floor(sucked * og.gain))
            card.ability.extra_value = card.ability.extra_value or 0
            for i = 1, payout do
                G.E_MANAGER:add_event(Event({
                    trigger = "after",
                    blocking = false,
                    delay = (i - 1) * (0.5 / payout),
                    func = function()
                        ease_dollars(1, true)
                        return true
                    end,
                }))
            end
            for i = 1, sucked do
                G.E_MANAGER:add_event(Event({
                    trigger = "after",
                    delay = 0.5 / sucked,
                    func = function()
                        Krp.add(card.ability, "extra_value", -1, "+")
                        card:set_cost()
                        card:juice_up(0.1, 0.1)
                        return true
                    end,
                }))
            end
            G.E_MANAGER:add_event(Event({
                trigger = "immediate",
                func = function()
                    card:set_cost()
                    if card.sell_cost <= 0 then
                        SMODS.destroy_cards({ card }, { bypass_eternal = true })
                    end
                    return true
                end,
            }))
            play_sound("krp_screwdriver_motor.ogg", 1, 2.5)
            return {
                message = localize("k_sucked_ex"),
                colour = G.C.GREEN,
            }
        end
    end,
}