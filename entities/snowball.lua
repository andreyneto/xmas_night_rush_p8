snowball=entity:extend({
    x=64,
    y=64,
    w=5,
    h=5,
    st=0,
    sht=false,
    wrn=false,
    sprite=107,
    spd=4.5, -- fixed; was speed*5 at load (speed=0.9), never scaled
	pool={},
    anim=0,
    pl=false,
    lk=false,
    dl=0, -- extra fire delay (volleys)
    wrnsnd=false,
    shtsnd=false,
    init=function (_ENV)
		add(entity.pool,_ENV)
		if pool != entity.pool then
			add(pool,_ENV)
		end
        st=time()
    end,
    update=function (_ENV)
        sht=st<time()-4-dl
        wrn=st<time()-3
        -- aim like a jetpack joyride missile: the warning follows
        -- santa's height (world y, same camera as santa, so no
        -- y_offset math) at most 1px/frame, then locks 0.3s (9f)
        -- before the shot. +4 lines the ball's centre (y+4, as drawn)
        -- up with santa's (y+8)
        lk=st<time()-3.7
        if not lk then
            y+=mid(-1,scene.current.player.y+4-y,1)
        end
        if wrn and not wrnsnd then
            sfx(13)
            wrnsnd=true
        end
        if sht then
            if not shtsnd then
                sfx(12)
                shtsnd = true
            end
            x-=spd
        end
        if x+w+32 < 0 then destroy(_ENV) end
    end,
    -- runs after update each frame, before draw (same timing as before)
    animate=function (_ENV)
        if sht then
            dust({
                x=x+4,
                y=y+4,
                rad=5,
                sy=0,
                clr=13,
                frames=2+rnd(4),
            })
            dust({
                x=x+4,
                y=y+4,
                rad=4,
                sy=0,
                clr=6,
                frames=2+rnd(4),
            })
            dust({
                x=x+4,
                y=y+4,
                rad=3,
                sy=0,
                frames=2+rnd(4),
            })
        end
    end,
    draw=function (_ENV)
        if(not sht) then
            if wrn then
                -- locked: blink twice as fast (3f vs 6f per toggle)
                if(time()-anim>(lk and 1/15 or 1/6)) then
                    anim = time()
                    pl = not pl
                end
            end
            if (pl) pal(8, 9, 0) pal(1,0,0)
            spr(107,128-16,y-4,2,2)
            pal()
        end
    end,
})