"""Builds the shell's icon set: tay's own CMF icons without their tile, plus missing ones in the same line style."""
import re,sys,pathlib
src,out=map(pathlib.Path,sys.argv[1:3])
own={'firefox':'firefox','discord':'com.discord','files':'com.android.documentsui','terminal':'kitty','settings':'com.android.settings',
 'telegram':'org.telegram.messenger','signal':'org.thoughtcrime.securesms','shield':'com.x8bit.bitwarden','music':'io.bassi.Amberol','monitor-graph':'htop','chat':'org.denialwm.Messages','camera':'org.denialwm.Camera'}
H='<svg xmlns="http://www.w3.org/2000/svg" width="96" height="96" viewBox="40 40 176 176">'
for n,f in own.items():
    p=src/(f+'.svg')
    if not p.exists(): print('no source icon:',n,f); continue
    b=re.sub(r'<rect x="8" y="8"[^>]*/>','',p.read_text(),count=1)
    (out/(n+'.svg')).write_text(re.sub(r'<svg[^>]*>',H,b,count=1))
S='fill="none" stroke="#f2f2f2" stroke-width="13" stroke-linecap="round" stroke-linejoin="round"'
A='fill="none" stroke="#ff6a1a" stroke-width="13" stroke-linecap="round" stroke-linejoin="round"'
F='fill="#ff6a1a"'
new={
'claude':f'<path d="M178 92a62 62 0 1 0 0 72" {S}/><circle cx="140" cy="128" r="15" {F}/>',
'steam':f'<rect x="58" y="86" width="140" height="88" rx="40" {S}/><path d="M98 114v32M82 130h32" {S}/><circle cx="162" cy="130" r="12" {F}/>',
'obs':f'<circle cx="128" cy="128" r="66" {S}/><circle cx="128" cy="128" r="26" {F}/>',
'video':f'<rect x="60" y="74" width="136" height="108" rx="20" {S}/><path d="M114 104v48l40-24z" {F}/>',
'spotify':f'<path d="M66 100q62-26 124 6M74 132q54-20 104 6" {S}/><path d="M84 162q42-14 80 5" {A}/>',
'server':f'<rect x="62" y="68" width="132" height="50" rx="14" {S}/><rect x="62" y="138" width="132" height="50" rx="14" {S}/><path d="M90 93h1M90 163h1" {A}/>',
'remote':f'<rect x="60" y="70" width="136" height="92" rx="16" {S}/><path d="M104 190h48" {S}/><path d="M112 116h32" {A}/>',
'code':f'<path d="M102 88l-40 40 40 40M154 88l40 40-40 40" {S}/><path d="M138 80l-20 96" {A}/>',
'power':f'<path d="M92 84a62 62 0 1 0 72 0" {S}/><path d="M128 62v56" {A}/>',
'volume':f'<path d="M66 108v40h26l36 30V78l-36 30z" {S}/><path d="M156 106q18 22 0 44" {A}/>',
'mic':f'<rect x="104" y="58" width="48" height="82" rx="24" {S}/><path d="M78 122a50 50 0 0 0 100 0M128 172v26" {S}/><path d="M128 86v22" {A}/>',
'wave':f'<path d="M68 112v32M98 92v72M158 92v72M188 112v32" {S}/><path d="M128 70v116" {A}/>',
'mute':f'<path d="M66 108v40h26l36 30V78l-36 30z" {S}/><path d="M156 112l34 34M190 112l-34 34" {A}/>',
'night':f'<path d="M184 150a64 64 0 1 1-70-84 52 52 0 0 0 70 84z" {S}/><circle cx="170" cy="92" r="11" {F}/>',
'install':f'<path d="M128 58v84" {A}/><path d="M94 112l34 34 34-34M66 160v30h124v-30" {S}/>',
'sun':f'<circle cx="128" cy="128" r="25" {A}/><path d="M128 66v14M128 176v14M66 128h14M176 128h14M84 84l10 10M162 162l10 10M172 84l-10 10M94 162l-10 10" {S}/>',
'phone':f'<rect x="84" y="56" width="88" height="144" rx="16" {S}/><path d="M118 176h20" {A}/>',
'echo':f'<rect x="60" y="76" width="136" height="92" rx="14" {S}/><path d="M96 196h64" {S}/><path d="M104 122v.1M128 122v.1M152 122v.1" {A}/>',
'send':f'<path d="M70 150v34h116v-34" {S}/><path d="M128 156V70M98 98l30-30 30 30" {A}/>',
'belloff':f'<path d="M76 164h104l-12-20v-32a40 40 0 0 0-80 0v32z" {S}/><path d="M72 76l112 112" {A}/>',
'widget':f'<rect x="62" y="62" width="58" height="58" rx="12" {S}/><rect x="136" y="62" width="58" height="58" rx="12" {S}/><rect x="62" y="136" width="58" height="58" rx="12" {S}/><path d="M165 144v44M143 166h44" {A}/>',
'cloud':f'<path d="M92 172a30 30 0 0 1 0-60 42 42 0 0 1 80-6 33 33 0 0 1 0 66z" {S}/><path d="M112 146h.1" {A}/>',
'rain':f'<path d="M92 148a28 28 0 0 1 0-56 42 42 0 0 1 80-6 31 31 0 0 1 0 62z" {S}/><path d="M100 174l-6 16M132 174l-6 16M164 174l-6 16" {A}/>',
'snow':f'<path d="M92 148a28 28 0 0 1 0-56 42 42 0 0 1 80-6 31 31 0 0 1 0 62z" {S}/><path d="M96 180h.1M130 188h.1M164 180h.1" {A}/>',
'storm':f'<path d="M92 148a28 28 0 0 1 0-56 42 42 0 0 1 80-6 31 31 0 0 1 0 62z" {S}/><path d="M136 128l-20 32h26l-18 32" {A}/>',
'fog':f'<path d="M92 132a26 26 0 0 1 0-52 42 42 0 0 1 80-6 29 29 0 0 1 0 58z" {S}/><path d="M76 160h104M92 188h72" {A}/>',
'layout':f'<rect x="58" y="70" width="140" height="116" rx="14" {S}/><path d="M120 70v116M120 128h78" {A}/>',
'bell':f'<path d="M76 164h104l-12-20v-32a40 40 0 0 0-80 0v32z" {S}/><path d="M116 190h24" {A}/>',
'lock':f'<rect x="72" y="112" width="112" height="78" rx="16" {S}/><path d="M96 112V92a32 32 0 0 1 64 0v20" {S}/><circle cx="128" cy="151" r="11" {F}/>',
'restart':f'<path d="M186 128a58 58 0 1 1-18-42" {S}/><path d="M172 54v36h-36" {A}/>',
'logout':f'<path d="M120 66H82a14 14 0 0 0-14 14v96a14 14 0 0 0 14 14h38" {S}/><path d="M112 128h80M164 98l30 30-30 30" {A}/>',
'prev':f'<path d="M176 80v96l-68-48z" {S}/><path d="M82 82v92" {A}/>','next':f'<path d="M80 80v96l68-48z" {S}/><path d="M174 82v92" {A}/>',
'play':f'<path d="M92 72v112l92-56z" {S}/>','pause':f'<path d="M100 76v104" {S}/><path d="M156 76v104" {A}/>',
'look':f'<path d="M62 86h132M62 128h132M62 170h132" {S}/><circle cx="102" cy="86" r="17" fill="#161618"/><circle cx="102" cy="86" r="17" {A}/><circle cx="154" cy="128" r="17" fill="#161618"/><circle cx="154" cy="128" r="17" {S}/><circle cx="90" cy="170" r="17" fill="#161618"/><circle cx="90" cy="170" r="17" {S}/>',
'apps':''.join(f'<circle cx="{84+44*x}" cy="{84+44*y}" r="13" fill="{"#ff6a1a" if (x,y)==(2,0) else "#f2f2f2"}"/>' for x in range(3) for y in range(3)),
'record':f'<circle cx="128" cy="128" r="62" {S}/><circle cx="128" cy="128" r="22" {F}/>',
'scan':f'<path d="M66 100V66h34M156 66h34v34M190 156v34h-34M100 190H66v-34" {S}/><path d="M98 112h60M98 144h38" {A}/>',
'drop':f'<path d="M128 62c26 32 44 54 44 78a44 44 0 0 1-88 0c0-24 18-46 44-78z" {S}/><path d="M128 162a22 22 0 0 0 22-22" {A}/>',
'game':f'<rect x="58" y="88" width="140" height="84" rx="38" {S}/><path d="M96 116v28M82 130h28" {S}/><circle cx="160" cy="130" r="11" {F}/>',
'smile':f'<circle cx="128" cy="128" r="62" {S}/><path d="M106 112h.1M150 112h.1" {S}/><path d="M102 144a30 30 0 0 0 52 0" {A}/>',
'clock':f'<circle cx="128" cy="128" r="62" {S}/><path d="M128 92v36l24 16" {A}/>',
'sum':f'<path d="M86 84h84M86 172h84" {S}/><path d="M100 128h56" {A}/>',
'clipboard':f'<rect x="74" y="74" width="108" height="120" rx="16" {S}/><path d="M104 124h48M104 156h30" {A}/><path d="M108 62h40v24h-40z" {S}/>',
'keyboard':f'<rect x="58" y="84" width="140" height="88" rx="16" {S}/><path d="M86 112h.1M114 112h.1M142 112h.1M170 112h.1" {S}/><path d="M100 144h56" {A}/>',
'bluetooth':f'<path d="M128 128l34 34-34 30V64l34 30-34 34" {S}/><path d="M94 96l34 32-34 32" {A}/>',
'micoff':f'<rect x="104" y="58" width="48" height="82" rx="24" {S}/><path d="M78 122a50 50 0 0 0 100 0M128 172v26" {S}/><path d="M74 70l108 116" {A}/>',
'close':f'<path d="M82 82l92 92M174 82l-92 92" {S}/>',
'pen':f'<path d="M72 184l10-38 74-74 28 28-74 74z" {S}/><path d="M138 90l28 28" {A}/>',
'arrow':f'<path d="M74 182l100-100" {S}/><path d="M118 78h60v60" {A}/>',
'box':f'<rect x="66" y="78" width="124" height="100" rx="14" {S}/><circle cx="190" cy="178" r="13" {F}/>',
'marker':f'<path d="M100 146l58-74 32 26-58 74-34 6z" {S}/><path d="M66 192h84" {A}/>',
'hide':f'<path d="M72 72h.1M110 72h.1M148 72h.1M186 72h.1M72 184h.1M110 184h.1M148 184h.1M186 184h.1" {S}/><path d="M72 110h.1M110 110h.1M148 110h.1M186 110h.1M72 147h.1M110 147h.1M148 147h.1M186 147h.1" stroke-width="24" fill="none" stroke="#ff6a1a" stroke-linecap="round"/>',
'number':f'<circle cx="128" cy="128" r="64" {S}/><path d="M114 108l18-12v64" {A}/>',
'text':f'<path d="M76 92V76h104v16M128 76v104" {S}/><path d="M108 184h40" {A}/>',
'undo':f'<path d="M80 104h70a38 38 0 0 1 0 76h-46" {S}/><path d="M106 74l-32 30 32 30" {A}/>',
'pin':f'<path d="M100 64h56M108 64v50l-26 30h92l-26-30V64" {S}/><path d="M128 146v48" {A}/>',
'check':f'<path d="M70 132l40 40 78-84" {A}/>',
'save':f'<path d="M66 150v34h124v-34" {S}/><path d="M128 66v80M98 118l30 30 30-30" {A}/>',
'gif':f'<rect x="58" y="78" width="140" height="100" rx="18" {S}/><path d="M78 78v100M178 78v100" {S}/><path d="M116 108l28 20-28 20z" {F}/>',
'bar':f'<rect x="58" y="70" width="140" height="116" rx="18" {S}/><path d="M94 70v116" {A}/>',
'down':f'<path d="M84 108l44 44 44-44" {S}/>',
'grip':f'<path d="M104 84h.1M152 84h.1M104 128h.1M152 128h.1M104 172h.1M152 172h.1" {S}/>',
'focus':f'<circle cx="128" cy="128" r="64" {S}/><circle cx="128" cy="128" r="34" {S}/><circle cx="128" cy="128" r="10" {F}/>',
'hotspot':f'<path d="M78 178a70 70 0 1 1 100 0" {S}/><path d="M102 154a36 36 0 1 1 52 0" {S}/><circle cx="128" cy="130" r="11" {F}/><path d="M128 156v36" {A}/>',
'access':f'<circle cx="128" cy="72" r="14" {F}/><path d="M72 104l40 10v28l-16 48M184 104l-40 10v28l16 48M112 114h32" {S}/>',
'case':f'<rect x="58" y="92" width="140" height="92" rx="16" {S}/><path d="M104 92V74h48v18" {S}/><path d="M58 134h140" {A}/>',
'back':f'<path d="M78 92a62 62 0 1 1-12 48" {S}/><path d="M72 60v38h38" {S}/><path d="M128 98v34l22 14" {A}/>',
}
for n,b in new.items(): (out/(n+'.svg')).write_text(H+b+'</svg>')
print(len(list(out.glob('*.svg'))),'icons')
