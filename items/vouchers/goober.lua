SMODS.Voucher{
    key = "goober_sup",
    atlas = "krp_vouchers",
    pos = { x = 0, y = 0 },
    cost = 10,
    unlocked = true,
    discovered = false,
    config = {
        extra = 3
    },
    loc_txt = {
        name = "Goober Supremacy",
        text = {
            {
                "All {C:krp_purple}Goober{} values are {C:attention}Tripled"
            },
            {
                "{C:inactive}(Goober supremacy as in superiority)"
            },
        },
    },
    loc_vars = function(self, info_queue, card)
        return {
            vars = {
                card.ability.extra
            }
        }
    end,
    redeem = function (self, voucher)
        Krp.goober.triple = true
        for _, v in ipairs(G.P_JOKER_RARITY_POOLS["krp_goober"]) do
            local val, ok = Krp.recursive(v, {"config", "extra"})
            if ok == true and type(val) == "table" then
                for k, va in pairs(v.config.extra) do
                    if type(va) == "number" and not k:match("^i_") then
                        Krp.goober.og[v.key] = Krp.goober.og[v.key] or {}
                        Krp.goober.og[v.key][k] = va
                        Krp.add(val, k, 3, "*")
                    end
                end
            end
        end
        for _, area in pairs({ G.jokers, G.shop_jokers, G.pack_cards }) do
            if area and area.cards then
                for _, v in ipairs(area.cards) do
                    if v.config.center.rarity == "krp_goober" then
                        local val, ok = Krp.recursive(v, {"ability", "extra"})
                        if ok == true and type(val) == "table" then
                            for k, va in pairs(val) do
                                if type(va) == "number" and not k:match("^i_") then
                                    Krp.add(val, k, 3, "*")
                                end
                            end
                        end
                    end
                end
            end
        end
    end,
}
local old_start = Game.start_run
---@diagnostic disable-next-line: lowercase-global
function Game:start_run(args)
    if Krp.goober.triple == true then
        for _, v in ipairs(G.P_JOKER_RARITY_POOLS["krp_goober"]) do
            local val, ok = Krp.recursive(v, {"config", "extra"})
            if ok == true and type(val) == "table" then
                for k, va in pairs(val) do
                    if type(va) == "number" and not k:match("^i_") then
                        val[k] = Krp.goober.og[v.key][k]
                    end
                end
            end
        end
    end
    Krp.goober.triple = false
    return old_start(self, args)
end