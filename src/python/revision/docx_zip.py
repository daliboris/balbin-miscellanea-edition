"""Unpack a DOCX into a directory, or pack a (modified) directory back in the order of the original archive.

usage: docx_zip.py unpack <file.docx> <dir>
       docx_zip.py pack <dir> <original.docx> <out.docx>
"""
import os, sys, shutil, zipfile

cmd = sys.argv[1]
if cmd == 'unpack':
    src, out = sys.argv[2:4]
    if os.path.exists(out):
        shutil.rmtree(out)
    with zipfile.ZipFile(src) as z:
        for i in z.infolist():
            # refuse absolute paths and parent references inside the archive
            if i.filename.startswith(('/', '\\')) or '..' in i.filename.replace('\\', '/').split('/'):
                sys.exit(f'unsafe path in archive: {i.filename}')
        z.extractall(out)
    print('unpacked', src, '->', out)
elif cmd == 'pack':
    src, orig, out = sys.argv[2:5]
    with zipfile.ZipFile(orig) as o, zipfile.ZipFile(out, 'w', zipfile.ZIP_DEFLATED) as z:
        for i in o.infolist():
            if not i.filename.endswith('/'):
                z.write(os.path.join(src, i.filename), i.filename)
    print('packed', out)
else:
    sys.exit(__doc__)
