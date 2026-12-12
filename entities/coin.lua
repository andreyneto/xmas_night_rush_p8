coin=entity:extend({
    x=64,
    y=64,
    w=8,
    h=8,
    -- shared animation frame (1..8), set once per frame by
    -- game_scene.draw; all coins spin in sync
    frame=1,
	pool={},
    update=function (_ENV)
        x-=speed
        if x+w < 0 then destroy(_ENV) end
    end,
    -- false (not noop) so entity:each("animate") skips coins
    animate=false,
    draw=function (_ENV)
        spr(frame, x, y)
    end,
	create_spark=function(_ENV)
		spark({
			x=x-2+rnd(9),
			y=y-2+rnd(4),
			frames=4+rnd(4),
		})
	end,
    randon=function(chunk)
        local sy = chunk.sy
        local sx = chunk.sx
		for r=1,16 do
			local cx = rndb(1,16)*8
			local cy = rndb(2,12)*8
			coin({x=cx+sx,y=cy+sy})
		end
    end,
    block=function(w, h, bx, by)
        for i=0, w-1 do
            for j=0, h-1 do
                local cx = i*8
                local cy = j*8
                coin({x=bx+cx, y=by+cy})
            end
        end
    end
})