"""Report first model build, first attachment and first rendered frame across fresh Godot runs."""
import csv
import json
import statistics
import sys
from pathlib import Path
from math import ceil

folder = Path(sys.argv[1])
rows = []
for number in [2, 16, 17, 32]:
    anchor = None
    for name in ['base','work']:
        data = []
        for i in range(1,6):
            path = folder / (name if i==1 else name+str(i)) / f'n{number}.json'
            doc = json.loads(path.read_text(encoding='utf-8'))
            case = [doc[k] for k in ('engine','driver','display','adapter','method','viewport','cast','hero','step','count')]
            if anchor is None:
                anchor = case
            assert case == anchor and doc['count']==number and doc['variant']==name and doc['errors']==0
            assert doc['driver'] and doc['display']!='headless'
            log = path.with_suffix('.log').read_text(encoding='utf-8')
            assert 'ERROR:' not in log and 'FAIL' not in log and 'errors=0' in log
            assert doc['first']['counters'][0]>0
            data.append(doc['first'])
        for key in ['us','attach_us','pose_us','draw_us']:
            ms = [r[key]/1000 for r in data]
            rows.append([name, number, key, *ms, round(statistics.mean(ms),3),statistics.median(ms),sorted(ms)[ceil(.95*len(ms))-1],max(ms)])
with (folder/'report'/'cold.csv').open('w',encoding='utf-8',newline='') as f:
    writer=csv.writer(f)
    writer.writerow(['variant','people','field','run1_ms','run2_ms','run3_ms','run4_ms','run5_ms','mean_ms','median_ms','p95_ms','max_ms'])
    writer.writerows(rows)
print('40 fresh processes verified')
