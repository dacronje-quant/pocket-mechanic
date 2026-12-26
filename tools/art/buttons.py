"""Draws the buttons: a thick dark edge, one plain bright face, one bold sign. art/ui/*.svg"""
import math
INK = "#2b1a12"
FACES = {"cream": ("#fff3d6", "#e9cf9c"), "yellow": ("#ffd84d", "#f0a92b"), "green": ("#8fdc5c", "#46a83a"), "red": ("#ff8a66", "#d8432f"), "blue": ("#8fd8f5", "#3b95c9"), "gold": ("#ffdf7a", "#e09a2a"), "grey": ("#8b8590", "#635d6b")}

def gear(n, r, hole, cx=64, cy=64, k=0.2):
    p = []
    for i in range(n):
        a = 2 * math.pi * i / n
        for d, q in ((-.30, r * (1 - k)), (-.17, r), (.17, r), (.30, r * (1 - k))):
            b = a + d * 2 * math.pi / n; p.append(f"{cx + math.sin(b) * q:.1f},{cy - math.cos(b) * q:.1f}")
    h = f"M{cx - hole},{cy}a{hole},{hole} 0 1,0 {2 * hole},0a{hole},{hole} 0 1,0 {-2 * hole},0Z"
    return f'<path fill-rule="evenodd" d="M{" L".join(p)}Z {h}"/>'

def star(cx, cy, r, inner=.46):
    return "M" + " L".join(f"{cx + math.sin(math.pi * i / 5) * r * (1 if i % 2 == 0 else inner):.1f},{cy - math.cos(math.pi * i / 5) * r * (1 if i % 2 == 0 else inner):.1f}" for i in range(10)) + "Z"

S = 'fill="none" stroke-width="10" stroke-linecap="round" stroke-linejoin="round" stroke="%s"' % INK
ICON = {
    "play": '<path d="M50,38 L92,64 L50,90Z" stroke-width="8" stroke-linejoin="round" stroke="%s"/>' % INK,
    "next": f'<path {S} d="M36,64H88M68,42L90,64L68,86"/>',
    "back": f'<path {S} d="M92,64H40M60,42L38,64L60,86"/>',
    "home": '<path d="M64,30 L98,62 H88 V94 H72 V74 H56 V94 H40 V62 H30Z" stroke-width="4" stroke-linejoin="round" stroke="%s"/>' % INK,
    "house": f'<path {S} stroke-width="7" d="M34,58 L64,32 L94,58 V94 H34Z M34,72H94 M64,56V94"/>',
    "bulb": '<path d="M64,28a25,25 0 0 1 14,46v8H50v-8a25,25 0 0 1 14,-46Z"/><rect x="51" y="85" width="26" height="6" rx="3"/><rect x="55" y="94" width="18" height="6" rx="3"/>',
    "undo": f'<path {S} d="M42,50H76a18,18 0 0 1 0,38H52M56,34L40,50L56,66"/>',
    "again": f'<path {S} d="M90,64a26,26 0 1 1 -8,-19M86,28v20h-20"/>',
    "another": f'<rect x="32" y="32" width="50" height="44" rx="8" fill="none" stroke="{INK}" stroke-width="8"/><rect x="46" y="46" width="54" height="48" rx="8"/><path d="M73,57V83M60,70H86" stroke="#fff3d6" stroke-width="9" stroke-linecap="round"/>',
    "voice": f'<path d="M34,54h14l18,-16v52l-18,-16h-14Z" stroke-width="5" stroke-linejoin="round" stroke="{INK}"/><path {S} stroke-width="8" d="M78,52a16,16 0 0 1 0,24M88,42a30,30 0 0 1 0,44"/>',
    "mute": f'<path d="M34,54h14l18,-16v52l-18,-16h-14Z" stroke-width="5" stroke-linejoin="round" stroke="{INK}"/><path {S} stroke-width="8" d="M78,54l18,20M96,54l-18,20"/>',
    "music": f'<path {S} stroke-width="8" d="M52,84V42L88,34V76"/><ellipse cx="44" cy="84" rx="12" ry="9"/><ellipse cx="80" cy="76" rx="12" ry="9"/>',
    "sound": '<path d="M64,30c-20,0 -22,20 -22,34c0,10 -8,14 -8,18h60c0,-4 -8,-8 -8,-18c0,-14 -2,-34 -22,-34Z"/><circle cx="64" cy="92" r="8"/>',
    "talk": '<path d="M36,36h56a8,8 0 0 1 8,8v28a8,8 0 0 1 -8,8h-28l-18,16v-16h-10a8,8 0 0 1 -8,-8v-28a8,8 0 0 1 8,-8Z"/>',
    "words": f'<path {S} stroke-width="9" d="M36,44H92M36,64H92M36,84H70"/>',
    "cog": gear(8, 36, 13), "gear1": gear(8, 22, 7), "gear2": gear(10, 30, 10), "gear3": gear(12, 39, 14, k=.16),
    "check": f'<path {S} stroke-width="13" d="M38,66L56,84L92,44"/>',
    "cross": f'<path {S} stroke-width="13" d="M44,44L84,84M84,44L44,84"/>',
    "hat": '<path d="M44,78V40q20,-10 40,0V78Z"/><rect x="28" y="76" width="72" height="11" rx="5.5"/>',
    "key": f'<path {S} d="M64,58V96M64,80H78M64,94H76"/><circle cx="52" cy="46" r="13" {S} stroke-width="8"/><circle cx="76" cy="46" r="13" {S} stroke-width="8"/>',
    "brush": f'<path d="M76,30l22,22l-34,28l-16,-16Z"/><path d="M44,68l16,16c-4,12 -18,14 -28,12c6,-6 4,-22 12,-28Z"/>',
    "star": f'<path d="{star(64, 67, 40)}" stroke-width="4" stroke-linejoin="round" stroke="{INK}"/>',
    "lever": f'<path {S} d="M58,84L80,42"/><circle cx="82" cy="38" r="13"/><rect x="34" y="82" width="58" height="13" rx="5"/>',
    "lock": f'<path {S} d="M48,60V50a16,16 0 0 1 32,0V60"/><rect x="38" y="58" width="52" height="38" rx="7"/>',
    "attic": f'<path {S} stroke-width="9" d="M28,66L64,32L100,66"/><path fill-rule="evenodd" d="M40,64L64,42L88,64V94H40Z M64,58l5,10l11,1.500l-8,7.500l2,11l-10,-5.500l-10,5.500l2,-11l-8,-7.500l11,-1.500Z"/>',
    "skip": f'<path d="M34,40L62,64L34,88ZM64,40L92,64L64,88Z" stroke-width="6" stroke-linejoin="round" stroke="{INK}"/><rect x="90" y="40" width="8" height="48" rx="4"/>',
    "bin": f'<path d="M42,50H86L81,98H47Z"/><rect x="36" y="38" width="56" height="8" rx="4"/><rect x="55" y="30" width="18" height="8" rx="3"/>',
}
SET = {"attic": "blue", "play": "green", "next": "green", "lever": "green", "check": "green", "bulb": "yellow", "back": "cream", "home": "cream", "house": "cream", "undo": "cream", "again": "cream", "another": "yellow", "voice": "cream", "mute": "grey", "music": "blue", "sound": "blue", "talk": "blue", "words": "blue", "cog": "cream", "hat": "red", "key": "gold", "brush": "blue", "star": "gold", "lock": "grey", "skip": "cream", "cross": "red", "bin": "red", "gear1": "cream", "gear2": "cream", "gear3": "cream"}

