"""Ejecutar por el propietario en un equipo con Internet: python preparar_imagenes.py.
No publica nada ni cambia GitHub. Descarga exclusivamente los archivos de Commons
identificados en la preselección; requiere aprobación manual posterior de cada ficha.
"""
from pathlib import Path
import json, urllib.parse, urllib.request, time, re, html, shutil
from html.parser import HTMLParser
P=Path(__file__).resolve().parent
OUT=P/'revision_imagenes'; OUT.mkdir(exist_ok=True)
API='https://commons.wikimedia.org/w/api.php'
class Strip(HTMLParser):
 def __init__(self): super().__init__();self.parts=[]
 def handle_data(self,x): self.parts.append(x)
def clean(s):
 parser=Strip();parser.feed(s or '');return ' '.join(' '.join(parser.parts).split())
def request(url): return urllib.request.urlopen(urllib.request.Request(url,headers={'User-Agent':'MED360-History-Review/1.0 (educational collection; manual review)'}),timeout=60)
items=json.loads((P/'historia-manifest.json').read_text()); results={}
for x in items:
 if x['status']!='open' or not x['commonsTitle']: continue
 try:
  args={'action':'query','format':'json','titles':'File:'+x['commonsTitle'],'prop':'imageinfo','iiprop':'url|mime|extmetadata','iiextmetadatafilter':'LicenseShortName|LicenseUrl|Artist|Credit|UsageTerms|AttributionRequired|Restrictions|Copyrighted','redirects':1}
  with request(API+'?'+urllib.parse.urlencode(args)) as f: payload=json.load(f)
  pages=payload['query']['pages']; page=next(iter(pages.values())); info=page['imageinfo'][0]; m=info.get('extmetadata',{}); v=lambda k:clean(m.get(k,{}).get('value',''))
  lic=v('LicenseShortName'); artist=v('Artist'); credit=v('Credit'); restrictions=v('Restrictions')
  if not re.fullmatch(r'(?:Public domain|CC0(?: 1\.0)?|CC BY(?:-SA)? (?:2\.0|2\.5|3\.0|4\.0))',lic,re.I) or restrictions.strip() or not (artist or credit): raise ValueError('Revisión manual de derechos/crédito: '+lic+' '+restrictions)
  ext={'image/jpeg':'.jpg','image/png':'.png','image/webp':'.webp','image/tiff':'.tif','image/gif':'.gif'}.get(info.get('mime'))
  if not ext: raise ValueError('Formato pendiente de revisión: '+str(info.get('mime')))
  url=info['url']; target=OUT/(x['id']+ext)
  if urllib.parse.urlparse(url).hostname!='upload.wikimedia.org': raise ValueError('Origen inesperado')
  with request(url) as f, target.open('wb') as out: shutil.copyfileobj(f,out)
  results[x['id']]={'candidate':target.name,'approved':False,'credit':' · '.join(t for t in (artist,credit) if t),'license':lic,'licenseUrl':v('LicenseUrl'),'source':info.get('descriptionurl',x['source']),'file':'media/historia/'+target.name}
  print(x['id'],'descargada para revisión:',lic,flush=True)
 except Exception as e: print(x['id'],'PENDIENTE:',e,flush=True)
 time.sleep(1)
(OUT/'revision.json').write_text(json.dumps(results,ensure_ascii=False,indent=2),encoding='utf-8')
print('Archivos en revision_imagenes. Revisa cada ficha, autor, licencia, restricciones y alcance territorial antes de aprobar.')
