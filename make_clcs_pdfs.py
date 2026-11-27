#!/usr/bin/env python3
"""make_clcs_pdfs.py  PRODUCT_DIR  NAME  [OUTDIR]
Builds the two figure PDFs of a cLCS product from PRODUCT_DIR/Figures (PNGs from make_clcs_figures.m),
same layout as the existing products (e.g. CIOPSW_cLCS_v2.pdf, CIOPSW_cRHO_v2.pdf):
  NAME_cLCS.pdf : cLCS_cRHO_month_01..12, cLCS_cRHO_yearly, annual_cLCS_cRHO_12panels  (14 pages)
  NAME_cRHO.pdf : cRHO_month_01..12, cRHO_yearly                                       (13 pages)
One PNG per page, embedded losslessly by img2pdf (page size = PNG pixels at the PNG's own dpi).
Stops without writing anything if a PNG is missing; never overwrites an existing PDF.
"""
import sys, os, img2pdf
prod = sys.argv[1]; name = sys.argv[2]; out = sys.argv[3] if len(sys.argv) > 3 else prod
fig = os.path.join(prod, 'Figures')
sets = {
  f'{name}_cLCS.pdf': [f'cLCS_cRHO_month_{m:02d}.png' for m in range(1, 13)] + ['cLCS_cRHO_yearly.png', 'annual_cLCS_cRHO_12panels.png'],
  f'{name}_cRHO.pdf': [f'cRHO_month_{m:02d}.png' for m in range(1, 13)] + ['cRHO_yearly.png'],
}
missing = [p for v in sets.values() for p in v if not os.path.isfile(os.path.join(fig, p))]
if missing: sys.exit('Missing PNGs in %s, nothing written:\n  %s' % (fig, '\n  '.join(missing)))
for pdf, pngs in sets.items():
    f = os.path.join(out, pdf)
    if os.path.exists(f): print('exists, skipped (rename/delete to rebuild):', f); continue
    with open(f, 'wb') as fh: fh.write(img2pdf.convert([os.path.join(fig, p) for p in pngs]))
    print('wrote %s  (%d pages, %.1f MB)' % (f, len(pngs), os.path.getsize(f) / 1e6))
