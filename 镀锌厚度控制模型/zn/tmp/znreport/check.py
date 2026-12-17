from pathlib import Path
import csv,statistics
rows=list(csv.DictReader(next(Path('.').rglob('A509649900_cycles_raw.csv')).open(encoding='utf-8-sig')))
for i in range(1,6):
 for s in ['upper','lower']:
  a=[(float(r['cyc_offset_mm']),float(r['cyc_pv_gm2'])) for r in rows if r['cyc_idx']==str(i) and r['surf']==s and r['cyc_used']=='1']
  if a:print(i,s,len(a),statistics.mean(y for x,y in a),[round(statistics.mean(y for x,y in a if l<=x<h),2) for l,h in [(-600,-200),(-200,200),(200,600)]],min(a),max(a))
