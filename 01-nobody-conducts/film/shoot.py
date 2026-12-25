import asyncio,pathlib,sys,base64,subprocess,time
from playwright.async_api import async_playwright
async def main(a,b,out,stills):
    async with async_playwright() as p:
        br=await p.chromium.launch(); pg=await br.new_page(viewport={'width':400,'height':700}); pg.on('pageerror',lambda e:print('ERR',e))
        await pg.goto(pathlib.Path('film.html').resolve().as_uri()); await pg.evaluate("document.fonts.load('300 20px Spline')"); await pg.wait_for_function("window.shoot")
        if stills:
            for i,t in enumerate(stills):
                n=int(t*60); await pg.evaluate(f"warm({n},{min(n,180)})"); t0=time.time(); r=await pg.evaluate(f"shoot({n},10)"); print(t,'ms/frame',round((time.time()-t0)*100))
                open(f'still{i}.jpg','wb').write(base64.b64decode(r[0]))
            return
        ff=subprocess.Popen(['ffmpeg','-y','-loglevel','error','-f','mjpeg','-framerate','60','-i','-','-vf','scale=in_range=full:out_range=tv:out_color_matrix=bt709,format=yuv420p','-c:v','libx264','-preset','veryfast','-crf','15','-x264-params','aq-mode=3','-colorspace','bt709','-color_primaries','bt709','-color_trc','bt709',out],stdin=subprocess.PIPE)
        if a: await pg.evaluate(f"warm({a},{min(a,420)})")
        for n in range(a,b,20):
            for f in await pg.evaluate(f"shoot({n},{min(20,b-n)})"): ff.stdin.write(base64.b64decode(f))
            if n//20%60==0: print(out,n,flush=True)
        ff.stdin.close(); ff.wait(); await br.close(); print('done',out,flush=True)
if sys.argv[1]=='still': asyncio.run(main(0,0,'',[float(x) for x in sys.argv[2:]]))
else: asyncio.run(main(int(sys.argv[1]),int(sys.argv[2]),sys.argv[3],None))
