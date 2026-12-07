"""Create five original vector logo directions; no winner is installed."""
from pathlib import Path
import json

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'static' / 'branding' / 'revenuewatch'
OUT.mkdir(parents=True, exist_ok=True)
OPTIONS = [
    ('01-signal', 'Signal', '#84e7cf', 'Umsatzkurve trifft Watch-Ring.', '''<circle cx="128" cy="128" r="76" fill="none" stroke="currentColor" stroke-opacity=".16" stroke-width="12"/>
<path d="M190 171a76 76 0 1 1-3-91" fill="none" stroke="currentColor" stroke-width="12" stroke-linecap="round"/>
<path d="m79 153 34-34 25 21 38-48" fill="none" stroke="currentColor" stroke-width="14" stroke-linecap="round" stroke-linejoin="round"/>
<circle cx="199" cy="185" r="8" fill="currentColor"/>'''),
    ('02-confluence', 'Confluence', '#99c7ff', 'Zwei Einnahmequellen. Ein Blick.', '''<path d="M64 87h27c32 0 29 41 59 41h35M64 169h27c32 0 29-41 59-41" fill="none" stroke="currentColor" stroke-width="15" stroke-linecap="round"/>
<path d="M153 89h37v39" fill="none" stroke="currentColor" stroke-width="15" stroke-linecap="round" stroke-linejoin="round"/>
<path d="m145 136 44-46" fill="none" stroke="currentColor" stroke-width="15" stroke-linecap="round"/>
<circle cx="62" cy="87" r="8" fill="#f0f5fb"/><circle cx="62" cy="169" r="8" fill="#f0f5fb"/>'''),
    ('03-monogram', 'Monogram', '#b4abff', 'RW als kompakte Signatur.', '''<path d="M48 184V73h43c43 0 43 57 0 57H49m41 0 36 54" fill="none" stroke="currentColor" stroke-width="14" stroke-linecap="round" stroke-linejoin="round"/>
<path d="m119 76 21 108 27-66 26 66 23-108" fill="none" stroke="currentColor" stroke-width="13" stroke-linecap="round" stroke-linejoin="round"/>'''),
    ('04-observer', 'Observer', '#84e7cf', 'Die Einnahmen im Blick.', '''<path d="M40 128c48-72 128-72 176 0-48 72-128 72-176 0Z" fill="none" stroke="currentColor" stroke-width="12" stroke-linejoin="round"/>
<rect x="99" y="132" width="13" height="25" rx="5" fill="currentColor"/>
<rect x="121" y="115" width="13" height="42" rx="5" fill="currentColor"/>
<rect x="143" y="98" width="13" height="59" rx="5" fill="currentColor"/>'''),
    ('05-fold', 'Fold', '#edaa78', 'Ein eigenständiges Watch-W.', '''<path d="M39 76h37l31 79 21-43 21 43 31-79h37l-65 129-24-49-24 49Z" fill="currentColor"/>
<path d="m128 112 21 43 31-79h37l-65 129-24-49Z" fill="#f0f5fb" fill-opacity=".7"/>
<circle cx="128" cy="65" r="9" fill="currentColor"/>'''),
]

def svg(body, accent, tile=True):
    background = '''<defs><linearGradient id="tile" x2="1" y2="1"><stop stop-color="#1c2a3e"/><stop offset="1" stop-color="#0a111d"/></linearGradient></defs><rect x="4" y="4" width="248" height="248" rx="57" fill="url(#tile)" stroke="#344357" stroke-width="2"/>''' if tile else ''
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 256 256" width="1024" height="1024" color="{accent}" role="img" aria-label="RevenueWatch logo">{background}{body}</svg>'

manifest=[]
for slug,name,accent,description,body in OPTIONS:
    for suffix,tile,color in [('', True,accent),('-mark',False,accent),('-mono',False,'#000000')]:
        (OUT/f'{slug}{suffix}.svg').write_text(svg(body.replace('#f0f5fb',color) if suffix=='-mono' else body,color,tile))
    manifest.append(dict(id=slug,name=name,accent=accent,description=description))
