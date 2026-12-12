chunk=class:extend({
	celx=0,
	cely=0,
	sx=0,
	sy=0,
    coins={},
    gifts={},
	rnd_cb=true,
	-- class
	pool={},
	def={
		{celx=0,cely=0},
		{celx=16,cely=0,coins={{w=4,h=1,x=32,y=88},{w=3,h=1,x=80,y=80},{w=1,h=1,x=72,y=72},{w=1,h=1,x=64,y=80},{w=1,h=1,x=104,y=88},}, rnd_cb=false, gifts={{x=24, y=88}}},
		{celx=32,cely=0,coins={{w=7,h=1,x=8,y=16},{w=3,h=2,x=40,y=56},{w=3,h=2,x=80,y=72},{w=16,h=1,x=0,y=96},}, rnd_cb=true, gifts={{x=88, y=32}}},
		{celx=48,cely=0,coins={{w=6,h=1,x=72,y=16},{w=6,h=1,x=72,y=56},{w=4,h=3,x=80,y=72},{w=3,h=2,x=24,y=32},}, rnd_cb=true, gifts={{x=32, y=24},{x=32, y=96}}},
		{celx=64,cely=0,coins={{w=5,h=2,x=16,y=16},{w=3,h=1,x=0,y=96},{w=6,h=1,x=24,y=80},{w=4,h=1,x=72,y=64},},rnd_cb=true, gifts={{x=104, y=8},{x=104, y=96}}},
		{celx=80,cely=0,coins={{w=16,h=2,x=0,y=88},{w=16,h=2,x=0,y=56},{w=16,h=2,x=0,y=32},{w=16,h=1,x=0,y=16}},rnd_cb=true, gifts={{x=64, y=48}}},
		{celx=96,cely=0,coins={{w=1,h=6,x=32,y=40},{w=2,h=2,x=72,y=56},{w=2,h=2,x=104,y=56}},rnd_cb=true, gifts={{x=40, y=16},{x=96, y=16}}},
		{celx=112,cely=0,coins={{w=3,h=2,x=56,y=32},{w=4,h=2,x=0,y=88},{w=3,h=2,x=32,y=80},{w=3,h=2,x=56,y=72},{w=3,h=2,x=80,y=80},{w=3,h=2,x=104,y=88},},rnd_cb=true, gifts={{x=64, y=48}}},
		-- high speed only (cely=16): pits, one-way canes, no walls
		{celx=16,cely=16,coins={{w=3,h=1,x=16,y=96},{w=3,h=1,x=56,y=56},{w=2,h=1,x=96,y=96}},gifts={{x=64,y=40}}},
		{celx=32,cely=16,coins={{w=7,h=1,x=32,y=72},{w=2,h=1,x=104,y=96}},gifts={{x=48,y=48}}},
		{celx=96,cely=16,coins={{w=3,h=1,x=24,y=72},{w=3,h=1,x=56,y=96},{w=3,h=1,x=88,y=72}},gifts={{x=64,y=56}}},
		{celx=112,cely=16,coins={{w=6,h=1,x=32,y=80},{w=2,h=1,x=104,y=96}},gifts={{x=88,y=64}}},
	},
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

	spawn=function(d,x)
		chunk({sx=x,celx=d.celx,cely=d.cely,coins=d.coins,rnd_cb=d.rnd_cb,gifts=d.gifts})
	end,

	each=function(_ENV,method,...)
		for e in all(pool) do
			if (e[method]) e[method](e,...)
		end
	end,
	-- instance
	init=function(_ENV)
		add(pool,_ENV)
		foreach(gifts, function (g)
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
				gift({x=sx+g.x,y=sy+g.y,value=value,sprite=sprite})
			end
		end)
		foreach(coins, function (b)
			if not rnd_cb or rnd() > 0.75 then
				coin.block(b.w, b.h, sx+b.x,sy+b.y)
			end
		end)
	end,
	update=function(_ENV)
		while #pool < 2 do
			local d
			repeat
				d = rnd(def)
			-- up to speed 2 only cely 0 chunks; above it only jump-only
			-- chunks: celx 16,32,96,112 of both map rows
			until d != def[1] and (speed>2 and abs(d.celx-64)>16 or speed<=2 and d.cely==0)
			spawn(d,pool[#pool].sx+128)
		end
		sx-=speed
		if sx < -128 then
			destroy(_ENV)
		end
	end,
	draw=function(_ENV)
		map(celx,cely,sx,sy,16,16)
	end,
	destroy=function(_ENV)
		del(pool,_ENV)
	end
})