def svg(icon, face):
    a, b = FACES[face]
    return f'''<svg xmlns="http://www.w3.org/2000/svg" width="128" height="128" viewBox="0 0 128 128"><defs><linearGradient id="g" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{a}"/><stop offset="1" stop-color="{b}"/></linearGradient></defs>
<circle cx="64" cy="67" r="60" fill="#000" fill-opacity=".28"/><circle cx="64" cy="63" r="60" fill="{INK}"/><circle cx="64" cy="66" r="52" fill="{b}"/><circle cx="64" cy="63" r="52" fill="url(#g)"/><path d="M22,50a44,44 0 0 1 84,0" fill="none" stroke="#fff" stroke-opacity=".55" stroke-width="5" stroke-linecap="round"/>
<g fill="{INK}">{ICON[icon]}</g></svg>'''

for n, f in SET.items(): open(f"art/ui/{n}.svg", "w").write(svg(n, f))
open("art/ui/play_soft.svg", "w").write(svg("play", "cream"))
for n in ("gear1", "gear2", "gear3"): open(f"art/ui/{n}_won.svg", "w").write(svg(n, "gold")); open(f"art/ui/{n}_now.svg", "w").write(svg(n, "green"))
open("art/ui/gold.svg", "w").write(f'<svg xmlns="http://www.w3.org/2000/svg" width="128" height="128" viewBox="0 0 128 128"><g fill="#ffcf4a" stroke="{INK}" stroke-width="9" stroke-linejoin="round">{gear(10, 54, 17, k=.2)}</g></svg>')
open("art/ui/gold_off.svg", "w").write(f'<svg xmlns="http://www.w3.org/2000/svg" width="128" height="128" viewBox="0 0 128 128"><g fill="#54465a" stroke="{INK}" stroke-width="9" stroke-linejoin="round">{gear(10, 54, 17, k=.2)}</g></svg>')
