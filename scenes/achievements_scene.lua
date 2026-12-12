achievements_scene=scene:extend({
	top=0, -- first visible row
	init=noop,
	draw=noop,

	update=function(_ENV)
		if btnp(⬇️) and top<#achievement_list-5 then
			top+=1
			sfx(7)
		end
		if btnp(⬆️) and top>0 then
			top-=1
			sfx(7)
		end
		if btnp(🅾️) then
			scene:load(title_scene)
			sfx(8)
		end
	end,

	-- hud runs after the foreground snow, so flakes never cover the list
	hud=function(_ENV)
		local l=language()
		printc(strings.achievements[l],4,7,true)
		rectfill(1,13,126,106,0)
		rect(1,13,126,106,1)
		for i=top+1,top+5 do
			local a,y,on=achievement_list[i],(i-top)*18-2,unlocked()&1<<i>0
			-- locked trophy drawn as a grey silhouette
			if(not on) for c=1,15 do pal(c,5) end
			spr(120,5,y+2)
			pal()
			print(a[l],17,y,on and 10 or 6)
			print(a[l+2],17,y+7,on and 7 or 13)
		end
		if(top>0) print("⬆️",119,4,6)
		if(top<#achievement_list-5) print("⬇️",119,112,6)
		printc("🅾️ "..strings.back[l],112,7)
	end,
})

-- checks every frame; a goal unlocks once, saved in cartdata slot 6
achievement_manager=class:extend({
	update=function(_ENV)
		local p,t=scene.current.player,total_coins()
		local stats={
			d=score.distance,
			c=score.coins,
			p=score.points,
			g=score.gifts,
			b=score.gift,
			s=speed,
			h=p and p.ball and 1 or 0,
			-- total coins, capped: only small targets use it
			t=t[1]>0 and 9999 or t[2],
			r=runs(),
		}
		for i,a in ipairs(achievement_list) do
			local bit=1<<i
			if stats[a[5]]>=a[6] and unlocked()&bit==0 then
				dset(6,unlocked()|bit)
				achievement_badge({label=a[language()]})
			end
		end
	end
})

achievement_badge=class:extend({
	y=-16,
	w=16,
	label="",
	show_time=0,
	pool={},
	sound_played=false,
	init=function (_ENV)
		add(pool, _ENV)
	end,
	draw=function (_ENV)
		local locky = scene.current.player != nil and scene.current.player.y_offset or 0
		local x = (127-w)/2
		local ly = y+locky
		rectfill(x,ly,w+x,ly+12,7)
		rectfill(x+1,ly+1,12+x,ly+11,1)
		spr(120,x+3,ly+2)
		if(w>16) print(sub(strings.achievement_unlocked[language()],1,flr((w-16)/4)), x + 16, ly+1, 5)
		if(w>16) print(sub(label,1,flr((w-16)/4)), x + 16, ly+7, 0)
	end,
	update=function (_ENV)
		if _ENV == pool[1] then
			if(show_time == 0) then
				if not sound_played then
					sfx(11,3) -- fixed channel: music uses 0-1
					sound_played = true
				end
				if y<2 then
					y+=5
					y=mid(-16,y,2)
				elseif w<105 then
					w+=8
					w=mid(0,w,105)
				else
					show_time=time()
				end
			elseif(show_time+3 <= time()) then
				if w>16 then
					w-=16
					w=mid(16,w,105)
				elseif y>-16 then
					y-=5
				else
					del(pool, _ENV)
				end
			end
		end
	end,
	draw_first=function (_ENV)
		if(#pool > 0) then draw(pool[1]) end
	end,
	each=function(_ENV,method,...)
		for e in all(pool) do
			if (e[method]) e[method](e,...)
		end
	end,
})