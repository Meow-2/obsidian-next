from pathlib import Path
import pypdf,json
from pypdf.generic import NameObject,TextStringObject
from urllib.parse import unquote
from docx import Document
from docx.oxml.ns import qn
from collections import Counter
from io import BytesIO
import pypdfium2 as pdf
urls=json.loads(Path('tmp/znreport/links.json').read_text())
path=next(Path('.').glob('镀*跳转*.pdf'))
doc=Document(path.with_suffix('.docx'))
expected=Counter(doc.part.rels[x.get(qn('r:id'))].target_ref for x in doc.element.xpath('//w:hyperlink'))
assert set(expected)==set(urls.values())
for uri in expected: assert Path(unquote(uri[8:])).is_file()
old=path.read_bytes()
w=pypdf.PdfWriter(clone_from=BytesIO(old))
for page in w.pages:
 for ref in page['/Annots']:
  a=ref.get_object()['/A']
  t=a['/URI']
  b=t.original_bytes if isinstance(t,str) else bytes(t)
  value=unquote(b.decode('utf8').encode('latin1').decode('utf8'))
  matches=[u for u in urls.values() if unquote(u)==value]
  assert len(matches)==1,ascii(value)
  a[NameObject('/URI')]=TextStringObject(matches[0])
buf=BytesIO();w.write(buf)
new=buf.getvalue()
got=Counter(x.get_object()['/A']['/URI'] for page in pypdf.PdfReader(BytesIO(new)).pages for x in page['/Annots'])
print(sum(expected.values()),sum(got.values()),[(k,expected[v],got[v]) for k,v in urls.items()])
assert got>=expected
a,b=pdf.PdfDocument(old),pdf.PdfDocument(new)
assert len(a)==len(b)==7
for i in range(7):assert a[i].render().to_pil().tobytes()==b[i].render().to_pil().tobytes()
path.write_bytes(new)

