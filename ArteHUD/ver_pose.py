"""Conferência simultânea de frente, lateral e busto do GLB com a amostragem de NarutoRig."""
from estudo import *
import subprocess
w,h=1280,720
out=D/'Sage-R6.mp4'
bg=ground(w,h)
blit(bg,'Letreiro',36,24,270,71)
label(bg,1237,46,'Sábio    /    Estudo de movimento 3D',26,ice,'fredoka','rm')
label(bg,1237,80,'GLB recebido    •    Pose local fora do Studio    •    20 quadros/s',17,muted,'nunito','rm')
for x,title in [(239,'Frente'),(672,'Perfil direito'),(1060,'Retrato')]:
    label(bg,x,143,title,20,cyan)
for x in [42,478]:
    slice9(bg,'Painel',x,172,396,412,25)
slice9(bg,'Tipo2',916,172,294,412,23)
mana(bg,955,213,2,70)
label(bg,1157,212,'T2',22,gold)
label(bg,1062,494,'Naruto Sábio',26)
for j,n in enumerate(['Espada','Escudo']):
    blit(bg,n,974+98*j,521,36);label(bg,1028+98*j,539,'54'[j],24)
progress=[(0,'Repouso'),(90,'Preparação'),(112,'Concentração'),(143,'Avanço'),(154,'Contato'),(163,'Recuperação')]
proc=subprocess.Popen(['ffmpeg','-loglevel','error','-y','-f','rawvideo','-pixel_format','rgb24','-s','1280x720','-framerate','20','-i','-','-an','-vcodec','libx264','-pix_fmt','yuv420p','-crf','16','-movflags','+faststart',str(out)],stdin=subprocess.PIPE)
for i in range(181):
    b=bg.copy()
    for x,yaw in [(53,6),(489,-74)]:
        pose=render('Sage',374,382,i,True,yaw,True)
        b.alpha_composite(pose,(x,189))
    portrait=ImageOps.fit(art('Pradaria'),(250,219))
    portrait.alpha_composite(render('Sage',250,219,i%72))
    b.alpha_composite(portrait,(938,247))
    label(b,51,635,next(v for k,v in reversed(progress) if k<=i),23,gold,'fredoka','lm')
    label(b,1221,636,'NarutoRig   /   '+f'{i/20:.2f}'.replace('.',',')+' s',19,ice,'nunito','rm')
    draw=ImageDraw.Draw(b)
    draw.line((53,673,1223,673),fill='#1c4061',width=5)
    draw.line((53,673,53+1170*i//180,673),fill=cyan,width=5)
    for index,title in progress:
        x=53+1170*index//180
        draw.polygon([(x-6,673),(x,667),(x+6,673),(x,679)],fill=gold if index<=i else muted)
    proc.stdin.write(b.convert('RGB').tobytes())
proc.stdin.close()
assert proc.wait()==0
