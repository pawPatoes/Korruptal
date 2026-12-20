SMODS.Voucher{
    key = "goober_factory",
    atlas = "krp_vouchers",
    pos = { x = 2, y = 0 },
    soul_pos = { x = 2, y = 2, extra = { x = 2, y = 1, }}, -- defff not taken from cryptid
    cost = 10,
    unlocked = false,
    discovered = false,
    requires = { "v_krp_goober_business" },
    loc_txt = {
        name = "Goober Factory",
        text = {
            {
                "When one {C:krp_purple}Goober{} scales,",
                "{C:attention}All {C:krp_purple}Goobers{} scale"
            },
            {
                "For your own sanity, scaling messages",
                "will {C:red}Not Appear{} for {C:attention}Forced Upgrades{}"
            },
        },
        unlock = {
            "Unlock and discover",
            "{C:attention}All {C:krp_purple}Goobers{}."
        },
    },
    check_for_unlock = function (self, args)
        if args.type == "discover_amount" then
            local goobers = 0
            local count = 0
            for _, v in ipairs(G.P_JOKER_RARITY_POOLS["krp_goober"]) do
                if v.set == "Joker" then
                        goobers = Krp.local_add(goobers, 1, "+")
                    if v.discovered == true then
                        count = Krp.local_add(count, 1, "+")
                    end
                end
            end
            if goobers <= count then
                return true
            end
        end
    end,
    redeem = function (self, voucher)
        G.GAME.Krp.goober.factory = true
    end,
}