(OUT/'options.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2))

cards=''.join(f'''<article><span class="number">{slug[:2]}</span><img src="{slug}.svg" alt="Logo {slug[:2]}: {name}"/><h2>{name}</h2><p>{description}</p><div class="wordmark">Revenue<span>Watch</span></div><small>BY SMARTDEER</small><footer><a href="{slug}.svg" download>App-Icon SVG</a><a href="{slug}-mark.svg" download>Bildmarke SVG</a><a href="{slug}-mono.svg" download>Monochrom SVG</a></footer></article>''' for slug,name,accent,description,_ in OPTIONS)
html='''<!doctype html><html lang="de"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>RevenueWatch · Logo-Entwürfe</title><script>if(location.protocol!=='file:'){const base=document.createElement('base');base.href='/assets/branding/revenuewatch/';document.head.append(base)}</script><style>
:root{color-scheme:dark;font-family:system-ui,sans-serif;background:#080d16;color:#f0f5fb}*{box-sizing:border-box}body{max-width:1600px;margin:auto;padding:44px 30px 60px}header{margin-bottom:40px}header small{letter-spacing:.18em;color:#84e7cf}h1{font-size:clamp(32px,5vw,60px);letter-spacing:-.04em;margin:12px 0}header p{color:#a6b6c9;font-size:18px}main{display:grid;grid-template-columns:repeat(3,1fr);gap:22px}article{position:relative;text-align:center;padding:30px 20px;background:#111b2a;border:1px solid #29384a;border-radius:26px}.number{position:absolute;top:24px;left:25px;color:#a6b6c9;font-size:15px;letter-spacing:.1em}img{width:192px;height:192px;max-width:72%;display:block;margin:10px auto 24px}h2{font-size:25px;margin:6px}p{color:#a6b6c9;margin:10px 0 26px}.wordmark{font-size:29px;font-weight:650;letter-spacing:-.055em}.wordmark span{font-weight:350}article small{display:block;color:#a6b6c9;font-size:10px;letter-spacing:.22em;margin-top:8px}footer{margin-top:24px;display:flex;flex-wrap:wrap;justify-content:center;gap:6px}a{display:inline-flex;align-items:center;min-height:44px;padding:8px 10px;color:#c8e8e2;font-size:12px;border:1px solid #344357;border-radius:8px;text-decoration:none}a:focus-visible{outline:2px solid #84e7cf;outline-offset:3px}aside{padding:30px;align-self:center;color:#a6b6c9;line-height:1.6}aside strong{color:#f0f5fb}aside img{width:48px;height:48px;display:inline-block;margin:12px 8px 0 0}@media(max-width:900px){main{grid-template-columns:repeat(2,1fr)}}@media(max-width:560px){body{padding:28px 18px}main{grid-template-columns:1fr}article{padding:25px}header p{font-size:16px}}
</style><header><small>SMARTDEER / BRAND EXPLORATION</small><h1>RevenueWatch</h1><p>Fünf eigenständige Richtungen. Noch kein Logo als Standard ausgewählt.</p></header><main>'''+cards+'''<aside><strong>Klein gedacht. Klar erkennbar.</strong><p>Bildmarken ohne Text im App-Icon. Dazu eine ruhige Wortmarke und ein einfarbiger Export für jede Richtung.</p><div>'''+''.join(f'<img src="{slug}.svg" alt="{name} in 48 Pixeln"/>' for slug,name,*_ in OPTIONS)+'''</div></aside></main></html>'''
(OUT/'index.html').write_text(html)
(OUT/'README.md').write_text('# RevenueWatch – fünf Logo-Richtungen\n\nOriginale Vektorentwürfe für die Auswahl; noch kein Gewinner installiert.\n\n'+ '\n'.join(f'- **{s[:2]} {n}:** {d}' for s,n,c,d,b in OPTIONS)+'\n\nJe Richtung: App-Icon, transparente Bildmarke und einfarbige Bildmarke als SVG. Die Logoauswahl ist unabhängig von der technischen Produktumbenennung. Konzeptionelle Entwürfe, keine markenrechtliche Prüfung der Bildzeichen.\n')
print(json.dumps({'count':len(manifest),'directory':str(OUT),'svg_count':len(list(OUT.glob('*.svg')))},indent=2))
