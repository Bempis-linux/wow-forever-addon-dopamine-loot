#!/usr/bin/env python3
"""Compares a packed addon with the repo, file by file: python3 tools/check-package.py <zip or its folder> [addon folder] [folder of the repo].
The packager rewrites text files (Windows line ends) and its filter may drop bytes from them: 1.7.0 went out with
every landing's data damaged that way (a raw byte 1 inside a Lua string). Only line ends may differ. Run by the release workflow
before anything is uploaded, and on every pull request."""
import glob, os, re, sys, zipfile

TEXT = ('.lua', '.toc', '.xml', '.txt', '.md')


def main(pack, name='DopamineLoot', repo='.'):
    if os.path.isdir(pack):
        zips = glob.glob(os.path.join(pack, '*.zip'))
        if len(zips) != 1:
            sys.exit(f'  ERROR  expected one zip in {pack}, found {len(zips)}')
        pack = zips[0]
    z = zipfile.ZipFile(pack)
    packed = {n: z.read(n) for n in z.namelist() if not n.endswith('/')}
    ours = {}
    for root, _, files in os.walk(os.path.join(repo, name)):
        for f in files:
            p = os.path.join(root, f)
            ours[os.path.relpath(p, repo).replace(os.sep, '/')] = p
    bad = [f'missing from the zip: {n}' for n in sorted(ours.keys() - packed.keys())]
    bad += [f'only in the zip: {n}' for n in sorted(packed.keys() - ours.keys())]
    for n in sorted(ours.keys() & packed.keys()):
        a, b = open(ours[n], 'rb').read(), packed[n]
        if n.endswith(TEXT):
            a, b = (re.sub(rb'\r?\n', b'\n', x) for x in (a, b))
        if a != b:
            bad.append(f'changed by the packager: {n} ({len(a)} bytes, {len(b)} in the zip)')
    for line in bad[:20]:
        print('  ERROR ', line)
    if bad:
        sys.exit(f'{os.path.basename(pack)}: {len(bad)} files are not what the repo has. Nothing should be published.')
    print(f'  ok     {os.path.basename(pack)}: all {len(ours)} files are what the repo has')


if __name__ == '__main__':
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    main(*sys.argv[1:])
