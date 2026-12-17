from pathlib import Path
from docx import Document
from docx.oxml.ns import qn
import re,json,zipfile
out=Path('镀锌控制模型完整对话')
qa=json.loads(Path('tmp/znreport/orig.json').read_text(encoding='utf8'))
def norm(t):
 return re.sub(r'\s+','',t)
for i,(q,a) in enumerate(qa,1):
 doc=Document(next(out.glob(f'{i:02} *.docx')))
 raw=next((out/'逐字原文').glob(f'{i:02} *.md')).read_bytes().decode()
 assert raw=='## 用户问题\n\n'+q+'\n\n## 完整回答\n\n'+a
 txt=''.join(t.text or '' for t in doc.element.xpath('//w:t'))
 assert norm(q) in norm(txt)
 assert set(x.get(qn('w:anchor')) for x in doc.element.xpath('//w:hyperlink[@w:anchor]'))<=set(x.get(qn('w:name')) for x in doc.element.xpath('//w:bookmarkStart'))
 t=norm(txt.split('完整回答',1)[1])
 expected=[]
 code=False
 for s in a.splitlines():
  if s.startswith('```'):code=not code;continue
  if code:expected.append(s);continue
  if s.startswith('![') or s in (r'\[',r'\]','---') or re.fullmatch('[|: -]+',s):continue
  if s.startswith(':codex'):s=Path(s.split('"')[1]).name
  if s.startswith('|'):s=s.replace('|','')
  s=re.sub(r'^#+ |^> ?', '',s)
  s=re.sub('^- ','•',s).replace('**','').replace('`','')
  s=re.sub(r'\[(.*?)\]\(.*\)',r'\1',s)
  s=s.replace(r'\Delta ','Δ').replace(r'\times','×').replace('^2','²')
  s=re.sub(r'\\frac\{([^}]+)\}\{([^}]+)\}',lambda m:m[1]+'÷'+('('+m[2]+')' if '+' in m[2] else m[2]),s)
  expected.append(s)
 e=norm(''.join(expected))
 if e!=t:
  j=next((j for j,(x,y) in enumerate(zip(e,t)) if x!=y),min(len(e),len(t)))
  print(i,j,e[j:j+50],t[j:j+50])
 else:print(i,len(t),'verified')
