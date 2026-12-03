SMODS.Back{
    key = "goober",
    atlas = "krp_backs",
    pos = {x=0,y=0},
    unlocked = false,
    loc_txt = {
        name = "{C:krp_alt_purple}Goober Deck",
        text = {
            "Start run with {C:attention}1{},",
            "{C:green,E:1}Random{} {C:krp_purple}Goober{}.",
            "Gain another {C:krp_purple}Goober{} when", 
            "beating {C:attention}Boss Blind{}.",
            "{C:inactive,s:0.8}(Pog Goober excluded)"
        },
        unlock = {
            "Possess {C:attention}5{C:krp_purple} Goobers"
        }
    },
    check_for_unlock = function (self, args)
        if args.type == "modify_jokers" then
            local count = 0
            pcall(function()
                for _, v in ipairs(G.jokers.cards) do
                    if v:is_rarity("krp_goober") then
                        count = count + 1
                    end
                end
            end)
            if count >= 5 then return true end
        end
    end,
    apply = function (self, back)
        G.E_MANAGER:add_event(Event({
            func = function()
            SMODS.add_card{
                set = "Joker",
                rarity = "krp_goober"
            }
            return true
        end
        }))
    end,
    calculate = function (self, back, context)
        if context.ante_change and context.ante_end then
            if Krp.check_room("joker", G.deck.cards[1], 1) then
                G.E_MANAGER:add_event(Event({
                func = function()
                    SMODS.add_card{
                        set = "Joker",
                        rarity = "krp_goober"
                    }
                return true
                end
                }))
            end
        end
    end,
}