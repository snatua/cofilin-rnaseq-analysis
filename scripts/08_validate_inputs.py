#!/usr/bin/env python3
# Copyright (c) 2026 The Board of Trustees of the University of Illinois.
# All Rights Reserved.
#
# SPDX-License-Identifier: MIT
#
# Licensed under the MIT License.
# See the LICENSE file for permissions and limitations.

"""Independent input/reference consistency checks; no edgeR model fitting."""
import csv
import math
from pathlib import Path

root = Path(__file__).resolve().parents[1]

def rows(path):
    with path.open(newline='', encoding='utf-8-sig') as f:
        return list(csv.DictReader(f, delimiter='\t'))

manifest = rows(root/'metadata/samples.tsv')
membership = rows(root/'metadata/analysis_samples.tsv')
contrasts = rows(root/'metadata/contrasts.tsv')
counts = {}
summary_ids = {'__no_feature','__ambiguous','__too_low_aQual','__not_aligned','__alignment_not_unique'}
expected = {m['count_file'] for m in manifest}
assert len(expected) == len(manifest) == 39
assert {p.name for p in (root/'data/counts_reverse').glob('*.counts')} == expected
reference_order = None
for name in sorted(expected):
    with (root/'data/counts_reverse'/name).open() as f:
        entries = [(g,int(n)) for g,n in csv.reader(f,delimiter='\t')]
    d = dict(entries)
    assert len(entries) == len(d) and all(n>=0 for n in d.values()), name
    assert {g for g in d if g.startswith('__')} == summary_ids, name
    if reference_order is None: reference_order = list(d)
    assert list(d) == reference_order, name
    counts[name] = d
features = [g for g in reference_order if not g.startswith('__')]
assert len(features) == 17633
print(f'PASS: {len(counts)} count files; {len(features)} genes; identical row order; valid integer counts.')
print('comparison\ttested\tup\tdown\tfilter_difference\tassigned_only_filter_difference\tmax_BH_error\tstatus')
for c in contrasts:
    name = c['comparison']
    selected = sorted((r for r in membership if r['analysis']==name),key=lambda r:int(r['position']))
    assert len(selected)==int(c['n_numerator'])+int(c['n_denominator'])
    assert sum(r['group']==c['numerator'] for r in selected)==int(c['n_numerator'])
    assert sum(r['group']==c['denominator'] for r in selected)==int(c['n_denominator'])
    samples=[counts[r['count_file']] for r in selected]
    totals=[sum(d.values()) for d in samples]
    assigned=[sum(d[g] for g in features) for d in samples]
    keep={g for g in features if sum(d[g]*1000000 > n for d,n in zip(samples,totals))>=2}
    keep_assigned={g for g in features if sum(d[g]*1000000 > n for d,n in zip(samples,assigned))>=2}
    tables={k:rows(root/'data/original_dge'/f'{name}_{k}_nc.txt') for k in ['All','Up','Dn']}
    indexed={k:{r['FlyBaseID']:r for r in v} for k,v in tables.items()}
    assert all(len(indexed[k])==len(tables[k]) for k in tables)
    all_rows=indexed['All']; genes=set(all_rows)
    assert genes==keep, name
    expected_up={g for g,r in all_rows.items() if float(r['FDR'])<.05 and float(r['logFC'])>0}
    expected_dn={g for g,r in all_rows.items() if float(r['FDR'])<.05 and float(r['logFC'])<0}
    assert expected_up==set(indexed['Up']) and expected_dn==set(indexed['Dn']), name
    for g,r in all_rows.items():
        label='Upregulated' if g in expected_up else 'Downregulated' if g in expected_dn else 'Not significant'
        assert r['regulation']==label, (name,g)
    for k in ('Up','Dn'):
        for g,r in indexed[k].items(): assert r==all_rows[g], (name,k,g)
    # BH adjusted p-values from original P values, in descending p-value order.
    ranked=sorted(all_rows.values(), key=lambda r:float(r['PValue']))
    adj=1.0; error=0.0
    for i in range(len(ranked)-1,-1,-1):
        r=ranked[i]; pv=float(r['PValue']); fdr=float(r['FDR'])
        assert 0<=pv<=1 and 0<=fdr<=1
        adj=min(adj,pv*len(ranked)/(i+1)); error=max(error,abs(adj-fdr))
    assert error<1e-12, name
    print(f'{name}\t{len(genes)}\t{len(expected_up)}\t{len(expected_dn)}\t{len(genes^keep)}\t{len(genes^keep_assigned)}\t{error:.3g}\tPASS')
print('PASS: all 7 comparisons; full edgeR model rerun still required.')
