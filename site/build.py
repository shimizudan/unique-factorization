# unique-factorization.typ をコンパイルし，docs/（GitHub Pages の公開フォルダ）を作る
import shutil, subprocess
from pathlib import Path
root = Path(__file__).resolve().parent.parent
docs = root / 'docs'
docs.mkdir(exist_ok=True)
name = 'unique-factorization'
subprocess.run(['typst', 'compile', f'{name}.typ'], cwd=root, check=True)
subprocess.run(['typst', 'compile', f'{name}.typ', str(docs / 'page{p}.png'), '--ppi', '120'], cwd=root, check=True)
src = (root / f'{name}.typ').read_text(encoding='utf-8')
assert '</script' not in src.lower()
tpl = (root / 'site' / 'template.html').read_text(encoding='utf-8')
(docs / 'index.html').write_text(tpl.replace('__SOURCE__', '\n' + src), encoding='utf-8')
for f in [f'{name}.pdf', f'{name}.typ']:
    shutil.copy(root / f, docs / f)
(docs / '.nojekyll').touch()
print('built docs/ from', len(src.splitlines()), 'lines')
