chunk=class:extend({
	celx=0,
	cely=0,
	sx=0,
	sy=0,
	-- class
	pool={},
	-- map tile under a screen point, read from the chunk drawn there
	tile=function(_ENV,px,py)
		for c in all(pool) do
			local dx=px-c.sx
			if dx>=0 and dx<128 then
				return mget(c.celx+dx\8,c.cely+(py-c.sy)\8)
			end
		end
		return 0
	end,

	each=function(_ENV,method,...)
		for e in all(pool) do
			if (e[method]) e[method](e,...)
		end
	end,
	-- instance
	-- markers 240-255: k=s&7; 0 gift slot, 1 coin, 2-7 coin group (25%)
	-- 248+k: same, drawn as candy cane (flag 7)
	init=function(_ENV)
		add(pool,_ENV)
		local roll={}
		for i=0,255 do
			local s,x,y=mget(celx+i%16,cely+i\16),sx+i%16*8,sy+i\16*8
			if s>=240 then
				local k=s&7
				if k==0 then
					local value
					local sprite
					local odds = rnd()
					if odds > 0.99 then
						sprite = 51
						value = 1000
					elseif odds > 0.95 then
						sprite = 50
						value = 500
					elseif odds > 0.85 then
						sprite = 49
						value = 250
					elseif odds > 0.7 then
						sprite = 48
						value = 100
					end
					if sprite != nil and value != nil then
						gift({x=x,y=y,value=value,sprite=sprite})
					end
				else
					roll[k]=roll[k] or rnd()
					if (k<2 or roll[k]>.75) coin({x=x,y=y})
				end
			end
		end
	end,
	update=function(_ENV)
		while #pool < 2 do
			local cx,cy
			repeat
				cx,cy=rnd(8)\1*16,rnd{0,16}
			-- up to speed 2 only cely 0 chunks; above it only jump-only
			-- chunks: celx 16,32,96,112 of both map rows
			until cx>0 and (speed>2 and abs(cx-64)>16 or speed<=2 and cy<1)
			chunk({sx=pool[#pool].sx+128,celx=cx,cely=cy})
		end
		sx-=speed
		if sx < -128 then
			destroy(_ENV)
		end
	end,
	draw=function(_ENV)
		map(celx,cely,sx,sy,16,16,0x80)
	end,
	destroy=function(_ENV)
		del(pool,_ENV)
	end
})
