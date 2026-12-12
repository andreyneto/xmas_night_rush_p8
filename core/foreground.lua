foreground=class:extend({
    init=function(_ENV)
        for i=0,128 do
            -- 45 front flakes (1px, 6/7), the rest behind the level (13/6)
            local front=i<45
            local layer=front and snow or bgsnow
            layer({
                x=rnd(128),
                y=rnd(128),
                s=front and 0 or flr(rnd(5)/4),
                spd=0.25+rnd(2),
                off=rnd(1),
                c=front and 6+flr(0.5+rnd(1)) or rnd({13,13,13,6})})
        end
    end,
    draw=function(_ENV)
        snow:each("draw")
    end,
    update=function(_ENV)
        snow:each("update")
        bgsnow:each("update")
    end
})